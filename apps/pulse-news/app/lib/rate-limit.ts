// Reusable in-memory rate limiter with sliding window

interface RateLimitEntry {
  timestamps: number[];
}

const MAX_STORE_SIZE = 10_000; // Cap to prevent memory exhaustion via IP spoofing

export function createRateLimiter(opts: { windowMs: number; max: number }) {
  const store = new Map<string, RateLimitEntry>();

  // Clean up expired entries every 60 seconds
  const cleanupInterval = setInterval(() => {
    const now = Date.now();
    for (const [key, entry] of store) {
      entry.timestamps = entry.timestamps.filter(
        (ts) => now - ts < opts.windowMs
      );
      if (entry.timestamps.length === 0) {
        store.delete(key);
      }
    }
  }, 60_000);

  // Allow garbage collection if the module is unloaded
  if (typeof cleanupInterval === "object" && "unref" in cleanupInterval) {
    cleanupInterval.unref();
  }

  return {
    check(key: string): { allowed: boolean; remaining: number } {
      const now = Date.now();
      const entry = store.get(key) ?? { timestamps: [] };

      // Remove timestamps outside the window
      entry.timestamps = entry.timestamps.filter(
        (ts) => now - ts < opts.windowMs
      );

      if (entry.timestamps.length >= opts.max) {
        store.set(key, entry);
        return { allowed: false, remaining: 0 };
      }

      // Evict oldest entries if store is at capacity
      if (store.size >= MAX_STORE_SIZE && !store.has(key)) {
        const oldestKey = store.keys().next().value;
        if (oldestKey !== undefined) {
          store.delete(oldestKey);
        }
      }

      entry.timestamps.push(now);
      store.set(key, entry);
      return { allowed: true, remaining: opts.max - entry.timestamps.length };
    },
  };
}
