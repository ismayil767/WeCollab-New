import { createContext, useContext, useEffect, useState, type ReactNode } from 'react'
import { Link, NavLink, Outlet, useLocation } from 'react-router-dom'
import { ArrowRight, Check, Menu as MenuIcon, X } from 'lucide-react'
import { api, errorMessage } from '@/lib/api'
import { useAuth } from '@/lib/auth'
import { Button, Field, Input, Modal, ModalHeader, PhoneInput, cx, useToast } from '@/components/ui'
import ScrollToTop from '@/components/ScrollToTop'
import { StoreBadges } from './StoreBadge'

const NAV = [
  { to: '/', label: 'For Brands', end: true },
  { to: '/creators', label: 'For Creators' },
  { to: '/pricing', label: 'Pricing' },
]

/** Creator-facing pages point people to the app instead of the venue sign-up/demo flow. */
const isCreatorPage = (path: string) => path.startsWith('/creators')

const DemoCtx = createContext<() => void>(() => {})
/** Opens the "Book a demo" form from anywhere on the marketing site. */
export const useBookDemo = () => useContext(DemoCtx)

export function Logo({ className, light }: { className?: string; light?: boolean }) {
  return <Link to="/" className={cx('font-display text-[26px] leading-none tracking-[-0.035em] transition-opacity hover:opacity-80', light ? 'text-white' : 'text-ink', className)}>WeCollab</Link>
}

export function BookDemoButton({ variant = 'primary', className, children = 'Book a demo' }: { variant?: 'primary' | 'secondary'; className?: string; children?: ReactNode }) {
  const open = useBookDemo()
  return <Button variant={variant} className={className} onClick={open}>{children}</Button>
}

function BookDemoModal({ open, onClose }: { open: boolean; onClose: () => void }) {
  const toast = useToast()
  const [f, setF] = useState({ name: '', company: '', email: '', phone: '+994 ' })
  const [done, setDone] = useState(false)
  const [busy, setBusy] = useState(false)
  const [errors, setErrors] = useState<Record<string, string>>({})
  const close = () => { onClose(); setTimeout(() => setDone(false), 300) }
  const submit = async (e: React.FormEvent) => {
    e.preventDefault()
    const er: Record<string, string> = {}
    if (!f.name.trim()) er.name = 'Required'
    if (!f.company.trim()) er.company = 'Required'
    if (!/^\S+@\S+\.\S+$/.test(f.email)) er.email = 'Enter a valid email'
    setErrors(er)
    if (Object.keys(er).length) return
    setBusy(true)
    try {
      await api.post('/public/leads', { kind: 'demo', ...f, phone: f.phone.trim() })
      setDone(true)
      setF({ name: '', company: '', email: '', phone: '+994 ' })
    } catch (ex) { toast(errorMessage(ex), 'error') } finally { setBusy(false) }
  }
  return (
    <Modal open={open} onClose={close} width={480}>
      <ModalHeader title={done ? 'Thanks!' : 'Book a 15-minute demo'} onClose={close} />
      {done ? (
        <div className="px-6 py-8 text-center">
          <div className="mx-auto flex size-12 items-center justify-center rounded-full bg-success-soft text-success"><Check className="size-6" /></div>
          <p className="mt-4 text-lg text-ink">We'll be in touch within one business day</p>
          <p className="mt-1 text-sm text-body">We'll help you publish your first campaign on the call.</p>
          <Button className="mt-6" onClick={close}>Done</Button>
        </div>
      ) : (
        <form onSubmit={submit} className="space-y-4 px-6 py-6" noValidate>
          <p className="text-sm text-body">Tell us about your venue and we'll show you how WeCollab works for you.</p>
          <div className="grid gap-4 sm:grid-cols-2">
            <Field label="Your name" error={errors.name}><Input autoFocus value={f.name} onChange={(e) => setF({ ...f, name: e.target.value })} /></Field>
            <Field label="Business name" error={errors.company}><Input value={f.company} onChange={(e) => setF({ ...f, company: e.target.value })} /></Field>
          </div>
          <Field label="Work email" error={errors.email}><Input type="email" value={f.email} onChange={(e) => setF({ ...f, email: e.target.value })} placeholder="you@venue.az" /></Field>
          <Field label="Phone" optional><PhoneInput value={f.phone} onChange={(v) => setF({ ...f, phone: v })} /></Field>
          <Button block size="lg" loading={busy} className="!text-base">Request a demo</Button>
        </form>
      )}
    </Modal>
  )
}

