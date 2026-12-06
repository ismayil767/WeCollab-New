import { useMemo, useState } from 'react'
import { useNavigate, useSearchParams } from 'react-router-dom'
import { useQuery } from '@tanstack/react-query'
import { ChevronLeft, ChevronRight, Image as ImageIcon } from 'lucide-react'
import { api, type Campaign, type CampaignStatus } from '@/lib/api'
import { deliverablesSummary, fmt, MONTHS } from '@/lib/format'
import { Badge, Button, Card, PageLoader, Segmented, Select, Tabs, cx } from '@/components/ui'
import { PageHeader } from './Layout'

type ListRes = { items: Campaign[]; counts: Record<CampaignStatus, number> }
const TABS: CampaignStatus[] = ['Active', 'Scheduled', 'Draft', 'Completed']

export function EmptyInbox() {
  return (
    <svg viewBox="0 0 140 110" className="h-[110px] w-[140px]" fill="none" aria-hidden>
      <ellipse cx="70" cy="100" rx="68" ry="6" fill="#F1EEF5" />
      <path d="M22 60 L36 46 H104 L118 60 V92 a4 4 0 0 1 -4 4 H26 a4 4 0 0 1 -4 -4z" fill="#C9C0D6" />
      <rect x="35" y="5" width="70" height="62" rx="3" fill="#fff" stroke="#DCD6E4" strokeWidth="2" />
      <rect x="42" y="12" width="56" height="30" rx="2" fill="#E3DEEA" />
      <path d="M42 42 L58 28 L70 36 L80 30 L98 42z" fill="#A99BBE" />
      <circle cx="51" cy="20" r="3" fill="#F7B844" />
      <path d="M42 50 H98 M42 57 H78" stroke="#DCD6E4" strokeWidth="2.5" strokeLinecap="round" />
      <path d="M22 60 H50 a6 6 0 0 0 6 6 H84 a6 6 0 0 0 6 -6 H118 V92 a4 4 0 0 1 -4 4 H26 a4 4 0 0 1 -4 -4z" fill="#E3DEEA" />
    </svg>
  )
}

function closesLabel(c: Campaign) {
  if (c.status === 'Draft') return <span className="text-sm text-muted">Edited {fmt.ago(c.updatedAt)}</span>
  if (c.status === 'Scheduled' && c.startDate) return <span className="text-[15px] text-body">Starts {fmt.dayMonth(c.startDate)}</span>
  if (c.status === 'Completed') return <span className="text-[15px] text-body">Closed {c.endDate ? fmt.dayMonth(c.endDate) : ''}</span>
  if (!c.endDate) return <span className="text-[15px] text-body">Ongoing</span>
  const d = fmt.daysLeft(c.endDate)
  if (d <= 3) return <Badge tone="warning" className="!h-6 !px-2 !text-[13px] !font-normal">Closes in {d} day{d === 1 ? '' : 's'}</Badge>
  return <span className="text-[15px] text-body">Closes {fmt.dayMonth(c.endDate)}</span>
}

/** Offer summary, unless it just repeats the campaign name; then the first deliverable. */
function subtitle(c: Campaign) {
  const offer = c.offerSummary?.trim()
  if (offer && offer.toLowerCase() !== c.name.trim().toLowerCase()) return offer
  const d = c.config.deliverables?.[0]
  if (d) return `In exchange for ${deliverablesSummary(c.config.deliverables).toLowerCase()}`
  return offer || 'No offer set yet'
}

function CampaignRow({ c }: { c: Campaign }) {
  const nav = useNavigate()
  const cover = c.coverUrl ?? c.config.media?.[0]
  return (
    <button onClick={() => nav(`/app/campaigns/${c.id}`)} className="group grid w-full grid-cols-[1fr_auto] items-center gap-4 border-b border-line px-5 py-5 text-left transition-colors last:border-0 hover:bg-soft md:grid-cols-[minmax(0,1fr)_110px_200px_200px_20px]">
      <div className="flex min-w-0 items-center gap-3">
        {cover ? <img src={cover} alt="" className="size-11 shrink-0 rounded-lg object-cover transition-transform group-hover:scale-105" /> : <div className="flex size-11 shrink-0 items-center justify-center rounded-lg bg-tint text-ink-3"><ImageIcon className="size-4" strokeWidth={1.5} /></div>}
        <div className="min-w-0">
          <div className="truncate text-[15px] text-ink">{c.name}</div>
          <div className="truncate text-[13px] text-muted">{subtitle(c)}</div>
        </div>
      </div>
      <div className="hidden md:block"><Badge className="!h-6 !px-2 !text-[13px] !font-normal">{c.type}</Badge></div>
      <div className="hidden text-[15px] text-body md:block">
        {c.applications ? `${c.applications} application${c.applications > 1 ? 's' : ''}` : 'No applications'}
      </div>
      <div className="hidden md:block">{closesLabel(c)}</div>
      <ChevronRight className="size-4 text-ink-3 transition-transform group-hover:translate-x-1" />
    </button>
  )
}

