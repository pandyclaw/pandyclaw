/**
 * AI-powered review response generation via Claude API.
 * Falls back to template generation if API key not set.
 */

const ANTHROPIC_KEY = process.env["ANTHROPIC_API_KEY"] || "";

export async function generateAIResponse(
  reviewText: string,
  rating: number,
  businessName: string,
  tone: string,
): Promise<{ response: string; source: "ai" | "template" } | null> {
  if (!ANTHROPIC_KEY) return null; // caller falls back to templates

  const sentiment = rating >= 4 ? "positive" : rating === 3 ? "neutral" : "negative";
  const prompt = [
    "You are a review response writer for a business called " + businessName + ".",
    "Write a " + tone + " response to this " + sentiment + " " + rating + "-star review:",
    "",
    "\"" + reviewText.slice(0, 500) + "\"",
    "",
    "Requirements:",
    "- 2-4 sentences",
    "- Acknowledge specific details from the review",
    "- " + tone + " tone",
    "- If negative: apologize sincerely, offer to make it right",
    "- If positive: thank them specifically for what they mentioned",
    "- Do NOT use generic phrases like \"your feedback means a lot\"",
    "- Sound human, not corporate",
  ].join("\n");

  try {
    const res = await fetch("https://api.anthropic.com/v1/messages", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "x-api-key": ANTHROPIC_KEY,
        "anthropic-version": "2023-06-01",
      },
      body: JSON.stringify({
        model: "claude-sonnet-4-20250514",
        max_tokens: 300,
        messages: [{ role: "user", content: prompt }],
      }),
    });

    if (!res.ok) return null;
    const data = await res.json() as { content?: { text?: string }[] };
    const text = data.content?.[0]?.text?.trim();
    if (!text) return null;
    return { response: text, source: "ai" };
  } catch {
    return null; // caller falls back to templates
  }
}