export function Nav() {
  const [open, setOpen] = useState(false)
  const [scrolled, setScrolled] = useState(false)
  const { user } = useAuth()
  const loc = useLocation()
  const creator = isCreatorPage(loc.pathname)
  useEffect(() => setOpen(false), [loc.pathname])
  useEffect(() => {
    document.body.style.overflow = open ? 'hidden' : ''
    return () => { document.body.style.overflow = '' }
  }, [open])
  useEffect(() => {
    const h = () => setScrolled(window.scrollY > 8)
    h(); window.addEventListener('scroll', h, { passive: true })
    return () => window.removeEventListener('scroll', h)
  }, [])

  return (
    <header className={cx('sticky top-0 z-40 border-b border-line bg-white/90 backdrop-blur transition-shadow', scrolled && 'shadow-[0_6px_24px_-16px_rgba(42,26,62,.25)]')}>
      <div className="mx-auto flex h-[72px] max-w-[1440px] items-center justify-between px-5 md:h-[80px] md:px-[60px]">
        <Logo />
        <nav className="absolute left-1/2 hidden -translate-x-1/2 items-center gap-12 md:flex" aria-label="Main">
          {NAV.map((n) => (
            <NavLink key={n.to} to={n.to} end={n.end} className={({ isActive }) => cx('nav-link relative py-1 text-[15px] text-ink', isActive && 'is-active')}>
              {n.label}
            </NavLink>
          ))}
        </nav>
        <div className="hidden items-center gap-3 md:flex">
          {user ? (
            <Button to="/app/campaigns">Go to dashboard</Button>
          ) : creator ? (
            <Button to="/download">Download the app</Button>
          ) : (
            <>
              <Button to="/login" variant="secondary">Log in</Button>
              <BookDemoButton />
            </>
          )}
        </div>
        <button className="md:hidden" onClick={() => setOpen(true)} aria-label="Open menu"><MenuIcon className="size-6 text-ink" /></button>
      </div>

      {open && (
        <div className="anim-fade fixed inset-0 z-50 flex flex-col bg-soft md:hidden" role="dialog" aria-modal="true">
          <div className="flex h-[72px] items-center justify-between border-b border-line px-5">
            <Logo />
            <button onClick={() => setOpen(false)} aria-label="Close menu"><X className="size-6 text-ink" /></button>
          </div>
          <nav className="flex flex-col gap-1 px-5 pt-6">
            {[...NAV, { to: '/blog', label: 'Blog' }].map((n) => <Link key={n.to} to={n.to} className="py-3 text-lg text-ink">{n.label}</Link>)}
          </nav>
          <div className="mt-auto flex flex-col gap-3 p-5">
            {user ? <Button to="/app/campaigns" size="lg">Go to dashboard</Button> : creator ? <Button to="/download" size="lg">Download the app</Button> : (
              <>
                <BookDemoButton className="h-12 text-base" />
                <Button to="/login" variant="secondary" size="lg">Log in</Button>
              </>
            )}
          </div>
        </div>
      )}
    </header>
  )
}

export function Newsletter({ dark = true, className }: { dark?: boolean; className?: string }) {
  const [email, setEmail] = useState('')
  const [busy, setBusy] = useState(false)
  const [done, setDone] = useState(false)
  const toast = useToast()
  const submit = async (e: React.FormEvent) => {
    e.preventDefault()
    setBusy(true)
    try {
      await api.post('/public/leads', { kind: 'newsletter', email })
      setDone(true)
      setEmail('')
    } catch (err) {
      toast(errorMessage(err), 'error')
    } finally {
      setBusy(false)
    }
  }
  return (
    <form onSubmit={submit} className={className}>
      <p className={cx('mb-4 text-[15px]', dark ? 'text-white' : 'text-ink')}>Signup to our newsletter</p>
      {done ? (
        <p className={cx('text-sm', dark ? 'text-white/70' : 'text-muted')}>Thanks! You're on the list.</p>
      ) : (
        <>
          <input
            type="email"
            required
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            placeholder="Email Address"
            aria-label="Email address"
            className={cx('w-full max-w-[320px] border-b bg-transparent pb-2.5 text-sm outline-none transition-colors',
              dark ? 'border-white/25 text-white placeholder:text-white/60 focus:border-white' : 'border-line-2 text-ink focus:border-ink')}
          />
          <button disabled={busy} aria-label="Subscribe" className="group mt-4 flex h-8 w-14 items-center justify-center rounded-full bg-primary text-ink transition hover:bg-primary-hover disabled:opacity-60">
            <ArrowRight className="size-4 transition-transform group-hover:translate-x-0.5" />
          </button>
        </>
      )}
    </form>
  )
}

