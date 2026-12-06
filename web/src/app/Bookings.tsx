import { useEffect, useMemo, useState } from 'react'
import { useSearchParams } from 'react-router-dom'
import { useQuery } from '@tanstack/react-query'
import { ChevronDown, ChevronLeft, ChevronRight, MoreHorizontal, Flag, UserRound, X } from 'lucide-react'
import { api, type BookingDetail, type BookingSummary } from '@/lib/api'
import { useAuth } from '@/lib/auth'
import { fmt } from '@/lib/format'
import { Avatar, Badge, Button, Card, Menu, MenuItem, PageLoader, Tabs, cx } from '@/components/ui'
import ContentViewer, { type ViewerItem } from '@/components/ContentViewer'
import { PageHeader } from './Layout'
import { EmptyInbox } from './Campaigns'
import {
  ContentGrid, HistoryTab, MetricsTab, OverviewTab, PerformanceTab, StatusBadge, Timeline, buildSteps, dueLabel, pendingDeliverables,
} from './bookings/parts'
import {
  BookingModal, CancelBookingModal, CompleteModal, CreatorProfileModal, DeclineModal, ReportModal, ScheduleModal, useBookingDetail,
} from './bookings/modals'

type Tab = 'applications' | 'upcoming' | 'inprogress' | 'completed' | 'archived'
type ListRes = { items: BookingSummary[]; counts: Record<Tab, number> }

const SORTS: Record<'applications' | 'inprogress', { value: string; label: string }[]> = {
  applications: [{ value: 'expiring', label: 'expiring soon' }, { value: 'newest', label: 'newest' }, { value: 'followers', label: 'most followers' }],
  inprogress: [{ value: 'due', label: 'due soon' }, { value: 'newest', label: 'newest' }],
}

function useBookings(tab: Tab, sort?: string) {
  return useQuery({
    queryKey: ['bookings', tab, sort],
    queryFn: async () => (await api.get<ListRes>('/bookings', { params: { tab, sort } })).data,
  })
}

const STATUS_TO_TAB: Record<string, Tab> = {
  Applied: 'applications', Upcoming: 'upcoming', InProgress: 'inprogress', Completed: 'completed',
  Archived: 'archived', Declined: 'archived', Cancelled: 'archived', Expired: 'archived', NoShow: 'archived',
}

// ---------------- Master / detail (Applications, In progress) ----------------
function ListPane({ tab, items, selected, onSelect, sort, setSort, count }: {
  tab: 'applications' | 'inprogress'; items: BookingSummary[]; selected?: string; onSelect: (id: string) => void; sort: string; setSort: (v: string) => void; count: number
}) {
  const sorts = SORTS[tab]
  const label = sorts.find((s) => s.value === sort)?.label ?? sorts[0].label
  return (
    <div className="border-b border-line md:border-b-0 md:border-r">
      <div className="flex items-center justify-between border-b border-line px-4 py-4 text-[13px]">
        <span className="text-ink-3"><b className="font-medium text-ink">{count}</b> {tab === 'applications' ? `application${count === 1 ? '' : 's'}` : 'in progress'}</span>
        <Menu trigger={({ toggle }) => (
          <button onClick={toggle} className="flex items-center gap-1 text-ink-3">Sort by: <span className="text-ink">{label}</span><ChevronDown className="size-3.5" /></button>
        )}>
          {(close) => sorts.map((s) => <MenuItem key={s.value} onClick={() => { close(); setSort(s.value) }}>{s.label[0].toUpperCase() + s.label.slice(1)}</MenuItem>)}
        </Menu>
      </div>
      <ul className="max-h-[70vh] overflow-y-auto">
        {items.map((b) => {
          const days = fmt.daysLeft(b.expiresAt)
          const due = dueLabel(b.contentDueAt)
          return (
            <li key={b.id}>
              <button onClick={() => onSelect(b.id)} className={cx('flex w-full items-center gap-3 border-b border-line px-4 py-4 text-left transition', selected === b.id ? 'bg-tint/70' : 'hover:bg-soft')}>
                <Avatar src={b.creator.avatarUrl} name={b.creator.name} size={40} />
                <div className="min-w-0 flex-1">
                  <div className="truncate text-[15px] text-ink">{b.creator.name}</div>
                  <div className="truncate text-sm text-muted">@{b.creator.handle}</div>
                </div>
                <span className={cx('self-end whitespace-nowrap text-[13px]',
                  tab === 'applications' ? (days <= 3 ? 'text-primary-ink' : 'text-muted') : due.overdue ? 'text-danger' : 'text-muted')}>
                  {tab === 'applications' ? `Expires in ${days} day${days === 1 ? '' : 's'}` : due.text || 'Awaiting content'}
                </span>
              </button>
            </li>
          )
        })}
      </ul>
    </div>
  )
}

