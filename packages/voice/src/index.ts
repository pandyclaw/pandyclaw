// Components
export { default as AudioPlayer } from "./components/AudioPlayer";
export { default as ListenButton } from "./components/ListenButton";

// Engines
export { speak, stop, isSpeaking, pause, resume } from "./engines/browser";
export { generate as generateAudio, generateBuffer } from "./engines/edge-tts";

// Utilities
export { generate } from "./utils/generate";
export {
  EDGE_VOICES,
  DEFAULT_VOICE,
  getVoices,
  getBrowserVoices,
} from "./utils/voices";

// Types
export type {
  Voice,
  TTSConfig,
  GenerateOptions,
  AudioPlayerProps,
  ListenButtonProps,
} from "./types";
