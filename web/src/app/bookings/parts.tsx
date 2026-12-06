import { useState, type ReactNode } from 'react'
import { Link } from 'react-router-dom'
import { ChevronDown, Eye, Film, Image as ImageIcon, Info } from 'lucide-react'
import type { BookingDetail, BookingStatus, ContentItem, Creator, Dist, HistoryRow } from '@/lib/api'
import { deliverablesSummary, fmt } from '@/lib/format'
import { Badge, KV, cx } from '@/components/ui'

// ---------- Status helpers ----------
export const STATUS_BADGE: Record<BookingStatus, { label: string; tone: 'neutral' | 'success' | 'warning' | 'danger' | 'info' | 'accent' }> = {
  Applied: { label: 'Pending', tone: 'warning' },
  Upcoming: { label: 'Upcoming', tone: 'accent' },
  InProgress: { label: 'In progress', tone: 'info' },
  Completed: { label: 'Completed', tone: 'success' },
  Archived: { label: 'Completed', tone: 'success' },
  Declined: { label: 'Declined', tone: 'neutral' },
  Expired: { label: 'Expired', tone: 'info' },
  Cancelled: { label: 'Cancelled', tone: 'danger' },
  NoShow: { label: 'No-show', tone: 'danger' },
}

export function StatusBadge({ status }: { status: BookingStatus }) {
  const s = STATUS_BADGE[status]
  return <Badge tone={s.tone} className="!h-[22px] !px-2 !text-xs !font-normal">{s.label}</Badge>
}

const DELIV_TO_TYPE: Record<string, ContentItem['type']> = { instagram_reel: 'Reel', instagram_story: 'Story', instagram_post: 'Post', tiktok_video: 'Video' }
export const typeLabel = (c: Pick<ContentItem, 'type' | 'platform'>) => (c.platform === 'TikTok' ? 'TikTok' : c.type)
export const postLabel = (c: Pick<ContentItem, 'type' | 'platform'>) => (c.platform === 'TikTok' ? 'TikTok Video' : `Instagram ${c.type}`)

/** Deliverables still owed by the creator, expanded per item. */
export function pendingDeliverables(b: BookingDetail) {
  const list = b.campaign.config.deliverables ?? []
  const delivered = new Map<string, number>()
  b.content.forEach((c) => delivered.set(c.type, (delivered.get(c.type) ?? 0) + 1))
  const out: { type: ContentItem['type']; label: string }[] = []
  for (const d of list) {
    const t = DELIV_TO_TYPE[d.type] ?? 'Reel'
    const have = delivered.get(t) ?? 0
    const missing = Math.max(0, d.count - have)
    delivered.set(t, Math.max(0, have - d.count))
    for (let i = 0; i < missing; i++) out.push({ type: t, label: d.type === 'tiktok_video' ? 'TikTok' : t })
  }
  return out
}

export function dueLabel(due?: string) {
  if (!due) return { text: '', overdue: false }
  const days = Math.ceil((new Date(due).getTime() - Date.now()) / 86_400_000)
  if (days < 0) return { text: `Overdue ${-days} day${days === -1 ? '' : 's'}`, overdue: true }
  if (days === 0) return { text: 'Due today', overdue: false }
  return { text: `Due in ${days} day${days === 1 ? '' : 's'}`, overdue: false }
}

// ---------- Timeline ----------
export type Step = { key: string; title: ReactNode; sub?: ReactNode; at?: string; tone?: 'done' | 'pending' | 'danger' }

export function Timeline({ steps, collapse }: { steps: Step[]; collapse?: boolean }) {
  const [expanded, setExpanded] = useState(false)
  const collapsed = !!collapse && !expanded && steps.length > 3
  const shown = collapsed ? [steps[0], steps[steps.length - 1]] : steps
  return (
    <ol className="relative">
      {shown.map((s, i) => (
        <li key={s.key} className="relative pb-6 pl-5 last:pb-0">
          {i < shown.length - 1 && (
            <span className={cx('absolute left-[3.5px] top-3 h-[calc(100%-4px)]', collapsed ? 'border-l border-dashed border-line-2' : 'w-px bg-line-2')} />
          )}
          <span className={cx('absolute left-0 top-[7px] size-2 rounded-full', s.tone === 'pending' ? 'bg-primary' : s.tone === 'danger' ? 'bg-danger' : 'bg-[#C3BDCD]')} />
          <div className="flex items-start justify-between gap-4">
            <div className="min-w-0">
              <div className="text-[15px] text-ink">{s.title}</div>
              {s.sub && <div className="mt-0.5 text-[13px] text-muted">{s.sub}</div>}
            </div>
            {s.at && <div className="shrink-0 text-xs text-muted">{fmt.stamp(s.at)}</div>}
          </div>
          {collapsed && i === 0 && (
            <button onClick={() => setExpanded(true)} className="mt-5 flex items-center gap-1 text-[13px] text-accent hover:underline">
              Show all {steps.length} steps <ChevronDown className="size-3.5" />
            </button>
          )}
        </li>
      ))}
    </ol>
  )
}

