import { useEffect, useState, type ReactNode } from 'react'
import {
  ArrowLeft, ArrowRight, ArrowRightLeft, Check, CircleDollarSign, Gift, Image as ImageIcon, PlaySquare, Repeat2, Star,
  BedDouble, UtensilsCrossed, AtSign, Play,
} from 'lucide-react'
import { Avatar, Badge, VerifiedBadge, cx } from '@/components/ui'
import { DemoModal, ReelArc, ReelPlayer, useReels } from './reels'
import { Container, CtaButtons, Faq, FromTheBlog, HOME_FAQ, PricingCards, Reveal, SectionTitle, cardHover } from './sections'

function HeroChips() {
  return (
    <>
      <div className="anim-float pointer-events-none absolute left-[7%] top-[40%] z-40 hidden items-center gap-2.5 rounded-xl bg-white/95 py-2 pl-2 pr-4 shadow-[0_14px_34px_-14px_rgba(42,26,62,.35)] backdrop-blur md:flex">
        <img src="/img/hero/3.jpg" alt="" className="size-9 rounded-lg object-cover" />
        <div className="leading-tight">
          <div className="text-[13px] text-ink">Brunch for two</div>
          <div className="text-[11px] text-muted">In exchange → 2 stories</div>
        </div>
      </div>
      <div className="anim-float-slow pointer-events-none absolute right-[11%] top-[22%] z-40 hidden rounded-xl bg-white/95 px-3.5 py-3 shadow-[0_14px_34px_-14px_rgba(42,26,62,.35)] backdrop-blur md:block">
        <div className="text-[11px] text-muted">New applicants</div>
        <div className="mt-1.5 flex items-center gap-2">
          <div className="flex -space-x-2">{[1, 4, 5].map((i) => <Avatar key={i} src={`/img/creators/${i}.jpg`} size={26} className="ring-2 ring-white" />)}</div>
          <span className="text-[13px] font-medium text-ink">+12 creators</span>
        </div>
      </div>
    </>
  )
}

function Hero({ onDemo }: { onDemo: () => void }) {
  const { data: reels = [] } = useReels()
  const [playing, setPlaying] = useState<number | null>(null)
  return (
    <section className="pt-16 md:pt-[96px]">
      <Container>
        <div className="mx-auto max-w-[760px] text-center">
          <h1 className="anim-pop text-[40px] leading-[1.1] tracking-[-0.04em] text-ink md:text-[60px]">
            Exchange your product<br className="hidden sm:block" /> or service for content.
          </h1>
          <p className="mx-auto mt-6 max-w-[560px] text-[15px] leading-relaxed text-body md:text-base">
            WeCollab connects you with local creators in Baku. Offer a meal, service, or stay, they create photos, videos, and reviews you can use anywhere.
          </p>
          <div className="mt-8 flex flex-wrap items-center justify-center gap-3">
            <CtaButtons secondary="none" />
            <button onClick={onDemo} className="group inline-flex h-10 items-center gap-2 rounded-lg border border-line-2 bg-white px-4 text-sm font-medium text-ink transition hover:-translate-y-px hover:border-ink-3/40 hover:bg-soft">
              <Play className="size-3.5 fill-ink transition-transform group-hover:scale-125" />Watch a 1-min demo
            </button>
          </div>
        </div>
      </Container>
      <div className="relative mt-8 md:mt-10">
        {reels.length > 0 ? <ReelArc reels={reels} onOpen={setPlaying} /> : <div className="h-[420px] md:h-[600px]" />}
        <HeroChips />
      </div>
      <Container className="pb-16 md:pb-[80px]">
        <ul className="flex flex-wrap items-center justify-center gap-x-8 gap-y-3 text-[13px] text-body">
          {['No commissions', 'Instagram and TikTok verified creators', 'Free for founding venues until launch'].map((t) => (
            <li key={t} className="flex items-center gap-2"><Check className="size-4 text-accent" />{t}</li>
          ))}
        </ul>
      </Container>
      <ReelPlayer reels={reels} index={playing} onIndex={setPlaying} onClose={() => setPlaying(null)} />
    </section>
  )
}

