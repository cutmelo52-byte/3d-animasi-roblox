export const SERIES_FPS = 30;
export const SERIES_TOTAL_FRAMES = 300; // Update to sum of all clip durations @ 30fps

export const SERIES_META = {
  eyebrow: 'OFFICIAL TRAILER',
  title: 'JUDUL SERIAL 3D',
  badge: 'EPISODE 1 • SEGERA TAYANG',
  audioFile: 'Full_Mix.wav',
  titleStartFrame: 210,
  whiteFlashCutFrame: -1, // Set to cut frame if bridging a Roblox WhiteFlash transition
};

export interface ShotClip {
  id: string;
  file: string;
  startFrame: number;
  durationInFrames: number;
  /** Center-safe vertical focal point for TikTok/Reels 9:16 crop */
  objectPosition9x16: string;
  filter?: string;
}

export interface SubtitleCue {
  id: string;
  startFrame: number;
  endFrame: number;
  text: string;
  accent?: 'normal' | 'urgent' | 'villain' | 'awakened';
}

export const SHOT_CLIPS: ShotClip[] = [
  {
    id: 'S01_Intro',
    file: 'clips/S01_Intro.mp4',
    startFrame: 0,
    durationInFrames: 150,
    objectPosition9x16: '50% 46%',
    filter: 'contrast(1.06) saturate(1.08)',
  },
  {
    id: 'S02_Finale',
    file: 'clips/S02_Finale.mp4',
    startFrame: 150,
    durationInFrames: 150,
    objectPosition9x16: '50% 50%',
    filter: 'contrast(1.10) saturate(1.12)',
  },
];

// Clean outlined subtitles — ZERO speaker name pill/box!
export const SUBTITLE_CUES: SubtitleCue[] = [
  {
    id: 'sub-01',
    startFrame: 12,
    endFrame: 120,
    text: 'Contoh subtitle bersih tanpa kotak nama karakter.',
    accent: 'normal',
  },
];
