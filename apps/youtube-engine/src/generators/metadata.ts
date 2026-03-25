/**
 * YouTube metadata generator — SEO-optimized titles, descriptions, tags.
 */
import { VideoScript, VideoMetadata, ChannelType } from '../types';

const TAG_TEMPLATES: Record<ChannelType, string[]> = {
  'market-pulse': ['stocks', 'gold', 'market analysis', 'trading', 'investing', 'finance', 'macro', 'economy'],
  'ai-decoded': ['ai', 'artificial intelligence', 'machine learning', 'tech', 'claude', 'gpt', 'chatgpt'],
  'side-hustle': ['side hustle', 'make money', 'passive income', 'business ideas', 'ai automation'],
  'tech-quick': ['tech news', 'technology', 'breaking news', 'gadgets', 'innovation'],
};

export function generateMetadata(script: VideoScript): VideoMetadata {
  const baseTags = TAG_TEMPLATES[script.channel] ?? [];
  const topicWords = script.topic.toLowerCase().split(/\s+/).filter(w => w.length > 3);
  const tags = [...new Set([...baseTags, ...topicWords])].slice(0, 30);
  const hashtags = tags.slice(0, 5).map(t => '#' + t.replace(/\s+/g, ''));

  const sectionSummaries = script.sections
    .filter(s => s.type === 'section' || s.type === 'stat')
    .map((s, i) => `${i + 1}. ${s.title}`)
    .join('\n');

  return {
    title: script.title.slice(0, 100),
    description: [
      script.sections[0]?.content.slice(0, 150) ?? script.topic,
      '',
      'In this video:',
      sectionSummaries,
      '',
      `Duration: ~${Math.ceil(script.total_duration_sec / 60)} minutes`,
      '',
      hashtags.join(' '),
      '',
      '---',
      'Subscribe for daily updates!',
    ].join('\n'),
    tags,
    hashtags,
    category: script.channel === 'market-pulse' ? 'Education' : 'Science & Technology',
    thumbnail_text: script.title.toUpperCase().split(' ').slice(0, 4).join(' '),
  };
}
