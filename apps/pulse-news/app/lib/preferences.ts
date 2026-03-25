// Preference learning functions for Pulse News feed personalization

/**
 * Update topic weights based on swipe direction.
 * Right swipe: +0.1 (user likes this category)
 * Left swipe: -0.05 (mild negative signal)
 * Weights are clamped to [0, 1].
 */
export function updateWeights(
  weights: Record<string, number>,
  topics: string[],
  swipeDirection: "left" | "right"
): Record<string, number> {
  const updated = { ...weights };
  const delta = swipeDirection === "right" ? 0.1 : -0.05;

  for (const topic of topics) {
    const current = updated[topic] ?? 0.5;
    updated[topic] = Math.min(1, Math.max(0, current + delta));
  }

  return updated;
}

/**
 * Sort cards by preference weights (highest weight first).
 * Adds randomization factor for discovery — cards with lower weights
 * still have a chance to appear higher in the feed.
 */
export function sortCardsByPreference<T extends { category: string }>(
  cards: T[],
  weights: Record<string, number>
): T[] {
  return [...cards].sort((a, b) => {
    const weightA = weights[a.category] ?? 0.5;
    const weightB = weights[b.category] ?? 0.5;

    // Add random jitter (0 to 0.15) for discovery
    const jitterA = Math.random() * 0.15;
    const jitterB = Math.random() * 0.15;

    return weightB + jitterB - (weightA + jitterA);
  });
}

/**
 * Initialize default weights — all topics start at 0.5.
 */
export function initializeWeights(
  topicIds: string[]
): Record<string, number> {
  const weights: Record<string, number> = {};
  for (const id of topicIds) {
    weights[id] = 0.5;
  }
  return weights;
}
