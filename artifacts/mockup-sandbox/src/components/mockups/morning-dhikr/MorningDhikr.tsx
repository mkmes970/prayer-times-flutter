import { useCallback, useEffect, useMemo, useRef, useState } from "react";
import { Maximize, RotateCcw, Settings } from "lucide-react";
import "./_group.css";

const VERSE = "سبحان الله وبحمده، عدد خلقه، ورضا نفسه، وزنة عرشه، ومداد كلماته";
const RUN_DURATION = 7000;
const TYPE_DURATION = 3000;

function Ornament({ className = "" }: { className?: string }) {
  return (
    <svg aria-hidden="true" className={className} viewBox="0 0 100 24" fill="none" stroke="currentColor" strokeWidth=".8">
      <path d="M2 12h29m38 0h29M33 12c5 0 8-8 17-8s12 8 17 8c-5 0-8 8-17 8s-12-8-17-8Z" />
      <path d="M46 12 50 6l4 6-4 6-4-6Z" />
      <circle cx="50" cy="12" r="1.5" fill="currentColor" stroke="none" />
      <path d="m29 12 4-3v6l-4-3Zm42 0-4-3v6l4-3Z" />
    </svg>
  );
}

function formatClock(date: Date) {
  return `${String(date.getHours()).padStart(2, "0")}:${String(date.getMinutes()).padStart(2, "0")}`;
}

