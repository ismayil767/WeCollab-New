import { useEffect, useRef, useState } from 'react'
import { useSearchParams } from 'react-router-dom'
import { useQuery, useQueryClient } from '@tanstack/react-query'
import L from 'leaflet'
import 'leaflet/dist/leaflet.css'
import { Image as ImageIcon, Info, MapPin, Plus, Trash2, X } from 'lucide-react'
import { api, errorMessage, upload, type Business, type Location, type OpeningHour } from '@/lib/api'
import { fmt } from '@/lib/format'
import {
  Badge, Button, Card, CardFooter, CardHeader, Drawer, Field, Input, Label, ListRow, Modal, ModalHeader, OptionCard, PageLoader, PageTabs, Select, Textarea, cx, useToast,
} from '@/components/ui'
import { CATEGORIES } from '@/auth/Onboarding'
import { PageHeader } from './Layout'

type Tab = 'about' | 'social' | 'locations'

function useBusiness() {
  return useQuery({ queryKey: ['business'], queryFn: async () => (await api.get<Business>('/business')).data })
}

function useSaveBusiness() {
  const qc = useQueryClient()
  const toast = useToast()
  return async (patch: Partial<Business>, msg = 'Changes saved') => {
    try {
      const { data } = await api.put<Business>('/business', patch)
      qc.setQueryData(['business'], data)
      void qc.invalidateQueries({ queryKey: ['setup'] })
      toast(msg)
      return true
    } catch (e) { toast(errorMessage(e), 'error'); return false }
  }
}

function UploadTile({ value, onChange, label, wide }: { value?: string; onChange: (v: string) => void; label: string; wide?: boolean }) {
  const ref = useRef<HTMLInputElement>(null)
  const [busy, setBusy] = useState(false)
  const toast = useToast()
  const pick = async (f?: File) => {
    if (!f) return
    setBusy(true)
    try { onChange(await upload(f)) } catch (e) { toast(errorMessage(e, 'Upload failed'), 'error') } finally { setBusy(false) }
  }
  return (
    <div className={cx('relative h-[120px] overflow-hidden rounded-lg', wide ? 'w-[260px]' : 'w-[175px]')}>
      {value ? (
        <>
          <img src={value} alt="" className="size-full object-cover" />
          <button type="button" onClick={() => onChange('')} aria-label={`Remove ${label}`} className="absolute right-2 top-2 flex size-7 items-center justify-center rounded-full bg-white/90"><X className="size-4" /></button>
        </>
      ) : (
        <button type="button" disabled={busy} onClick={() => ref.current?.click()} className="flex size-full flex-col items-center justify-center gap-1.5 rounded-lg border border-dashed border-ink-3/50 text-[13px] text-accent hover:bg-accent-soft/40">
          <ImageIcon className="size-[18px]" strokeWidth={1.5} />{busy ? 'Uploading…' : `Choose ${label}`}
        </button>
      )}
      <input ref={ref} type="file" accept="image/*" hidden onChange={(e) => { void pick(e.target.files?.[0]); e.target.value = '' }} />
    </div>
  )
}

