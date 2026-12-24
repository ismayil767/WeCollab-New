import { useEffect, useRef, useState, type ReactNode } from 'react'
import { Link } from 'react-router-dom'
import { useQuery } from '@tanstack/react-query'
import { Check, Sparkles, Users } from 'lucide-react'
import { api, type BlogPostSummary } from '@/lib/api'
import { fmt } from '@/lib/format'
import { Accordion, Avatar, Badge, Button, Segmented, cx } from '@/components/ui'
import { BookDemoButton } from './Layout'
import { useT } from '@/lib/i18n'

/** Fades content up the first time it scrolls into view. */
export function Reveal({ children, className, delay = 0, as: Tag = 'div' }: { children: ReactNode; className?: string; delay?: number; as?: 'div' | 'section' }) {
  const ref = useRef<HTMLDivElement>(null)
  const [shown, setShown] = useState(false)
  useEffect(() => {
    const el = ref.current
    if (!el) return
    const io = new IntersectionObserver(([e]) => { if (e.isIntersecting) { setShown(true); io.disconnect() } }, { rootMargin: '0px 0px -8% 0px' })
    io.observe(el)
    return () => io.disconnect()
  }, [])
  return <Tag ref={ref} className={cx('reveal', shown && 'is-shown', className)} style={{ transitionDelay: `${delay}ms` }}>{children}</Tag>
}

export const cardHover = 'transition duration-300 ease-out hover:-translate-y-1 hover:shadow-[0_22px_44px_-22px_rgba(42,26,62,.28)]'

export function Container({ children, className }: { children: ReactNode; className?: string }) {
  return <div className={cx('mx-auto w-full max-w-[1440px] px-5 md:px-[60px]', className)}>{children}</div>
}

export function SectionTitle({ title, sub, className }: { title: ReactNode; sub?: ReactNode; className?: string }) {
  return (
    <div className={cx('mx-auto max-w-[760px] text-center', className)}>
      <h2 className="text-[32px] leading-[1.15] tracking-[-0.03em] text-ink md:text-[44px]">{title}</h2>
      {sub && <p className="mt-4 text-[15px] text-body md:text-base">{sub}</p>}
    </div>
  )
}

export function CtaButtons({ secondary = 'how', className }: { secondary?: 'how' | 'demo' | 'none'; className?: string }) {
  const t = useT()
  return (
    <div className={cx('flex flex-wrap items-center justify-center gap-3', className)}>
      <Button to="/signup">{t.cta.claim}</Button>
      {secondary === 'how' && <Button to="/#how-it-works" variant="secondary">{t.cta.how}</Button>}
      {secondary === 'demo' && <BookDemoButton variant="secondary" />}
    </div>
  )
}

export function PricingCards({ toggle = false }: { toggle?: boolean }) {
  const t = useT()
  const p = t.pricing
  const [period, setPeriod] = useState<'month' | 'year'>('month')
  const venuePrice = period === 'year' ? 80 : 100
  return (
    <div>
      {toggle && (
        <div className="mb-12 flex justify-center">
          <Segmented value={period} onChange={setPeriod} options={[{ value: 'month', label: p.monthly }, { value: 'year', label: p.yearly }]} />
        </div>
      )}
      <div className="mx-auto grid max-w-[880px] gap-6 md:grid-cols-2">
        <PlanCard
          icon={<Sparkles className="size-5" strokeWidth={1.5} />}
          badge={<Badge tone="warning">{p.venueBadge}</Badge>}
          title={p.venueTitle}
          desc={p.venueDesc}
          price={toggle ? <><span className="text-[40px] tracking-[-0.03em]">₼{venuePrice}</span><span className="ml-2 text-[13px] text-muted">{p.perMonth}{period === 'year' && p.billedYearly}</span></> : <span className="text-2xl">{p.founding}</span>}
          features={p.venueFeatures}
          cta={<Button to="/signup" block>{t.cta.claim}</Button>}
        />
        <PlanCard
          icon={<Users className="size-5" strokeWidth={1.5} />}
          badge={<Badge>{p.creatorBadge}</Badge>}
          title={p.creatorTitle}
          desc={p.creatorDesc}
          price={toggle ? <><span className="text-[40px] tracking-[-0.03em]">₼0</span><span className="ml-2 text-[13px] text-muted">{p.always}</span></> : <span className="text-2xl">{p.free}</span>}
          features={toggle ? p.creatorFeaturesFull : p.creatorFeatures}
          cta={<Button to="/download" variant="secondary" block>{p.joinCreator}</Button>}
        />
      </div>
    </div>
  )
}

function PlanCard({ icon, badge, title, desc, price, features, cta }: { icon: ReactNode; badge: ReactNode; title: string; desc: string; price: ReactNode; features: string[]; cta: ReactNode }) {
  return (
    <div className={cx('flex flex-col rounded-xl border border-line bg-white p-7', cardHover)}>
      <div className="flex items-start justify-between">
        <div className="flex size-11 items-center justify-center rounded-lg bg-tint text-accent">{icon}</div>
        {badge}
      </div>
      <h3 className="mt-6 text-[28px] tracking-[-0.025em] text-ink">{title}</h3>
      <p className="mt-2 text-sm text-body">{desc}</p>
      <div className="mt-6 border-t border-line pt-7 text-ink">{price}</div>
      <ul className="mt-5 flex-1 space-y-3">
        {features.map((f) => (
          <li key={f} className="flex items-start gap-3 text-sm text-ink"><Check className="mt-0.5 size-4 shrink-0 text-accent" />{f}</li>
        ))}
      </ul>
      <div className="mt-8">{cta}</div>
    </div>
  )
}

