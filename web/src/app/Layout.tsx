import { useEffect, useRef, useState, type ReactNode } from 'react'
import { Link, NavLink, Outlet, useLocation, useNavigate } from 'react-router-dom'
import { useQuery } from '@tanstack/react-query'
import {
  Bell, CalendarDays, ChevronDown, ChevronLeft, Globe, LayoutPanelLeft, LifeBuoy, LogOut, Megaphone, Minimize2,
  Maximize2, PresentationIcon, Search, Settings as SettingsIcon, Store,
} from 'lucide-react'
import { api } from '@/lib/api'
import { useAuth } from '@/lib/auth'
import { fmt } from '@/lib/format'
import { Avatar, Button, Menu, MenuItem, cx, useDebounced } from '@/components/ui'
import { SetupModal, WelcomeModal } from './Setup'
import ScrollToTop from '@/components/ScrollToTop'

export type Setup = { steps: { key: string; title: string; done: boolean }[]; done: number; total: number; welcomed: boolean }

export function useSetup() {
  return useQuery({ queryKey: ['setup'], queryFn: async () => (await api.get<Setup>('/business/setup')).data })
}

const NAV = [
  { to: '/app/campaigns', label: 'Campaigns', icon: Megaphone },
  { to: '/app/bookings', label: 'Bookings', icon: CalendarDays },
  { to: '/app/reports', label: 'Reports', icon: PresentationIcon },
  { to: '/app/content', label: 'Content', icon: LayoutPanelLeft },
]

const TITLES: Record<string, string> = {
  campaigns: 'Campaigns', bookings: 'Bookings', reports: 'Reports', content: 'Content',
  profile: 'Profile', settings: 'Settings', support: 'Support',
}

function SetupCard({ collapsed, onOpen }: { collapsed: boolean; onOpen: () => void }) {
  const { data } = useSetup()
  if (!data || data.done >= data.total || collapsed) return null
  const next = data.steps.find((s) => !s.done)
  return (
    <div className="mx-3 mb-4 rounded-lg border border-white/10 bg-ink-2 p-3">
      <div className="text-[13px] text-primary">{data.done} of {data.total} done</div>
      <div className="mt-2 grid grid-cols-4 gap-1.5">
        {data.steps.map((_, i) => <span key={i} className={cx('h-[3px] rounded', i < data.done ? 'bg-primary' : 'bg-white/15')} />)}
      </div>
      <div className="mt-4 text-xs text-white/50">Next</div>
      <div className="text-[15px] text-white">{next?.title}</div>
      <Button onClick={onOpen} block size="sm" className="mt-3 h-8">Continue setup</Button>
    </div>
  )
}

