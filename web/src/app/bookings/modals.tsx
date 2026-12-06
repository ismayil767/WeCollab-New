import { useMemo, useState } from 'react'
import { Link, useNavigate } from 'react-router-dom'
import { useQuery, useQueryClient } from '@tanstack/react-query'
import { ArrowUpRight, ChevronLeft, Clock, Flag, MoreVertical, UserRound, X, Archive, CalendarX } from 'lucide-react'
import { api, errorMessage, type BookingDetail, type BookingSummary, type ContentItem, type Creator, type HistoryRow } from '@/lib/api'
import { useAuth } from '@/lib/auth'
import { DAYS, deliverablesSummary, fmt, MONTHS } from '@/lib/format'
import {
  Avatar, Button, Checkbox, IconButton, Label, Menu, MenuItem, Modal, ModalHeader, Notice, PageLoader, Radio, Stars, Tabs, Textarea, cx, useToast,
} from '@/components/ui'
import ContentViewer, { type ViewerItem } from '@/components/ContentViewer'
import {
  ContentGrid, FeedbackTab, HistoryTab, MetricsTab, PerformanceTab, StatusBadge, Timeline, buildSteps,
} from './parts'

export function useBookingDetail(id: string | null) {
  return useQuery({
    queryKey: ['booking', id],
    enabled: !!id,
    queryFn: async () => (await api.get<BookingDetail>(`/bookings/${id}`)).data,
  })
}

/** Invalidate everything a booking mutation can affect. */
export function useRefreshBookings() {
  const qc = useQueryClient()
  return () => {
    void qc.invalidateQueries({ queryKey: ['bookings'] })
    void qc.invalidateQueries({ queryKey: ['booking'] })
    void qc.invalidateQueries({ queryKey: ['visits'] })
    void qc.invalidateQueries({ queryKey: ['notifications'] })
    void qc.invalidateQueries({ queryKey: ['calendar'] })
    void qc.invalidateQueries({ queryKey: ['campaigns'] })
  }
}

const first = (name: string) => name.split(' ')[0]
const sameDay = (a: Date, b: Date) => a.toDateString() === b.toDateString()
const dayKey = (d: Date) => d.toDateString()

function DayCard({ d, selected, onClick, disabled }: { d: Date; selected: boolean; onClick: () => void; disabled?: boolean }) {
  return (
    <button type="button" disabled={disabled} onClick={onClick} aria-pressed={selected}
      className={cx('flex h-[78px] w-[60px] flex-col items-center justify-center rounded-lg border text-[13px] leading-tight transition disabled:opacity-40',
        selected ? 'border-accent bg-accent-soft/70 text-accent' : 'border-line bg-white text-body hover:border-line-2')}>
      <span>{DAYS[d.getDay()]}</span>
      <span className={cx('text-lg', selected ? 'text-accent' : 'text-ink')}>{d.getDate()}</span>
      <span>{MONTHS[d.getMonth()]}</span>
    </button>
  )
}

function TimeChip({ label, selected, onClick }: { label: string; selected: boolean; onClick: () => void }) {
  return (
    <button type="button" onClick={onClick} aria-pressed={selected}
      className={cx('h-8 w-[60px] rounded-md border text-[13px] transition', selected ? 'border-accent bg-accent-soft/70 text-accent' : 'border-line bg-white text-body hover:border-line-2')}>
      {label}
    </button>
  )
}

type Visit = BookingSummary

function useVisits(from: Date, to: Date) {
  return useQuery({
    queryKey: ['visits', dayKey(from), dayKey(to)],
    queryFn: async () => (await api.get<Visit[]>('/bookings/visits', { params: { from: from.toISOString(), to: to.toISOString() } })).data,
  })
}

function OtherVisits({ days, visits, excludeId, onClose }: { days: Date[]; visits: Visit[]; excludeId: string; onClose: () => void }) {
  return (
    <div className="flex h-full flex-col bg-soft">
      <div className="flex items-center justify-between border-b border-line px-5 py-4">
        <h3 className="text-base text-ink">Other visits</h3>
        <IconButton onClick={onClose} aria-label="Close"><X className="size-[18px]" /></IconButton>
      </div>
      <div className="flex-1 space-y-5 overflow-y-auto px-5 py-5">
        {days.length === 0 && <p className="text-sm text-muted">Pick a day to see other visits.</p>}
        {days.map((d) => {
          const list = visits.filter((v) => v.id !== excludeId && v.visitAt && sameDay(new Date(v.visitAt), d))
          return (
            <div key={dayKey(d)}>
              <div className="text-[13px] text-ink">{fmt.dow(d)}</div>
              {list.length ? list.map((v) => (
                <div key={v.id} className="mt-2 border-l-2 border-accent pl-2.5">
                  <div className="text-sm text-ink">{fmt.shortName(v.creator.name)} ({v.campaign.name})</div>
                  <div className="text-xs text-muted">{fmt.time(v.visitAt!)}{v.location && ` · ${v.location.name}`}</div>
                </div>
              )) : <p className="mt-2 text-[13px] text-muted">No other visits</p>}
            </div>
          )
        })}
      </div>
      <Link to="/app/bookings?tab=upcoming" className="flex items-center gap-1 px-5 py-5 text-sm text-accent hover:underline">See all upcoming visits <ArrowUpRight className="size-4" /></Link>
    </div>
  )
}

