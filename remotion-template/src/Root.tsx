import React from 'react';
import { Composition } from 'remotion';
import { SeriesComposition } from './SeriesComposition';
import { SERIES_FPS, SERIES_TOTAL_FRAMES } from './data/timelineData';

export const RemotionRoot: React.FC = () => {
  return (
    <>
      <Composition
        id="YouTube16x9"
        component={SeriesComposition}
        durationInFrames={SERIES_TOTAL_FRAMES}
        fps={SERIES_FPS}
        width={1920}
        height={1080}
        defaultProps={{ format: 'youtube16x9' as const }}
      />
      <Composition
        id="TikTok9x16"
        component={SeriesComposition}
        durationInFrames={SERIES_TOTAL_FRAMES}
        fps={SERIES_FPS}
        width={1080}
        height={1920}
        defaultProps={{ format: 'tiktok9x16' as const }}
      />
    </>
  );
};