function Sidebar({ collapsed, setCollapsed, mobileOpen, closeMobile, openSetup }: { collapsed: boolean; setCollapsed: (v: boolean) => void; mobileOpen: boolean; closeMobile: () => void; openSetup: () => void }) {
  const { user, logout } = useAuth()
  const nav = useNavigate()
  const name = `${user?.firstName ?? ''} ${user?.lastName ?? ''}`.trim() || user?.email || ''
  return (
    <>
      {mobileOpen && <div className="fixed inset-0 z-40 bg-ink/40 lg:hidden" onClick={closeMobile} />}
      <aside
        className={cx(
          'fixed inset-y-0 left-0 z-50 flex flex-col bg-ink text-white transition-[width,transform] duration-200',
          collapsed ? 'w-[76px]' : 'w-[300px]',
          mobileOpen ? 'translate-x-0' : '-translate-x-full lg:translate-x-0',
        )}
      >
        <div className={cx('flex h-[77px] shrink-0 items-center border-b border-white/10', collapsed ? 'justify-center' : 'justify-between px-6')}>
          {!collapsed && <Link to="/app/campaigns" className="font-display text-[26px] tracking-[-0.035em]">WeCollab</Link>}
          <button onClick={() => setCollapsed(!collapsed)} className="hidden text-white/80 hover:text-white lg:block" aria-label={collapsed ? 'Expand sidebar' : 'Collapse sidebar'}>
            {collapsed ? <Maximize2 className="size-[18px]" /> : <Minimize2 className="size-[18px]" />}
          </button>
        </div>
        <nav className="flex-1 overflow-y-auto px-3 pt-6" aria-label="Workspace">
          {!collapsed && <div className="mb-4 px-3 text-[15px] text-white">Workspace</div>}
          <ul className="space-y-1">
            {NAV.map(({ to, label, icon: Icon }) => (
              <li key={to}>
                <NavLink
                  to={to}
                  onClick={closeMobile}
                  title={collapsed ? label : undefined}
                  className={({ isActive }) => cx(
                    'flex h-10 items-center gap-3 rounded-md text-[15px] transition-colors',
                    collapsed ? 'justify-center' : 'px-3',
                    isActive ? 'bg-ink-2 text-white' : 'text-white/60 hover:bg-ink-2/60 hover:text-white',
                  )}
                >
                  <Icon className="size-5" strokeWidth={1.4} />
                  {!collapsed && label}
                </NavLink>
              </li>
            ))}
          </ul>
        </nav>
        <SetupCard collapsed={collapsed} onOpen={() => { closeMobile(); openSetup() }} />
        <div className="border-t border-white/10">
          <Menu
            align="left"
            className="bottom-full mb-2 left-3 w-[276px] !mt-0"
            trigger={({ toggle, open }) => (
              <button onClick={toggle} className={cx('flex w-full items-center gap-3 py-5 text-left hover:bg-ink-2/50', collapsed ? 'justify-center' : 'px-6')} aria-expanded={open}>
                <Avatar src={user?.avatarUrl} name={name} size={40} className="!bg-white !text-ink" />
                {!collapsed && (
                  <>
                    <div className="min-w-0 flex-1">
                      <div className="truncate text-[15px] text-white">{name}</div>
                      <div className="truncate text-[13px] text-white/50">{user?.email}</div>
                    </div>
                    <ChevronDown className={cx('size-4 text-white/70 transition', open && 'rotate-180')} />
                  </>
                )}
              </button>
            )}
          >
            {(close) => (
              <>
                <MenuItem icon={<Store className="size-4" />} onClick={() => { close(); closeMobile(); nav('/app/profile') }}>Business profile</MenuItem>
                <MenuItem icon={<SettingsIcon className="size-4" />} onClick={() => { close(); closeMobile(); nav('/app/settings') }}>Settings</MenuItem>
                <MenuItem icon={<LifeBuoy className="size-4" />} onClick={() => { close(); closeMobile(); nav('/app/support') }}>Help and support</MenuItem>
                <div className="my-1 h-px bg-line" />
                <MenuItem danger icon={<LogOut className="size-4" />} onClick={() => { logout(); nav('/login') }}>Log out</MenuItem>
              </>
            )}
          </Menu>
        </div>
      </aside>
    </>
  )
}

type SearchRes = {
  campaigns: { id: string; name: string; status: string; offerSummary?: string }[]
  bookings: { id: string; creator: string; handle: string; campaign: string; status: string }[]
}

