export interface AccountConfig {
    name: string;
    accountId: number | null;
    accountSize: number;
    mll: number;
    dailyStopPct: number;
    mllBufferPct: number;
    enabled: boolean;
}
export interface GuardianConfig {
    accounts: AccountConfig[];
    marketCloseWarningMinutes: number;
    marketCloseCT: string;
    heartbeatIntervalMs: number;
    reconnectIntervalMs: number;
    timezone: string;
    logLevel: string;
    dryRun: boolean;
}
export declare const config: GuardianConfig;
export declare const USERNAME: string;
export declare const API_KEY: string;
export declare const REST_BASE = "https://api.topstepx.com/api";
export declare const WS_HUB = "https://rtc.topstepx.com/hubs/user";
//# sourceMappingURL=config.d.ts.map