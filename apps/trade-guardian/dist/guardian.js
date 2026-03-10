"use strict";
var __createBinding = (this && this.__createBinding) || (Object.create ? (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    var desc = Object.getOwnPropertyDescriptor(m, k);
    if (!desc || ("get" in desc ? !m.__esModule : desc.writable || desc.configurable)) {
      desc = { enumerable: true, get: function() { return m[k]; } };
    }
    Object.defineProperty(o, k2, desc);
}) : (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    o[k2] = m[k];
}));
var __setModuleDefault = (this && this.__setModuleDefault) || (Object.create ? (function(o, v) {
    Object.defineProperty(o, "default", { enumerable: true, value: v });
}) : function(o, v) {
    o["default"] = v;
});
var __importStar = (this && this.__importStar) || (function () {
    var ownKeys = function(o) {
        ownKeys = Object.getOwnPropertyNames || function (o) {
            var ar = [];
            for (var k in o) if (Object.prototype.hasOwnProperty.call(o, k)) ar[ar.length] = k;
            return ar;
        };
        return ownKeys(o);
    };
    return function (mod) {
        if (mod && mod.__esModule) return mod;
        var result = {};
        if (mod != null) for (var k = ownKeys(mod), i = 0; i < k.length; i++) if (k[i] !== "default") __createBinding(result, mod, k[i]);
        __setModuleDefault(result, mod);
        return result;
    };
})();
Object.defineProperty(exports, "__esModule", { value: true });
exports.Guardian = void 0;
const fs = __importStar(require("fs"));
const path = __importStar(require("path"));
const date_fns_tz_1 = require("date-fns-tz");
const logger_1 = require("./logger");
const config_1 = require("./config");
const HEARTBEAT_PATH = path.join(__dirname, '..', 'heartbeat.json');
class Guardian {
    client;
    heartbeatInterval = null;
    monitorInterval = null;
    flattenedThisSession = new Set(); // "accountId:trigger" dedup
    flattenLog = [];
    constructor(client) {
        this.client = client;
    }
    start() {
        logger_1.logger.info(`Guardian starting — dryRun=${config_1.config.dryRun}, accounts=${config_1.config.accounts.filter(a => a.enabled).length}`);
        // Heartbeat writer
        this.heartbeatInterval = setInterval(() => this.writeHeartbeat(), config_1.config.heartbeatIntervalMs);
        this.writeHeartbeat(); // write immediately
        // Safety monitor — check every second
        this.monitorInterval = setInterval(() => this.runSafetyChecks(), 1000);
        logger_1.logger.info('Guardian monitoring ACTIVE');
    }
    stop() {
        if (this.heartbeatInterval)
            clearInterval(this.heartbeatInterval);
        if (this.monitorInterval)
            clearInterval(this.monitorInterval);
        this.writeHeartbeat('stopped');
        logger_1.logger.info('Guardian stopped');
    }
    /* ── Heartbeat ── */
    writeHeartbeat(status = 'ok') {
        try {
            const totalPositions = Array.from(this.client.state.positions.values())
                .reduce((sum, positions) => sum + positions.filter(p => p.netQty !== 0).length, 0);
            if (!this.client.isConnected() && status === 'ok')
                status = 'degraded';
            const hb = {
                ts: new Date().toISOString(),
                status,
                connected: this.client.isConnected(),
                positions: totalPositions,
                accounts: this.client.state.accounts.length,
                dryRun: config_1.config.dryRun,
                lastUpdate: this.client.state.lastUpdate?.toISOString() ?? null,
            };
            fs.writeFileSync(HEARTBEAT_PATH, JSON.stringify(hb, null, 2));
        }
        catch (err) {
            logger_1.logger.error(`Failed to write heartbeat: ${err.message}`);
        }
    }
    /* ── Safety Checks ── */
    runSafetyChecks() {
        try {
            const now = new Date();
            const nowCT = (0, date_fns_tz_1.toZonedTime)(now, config_1.config.timezone);
            const timeStrCT = (0, date_fns_tz_1.format)(nowCT, 'HH:mm:ss', { timeZone: config_1.config.timezone });
            const dayOfWeek = nowCT.getDay(); // 0=Sun, 6=Sat
            const isWeekday = dayOfWeek >= 1 && dayOfWeek <= 5;
            if (!isWeekday)
                return; // no checks on weekends
            for (const acctConfig of config_1.config.accounts) {
                if (!acctConfig.enabled)
                    continue;
                // Resolve accountId from live data if not set in config
                const accountId = this.resolveAccountId(acctConfig);
                if (accountId === null)
                    continue;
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
                if (!balance)
                    continue; // no balance data yet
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
                // Periodic status log (every ~60s via counter trick in caller)
            }
        }
        catch (err) {
            logger_1.logger.error(`Safety check exception: ${err.message}`);
        }
    }
    checkMarketClose(timeStrCT, _acct) {
        const [closeH, closeM] = config_1.config.marketCloseCT.split(':').map(Number);
        const [curH, curM, curS] = timeStrCT.split(':').map(Number);
        const closeMinutes = (closeH ?? 0) * 60 + (closeM ?? 0);
        const curMinutes = (curH ?? 0) * 60 + (curM ?? 0);
        const warningStart = closeMinutes - config_1.config.marketCloseWarningMinutes;
        if (curMinutes >= warningStart && curMinutes <= closeMinutes + 5 && (curS ?? 0) < 30) {
            // Only fire once per session using dedup
            return `Market close imminent — ${config_1.config.marketCloseCT} CT (current: ${timeStrCT} CT)`;
        }
        return null;
    }
    resolveAccountId(acctConfig) {
        if (acctConfig.accountId !== null)
            return acctConfig.accountId;
        // Try to find by name in live account list
        const match = this.client.state.accounts.find(a => a.name.toLowerCase().includes(acctConfig.name.toLowerCase()));
        if (match) {
            acctConfig.accountId = match.id; // cache it
            return match.id;
        }
        return null;
    }
    /* ── Execute Flatten ── */
    executeFlatten(accountId, acctConfig, trigger, reason) {
        const dedupKey = `${accountId}:${trigger}:${new Date().toISOString().slice(0, 13)}`;
        if (this.flattenedThisSession.has(dedupKey))
            return; // already fired this hour
        this.flattenedThisSession.add(dedupKey);
        const balance = this.client.state.balances.get(accountId);
        const pnlNow = balance ? balance.openPnL + balance.closedPnL : 0;
        const positions = this.client.state.positions.get(accountId) ?? [];
        const openCount = positions.filter(p => p.netQty !== 0).length;
        logger_1.logger.error(`SAFETY TRIGGER FIRED | type=${trigger} | account=${acctConfig.name} | reason=${reason}`);
        logger_1.logger.error(`  Open positions: ${openCount} | Current P&L: ${pnlNow.toFixed(2)}`);
        const event = {
            timestamp: new Date().toISOString(),
            accountId,
            accountName: acctConfig.name,
            trigger,
            reason,
            dryRun: config_1.config.dryRun,
        };
        this.flattenLog.push(event);
        // Execute async, don't await in the sync monitor loop
        this.client.flattenAccount(accountId, config_1.config.dryRun).then(result => {
            (0, logger_1.logFlatten)(acctConfig.name, trigger, result.closedCount, pnlNow, config_1.config.dryRun);
            if (!result.success) {
                (0, logger_1.logCritical)(`FLATTEN FAILED on ${acctConfig.name} — MANUAL CLOSE REQUIRED`);
            }
        }).catch(err => {
            (0, logger_1.logCritical)(`FLATTEN EXCEPTION on ${acctConfig.name}: ${err.message} — MANUAL CLOSE REQUIRED`);
        });
    }
    getFlattenLog() {
        return [...this.flattenLog];
    }
}
exports.Guardian = Guardian;
//# sourceMappingURL=guardian.js.map