export function buildSteps(b: BookingDetail, opts: { userName?: string } = {}): Step[] {
  const loc = b.location?.name
  const steps: Step[] = [{
    key: 'applied',
    title: <>{b.invited ? 'Invited to' : 'Applied for'} <Link to={`/app/campaigns/${b.campaign.id}`} className="link">{b.campaign.name}</Link>{loc && <> · {loc}</>}</>,
    sub: `By @${b.creator.handle}`,
    at: b.appliedAt,
  }]
  const skip = new Set(['applied', 'invited', 'content'])
  for (const e of b.events) {
    if (skip.has(e.kind)) continue
    const danger = ['cancelled', 'declined', 'reported'].includes(e.kind) && b.status !== 'Completed'
    let title: ReactNode = e.title
    let sub = e.subtitle
    if (e.kind === 'cancelled') { title = 'Booking cancelled'; sub = `${b.cancelledBy === 'creator' ? `By @${b.creator.handle}` : 'By you'}${b.cancelReason ? ` · ${b.cancelReason}` : ''}` }
    if (e.kind === 'declined') sub = `By you · ${b.declineReason ?? ''}`
    steps.push({ key: e.id, title, sub, at: e.at, tone: danger ? 'danger' : 'done' })
  }
  if (b.status === 'Cancelled' && !b.events.some((e) => e.kind === 'cancelled')) {
    steps.push({ key: 'cancelled', title: 'Booking cancelled', sub: `${b.cancelledBy === 'creator' ? `By @${b.creator.handle}` : 'By you'}${b.cancelReason ? ` · ${b.cancelReason}` : ''}`, at: b.closedAt, tone: 'danger' })
  }
  for (const c of b.content) steps.push({ key: c.id, title: `${typeLabel(c)} posted`, sub: `By @${b.creator.handle}`, at: c.postedAt })
  steps.sort((a, z) => (a.at && z.at ? new Date(a.at).getTime() - new Date(z.at).getTime() : 0))

  if (b.status === 'Applied') {
    const d = fmt.daysLeft(b.expiresAt)
    steps.push({ key: 'pending', title: 'Waiting for your answer', sub: `Accept or decline within ${d} day${d === 1 ? '' : 's'}`, tone: 'pending' })
  } else if (b.status === 'Upcoming' && b.needsConfirmation) {
    steps.push({ key: 'pending', title: 'Waiting for confirmation', sub: `Waiting for ${opts.userName ?? 'you'}`, tone: 'pending' })
  } else if (b.status === 'Upcoming' && b.visitAt) {
    steps.push({ key: 'pending', title: 'Visit', sub: `${fmt.visit(b.visitAt)}${loc ? ` · ${loc}` : ''}`, tone: 'pending' })
  } else if (b.status === 'InProgress') {
    const next = pendingDeliverables(b)[0]
    if (next) {
      const due = b.contentDueAt
      const d = dueLabel(due)
      steps.push({ key: 'pending', title: next.label, sub: due ? `Due ${fmt.dow(due)} · ${d.overdue ? d.text.toLowerCase() : `in ${fmt.daysLeft(due)} days`}` : 'Waiting for content', tone: d.overdue ? 'danger' : 'pending' })
    }
  } else if (b.status === 'Expired') {
    steps.push({ key: 'expired', title: 'Application expired', sub: 'No answer within 7 days', at: b.closedAt ?? b.expiresAt, tone: 'danger' })
  } else if (b.status === 'NoShow') {
    steps.push({ key: 'noshow', title: 'Marked as no-show', sub: b.reportNote || 'The creator did not show up', at: b.closedAt, tone: 'danger' })
  }
  return steps
}

// ---------- Stat boxes ----------
export function StatBoxes({ items, className }: { items: { value: ReactNode; label: string; info?: string }[]; className?: string }) {
  return (
    <div className={cx('grid grid-cols-2 gap-3 md:grid-cols-4', className)}>
      {items.map((s) => (
        <div key={s.label} className="relative rounded-lg border border-line bg-white px-3.5 py-3.5">
          {s.info && <span title={s.info} className="absolute right-3 top-3 text-ink-3"><Info className="size-3.5" /></span>}
          <div className="text-2xl tracking-[-0.02em] text-ink">{s.value}</div>
          <div className="mt-1 text-[13px] text-muted">{s.label}</div>
        </div>
      ))}
    </div>
  )
}

