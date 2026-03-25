export interface Voice {
  id: string;
  name: string;
  language: string;
  gender: "male" | "female" | "neutral";
  engine: "browser" | "edge-tts";
}

export interface TTSConfig {
  /** TTS engine to use */
  engine: "browser" | "edge-tts";
  /** Voice ID or name */
  voice?: string;
  /** Speech rate (0.5 - 2.0, default 1.0) */
  rate?: number;
  /** Pitch adjustment (-50 to +50 Hz, default 0) */
  pitch?: number;
  /** Volume (0 - 1, default 1) */
  volume?: number;
}

export interface GenerateOptions {
  /** Text to convert to speech */
  text: string;
  /** Voice ID (default: en-US-AriaNeural) */
  voice?: string;
  /** Speech rate (default: 1.0) */
  rate?: number;
  /** Output file path for the MP3 */
  outputPath: string;
}

export interface AudioPlayerProps {
  /** Audio source URL or file path */
  src: string;
  /** Show speed control (default true) */
  showSpeedControl?: boolean;
  /** Available playback speeds */
  speeds?: number[];
  /** Compact mode — just a small play button */
  compact?: boolean;
  /** Additional CSS class */
  className?: string;
}

export interface ListenButtonProps {
  /** Text to speak (browser TTS) or audio URL */
  text?: string;
  /** Pre-generated audio URL (takes priority over text) */
  audioUrl?: string;
  /** Voice for browser TTS */
  voice?: string;
  /** Speech rate */
  rate?: number;
  /** Button size in px */
  size?: number;
  /** Additional CSS class */
  className?: string;
}
