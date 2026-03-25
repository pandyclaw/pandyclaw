interface RateLimitEntry {
  count: number;
  resetAt: number;
}

export function createRateLimiter(opts: { windowMs: number; max: number }): {
  check: (key: string) => { allowed: boolean; remaining: number; retryAfterMs: number };
} {
  const store = new Map<string, RateLimitEntry>();

  // Periodic cleanup to prevent memory leaks
  setInterval(() => {
    const now = Date.now();
    for (const [key, entry] of store) {
      if (now >= entry.resetAt) {
        store.delete(key);
      }
    }
  }, opts.windowMs).unref();

  return {
    check(key: string) {
      const now = Date.now();
      const entry = store.get(key);

      if (!entry || now >= entry.resetAt) {
        store.set(key, { count: 1, resetAt: now + opts.windowMs });
        return { allowed: true, remaining: opts.max - 1, retryAfterMs: 0 };
      }

      if (entry.count >= opts.max) {
        return {
          allowed: false,
          remaining: 0,
          retryAfterMs: entry.resetAt - now,
        };
      }

      entry.count++;
      return {
        allowed: true,
        remaining: opts.max - entry.count,
        retryAfterMs: 0,
      };
    },
  };
}