const PROPOSE_TIMES = ['10:00', '11:00', '12:00', '13:00', '15:00', '17:00', '19:00', '20:00']
const atTime = (d: Date, t: string) => { const [h, m] = t.split(':').map(Number); const x = new Date(d); x.setHours(h, m, 0, 0); return x }

/** Accept an application by picking one of the creator's slots, or propose up to two new dates. */
export function ScheduleModal({ b, open, onClose, startInPropose, mode = 'accept' }: { b: BookingDetail; open: boolean; onClose: () => void; startInPropose?: boolean; mode?: 'accept' | 'reschedule' }) {
  const toast = useToast()
  const refresh = useRefreshBookings()
  const [propose, setPropose] = useState(!!startInPropose)
  const [note, setNote] = useState('')
  const [busy, setBusy] = useState(false)
  const name = first(b.creator.name)
  const meta = `${b.campaign.name}${b.location ? ` · ${b.location.name}` : ''} · ${deliverablesSummary(b.campaign.config.deliverables).replace(' and ', ', ')}`

  const slots = useMemo(() => b.suggestedSlots.map((s) => new Date(s)).filter((d) => d.getTime() > Date.now()), [b.suggestedSlots])
  const slotDays = useMemo(() => {
    const m = new Map<string, Date>()
    slots.forEach((s) => { if (!m.has(dayKey(s))) m.set(dayKey(s), s) })
    return [...m.values()]
  }, [slots])
  const [day, setDay] = useState<Date | null>(slotDays[0] ?? null)
  const [slot, setSlot] = useState<Date | null>(slots[0] ?? null)

  const notice = b.campaign.config.noticeDays ?? 2
  const allowed = b.campaign.config.availableDays ?? []
  const proposeDays = useMemo(() => {
    const out: Date[] = []
    const d = new Date(); d.setHours(0, 0, 0, 0); d.setDate(d.getDate() + notice)
    while (out.length < 7) {
      const short = DAYS[d.getDay()]
      if (!allowed.length || allowed.includes(short)) out.push(new Date(d))
      d.setDate(d.getDate() + 1)
    }
    return out
  }, [notice, allowed])
  const [pDay, setPDay] = useState<Date>(proposeDays[0])
  const [picked, setPicked] = useState<Date[]>([])

  const rangeDays = propose ? proposeDays : slotDays
  const from = rangeDays[0] ?? new Date()
  const to = new Date((rangeDays.at(-1) ?? new Date()).getTime() + 86_400_000)
  const { data: visits = [] } = useVisits(from, to)
  const panelDays = propose ? [pDay] : slotDays

  const conflict = !propose && slot && visits.find((v) => v.id !== b.id && v.visitAt && sameDay(new Date(v.visitAt), slot))

  const togglePick = (d: Date) => {
    const exists = picked.find((p) => p.getTime() === d.getTime())
    if (exists) setPicked(picked.filter((p) => p !== exists))
    else if (picked.length < 2) setPicked([...picked, d])
    else toast('You can propose up to 2 dates', 'info')
  }

  const submit = async () => {
    setBusy(true)
    try {
      if (propose) {
        if (!picked.length) { toast('Select at least one date', 'error'); return }
        await api.post(`/bookings/${b.id}/propose`, { slots: picked.map((p) => p.toISOString()), note })
        toast(`New dates sent to ${name}`)
      } else if (mode === 'reschedule') {
        if (!slot) return
        await api.post(`/bookings/${b.id}/reschedule`, { visitAt: slot.toISOString() })
        toast('Visit rescheduled')
      } else {
        if (!slot) { toast('Pick a time', 'error'); return }
        await api.post(`/bookings/${b.id}/accept`, { visitAt: slot.toISOString(), note })
        toast(`Visit booked for ${fmt.visitShort(slot)}`)
      }
      refresh()
      onClose()
    } catch (e) { toast(errorMessage(e), 'error') } finally { setBusy(false) }
  }

  return (
    <Modal open={open} onClose={onClose} width={860} className="overflow-hidden">
      <div className="grid md:grid-cols-[1fr_315px]">
        <div className="flex flex-col">
          <div className="flex items-center justify-between border-b border-line px-5 py-4">
            {propose && slots.length > 0 ? (
              <button onClick={() => setPropose(false)} className="flex items-center gap-1.5 text-sm text-body hover:text-ink"><ChevronLeft className="size-4" />Back to {name}'s suggested dates</button>
            ) : <h2 className="text-base text-ink">{mode === 'reschedule' ? 'Reschedule visit' : 'Schedule visit'}</h2>}
            <span className="text-xs text-muted">Applied {fmt.dayMonth(b.appliedAt)}, {fmt.time(b.appliedAt)}</span>
          </div>
          <div className="space-y-7 px-5 py-6">
            <div className="flex items-center gap-3">
              <Avatar src={b.creator.avatarUrl} name={b.creator.name} size={44} />
              <div><div className="text-base text-ink">{b.creator.name}</div><div className="text-[13px] text-muted">{meta}</div></div>
            </div>

            {!propose ? (
              <div>
                <Label hint="Pick the one that works for you">{name}'s suggested times</Label>
                {slotDays.length ? (
                  <>
                    <div className="flex flex-wrap gap-2.5">
                      {slotDays.map((d) => <DayCard key={dayKey(d)} d={d} selected={!!day && sameDay(day, d)} onClick={() => { setDay(d); setSlot(slots.find((s) => sameDay(s, d)) ?? null) }} />)}
                    </div>
                    <div className="mt-3 flex flex-wrap gap-2.5">
                      {slots.filter((s) => day && sameDay(s, day)).map((s) => <TimeChip key={s.toISOString()} label={fmt.time(s)} selected={slot?.getTime() === s.getTime()} onClick={() => setSlot(s)} />)}
                    </div>
                    {conflict && (
                      <div className="mt-4 flex items-center gap-2 rounded-lg border border-primary/40 bg-primary-soft/60 px-3 py-2.5 text-[13px] text-ink">
                        <Clock className="size-4 text-primary-ink" />{fmt.shortName(conflict.creator.name)} is visiting at {fmt.time(conflict.visitAt!)} that day
                      </div>
                    )}
                  </>
                ) : <p className="text-sm text-muted">{name}'s suggested times have passed.</p>}
                <p className="mt-5 text-sm text-body">None of these work? <button onClick={() => setPropose(true)} className="link">Suggest a different date</button></p>
              </div>
            ) : (
              <div>
                <Label hint="Suggest alternative date that better fit your schedule.">Propose new dates</Label>
                <div className="flex flex-wrap gap-2.5">
                  {proposeDays.map((d) => <DayCard key={dayKey(d)} d={d} selected={sameDay(pDay, d)} onClick={() => setPDay(d)} />)}
                </div>
                <div className="mt-3 flex flex-wrap gap-2.5">
                  {PROPOSE_TIMES.map((t) => {
                    const at = atTime(pDay, t)
                    return <TimeChip key={t} label={t} selected={picked.some((p) => p.getTime() === at.getTime())} onClick={() => togglePick(at)} />
                  })}
                </div>
                <div className="mt-4 flex flex-wrap items-center gap-2 text-[13px] text-body">
                  {picked.length} of 2 selected
                  {picked.map((p) => (
                    <span key={p.toISOString()} className="inline-flex items-center gap-1.5 rounded-full border border-line px-2.5 py-1 text-xs text-ink">
                      {fmt.visitShort(p)}<button onClick={() => togglePick(p)} aria-label="Remove"><X className="size-3" /></button>
                    </span>
                  ))}
                </div>
              </div>
            )}

            {mode === 'accept' && (
              <div>
                <Label optional>Notes</Label>
                <Textarea value={note} onChange={(e) => setNote(e.target.value)} placeholder={`Leave your notes for ${name} here`} className="min-h-[100px]" />
              </div>
            )}
          </div>
          <div className="mt-auto grid grid-cols-2 gap-3 px-5 pb-6">
            <Button variant="secondary" size="lg" className="!text-base" onClick={onClose}>Cancel</Button>
            <Button size="lg" className="!text-base" loading={busy} onClick={() => void submit()}>{propose ? 'Send new dates' : mode === 'reschedule' ? 'Reschedule' : 'Confirm booking'}</Button>
          </div>
        </div>
        <div className="hidden border-l border-line md:block">
          <OtherVisits days={panelDays} visits={visits} excludeId={b.id} onClose={onClose} />
        </div>
      </div>
    </Modal>
  )
}

function ReasonModal({ open, onClose, title, heading, sub, reasons, confirm, onSubmit, blockLabel, notesPlaceholder = 'Additional feedback' }: {
  open: boolean; onClose: () => void; title: string; heading?: string; sub?: string; reasons: string[]; confirm: string
  onSubmit: (r: { reason: string; note: string; block: boolean }) => Promise<void>; blockLabel?: string; notesPlaceholder?: string
}) {
  const [reason, setReason] = useState(reasons[0])
  const [note, setNote] = useState('')
  const [block, setBlock] = useState(false)
  const [busy, setBusy] = useState(false)
  const toast = useToast()
  const go = async () => {
    if (reason === 'Other' && !note.trim()) { toast('Add a short note', 'error'); return }
    setBusy(true)
    try { await onSubmit({ reason: reason === 'Other' ? note.trim() : reason, note, block }); onClose() } catch (e) { toast(errorMessage(e), 'error') } finally { setBusy(false) }
  }
  return (
    <Modal open={open} onClose={onClose} width={530}>
      <ModalHeader title={title} onClose={onClose} />
      <div className="px-5 py-6">
        {heading && <h3 className="text-base text-ink">{heading}</h3>}
        {sub && <p className="mt-0.5 text-sm text-muted">{sub}</p>}
        <div className="mt-5 space-y-3" role="radiogroup">
          {reasons.map((r) => (
            <button key={r} type="button" role="radio" aria-checked={reason === r} onClick={() => setReason(r)} className="flex items-center gap-2.5 text-left text-[15px] text-ink">
              <Radio checked={reason === r} />{r}
            </button>
          ))}
        </div>
        <div className="mt-6">
          <Label optional={reason !== 'Other'} required={reason === 'Other'}>Notes</Label>
          <Textarea value={note} onChange={(e) => setNote(e.target.value)} placeholder={notesPlaceholder} className="min-h-[90px]" />
        </div>
        {blockLabel && <Checkbox className="mt-5" checked={block} onChange={setBlock}>{blockLabel}</Checkbox>}
        <div className="mt-6 grid grid-cols-2 gap-3">
          <Button variant="secondary" size="lg" className="!text-base" onClick={onClose}>Cancel</Button>
          <Button size="lg" className="!text-base" loading={busy} onClick={() => void go()}>{confirm}</Button>
        </div>
      </div>
    </Modal>
  )
}

export function DeclineModal({ b, open, onClose, onDone }: { b: BookingDetail; open: boolean; onClose: () => void; onDone?: () => void }) {
  const refresh = useRefreshBookings()
  const toast = useToast()
  const name = first(b.creator.name)
  return (
    <ReasonModal open={open} onClose={onClose} title="Decline application" heading={`Let ${name} know why it's not a match`} sub="Your feedback helps creators send better applications."
      reasons={['Lots of applicants, it was very competitive', "The dates don't work for us this time", 'Not the content type we need for this campaign', 'Not quite our style, but thank you!', 'Other']}
      confirm="Decline" blockLabel={`Don't show me ${name}'s applications again`}
      onSubmit={async ({ reason, note, block }) => {
        await api.post(`/bookings/${b.id}/decline`, { reason, note: reason === note.trim() ? undefined : note, block })
        toast('Application declined'); refresh(); onDone?.()
      }} />
  )
}

export function CancelBookingModal({ b, open, onClose }: { b: BookingDetail; open: boolean; onClose: () => void }) {
  const refresh = useRefreshBookings()
  const toast = useToast()
  return (
    <ReasonModal open={open} onClose={onClose} title="Cancel booking" heading={`Let ${first(b.creator.name)} know why you're cancelling`} sub="They'll get a notification right away."
      reasons={['Fully booked that day', 'The venue is closed that day', 'Change of plans for this campaign', 'Other']} confirm="Cancel booking"
      onSubmit={async ({ reason }) => { await api.post(`/bookings/${b.id}/cancel`, { reason }); toast('Booking cancelled'); refresh() }} />
  )
}

export function ReportModal({ b, open, onClose }: { b: BookingDetail; open: boolean; onClose: () => void }) {
  const refresh = useRefreshBookings()
  const toast = useToast()
  const name = first(b.creator.name)
  return (
    <ReasonModal open={open} onClose={onClose} title="Report an issue" heading="What went wrong?" sub="Our team reviews every report within 24 hours."
      reasons={[`${name} didn't show up`, "Content wasn't delivered", "Content doesn't match the brief", 'Inappropriate behaviour', 'Other']}
      confirm="Send report" notesPlaceholder="Tell us what happened"
      onSubmit={async ({ reason, note }) => { await api.post(`/bookings/${b.id}/report`, { reason, note }); toast('Thanks, we received your report'); refresh() }} />
  )
}

export function CompleteModal({ b, open, onClose, mode = 'complete' }: { b: BookingDetail; open: boolean; onClose: () => void; mode?: 'complete' | 'rate' }) {
  const refresh = useRefreshBookings()
  const toast = useToast()
  const [rating, setRating] = useState(b.rating ?? 0)
  const [note, setNote] = useState(b.feedback ?? '')
  const [block, setBlock] = useState(false)
  const [busy, setBusy] = useState(false)
  const name = first(b.creator.name)
  const total = b.deliverablesTotal
  const done = b.content.length
  const go = async () => {
    if (!rating) { toast('Rate the collab first', 'error'); return }
    setBusy(true)
    try {
      if (mode === 'complete') await api.post(`/bookings/${b.id}/complete`, { rating, feedback: note, block })
      else await api.post(`/bookings/${b.id}/rate`, { rating, feedback: note })
      toast(mode === 'complete' ? 'Collab completed' : 'Thanks for your rating')
      refresh(); onClose()
    } catch (e) { toast(errorMessage(e), 'error') } finally { setBusy(false) }
  }
  return (
    <Modal open={open} onClose={onClose} width={540}>
      <ModalHeader title={mode === 'complete' ? 'Mark as complete' : 'Rate this collab'} onClose={onClose} />
      <div className="px-5 py-6">
        {mode === 'complete' && done < total && (
          <div className="mb-6 flex items-center gap-2 rounded-lg border border-primary/40 bg-primary-soft/60 px-3 py-3 text-[13px] text-ink">
            <Clock className="size-4 text-primary-ink" />{done} of {total} delivered. You can still complete the collab now.
          </div>
        )}
        <h3 className="text-base text-ink">How was working with {name}?</h3>
        <div className="mt-2"><Stars value={rating} onChange={setRating} size={22} /></div>
        <div className="mt-6">
          <Label optional>Note for {name}</Label>
          <Textarea value={note} onChange={(e) => setNote(e.target.value)} placeholder="Additional feedback" className="min-h-[90px]" />
        </div>
        {mode === 'complete' && <Checkbox className="mt-5" checked={block} onChange={setBlock}>Don't show me {name}'s applications again</Checkbox>}
        <div className="mt-6 grid grid-cols-2 gap-3">
          <Button variant="secondary" size="lg" className="!text-base" onClick={onClose}>Cancel</Button>
          <Button size="lg" className="!text-base" loading={busy} onClick={() => void go()}>{mode === 'complete' ? 'Complete collab' : 'Save rating'}</Button>
        </div>
      </div>
    </Modal>
  )
}

// ---------------- Creator profile + invite ----------------
type CreatorProfileRes = { creator: Creator; content: ContentItem[]; collabsWithYou: HistoryRow[]; otherCollabs: HistoryRow[]; blocked: boolean }
type InviteOption = { id: string; name: string; endDate?: string; location?: string; spotsLeft: number; alreadyInvited: boolean }

function InviteView({ creator, onBack, onDone }: { creator: Creator; onBack: () => void; onDone: () => void }) {
  const toast = useToast()
  const refresh = useRefreshBookings()
  const { data: opts, isLoading } = useQuery({ queryKey: ['invite-options', creator.id], queryFn: async () => (await api.get<InviteOption[]>(`/creators/${creator.id}/invite-options`)).data })
  const [sel, setSel] = useState<string | null>(null)
  const [note, setNote] = useState('')
  const [busy, setBusy] = useState(false)
  const available = opts?.filter((o) => o.spotsLeft > 0 && !o.alreadyInvited) ?? []
  const selected = sel ?? available[0]?.id ?? null
  const pron = creator.menPercent > 60 ? 'him' : 'her'
  const send = async () => {
    if (!selected) return
    setBusy(true)
    try {
      await api.post(`/creators/${creator.id}/invite`, { campaignId: selected, note })
      toast(`Invite sent to ${first(creator.name)}`); refresh(); onDone()
    } catch (e) { toast(errorMessage(e), 'error') } finally { setBusy(false) }
  }
  return (
    <>
      <div className="flex items-center justify-between border-b border-line px-5 py-4">
        <button onClick={onBack} className="flex items-center gap-1.5 text-sm text-body hover:text-ink"><ChevronLeft className="size-4" />Back to profile</button>
        <IconButton onClick={onDone} aria-label="Close"><X className="size-[18px]" /></IconButton>
      </div>
      <div className="px-5 py-6">
        <div className="flex items-center gap-3">
          <Avatar src={creator.avatarUrl} name={creator.name} size={48} />
          <div>
            <div className="text-lg text-ink">Invite {fmt.shortName(creator.name)} to a campaign</div>
            <div className="text-sm text-muted">They'll get a notification and can suggest two times.</div>
          </div>
        </div>
        <Label>Select a campaign</Label>
        {isLoading ? <PageLoader /> : !opts?.length ? (
          <Notice tone="neutral">You don't have live campaigns. <Link to="/app/campaigns/new" className="link">Create one</Link> to invite creators.</Notice>
        ) : (
          <div className="space-y-2.5">
            {opts.map((o) => {
              const disabled = o.spotsLeft === 0 || o.alreadyInvited
              return (
                <button key={o.id} type="button" disabled={disabled} onClick={() => setSel(o.id)}
                  className={cx('w-full rounded-lg border px-4 py-3 text-left transition', selected === o.id && !disabled ? 'border-accent bg-accent-soft/60' : 'border-line hover:border-line-2', disabled && 'opacity-50')}>
                  <div className="text-[15px] text-ink">{o.name}</div>
                  <div className="text-[13px] text-muted">
                    {[o.location, o.endDate ? `until ${fmt.dayMonth(o.endDate)}` : 'ongoing', o.alreadyInvited ? 'Already invited' : o.spotsLeft === 0 ? 'Full, no spots left' : `${o.spotsLeft} spots left`].filter(Boolean).join(' · ')}
                  </div>
                </button>
              )
            })}
          </div>
        )}
        <div className="mt-6">
          <Label optional>Notes</Label>
          <Textarea value={note} onChange={(e) => setNote(e.target.value)} placeholder={`Why you'd love to work with ${pron}`} className="min-h-[90px]" />
        </div>
        <div className="mt-6 grid grid-cols-2 gap-3">
          <Button variant="secondary" size="lg" className="!text-base" onClick={onBack}>Cancel</Button>
          <Button size="lg" className="!text-base" disabled={!selected} loading={busy} onClick={() => void send()}>Send invite</Button>
        </div>
      </div>
    </>
  )
}

export function CreatorProfileModal({ creatorId, open, onClose, backLabel = 'Back to booking', startInvite }: { creatorId: string; open: boolean; onClose: () => void; backLabel?: string; startInvite?: boolean }) {
  const { data } = useQuery({ queryKey: ['creator', creatorId], enabled: open, queryFn: async () => (await api.get<CreatorProfileRes>(`/creators/${creatorId}`)).data })
  const [tab, setTab] = useState<'metrics' | 'content' | 'history'>('metrics')
  const [invite, setInvite] = useState(!!startInvite)
  const [viewer, setViewer] = useState<number | null>(null)
  const toast = useToast()
  const qc = useQueryClient()
  const items: ViewerItem[] = (data?.content ?? []).map((c) => ({ item: c, creator: data!.creator, campaign: { name: 'Collab' } }))
  return (
    <Modal open={open} onClose={onClose} width={630}>
      {!data ? <PageLoader /> : invite ? (
        <InviteView creator={data.creator} onBack={() => setInvite(false)} onDone={onClose} />
      ) : (
        <>
          <div className="flex items-center justify-between border-b border-line px-5 py-4">
            <button onClick={onClose} className="flex items-center gap-1.5 text-sm text-body hover:text-ink"><ChevronLeft className="size-4" />{backLabel}</button>
            <div className="flex items-center gap-1">
              <Menu trigger={({ toggle }) => <IconButton onClick={toggle} aria-label="More"><MoreVertical className="size-[18px]" /></IconButton>}>
                {(close) => (
                  <>
                    {data.creator.instagram && <MenuItem onClick={() => { close(); window.open(`https://instagram.com/${data.creator.instagram}`, '_blank', 'noopener') }}>View on Instagram</MenuItem>}
                    {data.creator.tikTok && <MenuItem onClick={() => { close(); window.open(`https://tiktok.com/@${data.creator.tikTok}`, '_blank', 'noopener') }}>View on TikTok</MenuItem>}
                    {data.blocked && data.collabsWithYou[0] && (
                      <MenuItem onClick={async () => { close(); await api.post(`/bookings/${data.collabsWithYou[0].id}/unblock`); toast('Creator unblocked'); void qc.invalidateQueries({ queryKey: ['creator', creatorId] }) }}>Unblock creator</MenuItem>
                    )}
                  </>
                )}
              </Menu>
              <IconButton onClick={onClose} aria-label="Close"><X className="size-[18px]" /></IconButton>
            </div>
          </div>
          <div className="flex items-center justify-between gap-3 px-5 pt-5">
            <div className="flex items-center gap-3">
              <Avatar src={data.creator.avatarUrl} name={data.creator.name} size={48} />
              <div><div className="text-lg text-ink">{data.creator.name}</div><div className="text-sm text-muted">@{data.creator.handle}</div></div>
            </div>
            <Button variant="secondary" size="lg" className="!text-base" onClick={() => setInvite(true)} disabled={data.blocked}>Invite to campaign</Button>
          </div>
          <Tabs size="sm" className="mt-5 px-5" value={tab} onChange={setTab} items={[{ value: 'metrics', label: 'Metrics' }, { value: 'content', label: 'Content' }, { value: 'history', label: 'History' }]} />
          <div className="max-h-[60vh] overflow-y-auto px-5 py-6">
            {tab === 'metrics' && <MetricsTab creator={data.creator} />}
            {tab === 'content' && <ContentGrid items={data.content} onOpen={(c) => setViewer(data.content.indexOf(c))} />}
            {tab === 'history' && <HistoryTab creator={data.creator} withYou={data.collabsWithYou} other={data.otherCollabs} />}
          </div>
          <ContentViewer items={items} index={viewer} onIndex={setViewer} onClose={() => setViewer(null)} />
        </>
      )}
    </Modal>
  )
}

// ---------------- Booking modal (upcoming / completed / archived) ----------------
function ConfirmPicker({ b, onDone }: { b: BookingDetail; onDone: () => void }) {
  const toast = useToast()
  const refresh = useRefreshBookings()
  const slots = useMemo(() => {
    const s = b.suggestedSlots.map((x) => new Date(x))
    if (b.visitAt && !s.some((x) => x.getTime() === new Date(b.visitAt!).getTime())) s.unshift(new Date(b.visitAt))
    return s.sort((a, z) => a.getTime() - z.getTime())
  }, [b])
  const days = useMemo(() => { const m = new Map<string, Date>(); slots.forEach((s) => m.has(dayKey(s)) || m.set(dayKey(s), s)); return [...m.values()] }, [slots])
  const initial = b.visitAt ? new Date(b.visitAt) : slots[0]
  const [day, setDay] = useState<Date | undefined>(initial)
  const [slot, setSlot] = useState<Date | undefined>(initial)
  const [busy, setBusy] = useState<'confirm' | 'cancel' | null>(null)
  const [cancelOpen, setCancelOpen] = useState(false)
  const [propose, setPropose] = useState(false)
  const confirm = async () => {
    if (!slot) return
    setBusy('confirm')
    try { await api.post(`/bookings/${b.id}/confirm`, { visitAt: slot.toISOString() }); toast('Booking confirmed'); refresh(); onDone() } catch (e) { toast(errorMessage(e), 'error') } finally { setBusy(null) }
  }
  return (
    <div className="mt-7">
      <h3 className="mb-3 text-base text-ink">Confirm booking</h3>
      <div className="flex flex-wrap gap-2.5">{days.map((d) => <DayCard key={dayKey(d)} d={d} selected={!!day && sameDay(day, d)} onClick={() => { setDay(d); setSlot(slots.find((s) => sameDay(s, d))) }} />)}</div>
      <div className="mt-3 flex flex-wrap gap-2.5">{slots.filter((s) => day && sameDay(s, day)).map((s) => <TimeChip key={s.toISOString()} label={fmt.time(s)} selected={slot?.getTime() === s.getTime()} onClick={() => setSlot(s)} />)}</div>
      <p className="mt-5 text-sm text-body">None of these work? <button onClick={() => setPropose(true)} className="link">Suggest a different date</button></p>
      <div className="mt-6 grid grid-cols-2 gap-3">
        <Button variant="secondary" size="lg" className="!text-base" onClick={() => setCancelOpen(true)}>Cancel booking</Button>
        <Button size="lg" className="!text-base" loading={busy === 'confirm'} onClick={() => void confirm()}>Confirm booking</Button>
      </div>
      <CancelBookingModal b={b} open={cancelOpen} onClose={() => { setCancelOpen(false); onDone() }} />
      {propose && <ScheduleModal b={b} open onClose={() => { setPropose(false); onDone() }} startInPropose mode="reschedule" />}
    </div>
  )
}

export function BookingModal({ id, open, onClose }: { id: string | null; open: boolean; onClose: () => void }) {
  const { data: b } = useBookingDetail(open ? id : null)
  const { user } = useAuth()
  const nav = useNavigate()
  const toast = useToast()
  const refresh = useRefreshBookings()
  const [tab, setTab] = useState<'content' | 'performance' | 'feedback'>('content')
  const [modal, setModal] = useState<null | 'profile' | 'invite' | 'reschedule' | 'cancel' | 'report' | 'rate' | 'complete'>(null)
  const [viewer, setViewer] = useState<number | null>(null)

  if (!open) return null
  const closed = b && ['Cancelled', 'Declined', 'Expired', 'NoShow'].includes(b.status)
  const done = b && ['Completed', 'Archived'].includes(b.status)
  const visitPassed = b?.visitAt && new Date(b.visitAt).getTime() < Date.now() + 6 * 3600_000
  const viewerItems: ViewerItem[] = b ? b.content.map((c) => ({ item: c, creator: b.creator, campaign: b.campaign, visitDate: b.visitedAt ?? b.visitAt })) : []
  const archive = async () => { try { await api.post(`/bookings/${b!.id}/archive`); toast('Archived'); refresh(); onClose() } catch (e) { toast(errorMessage(e), 'error') } }
  const checkin = async () => { try { await api.post(`/bookings/${b!.id}/checkin`); toast('Arrival confirmed'); refresh(); onClose(); nav('/app/bookings?tab=inprogress&id=' + b!.id) } catch (e) { toast(errorMessage(e), 'error') } }
  const pron = b && b.creator.menPercent > 60 ? 'him' : 'her'

  return (
    <>
      <Modal open={open && !modal} onClose={onClose} width={640}>
        {!b ? <PageLoader /> : (
          <>
            <div className="flex items-center justify-between gap-3 border-b border-line px-5 py-4">
              <div className="flex items-center gap-3">
                <Avatar src={b.creator.avatarUrl} name={b.creator.name} size={48} />
                <div>
                  <div className="flex items-center gap-2 text-lg text-ink">{fmt.shortName(b.creator.name)}{(done || closed) && <StatusBadge status={b.status} />}</div>
                  <div className="text-sm text-muted">{b.campaign.name}{b.location && ` · ${b.location.name}`}</div>
                </div>
              </div>
              <div className="flex items-center gap-1">
                <Menu trigger={({ toggle }) => <IconButton onClick={toggle} aria-label="More actions"><MoreVertical className="size-[18px]" /></IconButton>}>
                  {(close) => (
                    <>
                      <MenuItem icon={<UserRound className="size-4" />} onClick={() => { close(); setModal('profile') }}>View creator profile</MenuItem>
                      {b.status === 'Upcoming' && <MenuItem icon={<CalendarX className="size-4" />} onClick={() => { close(); setModal('reschedule') }}>Suggest a different date</MenuItem>}
                      {['Upcoming', 'InProgress', 'Completed'].includes(b.status) && <MenuItem icon={<Flag className="size-4" />} onClick={() => { close(); setModal('report') }}>Report an issue</MenuItem>}
                      {b.status === 'Completed' && <MenuItem icon={<Archive className="size-4" />} onClick={() => { close(); void archive() }}>Archive</MenuItem>}
                      {b.status === 'Upcoming' && <MenuItem danger icon={<X className="size-4" />} onClick={() => { close(); setModal('cancel') }}>Cancel booking</MenuItem>}
                    </>
                  )}
                </Menu>
                <IconButton onClick={onClose} aria-label="Close"><X className="size-[18px]" /></IconButton>
              </div>
            </div>
            <div className="max-h-[75vh] overflow-y-auto px-5 py-6">
              {b.needsConfirmation && b.status === 'Upcoming' && (
                <div className="mb-6 flex items-center gap-2 rounded-lg border border-primary/40 bg-primary-soft/60 px-3 py-2.5 text-[13px] text-ink">
                  <Clock className="size-4 text-primary-ink" />This booking was auto-approved based on your campaign settings.
                </div>
              )}
              <Timeline steps={buildSteps(b, { userName: user?.firstName })} collapse={!!done} />
              {b.status === 'Upcoming' && b.needsConfirmation && <ConfirmPicker b={b} onDone={onClose} />}
              {b.status === 'Upcoming' && !b.needsConfirmation && (
                <div className="mt-7 flex flex-wrap items-center justify-between gap-3">
                  <p className="text-sm text-body">Need to reschedule? <button onClick={() => setModal('reschedule')} className="link">Suggest a different date</button></p>
                  {visitPassed && <Button onClick={() => void checkin()}>Confirm arrival</Button>}
                </div>
              )}
              {b.status === 'InProgress' && (
                <div className="mt-7 flex justify-end"><Button onClick={() => setModal('complete')}>Complete booking</Button></div>
              )}
              {done && (
                <>
                  <Tabs size="sm" className="-mx-5 mt-7 px-5" value={tab} onChange={setTab} items={[{ value: 'content', label: 'Content' }, { value: 'performance', label: 'Performance' }, { value: 'feedback', label: 'Feedback' }]} />
                  <div className="pt-6">
                    {tab === 'content' && <ContentGrid cols={3} items={b.content} onOpen={(c) => setViewer(b.content.indexOf(c))} />}
                    {tab === 'performance' && <PerformanceTab items={b.content} title="Post performance" footer={<Link to="/app/reports" className="link mt-5 inline-block text-[15px]">See all campaigns in Reports</Link>} />}
                    {tab === 'feedback' && <FeedbackTab b={b} userName={user?.firstName} onRate={() => setModal('rate')} />}
                  </div>
                </>
              )}
              {closed && (
                <p className="mt-7 text-sm text-body">
                  Want to work with {first(b.creator.name)} again? <button onClick={() => setModal('profile')} className="link">View profile</button> or <button onClick={() => setModal('invite')} className="link">invite {pron} to a new campaign</button>.
                </p>
              )}
            </div>
          </>
        )}
      </Modal>
      {b && (modal === 'profile' || modal === 'invite') && <CreatorProfileModal creatorId={b.creator.id} open onClose={() => setModal(null)} startInvite={modal === 'invite'} />}
      {b && modal === 'reschedule' && <ScheduleModal b={b} open onClose={() => setModal(null)} startInPropose mode="reschedule" />}
      {b && modal === 'cancel' && <CancelBookingModal b={b} open onClose={() => setModal(null)} />}
      {b && modal === 'report' && <ReportModal b={b} open onClose={() => setModal(null)} />}
      {b && modal === 'rate' && <CompleteModal b={b} mode="rate" open onClose={() => setModal(null)} />}
      {b && modal === 'complete' && <CompleteModal b={b} open onClose={() => { setModal(null); onClose() }} />}
      <ContentViewer items={viewerItems} index={viewer} onIndex={setViewer} onClose={() => setViewer(null)} />
    </>
  )
}