type Visit = { id: string; visitAt: string; status: string; creator: string; campaign: string; location?: string }

function CalendarView({ status }: { status: CampaignStatus }) {
  const nav = useNavigate()
  const [mode, setMode] = useState<'month' | 'quarter'>('month')
  const [anchor, setAnchor] = useState(() => { const d = new Date(); return new Date(d.getFullYear(), d.getMonth(), 1) })
  const from = anchor
  const to = mode === 'month' ? new Date(anchor.getFullYear(), anchor.getMonth() + 1, 0, 23, 59) : new Date(anchor.getFullYear(), anchor.getMonth() + 3, 0, 23, 59)
  const { data } = useQuery({
    queryKey: ['calendar', from.toISOString(), to.toISOString()],
    queryFn: async () => (await api.get<{ campaigns: Campaign[]; visits: Visit[] }>('/campaigns/calendar', { params: { from: from.toISOString(), to: to.toISOString() } })).data,
  })

  // Columns are days (month view) or weeks (quarter view).
  const cols = useMemo(() => {
    const out: { start: Date; end: Date; label: string; weekend?: boolean }[] = []
    if (mode === 'month') {
      for (let d = 1; d <= to.getDate(); d++) {
        const s = new Date(from.getFullYear(), from.getMonth(), d)
        out.push({ start: s, end: new Date(s.getFullYear(), s.getMonth(), d, 23, 59, 59), label: String(d), weekend: [0, 6].includes(s.getDay()) })
      }
    } else {
      const s = new Date(from)
      while (s <= to) {
        const e = new Date(s); e.setDate(e.getDate() + 6); e.setHours(23, 59, 59)
        out.push({ start: new Date(s), end: e, label: `${s.getDate()} ${MONTHS[s.getMonth()]}` })
        s.setDate(s.getDate() + 7)
      }
    }
    return out
  }, [mode, from.getTime(), to.getTime()]) // eslint-disable-line react-hooks/exhaustive-deps

  const colIndex = (d: Date) => {
    const t = d.getTime()
    if (t < cols[0].start.getTime()) return 0
    const i = cols.findIndex((c) => t >= c.start.getTime() && t <= c.end.getTime())
    return i < 0 ? cols.length - 1 : i
  }

  type Item = { key: string; start: number; span: number; node: React.ReactNode; onClick: () => void }
  const items: Item[] = []
  for (const c of data?.campaigns.filter((x) => status === 'Active' ? true : x.status === status) ?? []) {
    const s = colIndex(new Date(c.startDate ?? c.createdAt))
    const e = c.endDate ? colIndex(new Date(c.endDate)) : cols.length - 1
    items.push({
      key: c.id, start: s, span: Math.max(1, e - s + 1), onClick: () => nav(`/app/campaigns/${c.id}`),
      node: <div className={cx('truncate rounded px-3 py-1.5 text-[15px] text-ink', c.status === 'Scheduled' ? 'bg-primary-soft' : 'bg-tint')}>{c.name}</div>,
    })
  }
  for (const v of data?.visits ?? []) {
    const s = colIndex(new Date(v.visitAt))
    items.push({
      key: v.id, start: s, span: Math.min(4, cols.length - s), onClick: () => nav(`/app/bookings?id=${v.id}`),
      node: <div className="flex items-center gap-2 whitespace-nowrap px-1 py-1.5 text-[15px]"><span className="size-2 rounded-full bg-primary" /><span className="text-ink">{fmt.time(v.visitAt)}</span><span className="text-body">{fmt.shortName(v.creator)}</span></div>,
    })
  }
  // Greedy lane packing so overlapping items stack on separate rows.
  const lanes: number[] = []
  const placed = items.sort((a, b) => a.start - b.start).map((it) => {
    let lane = lanes.findIndex((end) => end < it.start)
    if (lane < 0) { lane = lanes.length; lanes.push(-1) }
    lanes[lane] = it.start + it.span - 1
    return { ...it, lane }
  })
  const today = new Date()
  const step = (dir: number) => setAnchor(new Date(anchor.getFullYear(), anchor.getMonth() + dir * (mode === 'month' ? 1 : 3), 1))
  const rowH = 62
  const height = Math.max(420, (lanes.length + 1) * rowH + 40)

  return (
    <Card className="overflow-hidden">
      <div className="flex flex-wrap items-center gap-3 border-b border-line px-4 py-4">
        <Button variant="secondary" onClick={() => setAnchor(new Date(today.getFullYear(), today.getMonth(), 1))}>Today</Button>
        <button onClick={() => step(-1)} className="flex size-9 items-center justify-center rounded-lg border border-line hover:bg-soft" aria-label="Previous"><ChevronLeft className="size-4" /></button>
        <button onClick={() => step(1)} className="flex size-9 items-center justify-center rounded-lg border border-line hover:bg-soft" aria-label="Next"><ChevronRight className="size-4" /></button>
        <h2 className="ml-2 text-lg text-ink">{mode === 'month' ? fmt.monthYear(anchor) : `${MONTHS[from.getMonth()]} – ${MONTHS[to.getMonth()]} ${to.getFullYear()}`}</h2>
        <Select value={mode} onChange={(e) => setMode(e.target.value as 'month' | 'quarter')} className="ml-auto w-[140px]">
          <option value="month">Monthly</option>
          <option value="quarter">Quarterly</option>
        </Select>
      </div>
      <div className="overflow-x-auto">
        <div className="relative" style={{ minWidth: cols.length * (mode === 'month' ? 34 : 72), height }}>
          <div className="absolute inset-0 grid" style={{ gridTemplateColumns: `repeat(${cols.length}, minmax(0,1fr))` }}>
            {cols.map((c, i) => {
              const isToday = today >= c.start && today <= c.end
              return (
                <div key={i} className={cx('border-r border-line last:border-0', c.weekend && 'bg-soft')}>
                  <div className={cx('flex h-[34px] items-center justify-center border-b border-line text-[13px]', isToday ? 'font-medium text-accent' : 'text-body')}>{c.label}</div>
                </div>
              )
            })}
          </div>
          {placed.map((it) => (
            <button
              key={it.key}
              onClick={it.onClick}
              className="absolute text-left hover:opacity-80"
              style={{ left: `calc(${(it.start / cols.length) * 100}% + 4px)`, width: `calc(${(it.span / cols.length) * 100}% - 8px)`, top: 60 + it.lane * rowH }}
            >
              {it.node}
            </button>
          ))}
          {!placed.length && <p className="absolute inset-x-0 top-1/2 text-center text-sm text-muted">Nothing scheduled in this period.</p>}
        </div>
      </div>
    </Card>
  )
}

