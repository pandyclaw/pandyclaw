export async function shareContent({
  title,
  text,
  url,
}: {
  title?: string;
  text?: string;
  url?: string;
}): Promise<'shared' | 'fallback' | 'cancelled'> {
  if (navigator.share && navigator.canShare?.({ title, text, url })) {
    try {
      await navigator.share({ title, text, url });
      return 'shared';
    } catch (e) {
      if ((e as Error).name === 'AbortError') return 'cancelled';
    }
  }
  // Fallback: copy to clipboard
  if (navigator.clipboard && url) {
    await navigator.clipboard.writeText(url);
    return 'fallback';
  }
  return 'fallback';
}
