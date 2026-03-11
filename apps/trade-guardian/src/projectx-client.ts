import * as signalR from '@microsoft/signalr';
import { logger, logCritical, logEmergency } from './logger';
import { REST_BASE, WS_HUB, config } from './config';

/* ── Types from ProjectX API ── */
export interface Position {
  id: number;
  accountId: number;
  contractId: number;
  netQty: number;
  averagePrice: number;
  openPnL: number;
  closedPnL?: number;
}

export interface Balance {
  accountId: number;
  balance: number;
  cashBalance: number;
  openPnL: number;
  closedPnL: number;
}

export interface AccountInfo {
  id: number;
  name: string;
  balance: number;
}

/* ── State ── */
export interface LiveState {
  positions: Map<number, Position[]>;   // accountId → positions
  balances: Map<number, Balance>;       // accountId → balance
  accounts: AccountInfo[];
  connected: boolean;
  lastUpdate: Date | null;
}

type StateUpdateCallback = (state: LiveState) => void;

export class ProjectXClient {
  private token: string | null = null;
  private hub: signalR.HubConnection | null = null;
  private reconnectTimer: ReturnType<typeof setTimeout> | null = null;
  private onUpdate: StateUpdateCallback;
  private stopping = false;

  public state: LiveState = {
    positions: new Map(),
    balances: new Map(),
    accounts: [],
    connected: false,
    lastUpdate: null,
  };

  constructor(onUpdate: StateUpdateCallback) {
    this.onUpdate = onUpdate;
  }

