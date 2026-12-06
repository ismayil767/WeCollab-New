import { useCallback, useEffect, useRef, useState } from 'react'
import { createPortal } from 'react-dom'
import { useQuery } from '@tanstack/react-query'
import { ChevronLeft, ChevronRight, Eye, Pause, Play, Volume2, VolumeX, X } from 'lucide-react'
import { api, type LandingReel } from '@/lib/api'
import { fmt } from '@/lib/format'
import { Avatar, cx } from '@/components/ui'

const FALLBACK_REELS: LandingReel[] = ['CupCup', 'Bluebake', 'CupCup', 'Frambue', 'Paris Bistro', 'CupCup', 'Lunaveer'].map((venue, i) => ({
  id: `fallback-${i + 1}`, handle: 'leyla.cafe', avatarUrl: '/img/creators/3.jpg', posterUrl: `/video/reel-${i + 1}.jpg`,
  videoUrl: `/video/reel-${i + 1}.mp4`, venue, views: [12400, 11900, 34500, 52100, 18700, 9800, 21300][i],
}))

// Falls back to bundled reels so the landing page never renders empty when the API is asleep or unreachable.
export function useReels() {
  return useQuery({
    queryKey: ['reels'],
    queryFn: async () => {
      try {
        const data = (await api.get<LandingReel[]>('/public/reels', { timeout: 8000 })).data
        return Array.isArray(data) && data.length ? data : FALLBACK_REELS
      } catch { return FALLBACK_REELS }
    },
    placeholderData: FALLBACK_REELS,
    staleTime: 5 * 60_000,
  })
}

/** Normalises any Instagram reel/post URL to its embed URL. */
export function instagramEmbed(url: string) {
  const m = url.match(/instagram\.com\/(?:[^/]+\/)?(reel|reels|p|tv)\/([A-Za-z0-9_-]+)/)
  return m ? `https://www.instagram.com/${m[1] === 'reels' ? 'reel' : m[1]}/${m[2]}/embed/` : null
}

function useLockBody(active: boolean) {
  useEffect(() => {
    if (!active) return
    const prev = document.body.style.overflow
    document.body.style.overflow = 'hidden'
    return () => { document.body.style.overflow = prev }
  }, [active])
}