function DistCard({ title, data }: { title: string; data: Dist[] }) {
  const top = [...data].sort((a, b) => b.value - a.value)[0]
  return (
    <div className="rounded-lg border border-line bg-white px-3.5 py-4">
      <div className="mb-3 flex items-center justify-between">
        <span className="text-[15px] text-ink">{title}</span>
        {top && <span className="text-[13px] text-muted">Mostly {top.label.replace('-', '–')}</span>}
      </div>
      <div className="space-y-2">
        {data.map((d) => (
          <div key={d.label}>
            <div className="text-[13px] text-ink">{d.label}</div>
            <div className="flex items-center gap-2">
              <div className="h-1 flex-1 rounded-full bg-tint"><div className="h-full rounded-full bg-accent" style={{ width: `${Math.min(100, d.value)}%` }} /></div>
              <span className="w-10 text-right text-xs text-muted">{String(d.value).replace('.', ',')}%</span>
            </div>
          </div>
        ))}
      </div>
    </div>
  )
}

export function MetricsTab({ creator }: { creator: Creator }) {
  const men = Math.round(creator.menPercent)
  return (
    <div>
      <StatBoxes items={[
        { value: fmt.compact(creator.followers), label: 'Followers' },
        { value: fmt.compact(creator.reach30d), label: 'Reach, last 30 days' },
        { value: fmt.compact(creator.avgViews), label: 'Average views' },
        { value: `${String(creator.engagementRate).replace('.', ',')}%`, label: 'Engagement', info: 'Average likes, comments, saves and shares per view' },
      ]} />
      <h3 className="mb-4 mt-7 text-base text-ink">Audience</h3>
      <div className="grid gap-3 md:grid-cols-2">
        <DistCard title="Age" data={creator.age} />
        <DistCard title="Location" data={creator.location} />
      </div>
      <div className="mt-5 rounded-lg border border-line bg-white px-3.5 py-4">
        <div className="mb-3 flex items-center justify-between">
          <span className="text-[15px] text-ink">Genre</span>
          <span className="flex items-center gap-4 text-[13px] text-muted">
            <span className="flex items-center gap-1.5"><span className="size-2 rounded-full bg-accent" />Men <b className="font-medium text-ink">{men}%</b></span>
            <span className="flex items-center gap-1.5"><span className="size-2 rounded-full bg-line-2" />Women <b className="font-medium text-ink">{100 - men}%</b></span>
          </span>
        </div>
        <div className="flex gap-1.5">
          <div className="h-1 rounded-full bg-accent" style={{ width: `${men}%` }} />
          <div className="h-1 flex-1 rounded-full bg-line-2" />
        </div>
      </div>
    </div>
  )
}

// ---------- Content ----------
export function ContentTile({ c, onClick, className }: { c: ContentItem; onClick?: () => void; className?: string }) {
  return (
    <button type="button" onClick={onClick} className={cx('group relative aspect-[9/12] overflow-hidden rounded-lg bg-tint text-left', className)}>
      {c.thumbnailUrl ? <img src={c.thumbnailUrl} alt="" className="size-full object-cover transition duration-300 group-hover:scale-[1.03]" loading="lazy" /> : <div className="flex size-full items-center justify-center text-ink-3"><ImageIcon className="size-5" strokeWidth={1.5} /></div>}
      {c.type !== 'Story' && <span className="absolute left-2.5 top-2.5 flex items-center gap-1 rounded-full bg-white/90 px-2 py-0.5 text-[11px] text-ink"><Eye className="size-3" />{fmt.compact(c.views)}</span>}
      <span className="absolute bottom-2.5 left-2.5 rounded-full bg-white/90 px-2 py-0.5 text-[11px] text-ink">{typeLabel(c)}</span>
    </button>
  )
}

export function DueTile({ label, due }: { label: string; due?: string }) {
  return (
    <div className="relative flex aspect-[9/12] flex-col items-center justify-center rounded-lg border border-dashed border-line-2 bg-white">
      <span className="absolute left-2.5 top-2.5 rounded-full bg-tint px-2 py-0.5 text-[11px] text-ink">{label}</span>
      <Film className="size-5 text-ink-3" strokeWidth={1.5} />
      {due && <span className="absolute bottom-2.5 right-2.5 text-[11px] text-muted">{dueLabel(due).text}</span>}
    </div>
  )
}

