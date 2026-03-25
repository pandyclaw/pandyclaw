import { toPng, toSvg } from "html-to-image";

export interface ExportOptions {
  /** Output format */
  format?: "png" | "svg";
  /** Pixel ratio for PNG (default 2 for retina) */
  pixelRatio?: number;
  /** Background color (default transparent) */
  backgroundColor?: string;
  /** Width override */
  width?: number;
  /** Height override */
  height?: number;
}

/**
 * Export a DOM element as a PNG or SVG data URL.
 * Useful for generating static images for Discord, YouTube thumbnails, social sharing.
 */
export async function exportImage(
  element: HTMLElement,
  options: ExportOptions = {},
): Promise<string> {
  const { format = "png", pixelRatio = 2, backgroundColor, width, height } = options;

  const config = {
    pixelRatio,
    backgroundColor,
    width,
    height,
    cacheBust: true,
  };

  if (format === "svg") {
    return toSvg(element, config);
  }
  return toPng(element, config);
}

/**
 * Export and trigger a browser download of the visual.
 */
export async function downloadImage(
  element: HTMLElement,
  filename: string,
  options: ExportOptions = {},
): Promise<void> {
  const dataUrl = await exportImage(element, options);
  const link = document.createElement("a");
  link.download = filename;
  link.href = dataUrl;
  link.click();
}
