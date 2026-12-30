import React from 'react';
import {
  AbsoluteFill,
  Audio,
  Easing,
  OffthreadVideo,
  Sequence,
  interpolate,
  spring,
  staticFile,
  useCurrentFrame,
  useVideoConfig,
} from 'remotion';
import {
  SERIES_META,
  SERIES_TOTAL_FRAMES,
  SHOT_CLIPS,
  SUBTITLE_CUES,
  type SubtitleCue,
} from './data/timelineData';

export type SeriesProps = {
  format: 'youtube16x9' | 'tiktok9x16';
};

const FONT_STACK =
  '"Segoe UI", "Montserrat", "Inter", system-ui, -apple-system, BlinkMacSystemFont, sans-serif';

const SUB_STROKE_SHADOW = [
  '0 4px 18px rgba(0,0,0,0.95)',
  '0 2px 6px rgba(0,0,0,1)',
  '-2px -2px 0 rgba(0,0,0,0.95)',
  '2px -2px 0 rgba(0,0,0,0.95)',
  '-2px 2px 0 rgba(0,0,0,0.95)',
  '2px 2px 0 rgba(0,0,0,0.95)',
  '0 -2px 0 rgba(0,0,0,0.95)',
  '0 2px 0 rgba(0,0,0,0.95)',
  '-2px 0 0 rgba(0,0,0,0.95)',
  '2px 0 0 rgba(0,0,0,0.95)',
].join(', ');

const getSubtitleColor = (accent: SubtitleCue['accent']): string => {
  switch (accent) {
    case 'villain':
      return '#FFE4E2';
    case 'awakened':
      return '#E2FAFF';
    case 'urgent':
      return '#FFF6DC';
    default:
      return '#FFFFFF';
  }
};