export function ContentGrid({ items, onOpen, pending, due, cols = 4 }: { items: ContentItem[]; onOpen?: (c: ContentItem) => void; pending?: { label: string }[]; due?: string; cols?: 3 | 4 }) {
  if (!items.length && !pending?.length) return <p className="py-10 text-center text-sm text-muted">No content yet.</p>
  return (
    <div className={cx('grid grid-cols-2 gap-2.5', cols === 4 ? 'md:grid-cols-4' : 'md:grid-cols-3')}>
      {items.map((c) => <ContentTile key={c.id} c={c} onClick={() => onOpen?.(c)} />)}
      {pending?.map((p, i) => <DueTile key={i} label={p.label} due={due} />)}
    </div>
  )
}

export function PerformanceTab({ items, title = 'Individual performance', footer }: { items: ContentItem[]; title?: string; footer?: ReactNode }) {
  const views = items.reduce((a, c) => a + c.views, 0)
  const reach = items.reduce((a, c) => a + c.reach, 0)
  const inter = items.reduce((a, c) => a + c.likes + c.comments + c.saves + c.shares, 0)
  const eng = views ? (inter * 100) / views : 0
  if (!items.length) return <p className="py-10 text-center text-sm text-muted">Performance appears once content is posted.</p>
  return (
    <div>
      <StatBoxes items={[
        { value: fmt.compact(views), label: 'Views' },
        { value: fmt.compact(reach), label: 'Reach' },
        { value: fmt.compact(inter), label: 'Interactions' },
        { value: fmt.pct(eng), label: 'Engagement', info: 'Interactions divided by views' },
      ]} />
      <div className="mb-3 mt-7 flex items-center justify-between">
        <h3 className="text-[15px] text-ink">{title}</h3>
        <span className="text-xs text-muted">Updated 2 hours ago</span>
      </div>
      <div className="overflow-x-auto rounded-lg border border-line">
        <table className="w-full min-w-[520px] text-sm">
          <thead>
            <tr className="border-b border-line text-left text-[13px] text-ink">
              <th className="px-4 py-3 font-normal">Post</th>
              <th className="px-3 py-3 text-right font-normal">Views</th>
              <th className="px-3 py-3 text-right font-normal">Reach</th>
              <th className="px-3 py-3 text-right font-normal">Interactions</th>
              <th className="px-4 py-3 text-right font-normal">Engagement</th>
            </tr>
          </thead>
          <tbody>
            {items.map((c) => (
              <tr key={c.id} className="border-b border-line last:border-0">
                <td className="px-4 py-3">
                  <a href={c.url} target="_blank" rel="noreferrer" className="flex items-center gap-3 hover:opacity-80">
                    {c.thumbnailUrl ? <img src={c.thumbnailUrl} alt="" className="size-8 rounded object-cover" /> : <span className="flex size-8 items-center justify-center rounded bg-tint"><ImageIcon className="size-3.5 text-ink-3" /></span>}
                    <span><span className="block text-[13px] text-ink">{postLabel(c)}</span><span className="block text-[11px] text-muted">{fmt.dayMonth(c.postedAt)}</span></span>
                  </a>
                </td>
                <td className="px-3 py-3 text-right text-body">{fmt.compact(c.views)}</td>
                <td className="px-3 py-3 text-right text-body">{fmt.compact(c.reach)}</td>
                <td className="px-3 py-3 text-right text-body">{fmt.compact(c.likes + c.comments + c.saves + c.shares)}</td>
                <td className="px-4 py-3 text-right text-body">{fmt.pct(c.engagementRate)}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
      {footer}
    </div>
  )
}

function HistoryList({ title, rows }: { title: string; rows: HistoryRow[] }) {
  if (!rows.length) return null
  const tone = (s: string) => (s === 'Completed' || s === 'Archived' ? 'success' : s === 'Cancelled' || s === 'NoShow' ? 'danger' : 'info') as 'success' | 'danger' | 'info'
  const label = (s: string) => (s === 'Completed' || s === 'Archived' ? 'Completed' : s === 'Cancelled' ? 'Cancelled' : s === 'NoShow' ? 'No-show' : 'On going')
  return (
    <div className="mt-7">
      <h3 className="mb-2 text-[15px] text-ink">{title}</h3>
      {rows.map((r) => (
        <div key={r.id} className="flex items-center gap-3 border-b border-line py-3.5 last:border-0">
          <span className="flex size-9 items-center justify-center rounded-md bg-tint text-ink-3"><ImageIcon className="size-4" strokeWidth={1.5} /></span>
          <div className="flex-1">
            <div className="text-sm text-ink">{r.campaign}</div>
            <div className="text-xs text-muted">{r.visitAt ? fmt.dayMonth(r.visitAt) : '–'}{r.content && ` · ${r.content}`}</div>
          </div>
          <Badge tone={tone(r.status)} className="!font-normal">{label(r.status)}</Badge>
        </div>
      ))}
    </div>
  )
}

export function HistoryTab({ creator, withYou, other }: { creator: Creator; withYou: HistoryRow[]; other: HistoryRow[] }) {
  const satisfied = Math.round(creator.collabsCompleted * Math.min(1, creator.rating / 5))
  return (
    <div>
      <StatBoxes items={[
        { value: creator.collabsCompleted, label: 'Collabs completed' },
        { value: creator.collabsCancelled, label: 'Collabs cancelled' },
        { value: creator.noShows, label: 'No-show' },
        { value: `${satisfied} of ${creator.collabsCompleted}`, label: 'Satisfied clients', info: 'Venues that rated the collab 4 stars or more' },
      ]} />
      <HistoryList title="Collabs with you" rows={withYou} />
      <HistoryList title="Other collabs" rows={other} />
      {!withYou.length && !other.length && <p className="mt-8 text-center text-sm text-muted">No previous collabs yet.</p>}
    </div>
  )
}

export function OverviewTab({ b }: { b: BookingDetail }) {
  const c = b.campaign
  const offer = c.config.instagram?.enabled ? c.config.instagram : c.config.tiktok
  const rows: [ReactNode, ReactNode][] = [
    ['Campaign', c.name],
    ['Offer', offer?.description || c.offerSummary || '–'],
    ['Deliverables', deliverablesSummary(c.config.deliverables, c.config.handles)],
    ['Type', c.type],
    ['Duration', fmt.range(c.startDate, c.endDate)],
  ]
  if (b.message) rows.push(['Message', `“${b.message}”`])
  if (b.inviteNote) rows.push(['Your invite note', `“${b.inviteNote}”`])
  return (
    <div>
      <h3 className="mb-2 text-base text-ink">Collab details</h3>
      <KV rows={rows} />
    </div>
  )
}

export function FeedbackTab({ b, userName, onRate }: { b: BookingDetail; userName?: string; onRate?: () => void }) {
  const first = b.creator.name.split(' ')[0]
  return (
    <div>
      <h3 className="mb-3 text-base text-ink">{first}'s feedback</h3>
      {b.creatorFeedback ? (
        <div className="rounded-lg border border-line px-4 py-4">
          {b.creatorFeedbackTags.length > 0 && <div className="mb-3 flex flex-wrap gap-2">{b.creatorFeedbackTags.map((t) => <Badge key={t} className="!h-6 !px-2 !font-normal">{t}</Badge>)}</div>}
          <p className="text-[15px] text-ink">“{b.creatorFeedback}”</p>
          <p className="mt-3 text-[13px] text-muted">By @{b.creator.handle}{b.creatorFeedbackAt && ` · ${fmt.dayMonth(b.creatorFeedbackAt)}`}</p>
        </div>
      ) : <p className="rounded-lg border border-line px-4 py-4 text-sm text-muted">{first} hasn't left feedback yet.</p>}
      <h3 className="mb-3 mt-6 text-base text-ink">Your feedback</h3>
      {b.rating ? (
        <div className="rounded-lg border border-line px-4 py-4">
          <div className="flex items-center gap-2">
            <span className="tracking-[2px] text-primary">{'★'.repeat(b.rating)}<span className="text-line-2">{'★'.repeat(5 - b.rating)}</span></span>
            <span className="text-sm text-ink">{b.rating} of 5</span>
          </div>
          {b.feedback && <p className="mt-3 text-[15px] text-ink">“{b.feedback}”</p>}
          <p className="mt-3 text-[13px] text-muted">By {b.feedbackBy ?? userName}{b.feedbackAt && ` · ${fmt.dayMonth(b.feedbackAt)}`}</p>
        </div>
      ) : (
        <div className="flex items-center justify-between rounded-lg border border-line px-4 py-4">
          <p className="text-sm text-muted">You haven't rated this collab yet.</p>
          {onRate && <button onClick={onRate} className="text-sm text-accent hover:underline">Rate this collab</button>}
        </div>
      )}
    </div>
  )
}

export function ChevronMore({ open }: { open: boolean }) {
  return <ChevronDown className={cx('size-3.5 transition', open && 'rotate-180')} />
}
