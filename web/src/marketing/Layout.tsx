import { createContext, useContext, useEffect, useState, type ReactNode } from 'react'
import { Link, NavLink, Outlet, useLocation } from 'react-router-dom'
import { ArrowRight, Check, Menu as MenuIcon, X } from 'lucide-react'
import { api, errorMessage } from '@/lib/api'
import { useAuth } from '@/lib/auth'
import { Button, Field, Input, Modal, ModalHeader, PhoneInput, cx, useToast } from '@/components/ui'
import ScrollToTop from '@/components/ScrollToTop'
import { StoreBadges } from './StoreBadge'
import { LANGS, useI18n, useT } from '@/lib/i18n'

function useNav() {
  const t = useT()
  return [
    { to: '/', label: t.nav.brands, end: true },
    { to: '/creators', label: t.nav.creators },
    { to: '/pricing', label: t.nav.pricing },
  ]
}

/** AZ · RU · EN switch for the marketing pages. */
export function LanguageSwitch({ className, dark }: { className?: string; dark?: boolean }) {
  const { lang, setLang, t } = useI18n()
  return (
    <div role="group" aria-label={t.nav.language} className={cx('inline-flex items-center rounded-lg border p-0.5 text-[13px]', dark ? 'border-white/25' : 'border-line-2', className)}>
      {LANGS.map((l) => (
        <button key={l.code} type="button" lang={l.code} title={l.name} aria-pressed={lang === l.code} onClick={() => setLang(l.code)}
          className={cx('h-7 min-w-9 rounded-md px-2 transition',
            lang === l.code ? (dark ? 'bg-white text-ink' : 'bg-ink text-white') : (dark ? 'text-white/70 hover:text-white' : 'text-ink-3 hover:text-ink'))}>
          {l.label}
        </button>
      ))}
    </div>
  )
}

/** Creator-facing pages point people to the app instead of the venue sign-up/demo flow. */
const isCreatorPage = (path: string) => path.startsWith('/creators')

const DemoCtx = createContext<() => void>(() => {})
/** Opens the "Book a demo" form from anywhere on the marketing site. */
export const useBookDemo = () => useContext(DemoCtx)

export function Logo({ className, light }: { className?: string; light?: boolean }) {
  return <Link to="/" className={cx('font-display text-[26px] leading-none tracking-[-0.035em] transition-opacity hover:opacity-80', light ? 'text-white' : 'text-ink', className)}>WeCollab</Link>
}

export function BookDemoButton({ variant = 'primary', className, children }: { variant?: 'primary' | 'secondary'; className?: string; children?: ReactNode }) {
  const open = useBookDemo()
  const t = useT()
  return <Button variant={variant} className={className} onClick={open}>{children ?? t.cta.bookDemo}</Button>
}

function BookDemoModal({ open, onClose }: { open: boolean; onClose: () => void }) {
  const toast = useToast()
  const t = useT()
  const [f, setF] = useState({ name: '', company: '', email: '', phone: '+994 ' })
  const [done, setDone] = useState(false)
  const [busy, setBusy] = useState(false)
  const [errors, setErrors] = useState<Record<string, string>>({})
  const close = () => { onClose(); setTimeout(() => setDone(false), 300) }
  const submit = async (e: React.FormEvent) => {
    e.preventDefault()
    const er: Record<string, string> = {}
    if (!f.name.trim()) er.name = t.demo.required
    if (!f.company.trim()) er.company = t.demo.required
    if (!/^\S+@\S+\.\S+$/.test(f.email)) er.email = t.demo.invalidEmail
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
      <ModalHeader title={done ? t.demo.thanks : t.demo.title} onClose={close} />
      {done ? (
        <div className="px-6 py-8 text-center">
          <div className="mx-auto flex size-12 items-center justify-center rounded-full bg-success-soft text-success"><Check className="size-6" /></div>
          <p className="mt-4 text-lg text-ink">{t.demo.doneTitle}</p>
          <p className="mt-1 text-sm text-body">{t.demo.doneBody}</p>
          <Button className="mt-6" onClick={close}>{t.demo.done}</Button>
        </div>
      ) : (
        <form onSubmit={submit} className="space-y-4 px-6 py-6" noValidate>
          <p className="text-sm text-body">{t.demo.intro}</p>
          <div className="grid gap-4 sm:grid-cols-2">
            <Field label={t.demo.name} error={errors.name}><Input autoFocus value={f.name} onChange={(e) => setF({ ...f, name: e.target.value })} /></Field>
            <Field label={t.demo.company} error={errors.company}><Input value={f.company} onChange={(e) => setF({ ...f, company: e.target.value })} /></Field>
          </div>
          <Field label={t.demo.email} error={errors.email}><Input type="email" value={f.email} onChange={(e) => setF({ ...f, email: e.target.value })} placeholder="you@venue.az" /></Field>
          <Field label={t.demo.phone} optional><PhoneInput value={f.phone} onChange={(v) => setF({ ...f, phone: v })} /></Field>
          <Button block size="lg" loading={busy} className="!text-base">{t.demo.submit}</Button>
        </form>
      )}
    </Modal>
  )
}