function FooterLink({ to, children, external }: { to: string; children: ReactNode; external?: boolean }) {
  const cls = 'inline-block text-white/60 transition hover:translate-x-0.5 hover:text-white'
  return external
    ? <a href={to} target={to.startsWith('http') ? '_blank' : undefined} rel="noreferrer" className={cls}>{children}</a>
    : <Link to={to} className={cls}>{children}</Link>
}

export function Footer() {
  const creator = isCreatorPage(useLocation().pathname)
  return (
    <footer className="overflow-hidden bg-ink text-white">
      <div className="mx-auto max-w-[1440px] px-5 pt-16 md:px-[60px] md:pt-[90px]">
        <div className="flex flex-col gap-8 border-b border-white/15 pb-14 md:flex-row md:items-end md:justify-between md:pb-[70px]">
          <h2 className="max-w-[520px] text-[34px] leading-[1.12] tracking-[-0.035em] text-white md:text-[48px]">Your first collab could be live this week.</h2>
          {creator ? <StoreBadges /> : (
            <div className="flex flex-wrap gap-3">
              <Button to="/signup">Claim your spot</Button>
              <BookDemoButton variant="secondary" className="!border-white/40 !bg-transparent !text-white hover:!bg-white/10" />
            </div>
          )}
        </div>
        <div className="grid gap-12 pt-14 md:grid-cols-[1fr_auto] md:pt-[70px]">
          <Newsletter />
          <div className="grid grid-cols-2 gap-10 text-sm sm:grid-cols-3 md:gap-[80px] lg:gap-[110px]">
            <div>
              <h4 className="mb-5 text-[15px] text-white">Sitemap</h4>
              <ul className="space-y-3">
                <li><FooterLink to="/">For Brands</FooterLink></li>
                <li><FooterLink to="/creators">For Creators</FooterLink></li>
                <li><FooterLink to="/#how-it-works">How It Works</FooterLink></li>
                <li><FooterLink to="/pricing">Pricing</FooterLink></li>
                <li><FooterLink to="/blog">Blog</FooterLink></li>
              </ul>
            </div>
            <div>
              <h4 className="mb-5 text-[15px] text-white">Connect</h4>
              <ul className="space-y-3">
                <li><FooterLink external to="https://instagram.com/wecollab.az">Instagram</FooterLink></li>
                <li><FooterLink external to="https://tiktok.com/@wecollab.az">TikTok</FooterLink></li>
              </ul>
            </div>
            <div>
              <h4 className="mb-5 text-[15px] text-white">Contact</h4>
              <ul className="space-y-3">
                <li><FooterLink external to="mailto:hello@wecollab.az">hello@wecollab.az</FooterLink></li>
                <li><FooterLink external to="tel:+994503802034">+994 50 380 2034</FooterLink></li>
              </ul>
            </div>
          </div>
        </div>
        <div className="@container">
          <div aria-hidden className="footer-wordmark select-none whitespace-nowrap pt-16 font-display text-[27.2cqw] leading-[0.8] tracking-[-0.055em] text-white md:pt-24">
            WeCollab
          </div>
        </div>
        <div className="mt-10 flex flex-col gap-4 border-t border-white/15 py-8 text-[13px] text-white/60 sm:flex-row sm:items-center sm:justify-between">
          <p>© {new Date().getFullYear()} Wecollab. All right reserved.</p>
          <div className="flex gap-6">
            <Link to="/privacy" className="transition hover:text-white">Privacy Policy</Link>
            <Link to="/terms" className="transition hover:text-white">Terms of Service</Link>
          </div>
        </div>
      </div>
    </footer>
  )
}

export default function MarketingLayout() {
  const { hash } = useLocation()
  const [demo, setDemo] = useState(false)
  useEffect(() => {
    if (hash) setTimeout(() => document.getElementById(hash.slice(1))?.scrollIntoView({ behavior: 'smooth' }), 50)
  }, [hash])
  return (
    <DemoCtx.Provider value={() => setDemo(true)}>
      <div className="min-h-screen bg-white">
        <Nav />
        <main><Outlet /></main>
        <Footer />
      </div>
      <ScrollToTop />
      <BookDemoModal open={demo} onClose={() => setDemo(false)} />
    </DemoCtx.Provider>
  )
}
