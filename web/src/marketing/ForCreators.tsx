import { CircleDollarSign, Heart, ShoppingBag, Store, Play } from 'lucide-react'
import type { ReactNode } from 'react'
import { Avatar, Badge, Button, cx } from '@/components/ui'
import { Container, Reveal, SectionTitle, cardHover } from './sections'
import { StoreBadges } from './StoreBadge'

const chipShadow = 'shadow-[0_14px_34px_-14px_rgba(42,26,62,.35)]'

function PhoneCampaign({ img, venue, title, video, children }: { img: string; venue: string; title: string; video?: boolean; children: ReactNode }) {
  return (
    <div className="overflow-hidden rounded-xl border border-line bg-white">
      <div className="relative h-[118px] overflow-hidden">
        <img src={img} alt="" className="size-full object-cover" />
        {video && <span className="absolute left-1/2 top-1/2 flex size-8 -translate-x-1/2 -translate-y-1/2 items-center justify-center rounded-full bg-white/85"><Play className="size-3.5 fill-ink text-ink" /></span>}
      </div>
      <div className="px-3 py-2.5">
        <div className="text-[10px] text-muted">{venue}</div>
        <div className="mt-0.5 text-[13px] text-ink">{title}</div>
        <div className="mt-2 flex gap-1.5">{children}</div>
      </div>
    </div>
  )
}

function HeroPhone() {
  return (
    <div className="relative mx-auto w-full max-w-[420px] py-6 md:py-0">
      <div className="relative mx-auto w-[260px] rounded-[38px] border-[6px] border-ink bg-white p-3.5 pb-5 shadow-[0_40px_80px_-40px_rgba(42,26,62,.45)] md:w-[280px]">
        <div className="px-1 pt-3 text-[19px] tracking-[-0.02em] text-ink">Campaigns for you</div>
        <div className="mt-3 flex gap-1.5 px-1 text-[11px]">
          {['All', 'Paid', 'Food', 'Nightlife'].map((t, i) => (
            <span key={t} className={cx('rounded-full px-2.5 py-1', i === 0 ? 'bg-ink text-white' : 'bg-tint text-ink-3')}>{t}</span>
          ))}
        </div>
        <div className="mt-3 space-y-3">
          <PhoneCampaign img="/img/hero/7.jpg" venue="CupCup · Nasimi" title="Coffee and cake for two">
            <Badge tone="success">You're a match</Badge><Badge tone="warning">Barter</Badge>
          </PhoneCampaign>
          <PhoneCampaign img="/img/hero/1.jpg" venue="Gelato bar · Yasamal" title="Ice cream tasting for two" video>
            <Badge>3 Stories</Badge><Badge tone="dark">Paid</Badge>
          </PhoneCampaign>
        </div>
      </div>
      <div className={cx('anim-float absolute -left-2 top-[33%] hidden items-center gap-2.5 rounded-xl bg-white py-2 pl-2 pr-4 sm:flex md:-left-6', chipShadow)}>
        <img src="/img/hero/7.jpg" alt="" className="size-9 rounded-lg object-cover" />
        <div className="leading-tight">
          <div className="text-[13px] text-ink">You're in!</div>
          <div className="text-[11px] text-muted">CupCup accepted your application</div>
        </div>
      </div>
      <div className={cx('anim-float-slow absolute -right-2 bottom-[18%] hidden rounded-xl bg-white px-3.5 py-2.5 sm:block md:-right-6', chipShadow)}>
        <div className="text-[11px] text-muted">Your track record</div>
        <div className="mt-0.5 text-[13px] text-ink">14 collabs · 92% completed</div>
      </div>
    </div>
  )
}

function Hero() {
  return (
    <section className="pt-14 md:pt-[80px]">
      <Container className="grid items-center gap-12 md:grid-cols-2 md:gap-10">
        <div className="anim-pop max-w-[520px]">
          <Badge tone="accent" className="!h-6 !px-2 !text-xs">100% free for creators</Badge>
          <h1 className="mt-5 text-[40px] leading-[1.1] tracking-[-0.04em] text-ink md:text-[56px]">Get invited to<br />Baku's best places.</h1>
          <p className="mt-5 max-w-[470px] text-[15px] leading-relaxed text-body md:text-base">
            Browse offers from restaurants, cafés, bars and hotels, apply to the ones you love, and keep everything they give you. All from one app.
          </p>
          <StoreBadges size="sm" className="mt-8" />
          <div className="mt-8 flex items-center gap-3">
            <div className="flex -space-x-2">{[1, 2, 3].map((i) => <Avatar key={i} src={`/img/creators/${i}.jpg`} size={28} className="ring-2 ring-white" />)}</div>
            <span className="text-[13px] text-body">Join hundreds food and lifestyle creators in Baku</span>
          </div>
        </div>
        <HeroPhone />
      </Container>
    </section>
  )
}

