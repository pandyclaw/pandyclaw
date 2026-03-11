import { logger, logCritical } from './logger';
import { config, USERNAME } from './config';
import { ProjectXClient } from './projectx-client';
import { Guardian } from './guardian';

const STARTUP_TIMEOUT_MS = 30_000;

async function main(): Promise<void> {
  logger.info('═══════════════════════════════════════════════════════');
  logger.info('  TRADE GUARDIAN — Dead Man\'s Switch v1.0.0');
  logger.info(`  User: ${USERNAME}`);
  logger.info(`  Accounts: ${config.accounts.filter(a => a.enabled).length} enabled`);
  logger.info(`  Market close CT: ${config.marketCloseCT}`);
  logger.info(`  Dry run: ${config.dryRun}`);
  logger.info('═══════════════════════════════════════════════════════');

  if (config.dryRun) {
    logger.warn('⚠️  DRY-RUN MODE — no actual flatten orders will be sent');
  }

  const client = new ProjectXClient((_state) => {
    // State updated — guardian picks it up in its interval
  });

  const guardian = new Guardian(client);

  // Graceful shutdown
  let shuttingDown = false;
  async function shutdown(signal: string): Promise<void> {
    if (shuttingDown) return;
    shuttingDown = true;
    logger.warn(`Received ${signal} — shutting down guardian`);
    guardian.stop();
    await client.stop();
    logger.info('Trade Guardian stopped cleanly');
    process.exit(0);
  }

  process.on('SIGTERM', () => void shutdown('SIGTERM'));
  process.on('SIGINT', () => void shutdown('SIGINT'));
  process.on('uncaughtException', (err) => {
    logCritical(`Uncaught exception: ${err.message}\n${err.stack}`);
    // Don't exit — LaunchAgent KeepAlive will restart if needed
  });
  process.on('unhandledRejection', (reason) => {
    logCritical(`Unhandled rejection: ${String(reason)}`);
  });

  // Startup with timeout
  const startupPromise = async (): Promise<void> => {
    // 1. Authenticate
    try {
      await client.authenticate();
    } catch (err) {
      throw new Error(`Authentication failed: ${(err as Error).message}`);
    }

    // 2. Fetch accounts
    try {
      await client.fetchAccounts();
    } catch (err) {
      // Non-fatal — accounts may come via WebSocket
      logger.warn(`Could not pre-fetch accounts: ${(err as Error).message}`);
    }

    // 3. Connect WebSocket (with REST fallback)
    try {
      await client.connectWebSocket();
    } catch (err) {
      logger.warn(`WebSocket connection failed: ${(err as Error).message} — falling back to REST polling`);
      client.startRestPolling(10000);
    }

    // If WebSocket connects but drops, also start REST polling as backup
    // The guardian heartbeat will show 'ok' as long as REST polling works
    if (!client.isConnected()) {
      logger.warn('WebSocket not connected after start — enabling REST polling fallback');
      client.startRestPolling(10000);
    }

    // 4. Start guardian monitoring
    guardian.start();

    logger.info('Trade Guardian is ACTIVE — monitoring all enabled accounts');
  };

  const timeoutPromise = new Promise<never>((_, reject) => {
    setTimeout(() => reject(new Error(`Startup timed out after ${STARTUP_TIMEOUT_MS}ms`)), STARTUP_TIMEOUT_MS);
  });

  try {
    await Promise.race([startupPromise(), timeoutPromise]);
  } catch (err) {
    logCritical(`STARTUP FAILURE: ${(err as Error).message}`);
    // Write degraded heartbeat and exit — LaunchAgent will restart
    process.exit(1);
  }

  // Keep alive — process runs indefinitely
  logger.info('Guardian is running. Press Ctrl+C to stop.');
}

// Entry
main().catch((err: unknown) => {
  const msg = err instanceof Error ? err.message : String(err);
  logCritical(`Fatal error in main: ${msg}`);
  process.exit(1);
});
