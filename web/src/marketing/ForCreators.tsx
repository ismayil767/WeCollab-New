import { BadgeCheck, CalendarCheck, Gift, Search, Smartphone, Star } from 'lucide-react'
import { Button } from '@/components/ui'
import { Container, Faq, SectionTitle } from './sections'

const FAQ = [
  { q: 'Is WeCollab free for creators?', a: 'Yes, always. You never pay to apply or to use the app.' },
  { q: 'How many followers do I need?', a: 'Each venue sets its own minimum. Many campaigns start from 1,000 followers on Instagram or TikTok.' },
  { q: 'What do I have to post?', a: 'Every campaign lists the exact deliverables up front — for example 1 Reel and 2 Stories tagging the venue.' },
  { q: 'Do venues see my personal details?', a: 'No. Your contact details stay hidden until a venue accepts your application.' },
]

export default function ForCreators() {
  const steps = [
    { i: Search, t: 'Find places you love', d: 'Browse open campaigns from restaurants, cafés, bars and hotels across Baku.' },
    { i: CalendarCheck, t: 'Apply and pick a time', d: 'Suggest two times that work for you. Venues answer within 7 days.' },
    { i: Gift, t: 'Enjoy the experience', d: 'Show up, enjoy the offer exactly as described — no payment at the table.' },
    { i: Smartphone, t: 'Post and tag', d: 'Share your content and get rated. Great collabs unlock better offers.' },
  ]
  return (
    <>
      <section className="py-16 md:py-[100px]">
        <Container>
          <div className="mx-auto max-w-[760px] text-center">
            <h1 className="text-[40px] leading-[1.1] tracking-[-0.04em] text-ink md:text-[58px]">Free meals, stays and experiences for your content.</h1>
            <p className="mx-auto mt-6 max-w-[560px] text-base text-body">Join WeCollab to collaborate with the best venues in Baku. Apply in a tap, visit, post and keep what was agreed.</p>
            <div className="mt-8 flex flex-wrap justify-center gap-3">
              <Button to="/download">Get the app</Button>
              <Button to="/blog" variant="secondary">Read creator tips</Button>
            </div>
          </div>
          <div className="mx-auto mt-14 grid max-w-[1100px] grid-cols-2 gap-4 md:grid-cols-4">
            {['/img/hero/3.jpg', '/img/hero/2.jpg', '/img/hero/4.jpg', '/img/hero/1.jpg'].map((s, i) => (
              <img key={s} src={s} alt="" className={`aspect-[3/4] w-full rounded-xl object-cover ${i % 2 ? 'md:mt-10' : ''}`} />
            ))}
          </div>
        </Container>
      </section>
      <section className="bg-soft py-20 md:py-[110px]">
        <Container>
          <SectionTitle title="How it works for creators" sub="Four steps from discovering a place to posting about it." />
          <div className="mx-auto mt-14 grid max-w-[1180px] gap-8 sm:grid-cols-2 lg:grid-cols-4">
            {steps.map(({ i: Icon, t, d }, k) => (
              <div key={t} className="rounded-xl border border-line bg-white p-6">
                <div className="flex size-10 items-center justify-center rounded-lg bg-tint text-accent"><Icon className="size-5" strokeWidth={1.5} /></div>
                <div className="mt-6 text-[13px] text-accent">Step {k + 1}</div>
                <h3 className="mt-1 text-xl tracking-[-0.02em] text-ink">{t}</h3>
                <p className="mt-2 text-sm text-body">{d}</p>
              </div>
            ))}
          </div>
        </Container>
      </section>
      <section className="py-20 md:py-[110px]">
        <Container className="grid items-center gap-12 md:grid-cols-2">
          <img src="/img/misc/testimonial-3.jpg" alt="" className="aspect-[4/5] w-full rounded-xl object-cover" />
          <div>
            <h2 className="text-[32px] leading-tight tracking-[-0.03em] text-ink md:text-[44px]">Build a reputation venues trust</h2>
            <ul className="mt-8 space-y-6">
              {[
                [BadgeCheck, 'Verified profile', 'Connect Instagram or TikTok once — your real stats do the talking.'],
                [Star, 'Ratings that travel', 'Every completed collab adds to your rating and unlocks invites.'],
                [Gift, 'Direct invites', 'Venues can invite you to campaigns before they go public.'],
              ].map(([Icon, t, d]) => {
                const I = Icon as typeof Star
                return (
                  <li key={t as string} className="flex gap-4">
                    <div className="flex size-10 shrink-0 items-center justify-center rounded-lg bg-tint text-accent"><I className="size-5" strokeWidth={1.5} /></div>
                    <div><h3 className="text-lg text-ink">{t as string}</h3><p className="mt-1 text-sm text-body">{d as string}</p></div>
                  </li>
                )
              })}
            </ul>
            <Button to="/download" className="mt-10">Join as a creator</Button>
          </div>
        </Container>
      </section>
      <section className="bg-soft py-20 md:py-[110px]">
        <Container><Faq items={FAQ} /></Container>
      </section>
    </>
  )
}
