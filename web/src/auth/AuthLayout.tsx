import { useEffect, useState, type ReactNode } from 'react'
import { Link, useNavigate } from 'react-router-dom'
import { Building2, ChevronLeft, Gem, PartyPopper, User as UserIcon } from 'lucide-react'
import { Avatar, Button, VerifiedBadge, cx } from '@/components/ui'
import type { Provider } from '@/lib/api'

const QUOTES = [
  { q: 'No agency, no budget, no chasing. We trade a flat white and a croissant, creators bring the content. Best marketing decision we made this year!', n: 'CupCup', f: '26K followers', img: '/img/creators/3.jpg' },
  { q: 'Our weekend brunch is fully booked since local creators started posting about it. We pick who comes, and the stats make it easy.', n: 'Bluebake', f: '18K followers', img: '/img/creators/1.jpg' },
  { q: 'We published our first campaign on Monday and had six applications by Wednesday. The content is better than what we paid an agency for.', n: 'Paris Bistro', f: '41K followers', img: '/img/creators/4.jpg' },
  { q: 'Every collab is tracked in one place, from the visit to the Reel. It saves our team hours every week.', n: 'Lunaveer', f: '12K followers', img: '/img/creators/5.jpg' },
]

function QuotePanel() {
  const [i, setI] = useState(0)
  useEffect(() => {
    const t = setInterval(() => setI((x) => (x + 1) % QUOTES.length), 6000)
    return () => clearInterval(t)
  }, [])
  const q = QUOTES[i]
  return (
    <div className="flex h-full flex-col justify-between px-10 py-10 lg:px-[60px]">
      <div />
      <div key={i} className="anim-fade max-w-[480px]">
        <svg width="60" height="44" viewBox="0 0 60 44" fill="none" aria-hidden><path d="M8 0c6 0 10 4 10 11 0 12-8 22-17 25l-1-3c5-3 9-8 9-13-5 0-9-4-9-9S3 0 8 0zm32 0c6 0 10 4 10 11 0 12-8 22-17 25l-1-3c5-3 9-8 9-13-5 0-9-4-9-9s3-11 8-11z" fill="#9C8AB3" /></svg>
        <p className="mt-10 text-[24px] leading-[1.3] tracking-[-0.02em] text-white">“{q.q}”</p>
        <div className="mt-10 flex items-center gap-3">
          <Avatar src={q.img} name={q.n} size={56} className="ring-2 ring-white" />
          <div>
            <div className="flex items-center gap-1.5 text-white">{q.n}<VerifiedBadge /></div>
            <div className="text-sm text-white/55">{q.f}</div>
          </div>
        </div>
      </div>
      <div className="grid grid-cols-4 gap-2">
        {QUOTES.map((_, k) => (
          <button key={k} aria-label={`Quote ${k + 1}`} onClick={() => setI(k)} className="py-2">
            <div className={cx('h-0.5 rounded', k === i ? 'bg-white' : 'bg-white/20')} />
          </button>
        ))}
      </div>
    </div>
  )
}

const STEPS = [
  { key: 'account', t: 'Account', d: "Let's get you set up", i: UserIcon },
  { key: 'company', t: 'Company', d: 'Tell us about your business', i: Building2 },
  { key: 'feedback', t: 'Feedback', d: 'Help us improve our partner outreach', i: Gem },
  { key: 'welcome', t: 'Welcome', d: 'Your account is ready', i: PartyPopper },
]

function StepsPanel({ active }: { active: number }) {
  return (
    <div className="px-10 py-10 lg:px-[60px]">
      <ol>
        {STEPS.map((s, k) => {
          const on = k <= active
          const Icon = s.i
          return (
            <li key={s.key} className="relative flex gap-4 pb-12 last:pb-0">
              {k < STEPS.length - 1 && <span className={cx('absolute left-[19px] top-11 h-[calc(100%-48px)] w-px', k < active ? 'bg-white/60' : 'bg-white/20')} />}
              <span className={cx('flex size-10 shrink-0 items-center justify-center rounded-full', on ? 'bg-white text-ink' : 'bg-white/15 text-white/40')}>
                <Icon className="size-[18px]" strokeWidth={1.5} />
              </span>
              <div>
                <div className={cx('text-[17px]', on ? 'text-white' : 'text-white/40')}>{s.t}</div>
                <div className={cx('text-[13px]', on ? 'text-white/60' : 'text-white/30')}>{s.d}</div>
              </div>
            </li>
          )
        })}
      </ol>
    </div>
  )
}

