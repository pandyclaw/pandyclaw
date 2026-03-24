import * as fs from 'fs';
import * as path from 'path';
import * as os from 'os';
import { toZonedTime, format as formatTZ } from 'date-fns-tz';
import { logger, logCritical, logFlatten } from './logger';
import { ProjectXClient } from './projectx-client';
import { config, AccountConfig } from './config';

// Tradovate cumulative P&L file (written by tradovate-pnl-tracker.ts)
const TRADOVATE_PNL_FILE = path.join(os.homedir(), 'PandyClaw', 'data', 'trading', 'tradovate-pnl.json');

function readTradovateCumulativePnl(): { cumulative_pnl: number; halted: boolean } {
  try {
    if (!fs.existsSync(TRADOVATE_PNL_FILE)) return { cumulative_pnl: 0, halted: false };
    const d = JSON.parse(fs.readFileSync(TRADOVATE_PNL_FILE, 'utf-8'));
    return { cumulative_pnl: d.cumulative_pnl ?? 0, halted: d.halted ?? false };
  } catch {
    return { cumulative_pnl: 0, halted: false };
  }
}

const HEARTBEAT_PATH = path.join(__dirname, '..', 'heartbeat.json');

export type TriggerType = 'MARKET_CLOSE' | 'DAILY_LOSS_STOP' | 'MLL_PROXIMITY';

interface FlattenEvent {
  timestamp: string;
  accountId: number;
  accountName: string;
  trigger: TriggerType;
  reason: string;
  dryRun: boolean;
}

export class Guardian {
  private client: ProjectXClient;
  private heartbeatInterval: ReturnType<typeof setInterval> | null = null;
  private monitorInterval: ReturnType<typeof setInterval> | null = null;
  private flattenedThisSession: Set<string> = new Set(); // "accountId:trigger" dedup
  private flattenLog: FlattenEvent[] = [];

  constructor(client: ProjectXClient) {
    this.client = client;
  }

  start(): void {
    logger.info(`Guardian starting — dryRun=${config.dryRun}, accounts=${config.accounts.filter(a => a.enabled).length}`);

    // Heartbeat writer
    this.heartbeatInterval = setInterval(() => this.writeHeartbeat(), config.heartbeatIntervalMs);
    this.writeHeartbeat(); // write immediately

    // Safety monitor — check every second
    this.monitorInterval = setInterval(() => this.runSafetyChecks(), 1000);

    logger.info('Guardian monitoring ACTIVE');
  }

  stop(): void {
    if (this.heartbeatInterval) clearInterval(this.heartbeatInterval);
    if (this.monitorInterval) clearInterval(this.monitorInterval);
    this.writeHeartbeat('stopped');
    logger.info('Guardian stopped');
  }

  /* ── Heartbeat ── */
  private writeHeartbeat(status: 'ok' | 'degraded' | 'stopped' = 'ok'): void {
    try {
      const totalPositions = Array.from(this.client.state.positions.values())
        .reduce((sum, positions) => sum + positions.filter(p => p.netQty !== 0).length, 0);

      if (!this.client.isConnected() && status === 'ok') status = 'degraded';

      const hb = {
        ts: new Date().toISOString(),
        status,
        connected: this.client.isConnected(),
        positions: totalPositions,
        accounts: this.client.state.accounts.length,
        dryRun: config.dryRun,
        lastUpdate: this.client.state.lastUpdate?.toISOString() ?? null,
      };
      fs.writeFileSync(HEARTBEAT_PATH, JSON.stringify(hb, null, 2));
    } catch (err) {
      logger.error(`Failed to write heartbeat: ${(err as Error).message}`);
    }
  }

