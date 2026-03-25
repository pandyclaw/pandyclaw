# @pandyclaw/voice

TTS engine with multiple backends for browser and server-side audio generation.

## Installation

```bash
npm install @pandyclaw/voice
```

Peer dependency: `react`

## Browser Engine (zero cost, Web Speech API)

```tsx
import { speak, stop, isSpeaking } from "@pandyclaw/voice";

// Speak text
await speak("Breaking news: markets are up 2%", {
  rate: 1.2,
  voice: "Google US English",
});

// Stop
stop();
```

## Edge TTS Engine (server-side, generates MP3 files)

```ts
import { generate } from "@pandyclaw/voice";

// Generate a single MP3
await generate("Hello world", "en-US-AriaNeural", "./output.mp3");

// Batch generate for podcast/YouTube
const sections = ["Intro", "Chapter 1", "Outro"];
for (const [i, text] of sections.entries()) {
  await generate(text, "en-US-GuyNeural", `./part-${i}.mp3`, 1.0);
}
```

### Get audio as Buffer (for streaming)

```ts
import { generateBuffer } from "@pandyclaw/voice";

const mp3Buffer = await generateBuffer("Hello world", "en-US-AriaNeural");
// Stream or write to response
```

## React Components

### AudioPlayer

Full-featured audio player with progress bar and speed control.

```tsx
import { AudioPlayer } from "@pandyclaw/voice";

<AudioPlayer src="/audio/briefing.mp3" />

// Compact mode
<AudioPlayer src="/audio/clip.mp3" compact />

// Custom speeds
<AudioPlayer src="/audio/podcast.mp3" speeds={[1, 1.25, 1.5, 2]} />
```

Speed preference persists in localStorage automatically.

### ListenButton

Compact speaker icon button — great for cards and lists.

```tsx
import { ListenButton } from "@pandyclaw/voice";

// Browser TTS (zero cost)
<ListenButton text="The S&P 500 surged 2% today" />

// Pre-generated audio
<ListenButton audioUrl="/audio/headline.mp3" />

// Customize
<ListenButton text="Hello" voice="en-US-AriaNeural" rate={1.2} size={24} />
```

## Available Voices

```ts
import { EDGE_VOICES, getBrowserVoices } from "@pandyclaw/voice";

// Edge TTS voices (server-side)
console.log(EDGE_VOICES);
// [{ id: "en-US-AriaNeural", name: "Aria", ... }, ...]

// Browser voices (client-side)
const voices = getBrowserVoices();
```

## Architecture

- **Browser engine**: Web Speech API wrapper — zero cost, works in all modern browsers
- **Edge TTS engine**: Server-side via `edge-tts` npm package — generates actual MP3 files for video, podcast, and offline use
- **AudioPlayer**: Standalone React component with play/pause, progress bar, speed control
- **ListenButton**: Compact play trigger for cards and inline use