export function Faq({ items, title }: { items: { q: string; a: string }[]; title?: string }) {
  const t = useT()
  return (
    <div>
      <SectionTitle title={title ?? t.faq.title} />
      <div className="mx-auto mt-12 max-w-[640px]">
        <Accordion items={items} />
      </div>
      <div className="mt-20 text-center">
        <h3 className="text-[28px] tracking-[-0.025em] text-ink">{t.faq.stillTitle}</h3>
        <p className="mt-2 text-sm text-body">{t.faq.stillSub}</p>
        <Button className="mt-6" onClick={() => { location.href = 'mailto:hello@wecollab.az' }}>{t.faq.contact}</Button>
      </div>
    </div>
  )
}

export function BlogMeta({ post, light }: { post: BlogPostSummary; light?: boolean }) {
  const t = useT()
  return (
    <div className={cx('flex items-center gap-3 text-[13px]', light ? 'text-white/70' : 'text-muted')}>
      <Badge className="uppercase">{post.category === 'Guides' ? t.blog.guides : t.blog.tech}</Badge>
      <span className="text-ink">{post.author}</span>
      <span>{fmt.blog(post.publishedAt)}</span>
    </div>
  )
}

export function FeaturedPost({ post, className }: { post: BlogPostSummary; className?: string }) {
  return (
    <Link to={`/blog/${post.slug}`} className={cx('group grid overflow-hidden rounded-xl border border-line bg-white md:grid-cols-2', cardHover, className)}>
      <div className="aspect-[4/3] overflow-hidden md:aspect-auto">
        <img src={post.coverUrl} alt="" className="size-full object-cover transition duration-500 group-hover:scale-[1.03]" />
      </div>
      <div className="flex flex-col p-6 md:p-6">
        <Badge className="self-start uppercase">{post.category}</Badge>
        <h3 className="mt-4 text-[28px] leading-[1.2] tracking-[-0.025em] text-ink md:text-[30px]">{post.title}</h3>
        <p className="mt-3 text-sm text-body">{post.excerpt}</p>
        <div className="mt-auto flex items-center gap-3 pt-10">
          <Avatar src={post.authorAvatarUrl} name={post.author} size={36} />
          <div className="text-sm">
            <div className="text-ink">{post.author}</div>
            <div className="text-muted">{fmt.blog(post.publishedAt)}</div>
          </div>
        </div>
      </div>
    </Link>
  )
}

export function PostCard({ post }: { post: BlogPostSummary }) {
  return (
    <Link to={`/blog/${post.slug}`} className="group block">
      <div className="aspect-[16/9] overflow-hidden rounded-sm bg-tint">
        <img src={post.coverUrl} alt="" className="size-full object-cover transition duration-500 group-hover:scale-[1.03]" />
      </div>
      <h3 className="mt-4 text-lg leading-snug tracking-[-0.015em] text-ink group-hover:text-accent">{post.title}</h3>
      <div className="mt-3"><BlogMeta post={post} /></div>
    </Link>
  )
}

export function PostRow({ post, compact }: { post: BlogPostSummary; compact?: boolean }) {
  const t = useT()
  return (
    <Link to={`/blog/${post.slug}`} className={cx('group flex items-center gap-4 border-b border-line', compact ? 'py-4 first:pt-0' : 'py-6 first:border-t')}>
      <img src={post.coverUrl} alt="" className={cx('shrink-0 rounded-md object-cover', compact ? 'size-[75px]' : 'size-[105px] md:size-[140px]')} />
      <div>
        <h3 className={cx('leading-snug text-ink group-hover:text-accent', compact ? 'text-[15px]' : 'text-base md:text-lg')}>{post.title}</h3>
        <div className="mt-2 flex items-center gap-2 text-xs text-muted">
          <span>{fmt.blog(post.publishedAt)}</span>
          <Badge className="uppercase">{post.category === 'Guides' ? t.blog.guides : t.blog.tech}</Badge>
        </div>
      </div>
    </Link>
  )
}

export function useBlog() {
  return useQuery({ queryKey: ['blog'], queryFn: async () => (await api.get<BlogPostSummary[]>('/public/blog')).data })
}

export function FromTheBlog() {
  const t = useT()
  const { data } = useBlog()
  if (!data?.length) return null
  const [first, ...rest] = data
  return (
    <Container className="pb-20 md:pb-[110px]">
      <div className="mb-10 flex items-center justify-between">
        <h2 className="text-[32px] tracking-[-0.03em] text-ink md:text-[44px]">{t.blog.fromTheBlog}</h2>
        <Button to="/blog" variant="secondary">{t.blog.viewAll}</Button>
      </div>
      <div className="grid gap-8 lg:grid-cols-[1.65fr_1fr]">
        <FeaturedPost post={first} />
        <div>{rest.slice(0, 4).map((p) => <PostRow key={p.slug} post={p} compact />)}</div>
      </div>
    </Container>
  )
}
