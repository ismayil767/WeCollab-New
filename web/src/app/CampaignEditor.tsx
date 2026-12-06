import { useEffect, useMemo, useRef, useState, type ReactNode } from 'react'
import { useNavigate, useParams } from 'react-router-dom'
import { useQuery, useQueryClient } from '@tanstack/react-query'
import {
  AtSign, Bold, Calendar, CircleAlert, Clock, Copy, Eye, Image as ImageIcon, Italic, Link2, List, ListOrdered, MoreVertical,
  Plus, Redo2, Smile, Sparkles, Trash2, Undo2, Users, Check, Video, X, PlusCircle, Clapperboard, Info,
} from 'lucide-react'
import {
  api, errorCode, errorMessage, upload,
  type Campaign, type CampaignConfig, type Deliverable, type Location, type PlatformOffer, type Subscription, type Tier,
} from '@/lib/api'
import { deliverablesSummary, fmt } from '@/lib/format'
import {
  Badge, Button, Card, CardHeader, Drawer, Field, Input, Label, Menu, MenuItem, Modal, ModalHeader, PageLoader, Segmented,
  Select, Textarea, Toggle, cx, useToast,
} from '@/components/ui'
import { PageHeader } from './Layout'

const CREATOR_CATEGORIES = ['Food', 'Lifestyle', 'Travel', 'Beauty', 'Fashion', 'Fitness', 'Family', 'Nightlife', 'Coffee']
const DIETARY = ['Vegetarian', 'Halal', 'Vegan', 'Gluten free']
const DAYS = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
const DAY_NAMES: Record<string, string> = { Mon: 'Monday', Tue: 'Tuesday', Wed: 'Wednesday', Thu: 'Thursday', Fri: 'Friday', Sat: 'Saturday', Sun: 'Sunday' }
const DELIVERABLE_TYPES = [
  { value: 'instagram_reel', label: 'Instagram reel' },
  { value: 'instagram_story', label: 'Instagram story' },
  { value: 'instagram_post', label: 'Instagram post' },
  { value: 'tiktok_video', label: 'TikTok video' },
]

const emptyOffer = (enabled: boolean): PlatformOffer => ({
  enabled, description: '', peopleCovered: 2,
  tiers: [{ minFollowers: 1, maxFollowers: 1000, guests: 1, offer: '' }, { minFollowers: 1000, maxFollowers: 10000, guests: 2, offer: '' }],
})

const defaultConfig = (): CampaignConfig => ({
  media: [], categories: [], ageRestriction: 'none', dietary: [], requirePhone: false, mustVisit: true,
  instagram: emptyOffer(true), tiktok: emptyOffer(false),
  deliverables: [{ type: 'instagram_reel', count: 1, notes: '' }],
  handles: [], ongoing: false, visibleBeforeStart: true, noticeDays: 2, availableDays: [],
  bookingLimit: { enabled: false, count: 1, period: 'week', notes: '' },
  approval: 'manual', locationIds: [],
})

type Form = {
  name: string
  details: string
  type: Campaign['type']
  creatorsNeeded: number
  startDate: string
  endDate: string
  applicationDeadline: string
  coverUrl?: string
  config: CampaignConfig
}

const dateOnly = (v?: string) => (v ? v.slice(0, 10) : '')
const toIso = (v: string) => (v ? new Date(`${v}T00:00:00`).toISOString() : undefined)
const stripHtml = (html: string) => { const d = document.createElement('div'); d.innerHTML = html; return d.textContent ?? '' }

/** Allow only basic formatting tags from the rich text editor. */
export function sanitize(html: string) {
  const doc = new DOMParser().parseFromString(`<div>${html}</div>`, 'text/html')
  const allowed = new Set(['B', 'STRONG', 'I', 'EM', 'UL', 'OL', 'LI', 'A', 'BR', 'P', 'DIV', 'SPAN'])
  const walk = (el: Element) => {
    for (const child of Array.from(el.children)) {
      if (!allowed.has(child.tagName)) { child.replaceWith(...Array.from(child.childNodes)); continue }
      for (const attr of Array.from(child.attributes)) {
        if (!(child.tagName === 'A' && attr.name === 'href' && /^https?:/i.test(attr.value))) child.removeAttribute(attr.name)
      }
      if (child.tagName === 'A') { child.setAttribute('target', '_blank'); child.setAttribute('rel', 'noreferrer') }
      walk(child)
    }
  }
  walk(doc.body.firstElementChild!)
  return doc.body.firstElementChild!.innerHTML
}

