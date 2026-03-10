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
exports.ProjectXClient = void 0;
const signalR = __importStar(require("@microsoft/signalr"));
const logger_1 = require("./logger");
const config_1 = require("./config");
class ProjectXClient {
    token = null;
    hub = null;
    reconnectTimer = null;
    onUpdate;
    stopping = false;
    state = {
        positions: new Map(),
        balances: new Map(),
        accounts: [],
        connected: false,
        lastUpdate: null,
    };
    constructor(onUpdate) {
        this.onUpdate = onUpdate;
    }
    /* ── Auth ── */
    async authenticate() {
        logger_1.logger.info(`Authenticating with ProjectX REST API...`);
        const url = `${config_1.REST_BASE}/Auth/loginKey`;
        const USERNAME = process.env['PROJECTX_USERNAME'];
        const API_KEY = process.env['PROJECTX_API_KEY'];
        const resp = await fetchWithTimeout(url, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ userName: USERNAME, apiKey: API_KEY }),
        }, 15000);
        if (!resp.ok) {
            throw new Error(`Auth failed: HTTP ${resp.status} ${await resp.text()}`);
        }
        const data = await resp.json();
        // Handle various response shapes
        const token = data.token ?? data.jwt ?? data.data?.token;
        if (!token) {
            throw new Error(`Auth response missing token: ${JSON.stringify(data)}`);
        }
        this.token = token;
        logger_1.logger.info('Authentication successful — JWT acquired');
    }
    /* ── Fetch accounts ── */
    async fetchAccounts() {
        this.requireAuth();
        const resp = await fetchWithTimeout(`${config_1.REST_BASE}/Account/search`, {
            method: 'POST',
            headers: this.authHeaders(),
            body: JSON.stringify({ onlyActiveAccounts: true }),
        }, 10000);
        if (!resp.ok)
            throw new Error(`Fetch accounts failed: ${resp.status}`);
        const data = await resp.json();
        const accounts = data.accounts ?? [];
        this.state.accounts = accounts;
        logger_1.logger.info(`Found ${accounts.length} active account(s): ${accounts.map(a => a.name).join(', ')}`);
        return accounts;
    }
    /* ── WebSocket (SignalR) ── */
    async connectWebSocket() {
        this.requireAuth();
        logger_1.logger.info('Connecting to ProjectX User Hub (SignalR)...');
        this.hub = new signalR.HubConnectionBuilder()
            .withUrl(config_1.WS_HUB, {
            accessTokenFactory: () => this.token,
            transport: signalR.HttpTransportType.WebSockets,
        })
            .withAutomaticReconnect({
            nextRetryDelayInMilliseconds: () => config_1.config.reconnectIntervalMs,
        })
            .configureLogging(signalR.LogLevel.Warning)
            .build();
        // Position updates
        this.hub.on('GotPosition', (data) => {
            try {
                const positions = Array.isArray(data) ? data : [data];
                for (const pos of positions) {
                    if (!this.state.positions.has(pos.accountId)) {
                        this.state.positions.set(pos.accountId, []);
                    }
                    const existing = this.state.positions.get(pos.accountId);
                    const idx = existing.findIndex(p => p.id === pos.id);
                    if (pos.netQty === 0) {
                        // Closed position — remove
                        if (idx !== -1)
                            existing.splice(idx, 1);
                    }
                    else {
                        if (idx !== -1)
                            existing[idx] = pos;
                        else
                            existing.push(pos);
                    }
                }
                this.state.lastUpdate = new Date();
                this.onUpdate(this.state);
            }
            catch (err) {
                logger_1.logger.error('Error processing position update', { err });
            }
        });
        // Balance updates
        this.hub.on('GotAccount', (data) => {
            try {
                this.state.balances.set(data.accountId, data);
                this.state.lastUpdate = new Date();
                this.onUpdate(this.state);
            }
            catch (err) {
                logger_1.logger.error('Error processing balance update', { err });
            }
        });
        // Reconnection events
        this.hub.onreconnecting((err) => {
            this.state.connected = false;
            (0, logger_1.logCritical)(`WebSocket disconnected — reconnecting... (${err?.message ?? 'unknown'})`);
            this.onUpdate(this.state);
        });
        this.hub.onreconnected(() => {
            this.state.connected = true;
            logger_1.logger.warn('WebSocket reconnected — resuming monitoring');
            this.onUpdate(this.state);
        });
        this.hub.onclose((err) => {
            this.state.connected = false;
            if (!this.stopping) {
                (0, logger_1.logCritical)(`WebSocket CLOSED unexpectedly: ${err?.message ?? 'unknown'} — scheduling reconnect`);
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
                logger_1.logger.info(`Subscribed to account ${acct.name} (${acct.id})`);
            }
            catch (err) {
                (0, logger_1.logCritical)(`Failed to subscribe to account ${acct.id}`, { err });
            }
        }
        logger_1.logger.info('WebSocket connected and subscriptions active');
    }
    scheduleReconnect() {
        if (this.stopping || this.reconnectTimer)
            return;
        this.reconnectTimer = setTimeout(async () => {
            this.reconnectTimer = null;
            try {
                // Re-auth in case token expired
                await this.authenticate();
                await this.connectWebSocket();
            }
            catch (err) {
                (0, logger_1.logCritical)(`Reconnect attempt failed: ${err.message} — retrying in ${config_1.config.reconnectIntervalMs}ms`);
                this.scheduleReconnect();
            }
        }, config_1.config.reconnectIntervalMs);
    }
    /* ── Flatten Positions ── */
    async flattenAccount(accountId, dryRun) {
        this.requireAuth();
        const positions = this.state.positions.get(accountId) ?? [];
        const openPositions = positions.filter(p => p.netQty !== 0);
        if (openPositions.length === 0) {
            logger_1.logger.info(`flattenAccount(${accountId}): no open positions — nothing to do`);
            return { success: true, closedCount: 0 };
        }
        logger_1.logger.warn(`Flattening ${openPositions.length} position(s) on account ${accountId}${dryRun ? ' [DRY-RUN — no actual orders]' : ''}`);
        if (dryRun) {
            logger_1.logger.warn(`[DRY-RUN] Would close ${openPositions.length} position(s) on account ${accountId}`);
            return { success: true, closedCount: openPositions.length };
        }
        let success = true;
        let closedCount = 0;
        for (let attempt = 1; attempt <= 3; attempt++) {
            try {
                const resp = await fetchWithTimeout(`${config_1.REST_BASE}/Position/close`, {
                    method: 'POST',
                    headers: this.authHeaders(),
                    body: JSON.stringify({ accountId }),
                }, 10000);
                if (resp.ok) {
                    closedCount = openPositions.length;
                    logger_1.logger.warn(`Flatten SUCCESS on account ${accountId} — ${closedCount} position(s) closed`);
                    return { success: true, closedCount };
                }
                else {
                    const body = await resp.text();
                    logger_1.logger.error(`Flatten attempt ${attempt}/3 FAILED: HTTP ${resp.status} — ${body}`);
                    if (attempt < 3)
                        await sleep(2000);
                }
            }
            catch (err) {
                logger_1.logger.error(`Flatten attempt ${attempt}/3 EXCEPTION: ${err.message}`);
                if (attempt < 3)
                    await sleep(2000);
            }
        }
        (0, logger_1.logEmergency)(`FLATTEN FAILED after 3 attempts on account ${accountId} — MANUAL INTERVENTION REQUIRED`);
        success = false;
        return { success, closedCount };
    }
    /* ── Helpers ── */
    requireAuth() {
        if (!this.token)
            throw new Error('Not authenticated — call authenticate() first');
    }
    authHeaders() {
        return {
            'Content-Type': 'application/json',
            'Authorization': `Bearer ${this.token}`,
        };
    }
    isConnected() {
        return this.state.connected && this.hub?.state === signalR.HubConnectionState.Connected;
    }
    async stop() {
        this.stopping = true;
        if (this.reconnectTimer)
            clearTimeout(this.reconnectTimer);
        try {
            await this.hub?.stop();
        }
        catch {
            // ignore
        }
    }
}
exports.ProjectXClient = ProjectXClient;
/* ── Utilities ── */
async function fetchWithTimeout(url, options, timeoutMs) {
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), timeoutMs);
    try {
        return await fetch(url, { ...options, signal: controller.signal });
    }
    finally {
        clearTimeout(timer);
    }
}
function sleep(ms) {
    return new Promise(resolve => setTimeout(resolve, ms));
}
//# sourceMappingURL=projectx-client.js.map