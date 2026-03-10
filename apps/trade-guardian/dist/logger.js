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
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.logger = void 0;
exports.logCritical = logCritical;
exports.logEmergency = logEmergency;
exports.logFlatten = logFlatten;
const winston = __importStar(require("winston"));
const winston_daily_rotate_file_1 = __importDefault(require("winston-daily-rotate-file"));
const path = __importStar(require("path"));
const fs = __importStar(require("fs"));
const LOG_DIR = path.join(__dirname, '..', 'logs');
if (!fs.existsSync(LOG_DIR)) {
    fs.mkdirSync(LOG_DIR, { recursive: true });
}
const { combine, timestamp, printf, colorize, errors } = winston.format;
const logFormat = printf(({ level, message, timestamp: ts, stack }) => {
    const base = `${ts} [${level.toUpperCase().padEnd(8)}] ${message}`;
    return stack ? `${base}\n${stack}` : base;
});
const fileTransport = new winston_daily_rotate_file_1.default({
    filename: path.join(LOG_DIR, 'guardian-%DATE%.log'),
    datePattern: 'YYYY-MM-DD',
    maxFiles: '30d',
    maxSize: '20m',
    zippedArchive: true,
    format: combine(timestamp(), errors({ stack: true }), logFormat),
});
const consoleTransport = new winston.transports.Console({
    format: combine(colorize({ all: true }), timestamp({ format: 'HH:mm:ss' }), errors({ stack: true }), logFormat),
});
exports.logger = winston.createLogger({
    level: process.env['LOG_LEVEL'] || 'info',
    transports: [fileTransport, consoleTransport],
    exitOnError: false,
});
// Convenience methods for severity levels used in guardian
function logCritical(msg, meta) {
    exports.logger.error(`[CRITICAL] ${msg}`, meta);
}
function logEmergency(msg, meta) {
    exports.logger.error(`[EMERGENCY] ${msg}`, meta);
}
function logFlatten(accountName, trigger, positionsClosed, pnlAtClose, dryRun) {
    const mode = dryRun ? '[DRY-RUN] ' : '';
    exports.logger.warn(`${mode}FLATTEN EXECUTED | account=${accountName} | trigger=${trigger} | positions_closed=${positionsClosed} | pnl_at_close=${pnlAtClose.toFixed(2)}`);
}
//# sourceMappingURL=logger.js.map