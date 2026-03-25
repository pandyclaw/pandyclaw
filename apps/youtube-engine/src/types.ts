export type ChannelType = 'market-pulse' | 'ai-decoded' | 'side-hustle' | 'tech-quick';

export interface ScriptSection {
  id: string;
  type: 'hook' | 'intro' | 'section' | 'stat' | 'cta' | 'outro';
  title: string;
  content: string;
  duration_estimate_sec: number;
  visual_note?: string;
}

export interface VideoScript {
  channel: ChannelType;
  topic: string;
  title: string;
  sections: ScriptSection[];
  total_duration_sec: number;
}

export interface AudioFile { section_id: string; path: string; duration_sec: number }
export interface VisualFile { section_id: string; path: string; type: 'title' | 'header' | 'stat' | 'quote' }

export interface VideoMetadata {
  title: string;
  description: string;
  tags: string[];
  hashtags: string[];
  category: string;
  thumbnail_text: string;
}

export interface TimelineEntry {
  start_sec: number;
  end_sec: number;
  section_id: string;
  audio_file: string | null;
  visual_file: string | null;
}

export interface ContentPackage {
  id: string;
  created: string;
  channel: ChannelType;
  topic: string;
  script: VideoScript;
  metadata: VideoMetadata;
  audio_files: AudioFile[];
  visual_files: VisualFile[];
  thumbnail: string;
  timeline: TimelineEntry[];
  output_dir: string;
}