function DetailPane({ b, tab }: { b: BookingDetail; tab: 'applications' | 'inprogress' }) {
  const { user } = useAuth()
  const [sub, setSub] = useState<string>(tab === 'applications' ? 'overview' : 'content')
  const [modal, setModal] = useState<null | 'accept' | 'decline' | 'complete' | 'report' | 'cancel' | 'profile'>(null)
  const [viewer, setViewer] = useState<number | null>(null)
  useEffect(() => setSub(tab === 'applications' ? 'overview' : 'content'), [b.id, tab])
  const viewerItems: ViewerItem[] = b.content.map((c) => ({ item: c, creator: b.creator, campaign: b.campaign, visitDate: b.visitedAt ?? b.visitAt }))
  const subTabs = tab === 'applications'
    ? [{ value: 'overview', label: 'Overview' }, { value: 'metrics', label: 'Metrics' }, { value: 'content', label: 'Content' }, { value: 'history', label: 'History' }]
    : [{ value: 'content', label: 'Content delivered' }, { value: 'performance', label: 'Performance' }]
  return (
    <div className="min-w-0">
      <div className="flex flex-wrap items-center justify-between gap-3 px-5 pt-5">
        <button onClick={() => setModal('profile')} className="flex items-center gap-3 text-left">
          <Avatar src={b.creator.avatarUrl} name={b.creator.name} size={48} />
          <div><div className="text-lg text-ink hover:underline">{b.creator.name}</div><div className="text-[15px] text-muted">@{b.creator.handle}</div></div>
        </button>
        {tab === 'applications' ? (
          <div className="flex gap-3">
            <Button variant="secondary" size="lg" className="!text-base" onClick={() => setModal('decline')}>Decline</Button>
            <Button size="lg" className="!text-base" onClick={() => setModal('accept')}>Accept</Button>
          </div>
        ) : (
          <div className="flex gap-3">
            <Menu trigger={({ toggle }) => <Button variant="secondary" size="lg" className="!px-3" onClick={toggle} aria-label="More actions"><MoreHorizontal className="size-[18px]" /></Button>}>
              {(close) => (
                <>
                  <MenuItem icon={<UserRound className="size-4" />} onClick={() => { close(); setModal('profile') }}>View creator profile</MenuItem>
                  <MenuItem icon={<Flag className="size-4" />} onClick={() => { close(); setModal('report') }}>Report an issue</MenuItem>
                  <MenuItem danger icon={<X className="size-4" />} onClick={() => { close(); setModal('cancel') }}>Cancel booking</MenuItem>
                </>
              )}
            </Menu>
            <Button size="lg" className="!text-base" onClick={() => setModal('complete')}>Complete booking</Button>
          </div>
        )}
      </div>
      <div className="px-5 pt-8"><Timeline steps={buildSteps(b, { userName: user?.firstName })} /></div>
      <Tabs size="sm" className="mt-8 px-5" value={sub} onChange={setSub} items={subTabs} />
      <div className="px-5 py-6">
        {sub === 'overview' && <OverviewTab b={b} />}
        {sub === 'metrics' && <MetricsTab creator={b.creator} />}
        {sub === 'content' && tab === 'applications' && <CreatorContent creatorId={b.creator.id} />}
        {sub === 'content' && tab === 'inprogress' && <ContentGrid items={b.content} pending={pendingDeliverables(b)} due={b.contentDueAt} onOpen={(c) => setViewer(b.content.indexOf(c))} />}
        {sub === 'history' && <HistoryTab creator={b.creator} withYou={b.collabsWithYou} other={b.otherCollabs} />}
        {sub === 'performance' && <PerformanceTab items={b.content} />}
      </div>
      {modal === 'accept' && <ScheduleModal b={b} open onClose={() => setModal(null)} />}
      {modal === 'decline' && <DeclineModal b={b} open onClose={() => setModal(null)} />}
      {modal === 'complete' && <CompleteModal b={b} open onClose={() => setModal(null)} />}
      {modal === 'report' && <ReportModal b={b} open onClose={() => setModal(null)} />}
      {modal === 'cancel' && <CancelBookingModal b={b} open onClose={() => setModal(null)} />}
      {modal === 'profile' && <CreatorProfileModal creatorId={b.creator.id} open onClose={() => setModal(null)} />}
      <ContentViewer items={viewerItems} index={viewer} onIndex={setViewer} onClose={() => setViewer(null)} />
    </div>
  )
}