function About({ b }: { b: Business }) {
  const save = useSaveBusiness()
  const init = { name: b.name, about: b.about ?? '', category: b.category ?? '', logoUrl: b.logoUrl ?? '', coverUrl: b.coverUrl ?? '' }
  const [f, setF] = useState(init)
  const [busy, setBusy] = useState(false)
  const [err, setErr] = useState('')
  const dirty = JSON.stringify(f) !== JSON.stringify(init)
  return (
    <Card>
      <CardHeader title="Add your company info" />
      <div className="space-y-6 p-6">
        <Field label="Company name" error={err}><Input value={f.name} onChange={(e) => setF({ ...f, name: e.target.value })} invalid={!!err} /></Field>
        <Field label="Description"><Textarea value={f.about} maxLength={600} onChange={(e) => setF({ ...f, about: e.target.value })} placeholder="Tell creators what makes your place special" /></Field>
        <Field label="Business category">
          <Select value={f.category} onChange={(e) => setF({ ...f, category: e.target.value })} placeholder="Select one category">
            {CATEGORIES.map((c) => <option key={c}>{c}</option>)}
          </Select>
        </Field>
        <Field label="Logo and cover image" hint="Upload the logo and the cover image to showcase your campaign">
          <div className="flex flex-wrap gap-3.5">
            <UploadTile label="logo" value={f.logoUrl} onChange={(v) => setF({ ...f, logoUrl: v })} />
            <UploadTile label="cover" value={f.coverUrl} onChange={(v) => setF({ ...f, coverUrl: v })} />
          </div>
        </Field>
      </div>
      <CardFooter>
        <span className="text-[13px] text-muted">Last saved: {fmt.ago(b.updatedAt)}</span>
        <div className="flex gap-3">
          <Button variant="secondary" disabled={!dirty} onClick={() => setF(init)}>Discard</Button>
          <Button disabled={!dirty} loading={busy} onClick={async () => {
            if (!f.name.trim()) { setErr('Company name is required'); return }
            setErr(''); setBusy(true); await save(f); setBusy(false)
          }}>Save changes</Button>
        </div>
      </CardFooter>
    </Card>
  )
}

function InstagramIcon() {
  return (
    <svg viewBox="0 0 24 24" className="size-5" aria-hidden>
      <defs><linearGradient id="ig" x1="0" y1="1" x2="1" y2="0"><stop offset="0" stopColor="#FEC053" /><stop offset=".5" stopColor="#F2203E" /><stop offset="1" stopColor="#5258CF" /></linearGradient></defs>
      <rect x="3" y="3" width="18" height="18" rx="5" fill="none" stroke="url(#ig)" strokeWidth="2" />
      <circle cx="12" cy="12" r="4" fill="none" stroke="url(#ig)" strokeWidth="2" /><circle cx="17.2" cy="6.8" r="1.2" fill="url(#ig)" />
    </svg>
  )
}
function TikTokIcon() {
  return (
    <svg viewBox="0 0 24 24" className="size-5" aria-hidden><rect width="24" height="24" rx="5" fill="#000" />
      <path d="M15.5 5c.3 1.6 1.3 2.7 2.9 2.9v2.2a5 5 0 0 1-2.9-.9v4.6a4.2 4.2 0 1 1-4.2-4.2h.4v2.3a1.9 1.9 0 1 0 1.4 1.8V5z" fill="#fff" />
      <path d="M15.5 5c.3 1.6 1.3 2.7 2.9 2.9" stroke="#25F4EE" strokeWidth=".6" fill="none" />
    </svg>
  )
}