export const SeriesComposition: React.FC<SeriesProps> = ({ format }) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const isVertical = format === 'tiktok9x16';

  const openOpacity = interpolate(frame, [0, 15], [1, 0], {
    extrapolateLeft: 'clamp',
    extrapolateRight: 'clamp',
  });
  const closeOpacity = interpolate(
    frame,
    [SERIES_TOTAL_FRAMES - 18, SERIES_TOTAL_FRAMES],
    [0, 1],
    { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' }
  );

  const wfCut = SERIES_META.whiteFlashCutFrame;
  const whiteFlashOpacity =
    wfCut > 0
      ? interpolate(frame, [wfCut - 6, wfCut, wfCut + 3, wfCut + 14], [0, 0.96, 0.92, 0], {
          extrapolateLeft: 'clamp',
          extrapolateRight: 'clamp',
        })
      : 0;

  const titleStart = SERIES_META.titleStartFrame;
  const titleProgress =
    titleStart >= 0 && frame >= titleStart
      ? spring({
          frame: frame - titleStart,
          fps,
          config: { damping: 14, stiffness: 165, mass: 0.9 },
        })
      : 0;
  const titleOpacity =
    titleStart >= 0
      ? interpolate(
          frame,
          [titleStart, titleStart + 8, SERIES_TOTAL_FRAMES - 18, SERIES_TOTAL_FRAMES],
          [0, 1, 1, 0],
          { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' }
        )
      : 0;
  const titleScale = interpolate(titleProgress, [0, 1], [1.26, 1.0]);
  const badgeOpacity =
    titleStart >= 0
      ? interpolate(
          frame,
          [titleStart + 18, titleStart + 32, SERIES_TOTAL_FRAMES - 18, SERIES_TOTAL_FRAMES],
          [0, 1, 1, 0],
          { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' }
        )
      : 0;
  const dividerWidth =
    titleStart >= 0
      ? interpolate(frame, [titleStart + 10, titleStart + 30], [0, isVertical ? 420 : 540], {
          extrapolateLeft: 'clamp',
          extrapolateRight: 'clamp',
          easing: Easing.out(Easing.cubic),
        })
      : 0;

  const activeSub = SUBTITLE_CUES.find((s) => frame >= s.startFrame && frame <= s.endFrame);
  const subFade = activeSub
    ? Math.min(
        interpolate(frame, [activeSub.startFrame, activeSub.startFrame + 4], [0, 1], {
          extrapolateLeft: 'clamp',
          extrapolateRight: 'clamp',
        }),
        interpolate(frame, [activeSub.endFrame - 4, activeSub.endFrame], [1, 0], {
          extrapolateLeft: 'clamp',
          extrapolateRight: 'clamp',
        })
      )
    : 0;
  const subLift = activeSub
    ? interpolate(frame, [activeSub.startFrame, activeSub.startFrame + 5], [10, 0], {
        extrapolateLeft: 'clamp',
        extrapolateRight: 'clamp',
        easing: Easing.out(Easing.quad),
      })
    : 0;

  return (
    <AbsoluteFill style={{ backgroundColor: '#050608', overflow: 'hidden' }}>
      <Audio src={staticFile(SERIES_META.audioFile)} />

      {SHOT_CLIPS.map((clip) => (
        <Sequence
          key={clip.id}
          from={clip.startFrame}
          durationInFrames={clip.durationInFrames}
          name={clip.id}
        >
          <AbsoluteFill>
            <OffthreadVideo
              src={staticFile(clip.file)}
              muted
              style={{
                width: '100%',
                height: '100%',
                objectFit: 'cover',
                objectPosition: isVertical ? clip.objectPosition9x16 : '50% 50%',
                filter: clip.filter ?? 'none',
              }}
            />
          </AbsoluteFill>
        </Sequence>
      ))}

      {/* Subtle Cinema Vignette */}
      <AbsoluteFill
        style={{
          pointerEvents: 'none',
          background: isVertical
            ? 'linear-gradient(180deg, rgba(0,0,0,0.42) 0%, rgba(0,0,0,0) 18%, rgba(0,0,0,0) 68%, rgba(0,0,0,0.58) 100%)'
            : 'radial-gradient(ellipse at center, rgba(0,0,0,0) 58%, rgba(0,0,0,0.48) 100%)',
        }}
      />

      {/* Clean Outlined Subtitles (ZERO Speaker Name Pill! Safe for both 16:9 and 9:16 TikTok UI) */}
      {activeSub && (
        <div
          style={{
            position: 'absolute',
            left: 0,
            right: 0,
            bottom: isVertical ? 360 : 66,
            display: 'flex',
            justifyContent: 'center',
            paddingLeft: isVertical ? 90 : 140,
            paddingRight: isVertical ? 90 : 140,
            pointerEvents: 'none',
            opacity: subFade,
            transform: `translateY(${subLift}px)`,
          }}
        >
          <div
            style={{
              fontFamily: FONT_STACK,
              fontSize: 48,
              fontWeight: 800,
              lineHeight: 1.24,
              textAlign: 'center',
              color: getSubtitleColor(activeSub.accent),
              textShadow: SUB_STROKE_SHADOW,
              maxWidth: isVertical ? 840 : 1420,
            }}
          >
            {activeSub.text}
          </div>
        </div>
      )}

      {/* Animated Cinematic Title Card */}
      {titleStart >= 0 && frame >= titleStart && (
        <AbsoluteFill
          style={{
            justifyContent: 'center',
            alignItems: 'center',
            pointerEvents: 'none',
            opacity: titleOpacity,
            padding: isVertical ? '0 72px' : '0 120px',
            background:
              'radial-gradient(ellipse at center, rgba(8,4,4,0.44) 0%, rgba(4,4,8,0.70) 100%)',
          }}
        >
          <div
            style={{
              display: 'flex',
              flexDirection: 'column',
              alignItems: 'center',
              transform: `scale(${titleScale.toFixed(4)})`,
              textAlign: 'center',
            }}
          >
            <div
              style={{
                fontFamily: FONT_STACK,
                fontSize: isVertical ? 28 : 26,
                fontWeight: 800,
                letterSpacing: isVertical ? '0.42em' : '0.48em',
                color: '#FF7847',
                textShadow: '0 2px 16px rgba(255, 72, 24, 0.85), 0 2px 6px rgba(0,0,0,0.95)',
                marginBottom: isVertical ? 22 : 16,
                textTransform: 'uppercase',
              }}
            >
              {SERIES_META.eyebrow}
            </div>
            <div
              style={{
                fontFamily: FONT_STACK,
                fontSize: isVertical ? 102 : 116,
                fontWeight: 900,
                lineHeight: 1.02,
                letterSpacing: '0.06em',
                color: '#FFFDF8',
                textShadow:
                  '0 0 36px rgba(255, 96, 30, 0.72), 0 6px 24px rgba(0, 0, 0, 0.96), 0 2px 0 rgba(180, 42, 16, 0.9)',
                textTransform: 'uppercase',
              }}
            >
              {SERIES_META.title}
            </div>
            <div
              style={{
                width: dividerWidth,
                height: 4,
                marginTop: isVertical ? 28 : 22,
                marginBottom: isVertical ? 28 : 22,
                borderRadius: 999,
                background:
                  'linear-gradient(90deg, rgba(255,90,30,0) 0%, #FF6B2B 25%, #FFD180 50%, #FF6B2B 75%, rgba(255,90,30,0) 100%)',
                boxShadow: '0 0 18px rgba(255, 110, 40, 0.9)',
              }}
            />
            <div
              style={{
                opacity: badgeOpacity,
                fontFamily: FONT_STACK,
                fontSize: isVertical ? 32 : 30,
                fontWeight: 700,
                letterSpacing: '0.24em',
                color: '#F2E8DC',
                textShadow: '0 3px 14px rgba(0, 0, 0, 0.96)',
                textTransform: 'uppercase',
              }}
            >
              {SERIES_META.badge}
            </div>
          </div>
        </AbsoluteFill>
      )}

      {whiteFlashOpacity > 0.001 && (
        <AbsoluteFill style={{ backgroundColor: '#FFFFFF', opacity: whiteFlashOpacity, pointerEvents: 'none' }} />
      )}
      {(openOpacity > 0.001 || closeOpacity > 0.001) && (
        <AbsoluteFill style={{ backgroundColor: '#000000', opacity: Math.max(openOpacity, closeOpacity), pointerEvents: 'none' }} />
      )}
    </AbsoluteFill>
  );
};