export function ReelPlayer({ reels, index, onIndex, onClose }: { reels: LandingReel[]; index: number | null; onIndex: (i: number) => void; onClose: () => void }) {
  const video = useRef<HTMLVideoElement>(null)
  const [muted, setMuted] = useState(true)
  const [paused, setPaused] = useState(false)
  const [progress, setProgress] = useState(0)
  useLockBody(index !== null)
  const reel = index !== null ? reels[index] : null
  const embed = reel?.instagramUrl ? instagramEmbed(reel.instagramUrl) : null
  const next = useCallback(() => { if (index !== null) onIndex((index + 1) % reels.length) }, [index, reels.length, onIndex])
  const prev = useCallback(() => { if (index !== null) onIndex((index - 1 + reels.length) % reels.length) }, [index, reels.length, onIndex])

  useEffect(() => { setProgress(0); setPaused(false) }, [index])
  useEffect(() => {
    if (index === null) return
    const h = (e: KeyboardEvent) => {
      if (e.key === 'Escape') onClose()
      if (e.key === 'ArrowRight') next()
      if (e.key === 'ArrowLeft') prev()
      if (e.key === ' ' && video.current) { e.preventDefault(); togglePlay() }
      if (e.key.toLowerCase() === 'm') setMuted((m) => !m)
    }
    window.addEventListener('keydown', h)
    return () => window.removeEventListener('keydown', h)
  }) // re-bind each render so handlers see the current reel

  const togglePlay = () => {
    const v = video.current
    if (!v) return
    if (v.paused) { void v.play(); setPaused(false) } else { v.pause(); setPaused(true) }
  }

  if (!reel || index === null) return null
  return createPortal(
    <div className="anim-fade fixed inset-0 z-[70] flex items-center justify-center bg-[#140c20]/90 backdrop-blur-sm" onMouseDown={(e) => e.target === e.currentTarget && onClose()} role="dialog" aria-modal="true" aria-label={`Reel by @${reel.handle}`}>
      <button onClick={onClose} aria-label="Close" className="absolute right-5 top-5 flex size-11 items-center justify-center rounded-full bg-white/10 text-white transition hover:rotate-90 hover:bg-white/20"><X className="size-5" /></button>
      <button onClick={prev} aria-label="Previous reel" className="absolute left-4 top-1/2 hidden size-12 -translate-y-1/2 items-center justify-center rounded-full bg-white/10 text-white transition hover:-translate-x-0.5 hover:bg-white/20 sm:flex md:left-10"><ChevronLeft className="size-6" /></button>
      <button onClick={next} aria-label="Next reel" className="absolute right-4 top-1/2 hidden size-12 -translate-y-1/2 items-center justify-center rounded-full bg-white/10 text-white transition hover:translate-x-0.5 hover:bg-white/20 sm:flex md:right-10"><ChevronRight className="size-6" /></button>

      <div key={reel.id} className="anim-pop relative aspect-[9/16] h-[min(86vh,780px)] max-w-[94vw] overflow-hidden rounded-2xl bg-black shadow-2xl">
        {embed ? (
          <iframe src={embed} title={`Instagram reel by @${reel.handle}`} className="size-full bg-white" allow="autoplay; encrypted-media; picture-in-picture" allowFullScreen loading="lazy" />
        ) : (
          <>
            <video
              ref={video}
              src={reel.videoUrl}
              poster={reel.posterUrl}
              autoPlay
              playsInline
              muted={muted}
              onClick={togglePlay}
              onTimeUpdate={(e) => setProgress(e.currentTarget.currentTime / (e.currentTarget.duration || 1))}
              onEnded={next}
              className="size-full cursor-pointer object-cover"
            />
            <div className="pointer-events-none absolute inset-x-0 top-0 h-28 bg-gradient-to-b from-black/50 to-transparent" />
            <div className="pointer-events-none absolute inset-x-0 bottom-0 h-40 bg-gradient-to-t from-black/60 to-transparent" />
            <div className="absolute inset-x-3 top-3 flex gap-1">
              {reels.map((r, i) => (
                <button key={r.id} onClick={() => onIndex(i)} aria-label={`Reel ${i + 1}`} className="h-[3px] flex-1 overflow-hidden rounded-full bg-white/30">
                  <span className="block h-full bg-white" style={{ width: i < index ? '100%' : i === index ? `${progress * 100}%` : '0%' }} />
                </button>
              ))}
            </div>
            <div className="absolute left-4 right-4 top-7 flex items-center justify-between text-white">
              <div className="flex items-center gap-2.5">
                <Avatar src={reel.avatarUrl} name={reel.handle} size={32} className="ring-2 ring-white/70" />
                <div className="leading-tight">
                  <div className="text-sm">@{reel.handle}</div>
                  {reel.venue && <div className="text-xs text-white/70">at {reel.venue}</div>}
                </div>
              </div>
              <div className="flex gap-1">
                <button onClick={togglePlay} aria-label={paused ? 'Play' : 'Pause'} className="flex size-9 items-center justify-center rounded-full hover:bg-white/15">{paused ? <Play className="size-4 fill-white" /> : <Pause className="size-4 fill-white" />}</button>
                <button onClick={() => setMuted((m) => !m)} aria-label={muted ? 'Unmute' : 'Mute'} className="flex size-9 items-center justify-center rounded-full hover:bg-white/15">{muted ? <VolumeX className="size-4" /> : <Volume2 className="size-4" />}</button>
              </div>
            </div>
            {paused && <Play className="pointer-events-none absolute left-1/2 top-1/2 size-14 -translate-x-1/2 -translate-y-1/2 fill-white text-white drop-shadow-lg" />}
            <div className="absolute bottom-5 left-4 flex items-center gap-1.5 text-sm text-white"><Eye className="size-4" />{fmt.compact(reel.views)} views</div>
          </>
        )}
      </div>
    </div>,
    document.body,
  )
}