function TradeRow({ icon, children }: { icon: ReactNode; children: ReactNode }) {
  return (
    <li className="group flex h-[62px] items-center gap-3.5 rounded-xl border border-line bg-white px-3.5 text-[15px] text-ink transition duration-300 hover:-translate-y-0.5 hover:border-accent/40 hover:shadow-[0_12px_26px_-18px_rgba(42,26,62,.45)]">
      <span className="flex size-9 items-center justify-center rounded-lg bg-tint text-accent transition-colors group-hover:bg-accent group-hover:text-white">{icon}</span>
      {children}
    </li>
  )
}

function FairTrade() {
  const offer: [ReactNode, string][] = [
    [<UtensilsCrossed className="size-[18px]" strokeWidth={1.5} />, 'Brunch for two'],
    [<Gift className="size-[18px]" strokeWidth={1.5} />, 'A tasting box'],
    [<BedDouble className="size-[18px]" strokeWidth={1.5} />, "A night's stay"],
    [<CircleDollarSign className="size-[18px]" strokeWidth={1.5} />, 'Or a fee, if you want'],
  ]
  const get: [ReactNode, string][] = [
    [<PlaySquare className="size-[18px]" strokeWidth={1.5} />, 'Instagram Reels and TikToks'],
    [<AtSign className="size-[18px]" strokeWidth={1.5} />, 'Stories with your tag'],
    [<ImageIcon className="size-[18px]" strokeWidth={1.5} />, 'Photos for your own channels'],
    [<Star className="size-[18px]" strokeWidth={1.5} />, 'Google reviews'],
  ]
  return (
    <Container className="pb-20 md:pb-[100px]">
      <Reveal className="mx-auto max-w-[1160px] rounded-2xl bg-soft px-6 py-10 md:px-16 md:py-16">
        <div className="grid items-center gap-10 md:grid-cols-[1fr_auto_1fr] md:gap-12">
          <div>
            <div className="mb-4 text-xs font-semibold tracking-[0.06em] text-primary-ink">YOU OFFER</div>
            <ul className="space-y-3">{offer.map(([i, t]) => <TradeRow key={t} icon={i}>{t}</TradeRow>)}</ul>
          </div>
          <div className="mx-auto max-w-[260px] text-center">
            <div className="relative mx-auto size-[112px]">
              <span className="anim-ring absolute inset-0 rounded-full bg-primary/30" />
              <span className="absolute inset-0 rounded-full bg-primary/25" />
              <span className="absolute inset-[16px] flex items-center justify-center rounded-full bg-primary text-ink shadow-[0_10px_24px_-10px_rgba(239,171,44,.9)]"><ArrowRightLeft className="size-7" /></span>
            </div>
            <h3 className="mt-7 text-[30px] tracking-[-0.02em] text-ink">A fair trade</h3>
            <p className="mt-3 text-sm leading-relaxed text-body">You set what you give and what you want back. Creators decide if it's for them.</p>
          </div>
          <div>
            <div className="mb-4 text-xs font-semibold tracking-[0.06em] text-accent">YOU GET</div>
            <ul className="space-y-3">{get.map(([i, t]) => <TradeRow key={t} icon={i}>{t}</TradeRow>)}</ul>
          </div>
        </div>
      </Reveal>
    </Container>
  )
}

function CreatorStack() {
  const rows = [
    { n: 'Aynishan Guliyeva', f: '1.5M', img: 3, faded: true },
    { n: 'Aysel Chick', f: '24K', img: 2 },
    { n: 'Aynishan Guliyeva', f: '1.5M', img: 4, big: true },
    { n: 'Narmin Hayden', f: '38K', img: 1 },
    { n: 'Aynishan Guliyeva', f: '1.5M', img: 5, faded: true },
  ]
  return (
    <div className="flex h-[240px] flex-col items-center justify-center gap-2.5">
      {rows.map((r, i) => (
        <div key={i} className={cx('flex items-center gap-2.5 rounded-full bg-white pr-6 shadow-[0_4px_20px_-6px_rgba(42,26,62,.18)] transition-transform duration-500 group-hover:translate-x-1', r.big ? 'py-2 pl-2 group-hover:scale-105' : 'py-1.5 pl-1.5', r.faded && 'scale-90 opacity-30')}>
          <Avatar src={`/img/creators/${r.img}.jpg`} size={r.big ? 36 : 30} />
          <div>
            <div className={cx('flex items-center gap-1.5 text-ink', r.big ? 'text-[15px]' : 'text-[13px]')}>{r.n}<VerifiedBadge className="size-3.5" /></div>
            <div className="text-[11px] text-muted">{r.f} Followers</div>
          </div>
        </div>
      ))}
    </div>
  )
}