function RichText({ value, onChange, max = 4000 }: { value: string; onChange: (v: string) => void; max?: number }) {
  const ref = useRef<HTMLDivElement>(null)
  const [emoji, setEmoji] = useState(false)
  useEffect(() => {
    if (ref.current && ref.current.innerHTML !== value) ref.current.innerHTML = value
  }, [value])
  const cmd = (c: string, arg?: string) => {
    ref.current?.focus()
    document.execCommand(c, false, arg)
    onChange(sanitize(ref.current?.innerHTML ?? ''))
  }
  const len = stripHtml(value).length
  const tools: [ReactNode, string, () => void][] = [
    [<Undo2 className="size-4" />, 'Undo', () => cmd('undo')],
    [<Redo2 className="size-4" />, 'Redo', () => cmd('redo')],
    [null, '', () => {}],
    [<Bold className="size-4" />, 'Bold', () => cmd('bold')],
    [<Italic className="size-4" />, 'Italic', () => cmd('italic')],
    [<List className="size-4" />, 'Bulleted list', () => cmd('insertUnorderedList')],
    [<ListOrdered className="size-4" />, 'Numbered list', () => cmd('insertOrderedList')],
    [null, '', () => {}],
    [<Link2 className="size-4" />, 'Link', () => { const u = prompt('Link URL', 'https://'); if (u) cmd('createLink', u) }],
    [<Smile className="size-4" />, 'Emoji', () => setEmoji((e) => !e)],
  ]
  return (
    <div className="rounded-lg border border-line bg-white focus-within:border-accent focus-within:ring-2 focus-within:ring-accent/15">
      <div className="relative flex items-center gap-1 border-b border-line px-3 py-2">
        {tools.map(([icon, label, fn], i) => icon
          ? <button key={i} type="button" title={label} aria-label={label} onMouseDown={(e) => e.preventDefault()} onClick={fn} className="flex size-8 items-center justify-center rounded-md text-ink-3 hover:bg-tint hover:text-ink">{icon}</button>
          : <span key={i} className="mx-1 h-5 w-px bg-line" />)}
        {emoji && (
          <div className="anim-pop absolute left-[300px] top-11 z-20 grid grid-cols-6 gap-1 rounded-lg border border-line bg-white p-2 shadow-lg">
            {['🍳', '🥞', '☕', '🍰', '🍷', '🍸', '🥗', '🍝', '✨', '📸', '🎥', '❤️'].map((e) => (
              <button key={e} type="button" onMouseDown={(ev) => ev.preventDefault()} onClick={() => { cmd('insertText', e); setEmoji(false) }} className="size-8 rounded hover:bg-tint">{e}</button>
            ))}
          </div>
        )}
      </div>
      <div className="relative">
        <div
          ref={ref}
          contentEditable
          role="textbox"
          aria-multiline="true"
          aria-label="Campaign details"
          onInput={(e) => onChange(sanitize((e.target as HTMLDivElement).innerHTML))}
          onBlur={(e) => onChange(sanitize((e.target as HTMLDivElement).innerHTML))}
          className="min-h-[170px] px-3 py-4 text-[15px] text-ink outline-none [&_a]:link [&_ol]:list-decimal [&_ol]:pl-5 [&_ul]:list-disc [&_ul]:pl-5"
        />
        {!len && <div className="pointer-events-none absolute left-3 top-4 text-[15px] text-faint">Describe your campaign…</div>}
        <div className={cx('px-3 pb-2 text-right text-xs', len > max ? 'text-danger' : 'text-muted')}>{len}/{max}</div>
      </div>
    </div>
  )
}

function MultiToggle({ options, value, onChange, labels }: { options: string[]; value: string[]; onChange: (v: string[]) => void; labels?: Record<string, string> }) {
  return (
    <div className="inline-flex flex-wrap rounded-lg border border-line bg-white">
      {options.map((o) => {
        const on = value.includes(o)
        return (
          <button
            key={o}
            type="button"
            aria-pressed={on}
            onClick={() => onChange(on ? value.filter((x) => x !== o) : [...value, o])}
            className={cx('-ml-px h-10 border px-3 text-sm transition first:ml-0 first:rounded-l-lg last:rounded-r-lg',
              on ? 'relative z-10 border-accent bg-accent-soft/70 text-accent' : 'border-transparent border-l-line text-ink-3 first:border-l-transparent hover:text-ink')}
          >
            {labels?.[o] ?? o}
          </button>
        )
      })}
    </div>
  )
}

function NumberInput({ value, onChange, min = 0, className }: { value: number; onChange: (v: number) => void; min?: number; className?: string }) {
  return <Input type="number" min={min} value={Number.isFinite(value) ? value : ''} onChange={(e) => onChange(Math.max(min, Number(e.target.value)))} className={cx('w-[120px]', className)} />
}

function MultiSelect({ options, value, onChange, placeholder }: { options: string[]; value: string[]; onChange: (v: string[]) => void; placeholder: string }) {
  return (
    <Menu
      align="left"
      className="w-full"
      trigger={({ toggle }) => (
        <button type="button" onClick={toggle} className="flex min-h-11 w-full flex-wrap items-center gap-1.5 rounded-lg border border-line bg-white px-3 py-2 text-left text-sm">
          {value.length ? value.map((v) => <Badge key={v} tone="accent" className="!h-6 !text-xs">{v}</Badge>) : <span className="text-ink-3">{placeholder}</span>}
        </button>
      )}
    >
      {() => options.map((o) => (
        <MenuItem key={o} onClick={() => onChange(value.includes(o) ? value.filter((x) => x !== o) : [...value, o])}>
          <span className="flex-1">{o}</span>{value.includes(o) && <Check className="size-4 text-accent" />}
        </MenuItem>
      ))}
    </Menu>
  )
}

function OfferEditor({ title, offer, onChange, onRemove, platform }: { title: string; offer: PlatformOffer; onChange: (o: PlatformOffer) => void; onRemove?: () => void; platform: string }) {
  const setTier = (i: number, t: Partial<Tier>) => onChange({ ...offer, tiers: offer.tiers.map((x, k) => (k === i ? { ...x, ...t } : x)) })
  return (
    <Card>
      <CardHeader title={title} right={onRemove && <button type="button" onClick={onRemove} aria-label={`Remove ${platform} offer`} className="text-ink-3 hover:text-danger"><Trash2 className="size-[18px]" /></button>} />
      <div className="space-y-6 p-6">
        <Field label="What do you offer?" required hint={'Be specific. "300 AZN" tells a creator nothing; "dinner for two up to 80 AZN" does.'}>
          <Textarea value={offer.description} onChange={(e) => onChange({ ...offer, description: e.target.value })} placeholder="Dinner for two up to 80 AZN" />
        </Field>
        <div>
          <Label required hint={`Offers for ${platform} creators by follower count`}>{platform} offer</Label>
          <div className="space-y-3">
            {offer.tiers.map((t, i) => (
              <div key={i} className="grid grid-cols-2 items-center gap-3 md:grid-cols-[120px_120px_120px_1fr_auto]">
                <Input type="number" aria-label="Min followers" value={t.minFollowers} onChange={(e) => setTier(i, { minFollowers: Number(e.target.value) })} />
                <Input type="number" aria-label="Max followers" value={t.maxFollowers} onChange={(e) => setTier(i, { maxFollowers: Number(e.target.value) })} />
                <Select aria-label="Guests" value={String(t.guests)} onChange={(e) => setTier(i, { guests: Number(e.target.value) })}>
                  {[0, 1, 2, 3, 4].map((g) => <option key={g} value={g}>{g ? `+${g} guest${g > 1 ? 's' : ''}` : 'No guests'}</option>)}
                </Select>
                <Input placeholder="Offer" value={t.offer} onChange={(e) => setTier(i, { offer: e.target.value })} />
                <button type="button" onClick={() => onChange({ ...offer, tiers: offer.tiers.filter((_, k) => k !== i) })} className="justify-self-start text-sm text-danger hover:underline">Remove</button>
              </div>
            ))}
          </div>
          <button type="button" onClick={() => { const last = offer.tiers.at(-1); onChange({ ...offer, tiers: [...offer.tiers, { minFollowers: last?.maxFollowers ?? 1, maxFollowers: (last?.maxFollowers ?? 1000) * 10, guests: 1, offer: '' }] }) }} className="mt-3 flex items-center gap-1.5 text-[15px] text-accent hover:underline">
            <Plus className="size-4" />Add offer
          </button>
        </div>
        <Field label="How many people does the offer cover?" hint={'"Dinner for two" is a 2'}>
          <NumberInput min={1} value={offer.peopleCovered} onChange={(v) => onChange({ ...offer, peopleCovered: v })} />
        </Field>
      </div>
    </Card>
  )
}