export function AuthLayout({ children, back, step, footer, wide }: { children: ReactNode; back?: string | (() => void); step?: number; footer?: ReactNode; wide?: boolean }) {
  const nav = useNavigate()
  return (
    <div className="grid min-h-screen bg-white lg:grid-cols-[1.4fr_1fr]">
      <div className="flex min-h-screen flex-col px-6 py-6 md:px-10 md:py-8">
        <div className="flex items-center justify-between">
          <Link to="/" className="font-display text-[26px] tracking-[-0.035em] text-ink">WeCollab</Link>
          {back && (
            <button onClick={() => (typeof back === 'string' ? nav(back) : back())} className="flex items-center gap-1.5 text-sm text-ink-3 hover:text-ink">
              <ChevronLeft className="size-4" />Back
            </button>
          )}
        </div>
        <div className="flex flex-1 items-center justify-center py-10">
          <div className={cx('w-full', wide ? 'max-w-[500px]' : 'max-w-[500px]')}>{children}</div>
        </div>
        {footer && <div className="text-center text-sm text-body">{footer}</div>}
      </div>
      <aside className="hidden bg-ink-2 lg:block">
        {step === undefined ? <QuotePanel /> : <StepsPanel active={step} />}
      </aside>
    </div>
  )
}

export function AuthTitle({ title, sub }: { title: ReactNode; sub?: ReactNode }) {
  return (
    <div className="mb-9 text-center">
      <h1 className="text-[34px] leading-tight tracking-[-0.035em] text-ink md:text-[40px]">{title}</h1>
      {sub && <p className="mt-3 text-[15px] text-body">{sub}</p>}
    </div>
  )
}

export function GoogleIcon() {
  return (
    <svg viewBox="0 0 24 24" className="size-[18px]" aria-hidden>
      <path fill="#4285F4" d="M23.5 12.3c0-.8-.1-1.6-.2-2.3H12v4.5h6.5c-.3 1.5-1.1 2.7-2.4 3.6v3h3.9c2.2-2.1 3.5-5.1 3.5-8.8z" />
      <path fill="#34A853" d="M12 24c3.2 0 6-1.1 8-2.9l-3.9-3c-1.1.7-2.5 1.2-4.1 1.2-3.1 0-5.8-2.1-6.7-5H1.3v3.1C3.3 21.4 7.3 24 12 24z" />
      <path fill="#FBBC05" d="M5.3 14.3c-.2-.7-.4-1.5-.4-2.3s.1-1.6.4-2.3V6.6h-4C.5 8.2 0 10 0 12s.5 3.8 1.3 5.4l4-3.1z" />
      <path fill="#EA4335" d="M12 4.8c1.8 0 3.3.6 4.6 1.8l3.4-3.4C18 1.2 15.2 0 12 0 7.3 0 3.3 2.6 1.3 6.6l4 3.1c.9-2.9 3.6-4.9 6.7-4.9z" />
    </svg>
  )
}

export function AppleIcon({ className = 'size-[18px]' }: { className?: string }) {
  return <svg viewBox="0 0 24 24" className={className} fill="currentColor" aria-hidden><path d="M16.4 12.6c0-2.6 2.1-3.8 2.2-3.9-1.2-1.8-3.1-2-3.7-2-1.6-.2-3.1.9-3.9.9-.8 0-2-.9-3.4-.9-1.7 0-3.3 1-4.2 2.6-1.8 3.1-.5 7.7 1.3 10.2.9 1.2 1.9 2.6 3.2 2.6 1.3-.1 1.8-.8 3.3-.8 1.6 0 2 .8 3.4.8 1.4 0 2.3-1.3 3.1-2.5 1-1.4 1.4-2.8 1.4-2.9-.1 0-2.7-1-2.7-4.1zM13.9 5c.7-.9 1.2-2 1-3.2-1 .1-2.2.7-3 1.5-.6.7-1.2 1.9-1 3.1 1.1.1 2.3-.6 3-1.4z" /></svg>
}

