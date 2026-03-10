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
exports.WS_HUB = exports.REST_BASE = exports.API_KEY = exports.USERNAME = exports.config = void 0;
const fs = __importStar(require("fs"));
const path = __importStar(require("path"));
const CONFIG_PATH = path.join(__dirname, '..', 'trade-guardian.config.json');
const PROJECTX_REST_BASE = 'https://api.topstepx.com/api';
const PROJECTX_WS_HUB = 'https://rtc.topstepx.com/hubs/user';
function loadConfig() {
    if (!fs.existsSync(CONFIG_PATH)) {
        throw new Error(`Config file not found: ${CONFIG_PATH}`);
    }
    const raw = fs.readFileSync(CONFIG_PATH, 'utf-8');
    const parsed = JSON.parse(raw);
    // Validate required fields
    if (!Array.isArray(parsed.accounts) || parsed.accounts.length === 0) {
        throw new Error('Config must have at least one account');
    }
    for (const acct of parsed.accounts) {
        if (!acct.name)
            throw new Error('Account missing name');
        if (acct.mll <= 0)
            throw new Error(`Account ${acct.name}: mll must be > 0`);
        if (acct.dailyStopPct <= 0 || acct.dailyStopPct > 1) {
            throw new Error(`Account ${acct.name}: dailyStopPct must be 0-1`);
        }
    }
    return parsed;
}
function requireEnv(key) {
    const val = process.env[key];
    if (!val || val.trim() === '') {
        throw new Error(`Required environment variable ${key} is not set`);
    }
    return val.trim();
}
exports.config = loadConfig();
exports.USERNAME = requireEnv('PROJECTX_USERNAME');
exports.API_KEY = requireEnv('PROJECTX_API_KEY');
exports.REST_BASE = PROJECTX_REST_BASE;
exports.WS_HUB = PROJECTX_WS_HUB;
//# sourceMappingURL=config.js.map