  /* ── Safety Checks ── */
  private runSafetyChecks(): void {
    try {
      const now = new Date();
      const nowCT = toZonedTime(now, config.timezone);
      const timeStrCT = formatTZ(nowCT, 'HH:mm:ss', { timeZone: config.timezone });
      const dayOfWeek = nowCT.getDay(); // 0=Sun, 6=Sat
      const isWeekday = dayOfWeek >= 1 && dayOfWeek <= 5;

      if (!isWeekday) return; // no checks on weekends

      for (const acctConfig of config.accounts) {
        if (!acctConfig.enabled) continue;

        // Resolve accountId from live data if not set in config
        const accountId = this.resolveAccountId(acctConfig);
        if (accountId === null) continue;

        const balance = this.client.state.balances.get(accountId);
        const positions = (this.client.state.positions.get(accountId) ?? []).filter(p => p.netQty !== 0);

        // ── Trigger 1: Market Close ──
        if (positions.length > 0 && isWeekday) {
          const trigger = this.checkMarketClose(timeStrCT, acctConfig);
          if (trigger) {
            this.executeFlatten(accountId, acctConfig, 'MARKET_CLOSE', trigger);
            continue; // flatten once per cycle
          }
        }

        if (!balance) continue; // no balance data yet

        // ── Platform-specific risk rules ──────────────────────────────────
        if (acctConfig.platform === 'tradovate') {
          // Tradovate $10K virtual equity rules — detection by PLATFORM not balance
          const tdRules = acctConfig.tradovate ?? {
            virtual_equity: 10_000,
            daily_loss_limit: 300,
            cumulative_alert: -2_000,
            cumulative_halt: -5_000,
            max_contracts_mgc: 1,
          };

          // Trigger 2a: Tradovate daily loss limit ($300 = 3% of $10K)
          const dailyPnL = balance.closedPnL + balance.openPnL;
          if (dailyPnL <= -Math.abs(tdRules.daily_loss_limit)) {
            const reason = `[Tradovate] Daily P&L $${dailyPnL.toFixed(2)} hit $10K daily limit (-$${tdRules.daily_loss_limit})`;
            this.executeFlatten(accountId, acctConfig, 'DAILY_LOSS_STOP', reason);
            continue;
          }

          // Trigger 2b: Tradovate cumulative halt (-$5K = 50% of virtual equity)
          const cumState = readTradovateCumulativePnl();
          if (cumState.halted || cumState.cumulative_pnl <= tdRules.cumulative_halt) {
            const reason = `[Tradovate] Cumulative P&L $${cumState.cumulative_pnl.toFixed(0)} hit halt threshold ($${tdRules.cumulative_halt}) — virtual equity protection`;
            this.executeFlatten(accountId, acctConfig, 'DAILY_LOSS_STOP', reason);
            continue;
          }

        } else {
          // TopStep rules (unchanged)
          // ── Trigger 2: Daily Loss Stop ──
          const dailyPnL = balance.closedPnL + balance.openPnL;
          const dailyLossLimit = -(acctConfig.mll * acctConfig.dailyStopPct);
          if (dailyPnL <= dailyLossLimit) {
            const reason = `Daily P&L ${dailyPnL.toFixed(2)} hit daily stop ${dailyLossLimit.toFixed(2)} (${(acctConfig.dailyStopPct * 100).toFixed(0)}% of MLL ${acctConfig.mll})`;
            this.executeFlatten(accountId, acctConfig, 'DAILY_LOSS_STOP', reason);
            continue;
          }

          // ── Trigger 3: MLL Proximity ──
          const startBalance = acctConfig.accountSize;
          const mllBalance = startBalance - acctConfig.mll;
          const bufferDollars = acctConfig.mll * acctConfig.mllBufferPct;
          const bufferThreshold = mllBalance + bufferDollars;

          if (balance.balance <= bufferThreshold) {
            const reason = `Balance ${balance.balance.toFixed(2)} within ${(acctConfig.mllBufferPct * 100).toFixed(0)}% buffer of MLL (MLL floor: ${mllBalance.toFixed(2)}, threshold: ${bufferThreshold.toFixed(2)})`;
            this.executeFlatten(accountId, acctConfig, 'MLL_PROXIMITY', reason);
            continue;
          }
        }

        // Periodic status log (every ~60s via counter trick in caller)
      }
    } catch (err) {
      logger.error(`Safety check exception: ${(err as Error).message}`);
    }
  }

  private checkMarketClose(timeStrCT: string, _acct: AccountConfig): string | null {
    const [closeH, closeM] = config.marketCloseCT.split(':').map(Number);
    const [curH, curM, curS] = timeStrCT.split(':').map(Number);

    const closeMinutes = (closeH ?? 0) * 60 + (closeM ?? 0);
    const curMinutes = (curH ?? 0) * 60 + (curM ?? 0);
    const warningStart = closeMinutes - config.marketCloseWarningMinutes;

    if (curMinutes >= warningStart && curMinutes <= closeMinutes + 5 && (curS ?? 0) < 30) {
      // Only fire once per session using dedup
      return `Market close imminent — ${config.marketCloseCT} CT (current: ${timeStrCT} CT)`;
    }
    return null;
  }

  private resolveAccountId(acctConfig: AccountConfig): number | null {
    if (acctConfig.accountId !== null) return acctConfig.accountId;
    // Try to find by name in live account list
    const match = this.client.state.accounts.find(a =>
      a.name.toLowerCase().includes(acctConfig.name.toLowerCase())
    );
    if (match) {
      acctConfig.accountId = match.id; // cache it
      return match.id;
    }
    return null;
  }

  /* ── Execute Flatten ── */
  private executeFlatten(
    accountId: number,
    acctConfig: AccountConfig,
    trigger: TriggerType,
    reason: string
  ): void {
    const dedupKey = `${accountId}:${trigger}:${new Date().toISOString().slice(0, 13)}`;
    if (this.flattenedThisSession.has(dedupKey)) return; // already fired this hour
    this.flattenedThisSession.add(dedupKey);

    const balance = this.client.state.balances.get(accountId);
    const pnlNow = balance ? balance.openPnL + balance.closedPnL : 0;
    const positions = this.client.state.positions.get(accountId) ?? [];
    const openCount = positions.filter(p => p.netQty !== 0).length;

    logger.error(`SAFETY TRIGGER FIRED | type=${trigger} | account=${acctConfig.name} | reason=${reason}`);
    logger.error(`  Open positions: ${openCount} | Current P&L: ${pnlNow.toFixed(2)}`);

    const event: FlattenEvent = {
      timestamp: new Date().toISOString(),
      accountId,
      accountName: acctConfig.name,
      trigger,
      reason,
      dryRun: config.dryRun,
    };
    this.flattenLog.push(event);

    // Execute async, don't await in the sync monitor loop
    this.client.flattenAccount(accountId, config.dryRun).then(result => {
      logFlatten(acctConfig.name, trigger, result.closedCount, pnlNow, config.dryRun);
      if (!result.success) {
        logCritical(`FLATTEN FAILED on ${acctConfig.name} — MANUAL CLOSE REQUIRED`);
      }
    }).catch(err => {
      logCritical(`FLATTEN EXCEPTION on ${acctConfig.name}: ${(err as Error).message} — MANUAL CLOSE REQUIRED`);
    });
  }

  getFlattenLog(): FlattenEvent[] {
    return [...this.flattenLog];
  }
}
