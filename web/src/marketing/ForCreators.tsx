import { CircleDollarSign, Heart, ShoppingBag, Store, Play } from 'lucide-react'
import type { ReactNode } from 'react'
import { Avatar, Badge, Button, cx } from '@/components/ui'
import { Container, Reveal, SectionTitle, cardHover } from './sections'
import { StoreBadges } from './StoreBadge'
import { useT } from '@/lib/i18n'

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
  const t = useT()
  const c = t.creators
  return (
    <div className="relative mx-auto w-full max-w-[420px] py-6 md:py-0">
      <div className="relative mx-auto w-[260px] rounded-[38px] border-[6px] border-ink bg-white p-3.5 pb-5 shadow-[0_40px_80px_-40px_rgba(42,26,62,.45)] md:w-[280px]">
        <div className="px-1 pt-3 text-[19px] tracking-[-0.02em] text-ink">{c.phoneTitle}</div>
        <div className="mt-3 flex gap-1.5 px-1 text-[11px]">
          {c.phoneTabs.map((x, i) => (
            <span key={x} className={cx('rounded-full px-2.5 py-1', i === 0 ? 'bg-ink text-white' : 'bg-tint text-ink-3')}>{x}</span>
          ))}
        </div>
        <div className="mt-3 space-y-3">
          <PhoneCampaign img="/img/hero/7.jpg" venue="CupCup · Nasimi" title={c.phoneCampaign1}>
            <Badge tone="success">{c.match}</Badge><Badge tone="warning">{c.barter}</Badge>
          </PhoneCampaign>
          <PhoneCampaign img="/img/hero/1.jpg" venue="Gelato bar · Yasamal" title={c.phoneCampaign2} video>
            <Badge>{c.stories3}</Badge><Badge tone="dark">{c.paid}</Badge>
          </PhoneCampaign>
        </div>
      </div>
      <div className={cx('anim-float absolute -left-2 top-[33%] hidden items-center gap-2.5 rounded-xl bg-white py-2 pl-2 pr-4 sm:flex md:-left-6', chipShadow)}>
        <img src="/img/hero/7.jpg" alt="" className="size-9 rounded-lg object-cover" />
        <div className="leading-tight">
          <div className="text-[13px] text-ink">{c.youreIn}</div>
          <div className="text-[11px] text-muted">{c.accepted}</div>
        </div>
      </div>
      <div className={cx('anim-float-slow absolute -right-2 bottom-[18%] hidden rounded-xl bg-white px-3.5 py-2.5 sm:block md:-right-6', chipShadow)}>
        <div className="text-[11px] text-muted">{c.trackRecord}</div>
        <div className="mt-0.5 text-[13px] text-ink">{c.trackStats}</div>
      </div>
    </div>
  )
}

function Hero() {
  const c = useT().creators
  return (
    <section className="pt-14 md:pt-[80px]">
      <Container className="grid items-center gap-12 md:grid-cols-2 md:gap-10">
        <div className="anim-pop max-w-[520px]">
          <Badge tone="accent" className="!h-6 !px-2 !text-xs">{c.badge}</Badge>
          <h1 className="mt-5 text-[40px] leading-[1.1] tracking-[-0.04em] text-ink md:text-[56px]">{c.title1}<br />{c.title2}</h1>
          <p className="mt-5 max-w-[470px] text-[15px] leading-relaxed text-body md:text-base">
            {c.sub}
          </p>
          <StoreBadges size="sm" className="mt-8" />
          <div className="mt-8 flex items-center gap-3">
            <div className="flex -space-x-2">{[1, 2, 3].map((i) => <Avatar key={i} src={`/img/creators/${i}.jpg`} size={28} className="ring-2 ring-white" />)}</div>
            <span className="text-[13px] text-body">{c.join}</span>
          </div>
        </div>
        <HeroPhone />
      </Container>
    </section>
  )
}

const PERK_ICONS = [Store, Heart, CircleDollarSign, ShoppingBag]

function Perks() {
  const PERKS = useT().creators.perks.map((p, k) => ({ i: PERK_ICONS[k], ...p }))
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

type Tag = 'Barter' | 'Paid' | 'Food' | 'Lifestyle'
const OFFER_CARDS: { img: string; venue: string; tags: Tag[] }[] = [
  { img: '/img/content/9.jpg', venue: 'CupCup · Nasimi', tags: ['Barter', 'Food'] },
  { img: '/img/hero/3.jpg', venue: 'Frambue · Sabail', tags: ['Barter', 'Food'] },
  { img: '/img/hero/1.jpg', venue: 'Gelato bar · Yasamal', tags: ['Paid', 'Food'] },
  { img: '/img/hero/5.jpg', venue: 'Concept store · Nasimi', tags: ['Barter', 'Lifestyle'] },
]

const tagTone = (t: string) => (t === 'Paid' ? 'dark' : t === 'Barter' ? 'accent' : 'warning') as 'dark' | 'accent' | 'warning'

function Offers() {
  const c = useT().creators
  const OFFERS = OFFER_CARDS.map((o, k) => ({ ...o, ...c.offers[k] }))
  return (
    <section className="bg-soft py-20 md:py-[100px]">
      <Container>
        <Reveal>
          <div className="text-center text-[13px] text-accent">{c.offersEyebrow}</div>
          <SectionTitle className="mt-3" title={c.offersTitle} sub={c.offersSub} />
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
                  <div className="mt-4 flex gap-1.5">{o.tags.map((x) => <Badge key={x} tone={tagTone(x)}>{c.tags[x]}</Badge>)}</div>
                </div>
              </div>
            </Reveal>
          ))}
        </div>
      </Container>
    </section>
  )
}

function HowItWorks() {
  const c = useT().creators
  const STEPS = c.steps
  return (
    <section id="how-it-works" className="scroll-mt-20 py-20 md:py-[110px]">
      <Container>
        <Reveal><SectionTitle title={c.howTitle} sub={c.howSub} /></Reveal>
        <div className="relative mx-auto mt-14 grid max-w-[1000px] gap-10 md:grid-cols-3 md:gap-6">
          <div aria-hidden className="absolute left-[16.66%] right-[16.66%] top-5 hidden h-px bg-line md:block" />
          {STEPS.map((s, i) => (
            <Reveal key={i} delay={i * 90} className="relative text-center">
              <div className="mx-auto flex size-10 items-center justify-center rounded-full border border-line bg-tint text-sm text-ink">{i + 1}</div>
              <h3 className="mt-5 text-xl tracking-[-0.02em] text-ink">{s.t}</h3>
              <p className="mx-auto mt-2 max-w-[240px] text-sm text-body">{s.d}</p>
            </Reveal>
          ))}
        </div>
        <div className="mt-12 text-center"><Button to="/download">{c.start}</Button></div>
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