function ExchangeIllustration() {
  return (
    <div className="relative h-[240px]">
      <svg className="absolute inset-0 size-full" viewBox="0 0 300 240" fill="none" aria-hidden>
        <path d="M60 70 C 80 120, 110 115, 135 120" stroke="#F7B844" strokeDasharray="4 5" strokeWidth="1.5" className="dash-flow" />
        <path d="M165 120 C 190 125, 210 140, 225 170" stroke="#F7B844" strokeDasharray="4 5" strokeWidth="1.5" className="dash-flow" />
        {Array.from({ length: 5 }).map((_, i) => <line key={`h${i}`} x1="0" x2="300" y1={40 + i * 45} y2={40 + i * 45} stroke="#F1EEF5" />)}
        {Array.from({ length: 6 }).map((_, i) => <line key={`v${i}`} y1="0" y2="240" x1={25 + i * 55} x2={25 + i * 55} stroke="#F1EEF5" />)}
      </svg>
      <div className="absolute left-3 top-6 flex items-center gap-2.5 rounded-full bg-white py-1.5 pl-1.5 pr-5 shadow-[0_4px_20px_-6px_rgba(42,26,62,.18)] transition-transform duration-500 group-hover:-translate-y-1">
        <img src="/img/hero/3.jpg" alt="" className="size-9 rounded-full object-cover" />
        <div><div className="text-[13px] text-ink">Brunch for two guests</div><div className="text-[11px] text-muted">You offer · ₼60</div></div>
      </div>
      <div className="absolute left-1/2 top-[108px] flex size-8 -translate-x-1/2 items-center justify-center rounded-full bg-primary text-ink shadow-[0_0_0_6px_rgba(247,184,68,.2)] transition-transform duration-500 group-hover:rotate-180">
        <ArrowRightLeft className="size-4" />
      </div>
      <div className="absolute bottom-6 right-3 flex items-center gap-2.5 rounded-full bg-white py-1.5 pl-1.5 pr-5 shadow-[0_4px_20px_-6px_rgba(42,26,62,.18)] transition-transform duration-500 group-hover:translate-y-1">
        <Avatar src="/img/creators/2.jpg" size={36} />
        <div><div className="flex items-center gap-1 text-[13px] text-ink">Aysel posts <VerifiedBadge className="size-3.5" /></div><div className="text-[11px] text-muted">2 Instagram stories</div></div>
      </div>
    </div>
  )
}

function GrowthChart() {
  return (
    <div className="relative h-[240px]">
      <div className="space-y-2 text-[13px] text-ink">
        <div className="flex items-center gap-2"><span className="size-3 rounded-sm bg-primary" />Content</div>
        <div className="flex items-center gap-2"><span className="size-3 rounded-sm bg-accent" />Costs</div>
      </div>
      <svg className="absolute inset-x-0 bottom-0 h-[190px] w-full" viewBox="0 0 300 190" fill="none" aria-hidden preserveAspectRatio="none">
        {Array.from({ length: 5 }).map((_, i) => <line key={`h${i}`} x1="0" x2="300" y1={20 + i * 40} y2={20 + i * 40} stroke="#F1EEF5" />)}
        {Array.from({ length: 6 }).map((_, i) => <line key={`v${i}`} y1="0" y2="190" x1={25 + i * 55} x2={25 + i * 55} stroke="#F1EEF5" />)}
        <path d="M10 130 C 140 125, 220 100, 270 30" stroke="#F7B844" strokeWidth="2.5" pathLength={1} className="draw-line" />
        <path d="M10 140 C 140 140, 220 141, 270 141" stroke="#5E3A8C" strokeWidth="2.5" opacity=".75" />
        <circle cx="270" cy="30" r="14" fill="#F7B844" opacity=".2" className="origin-[270px_30px] transition-transform duration-500 group-hover:scale-150" /><circle cx="270" cy="30" r="8" fill="#F7B844" />
        <circle cx="270" cy="141" r="14" fill="#5E3A8C" opacity=".2" /><circle cx="270" cy="141" r="8" fill="#5E3A8C" />
      </svg>
    </div>
  )
}