const PERKS = [
  { i: Store, t: 'No more chasing', d: 'Venues post offers, you pick the ones you like.' },
  { i: Heart, t: 'Free, keep it all', d: 'No fees, no commission. What they offer is yours.' },
  { i: CircleDollarSign, t: 'Paid collabs', d: 'Offers with a fee are marked, easy to find.' },
  { i: ShoppingBag, t: 'New offers every week', d: 'Fresh offers from venues across Baku.' },
]

function Perks() {
  return (
    <Container className="py-16 md:py-[80px]">
      <div className="mx-auto grid max-w-[1180px] gap-8 sm:grid-cols-2 lg:grid-cols-4">
        {PERKS.map(({ i: Icon, t, d }, k) => (
          <Reveal key={t} delay={k * 70} className="flex gap-3">
            <div className="flex size-8 shrink-0 items-center justify-center rounded-lg bg-tint text-accent"><Icon className="size-4" strokeWidth={1.5} /></div>
            <div>
              <h3 className="text-[15px] text-ink">{t}</h3>
              <p className="mt-1 max-w-[220px] text-[13px] leading-relaxed text-body">{d}</p>
            </div>
          </Reveal>
        ))}
      </div>
    </Container>
  )
}

const OFFERS = [
  { img: '/img/content/9.jpg', venue: 'CupCup · Nasimi', t: 'Coffee and cake for two', d: 'In exchange for 1 Reel and 2 Stories', tags: ['Barter', 'Food'] },
  { img: '/img/hero/3.jpg', venue: 'Frambue · Sabail', t: 'Dessert tasting box', d: 'In exchange for 3 Stories', tags: ['Barter', 'Food'] },
  { img: '/img/hero/1.jpg', venue: 'Gelato bar · Yasamal', t: 'Ice cream for two', d: '1 Reel, plus a fee', tags: ['Paid', 'Food'] },
  { img: '/img/hero/5.jpg', venue: 'Concept store · Nasimi', t: 'Branded tumbler set', d: 'In exchange for 3 Stories', tags: ['Barter', 'Lifestyle'] },
]

const tagTone = (t: string) => (t === 'Paid' ? 'dark' : t === 'Barter' ? 'accent' : 'warning') as 'dark' | 'accent' | 'warning'

function Offers() {
  return (
    <section className="bg-soft py-20 md:py-[100px]">
      <Container>
        <Reveal>
          <div className="text-center text-[13px] text-accent">Offers</div>
          <SectionTitle className="mt-3" title="New offers every week" sub="Venues across Baku post new campaigns all the time. Here's a peek." />
        </Reveal>
        <div className="mx-auto mt-12 grid max-w-[1180px] gap-6 sm:grid-cols-2 lg:grid-cols-4">
          {OFFERS.map((o, i) => (
            <Reveal key={o.t} delay={i * 70}>
              <div className={cx('group h-full overflow-hidden rounded-xl border border-line bg-white', cardHover)}>
                <div className="aspect-[4/3] overflow-hidden">
                  <img src={o.img} alt="" loading="lazy" className="size-full object-cover transition duration-700 group-hover:scale-105" />
                </div>
                <div className="p-5">
                  <div className="text-xs text-muted">{o.venue}</div>
                  <h3 className="mt-1.5 text-lg tracking-[-0.015em] text-ink">{o.t}</h3>
                  <p className="mt-1.5 text-[13px] text-body">{o.d}</p>
                  <div className="mt-4 flex gap-1.5">{o.tags.map((t) => <Badge key={t} tone={tagTone(t)}>{t}</Badge>)}</div>
                </div>
              </div>
            </Reveal>
          ))}
        </div>
      </Container>
    </section>
  )
}

const STEPS = [
  { t: 'Apply', d: 'Browse open offers and apply to the ones that fit you.' },
  { t: 'Visit', d: 'Once a venue accepts, agree a time and visit the venue.' },
  { t: 'Post and deliver', d: 'Share your content and submit it through the app.' },
]

function HowItWorks() {
  return (
    <section id="how-it-works" className="scroll-mt-20 py-20 md:py-[110px]">
      <Container>
        <Reveal><SectionTitle title="How it works" sub="From offer to post in three steps" /></Reveal>
        <div className="relative mx-auto mt-14 grid max-w-[1000px] gap-10 md:grid-cols-3 md:gap-6">
          <div aria-hidden className="absolute left-[16.66%] right-[16.66%] top-5 hidden h-px bg-line md:block" />
          {STEPS.map((s, i) => (
            <Reveal key={s.t} delay={i * 90} className="relative text-center">
              <div className="mx-auto flex size-10 items-center justify-center rounded-full border border-line bg-tint text-sm text-ink">{i + 1}</div>
              <h3 className="mt-5 text-xl tracking-[-0.02em] text-ink">{s.t}</h3>
              <p className="mx-auto mt-2 max-w-[240px] text-sm text-body">{s.d}</p>
            </Reveal>
          ))}
        </div>
        <div className="mt-12 text-center"><Button to="/download">Let's get started</Button></div>
      </Container>
    </section>
  )
}

export default function ForCreators() {
  return (
    <>
      <Hero />
      <Perks />
      <Offers />
      <HowItWorks />
    </>
  )
}