export function Nav() {
  const [open, setOpen] = useState(false)
  const [scrolled, setScrolled] = useState(false)
  const { user } = useAuth()
  const t = useT()
  const NAV = useNav()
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
          <LanguageSwitch className="hidden lg:inline-flex" />
          {user ? (
            <Button to="/app/campaigns">{t.nav.dashboard}</Button>
          ) : creator ? (
            <Button to="/download">{t.nav.download}</Button>
          ) : (
            <>
              <Button to="/login" variant="secondary">{t.nav.login}</Button>
              <BookDemoButton />
            </>
          )}
        </div>
        <div className="flex items-center gap-3 md:hidden">
          <LanguageSwitch />
          <button onClick={() => setOpen(true)} aria-label={t.nav.openMenu}><MenuIcon className="size-6 text-ink" /></button>
        </div>
      </div>

      {open && (
        <div className="anim-fade fixed inset-0 z-50 flex flex-col bg-soft md:hidden" role="dialog" aria-modal="true">
          <div className="flex h-[72px] items-center justify-between border-b border-line px-5">
            <Logo />
            <button onClick={() => setOpen(false)} aria-label={t.nav.closeMenu}><X className="size-6 text-ink" /></button>
          </div>
          <nav className="flex flex-col gap-1 px-5 pt-6">
            {[...NAV, { to: '/blog', label: t.nav.blog }].map((n) => <Link key={n.to} to={n.to} className="py-3 text-lg text-ink">{n.label}</Link>)}
          </nav>
          <div className="mt-auto flex flex-col gap-3 p-5">
            {user ? <Button to="/app/campaigns" size="lg">{t.nav.dashboard}</Button> : creator ? <Button to="/download" size="lg">{t.nav.download}</Button> : (
              <>
                <BookDemoButton className="h-12 text-base" />
                <Button to="/login" variant="secondary" size="lg">{t.nav.login}</Button>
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
  const t = useT()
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
      <p className={cx('mb-4 text-[15px]', dark ? 'text-white' : 'text-ink')}>{t.newsletter.title}</p>
      {done ? (
        <p className={cx('text-sm', dark ? 'text-white/70' : 'text-muted')}>{t.newsletter.thanks}</p>
      ) : (
        <>
          <input
            type="email"
            required
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            placeholder={t.newsletter.placeholder}
            aria-label={t.newsletter.placeholder}
            className={cx('w-full max-w-[320px] border-b bg-transparent pb-2.5 text-sm outline-none transition-colors',
              dark ? 'border-white/25 text-white placeholder:text-white/60 focus:border-white' : 'border-line-2 text-ink focus:border-ink')}
          />
          <button disabled={busy} aria-label={t.newsletter.subscribe} className="group mt-4 flex h-8 w-14 items-center justify-center rounded-full bg-primary text-ink transition hover:bg-primary-hover disabled:opacity-60">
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
  const t = useT()
  return (
    <footer className="overflow-hidden bg-ink text-white">
      <div className="mx-auto max-w-[1440px] px-5 pt-16 md:px-[60px] md:pt-[90px]">
        <div className="flex flex-col gap-8 border-b border-white/15 pb-14 md:flex-row md:items-end md:justify-between md:pb-[70px]">
          <h2 className="max-w-[520px] text-[34px] leading-[1.12] tracking-[-0.035em] text-white md:text-[48px]">{t.footer.headline}</h2>
          {creator ? <StoreBadges /> : (
            <div className="flex flex-wrap gap-3">
              <Button to="/signup">{t.cta.claim}</Button>
              <BookDemoButton variant="secondary" className="!border-white/40 !bg-transparent !text-white hover:!bg-white/10" />
            </div>
          )}
        </div>
        <div className="grid gap-12 pt-14 md:grid-cols-[1fr_auto] md:pt-[70px]">
          <Newsletter />
          <div className="grid grid-cols-2 gap-10 text-sm sm:grid-cols-3 md:gap-[80px] lg:gap-[110px]">
            <div>
              <h4 className="mb-5 text-[15px] text-white">{t.footer.sitemap}</h4>
              <ul className="space-y-3">
                <li><FooterLink to="/">{t.nav.brands}</FooterLink></li>
                <li><FooterLink to="/creators">{t.nav.creators}</FooterLink></li>
                <li><FooterLink to="/#how-it-works">{t.footer.howItWorks}</FooterLink></li>
                <li><FooterLink to="/pricing">{t.nav.pricing}</FooterLink></li>
                <li><FooterLink to="/blog">{t.nav.blog}</FooterLink></li>
              </ul>
            </div>
            <div>
              <h4 className="mb-5 text-[15px] text-white">{t.footer.connect}</h4>
              <ul className="space-y-3">
                <li><FooterLink external to="https://instagram.com/wecollab.az">Instagram</FooterLink></li>
                <li><FooterLink external to="https://tiktok.com/@wecollab.az">TikTok</FooterLink></li>
              </ul>
            </div>
            <div>
              <h4 className="mb-5 text-[15px] text-white">{t.footer.contact}</h4>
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
          <LanguageSwitch dark className="self-start sm:order-last" />
          <p>© {new Date().getFullYear()} WeCollab. {t.footer.rights}</p>
          <div className="flex gap-6">
            <Link to="/privacy" className="transition hover:text-white">{t.footer.privacy}</Link>
            <Link to="/terms" className="transition hover:text-white">{t.footer.terms}</Link>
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
