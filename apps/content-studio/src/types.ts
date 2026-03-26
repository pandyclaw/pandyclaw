export type Platform = 'youtube' | 'youtube-short' | 'instagram' | 'tiktok' | 'appstore';
export type AspectRatio = '16:9' | '9:16' | '1:1';

export interface AudioSegment { id: string; text: string; voice: string; path: string; durationSec: number }
export interface ImageAsset { id: string; path: string; width: number; height: number; type: string }
export interface VideoConfig { width: number; height: number; fps: number; format: 'mp4' }

export interface ContentPackage {
  id: string; created: string; type: string; topic: string;
  scripts: string[]; audio: AudioSegment[]; images: ImageAsset[];
  video?: string; metadata: Record<string, unknown>; outputDir: string;
}

export interface AppStoreScreenshot {
  app: string; feature: string; deviceSize: '6.7' | '6.1';
  width: number; height: number; path: string;
}

export const DEVICE_SIZES = {
  '6.7': { w: 1290, h: 2796 },
  '6.1': { w: 1179, h: 2556 },
} as const;

export const VIDEO_PRESETS = {
  'youtube-long': { width: 1920, height: 1080, fps: 30, format: 'mp4' as const },
  'youtube-short': { width: 1080, height: 1920, fps: 30, format: 'mp4' as const },
  'social-square': { width: 1080, height: 1080, fps: 30, format: 'mp4' as const },
} as const;