export function MorningDhikr() {
  const characters = useMemo(() => {
    if (typeof Intl.Segmenter === "function") {
      return Array.from(new Intl.Segmenter("ar", { granularity: "grapheme" }).segment(VERSE), (part) => part.segment);
    }
    return Array.from(VERSE);
  }, []);
  const [visibleCount, setVisibleCount] = useState(0);
  const [clock, setClock] = useState(() => formatClock(new Date()));
  const [settingsOpen, setSettingsOpen] = useState(false);
  const [started, setStarted] = useState(false);
  const frameRef = useRef<HTMLDivElement>(null);
  const buttonRef = useRef<HTMLButtonElement>(null);
  const runId = useRef(0);

  const startDemo = useCallback(async () => {
    const thisRun = ++runId.current;
    setStarted(false);
    setVisibleCount(0);
    try {
      await document.fonts.load('700 48px "Dhikr Naskh"');
    } catch {
      // Continue with the browser fallback if the bundled font cannot be loaded.
    }
    if (thisRun !== runId.current) return;
    setStarted(true);
    const startedAt = performance.now();
    setVisibleCount(1);
    const tick = (now: number) => {
      if (thisRun !== runId.current) return;
      const elapsed = now - startedAt;
      if (elapsed >= RUN_DURATION) {
        setVisibleCount(characters.length);
        return;
      }
      const progress = Math.min(1, elapsed / TYPE_DURATION);
      setVisibleCount(Math.max(1, Math.ceil(progress * characters.length)));
      requestAnimationFrame(tick);
    };
    requestAnimationFrame(tick);
  }, [characters.length]);

  useEffect(() => {
    const clockTimer = window.setInterval(() => setClock(formatClock(new Date())), 1000);
    const node = frameRef.current;
    if (!node) return () => window.clearInterval(clockTimer);
    let hasStarted = false;
    const begin = () => {
      if (hasStarted) return;
      hasStarted = true;
      void startDemo();
    };
    if (!("IntersectionObserver" in window)) begin();
    const observer = new IntersectionObserver((entries) => {
      if (entries.some((entry) => entry.isIntersecting)) {
        begin();
        observer.disconnect();
      }
    }, { threshold: 0.25 });
    observer.observe(node);
    return () => {
      window.clearInterval(clockTimer);
      observer.disconnect();
      runId.current += 1;
    };
  }, [startDemo]);

  useEffect(() => {
    if (!settingsOpen) return;
    const dismiss = (event: MouseEvent) => {
      if (!frameRef.current?.contains(event.target as Node)) setSettingsOpen(false);
    };
    const escape = (event: KeyboardEvent) => {
      if (event.key === "Escape") setSettingsOpen(false);
    };
    document.addEventListener("mousedown", dismiss);
    document.addEventListener("keydown", escape);
    return () => {
      document.removeEventListener("mousedown", dismiss);
      document.removeEventListener("keydown", escape);
    };
  }, [settingsOpen]);

  const toggleFullscreen = async () => {
    try {
      if (document.fullscreenElement) await document.exitFullscreen();
      else await frameRef.current?.requestFullscreen();
      setSettingsOpen(false);
    } catch {
      setSettingsOpen(false);
    }
  };

  return (
    <main ref={frameRef} className="morning-dhikr relative flex h-[100dvh] min-h-[480px] w-full flex-col overflow-hidden">
      <div className="pointer-events-none absolute inset-[20px] border border-[rgba(170,137,83,.22)]" />
      <div className="pointer-events-none absolute left-5 top-5 h-8 w-8 border-l border-t border-[#aa8953]/80" />
      <div className="pointer-events-none absolute right-5 top-5 h-8 w-8 border-r border-t border-[#aa8953]/80" />
      <div className="pointer-events-none absolute bottom-5 left-5 h-8 w-8 border-b border-l border-[#aa8953]/80" />
      <div className="pointer-events-none absolute bottom-5 right-5 h-8 w-8 border-b border-r border-[#aa8953]/80" />

      <header className="relative z-10 grid h-[19%] min-h-[104px] grid-cols-[1fr_auto_1fr] items-start px-[7%] pt-[3.2vh]">
        <div className="md-clock justify-self-start text-[clamp(1.35rem,3vw,2.7rem)] leading-none" dir="ltr" aria-label={`الساعة ${clock}`}>{clock}</div>

        <div className="md-title-frame relative flex min-w-[min(48vw,430px)] flex-col items-center px-8 py-2">
          <span className="md-heading relative z-10 text-center text-[clamp(1.7rem,3.8vw,3.2rem)] leading-[1.22]" dir="rtl">أذكار الصباح</span>
          <Ornament className="mt-1 h-5 w-[min(220px,38vw)] text-[#aa8953]" />
          <span className="pointer-events-none absolute inset-x-0 top-0 h-full border-y border-[#aa8953]/50" />
          <span className="pointer-events-none absolute left-0 top-1/2 h-3 w-3 -translate-x-1/2 -translate-y-1/2 rotate-45 border border-[#aa8953] bg-[#f4f1e6]" />
          <span className="pointer-events-none absolute right-0 top-1/2 h-3 w-3 translate-x-1/2 -translate-y-1/2 rotate-45 border border-[#aa8953] bg-[#f4f1e6]" />
        </div>

        <div className="relative justify-self-end">
          <button
            ref={buttonRef}
            type="button"
            className="flex h-11 w-11 items-center justify-center rounded-full border border-[#aa8953]/45 bg-[#f8f6ef]/75 text-[#41645c] transition-colors hover:bg-[#e9e3d3] focus-visible:outline focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#aa8953]"
            aria-label="الإعدادات"
            aria-expanded={settingsOpen}
            onClick={() => setSettingsOpen((open) => !open)}
          >
            <Settings size={20} strokeWidth={1.6} />
          </button>
          {settingsOpen && (
            <div className="md-settings-popover absolute right-0 top-14 z-30 w-52 rounded-lg border border-[#c8b78f] bg-[#fbf9f2] p-2 text-right" dir="rtl">
              <button type="button" onClick={() => { setSettingsOpen(false); void startDemo(); }} className="flex w-full items-center gap-3 rounded-md px-3 py-2.5 text-[15px] text-[#244a43] hover:bg-[#eee9dc]">
                <RotateCcw size={16} /> إعادة العرض
              </button>
              <button type="button" onClick={() => void toggleFullscreen()} className="flex w-full items-center gap-3 rounded-md px-3 py-2.5 text-[15px] text-[#244a43] hover:bg-[#eee9dc]">
                <Maximize size={16} /> ملء الشاشة
              </button>
            </div>
          )}
        </div>
      </header>

      <section className="relative flex min-h-0 flex-1 items-center justify-center px-[7.5%] pb-[3vh]" aria-label="ذكر الصباح">
        <div className="grid w-full max-w-[1120px] items-center justify-items-center">
          <p className="md-verse invisible col-start-1 row-start-1 w-full text-center text-[clamp(2.1rem,6.2vw,5.6rem)] leading-[1.62]" dir="rtl" aria-hidden="true">{VERSE}</p>
          <p
            className="md-verse col-start-1 row-start-1 w-full self-center text-center text-[clamp(2.1rem,6.2vw,5.6rem)] leading-[1.62]"
            dir="rtl"
            aria-live="off"
            aria-label={started && visibleCount === characters.length ? VERSE : undefined}
          >
            <span>{characters.slice(0, visibleCount).join("")}</span><span style={{ visibility: "hidden" }} aria-hidden="true">{characters.slice(visibleCount).join("")}</span>
          </p>
        </div>
      </section>

      <footer className="relative z-10 flex h-[19%] min-h-[116px] items-start justify-center pt-1">
        <div className="relative flex h-[clamp(82px,13vh,118px)] w-[clamp(82px,13vh,118px)] items-center justify-center">
          <span className="absolute inset-1 rotate-45 border border-[#aa8953] bg-[#f1ecdf]" />
          <span className="absolute inset-[11px] border border-[#aa8953]/80" />
          <span className="absolute inset-[16px] rotate-45 border border-[#cfb77f]" />
          <span className="absolute inset-0 border border-[#aa8953]/50" />
          <span className="md-counter relative z-10 text-[clamp(4rem,10vh,6rem)] leading-none text-[#244a43]" aria-label="التكرار 1">1</span>
          <span className="absolute -left-1 top-1/2 h-2 w-2 -translate-y-1/2 rotate-45 bg-[#aa8953]" />
          <span className="absolute -right-1 top-1/2 h-2 w-2 -translate-y-1/2 rotate-45 bg-[#aa8953]" />
        </div>
      </footer>
    </main>
  );
}

export default MorningDhikr;
