export function stripHtml(input: string): string {
  // Remove all HTML tags
  let result = input.replace(/<[^>]*>/g, "");

  // Decode common HTML entities
  result = result
    .replace(/&amp;/g, "&")
    .replace(/&lt;/g, "<")
    .replace(/&gt;/g, ">")
    .replace(/&quot;/g, '"')
    .replace(/&#39;/g, "'")
    .replace(/&apos;/g, "'");

  // Trim whitespace
  return result.trim();
}
