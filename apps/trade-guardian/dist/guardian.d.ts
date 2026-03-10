import { ProjectXClient } from './projectx-client';
export type TriggerType = 'MARKET_CLOSE' | 'DAILY_LOSS_STOP' | 'MLL_PROXIMITY';
interface FlattenEvent {
    timestamp: string;
    accountId: number;
    accountName: string;
    trigger: TriggerType;
    reason: string;
    dryRun: boolean;
}
export declare class Guardian {
    private client;
    private heartbeatInterval;
    private monitorInterval;
    private flattenedThisSession;
    private flattenLog;
    constructor(client: ProjectXClient);
    start(): void;
    stop(): void;
    private writeHeartbeat;
    private runSafetyChecks;
    private checkMarketClose;
    private resolveAccountId;
    private executeFlatten;
    getFlattenLog(): FlattenEvent[];
}
export {};
//# sourceMappingURL=guardian.d.ts.map