function Social({ b }: { b: Business }) {
  const save = useSaveBusiness()
  const init = { website: b.website ?? '', googleMapsUrl: b.googleMapsUrl ?? '' }
  const [f, setF] = useState(init)
  const [busy, setBusy] = useState(false)
  const [connect, setConnect] = useState<null | 'instagram' | 'tikTok'>(null)
  const [handle, setHandle] = useState('')
  const dirty = JSON.stringify(f) !== JSON.stringify(init)
  const row = (key: 'instagram' | 'tikTok', name: string, icon: React.ReactNode) => {
    const v = b[key]
    return (
      <ListRow
        icon={<span className="flex size-10 items-center justify-center rounded-lg border border-line bg-white">{icon}</span>}
        className="[&>div:first-child]:bg-transparent"
        title={<>{name}{v && <Badge tone="success" className="!font-normal">Connected</Badge>}</>}
        subtitle={v ? `@${v}` : 'Not connected'}
        right={v
          ? <button onClick={() => void save({ [key]: '' }, `${name} disconnected`)} className="link text-sm">Disconnect</button>
          : <Button variant="secondary" size="sm" onClick={() => { setHandle(''); setConnect(key) }}>Connect</Button>}
      />
    )
  }
  return (
    <Card>
      <CardHeader title="Connect your social profiles" />
      <div className="space-y-4 p-6">
        {row('instagram', 'Instagram', <InstagramIcon />)}
        {row('tikTok', 'TikTok', <TikTokIcon />)}
        <Field label="Website" className="pt-2"><Input value={f.website} onChange={(e) => setF({ ...f, website: e.target.value })} placeholder="www.business.az" /></Field>
        <Field label="Google Maps"><Input value={f.googleMapsUrl} onChange={(e) => setF({ ...f, googleMapsUrl: e.target.value })} placeholder="maps.app.goo.gl/yourplace" /></Field>
      </div>
      <CardFooter>
        <span className="text-[13px] text-muted">Last saved: {fmt.ago(b.updatedAt)}</span>
        <div className="flex gap-3">
          <Button variant="secondary" disabled={!dirty} onClick={() => setF(init)}>Discard</Button>
          <Button disabled={!dirty} loading={busy} onClick={async () => { setBusy(true); await save(f); setBusy(false) }}>Save changes</Button>
        </div>
      </CardFooter>
      <Modal open={!!connect} onClose={() => setConnect(null)} width={420}>
        <ModalHeader title={`Connect ${connect === 'instagram' ? 'Instagram' : 'TikTok'}`} onClose={() => setConnect(null)} />
        <form className="space-y-4 p-5" onSubmit={async (e) => {
          e.preventDefault()
          const h = handle.trim().replace(/^@/, '')
          if (!h) return
          if (await save({ [connect!]: h }, `${connect === 'instagram' ? 'Instagram' : 'TikTok'} connected`)) setConnect(null)
        }}>
          <p className="text-sm text-muted">Enter your business account handle. Creators will tag this account in their content.</p>
          <Input autoFocus value={handle} onChange={(e) => setHandle(e.target.value)} placeholder="yourvenue" left={<span className="text-sm">@</span>} />
          <Button block>Connect</Button>
        </form>
      </Modal>
    </Card>
  )
}

const DAY_LIST = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday']
const TIMES = Array.from({ length: 48 }, (_, i) => `${String(Math.floor(i / 2)).padStart(2, '0')}:${i % 2 ? '30' : '00'}`)
const BAKU: [number, number] = [40.3777, 49.8399]

function MapPicker({ lat, lng, onChange }: { lat?: number; lng?: number; onChange: (lat: number, lng: number) => void }) {
  const el = useRef<HTMLDivElement>(null)
  const map = useRef<L.Map | null>(null)
  const marker = useRef<L.Marker | null>(null)
  const cb = useRef(onChange)
  cb.current = onChange
  useEffect(() => {
    if (!el.current || map.current) return
    const pos: [number, number] = [lat ?? BAKU[0], lng ?? BAKU[1]]
    map.current = L.map(el.current, { zoomControl: false, attributionControl: false }).setView(pos, 15)
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', { maxZoom: 19 }).addTo(map.current)
    const icon = L.divIcon({ className: '', iconSize: [30, 42], iconAnchor: [15, 42], html: '<svg width="30" height="42" viewBox="0 0 30 42"><path d="M15 0C7 0 1 6 1 14c0 10 14 28 14 28s14-18 14-28C29 6 23 0 15 0z" fill="#3F8F6B"/><circle cx="15" cy="14" r="6" fill="#fff"/></svg>' })
    marker.current = L.marker(pos, { draggable: true, icon }).addTo(map.current)
    marker.current.on('dragend', () => { const p = marker.current!.getLatLng(); cb.current(p.lat, p.lng) })
    map.current.on('click', (e: L.LeafletMouseEvent) => { marker.current!.setLatLng(e.latlng); cb.current(e.latlng.lat, e.latlng.lng) })
    setTimeout(() => map.current?.invalidateSize(), 250)
    return () => { map.current?.remove(); map.current = null }
  }, []) // eslint-disable-line react-hooks/exhaustive-deps
  useEffect(() => {
    if (lat != null && lng != null && marker.current) {
      const cur = marker.current.getLatLng()
      if (Math.abs(cur.lat - lat) > 1e-6 || Math.abs(cur.lng - lng) > 1e-6) { marker.current.setLatLng([lat, lng]); map.current?.setView([lat, lng]) }
    }
  }, [lat, lng])
  return <div ref={el} className="h-[160px] w-full overflow-hidden rounded-lg border border-line" />
}

