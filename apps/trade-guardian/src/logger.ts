import * as winston from 'winston';
import DailyRotateFile from 'winston-daily-rotate-file';
import * as path from 'path';
import * as fs from 'fs';

const LOG_DIR = path.join(__dirname, '..', 'logs');
if (!fs.existsSync(LOG_DIR)) {
  fs.mkdirSync(LOG_DIR, { recursive: true });
}

const { combine, timestamp, printf, colorize, errors } = winston.format;

const logFormat = printf(({ level, message, timestamp: ts, stack }) => {
  const base = `${ts} [${level.toUpperCase().padEnd(8)}] ${message}`;
  return stack ? `${base}\n${stack}` : base;
});

const fileTransport = new DailyRotateFile({
  filename: path.join(LOG_DIR, 'guardian-%DATE%.log'),
  datePattern: 'YYYY-MM-DD',
  maxFiles: '30d',
  maxSize: '20m',
  zippedArchive: true,
  format: combine(timestamp(), errors({ stack: true }), logFormat),
});

const consoleTransport = new winston.transports.Console({
  format: combine(
    colorize({ all: true }),
    timestamp({ format: 'HH:mm:ss' }),
    errors({ stack: true }),
    logFormat
  ),
});

export const logger = winston.createLogger({
  level: process.env['LOG_LEVEL'] || 'info',
  transports: [fileTransport, consoleTransport],
  exitOnError: false,
});

// Convenience methods for severity levels used in guardian
export function logCritical(msg: string, meta?: Record<string, unknown>): void {
  logger.error(`[CRITICAL] ${msg}`, meta);
}

export function logEmergency(msg: string, meta?: Record<string, unknown>): void {
  logger.error(`[EMERGENCY] ${msg}`, meta);
}

export function logFlatten(
  accountName: string,
  trigger: string,
  positionsClosed: number,
  pnlAtClose: number,
  dryRun: boolean
): void {
  const mode = dryRun ? '[DRY-RUN] ' : '';
  logger.warn(
    `${mode}FLATTEN EXECUTED | account=${accountName} | trigger=${trigger} | positions_closed=${positionsClosed} | pnl_at_close=${pnlAtClose.toFixed(2)}`
  );
}
