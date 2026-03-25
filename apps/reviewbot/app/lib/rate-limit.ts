interface RateLimitEntry {
  timestamps: number[];
}

export function createRateLimiter(opts: { windowMs: number; max: number }) {
  const store = new Map<string, RateLimitEntry>();

  function cleanup(now: number) {
    const cutoff = now - opts.windowMs;
    for (const [key, entry] of store) {
      entry.timestamps = entry.timestamps.filter((t) => t > cutoff);
      if (entry.timestamps.length === 0) {
        store.delete(key);
      }
    }
  }

  function check(key: string): {
    allowed: boolean;
    remaining: number;
    retryAfterMs: number;
  } {
    const now = Date.now();
    cleanup(now);

    const cutoff = now - opts.windowMs;
    const entry = store.get(key) || { timestamps: [] };
    entry.timestamps = entry.timestamps.filter((t) => t > cutoff);

    if (entry.timestamps.length >= opts.max) {
      const oldestInWindow = entry.timestamps[0];
      const retryAfterMs = oldestInWindow + opts.windowMs - now;
      return {
        allowed: false,
        remaining: 0,
        retryAfterMs: Math.max(retryAfterMs, 0),
      };
    }

    entry.timestamps.push(now);
    store.set(key, entry);

    return {
      allowed: true,
      remaining: opts.max - entry.timestamps.length,
      retryAfterMs: 0,
    };
  }

  return { check };
}