function GlobalSearch() {
  const [q, setQ] = useState('')
  const [open, setOpen] = useState(false)
  const dq = useDebounced(q, 250)
  const nav = useNavigate()
  const ref = useRef<HTMLDivElement>(null)
  const { data } = useQuery({
    queryKey: ['search', dq],
    enabled: dq.trim().length > 1,
    queryFn: async () => (await api.get<SearchRes>('/search', { params: { q: dq } })).data,
  })
  useEffect(() => {
    const h = (e: MouseEvent) => { if (!ref.current?.contains(e.target as Node)) setOpen(false) }
    document.addEventListener('mousedown', h)
    return () => document.removeEventListener('mousedown', h)
  }, [])
  const go = (to: string) => { setOpen(false); setQ(''); nav(to) }
  const empty = data && !data.campaigns.length && !data.bookings.length
  return (
    <div ref={ref} className="relative hidden w-full max-w-[382px] md:block">
      <Search className="pointer-events-none absolute left-3.5 top-1/2 size-5 -translate-y-1/2 text-ink-3" strokeWidth={1.6} />
      <input
        value={q}
        onChange={(e) => { setQ(e.target.value); setOpen(true) }}
        onFocus={() => setOpen(true)}
        placeholder="Search for campaigns, offers.."
        aria-label="Search"
        className="h-11 w-full rounded-lg border border-line bg-white pl-11 pr-3 text-[15px] text-ink outline-none placeholder:text-ink-3 focus:border-accent"
      />
      {open && dq.trim().length > 1 && data && (
        <div className="anim-pop absolute left-0 right-0 top-12 z-40 max-h-[420px] overflow-y-auto rounded-lg border border-line bg-white p-2 shadow-xl">
          {empty && <p className="px-3 py-4 text-sm text-muted">No results for “{dq}”</p>}
          {data.campaigns.length > 0 && <div className="px-3 pb-1 pt-2 text-[11px] uppercase tracking-wide text-muted">Campaigns</div>}
          {data.campaigns.map((c) => (
            <button key={c.id} onClick={() => go(`/app/campaigns/${c.id}`)} className="flex w-full items-center justify-between rounded-md px-3 py-2 text-left text-sm hover:bg-soft">
              <span className="text-ink">{c.name}</span><span className="text-xs text-muted">{c.status}</span>
            </button>
          ))}
          {data.bookings.length > 0 && <div className="px-3 pb-1 pt-2 text-[11px] uppercase tracking-wide text-muted">Creators</div>}
          {data.bookings.map((b) => (
            <button key={b.id} onClick={() => go(`/app/bookings?id=${b.id}`)} className="flex w-full items-center justify-between rounded-md px-3 py-2 text-left text-sm hover:bg-soft">
              <span className="text-ink">{b.creator} <span className="text-muted">@{b.handle}</span></span><span className="text-xs text-muted">{b.campaign}</span>
            </button>
          ))}
        </div>
      )}
    </div>
  )
}

type Notif = { id: string; title: string; sub: string; at: string; to: string }