function Benefits() {
  const cards = [
    { ill: <CreatorStack />, t: 'Connect with real content creators and influencers', d: 'Access a growing pool of verified creators and influencer, no cold DMs, just people ready to collab.' },
    { ill: <ExchangeIllustration />, t: 'Exchange products or services for authentic UGC content', d: 'Offer your product or service for real, user-generated content. Think TikTok, Reels, Stories.' },
    { ill: <GrowthChart />, t: 'Grow your content, not your costs', d: 'Get high-quality content at a fraction of the cost. No commissions, no hidden fees.' },
  ]
  return (
    <section className="bg-soft py-20 md:py-[110px]">
      <Container>
        <Reveal><SectionTitle title={<>Generate high-quality content without<br className="hidden md:block" /> any agency or long-term contracts</>} /></Reveal>
        <div className="mt-14 grid gap-6 md:grid-cols-3 md:gap-8">
          {cards.map((c, i) => (
            <Reveal key={c.t} delay={i * 90}>
              <div className={cx('group h-full rounded-xl border border-line bg-white p-5', cardHover)}>
                {c.ill}
                <h3 className="mt-8 text-[22px] leading-[1.2] tracking-[-0.02em] text-ink">{c.t}</h3>
                <p className="mt-3 text-sm text-body">{c.d}</p>
              </div>
            </Reveal>
          ))}
        </div>
        <CtaButtons className="mt-14" />
      </Container>
    </section>
  )
}

const STEPS = [
  { t: 'Publish a campaign', d: 'Describe your offer, the content you want and when creators can visit. Live in minutes.' },
  { t: 'Creators apply', d: 'Local creators apply with their reach and audience attached.' },
  { t: 'Pick who comes', d: 'Compare engagement, audience and past collabs, then accept with one click.' },
  { t: 'Get the content', d: 'Creators visit, post and tag you. Track views, reach and saves in one place.' },
]

function HowItWorks() {
  const [step, setStep] = useState(0)
  const [progress, setProgress] = useState(0)
  const [paused, setPaused] = useState(false)
  useEffect(() => {
    if (paused) return
    const started = Date.now() - progress * 6000
    const id = setInterval(() => {
      const p = Math.min(1, (Date.now() - started) / 6000)
      setProgress(p)
      if (p >= 1) { setProgress(0); setStep((s) => (s + 1) % STEPS.length) }
    }, 50)
    return () => clearInterval(id)
  }, [step, paused]) // eslint-disable-line react-hooks/exhaustive-deps
  return (
    <section id="how-it-works" className="scroll-mt-20 py-20 md:py-[110px]">
      <Container>
        <Reveal><SectionTitle title="Trade what you sell for content that sells" sub="Creators visit, enjoy your offer and post about it. You keep the content." /></Reveal>
        <div className="mt-14 grid gap-6 sm:grid-cols-2 md:mt-[70px] lg:grid-cols-4 lg:gap-8" onMouseEnter={() => setPaused(true)} onMouseLeave={() => setPaused(false)}>
          {STEPS.map((s, i) => (
            <button key={s.t} onClick={() => { setStep(i); setProgress(0) }} className="group text-left" aria-current={i === step}>
              <div className="h-0.5 w-full bg-line">
                <div className="h-full bg-accent transition-[width] duration-75" style={{ width: i === step ? `${progress * 100}%` : '0%' }} />
              </div>
              <div className="mt-5 text-[13px] text-accent">Step {i + 1}</div>
              <h3 className={cx('mt-2 text-xl tracking-[-0.02em] transition-colors', i === step ? 'text-ink' : 'text-ink/70 group-hover:text-ink')}>{s.t}</h3>
              <p className="mt-2 text-sm text-body">{s.d}</p>
            </button>
          ))}
        </div>
        <Reveal className="mt-12">
          <div className="overflow-hidden rounded-xl border border-line bg-page shadow-[0_30px_60px_-30px_rgba(42,26,62,.25)]">
            <img key={step} src={`/img/steps/${step + 1}.webp`} alt={STEPS[step].t} className="anim-fade aspect-[1440/900] w-full object-cover object-top" />
          </div>
        </Reveal>
        <CtaButtons className="mt-14" />
      </Container>
    </section>
  )
}