/** Fan of tilted reel cards; hover previews the clip, click opens the player. */
export function ReelArc({ reels, onOpen }: { reels: LandingReel[]; onOpen: (i: number) => void }) {
  const [hover, setHover] = useState<number | null>(null)
  // Duplicate around the edges so the fan always looks full, like the design.
  const n = reels.length
  const slots = n ? [-4, -3, -2, -1, 0, 1, 2, 3, 4].map((o) => ({ o, i: ((Math.floor(n / 2) + o) % n + n) % n })) : []
  return (
    <div className="relative h-[420px] overflow-hidden md:h-[600px]" style={{ ['--gap' as string]: 'clamp(180px, 19.2vw, 276px)' }}>
      {slots.map(({ o, i }) => {
        const r = reels[i]
        const a = Math.abs(o)
        const lifted = hover === o
        return (
          <button
            key={o}
            type="button"
            aria-label={`Play reel by @${r.handle}`}
            onMouseEnter={() => setHover(o)}
            onMouseLeave={() => setHover(null)}
            onFocus={() => setHover(o)}
            onBlur={() => setHover(null)}
            onClick={() => onOpen(i)}
            className="group absolute left-1/2 top-7 h-[300px] w-[166px] origin-bottom rounded-[18px] border-[4px] border-white bg-tint text-left shadow-[0_14px_40px_-14px_rgba(42,26,62,.35)] transition-[transform,box-shadow] duration-500 ease-[cubic-bezier(.2,.8,.2,1)] md:h-[432px] md:w-[238px]"
            style={{
              transform: `translateX(calc(-50% + ${o} * var(--gap))) translateY(${lifted ? -16 : [0, 14, 40, 86, 150][a]}px) rotate(${lifted ? 0 : o * 3.2}deg) scale(${lifted ? 1.04 : 1})`,
              zIndex: lifted ? 30 : 10 - a,
            }}
          >
            <span className="absolute inset-0 overflow-hidden rounded-[14px]">
              <img src={r.posterUrl} alt="" loading={a > 2 ? 'lazy' : 'eager'} className={cx('size-full object-cover transition duration-700 group-hover:scale-105', lifted && r.videoUrl && 'opacity-0')} />
              {lifted && r.videoUrl && <video src={r.videoUrl} autoPlay muted loop playsInline className="anim-fade absolute inset-0 size-full object-cover" />}
              <span className="absolute inset-0 bg-gradient-to-t from-black/45 via-transparent to-transparent" />
              <span className={cx('absolute left-1/2 top-1/2 flex size-12 -translate-x-1/2 -translate-y-1/2 items-center justify-center rounded-full bg-white/25 backdrop-blur-sm transition duration-300 group-hover:scale-110 group-hover:bg-white/40', lifted && r.videoUrl && 'opacity-0')}>
                <Play className="size-5 fill-white text-white" />
              </span>
              <span className="absolute bottom-3 left-3 flex items-center gap-2 text-[13px] text-white">
                <Avatar src={r.avatarUrl} name={r.handle} size={26} className="ring-1 ring-white/70" />@{r.handle}
              </span>
              {lifted && <span className="anim-fade absolute right-3 top-3 flex items-center gap-1 rounded-full bg-black/35 px-2 py-0.5 text-[11px] text-white"><Eye className="size-3" />{fmt.compact(r.views)}</span>}
            </span>
          </button>
        )
      })}
    </div>
  )
}

export function DemoModal({ open, onClose }: { open: boolean; onClose: () => void }) {
  useLockBody(open)
  useEffect(() => {
    if (!open) return
    const h = (e: KeyboardEvent) => e.key === 'Escape' && onClose()
    window.addEventListener('keydown', h)
    return () => window.removeEventListener('keydown', h)
  }, [open, onClose])
  if (!open) return null
  return createPortal(
    <div className="anim-fade fixed inset-0 z-[70] flex items-center justify-center bg-[#140c20]/85 p-4 backdrop-blur-sm" onMouseDown={(e) => e.target === e.currentTarget && onClose()} role="dialog" aria-modal="true" aria-label="WeCollab demo">
      <div className="anim-pop relative w-full max-w-[1100px]">
        <button onClick={onClose} aria-label="Close" className="absolute -top-12 right-0 flex size-10 items-center justify-center rounded-full bg-white/10 text-white transition hover:rotate-90 hover:bg-white/20"><X className="size-5" /></button>
        <video src="/video/demo.mp4" poster="/video/demo.jpg" controls autoPlay playsInline className="aspect-[1120/700] w-full rounded-xl bg-black shadow-2xl" />
      </div>
    </div>,
    document.body,
  )
}