export function InstagramIcon({ className = 'size-[18px]' }: { className?: string }) {
  return (
    <svg viewBox="0 0 24 24" className={className} aria-hidden>
      <defs><radialGradient id="igg" cx="30%" cy="107%" r="150%"><stop offset="0" stopColor="#fdf497" /><stop offset=".05" stopColor="#fdf497" /><stop offset=".45" stopColor="#fd5949" /><stop offset=".6" stopColor="#d6249f" /><stop offset=".9" stopColor="#285AEB" /></radialGradient></defs>
      <rect x="2" y="2" width="20" height="20" rx="6" fill="url(#igg)" />
      <rect x="6.2" y="6.2" width="11.6" height="11.6" rx="3.6" fill="none" stroke="#fff" strokeWidth="1.7" />
      <circle cx="12" cy="12" r="2.9" fill="none" stroke="#fff" strokeWidth="1.7" /><circle cx="16.3" cy="7.7" r="1" fill="#fff" />
    </svg>
  )
}

export const PROVIDERS: { id: Provider; name: string; icon: React.ReactNode }[] = [
  { id: 'google', name: 'Google', icon: <GoogleIcon /> },
  { id: 'apple', name: 'Apple', icon: <AppleIcon /> },
  { id: 'instagram', name: 'Instagram', icon: <InstagramIcon /> },
]

/** Full-page redirect into the provider's OAuth flow (handled by the API). */
export function startOAuth(provider: Provider, returnTo = '/app/campaigns') {
  window.location.href = `/api/auth/oauth/${provider}/start?returnTo=${encodeURIComponent(returnTo)}`
}

export function SocialButtons({ verb = 'Continue', returnTo }: { verb?: string; returnTo?: string }) {
  const [busy, setBusy] = useState<Provider | null>(null)
  return (
    <div className="space-y-3">
      {PROVIDERS.map((p) => (
        <Button key={p.id} type="button" variant="secondary" block size="lg" loading={busy === p.id} disabled={!!busy && busy !== p.id}
          className="!text-sm font-normal transition-transform hover:-translate-y-px"
          onClick={() => { setBusy(p.id); startOAuth(p.id, returnTo) }}>
          {busy !== p.id && p.icon}{verb} with {p.name}
        </Button>
      ))}
    </div>
  )
}
export function OrDivider() {
  return (
    <div className="my-6 flex items-center gap-4 text-[13px] text-muted">
      <span className="h-px flex-1 bg-line" />or<span className="h-px flex-1 bg-line" />
    </div>
  )
}

export function CodeInput({ value, onChange }: { value: string; onChange: (v: string) => void }) {
  const refs: (HTMLInputElement | null)[] = []
  const set = (i: number, ch: string) => {
    const arr = value.padEnd(6, ' ').split('')
    arr[i] = ch || ' '
    onChange(arr.join('').trimEnd())
  }
  return (
    <div className="flex items-center justify-center gap-2.5 md:gap-3" onPaste={(e) => {
      const d = e.clipboardData.getData('text').replace(/\D/g, '').slice(0, 6)
      if (d) { e.preventDefault(); onChange(d); refs[Math.min(d.length, 5)]?.focus() }
    }}>
      {Array.from({ length: 6 }).map((_, i) => (
        <span key={i} className="contents">
          {i === 3 && <span className="w-3 border-t border-faint" aria-hidden />}
          <input
            ref={(el) => { refs[i] = el }}
            inputMode="numeric"
            maxLength={1}
            aria-label={`Digit ${i + 1}`}
            value={(value[i] ?? '').trim()}
            placeholder="0"
            onChange={(e) => {
              const ch = e.target.value.replace(/\D/g, '').slice(-1)
              set(i, ch)
              if (ch) refs[i + 1]?.focus()
            }}
            onKeyDown={(e) => {
              if (e.key === 'Backspace' && !(value[i] ?? '').trim()) refs[i - 1]?.focus()
            }}
            className="size-12 rounded-lg border border-line text-center text-lg text-ink outline-none placeholder:text-faint focus:border-accent focus:ring-2 focus:ring-accent/15 md:size-[52px]"
          />
        </span>
      ))}
    </div>
  )
}

export function useCountdown(initial: number) {
  const [left, setLeft] = useState(initial)
  useEffect(() => {
    if (left <= 0) return
    const t = setTimeout(() => setLeft((x) => x - 1), 1000)
    return () => clearTimeout(t)
  }, [left])
  return [left, setLeft] as const
}