function DealCard({ img, chip, chipTone, gives, badge, badgeTone, title, desc, points }: {
  img: string; chip: string; chipTone: 'warning' | 'accent'; gives: string; badge: string; badgeTone: 'warning' | 'accent'; title: string; desc: string; points: string[]
}) {
  return (
    <div className={cx('group overflow-hidden rounded-xl border border-line bg-white', cardHover)}>
      <div className="relative h-[260px] overflow-hidden">
        <img src={img} alt="" className="size-full object-cover transition duration-700 group-hover:scale-105" loading="lazy" />
        <div className="absolute left-4 top-4 flex items-center gap-2 rounded-full bg-white py-1 pl-1 pr-3 text-[13px] text-ink shadow-sm">
          <Badge tone={chipTone} className="!h-6 !rounded-full !px-2.5 !text-[13px] !font-normal">{chip}</Badge>
          <Repeat2 className="size-3.5 text-ink-3" />{gives}
        </div>
      </div>
      <div className="p-6">
        <Badge tone={badgeTone} className="!h-6 !px-2 !text-[13px] !font-normal">{badge}</Badge>
        <h3 className="mt-4 text-[26px] tracking-[-0.02em] text-ink">{title}</h3>
        <p className="mt-2 text-sm leading-relaxed text-body">{desc}</p>
        <ul className="mt-5 space-y-3">{points.map((p) => <li key={p} className="flex items-center gap-3 text-sm text-ink"><Check className="size-4 text-accent" />{p}</li>)}</ul>
        <a href="#how-it-works" className="mt-7 inline-flex items-center gap-1.5 text-sm text-accent">How does it works <ArrowRight className="size-4 transition-transform group-hover:translate-x-1" /></a>
      </div>
    </div>
  )
}

function Deals() {
  return (
    <section className="bg-soft py-20 md:py-[100px]">
      <Container>
        <Reveal><SectionTitle title="Barter, pay, or both. You set the deal." sub="Most venues start with barter. Add a fee when you want bigger creators or more content." /></Reveal>
        <div className="mx-auto mt-14 grid max-w-[1040px] gap-8 md:grid-cols-2">
          <Reveal>
            <DealCard img="/img/blog/1.jpg" chip="Brunch for two" chipTone="warning" gives="2 Instagram Stories" badge="Most venues start here" badgeTone="warning" title="Barter collabs"
              desc="Trade something you already sell for content: a meal, a tasting box, a night's stay. No cash changes hands."
              points={['Pay with your product or service', 'Pick the content you want back', 'Unlimited offers on every plan']} />
          </Reveal>
          <Reveal delay={90}>
            <DealCard img="/img/hero/2.jpg" chip="Brunch for two + $" chipTone="accent" gives="1 Reel and 1 Story" badge="For bigger campaigns" badgeTone="accent" title="Paid collabs"
              desc="Add a fee on top of your offer, or pay only. Paid offers are tagged for creators, so the ones who want them find them."
              points={['Barter + fee, or fee only', 'Attract larger creators and more deliverables', 'We handle the payment']} />
          </Reveal>
        </div>
      </Container>
    </section>
  )
}