function CreatorContent({ creatorId }: { creatorId: string }) {
  const { data } = useQuery({
    queryKey: ['creator', creatorId],
    queryFn: async () => (await api.get<{ creator: BookingDetail['creator']; content: BookingDetail['content'] }>(`/creators/${creatorId}`)).data,
  })
  const [viewer, setViewer] = useState<number | null>(null)
  if (!data) return <PageLoader />
  const items: ViewerItem[] = data.content.map((c) => ({ item: c, creator: data.creator, campaign: { name: 'Previous collab' } }))
  return (
    <>
      <ContentGrid items={data.content} onOpen={(c) => setViewer(data.content.indexOf(c))} />
      <ContentViewer items={items} index={viewer} onIndex={setViewer} onClose={() => setViewer(null)} />
    </>
  )
}

function MasterDetail({ tab, initialId, counts }: { tab: 'applications' | 'inprogress'; initialId?: string | null; counts?: number }) {
  const [sort, setSort] = useState(SORTS[tab][0].value)
  const { data, isLoading } = useBookings(tab, sort === 'due' ? 'visit' : sort)
  const [selected, setSelected] = useState<string | null>(initialId ?? null)
  const items = data?.items ?? []
  useEffect(() => {
    if (!items.length) { setSelected(null); return }
    if (!selected || !items.some((i) => i.id === selected)) setSelected(items[0].id)
  }, [items, selected])
  const { data: detail } = useBookingDetail(selected)
  if (isLoading) return <PageLoader />
  if (!items.length) {
    return (
      <Card className="flex flex-col items-center px-6 py-14 text-center">
        <EmptyInbox />
        <h3 className="mt-6 text-xl text-ink">{tab === 'applications' ? 'No applications yet' : 'Nothing in progress'}</h3>
        <p className="mt-1 text-[15px] text-body">{tab === 'applications' ? 'When creators apply to your campaigns, they show up here.' : 'Collabs move here once you confirm the creator arrived.'}</p>
        {tab === 'applications' && <Button to="/app/campaigns/new" className="mt-6">New campaign</Button>}
      </Card>
    )
  }
  return (
    <Card className="grid overflow-hidden md:grid-cols-[350px_1fr]">
      <ListPane tab={tab} items={items} selected={selected ?? undefined} onSelect={setSelected} sort={sort} setSort={setSort} count={counts ?? items.length} />
      {detail && detail.id === selected ? <DetailPane b={detail} tab={tab} /> : <PageLoader />}
    </Card>
  )
}

