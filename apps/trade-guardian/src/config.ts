import * as fs from 'fs';
import * as path from 'path';

export type AccountPlatform = 'topstep' | 'tradovate';

export interface AccountConfig {
  name: string;
  accountId: number | null;
  platform: AccountPlatform;   // 'topstep' | 'tradovate' — detection by platform, NOT balance
  accountSize: number;
  mll: number;             // Maximum Loss Limit in dollars (absolute value)
  dailyStopPct: number;    // Flatten when daily loss >= this * mll (e.g. 0.50 = 50%)
  mllBufferPct: number;    // Flatten when balance within this % of MLL (e.g. 0.10 = 10%)
  enabled: boolean;
  // Tradovate-specific (only used when platform === 'tradovate')
  tradovate?: {
    virtual_equity: number;         // HARDCODED 10000 — never read from account
    daily_loss_limit: number;       // $300
    cumulative_alert: number;       // -$2000 → alert
    cumulative_halt: number;        // -$5000 → halt
    max_contracts_mgc: number;      // 1
  };
}

export interface GuardianConfig {
  accounts: AccountConfig[];
  marketCloseWarningMinutes: number;
  marketCloseCT: string;        // "HH:MM" in CT
  heartbeatIntervalMs: number;
  reconnectIntervalMs: number;
  timezone: string;
  logLevel: string;
  dryRun: boolean;
}

const CONFIG_PATH = path.join(__dirname, '..', 'trade-guardian.config.json');
const PROJECTX_REST_BASE = 'https://api.topstepx.com/api';
const PROJECTX_WS_HUB = 'https://rtc.topstepx.com/hubs/user';

function loadConfig(): GuardianConfig {
  if (!fs.existsSync(CONFIG_PATH)) {
    throw new Error(`Config file not found: ${CONFIG_PATH}`);
  }
  const raw = fs.readFileSync(CONFIG_PATH, 'utf-8');
  const parsed = JSON.parse(raw) as GuardianConfig;

  // Validate required fields
  if (!Array.isArray(parsed.accounts) || parsed.accounts.length === 0) {
    throw new Error('Config must have at least one account');
  }
  for (const acct of parsed.accounts) {
    if (!acct.name) throw new Error('Account missing name');
    if (!acct.platform) acct.platform = 'topstep'; // backward-compat default
    if (!['topstep', 'tradovate'].includes(acct.platform)) {
      throw new Error(`Account ${acct.name}: invalid platform '${acct.platform}'`);
    }
    if (acct.mll <= 0) throw new Error(`Account ${acct.name}: mll must be > 0`);
    if (acct.dailyStopPct <= 0 || acct.dailyStopPct > 1) {
      throw new Error(`Account ${acct.name}: dailyStopPct must be 0-1`);
    }
  }

  return parsed;
}

function requireEnv(key: string): string {
  const val = process.env[key];
  if (!val || val.trim() === '') {
    throw new Error(`Required environment variable ${key} is not set`);
  }
  return val.trim();
}

export const config = loadConfig();
export const USERNAME = requireEnv('PROJECTX_USERNAME');
export const API_KEY = requireEnv('PROJECTX_API_KEY');
export const REST_BASE = PROJECTX_REST_BASE;
export const WS_HUB = PROJECTX_WS_HUB;