function MediaPicker({ media, onChange }: { media: string[]; onChange: (m: string[]) => void }) {
  const toast = useToast()
  const [busy, setBusy] = useState(false)
  const imgRef = useRef<HTMLInputElement>(null)
  const vidRef = useRef<HTMLInputElement>(null)
  const isVideo = (u: string) => /\.(mp4|mov)$/i.test(u)
  const images = media.filter((m) => !isVideo(m))
  const video = media.find(isVideo)
  const add = async (files: FileList | null, kind: 'image' | 'video') => {
    if (!files?.length) return
    setBusy(true)
    try {
      const list = Array.from(files).slice(0, kind === 'image' ? 5 - images.length : 1)
      const urls = await Promise.all(list.map(upload))
      onChange(kind === 'video' ? [...images, ...urls] : [...images, ...urls, ...(video ? [video] : [])])
    } catch (e) { toast(errorMessage(e, 'Upload failed'), 'error') } finally { setBusy(false) }
  }
  const tile = 'relative size-[175px] shrink-0 overflow-hidden rounded-lg'
  return (
    <div className="flex flex-wrap gap-3.5">
      {images.map((m) => (
        <div key={m} className={tile}>
          <img src={m} alt="" className="size-full object-cover" />
          <button type="button" onClick={() => onChange(media.filter((x) => x !== m))} aria-label="Remove image" className="absolute right-2 top-2 flex size-7 items-center justify-center rounded-full bg-white/90 text-ink hover:bg-white"><X className="size-4" /></button>
        </div>
      ))}
      {video && (
        <div className={tile}>
          <video src={video} className="size-full object-cover" muted />
          <button type="button" onClick={() => onChange(media.filter((x) => x !== video))} aria-label="Remove video" className="absolute right-2 top-2 flex size-7 items-center justify-center rounded-full bg-white/90 text-ink"><X className="size-4" /></button>
        </div>
      )}
      {images.length < 5 && (
        <button type="button" disabled={busy} onClick={() => imgRef.current?.click()} className={cx(tile, 'flex flex-col items-center justify-center gap-1.5 border border-dashed border-ink-3/50 text-[13px] text-accent hover:bg-accent-soft/40')}>
          <ImageIcon className="size-[18px]" strokeWidth={1.5} />Choose images
        </button>
      )}
      {!video && (
        <button type="button" disabled={busy} onClick={() => vidRef.current?.click()} className={cx(tile, 'flex flex-col items-center justify-center gap-1.5 border border-dashed border-ink-3/50 text-[13px] text-accent hover:bg-accent-soft/40')}>
          <Video className="size-[18px]" strokeWidth={1.5} />Choose video
        </button>
      )}
      <input ref={imgRef} type="file" accept="image/*" multiple hidden onChange={(e) => { void add(e.target.files, 'image'); e.target.value = '' }} />
      <input ref={vidRef} type="file" accept="video/mp4,video/quicktime" hidden onChange={(e) => { void add(e.target.files, 'video'); e.target.value = '' }} />
    </div>
  )
}

function ReviewSection({ title, rows, onEdit }: { title: string; rows: [string, ReactNode][]; onEdit?: () => void }) {
  return (
    <div className="mt-6 first:mt-0">
      <div className="mb-1 flex items-center justify-between">
        <h3 className="text-[15px] text-ink">{title}</h3>
        {onEdit && <button type="button" onClick={onEdit} className="text-sm text-accent hover:underline">Edit</button>}
      </div>
      <dl>
        {rows.map(([k, v]) => (
          <div key={k} className="grid grid-cols-[140px_1fr] gap-4 border-b border-line py-2.5 last:border-0 md:grid-cols-[234px_1fr]">
            <dt className="text-sm text-muted">{k}</dt>
            <dd className="whitespace-pre-line text-[15px] text-ink">{v || '–'}</dd>
          </div>
        ))}
      </dl>
    </div>
  )
}

function tierSummary(t: Tier) {
  return `${fmt.compact(t.minFollowers)} to ${fmt.compact(t.maxFollowers)} followers · +${t.guests} guest${t.guests === 1 ? '' : 's'}${t.offer ? ` · ${t.offer}` : ''}`
}

function scheduleSummary(f: Form) {
  if (!f.startDate) return '–'
  const start = fmt.dayMonth(f.startDate)
  return f.config.ongoing || !f.endDate ? `From ${start}, ongoing` : `${start} – ${fmt.dayMonth(f.endDate)}`
}