const TESTIMONIALS = [
  { q: 'We have gotten quality creators that help us have consistent content to use for social media posts and advertising. The platform is very intuitive and easy to use.', n: 'Javidan S.', c: 'Bluebake', img: '/img/misc/testimonial-1.jpg' },
  { q: 'No agency, no budget, no chasing. We trade a flat white and a croissant, creators bring the content. Best marketing decision we made this year!', n: 'Farhad M.', c: 'CupCup', img: '/img/misc/testimonial-2.jpg' },
  { q: 'Our weekend brunch is fully booked since local creators started posting about it. We pick who comes, and the stats make it easy.', n: 'Khatira V.', c: 'SecondCup', img: '/img/misc/testimonial-3.jpg' },
]

function Testimonials() {
  const [i, setI] = useState(0)
  const [progress, setProgress] = useState(0)
  useEffect(() => {
    const started = Date.now()
    const id = setInterval(() => {
      const p = Math.min(1, (Date.now() - started) / 7000)
      setProgress(p)
      if (p >= 1) setI((x) => (x + 1) % TESTIMONIALS.length)
    }, 60)
    return () => clearInterval(id)
  }, [i])
  const t = TESTIMONIALS[i]
  return (
    <section className="py-20 md:py-[100px]">
      <Container>
        <div className="grid gap-10 md:grid-cols-2 md:gap-16">
          <div className="flex flex-col">
            <blockquote key={i} className="anim-pop text-[26px] leading-[1.25] tracking-[-0.025em] text-ink md:text-[32px]">“{t.q}”</blockquote>
            <div className="mt-12 grid grid-cols-3 gap-4 md:mt-auto">
              {TESTIMONIALS.map((x, k) => (
                <button key={x.n} onClick={() => setI(k)} className="group text-left">
                  <div className="h-0.5 bg-line"><div className="h-full bg-ink" style={{ width: k === i ? `${progress * 100}%` : '0%' }} /></div>
                  <div className={cx('mt-5 text-sm transition-colors', k === i ? 'text-ink' : 'text-ink/60 group-hover:text-ink')}>{x.n}</div>
                  <div className="text-[13px] text-muted">{x.c}</div>
                </button>
              ))}
            </div>
          </div>
          <div className="group relative aspect-[430/510] overflow-hidden rounded-xl bg-tint">
            <img key={t.img} src={t.img} alt="" className="anim-fade size-full object-cover transition duration-700 group-hover:scale-[1.03]" />
            <div className="absolute bottom-5 right-5 flex gap-2">
              <button aria-label="Previous" onClick={() => setI((i + TESTIMONIALS.length - 1) % TESTIMONIALS.length)} className="flex size-10 items-center justify-center rounded-full bg-white text-ink shadow transition hover:-translate-x-0.5 hover:bg-soft"><ArrowLeft className="size-4" /></button>
              <button aria-label="Next" onClick={() => setI((i + 1) % TESTIMONIALS.length)} className="flex size-10 items-center justify-center rounded-full bg-white text-ink shadow transition hover:translate-x-0.5 hover:bg-soft"><ArrowRight className="size-4" /></button>
            </div>
          </div>
        </div>
      </Container>
    </section>
  )
}

export default function Home() {
  const [demo, setDemo] = useState(false)
  return (
    <>
      <Hero onDemo={() => setDemo(true)} />
      <FairTrade />
      <Benefits />
      <HowItWorks />
      <Deals />
      <Testimonials />
      <section className="bg-soft py-20 md:py-[100px]">
        <Container>
          <Reveal><SectionTitle title="Pricing that pays for itself" sub="Free for creators. One simple monthly plan for venues, agreed together on a short call." className="mb-14" /></Reveal>
          <Reveal><PricingCards /></Reveal>
          <div className="mt-20 md:mt-[100px]"><Faq items={HOME_FAQ} /></div>
        </Container>
      </section>
      <div className="pt-20 md:pt-[100px]"><FromTheBlog /></div>
      <DemoModal open={demo} onClose={() => setDemo(false)} />
    </>
  )
}
