import { useCallback, useEffect, useRef, useState, type CSSProperties } from 'react';
import { ChevronDown, ChevronUp, Pause, Play, Repeat, Volume2, VolumeX } from 'lucide-react';
import VideoTemplate, { SCENE_DURATIONS } from './VideoTemplate';
import { useSceneControls } from './useSceneControls';

const SCENE_DETAILS = [
  { title: 'حين يحين الموعد', filePath: 'src/components/video/Scene1.tsx' },
  { title: 'اليوم واضح', filePath: 'src/components/video/Scene2.tsx' },
  { title: 'إيقاع اليوم', filePath: 'src/components/video/Scene3.tsx' },
  { title: 'مساحة للذكر', filePath: 'src/components/video/Scene4.tsx' },
  { title: 'الخاتمة', filePath: 'src/components/video/Scene5.tsx' },
];

function announceSceneSelection(index: number) {
  const detail = SCENE_DETAILS[index];
  window.parent.postMessage({
    type: 'REPLIT_VIDEO_SCENE_SELECTED',
    payload: {
      sceneIndex: index,
      sceneCount: SCENE_DETAILS.length,
      sceneTitle: detail.title,
      filePath: detail.filePath,
      lineNumber: 1,
    },
  }, '*');
}

export default function VideoWithControls() {
  const isIframed = typeof window !== 'undefined' && window.self !== window.top;
  const [muted, setMuted] = useState(false);
  const [collapsed, setCollapsed] = useState(false);
  const [hovering, setHovering] = useState(false);
  const [tapPinned, setTapPinned] = useState(false);
  const sensorRef = useRef<HTMLDivElement | null>(null);
  const {
    sceneKeys, activeIndex, locked, paused, mountKey, tick, durations,
    activeDuration, activeStartTime, totalDuration, onSceneChange, jumpTo,
    toggleLock, togglePause,
  } = useSceneControls(SCENE_DURATIONS);

  const handleJumpTo = useCallback((index: number) => {
    jumpTo(index);
    announceSceneSelection(index);
  }, [jumpTo]);

  useEffect(() => {
    if (!paused) return;
    const frozen = document.getAnimations().filter((animation) => animation.playState === 'running');
    frozen.forEach((animation) => animation.pause());
    return () => frozen.forEach((animation) => animation.play());
  }, [paused]);

  useEffect(() => {
    if (!(collapsed && tapPinned)) return;
    const onPointerDown = (event: PointerEvent) => {
      if (event.pointerType === 'mouse') return;
      if (sensorRef.current && !sensorRef.current.contains(event.target as Node)) setTapPinned(false);
    };
    document.addEventListener('pointerdown', onPointerDown);
    return () => document.removeEventListener('pointerdown', onPointerDown);
  }, [collapsed, tapPinned]);

  const visible = !collapsed || hovering || tapPinned;
  const handleToggleCollapsed = () => {
    setCollapsed((value) => {
      if (!value) { setHovering(false); setTapPinned(false); }
      return !value;
    });
  };
  if (!isIframed) return <VideoTemplate />;

  return (
    <div style={{ position: 'relative', width: '100%', height: '100vh', overflow: 'hidden' }}>
      <VideoTemplate
        key={mountKey}
        durations={durations}
        loop
        paused={paused}
        muted={muted}
        onSceneChange={onSceneChange}
      />
      <div
        ref={sensorRef}
        style={{ position: 'absolute', zIndex: 50, bottom: 0, left: 0, right: 0, height: '25%', display: 'flex', flexDirection: 'column', justifyContent: 'flex-end' }}
        onPointerEnter={(event) => { if (event.pointerType === 'mouse') setHovering(true); }}
        onPointerLeave={(event) => { if (event.pointerType === 'mouse') setHovering(false); }}
        onPointerDown={(event) => { if (event.pointerType !== 'mouse' && collapsed) setTapPinned(true); }}
      >
        <div style={{ flex: 1 }} aria-hidden="true" />
        <div
          aria-hidden={!visible}
          style={{
            display: 'flex', alignItems: 'center', gap: 'clamp(8px, 1.2vw, 18px)',
            padding: '10px 16px', minHeight: 62, background: 'rgba(13,37,31,.86)',
            borderTop: '1px solid rgba(226,208,160,.22)', backdropFilter: 'blur(14px)',
            color: '#f4f0e4', direction: 'ltr', transition: 'transform 200ms ease, opacity 200ms ease',
            transform: visible ? 'translateY(0)' : 'translateY(100%)',
            opacity: visible ? 1 : 0, pointerEvents: visible ? 'auto' : 'none',
          }}
        >
          <button onClick={togglePause} aria-label={paused ? 'Play' : 'Pause'} title={paused ? 'Play' : 'Pause'} style={controlButton}>
            {paused ? <Play size={19} /> : <Pause size={19} />}
          </button>
          <button onClick={toggleLock} aria-label={locked ? 'Unlock scene loop' : 'Loop current scene'} aria-pressed={locked} title={locked ? 'Loop current scene: on' : 'Loop current scene: off'} style={{ ...controlButton, color: locked ? '#e1ca94' : '#e9ebdf' }}>
            <Repeat size={18} />
          </button>
          <button onClick={() => setMuted((value) => !value)} aria-label={muted ? 'Unmute audio' : 'Mute audio'} title={muted ? 'Unmute' : 'Mute'} style={controlButton}>
            {muted ? <VolumeX size={18} /> : <Volume2 size={18} />}
          </button>
          <div style={{ width: 1, height: 25, background: 'rgba(255,255,255,.18)' }} />
          <PlaybackStatus
            sceneKeys={sceneKeys}
            activeIndex={activeIndex}
            activeDuration={activeDuration}
            activeStartTime={activeStartTime}
            totalDuration={totalDuration}
            tick={tick}
            paused={paused}
            onJumpTo={handleJumpTo}
          />
          <button onClick={handleToggleCollapsed} aria-label={collapsed ? 'Show controls' : 'Hide controls'} aria-expanded={!collapsed} style={controlButton}>
            {collapsed ? <ChevronUp size={19} /> : <ChevronDown size={19} />}
          </button>
        </div>
      </div>
    </div>
  );
}