type HourRow = OpeningHour & { key: number }
let rowKey = 0

function HoursEditor({ rows, onChange, excluded }: { rows: HourRow[]; onChange: (r: HourRow[]) => void; excluded?: boolean }) {
  const set = (k: number, p: Partial<HourRow>) => onChange(rows.map((r) => (r.key === k ? { ...r, ...p } : r)))
  return (
    <div className="space-y-3">
      {rows.map((r) => (
        <div key={r.key} className="flex items-center gap-2.5">
          <select aria-label="Day" value={r.day} onChange={(e) => set(r.key, { day: e.target.value })} className="w-[100px] shrink-0 appearance-none bg-transparent text-[15px] text-ink outline-none">
            {DAY_LIST.map((d) => <option key={d}>{d}</option>)}
          </select>
          <Select aria-label="From" value={r.open} onChange={(e) => set(r.key, { open: e.target.value })} className="w-[90px] [&_select]:h-10 [&_select]:px-2.5">{TIMES.map((t) => <option key={t}>{t}</option>)}</Select>
          <span className="text-sm text-muted">to</span>
          <Select aria-label="To" value={r.close} onChange={(e) => set(r.key, { close: e.target.value })} className="w-[90px] [&_select]:h-10 [&_select]:px-2.5">{TIMES.map((t) => <option key={t}>{t}</option>)}</Select>
          <button type="button" onClick={() => onChange(rows.filter((x) => x.key !== r.key))} aria-label={`Remove ${r.day}`} className="flex size-8 items-center justify-center text-ink-3 hover:text-danger"><X className="size-4" /></button>
        </div>
      ))}
      <button type="button" onClick={() => {
        const used = new Set(rows.map((r) => r.day))
        onChange([...rows, { key: ++rowKey, day: DAY_LIST.find((d) => !used.has(d)) ?? 'Monday', open: '09:00', close: excluded ? '12:00' : '23:00', excluded }])
      }} className="flex items-center gap-1.5 text-[15px] text-accent hover:underline"><Plus className="size-4" />Add hours</button>
    </div>
  )
}

