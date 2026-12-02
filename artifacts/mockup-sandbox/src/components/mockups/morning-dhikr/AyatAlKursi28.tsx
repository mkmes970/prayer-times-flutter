import { useCallback, useEffect, useMemo, useRef, useState } from "react";
import { Maximize, RotateCcw, Settings } from "lucide-react";
import "./_group.css";
import "./AyatAlKursi28.css";

const VERSE =
  "اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ مَنْ ذَا الَّذِي يَشْفَعُ عِنْدَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِنْ عِلْمِهِ إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ";
const RUN_DURATION = 28_000;
const TYPE_DURATION = 6_000;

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

function formatRemaining(milliseconds: number) {
  const seconds = Math.ceil(Math.max(0, milliseconds) / 1000);
  return `00:${String(seconds).padStart(2, "0")}`;
}

export function AyatAlKursi28() {
  const characters = useMemo(() => {
    if (typeof Intl.Segmenter === "function") {
      return Array.from(new Intl.Segmenter("ar", { granularity: "grapheme" }).segment(VERSE), (part) => part.segment);
    }
    return Array.from(VERSE);
  }, []);
  const [visibleCount, setVisibleCount] = useState(0);
  const [remaining, setRemaining] = useState(RUN_DURATION);
  const [clock, setClock] = useState(() => formatClock(new Date()));
  const [settingsOpen, setSettingsOpen] = useState(false);
  const [started, setStarted] = useState(false);
  const [finished, setFinished] = useState(false);
  const frameRef = useRef<HTMLDivElement>(null);
  const runId = useRef(0);
  const timerRef = useRef<number | null>(null);

  const startDemo = useCallback(async () => {
    const thisRun = ++runId.current;
    if (timerRef.current !== null) window.clearInterval(timerRef.current);
    timerRef.current = null;
    setStarted(false);
    setFinished(false);
    setVisibleCount(0);
    setRemaining(RUN_DURATION);
    try {
      await document.fonts.load('700 40px "Dhikr Naskh"');
    } catch {
      // Keep the Arabic system fallback if the bundled face is unavailable.
    }
    if (thisRun !== runId.current) return;
    setStarted(true);
    const startedAt = performance.now();
    setVisibleCount(1);
    const tick = (now: number) => {
      if (thisRun !== runId.current) return;
      const elapsed = now - startedAt;
      if (elapsed < TYPE_DURATION) {
        setVisibleCount(Math.max(1, Math.ceil((elapsed / TYPE_DURATION) * characters.length)));
        requestAnimationFrame(tick);
        return;
      }
      setVisibleCount(characters.length);
      const updateRemaining = () => {
        if (thisRun !== runId.current) return;
        const left = Math.max(0, RUN_DURATION - (performance.now() - startedAt));
        setRemaining(left);
        if (left <= 0) {
          if (timerRef.current !== null) window.clearInterval(timerRef.current);
          timerRef.current = null;
          setFinished(true);
        }
      };
      updateRemaining();
      if (performance.now() - startedAt >= RUN_DURATION) {
        setVisibleCount(characters.length);
        setFinished(true);
        return;
      }
      timerRef.current = window.setInterval(updateRemaining, 250);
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
      if (timerRef.current !== null) window.clearInterval(timerRef.current);
      timerRef.current = null;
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
    <main ref={frameRef} className="morning-dhikr ayat-28 relative flex h-[100dvh] min-h-[480px] w-full flex-col overflow-hidden">
      <div className="pointer-events-none absolute inset-[20px] border border-[rgba(170,137,83,.22)]" />
      <div className="pointer-events-none absolute left-5 top-5 h-8 w-8 border-l border-t border-[#aa8953]/80" />
      <div className="pointer-events-none absolute right-5 top-5 h-8 w-8 border-r border-t border-[#aa8953]/80" />
      <div className="pointer-events-none absolute bottom-5 left-5 h-8 w-8 border-b border-l border-[#aa8953]/80" />
      <div className="pointer-events-none absolute bottom-5 right-5 h-8 w-8 border-b border-r border-[#aa8953]/80" />

      <header className="relative z-10 grid h-[17%] min-h-[102px] grid-cols-[1fr_auto_1fr] items-start px-[7%] pt-[3.2vh]">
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
                <RotateCcw size={16} /> إعادة العرض من البداية
              </button>
              <button type="button" onClick={() => void toggleFullscreen()} className="flex w-full items-center gap-3 rounded-md px-3 py-2.5 text-[15px] text-[#244a43] hover:bg-[#eee9dc]">
                <Maximize size={16} /> ملء الشاشة
              </button>
            </div>
          )}
        </div>
      </header>

      <section className="ayat-content relative flex min-h-0 flex-1 items-center justify-center px-[7.5%] pb-[1vh]" aria-label="آية الكرسي كاملة">
        <div className="ayat-text-wrap w-full max-w-[1120px]">
          <p
            className="ayat-text"
            dir="rtl"
            aria-live="off"
            aria-label={started && visibleCount === characters.length ? VERSE : undefined}
          >
            <span>{characters.slice(0, visibleCount).join("")}</span><span className="ayat-reserve" aria-hidden="true">{characters.slice(visibleCount).join("")}</span>
          </p>
        </div>
      </section>

      <footer className="relative z-10 flex h-[19%] min-h-[112px] flex-col items-center justify-start pt-1">
        <div className="relative flex h-[clamp(70px,10vh,94px)] w-[clamp(70px,10vh,94px)] items-center justify-center">
          <span className="absolute inset-1 rotate-45 border border-[#aa8953] bg-[#f1ecdf]" />
          <span className="absolute inset-[11px] border border-[#aa8953]/80" />
          <span className="absolute inset-[16px] rotate-45 border border-[#cfb77f]" />
          <span className="absolute inset-0 border border-[#aa8953]/50" />
          <span className="md-counter relative z-10 text-[clamp(3.1rem,7vh,4.7rem)] leading-none text-[#244a43]" aria-label="ذكر واحد">١</span>
          <span className="absolute -left-1 top-1/2 h-2 w-2 -translate-y-1/2 rotate-45 bg-[#aa8953]" />
          <span className="absolute -right-1 top-1/2 h-2 w-2 -translate-y-1/2 rotate-45 bg-[#aa8953]" />
        </div>
        <div className="ayat-duration mt-3 flex items-center gap-2.5" dir="rtl" aria-live="off">
          <span className={`ayat-status-dot ${finished ? "is-finished" : ""}`} />
          <span>{finished ? "اكتمل العرض" : started ? "تُعرض مرة واحدة" : "تهيئة العرض"}</span>
          <span className="ayat-time" dir="ltr">{formatRemaining(remaining)}</span>
        </div>
      </footer>
    </main>
  );
}

export default AyatAlKursi28;
