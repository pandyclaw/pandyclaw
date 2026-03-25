import { ChannelType } from '../types';

export interface ChannelTemplate {
  name: string;
  style: string;
  target_duration_sec: number;
  voice: string;
  prompt_prefix: string;
  visual_style: { bg_gradient: [string, string]; accent: string; font_color: string };
}

export const CHANNELS: Record<ChannelType, ChannelTemplate> = {
  'market-pulse': {
    name: 'Market Pulse',
    style: 'data-driven, authoritative, concise',
    target_duration_sec: 240,
    voice: 'en-US-GuyNeural',
    prompt_prefix: 'You are a financial analyst creating a YouTube market recap video script. Be data-driven, cite specific numbers and price levels. Authoritative but accessible tone. No fluff.',
    visual_style: { bg_gradient: ['#0D1B2A', '#1B2838'], accent: '#00B4D8', font_color: '#FFFFFF' },
  },
  'ai-decoded': {
    name: 'AI Decoded',
    style: 'explanatory, enthusiastic, technical-but-accessible',
    target_duration_sec: 360,
    voice: 'en-US-JennyNeural',
    prompt_prefix: 'You are a tech educator creating a YouTube video explaining AI concepts. Make complex topics simple. Use analogies. Enthusiastic but not hype-y.',
    visual_style: { bg_gradient: ['#1A1A2E', '#16213E'], accent: '#84CC16', font_color: '#FAFAFA' },
  },
  'side-hustle': {
    name: 'Side Hustle Signal',
    style: 'practical, motivating, specific dollar amounts',
    target_duration_sec: 240,
    voice: 'en-US-AriaNeural',
    prompt_prefix: 'You are creating a YouTube video about a specific money-making opportunity. Be practical and specific. Include real numbers, time estimates, and step-by-step approach. No vague promises.',
    visual_style: { bg_gradient: ['#1A1A1A', '#2D2D2D'], accent: '#FF6B6B', font_color: '#FFFFFF' },
  },
  'tech-quick': {
    name: 'Tech Quick Takes',
    style: 'fast-paced, punchy, 60-90 seconds max',
    target_duration_sec: 75,
    voice: 'en-US-DavisNeural',
    prompt_prefix: 'You are creating a 60-second YouTube Short about breaking tech news. Ultra-concise. Every sentence must deliver value. Punchy, direct, no filler words.',
    visual_style: { bg_gradient: ['#000000', '#1A1A1A'], accent: '#FBBF24', font_color: '#FFFFFF' },
  },
};
