"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
const logger_1 = require("./logger");
const config_1 = require("./config");
const projectx_client_1 = require("./projectx-client");
const guardian_1 = require("./guardian");
const STARTUP_TIMEOUT_MS = 30_000;
async function main() {
    logger_1.logger.info('═══════════════════════════════════════════════════════');
    logger_1.logger.info('  TRADE GUARDIAN — Dead Man\'s Switch v1.0.0');
    logger_1.logger.info(`  User: ${config_1.USERNAME}`);
    logger_1.logger.info(`  Accounts: ${config_1.config.accounts.filter(a => a.enabled).length} enabled`);
    logger_1.logger.info(`  Market close CT: ${config_1.config.marketCloseCT}`);
    logger_1.logger.info(`  Dry run: ${config_1.config.dryRun}`);
    logger_1.logger.info('═══════════════════════════════════════════════════════');
    if (config_1.config.dryRun) {
        logger_1.logger.warn('⚠️  DRY-RUN MODE — no actual flatten orders will be sent');
    }
    const client = new projectx_client_1.ProjectXClient((_state) => {
        // State updated — guardian picks it up in its interval
    });
    const guardian = new guardian_1.Guardian(client);
    // Graceful shutdown
    let shuttingDown = false;
    async function shutdown(signal) {
        if (shuttingDown)
            return;
        shuttingDown = true;
        logger_1.logger.warn(`Received ${signal} — shutting down guardian`);
        guardian.stop();
        await client.stop();
        logger_1.logger.info('Trade Guardian stopped cleanly');
        process.exit(0);
    }
    process.on('SIGTERM', () => void shutdown('SIGTERM'));
    process.on('SIGINT', () => void shutdown('SIGINT'));
    process.on('uncaughtException', (err) => {
        (0, logger_1.logCritical)(`Uncaught exception: ${err.message}\n${err.stack}`);
        // Don't exit — LaunchAgent KeepAlive will restart if needed
    });
    process.on('unhandledRejection', (reason) => {
        (0, logger_1.logCritical)(`Unhandled rejection: ${String(reason)}`);
    });
    // Startup with timeout
    const startupPromise = async () => {
        // 1. Authenticate
        try {
            await client.authenticate();
        }
        catch (err) {
            throw new Error(`Authentication failed: ${err.message}`);
        }
        // 2. Fetch accounts
        try {
            await client.fetchAccounts();
        }
        catch (err) {
            // Non-fatal — accounts may come via WebSocket
            logger_1.logger.warn(`Could not pre-fetch accounts: ${err.message}`);
        }
        // 3. Connect WebSocket
        try {
            await client.connectWebSocket();
        }
        catch (err) {
            throw new Error(`WebSocket connection failed: ${err.message}`);
        }
        // 4. Start guardian monitoring
        guardian.start();
        logger_1.logger.info('Trade Guardian is ACTIVE — monitoring all enabled accounts');
    };
    const timeoutPromise = new Promise((_, reject) => {
        setTimeout(() => reject(new Error(`Startup timed out after ${STARTUP_TIMEOUT_MS}ms`)), STARTUP_TIMEOUT_MS);
    });
    try {
        await Promise.race([startupPromise(), timeoutPromise]);
    }
    catch (err) {
        (0, logger_1.logCritical)(`STARTUP FAILURE: ${err.message}`);
        // Write degraded heartbeat and exit — LaunchAgent will restart
        process.exit(1);
    }
    // Keep alive — process runs indefinitely
    logger_1.logger.info('Guardian is running. Press Ctrl+C to stop.');
}
// Entry
main().catch((err) => {
    const msg = err instanceof Error ? err.message : String(err);
    (0, logger_1.logCritical)(`Fatal error in main: ${msg}`);
    process.exit(1);
});
//# sourceMappingURL=index.js.map