export function CampaignPreview({ form, open, onClose, locations }: { form: Form; open: boolean; onClose: () => void; locations: Location[] }) {
  const c = form.config
  const offer = c.instagram.enabled ? c.instagram : c.tiktok
  const firstTier = offer.tiers[0]
  const cover = c.media.find((m) => !/\.(mp4|mov)$/i.test(m))
  const loc = locations.find((l) => c.locationIds.includes(l.id)) ?? locations.find((l) => l.isPrimary)
  const icon = (t: string) => t.includes('story') ? <PlusCircle className="size-[18px]" strokeWidth={1.5} /> : <Clapperboard className="size-[18px]" strokeWidth={1.5} />
  return (
    <Drawer open={open} onClose={onClose} title="This is a simplified preview" width={480}
      footer={<Button block size="lg" disabled title="Creators apply from the WeCollab app">Apply</Button>}>
      <div className="-mx-5 -mt-6">
        {cover ? <img src={cover} alt="" className="h-[232px] w-full object-cover" /> : <div className="flex h-[232px] items-center justify-center bg-tint text-ink-3"><ImageIcon className="size-6" strokeWidth={1.5} /></div>}
        <div className="border-b border-line px-5 py-6">
          <h3 className="text-[22px] tracking-[-0.02em] text-ink">{form.name || 'Untitled campaign'}</h3>
          {loc && <p className="mt-1 text-sm text-muted">{loc.name} · {loc.address}</p>}
          <div className="mt-3 text-sm leading-relaxed text-body [&_ol]:list-decimal [&_ol]:pl-5 [&_ul]:list-disc [&_ul]:pl-5" dangerouslySetInnerHTML={{ __html: sanitize(form.details) || '<span class="text-faint">No details yet</span>' }} />
          {(c.dietary.length > 0 || c.ageRestriction !== 'none') && (
            <div className="mt-4 flex flex-wrap gap-2">
              {c.dietary.map((d) => <span key={d} className="rounded-md border border-line bg-tint px-2 py-1 text-sm text-ink">{d}</span>)}
              {c.ageRestriction !== 'none' && <span className="rounded-md border border-line bg-tint px-2 py-1 text-sm text-ink">{c.ageRestriction}</span>}
            </div>
          )}
        </div>
        <div className="border-b border-line px-5 py-5">
          <h4 className="text-base text-ink">Offer</h4>
          <p className="mt-3 text-sm text-body">{offer.description || '–'}{firstTier && ` · +${firstTier.guests} guest${firstTier.guests === 1 ? '' : 's'}`}</p>
        </div>
        <div className="border-b border-line px-5 py-5">
          <h4 className="text-base text-ink">Deliverables</h4>
          <ul className="mt-3 space-y-2.5 text-sm text-body">
            {c.deliverables.map((d, i) => (
              <li key={i} className="flex items-center gap-2.5">{icon(d.type)}<span className="flex-1">{DELIVERABLE_TYPES.find((x) => x.value === d.type)?.label}</span><span className="text-accent">x {d.count}</span></li>
            ))}
            {c.handles.map((h) => <li key={h} className="flex items-center gap-2.5"><AtSign className="size-[18px]" strokeWidth={1.5} />Tag {h}</li>)}
          </ul>
        </div>
        <div className="px-5 py-5">
          <h4 className="text-base text-ink">Scheduling</h4>
          <ul className="mt-3 space-y-2.5 text-sm text-body">
            <li className="flex items-center gap-2.5"><Calendar className="size-[18px]" strokeWidth={1.5} />{form.startDate ? `From ${fmt.dayMonth(form.startDate)}` : 'Start date not set'}{c.availableDays.length ? ` · ${c.availableDays.map((d) => `${DAY_NAMES[d]}s`).join(', ')}` : ''}</li>
            <li className="flex items-center gap-2.5"><Clock className="size-[18px]" strokeWidth={1.5} />Book at least {c.noticeDays} day{c.noticeDays === 1 ? '' : 's'} ahead</li>
          </ul>
        </div>
      </div>
    </Drawer>
  )
}

function useLocations() {
  return useQuery({ queryKey: ['locations'], queryFn: async () => (await api.get<Location[]>('/locations')).data })
}