function LocationDrawer({ loc, open, onClose, count }: { loc: Location | null; open: boolean; onClose: () => void; count: number }) {
  const qc = useQueryClient()
  const toast = useToast()
  const all: OpeningHour[] = loc?.openingHours ?? DAY_LIST.map((d) => ({ day: d, open: '09:00', close: '23:00' }))
  const [f, setF] = useState(() => ({
    name: loc?.name ?? '', email: loc?.email ?? '', address: loc?.address ?? '', city: loc?.city ?? 'Baku', postcode: loc?.postcode ?? '',
    lat: loc?.lat, lng: loc?.lng, isPrimary: loc?.isPrimary ?? count === 0,
  }))
  const [hours, setHours] = useState<HourRow[]>(() => all.filter((h) => !h.excluded && !h.closed).map((h) => ({ ...h, key: ++rowKey })))
  const [excl, setExcl] = useState<HourRow[]>(() => all.filter((h) => h.excluded).map((h) => ({ ...h, key: ++rowKey })))
  const [errors, setErrors] = useState<Record<string, string>>({})
  const [busy, setBusy] = useState(false)
  const [confirmDelete, setConfirmDelete] = useState(false)

  const geocode = async () => {
    if (!f.address.trim()) return
    try {
      const q = encodeURIComponent(`${f.address}, ${f.city}, Azerbaijan`)
      const res = await fetch(`https://nominatim.openstreetmap.org/search?format=json&limit=1&q=${q}`)
      const [hit] = await res.json()
      if (hit) setF((x) => ({ ...x, lat: Number(hit.lat), lng: Number(hit.lon) }))
    } catch { /* geocoding is best-effort */ }
  }

  const submit = async () => {
    const e: Record<string, string> = {}
    if (!f.name.trim()) e.name = 'Location name is required'
    if (f.email && !/^\S+@\S+\.\S+$/.test(f.email)) e.email = 'Enter a valid email'
    for (const h of [...hours, ...excl]) if (h.open >= h.close) e.hours = `Closing time must be after opening time (${h.day})`
    setErrors(e)
    if (Object.keys(e).length) return
    setBusy(true)
    try {
      const body = { ...f, openingHours: [...hours, ...excl].map(({ key: _k, ...h }) => h) }
      if (loc) await api.put(`/locations/${loc.id}`, body)
      else await api.post('/locations', body)
      toast(loc ? 'Location updated' : 'Location added')
      void qc.invalidateQueries({ queryKey: ['locations'] })
      void qc.invalidateQueries({ queryKey: ['business'] })
      void qc.invalidateQueries({ queryKey: ['setup'] })
      onClose()
    } catch (err) { toast(errorMessage(err), 'error') } finally { setBusy(false) }
  }
  const remove = async () => {
    try {
      await api.delete(`/locations/${loc!.id}`)
      toast('Location deleted')
      void qc.invalidateQueries({ queryKey: ['locations'] })
      onClose()
    } catch (err) { toast(errorMessage(err), 'error') }
  }

  return (
    <Drawer open={open} onClose={onClose} title={loc ? 'Edit location' : 'Add location'} width={520}
      footer={
        <div className="flex items-center justify-between">
          {loc ? <button onClick={() => setConfirmDelete(true)} className="flex items-center gap-2 text-[15px] text-danger hover:underline"><Trash2 className="size-4" />Delete location</button> : <span />}
          <div className="flex gap-3">
            <Button variant="secondary" size="lg" className="!text-base" onClick={onClose}>Cancel</Button>
            <Button size="lg" className="!text-base" loading={busy} onClick={() => void submit()}>{loc ? 'Save location' : 'Add location'}</Button>
          </div>
        </div>
      }>
      <div className="space-y-5">
        <Field label="Location name" required error={errors.name}><Input value={f.name} onChange={(e) => setF({ ...f, name: e.target.value })} placeholder="CupCup Nizami" invalid={!!errors.name} /></Field>
        <Field label="Email" error={errors.email}><Input type="email" value={f.email} onChange={(e) => setF({ ...f, email: e.target.value })} placeholder="nizami@cupcup.az" /></Field>
        <div className="grid grid-cols-[1.9fr_1fr_1fr] gap-3">
          <Field label="Address"><Input value={f.address} onChange={(e) => setF({ ...f, address: e.target.value })} onBlur={() => void geocode()} placeholder="28 Nizami Street" /></Field>
          <Field label="City"><Input value={f.city} onChange={(e) => setF({ ...f, city: e.target.value })} onBlur={() => void geocode()} /></Field>
          <Field label="Postcode"><Input value={f.postcode} onChange={(e) => setF({ ...f, postcode: e.target.value })} placeholder="AZ1001" /></Field>
        </div>
        <div>
          <MapPicker lat={f.lat} lng={f.lng} onChange={(lat, lng) => setF((x) => ({ ...x, lat, lng }))} />
          <p className="mt-2 flex items-center gap-1.5 text-[13px] text-muted"><Info className="size-3.5" />Click and drag to move the pin to the correct location.</p>
        </div>
        <div>
          <Label>Location type</Label>
          <div className="grid grid-cols-2 gap-3">
            <OptionCard selected={f.isPrimary} onClick={() => setF({ ...f, isPrimary: true })} title="Headquarter" subtitle="Your main location" />
            <OptionCard selected={!f.isPrimary} onClick={() => setF({ ...f, isPrimary: false })} title="Branch" subtitle="Another location" disabled={!loc && count === 0} />
          </div>
        </div>
        <div>
          <Label hint="Creators can only propose visits when you're open">Opening hours</Label>
          <HoursEditor rows={hours} onChange={setHours} />
        </div>
        <div className="border-t border-line pt-5">
          <Label hint="Block off certain hours to prevent creators applying">Excluded hours</Label>
          <HoursEditor rows={excl} onChange={setExcl} excluded />
        </div>
        {errors.hours && <p className="text-sm text-danger">{errors.hours}</p>}
      </div>
      <Modal open={confirmDelete} onClose={() => setConfirmDelete(false)} width={420}>
        <ModalHeader title="Delete location" onClose={() => setConfirmDelete(false)} />
        <div className="p-5">
          <p className="text-[15px] text-body">Delete <b className="font-medium text-ink">{loc?.name}</b>? Campaigns using it will fall back to your headquarter.</p>
          <div className="mt-6 grid grid-cols-2 gap-3">
            <Button variant="secondary" onClick={() => setConfirmDelete(false)}>Cancel</Button>
            <Button variant="danger" onClick={() => { setConfirmDelete(false); void remove() }}>Delete</Button>
          </div>
        </div>
      </Modal>
    </Drawer>
  )
}

