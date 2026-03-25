const stores = new Map<string, Map<string, { count: number; reset: number }>>();

export function createRateLimiter(opts: { windowMs?: number; max?: number; name?: string } = {}) {
  const windowMs = opts.windowMs ?? 60_000;
  const max = opts.max ?? 10;
  const name = opts.name ?? "default";

  if (!stores.has(name)) stores.set(name, new Map());
  const store = stores.get(name)!;

  return {
    check(key: string): { allowed: boolean; remaining: number; retryAfterMs: number } {
      const now = Date.now();
      const entry = store.get(key);
      if (!entry || now > entry.reset) {
        store.set(key, { count: 1, reset: now + windowMs });
        return { allowed: true, remaining: max - 1, retryAfterMs: 0 };
      }
      entry.count++;
      const allowed = entry.count <= max;
      return {
        allowed,
        remaining: Math.max(0, max - entry.count),
        retryAfterMs: allowed ? 0 : entry.reset - now,
      };
    },
  };
}
