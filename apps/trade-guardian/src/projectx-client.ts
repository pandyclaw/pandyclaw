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
      })
      .withAutomaticReconnect({
        nextRetryDelayInMilliseconds: () => config.reconnectIntervalMs,
      })
      .configureLogging(signalR.LogLevel.Warning)
      .build();

    // Position updates
    this.hub.on('GotPosition', (data: Position | Position[]) => {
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

    // Balance updates
    this.hub.on('GotAccount', (data: Balance) => {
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
      }
      this.onUpdate(this.state);
    });

    await this.hub.start();
    this.state.connected = true;

    // Subscribe to account updates
    for (const acct of this.state.accounts) {
      try {
        await this.hub.invoke('SubscribeAccounts', [acct.id]);
        await this.hub.invoke('SubscribePositions', [acct.id]);
        logger.info(`Subscribed to account ${acct.name} (${acct.id})`);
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

    let success = true;
    let closedCount = 0;

    for (let attempt = 1; attempt <= 3; attempt++) {
      try {
        const resp = await fetchWithTimeout(`${REST_BASE}/Position/close`, {
          method: 'POST',
          headers: this.authHeaders(),
          body: JSON.stringify({ accountId }),
        }, 10000);

        if (resp.ok) {
          closedCount = openPositions.length;
          logger.warn(`Flatten SUCCESS on account ${accountId} — ${closedCount} position(s) closed`);
          return { success: true, closedCount };
        } else {
          const body = await resp.text();
          logger.error(`Flatten attempt ${attempt}/3 FAILED: HTTP ${resp.status} — ${body}`);
          if (attempt < 3) await sleep(2000);
        }
      } catch (err) {
        logger.error(`Flatten attempt ${attempt}/3 EXCEPTION: ${(err as Error).message}`);
        if (attempt < 3) await sleep(2000);
      }
    }

    logEmergency(`FLATTEN FAILED after 3 attempts on account ${accountId} — MANUAL INTERVENTION REQUIRED`);
    success = false;
    return { success, closedCount };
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
    return this.state.connected && this.hub?.state === signalR.HubConnectionState.Connected;
  }

  async stop(): Promise<void> {
    this.stopping = true;
    if (this.reconnectTimer) clearTimeout(this.reconnectTimer);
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