export default function Campaigns() {
  const nav = useNavigate()
  const [params, setParams] = useSearchParams()
  const tab = (params.get('tab') as CampaignStatus) || 'Active'
  const view = (params.get('view') as 'list' | 'calendar') || 'list'
  const set = (k: string, v: string) => { params.set(k, v); setParams(params, { replace: true }) }
  const { data, isLoading } = useQuery({ queryKey: ['campaigns'], queryFn: async () => (await api.get<ListRes>('/campaigns')).data })
  const items = data?.items.filter((c) => c.status === tab) ?? []

  return (
    <div className="mx-auto max-w-[1100px]">
      <PageHeader title="Campaigns" sub="All your campaigns in one place. Here you can edit and create new ones." right={<Button size="lg" onClick={() => nav('/app/campaigns/new')}>New campaign</Button>} />
      <div className="mb-8 flex flex-wrap items-end justify-between gap-4 [&>*:first-child]:flex-1">
        <Tabs tone="ink" value={tab} onChange={(v) => set('tab', v)} items={TABS.map((t) => ({ value: t, label: t, count: data?.counts[t] ?? 0 }))} />
        <Segmented value={view} onChange={(v) => set('view', v)} options={[{ value: 'list', label: 'List' }, { value: 'calendar', label: 'Calendar' }]} className="!bg-tint [&>button]:h-9 [&>button]:px-3.5 [&>button]:text-[15px]" />
      </div>
      {isLoading ? <PageLoader /> : view === 'calendar' ? <CalendarView status={tab} /> : items.length ? (
        <Card>{items.map((c) => <CampaignRow key={c.id} c={c} />)}</Card>
      ) : (
        <Card className="flex flex-col items-center px-6 py-12 text-center">
          <EmptyInbox />
          <h3 className="mt-6 text-xl text-ink">No {tab.toLowerCase()} campaigns yet</h3>
          <p className="mt-1 text-[15px] text-body">{tab === 'Draft' ? 'Start a campaign and save it as a draft.' : 'Publish one and creators can start applying.'}</p>
          <Button className="mt-6" onClick={() => nav('/app/campaigns/new')}>New campaign</Button>
        </Card>
      )}
    </div>
  )
}