const controlButton: CSSProperties = {
  width: 36, height: 36, flexShrink: 0, border: 0, borderRadius: 8,
  background: 'transparent', color: '#e9ebdf', display: 'grid',
  placeItems: 'center', cursor: 'pointer',
};

function PlaybackStatus({
  sceneKeys, activeIndex, activeDuration, activeStartTime, totalDuration, tick, paused, onJumpTo,
}: {
  sceneKeys: string[];
  activeIndex: number;
  activeDuration: number;
  activeStartTime: number;
  totalDuration: number;
  tick: number;
  paused: boolean;
  onJumpTo: (index: number) => void;
}) {
  const [elapsed, setElapsed] = useState(0);
  const elapsedBaseRef = useRef(0);
  useEffect(() => {
    setElapsed(0);
    elapsedBaseRef.current = 0;
  }, [tick]);
  useEffect(() => {
    if (paused) return;
    const start = performance.now();
    const interval = window.setInterval(() => {
      setElapsed(elapsedBaseRef.current + performance.now() - start);
    }, 60);
    return () => {
      window.clearInterval(interval);
      elapsedBaseRef.current += performance.now() - start;
    };
  }, [tick, paused]);
  const progress = activeDuration > 0 ? Math.min(1, elapsed / activeDuration) : 0;
  const time = Math.min(totalDuration, activeStartTime + Math.min(elapsed, activeDuration));
  return (
    <>
      <div style={{ display: 'flex', alignItems: 'center', gap: 5, flex: 1 }}>
        {sceneKeys.map((key, index) => (
          <button key={key} onClick={() => onJumpTo(index)} aria-label={`Jump to scene ${index + 1}`} aria-current={index === activeIndex ? 'true' : undefined}
            style={{ position: 'relative', overflow: 'hidden', border: 0, padding: 0, height: 5, minWidth: 8, flex: 1, borderRadius: 6, background: 'rgba(255,255,255,.2)', cursor: 'pointer' }}>
            <span style={{ position: 'absolute', inset: '0 auto 0 0', width: `${index < activeIndex ? 100 : index === activeIndex ? progress * 100 : 0}%`, background: '#d8c38d', borderRadius: 6 }} />
          </button>
        ))}
      </div>
      <span style={{ fontFamily: 'var(--font-mono)', fontSize: 12, color: 'rgba(245,242,231,.72)', whiteSpace: 'nowrap' }}>{activeIndex + 1}/{sceneKeys.length}</span>
      <span role="timer" aria-label={`Playback time ${formatTime(time)} of ${formatTime(totalDuration)}`} style={{ fontFamily: 'var(--font-mono)', fontSize: 12, color: 'rgba(245,242,231,.88)', whiteSpace: 'nowrap' }}>
        {formatTime(time)} / {formatTime(totalDuration)}
      </span>
    </>
  );
}

function formatTime(durationMs: number) {
  const seconds = Math.max(0, Math.floor(durationMs / 1000));
  return `${Math.floor(seconds / 60)}:${String(seconds % 60).padStart(2, '0')}`;
}
