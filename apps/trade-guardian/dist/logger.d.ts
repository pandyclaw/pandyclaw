import * as winston from 'winston';
export declare const logger: winston.Logger;
export declare function logCritical(msg: string, meta?: Record<string, unknown>): void;
export declare function logEmergency(msg: string, meta?: Record<string, unknown>): void;
export declare function logFlatten(accountName: string, trigger: string, positionsClosed: number, pnlAtClose: number, dryRun: boolean): void;
//# sourceMappingURL=logger.d.ts.map