// ---------------- Upcoming calendar ----------------
function UpcomingView({ onOpen }: { onOpen: (id: string) => void }) {
  const [anchor, setAnchor] = useState(() => { const d = new Date(); return new Date(d.getFullYear(), d.getMonth(), 1) })
  const { data } = useBookings('upcoming', 'visit')
  const items = data?.items ?? []
  const toConfirm = items.filter((b) => b.needsConfirmation)
  const today = new Date()
  const start = new Date(anchor)
  start.setDate(1 - ((anchor.getDay() + 6) % 7)) // Monday-first grid
  const cells = Array.from({ length: 35 }, (_, i) => { const d = new Date(start); d.setDate(start.getDate() + i); return d })
  if (cells[34].getMonth() === anchor.getMonth() && cells[34].getDate() < new Date(anchor.getFullYear(), anchor.getMonth() + 1, 0).getDate()) {
    for (let i = 35; i < 42; i++) { const d = new Date(start); d.setDate(start.getDate() + i); cells.push(d) }
  }
  const byDay = useMemo(() => {
    const m = new Map<string, BookingSummary[]>()
    items.forEach((b) => { if (b.visitAt) { const k = new Date(b.visitAt).toDateString(); m.set(k, [...(m.get(k) ?? []), b]) } })
    return m
  }, [items])
  return (
    <div className="grid gap-8 lg:grid-cols-[1fr_210px]">
      <Card className="overflow-hidden">
        <div className="flex flex-wrap items-center gap-3 px-4 py-4">
          <button onClick={() => setAnchor(new Date(anchor.getFullYear(), anchor.getMonth() - 1, 1))} className="flex size-9 items-center justify-center rounded-lg border border-line hover:bg-soft" aria-label="Previous month"><ChevronLeft className="size-4" /></button>
          <button onClick={() => setAnchor(new Date(anchor.getFullYear(), anchor.getMonth() + 1, 1))} className="flex size-9 items-center justify-center rounded-lg border border-line hover:bg-soft" aria-label="Next month"><ChevronRight className="size-4" /></button>
          <h2 className="ml-2 text-base text-ink">{fmt.monthYear(anchor)}</h2>
          <div className="ml-auto flex items-center gap-4 text-[13px] text-body">
            <span className="flex items-center gap-1.5"><span className="size-2.5 rounded-sm bg-accent" />Booked</span>
            <span className="flex items-center gap-1.5"><span className="size-2.5 rounded-sm bg-primary" />Needs confirming</span>
            <Button variant="secondary" onClick={() => setAnchor(new Date(today.getFullYear(), today.getMonth(), 1))}>Today</Button>
          </div>
        </div>
        <div className="overflow-x-auto">
          <div className="min-w-[700px]">
            <div className="grid grid-cols-7 border-y border-line">
              {['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'].map((d) => <div key={d} className="px-4 py-2.5 text-xs text-body">{d}</div>)}
            </div>
            <div className="grid grid-cols-7">
              {cells.map((d) => {
                const inMonth = d.getMonth() === anchor.getMonth()
                const isToday = d.toDateString() === today.toDateString()
                const list = byDay.get(d.toDateString()) ?? []
                return (
                  <div key={d.toISOString()} className="min-h-[108px] border-b border-r border-line p-2 [&:nth-child(7n)]:border-r-0">
                    <span className={cx('inline-flex size-6 items-center justify-center rounded-full text-[13px]', isToday ? 'bg-tint text-accent' : inMonth ? 'text-ink' : 'text-faint')}>{d.getDate()}</span>
                    <div className="mt-1 space-y-1">
                      {list.map((b) => (
                        <button key={b.id} onClick={() => onOpen(b.id)}
                          className={cx('block w-full truncate border-l-2 px-2 py-1 text-left text-xs leading-tight', b.needsConfirmation ? 'border-primary bg-primary-soft' : 'border-accent bg-tint')}>
                          <span className="block truncate text-ink">{fmt.shortName(b.creator.name)}</span>
                          <span className="block truncate text-muted">{fmt.time(b.visitAt!)}{b.location && ` · ${b.location.name.replace('CupCup ', '')}`}</span>
                        </button>
                      ))}
                    </div>
                  </div>
                )
              })}
            </div>
          </div>
        </div>
      </Card>
      <aside>
        <h3 className="mb-4 flex items-center gap-2 text-base text-ink">To confirm <Badge tone={toConfirm.length ? 'warning' : 'neutral'} className="!rounded-full !bg-primary !text-ink">{toConfirm.length}</Badge></h3>
        <div className="space-y-4">
          {toConfirm.map((b) => (
            <Card key={b.id} className="p-3">
              <div className="flex items-center gap-2.5">
                <Avatar src={b.creator.avatarUrl} name={b.creator.name} size={36} />
                <div><div className="text-sm text-ink">{fmt.shortName(b.creator.name)}</div><div className="text-[13px] text-muted">{b.visitAt && fmt.visitShort(b.visitAt)}</div></div>
              </div>
              <Button variant="secondary" size="sm" block className="mt-3" onClick={() => onOpen(b.id)}>Review booking</Button>
            </Card>
          ))}
          {!toConfirm.length && <p className="text-sm text-muted">Nothing needs confirming.</p>}
        </div>
        <p className="mt-4 text-xs text-muted">Auto-approved bookings come from your campaign's approval settings.</p>
      </aside>
    </div>
  )
}