export default function CampaignEditor() {
  const { id } = useParams()
  const isNew = !id
  const nav = useNavigate()
  const qc = useQueryClient()
  const toast = useToast()
  const { data: campaign, isLoading } = useQuery({
    queryKey: ['campaign', id],
    enabled: !isNew,
    queryFn: async () => (await api.get<Campaign>(`/campaigns/${id}`)).data,
  })
  const { data: billing } = useQuery({ queryKey: ['billing'], queryFn: async () => (await api.get<{ subscription: Subscription | null }>('/billing')).data })
  const { data: locations = [] } = useLocations()
  const hasPlan = !!billing?.subscription && ['Active', 'Trial'].includes(billing.subscription.status)

  const [form, setForm] = useState<Form | null>(null)
  const [errors, setErrors] = useState<Record<string, string>>({})
  const [busy, setBusy] = useState<'draft' | 'publish' | null>(null)
  const [preview, setPreview] = useState(false)
  const [handleInput, setHandleInput] = useState('')
  const [confirmClose, setConfirmClose] = useState(false)
  const [planBlocked, setPlanBlocked] = useState(false)
  const refs = { basics: useRef<HTMLDivElement>(null), requirements: useRef<HTMLDivElement>(null), offer: useRef<HTMLDivElement>(null), deliverables: useRef<HTMLDivElement>(null), scheduling: useRef<HTMLDivElement>(null), approval: useRef<HTMLDivElement>(null) }

  useEffect(() => {
    if (isNew) {
      const today = new Date()
      setForm({ name: '', details: '', type: 'Barter', creatorsNeeded: 2, startDate: dateOnly(today.toISOString()), endDate: '', applicationDeadline: '', config: defaultConfig() })
    } else if (campaign) {
      const cfg = { ...defaultConfig(), ...campaign.config } as CampaignConfig
      setForm({
        name: campaign.name === 'Untitled campaign' ? '' : campaign.name, details: campaign.details, type: campaign.type, creatorsNeeded: campaign.creatorsNeeded,
        startDate: dateOnly(campaign.startDate), endDate: dateOnly(campaign.endDate), applicationDeadline: dateOnly(campaign.applicationDeadline), coverUrl: campaign.coverUrl, config: cfg,
      })
    }
  }, [isNew, campaign])

  useEffect(() => {
    // Default the visit location to the primary location for new campaigns.
    if (form && isNew && !form.config.locationIds.length && locations.length) {
      const primary = locations.find((l) => l.isPrimary) ?? locations[0]
      setForm({ ...form, config: { ...form.config, locationIds: [primary.id] } })
    }
  }, [locations, form, isNew])

  const offerSummary = useMemo(() => {
    if (!form) return ''
    const o = form.config.instagram.enabled ? form.config.instagram : form.config.tiktok
    return o.description.split(/[,.]/)[0]?.trim() ?? ''
  }, [form])

  if ((!isNew && isLoading) || !form) return <PageLoader />

  const c = form.config
  const set = (p: Partial<Form>) => setForm({ ...form, ...p })
  const setCfg = (p: Partial<CampaignConfig>) => setForm({ ...form, config: { ...form.config, ...p } })
  const setDeliv = (i: number, d: Partial<Deliverable>) => setCfg({ deliverables: c.deliverables.map((x, k) => (k === i ? { ...x, ...d } : x)) })
  const scrollTo = (k: keyof typeof refs) => refs[k].current?.scrollIntoView({ behavior: 'smooth', block: 'start' })
  const readOnly = campaign?.status === 'Completed'

  const validate = () => {
    const e: Record<string, string> = {}
    if (!form.name.trim()) e.name = 'Give your campaign a name'
    if (!stripHtml(form.details).trim()) e.details = 'Tell creators what the campaign is about'
    if (stripHtml(form.details).length > 4000) e.details = 'Keep it under 4000 characters'
    if (!c.instagram.enabled && !c.tiktok.enabled) e.offer = 'Add at least one offer'
    if (c.instagram.enabled && !c.instagram.description.trim()) e.offer = 'Describe your Instagram offer'
    if (c.tiktok.enabled && !c.tiktok.description.trim()) e.offer = 'Describe your TikTok offer'
    if (!c.deliverables.length) e.deliverables = 'Add at least one deliverable'
    if (!form.startDate) e.startDate = 'Pick a start date'
    if (!c.ongoing && !form.endDate) e.endDate = 'Pick an end date or choose ongoing'
    if (!c.ongoing && form.endDate && form.startDate && form.endDate < form.startDate) e.endDate = 'End date must be after the start date'
    if (!c.ongoing && !form.applicationDeadline) e.applicationDeadline = 'Set an application deadline'
    setErrors(e)
    const first = Object.keys(e)[0]
    if (first) {
      const map: Record<string, keyof typeof refs> = { name: 'basics', details: 'basics', offer: 'offer', deliverables: 'deliverables', startDate: 'scheduling', endDate: 'scheduling', applicationDeadline: 'scheduling' }
      scrollTo(map[first] ?? 'basics')
    }
    return !first
  }

  const payload = () => ({
    name: form.name.trim(), details: form.details, type: form.type, offerSummary, creatorsNeeded: form.creatorsNeeded,
    startDate: toIso(form.startDate), endDate: c.ongoing ? undefined : toIso(form.endDate),
    applicationDeadline: c.ongoing ? undefined : toIso(form.applicationDeadline),
    coverUrl: c.media.find((m) => !/\.(mp4|mov)$/i.test(m)) ?? '',
    config: c,
  })

  const save = async (publish: boolean) => {
    if (publish && !validate()) return
    setBusy(publish ? 'publish' : 'draft')
    try {
      let saved: Campaign
      if (isNew) saved = (await api.post<Campaign>('/campaigns', payload())).data
      else saved = (await api.put<Campaign>(`/campaigns/${id}`, payload())).data
      if (publish && (isNew || campaign?.status === 'Draft')) {
        try {
          saved = (await api.post<Campaign>(`/campaigns/${saved.id}/publish`)).data
          toast(saved.status === 'Scheduled' ? 'Campaign scheduled' : 'Campaign published')
        } catch (ex) {
          if (errorCode(ex) === 'plan_required') { setPlanBlocked(true); scrollTo('approval') }
          toast(errorMessage(ex), 'error')
          if (isNew) nav(`/app/campaigns/${saved.id}`, { replace: true })
          return
        }
      } else toast(publish ? 'Changes saved' : 'Draft saved')
      void qc.invalidateQueries({ queryKey: ['campaigns'] })
      void qc.invalidateQueries({ queryKey: ['setup'] })
      qc.setQueryData(['campaign', saved.id], saved)
      if (publish) nav(`/app/campaigns?tab=${saved.status}`)
      else if (isNew) nav(`/app/campaigns/${saved.id}`, { replace: true })
    } catch (ex) {
      toast(errorMessage(ex), 'error')
    } finally { setBusy(null) }
  }

  const action = async (kind: 'close' | 'duplicate' | 'delete') => {
    try {
      if (kind === 'delete') { await api.delete(`/campaigns/${id}`); toast('Campaign deleted'); nav('/app/campaigns?tab=Draft') }
      if (kind === 'close') { await api.post(`/campaigns/${id}/close`); toast('Campaign closed'); nav('/app/campaigns?tab=Completed') }
      if (kind === 'duplicate') { const { data } = await api.post<Campaign>(`/campaigns/${id}/duplicate`); toast('Campaign duplicated'); nav(`/app/campaigns/${data.id}`) }
      void qc.invalidateQueries({ queryKey: ['campaigns'] })
    } catch (ex) { toast(errorMessage(ex), 'error') }
  }

  const statusBadge = <Badge className="!h-6 !px-2 !text-[13px] !font-normal">{campaign?.status ?? 'Draft'}</Badge>
  const showPlanNotice = !hasPlan || planBlocked
  const isDraft = isNew || campaign?.status === 'Draft'

  return (
    <div className="mx-auto max-w-[1100px]">
      <PageHeader
        badge={statusBadge}
        title={isNew ? 'Create campaign' : isDraft ? 'Edit draft' : form.name || 'Campaign'}
        sub={isDraft ? "Set up your offer and publish when you're ready." : `${campaign?.applications ?? 0} pending applications · ${fmt.range(campaign?.startDate, campaign?.endDate)}`}
        right={
          <div className="flex items-center gap-2">
            <Button variant="secondary" size="lg" className="!text-base" onClick={() => setPreview(true)}><Eye className="size-[18px]" />Preview campaign</Button>
            {!isNew && (
              <Menu trigger={({ toggle }) => <Button variant="secondary" size="lg" className="!px-3" onClick={toggle} aria-label="More actions"><MoreVertical className="size-[18px]" /></Button>}>
                {(close) => (
                  <>
                    <MenuItem icon={<Copy className="size-4" />} onClick={() => { close(); void action('duplicate') }}>Duplicate</MenuItem>
                    {campaign?.status !== 'Completed' && campaign?.status !== 'Draft' && <MenuItem icon={<X className="size-4" />} onClick={() => { close(); setConfirmClose(true) }}>Close campaign</MenuItem>}
                    {campaign?.status === 'Draft' && <MenuItem danger icon={<Trash2 className="size-4" />} onClick={() => { close(); void action('delete') }}>Delete draft</MenuItem>}
                  </>
                )}
              </Menu>
            )}
          </div>
        }
      />

      <fieldset disabled={readOnly} className="min-w-0 space-y-10">
        <div ref={refs.basics} className="scroll-mt-6">
          <Card>
            <CardHeader title="Basics" />
            <div className="space-y-7 p-6">
              <Field label="Campaign name" required error={errors.name}>
                <Input value={form.name} onChange={(e) => set({ name: e.target.value })} placeholder="Untitled campaign" invalid={!!errors.name} maxLength={120} />
              </Field>
              <Field label="Campaign details" required hint="Creators read this first. Be concrete" error={errors.details}>
                <RichText value={form.details} onChange={(v) => set({ details: v })} />
              </Field>
              <Field label="Images and video" required hint="Choose 1 video and up to 5 images to showcase your campaign">
                <MediaPicker media={c.media} onChange={(m) => setCfg({ media: m })} />
              </Field>
              <Field label="Campaign type" required>
                <Segmented variant="boxed" value={form.type} onChange={(v) => set({ type: v })} options={[{ value: 'Paid', label: 'Paid' }, { value: 'Barter', label: 'Barter' }, { value: 'Hybrid', label: 'Hybrid' }]} />
              </Field>
            </div>
          </Card>
        </div>

        <div ref={refs.requirements} className="scroll-mt-6">
          <Card>
            <CardHeader title="Creator requirements" />
            <div className="space-y-7 p-6">
              <Field label="Creator categories" hint="Leave empty to accept any niche">
                <MultiSelect options={CREATOR_CATEGORIES} value={c.categories} onChange={(v) => setCfg({ categories: v })} placeholder="Any category" />
              </Field>
              <Field label="Creators needed" hint="The campaign closes once this many are accepted">
                <NumberInput min={1} value={form.creatorsNeeded} onChange={(v) => set({ creatorsNeeded: v })} />
              </Field>
              <Field label="Age restriction">
                <Segmented variant="boxed" value={c.ageRestriction} onChange={(v) => setCfg({ ageRestriction: v })} options={[{ value: 'none', label: 'None' }, { value: '18+', label: '18+' }, { value: '21+', label: '21+' }]} />
              </Field>
              <Field label="What you can cater for" hint="Lets a creator rule themselves out before applying">
                <MultiToggle options={DIETARY} value={c.dietary} onChange={(v) => setCfg({ dietary: v })} />
              </Field>
              <Field label="Require phone  number">
                <Toggle tone="accent" checked={c.requirePhone} onChange={(v) => setCfg({ requirePhone: v })} label="Require phone number" />
              </Field>
              <Field label="Creator must visit the venue" hint="Turn off for remote UGC work">
                <Toggle tone="accent" checked={c.mustVisit} onChange={(v) => setCfg({ mustVisit: v })} label="Creator must visit the venue" />
              </Field>
            </div>
          </Card>
        </div>

        <div ref={refs.offer} className="scroll-mt-6 space-y-10">
          {errors.offer && <p className="text-sm text-danger">{errors.offer}</p>}
          {c.instagram.enabled ? (
            <OfferEditor title="Instagram offer" platform="Instagram" offer={c.instagram} onChange={(o) => setCfg({ instagram: o })} onRemove={c.tiktok.enabled ? () => setCfg({ instagram: { ...c.instagram, enabled: false } }) : undefined} />
          ) : (
            <button type="button" onClick={() => setCfg({ instagram: { ...emptyOffer(true), description: c.tiktok.description } })} className="flex h-[54px] w-full items-center justify-center gap-2 rounded-lg border border-dashed border-ink-3/50 text-[15px] text-accent hover:bg-accent-soft/40">
              <Plus className="size-4" />Add Instagram offer
            </button>
          )}
          {c.tiktok.enabled ? (
            <OfferEditor title="TikTok offer" platform="TikTok" offer={c.tiktok} onChange={(o) => setCfg({ tiktok: o })} onRemove={() => setCfg({ tiktok: { ...c.tiktok, enabled: false } })} />
          ) : (
            <button type="button" onClick={() => setCfg({ tiktok: { ...emptyOffer(true), description: c.instagram.description } })} className="flex h-[54px] w-full items-center justify-center gap-2 rounded-lg border border-dashed border-ink-3/50 text-[15px] text-accent hover:bg-accent-soft/40">
              <Plus className="size-4" />Add TikTok offer
            </button>
          )}
        </div>

        <div ref={refs.deliverables} className="scroll-mt-6">
          <Card>
            <CardHeader title="Deliverables" />
            <div className="space-y-7 p-6">
              <div>
                <Label required hint="What content would you like in return">Deliverables</Label>
                <div className="space-y-3">
                  {c.deliverables.map((d, i) => (
                    <div key={i} className="grid grid-cols-[1fr_100px] items-center gap-3 md:grid-cols-[210px_120px_1fr_auto]">
                      <Select aria-label="Deliverable type" value={d.type} onChange={(e) => setDeliv(i, { type: e.target.value })}>
                        {DELIVERABLE_TYPES.map((t) => <option key={t.value} value={t.value}>{t.label}</option>)}
                      </Select>
                      <Input type="number" min={1} aria-label="Count" value={d.count} onChange={(e) => setDeliv(i, { count: Math.max(1, Number(e.target.value)) })} />
                      <Input placeholder="Notes (optional)" value={d.notes} onChange={(e) => setDeliv(i, { notes: e.target.value })} className="col-span-2 md:col-span-1" />
                      <button type="button" onClick={() => setCfg({ deliverables: c.deliverables.filter((_, k) => k !== i) })} className="justify-self-start text-sm text-danger hover:underline">Remove</button>
                    </div>
                  ))}
                </div>
                {errors.deliverables && <p className="mt-2 text-xs text-danger">{errors.deliverables}</p>}
                <button type="button" onClick={() => setCfg({ deliverables: [...c.deliverables, { type: 'instagram_story', count: 1, notes: '' }] })} className="mt-3 flex items-center gap-1.5 text-[15px] text-accent hover:underline">
                  <Plus className="size-4" />Add deliverable
                </button>
              </div>
              <div>
                <Label hint="Let the influencer know who to tag in their content">Handles</Label>
                <form className="flex gap-3" onSubmit={(e) => {
                  e.preventDefault()
                  const h = handleInput.trim().replace(/^@/, '')
                  if (h && !c.handles.includes(`@${h}`)) setCfg({ handles: [...c.handles, `@${h}`] })
                  setHandleInput('')
                }}>
                  <div className="flex h-11 flex-1 rounded-lg border border-line bg-white focus-within:border-accent">
                    <span className="flex items-center border-r border-line bg-soft px-3.5 text-sm text-ink-3">@</span>
                    <input value={handleInput} onChange={(e) => setHandleInput(e.target.value)} placeholder="venue" className="flex-1 rounded-r-lg px-3 text-sm outline-none" aria-label="Handle" />
                  </div>
                  <Button variant="secondary" size="lg" className="!h-11 !text-sm">Add</Button>
                </form>
                {c.handles.length > 0 && (
                  <div className="mt-3 flex flex-wrap gap-2">
                    {c.handles.map((h) => (
                      <span key={h} className="inline-flex items-center gap-1.5 rounded bg-tint px-2 py-1 text-xs text-ink-3">
                        {h}<button type="button" aria-label={`Remove ${h}`} onClick={() => setCfg({ handles: c.handles.filter((x) => x !== h) })}><X className="size-3" /></button>
                      </span>
                    ))}
                  </div>
                )}
              </div>
            </div>
          </Card>
        </div>

        <div ref={refs.scheduling} className="scroll-mt-6">
          <Card>
            <CardHeader title="Scheduling" />
            <div className="space-y-7 p-6">
              <Field label="Campaign dates" required hint="Creators can apply from these dates. Select 'ongoing' for an indefinite campaign" error={errors.startDate || errors.endDate}>
                <div className="flex flex-wrap items-center gap-2.5">
                  <Input type="date" aria-label="Start date" value={form.startDate} onChange={(e) => set({ startDate: e.target.value })} className="w-[150px]" />
                  <Segmented variant="boxed" value={c.ongoing ? 'ongoing' : 'until'} onChange={(v) => setCfg({ ongoing: v === 'ongoing' })} options={[{ value: 'until', label: 'Until a date' }, { value: 'ongoing', label: 'Ongoing' }]} className="[&>button]:px-4" />
                  {!c.ongoing && <Input type="date" aria-label="End date" min={form.startDate} value={form.endDate} onChange={(e) => set({ endDate: e.target.value, applicationDeadline: form.applicationDeadline || e.target.value })} className="w-[150px]" />}
                </div>
              </Field>
              <Field label={<span className="inline-flex items-center gap-1.5">Visible before the start date <span title="Creators can see the campaign and plan ahead before it opens"><Info className="size-3.5 text-ink-3" /></span></span>}>
                <Toggle tone="accent" checked={c.visibleBeforeStart} onChange={(v) => setCfg({ visibleBeforeStart: v })} label="Visible before the start date" />
              </Field>
              <Field label={<span className="inline-flex items-center gap-1.5">Require days notice <span title="Minimum days between booking and the visit"><Info className="size-3.5 text-ink-3" /></span></span>}>
                <NumberInput value={c.noticeDays} onChange={(v) => setCfg({ noticeDays: v })} />
              </Field>
              {!c.ongoing && (
                <Field label="Application deadline" required hint="After this, no new applications" error={errors.applicationDeadline}>
                  <Input type="date" max={form.endDate || undefined} value={form.applicationDeadline} onChange={(e) => set({ applicationDeadline: e.target.value })} className="w-[150px]" />
                </Field>
              )}
              <Field label="Available days" hint="Days you will host a visit. Leave all unticked for any day.">
                <MultiToggle options={DAYS} value={c.availableDays} onChange={(v) => setCfg({ availableDays: DAYS.filter((d) => v.includes(d)) })} />
              </Field>
              {locations.length > 0 && (
                <Field label="Locations" hint="Where creators will visit">
                  <MultiToggle options={locations.map((l) => l.id)} labels={Object.fromEntries(locations.map((l) => [l.id, l.name]))} value={c.locationIds} onChange={(v) => setCfg({ locationIds: v })} />
                </Field>
              )}
              <Field label="Booking limit" hint="Automatically block off availability once limits are reached">
                <Toggle tone="accent" checked={c.bookingLimit.enabled} onChange={(v) => setCfg({ bookingLimit: { ...c.bookingLimit, enabled: v } })} label="Booking limit" />
                {c.bookingLimit.enabled && (
                  <div className="mt-5 grid grid-cols-2 gap-3 md:grid-cols-[120px_210px_1fr]">
                    <Input type="number" min={1} aria-label="Limit" value={c.bookingLimit.count} onChange={(e) => setCfg({ bookingLimit: { ...c.bookingLimit, count: Math.max(1, Number(e.target.value)) } })} />
                    <Select aria-label="Period" value={c.bookingLimit.period} onChange={(e) => setCfg({ bookingLimit: { ...c.bookingLimit, period: e.target.value } })}>
                      <option value="day">Per day</option><option value="week">Per week</option><option value="month">Per month</option>
                    </Select>
                    <Input placeholder="Notes (optional)" value={c.bookingLimit.notes} onChange={(e) => setCfg({ bookingLimit: { ...c.bookingLimit, notes: e.target.value } })} className="col-span-2 md:col-span-1" />
                  </div>
                )}
              </Field>
            </div>
          </Card>
        </div>

        <div ref={refs.approval} className="scroll-mt-6">
          <Card>
            <CardHeader title="Approval" />
            <div className="p-6">
              <Label hint="Choose how you'd like to approve creators applications">Approval type</Label>
              <div className="grid gap-4 md:grid-cols-3">
                {([
                  ['manual', Users, 'Manual approval', 'You review every applicant and decide yourself.'],
                  ['smart', Sparkles, 'Smart approval', 'Creators who meet the requirements are accepted automatically.'],
                  ['auto', Check, 'Approve all', 'Every creator who applies is accepted automatically.'],
                ] as const).map(([v, Icon, t, d]) => (
                  <button key={v} type="button" onClick={() => setCfg({ approval: v as CampaignConfig['approval'] })} aria-pressed={c.approval === v}
                    className={cx('rounded-lg border p-5 text-left transition', c.approval === v ? 'border-accent bg-accent-soft/60' : 'border-line hover:border-line-2')}>
                    <div className="flex size-8 items-center justify-center rounded-md bg-white text-accent shadow-sm ring-1 ring-line"><Icon className="size-4" strokeWidth={1.5} /></div>
                    <div className="mt-4 text-[15px] text-ink">{t}</div>
                    <div className="mt-1 text-sm text-muted">{d}</div>
                  </button>
                ))}
              </div>
            </div>
          </Card>
        </div>

        <Card>
          <CardHeader title="Review" />
          <div className="p-6">
            {isDraft && showPlanNotice && (
              <div className="mb-8 flex items-start gap-3 rounded-lg border border-primary/40 bg-primary-soft/60 px-4 py-4">
                <CircleAlert className="mt-0.5 size-[18px] shrink-0 fill-primary-ink text-primary-soft" />
                <div>
                  <div className="text-[15px] text-ink">You cannot publish your campaign yet.</div>
                  <div className="text-sm text-body">Choose a plan to go live. <button type="button" onClick={() => nav('/app/settings?tab=billing')} className="link">Choose a plan</button></div>
                </div>
              </div>
            )}
            <ReviewSection title="Basics" onEdit={() => scrollTo('basics')} rows={[['Campaign name', form.name], ['Campaign type', form.type], ['Campaign details', stripHtml(form.details).slice(0, 140)]]} />
            <ReviewSection title="Creators requirements" onEdit={() => scrollTo('requirements')} rows={[
              ['Categories', c.categories.join(', ') || 'Any'], ['Creators needed', String(form.creatorsNeeded)],
              ['Age', c.ageRestriction === 'none' ? 'No restriction' : c.ageRestriction], ['In person', c.mustVisit ? 'Yes' : 'No (remote UGC)'],
            ]} />
            {c.instagram.enabled && <ReviewSection title="Instagram offer" onEdit={() => scrollTo('offer')} rows={[['What you offer?', c.instagram.description], ['Offer', c.instagram.tiers.map(tierSummary).join('\n')]]} />}
            {c.tiktok.enabled && <ReviewSection title="TikTok offer" onEdit={() => scrollTo('offer')} rows={[['What you offer?', c.tiktok.description], ['Offer', c.tiktok.tiers.map(tierSummary).join('\n')]]} />}
            <ReviewSection title="Deliverables" onEdit={() => scrollTo('deliverables')} rows={[['Content', deliverablesSummary(c.deliverables)], ['Tag', c.handles.join(', ')]]} />
            <ReviewSection title="Scheduling" onEdit={() => scrollTo('scheduling')} rows={[
              ['Dates', scheduleSummary(form)], ['Notice', `${c.noticeDays} days ahead`],
              ['Days', c.availableDays.length ? c.availableDays.map((d) => DAY_NAMES[d]).join(', ') : 'Any day'],
              ['Limit', c.bookingLimit.enabled ? `${c.bookingLimit.count} per ${c.bookingLimit.period}` : 'No limit'],
            ]} />
            <ReviewSection title="Approval" onEdit={() => scrollTo('approval')} rows={[['Type', { manual: 'Manual', smart: 'Smart', auto: 'Approve all' }[c.approval]]]} />
          </div>
        </Card>
      </fieldset>

      <div className="mt-10 flex flex-wrap items-center justify-between gap-3">
        <Button variant="secondary" size="lg" className="!text-base" onClick={() => setPreview(true)}><Eye className="size-[18px]" />Preview campaign</Button>
        {!readOnly && (
          <div className="flex gap-3">
            {isDraft && <Button variant="secondary" size="lg" className="!text-base" loading={busy === 'draft'} onClick={() => void save(false)}>Save as draft</Button>}
            <Button size="lg" className="!text-base" loading={busy === 'publish'} onClick={() => void save(true)}>{isDraft ? 'Publish campaign' : 'Save changes'}</Button>
          </div>
        )}
      </div>

      <CampaignPreview form={form} open={preview} onClose={() => setPreview(false)} locations={locations} />

      <Modal open={confirmClose} onClose={() => setConfirmClose(false)} width={460}>
        <ModalHeader title="Close campaign" onClose={() => setConfirmClose(false)} />
        <div className="p-5">
          <p className="text-[15px] text-body">Creators won't be able to apply anymore. Accepted visits stay as they are.</p>
          <div className="mt-6 grid grid-cols-2 gap-3">
            <Button variant="secondary" size="lg" onClick={() => setConfirmClose(false)}>Keep open</Button>
            <Button size="lg" onClick={() => { setConfirmClose(false); void action('close') }}>Close campaign</Button>
          </div>
        </div>
      </Modal>
    </div>
  )
}