function Notifications() {
  const nav = useNavigate()
  const { data } = useQuery({
    queryKey: ['notifications'],
    queryFn: async () => {
      const { data } = await api.get<{ items: { id: string; appliedAt: string; expiresAt: string; creator: { name: string }; campaign: { name: string } }[] }>('/bookings', { params: { tab: 'applications', sort: 'newest' } })
      return data.items.slice(0, 6).map<Notif>((b) => ({ id: b.id, title: `${b.creator.name} applied`, sub: `${b.campaign.name} · expires in ${fmt.daysLeft(b.expiresAt)} days`, at: b.appliedAt, to: `/app/bookings?id=${b.id}` }))
    },
  })
  const unread = data?.length ?? 0
  return (
    <Menu
      className="w-[340px]"
      trigger={({ toggle }) => (
        <button onClick={toggle} className="relative flex size-10 items-center justify-center rounded-lg text-ink hover:bg-white" aria-label="Notifications">
          <Bell className="size-[22px]" strokeWidth={1.5} />
          {unread > 0 && <span className="absolute right-1 top-1 flex size-4 items-center justify-center rounded-full bg-primary text-[10px] text-ink ring-2 ring-page">{unread}</span>}
        </button>
      )}
    >
      {(close) => (
        <div>
          <div className="px-3 pb-2 pt-2 text-sm text-ink">Notifications</div>
          {!data?.length && <p className="px-3 pb-3 text-sm text-muted">You're all caught up.</p>}
          {data?.map((n) => (
            <button key={n.id} onClick={() => { close(); nav(n.to) }} className="flex w-full flex-col rounded-md px-3 py-2 text-left hover:bg-soft">
              <span className="text-sm text-ink">{n.title}</span>
              <span className="text-xs text-muted">{n.sub} · {fmt.ago(n.at)}</span>
            </button>
          ))}
        </div>
      )}
    </Menu>
  )
}

function LanguageMenu() {
  const { user, setUser } = useAuth()
  const langs = [['en', 'English'], ['az', 'Azərbaycanca'], ['ru', 'Русский']] as const
  return (
    <Menu
      trigger={({ toggle }) => (
        <button onClick={toggle} className="flex size-10 items-center justify-center rounded-lg text-ink hover:bg-white" aria-label="Language">
          <Globe className="size-[22px]" strokeWidth={1.5} />
        </button>
      )}
    >
      {(close) => langs.map(([code, label]) => (
        <MenuItem key={code} onClick={async () => { close(); const { data } = await api.put('/account', { language: code }); setUser(data) }}>
          <span className="flex-1">{label}</span>{user?.language === code && <span className="text-accent">✓</span>}
        </MenuItem>
      ))}
    </Menu>
  )
}

function Topbar({ openMobile }: { openMobile: () => void }) {
  const { user } = useAuth()
  const nav = useNavigate()
  const loc = useLocation()
  const seg = loc.pathname.split('/')[2] ?? 'campaigns'
  const sub = loc.pathname.split('/')[3]
  const crumb = TITLES[seg] ?? 'Workspace'
  return (
    <header className="flex h-[84px] items-center gap-4 px-5 md:px-10">
      <button onClick={openMobile} className="flex size-8 items-center justify-center rounded-md border border-line bg-white lg:hidden" aria-label="Open menu"><LayoutPanelLeft className="size-4" /></button>
      <button onClick={() => nav(-1)} className="hidden size-8 items-center justify-center rounded-md border border-line bg-white text-ink hover:bg-soft lg:flex" aria-label="Go back"><ChevronLeft className="size-4" /></button>
      <div className="flex min-w-0 items-center gap-1.5 text-[15px]">
        <span className="text-ink-3">{sub ? crumb : 'Workspace'}</span>
        <span className="text-ink-3">/</span>
        <span className="truncate text-ink">{sub ? (sub === 'new' ? 'Draft' : 'Edit') : crumb}</span>
      </div>
      <div className="ml-auto flex flex-1 items-center justify-end gap-2">
        <GlobalSearch />
        <div className="ml-4 flex items-center gap-0.5">
          <Notifications />
          <LanguageMenu />
          <button onClick={() => nav('/app/settings')} className="flex size-10 items-center justify-center rounded-lg text-ink hover:bg-white" aria-label="Settings"><SettingsIcon className="size-[22px]" strokeWidth={1.5} /></button>
        </div>
        <Link to="/app/settings" className="ml-2"><Avatar src={user?.avatarUrl} name={`${user?.firstName ?? ''} ${user?.lastName ?? ''}`.trim() || user?.email} size={40} className="!bg-[#E8E4EE]" /></Link>
      </div>
    </header>
  )
}

export function PageHeader({ title, sub, right, badge }: { title: ReactNode; sub?: ReactNode; right?: ReactNode; badge?: ReactNode }) {
  return (
    <div className="mb-10 mt-6 flex flex-wrap items-end justify-between gap-4 md:mb-12 md:mt-8">
      <div>
        {badge && <div className="mb-3">{badge}</div>}
        <h1 className="text-[36px] leading-tight tracking-[-0.035em] text-ink md:text-[44px]">{title}</h1>
        {sub && <p className="mt-3 text-[15px] text-body">{sub}</p>}
      </div>
      {right}
    </div>
  )
}

export default function AppLayout() {
  const [collapsed, setCollapsed] = useState(() => localStorage.getItem('wc_sidebar') === '1')
  const [mobile, setMobile] = useState(false)
  const [setup, setSetup] = useState(false)
  const loc = useLocation()
  useEffect(() => { localStorage.setItem('wc_sidebar', collapsed ? '1' : '0') }, [collapsed])
  useEffect(() => setMobile(false), [loc.pathname])
  return (
    <div className="min-h-screen bg-page">
      <Sidebar collapsed={collapsed} setCollapsed={setCollapsed} mobileOpen={mobile} closeMobile={() => setMobile(false)} openSetup={() => setSetup(true)} />
      <div className={cx('transition-[padding] duration-200', collapsed ? 'lg:pl-[76px]' : 'lg:pl-[300px]')}>
        <Topbar openMobile={() => setMobile(true)} />
        <main className="px-5 pb-16 md:px-10">
          <Outlet />
        </main>
      </div>
      <SetupModal open={setup} onClose={() => setSetup(false)} />
      <WelcomeModal onStart={() => setSetup(true)} />
      <ScrollToTop />
    </div>
  )
}