  /* ── Auth ── */
  async authenticate(): Promise<void> {
    logger.info(`Authenticating with ProjectX REST API...`);
    const url = `${REST_BASE}/Auth/loginKey`;
    const USERNAME = process.env['PROJECTX_USERNAME']!;
    const API_KEY = process.env['PROJECTX_API_KEY']!;

    const resp = await fetchWithTimeout(url, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ userName: USERNAME, apiKey: API_KEY }),
    }, 15000);

    if (!resp.ok) {
      throw new Error(`Auth failed: HTTP ${resp.status} ${await resp.text()}`);
    }

    const data = await resp.json() as { token?: string; jwt?: string; data?: { token?: string } };
    // Handle various response shapes
    const token = data.token ?? data.jwt ?? data.data?.token;
    if (!token) {
      throw new Error(`Auth response missing token: ${JSON.stringify(data)}`);
    }

    this.token = token;
    logger.info('Authentication successful — JWT acquired');
  }

  /* ── Fetch accounts ── */
  async fetchAccounts(): Promise<AccountInfo[]> {
    this.requireAuth();
    const resp = await fetchWithTimeout(`${REST_BASE}/Account/search`, {
      method: 'POST',
      headers: this.authHeaders(),
      body: JSON.stringify({ onlyActiveAccounts: true }),
    }, 10000);

    if (!resp.ok) throw new Error(`Fetch accounts failed: ${resp.status}`);
    const data = await resp.json() as { accounts?: AccountInfo[] };
    const accounts = data.accounts ?? [];
    this.state.accounts = accounts;
    logger.info(`Found ${accounts.length} active account(s): ${accounts.map(a => a.name).join(', ')}`);
    return accounts;
  }

  /* ── WebSocket (SignalR) ── */
  async connectWebSocket(): Promise<void> {
    this.requireAuth();
    logger.info('Connecting to ProjectX User Hub (SignalR)...');

    this.hub = new signalR.HubConnectionBuilder()
      .withUrl(WS_HUB, {
        accessTokenFactory: () => this.token!,
        transport: signalR.HttpTransportType.WebSockets,
        skipNegotiation: true,
      })
      .withAutomaticReconnect({
        nextRetryDelayInMilliseconds: () => config.reconnectIntervalMs,
      })
      .configureLogging(signalR.LogLevel.Warning)
      .build();

    // Position updates (GatewayUserPosition per official ProjectX SignalR docs)
    this.hub.on('GatewayUserPosition', (data: Position | Position[]) => {
      try {
        const positions = Array.isArray(data) ? data : [data];
        for (const pos of positions) {
          if (!this.state.positions.has(pos.accountId)) {
            this.state.positions.set(pos.accountId, []);
          }
          const existing = this.state.positions.get(pos.accountId)!;
          const idx = existing.findIndex(p => p.id === pos.id);
          if (pos.netQty === 0) {
            // Closed position — remove
            if (idx !== -1) existing.splice(idx, 1);
          } else {
            if (idx !== -1) existing[idx] = pos;
            else existing.push(pos);
          }
        }
        this.state.lastUpdate = new Date();
        this.onUpdate(this.state);
      } catch (err) {
        logger.error('Error processing position update', { err });
      }
    });

    // Balance/account updates (GatewayUserAccount per official ProjectX SignalR docs)
    this.hub.on('GatewayUserAccount', (data: Balance) => {
      try {
        this.state.balances.set(data.accountId, data);
        this.state.lastUpdate = new Date();
        this.onUpdate(this.state);
      } catch (err) {
        logger.error('Error processing balance update', { err });
      }
    });

    // Reconnection events
    this.hub.onreconnecting((err) => {
      this.state.connected = false;
      logCritical(`WebSocket disconnected — reconnecting... (${err?.message ?? 'unknown'})`);
      this.onUpdate(this.state);
    });

    this.hub.onreconnected(() => {
      this.state.connected = true;
      logger.warn('WebSocket reconnected — resuming monitoring');
      this.onUpdate(this.state);
    });

    this.hub.onclose((err) => {
      this.state.connected = false;
      if (!this.stopping) {
        logCritical(`WebSocket CLOSED unexpectedly: ${err?.message ?? 'unknown'} — scheduling reconnect`);
        this.scheduleReconnect();
        // Start REST polling as fallback if not already running
        this.startRestPolling(10000);
      }
      this.onUpdate(this.state);
    });

    await this.hub.start();
    this.state.connected = true;

    // Subscribe to account updates per official ProjectX SignalR docs
    // SubscribeAccounts() takes no params — subscribes to all accounts for this user
    try {
      await this.hub.invoke('SubscribeAccounts');
      logger.info('Subscribed to all account updates');
    } catch (err) {
      logCritical('Failed to subscribe to accounts', { err });
    }

    // SubscribePositions and SubscribeOrders take a single accountId
    for (const acct of this.state.accounts) {
      try {
        await this.hub.invoke('SubscribePositions', acct.id);
        await this.hub.invoke('SubscribeOrders', acct.id);
        logger.info(`Subscribed to positions/orders for ${acct.name} (${acct.id})`);
      } catch (err) {
        logCritical(`Failed to subscribe to account ${acct.id}`, { err });
      }
    }

    logger.info('WebSocket connected and subscriptions active');
  }

  private scheduleReconnect(): void {
    if (this.stopping || this.reconnectTimer) return;
    this.reconnectTimer = setTimeout(async () => {
      this.reconnectTimer = null;
      try {
        // Re-auth in case token expired
        await this.authenticate();
        await this.connectWebSocket();
      } catch (err) {
        logCritical(`Reconnect attempt failed: ${(err as Error).message} — retrying in ${config.reconnectIntervalMs}ms`);
        this.scheduleReconnect();
      }
    }, config.reconnectIntervalMs);
  }

  /* ── Flatten Positions ── */
  async flattenAccount(accountId: number, dryRun: boolean): Promise<{ success: boolean; closedCount: number }> {
    this.requireAuth();
    const positions = this.state.positions.get(accountId) ?? [];
    const openPositions = positions.filter(p => p.netQty !== 0);

    if (openPositions.length === 0) {
      logger.info(`flattenAccount(${accountId}): no open positions — nothing to do`);
      return { success: true, closedCount: 0 };
    }

    logger.warn(`Flattening ${openPositions.length} position(s) on account ${accountId}${dryRun ? ' [DRY-RUN — no actual orders]' : ''}`);

    if (dryRun) {
      logger.warn(`[DRY-RUN] Would close ${openPositions.length} position(s) on account ${accountId}`);
      return { success: true, closedCount: openPositions.length };
    }

    let closedCount = 0;

    for (let attempt = 1; attempt <= 3; attempt++) {
      closedCount = 0;
      try {
        // Close each position using /Position/closeContract { accountId, contractId }
        for (const pos of openPositions) {
          const closeResp = await fetchWithTimeout(`${REST_BASE}/Position/closeContract`, {
            method: 'POST',
            headers: this.authHeaders(),
            body: JSON.stringify({ accountId, contractId: pos.contractId }),
          }, 10000);
          if (closeResp.ok) {
            closedCount++;
            logger.warn(`Closed position on contract ${pos.contractId} for account ${accountId}`);
          } else {
            const body = await closeResp.text();
            logger.error(`Failed to close contract ${pos.contractId}: HTTP ${closeResp.status} — ${body}`);
          }
        }
        if (closedCount === openPositions.length) {
          logger.warn(`Flatten SUCCESS on account ${accountId} — ${closedCount} position(s) closed`);
          return { success: true, closedCount };
        }
        logger.error(`Flatten attempt ${attempt}/3: closed ${closedCount}/${openPositions.length}`);
        if (attempt < 3) await sleep(2000);
      } catch (err) {
        logger.error(`Flatten attempt ${attempt}/3 EXCEPTION: ${(err as Error).message}`);
        if (attempt < 3) await sleep(2000);
      }
    }

    logEmergency(`FLATTEN FAILED after 3 attempts on account ${accountId} — MANUAL INTERVENTION REQUIRED`);
    return { success: false, closedCount };
  }

  /* ── Helpers ── */
  private requireAuth(): void {
    if (!this.token) throw new Error('Not authenticated — call authenticate() first');
  }

  private authHeaders(): Record<string, string> {
    return {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${this.token!}`,
    };
  }

  isConnected(): boolean {
    // Connected via WebSocket OR REST polling is active
    return (this.state.connected && this.hub?.state === signalR.HubConnectionState.Connected)
      || this.restPollingActive;
  }

  /* ── REST Polling Fallback ── */
  private restPollTimer: ReturnType<typeof setInterval> | null = null;
  private restPollingActive = false;

  startRestPolling(intervalMs: number = 10000): void {
    if (this.restPollTimer) return;
    logger.info(`Starting REST polling fallback (every ${intervalMs / 1000}s)`);
    this.restPollingActive = true;

    const poll = async () => {
      try {
        // Re-auth if needed
        if (!this.token) await this.authenticate();

        // Poll positions for all known accounts
        for (const acct of this.state.accounts) {
          try {
            const resp = await fetchWithTimeout(`${REST_BASE}/Position/searchOpen`, {
              method: 'POST',
              headers: this.authHeaders(),
              body: JSON.stringify({ accountId: acct.id }),
            }, 8000);
            if (resp.ok) {
              const data = await resp.json() as { positions?: Position[] };
              const positions = data.positions ?? [];
              this.state.positions.set(acct.id, positions);
            }
          } catch {
            // Non-fatal per account
          }
        }
        this.state.lastUpdate = new Date();
        this.restPollingActive = true;
        this.onUpdate(this.state);
      } catch (err) {
        logger.error(`REST poll error: ${(err as Error).message}`);
        this.restPollingActive = false;
      }
    };

    // Immediate first poll
    void poll();
    this.restPollTimer = setInterval(() => void poll(), intervalMs);
  }

  async stop(): Promise<void> {
    this.stopping = true;
    if (this.reconnectTimer) clearTimeout(this.reconnectTimer);
    if (this.restPollTimer) clearInterval(this.restPollTimer);
    try {
      await this.hub?.stop();
    } catch {
      // ignore
    }
  }
}

/* ── Utilities ── */
async function fetchWithTimeout(url: string, options: RequestInit, timeoutMs: number): Promise<Response> {
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), timeoutMs);
  try {
    return await fetch(url, { ...options, signal: controller.signal });
  } finally {
    clearTimeout(timer);
  }
}

function sleep(ms: number): Promise<void> {
  return new Promise(resolve => setTimeout(resolve, ms));
}
