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
export interface LiveState {
    positions: Map<number, Position[]>;
    balances: Map<number, Balance>;
    accounts: AccountInfo[];
    connected: boolean;
    lastUpdate: Date | null;
}
type StateUpdateCallback = (state: LiveState) => void;
export declare class ProjectXClient {
    private token;
    private hub;
    private reconnectTimer;
    private onUpdate;
    private stopping;
    state: LiveState;
    constructor(onUpdate: StateUpdateCallback);
    authenticate(): Promise<void>;
    fetchAccounts(): Promise<AccountInfo[]>;
    connectWebSocket(): Promise<void>;
    private scheduleReconnect;
    flattenAccount(accountId: number, dryRun: boolean): Promise<{
        success: boolean;
        closedCount: number;
    }>;
    private requireAuth;
    private authHeaders;
    isConnected(): boolean;
    stop(): Promise<void>;
}
export {};
//# sourceMappingURL=projectx-client.d.ts.map