function Locations({ b }: { b: Business }) {
  const { data, isLoading } = useQuery({ queryKey: ['locations'], queryFn: async () => (await api.get<Location[]>('/locations')).data })
  const [edit, setEdit] = useState<Location | null | 'new'>(null)
  return (
    <Card>
      <CardHeader title="Your locations" />
      <div className="space-y-4 p-6">
        {isLoading ? <PageLoader /> : !data?.length ? (
          <p className="py-6 text-center text-sm text-muted">Add your first location so creators know where to visit.</p>
        ) : data.map((l) => (
          <ListRow key={l.id} icon={<MapPin className="size-5" strokeWidth={1.5} />}
            title={<>{l.name}{l.isPrimary && <Badge tone="success" className="!font-normal">Headquarter</Badge>}</>}
            subtitle={[l.address, l.city].filter(Boolean).join(', ')}
            right={<button onClick={() => setEdit(l)} className="link text-sm">Edit</button>} />
        ))}
      </div>
      <CardFooter>
        <span className="text-[13px] text-muted">Updated: {fmt.ago(b.updatedAt)}</span>
        <Button onClick={() => setEdit('new')}>Add location</Button>
      </CardFooter>
      {edit && <LocationDrawer key={edit === 'new' ? 'new' : edit.id} loc={edit === 'new' ? null : edit} open onClose={() => setEdit(null)} count={data?.length ?? 0} />}
    </Card>
  )
}

export default function Profile() {
  const [params, setParams] = useSearchParams()
  const tab = (params.get('tab') as Tab) || 'about'
  const { data: b, isLoading } = useBusiness()
  return (
    <div className="mx-auto max-w-[1100px]">
      <PageHeader title="Profile" sub="This is what creators see when they view your business." />
      <div className="mb-8">
        <PageTabs value={tab} onChange={(v) => setParams({ tab: v }, { replace: true })} items={[{ value: 'about', label: 'About' }, { value: 'social', label: 'Social media' }, { value: 'locations', label: 'Locations' }]} />
      </div>
      {isLoading || !b ? <PageLoader /> : (
        <>
          {tab === 'about' && <About key={b.updatedAt} b={b} />}
          {tab === 'social' && <Social key={b.updatedAt} b={b} />}
          {tab === 'locations' && <Locations b={b} />}
        </>
      )}
    </div>
  )
}