// ---------------- Completed / archived tables ----------------
function StarsInline({ n }: { n: number }) {
  return <span className="whitespace-nowrap tracking-[2px] text-primary">{'★'.repeat(n)}<span className="text-line-2">{'★'.repeat(5 - n)}</span></span>
}

function CompletedTable({ onOpen }: { onOpen: (id: string) => void }) {
  const { data, isLoading } = useBookings('completed', 'newest')
  if (isLoading) return <PageLoader />
  const items = data?.items ?? []
  if (!items.length) return <Card className="px-6 py-14 text-center text-sm text-muted">Completed collabs will show up here.</Card>
  return (
    <Card className="overflow-x-auto">
      <table className="w-full min-w-[860px] text-left">
        <thead><tr className="border-b border-line text-[13px] text-ink">
          <th className="px-5 py-3.5 font-normal">Creator</th><th className="px-3 font-normal">Campaign</th><th className="px-3 font-normal">Visit</th>
          <th className="px-3 font-normal">Your feeback</th><th className="px-3 font-normal">Creator's feedback</th><th />
        </tr></thead>
        <tbody>
          {items.map((b) => (
            <tr key={b.id} onClick={() => onOpen(b.id)} className="cursor-pointer border-b border-line last:border-0 hover:bg-soft">
              <td className="px-5 py-3"><div className="flex items-center gap-3"><Avatar src={b.creator.avatarUrl} name={b.creator.name} size={32} /><div><div className="text-[15px] text-ink">{fmt.shortName(b.creator.name)}</div><div className="text-[13px] text-muted">@{b.creator.handle}</div></div></div></td>
              <td className="px-3 text-sm text-body">{b.campaign.name}</td>
              <td className="px-3 text-sm text-body">{b.visitAt ? fmt.dayMonth(b.visitAt) : '–'}</td>
              <td className="px-3">{b.rating ? <StarsInline n={b.rating} /> : <Badge tone="warning" className="!font-normal">Rate this collab</Badge>}</td>
              <td className="max-w-[340px] truncate px-3 text-sm text-body">{b.creatorFeedback ? `“${b.creatorFeedback.split('.')[0].slice(0, 60)}”` : '–'}</td>
              <td className="pr-5"><ChevronRight className="size-4 text-ink-3" /></td>
            </tr>
          ))}
        </tbody>
      </table>
    </Card>
  )
}

function archivedReason(b: BookingSummary) {
  switch (b.status) {
    case 'Declined': return `By you · ${(b.declineReason ?? '').replace(', but thank you!', '').replace(', it was very competitive', '')}`
    case 'Expired': return 'No answer within 7 days'
    case 'Cancelled': return `${b.cancelledBy === 'creator' ? 'By creator' : 'By you'}${b.cancelReason ? ` · ${b.cancelReason}` : ''}`
    case 'NoShow': return 'Reported as no-show'
    default: return b.rating ? `Rated ${b.rating}/5` : 'Not rated yet'
  }
}

function ArchivedTable({ onOpen }: { onOpen: (id: string) => void }) {
  const { data, isLoading } = useBookings('archived', 'newest')
  if (isLoading) return <PageLoader />
  const items = [...(data?.items ?? [])].sort((a, z) => new Date(z.closedAt ?? z.completedAt ?? z.appliedAt).getTime() - new Date(a.closedAt ?? a.completedAt ?? a.appliedAt).getTime())
  if (!items.length) return <Card className="px-6 py-14 text-center text-sm text-muted">Declined, expired and cancelled bookings end up here.</Card>
  return (
    <Card className="overflow-x-auto">
      <table className="w-full min-w-[860px] text-left">
        <thead><tr className="border-b border-line text-[13px] text-ink">
          <th className="px-5 py-3.5 font-normal">Creator</th><th className="px-3 font-normal">Campaign</th><th className="px-3 font-normal">Location</th>
          <th className="px-3 font-normal">Status</th><th className="px-3 text-right font-normal">Date</th><th />
        </tr></thead>
        <tbody>
          {items.map((b) => (
            <tr key={b.id} onClick={() => onOpen(b.id)} className="cursor-pointer border-b border-line last:border-0 hover:bg-soft">
              <td className="px-5 py-3"><div className="flex items-center gap-3"><Avatar src={b.creator.avatarUrl} name={b.creator.name} size={32} /><div><div className="text-[15px] text-ink">{fmt.shortName(b.creator.name)}</div><div className="text-[13px] text-muted">@{b.creator.handle}</div></div></div></td>
              <td className="px-3 text-sm text-body">{b.campaign.name}</td>
              <td className="px-3 text-sm text-body">{b.location?.name.replace('CupCup ', '') ?? '–'}</td>
              <td className="px-3"><div className="flex items-center gap-2"><StatusBadge status={b.status} /><span className="text-sm text-body">{archivedReason(b)}</span></div></td>
              <td className="px-3 text-right text-sm text-body">{fmt.dayMonth(b.closedAt ?? b.completedAt ?? b.appliedAt)}</td>
              <td className="pr-5 text-right"><ChevronRight className="ml-auto size-4 text-ink-3" /></td>
            </tr>
          ))}
        </tbody>
      </table>
    </Card>
  )
}

export default function Bookings() {
  const [params, setParams] = useSearchParams()
  const idParam = params.get('id')
  const [tab, setTabState] = useState<Tab>((params.get('tab') as Tab) || 'applications')
  const [modalId, setModalId] = useState<string | null>(null)
  const { data: counts } = useBookings('applications', 'expiring')
  const { data: linked } = useBookingDetail(idParam)

  // Deep link (?id=) jumps to the right tab and opens/selects the booking.
  useEffect(() => {
    if (!linked) return
    const t = STATUS_TO_TAB[linked.status]
    setTabState(t)
    if (t !== 'applications' && t !== 'inprogress') setModalId(linked.id)
  }, [linked])

  const setTab = (t: Tab) => { setTabState(t); params.set('tab', t); params.delete('id'); setParams(params, { replace: true }) }
  const c = counts?.counts
  const items: { value: Tab; label: string; count?: number }[] = [
    { value: 'applications', label: 'Applications', count: c?.applications ?? 0 },
    { value: 'upcoming', label: 'Upcoming', count: c?.upcoming ?? 0 },
    { value: 'inprogress', label: 'In progress', count: c?.inprogress ?? 0 },
    { value: 'completed', label: 'Completed', count: c?.completed ?? 0 },
  ]

  return (
    <div className="mx-auto max-w-[1100px]">
      <PageHeader title="Bookings" sub="Review applications and keep track of every visit." />
      <Tabs
        className="mb-8"
        value={tab}
        onChange={setTab}
        items={items}
        right={
          <button onClick={() => setTab('archived')} className={cx('-mb-px border-b-2 px-2 pb-3 text-base transition', tab === 'archived' ? 'border-accent text-accent' : 'border-transparent text-ink-3 hover:text-ink')}>Archived</button>
        }
      />
      {tab === 'applications' && <MasterDetail key="a" tab="applications" initialId={idParam} counts={c?.applications} />}
      {tab === 'inprogress' && <MasterDetail key="p" tab="inprogress" initialId={idParam} counts={c?.inprogress} />}
      {tab === 'upcoming' && <UpcomingView onOpen={setModalId} />}
      {tab === 'completed' && <CompletedTable onOpen={setModalId} />}
      {tab === 'archived' && <ArchivedTable onOpen={setModalId} />}
      <BookingModal id={modalId} open={!!modalId} onClose={() => { setModalId(null); if (idParam) { params.delete('id'); setParams(params, { replace: true }) } }} />
    </div>
  )
}
