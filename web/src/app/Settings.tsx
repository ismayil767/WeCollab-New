import { useEffect, useRef, useState, type ReactNode } from 'react'
import { useNavigate, useSearchParams } from 'react-router-dom'
import { useQuery, useQueryClient } from '@tanstack/react-query'
import { Calendar, Check, CreditCard, FileText, Lock, Mail, PlaySquare, SearchX, Tag, Trash2 } from 'lucide-react'
import { api, errorMessage, upload, type Provider, type Subscription } from '@/lib/api'
import { useAuth } from '@/lib/auth'
import { fmt } from '@/lib/format'
import {
  Avatar, Badge, Button, Card, CardFooter, CardHeader, Field, Input, ListRow, Modal, ModalHeader, PageLoader, PageTabs, PasswordInput, PhoneInput, Select, Toggle, cx, useToast,
} from '@/components/ui'
import { PROVIDERS } from '@/auth/AuthLayout'
import { PageHeader } from './Layout'

type Tab = 'account' | 'notifications' | 'billing'

// ---------------- Account ----------------
function Details() {
  const { user, setUser } = useAuth()
  const toast = useToast()
  const init = { firstName: user!.firstName, lastName: user!.lastName, phone: user!.phone ?? '+994 ', avatarUrl: user!.avatarUrl ?? '' }
  const [f, setF] = useState(init)
  const [busy, setBusy] = useState(false)
  const fileRef = useRef<HTMLInputElement>(null)
  const dirty = JSON.stringify(f) !== JSON.stringify(init)
  const pick = async (file?: File) => {
    if (!file) return
    if (!/image\/(png|jpe?g)/.test(file.type)) { toast('Use a JPG or PNG image', 'error'); return }
    try { setF({ ...f, avatarUrl: await upload(file) }) } catch (e) { toast(errorMessage(e), 'error') }
  }
  const save = async () => {
    if (!f.firstName.trim() || !f.lastName.trim()) { toast('First and last name are required', 'error'); return }
    setBusy(true)
    try { const { data } = await api.put('/account', f); setUser(data); toast('Changes saved') } catch (e) { toast(errorMessage(e), 'error') } finally { setBusy(false) }
  }
  return (
    <Card key={user!.updatedAt}>
      <CardHeader title="Your details" />
      <div className="space-y-6 p-6">
        <div>
          <div className="mb-3 text-[13px] font-medium text-ink">Profile picture</div>
          <div className="flex items-center gap-4">
            <Avatar src={f.avatarUrl || undefined} name={`${f.firstName} ${f.lastName}`} size={72} />
            <div>
              <div className="flex gap-2">
                <Button variant="secondary" size="sm" onClick={() => fileRef.current?.click()}>Upload image</Button>
                {f.avatarUrl && <Button variant="ghost" size="sm" onClick={() => setF({ ...f, avatarUrl: '' })}>Remove</Button>}
              </div>
              <p className="mt-2 text-xs text-muted">Square 1:1 | JPG or PNG</p>
            </div>
            <input ref={fileRef} type="file" accept="image/png,image/jpeg" hidden onChange={(e) => { void pick(e.target.files?.[0]); e.target.value = '' }} />
          </div>
        </div>
        <div className="grid gap-5 sm:grid-cols-2">
          <Field label="First name"><Input value={f.firstName} onChange={(e) => setF({ ...f, firstName: e.target.value })} /></Field>
          <Field label="Last name"><Input value={f.lastName} onChange={(e) => setF({ ...f, lastName: e.target.value })} /></Field>
        </div>
        <Field label="Phone number"><PhoneInput value={f.phone} onChange={(v) => setF({ ...f, phone: v })} /></Field>
      </div>
      <CardFooter>
        <span className="text-[13px] text-muted">Last saved: {fmt.ago(user!.updatedAt)}</span>
        <div className="flex gap-3">
          <Button variant="secondary" disabled={!dirty} onClick={() => setF(init)}>Discard</Button>
          <Button disabled={!dirty} loading={busy} onClick={() => void save()}>Save changes</Button>
        </div>
      </CardFooter>
    </Card>
  )
}

function Expandable({ row, open, children }: { row: ReactNode; open: boolean; children: ReactNode }) {
  return (
    <div className="rounded-lg border border-line">
      <div className="[&>div]:rounded-none [&>div]:border-0">{row}</div>
      {open && <div className="anim-fade border-t border-line px-4 py-5 mx-4 !px-0">{children}</div>}
    </div>
  )
}

function Security() {
  const { user, setUser } = useAuth()
  const toast = useToast()
  const nav = useNavigate()
  const [open, setOpen] = useState<null | 'email' | 'password'>(null)
  const [email, setEmail] = useState('')
  const [pw, setPw] = useState({ current: '', next: '' })
  const [busy, setBusy] = useState(false)
  const u = user!

  const changeEmail = async () => {
    setBusy(true)
    try {
      const { data } = await api.post('/account/email', { email, password: pw.current })
      setUser(data); toast('Check your inbox to verify the new email'); nav('/signup/verify')
    } catch (e) { toast(errorMessage(e), 'error') } finally { setBusy(false) }
  }
  const changePw = async () => {
    if (pw.next.length < 8) { toast('Use at least 8 characters', 'error'); return }
    setBusy(true)
    try {
      const { data } = await api.post('/account/password', { currentPassword: pw.current, newPassword: pw.next })
      setUser(data); setOpen(null); setPw({ current: '', next: '' }); toast('Password updated')
    } catch (e) { toast(errorMessage(e), 'error') } finally { setBusy(false) }
  }
  const [linking, setLinking] = useState<Provider | null>(null)
  const connect = async (p: Provider) => {
    setLinking(p)
    try { const { data } = await api.post<{ url: string }>(`/auth/oauth/${p}/link`); window.location.href = data.url } catch (e) { toast(errorMessage(e), 'error'); setLinking(null) }
  }
  const disconnect = async (p: Provider, label: string) => {
    try { const { data } = await api.delete(`/account/logins/${p}`); setUser(data); toast(`${label} disconnected`) } catch (e) { toast(errorMessage(e), 'error') }
  }
  const firstLogin = PROVIDERS.find((p) => u.logins.some((l) => l.provider === p.id))

  return (
    <Card>
      <CardHeader title="Log in and security" />
      <div className="space-y-4 p-6">
        <Expandable open={open === 'email'} row={
          <ListRow icon={<Mail className="size-[18px]" strokeWidth={1.5} />}
            title={<>Email{u.emailVerified ? <Badge tone="success" className="!font-normal">Verified</Badge> : <Badge tone="warning" className="!font-normal">Not verified</Badge>}</>}
            subtitle={`${u.email} · used to log in`}
            right={<button onClick={() => { setOpen(open === 'email' ? null : 'email'); setEmail(''); setPw({ current: '', next: '' }) }} className="link text-sm">Change email</button>} />
        }>
          <div className="space-y-5">
            <Field label="New email"><Input type="email" value={email} onChange={(e) => setEmail(e.target.value)} placeholder="you@company.az" /></Field>
            {u.hasPassword && (
              <Field label="Current password" hint="We'll send a code to the new address to confirm it.">
                <PasswordInput value={pw.current} onChange={(e) => setPw({ ...pw, current: e.target.value })} placeholder="••••••••••" />
              </Field>
            )}
            <div className="flex justify-end gap-3">
              <Button variant="secondary" onClick={() => setOpen(null)}>Cancel</Button>
              <Button loading={busy} disabled={!/^\S+@\S+\.\S+$/.test(email)} onClick={() => void changeEmail()}>Send verification link</Button>
            </div>
          </div>
        </Expandable>

        <Expandable open={open === 'password'} row={
          <ListRow icon={<Lock className="size-[18px]" strokeWidth={1.5} />}
            title={<>Password{!u.hasPassword && <Badge tone="warning" className="!font-normal">Not set up</Badge>}</>}
            subtitle={u.hasPassword ? `Last changed ${fmt.ago(u.updatedAt)}` : `You sign in with ${firstLogin?.name ?? 'a connected account'}`}
            right={<button onClick={() => { setOpen(open === 'password' ? null : 'password'); setPw({ current: '', next: '' }) }} className="link text-sm">{u.hasPassword ? 'Change password' : 'Set password'}</button>} />
        }>
          <div className="space-y-5">
            {u.hasPassword && (
              <Field label="Current password" right={<button onClick={() => nav('/forgot-password')} className="text-[13px] text-muted hover:text-ink">Forgot the password?</button>}>
                <PasswordInput value={pw.current} onChange={(e) => setPw({ ...pw, current: e.target.value })} placeholder="••••••••••" autoComplete="current-password" />
              </Field>
            )}
            <Field label="New password" hint="At least 8 characters"><PasswordInput value={pw.next} onChange={(e) => setPw({ ...pw, next: e.target.value })} placeholder="••••••••••" autoComplete="new-password" /></Field>
            <div className="flex justify-end gap-3">
              <Button variant="secondary" onClick={() => setOpen(null)}>Cancel</Button>
              <Button loading={busy} onClick={() => void changePw()}>Update password</Button>
            </div>
          </div>
        </Expandable>

        {PROVIDERS.map((p) => {
          const login = u.logins.find((l) => l.provider === p.id)
          return (
            <ListRow key={p.id} icon={<span className="flex size-10 items-center justify-center rounded-lg border border-line bg-white text-ink">{p.icon}</span>} className="[&>div:first-child]:bg-transparent"
              title={<>{p.name}{login && <Badge tone="success" className="!font-normal">Connected</Badge>}</>}
              subtitle={login ? `${login.username ? `@${login.username}` : login.email ?? 'Connected'} · used to log in` : `Log in with your ${p.name} account`}
              right={login
                ? <button onClick={() => void disconnect(p.id, p.name)} className="link text-sm">Disconnect</button>
                : <Button variant="secondary" size="sm" loading={linking === p.id} onClick={() => void connect(p.id)}>Connect</Button>} />
          )
        })}
      </div>
    </Card>
  )
}

function Preferences() {
  const { user, setUser } = useAuth()
  const toast = useToast()
  return (
    <Card>
      <CardHeader title="Preferences" />
      <div className="p-6">
        <ListRow icon={<Lock className="size-[18px]" strokeWidth={1.5} />} title="Receive offers from creators" subtitle="Creators can pitch you directly, outside your deals"
          right={<Toggle tone="accent" label="Receive offers from creators" checked={user!.receiveCreatorOffers} onChange={async (v) => {
            try { const { data } = await api.put('/account', { receiveCreatorOffers: v }); setUser(data); toast(v ? 'Creators can pitch you' : 'Creator pitches turned off') } catch (e) { toast(errorMessage(e), 'error') }
          }} />} />
      </div>
    </Card>
  )
}

function DangerZone() {
  const { logout } = useAuth()
  const toast = useToast()
  const nav = useNavigate()
  const [open, setOpen] = useState(false)
  const [confirm, setConfirm] = useState('')
  const [busy, setBusy] = useState(false)
  return (
    <Card>
      <CardHeader title="Danger zone" />
      <div className="p-6">
        <ListRow tone="danger" icon={<Trash2 className="size-[18px]" strokeWidth={1.5} />} title="Delete account" subtitle="Remove the account and all its data"
          right={<button onClick={() => setOpen(true)} className="text-sm text-danger underline underline-offset-[3px]">Delete</button>} />
      </div>
      <Modal open={open} onClose={() => setOpen(false)} width={460}>
        <ModalHeader title="Delete account" onClose={() => setOpen(false)} />
        <div className="space-y-4 p-5">
          <p className="text-[15px] text-body">This permanently deletes your business, campaigns, bookings and content. This can't be undone.</p>
          <Field label={<>Type <b className="font-medium">DELETE</b> to confirm</>}><Input value={confirm} onChange={(e) => setConfirm(e.target.value)} /></Field>
          <div className="grid grid-cols-2 gap-3 pt-2">
            <Button variant="secondary" onClick={() => setOpen(false)}>Cancel</Button>
            <Button variant="danger" disabled={confirm !== 'DELETE'} loading={busy} onClick={async () => {
              setBusy(true)
              try { await api.delete('/account', { data: { confirm } }); logout(); nav('/') } catch (e) { toast(errorMessage(e), 'error'); setBusy(false) }
            }}>Delete account</Button>
          </div>
        </div>
      </Modal>
    </Card>
  )
}

// ---------------- Notifications ----------------
const NOTIFS = [
  { key: 'newApplications', t: 'New applications', d: 'A creator applied to one of your deals.' },
  { key: 'newOffers', t: 'New offers', d: 'A creator reached out to you directly with their own pitch.' },
  { key: 'newMessages', t: 'New messages', d: 'Someone sent you a message in chat.' },
  { key: 'dealReminders', t: 'Deal reminders', d: 'When a deal is about to close with no applications.' },
  { key: 'productUpdates', t: 'Product updates and tips', d: 'New features and advice on getting more applications.' },
]

function Notifications({ goAccount }: { goAccount: () => void }) {
  const { user } = useAuth()
  const toast = useToast()
  const qc = useQueryClient()
  const { data, isLoading } = useQuery({ queryKey: ['notif-prefs'], queryFn: async () => (await api.get<{ preferences: Record<string, boolean>; updatedAt: string }>('/notifications')).data })
  const [draft, setDraft] = useState<Record<string, boolean> | null>(null)
  const [busy, setBusy] = useState(false)
  if (isLoading || !data) return <PageLoader />
  const prefs = draft ?? data.preferences
  const dirty = draft && JSON.stringify(draft) !== JSON.stringify(data.preferences)
  return (
    <div className="space-y-10">
      <Card>
        <CardHeader title="Email preference" />
        <div className="flex items-center justify-between px-6 py-5 text-[15px]">
          <span className="text-body">Email sent to <span className="text-ink">{user!.email}</span></span>
          <button onClick={goAccount} className="link text-sm">Change email</button>
        </div>
      </Card>
      <Card>
        <CardHeader title="Email notifications" />
        <div className="px-6 py-2">
          {NOTIFS.map((n) => (
            <div key={n.key} className="flex items-center justify-between gap-6 border-b border-line py-5 last:border-0">
              <div><div className="text-[15px] text-ink">{n.t}</div><div className="mt-0.5 text-sm text-body">{n.d}</div></div>
              <Toggle label={n.t} checked={!!prefs[n.key]} onChange={(v) => setDraft({ ...prefs, [n.key]: v })} />
            </div>
          ))}
        </div>
        <CardFooter>
          <span className="text-[13px] text-muted">Last saved: {fmt.ago(data.updatedAt)}</span>
          <div className="flex gap-3">
            <Button variant="secondary" disabled={!dirty} onClick={() => setDraft(null)}>Discard</Button>
            <Button disabled={!dirty} loading={busy} onClick={async () => {
              setBusy(true)
              try { const { data: d } = await api.put('/notifications', draft); qc.setQueryData(['notif-prefs'], d); setDraft(null); toast('Changes saved') } catch (e) { toast(errorMessage(e), 'error') } finally { setBusy(false) }
            }}>Save changes</Button>
          </div>
        </CardFooter>
      </Card>
    </div>
  )
}

// ---------------- Billing ----------------
const FEATURES = ['Unlimited collaborations', 'Unlimited deals', 'WhatsApp support', 'Unlimited offers', 'E-mail support']

function useBilling() {
  return useQuery({ queryKey: ['billing'], queryFn: async () => (await api.get<{ subscription: Subscription | null }>('/billing')).data })
}

function useBillingAction() {
  const qc = useQueryClient()
  const toast = useToast()
  return async (fn: () => Promise<{ data: { subscription: Subscription | null } }>, msg?: string) => {
    try {
      const { data } = await fn()
      qc.setQueryData(['billing'], data)
      void qc.invalidateQueries({ queryKey: ['setup'] })
      if (msg) toast(msg)
      return true
    } catch (e) { toast(errorMessage(e), 'error'); return false }
  }
}

function ChoosePlan() {
  const act = useBillingAction()
  const [busy, setBusy] = useState<string | null>(null)
  const plans = [
    { interval: 'month', price: 100, label: 'Monthly', note: 'Billed monthly, cancel anytime' },
    { interval: 'year', price: 80, label: 'Yearly', note: 'Billed yearly (₼960), cancel anytime', save: true },
  ]
  return (
    <Card>
      <CardHeader title="Choose a plan" subtitle="Publish campaigns and get unlimited applications from creators." />
      <div className="grid gap-5 p-6 md:grid-cols-2">
        {plans.map((p) => (
          <div key={p.interval} className="rounded-lg border border-line p-5">
            <div className="flex items-center gap-2 text-sm text-muted">{p.label}{p.save && <Badge tone="success">Save 20%</Badge>}</div>
            <div className="mt-2 text-[32px] tracking-[-0.03em] text-ink">₼{p.price}<span className="text-base text-muted">/mo</span></div>
            <p className="text-sm text-body">{p.note}</p>
            <ul className="mt-5 space-y-2.5">{FEATURES.map((f) => <li key={f} className="flex items-center gap-2.5 text-sm text-ink"><Check className="size-4 text-accent" />{f}</li>)}</ul>
            <Button block className="mt-6" variant={p.save ? 'primary' : 'secondary'} loading={busy === p.interval} onClick={async () => {
              setBusy(p.interval); await act(() => api.post('/billing/subscribe', { interval: p.interval }), 'Your plan is active'); setBusy(null)
            }}>Choose {p.label.toLowerCase()}</Button>
          </div>
        ))}
      </div>
    </Card>
  )
}

function CardForm({ s, onDone }: { s: Subscription; onDone: () => void }) {
  const act = useBillingAction()
  const [f, setF] = useState({ number: '', name: s.billingEmail ?? '', cvc: '', expiry: '' })
  const [busy, setBusy] = useState(false)
  const fmtNum = (v: string) => v.replace(/\D/g, '').slice(0, 19).replace(/(.{4})/g, '$1 ').trim()
  const fmtExp = (v: string) => { const d = v.replace(/\D/g, '').slice(0, 4); return d.length > 2 ? `${d.slice(0, 2)}/${d.slice(2)}` : d }
  return (
    <div className="space-y-5">
      <Field label="Card number"><Input inputMode="numeric" autoComplete="cc-number" value={f.number} onChange={(e) => setF({ ...f, number: fmtNum(e.target.value) })} placeholder="1234 5678 9012 3456" right={<CreditCard className="size-4" />} /></Field>
      <div className="grid gap-4 sm:grid-cols-[2fr_1fr_1fr]">
        <Field label="Card name"><Input autoComplete="cc-name" value={f.name} onChange={(e) => setF({ ...f, name: e.target.value })} /></Field>
        <Field label="CVC"><Input inputMode="numeric" autoComplete="cc-csc" maxLength={4} value={f.cvc} onChange={(e) => setF({ ...f, cvc: e.target.value.replace(/\D/g, '') })} placeholder="123" right={<Lock className="size-4" />} /></Field>
        <Field label="Expiry"><Input inputMode="numeric" autoComplete="cc-exp" value={f.expiry} onChange={(e) => setF({ ...f, expiry: fmtExp(e.target.value) })} placeholder="mm/yy" /></Field>
      </div>
      <div className="flex justify-end gap-3">
        <Button variant="secondary" onClick={onDone}>Cancel</Button>
        <Button loading={busy} onClick={async () => { setBusy(true); if (await act(() => api.put('/billing/card', f), 'Card updated')) onDone(); setBusy(false) }}>Save card</Button>
      </div>
    </div>
  )
}

function DetailsForm({ s, onDone }: { s: Subscription; onDone: () => void }) {
  const act = useBillingAction()
  const [f, setF] = useState({ companyName: s.companyName ?? '', billingAddress: s.billingAddress ?? '', billingEmail: s.billingEmail ?? '', taxId: s.taxId ?? '' })
  const [busy, setBusy] = useState(false)
  return (
    <div className="space-y-5">
      <Field label="Legal company name"><Input value={f.companyName} onChange={(e) => setF({ ...f, companyName: e.target.value })} /></Field>
      <Field label="Legal address"><Input value={f.billingAddress} onChange={(e) => setF({ ...f, billingAddress: e.target.value })} /></Field>
      <div className="grid gap-4 sm:grid-cols-[2fr_1fr]">
        <Field label="Invoice email"><Input type="email" value={f.billingEmail} onChange={(e) => setF({ ...f, billingEmail: e.target.value })} /></Field>
        <Field label="VÖEN"><Input inputMode="numeric" maxLength={10} value={f.taxId} onChange={(e) => setF({ ...f, taxId: e.target.value.replace(/\D/g, '') })} /></Field>
      </div>
      <div className="flex justify-end gap-3">
        <Button variant="secondary" onClick={onDone}>Cancel</Button>
        <Button loading={busy} onClick={async () => { setBusy(true); if (await act(() => api.put('/billing/details', f), 'Billing details saved')) onDone(); setBusy(false) }}>Save changes</Button>
      </div>
    </div>
  )
}

const CANCEL_REASONS = ['Too expensive', 'Not enough creators applied', "Content quality didn't meet expectations", 'We only needed it for one campaign', 'Switching to another service', 'Other']

function CancelModal({ s, open, onClose }: { s: Subscription; open: boolean; onClose: () => void }) {
  const act = useBillingAction()
  const [reason, setReason] = useState('')
  const [done, setDone] = useState(false)
  const [busy, setBusy] = useState(false)
  const close = () => { setDone(false); setReason(''); onClose() }
  const until = fmt.dateLong(s.renewsAt)
  return (
    <Modal open={open} onClose={close} width={530}>
      <ModalHeader title="Cancel subscription" onClose={close} />
      {!done ? (
        <div className="px-5 py-6">
          <h3 className="text-base text-ink">We are sad to see you go</h3>
          <p className="mt-1 text-sm text-body">Here's what changes when your {s.plan} plan ends.</p>
          <ul className="mt-5 space-y-3">
            {[[Calendar, `You keep access untill ${until}`], [Tag, "Your live deals go offline, and you can't create new ones."], [SearchX, "Creators can't find you anymore"], [PlaySquare, 'You lose your free content pipeline']].map(([I, t]) => {
              const Icon = I as typeof Calendar
              return <li key={t as string} className="flex items-center gap-3 text-[15px] text-ink"><span className="flex size-8 items-center justify-center rounded-md bg-tint"><Icon className="size-4 text-accent" strokeWidth={1.5} /></span>{t as string}</li>
            })}
          </ul>
          {s.interval === 'month' && (
            <div className="mt-5 flex items-center justify-between rounded-lg border border-line bg-soft px-3 py-3">
              <div><div className="text-sm text-ink">Rather pay less?</div><div className="text-[13px] text-body">Switch to yearly for ₼80/mo and save 20%.</div></div>
              <button onClick={async () => { if (await act(() => api.post('/billing/subscribe', { interval: 'year' }), 'Switched to yearly')) close() }} className="link text-sm">Switch to yearly</button>
            </div>
          )}
          <Field label="Why are you leaving?" className="mt-6">
            <Select value={reason} onChange={(e) => setReason(e.target.value)} placeholder="Choose a reason">{CANCEL_REASONS.map((r) => <option key={r}>{r}</option>)}</Select>
          </Field>
          <div className="mt-6 grid grid-cols-2 gap-3">
            <Button variant="secondary" size="lg" className="!text-base" disabled={!reason} loading={busy} onClick={async () => {
              setBusy(true); if (await act(() => api.post('/billing/cancel', { reason }))) setDone(true); setBusy(false)
            }}>Cancel subscription</Button>
            <Button size="lg" className="!text-base" onClick={close}>Keep subscription</Button>
          </div>
        </div>
      ) : (
        <div className="px-5 py-6">
          <h3 className="text-lg text-ink">Your subscription is cancelled</h3>
          <p className="mt-1 text-[15px] text-body">You still have full access to {s.plan} until {until}. You won't be charged again.</p>
          <div className="mt-5 rounded-lg border border-line bg-soft px-3 py-3 text-sm text-body">We've emailed you a confirmation. Changed your mind? You can resubscribe anytime before your plan ends and nothing will go offline.</div>
          <div className="mt-6 grid grid-cols-2 gap-3">
            <Button variant="secondary" size="lg" className="!text-base" onClick={async () => { if (await act(() => api.post('/billing/resume'), 'Welcome back! Your plan is active')) close() }}>Resubscribe</Button>
            <Button size="lg" className="!text-base" onClick={close}>Done</Button>
          </div>
        </div>
      )}
    </Modal>
  )
}

function Billing() {
  const { data, isLoading } = useBilling()
  const act = useBillingAction()
  const [edit, setEdit] = useState<null | 'card' | 'details'>(null)
  const [cancel, setCancel] = useState(false)
  const [switching, setSwitching] = useState(false)
  if (isLoading) return <PageLoader />
  const s = data?.subscription
  if (!s || (s.status === 'Trial' && !s.invoices.length)) return <ChoosePlan />
  const cancelled = s.status === 'Cancelled'
  const yearly = s.interval === 'year'
  const day = new Date(s.renewsAt).getDate()
  const ord = (n: number) => `${n}${['th', 'st', 'nd', 'rd'][n % 100 > 10 && n % 100 < 14 ? 0 : n % 10 < 4 ? n % 10 : 0]}`
  return (
    <div className="space-y-10">
      <div className="grid gap-7 lg:grid-cols-2">
        <Card>
          <CardHeader title="Plan overview" right={cancelled && <Badge tone="danger">Cancelled</Badge>} />
          <div className="px-6 py-3">
            {[
              ['Current Plan', s.plan, null],
              ['Price', `₼${s.price} per month${yearly ? ` · ₼${s.price * 12} billed yearly` : ''}`, <Badge key="b" className="!font-normal">{yearly ? 'Billed yearly' : 'Billed monthly'}</Badge>],
              [cancelled ? 'Access until' : 'Next payment', cancelled ? `Your plan ends on ${fmt.dayMonthLong(s.renewsAt)}` : `Your plan renews on ${fmt.dayMonthLong(s.renewsAt)}`, null],
            ].map(([t, d, b], i) => (
              <div key={i} className="border-b border-line py-5 last:border-0">
                <div className="flex items-center gap-2 text-base text-ink">{t}{b}</div>
                <div className="mt-1 text-sm text-body">{d}</div>
              </div>
            ))}
          </div>
        </Card>
        <Card>
          <CardHeader title={cancelled ? 'Resubscribe' : yearly ? 'Your yearly plan' : 'Switch to yearly'} />
          <div className="grid gap-6 p-6 sm:grid-cols-[1fr_1fr]">
            <div>
              <div className="flex items-center gap-2"><span className="text-[32px] tracking-[-0.03em] text-ink">₼80/mo</span><Badge tone="success">Save 20%</Badge></div>
              <p className="mt-1 text-sm text-body">Billed yearly, cancel anytime</p>
              {cancelled
                ? <Button className="mt-6" onClick={() => void act(() => api.post('/billing/resume'), 'Welcome back! Your plan is active')}>Resubscribe</Button>
                : !yearly && <Button className="mt-6" loading={switching} onClick={async () => { setSwitching(true); await act(() => api.post('/billing/subscribe', { interval: 'year' }), 'Switched to yearly'); setSwitching(false) }}>Switch to yearly</Button>}
            </div>
            <ul>{FEATURES.map((f) => <li key={f} className="flex items-center gap-2.5 border-b border-line py-2.5 text-[15px] text-ink first:pt-0 last:border-0"><Check className="size-4 text-accent" />{f}</li>)}</ul>
          </div>
        </Card>
      </div>

      <Card>
        <CardHeader title="Payment and invoices" />
        <div className="space-y-4 p-6">
          <div className="rounded-lg border border-line">
            <ListRow className="border-0" icon={<CreditCard className="size-[18px]" strokeWidth={1.5} />} title={`${s.cardBrand ?? 'Card'} ending ${s.cardLast4 ?? '••••'}`}
              subtitle={`Expires ${s.cardExpiry ?? '—'} · charged on the ${ord(day)} of each ${yearly ? 'year' : 'month'}`}
              right={edit !== 'card' && <button onClick={() => setEdit('card')} className="link text-sm">Update card</button>} />
            {edit === 'card' && <div className="mx-4 border-t border-line py-5"><CardForm s={s} onDone={() => setEdit(null)} /></div>}
          </div>
          <div className="rounded-lg border border-line">
            <ListRow className="border-0" icon={<FileText className="size-[18px]" strokeWidth={1.5} />} title="Billing details"
              subtitle={[s.companyName, s.taxId && `VÖEN ${s.taxId}`].filter(Boolean).join(' · ') || 'Add your legal details for invoices'}
              right={edit !== 'details' && <button onClick={() => setEdit('details')} className="link text-sm">Edit details</button>} />
            {edit === 'details' && <div className="mx-4 border-t border-line py-5"><DetailsForm s={s} onDone={() => setEdit(null)} /></div>}
          </div>
        </div>
      </Card>

      <Card>
        <CardHeader title="Billing history" />
        <div className="overflow-x-auto px-6 pb-4 pt-2">
          <table className="w-full min-w-[640px] text-left">
            <thead><tr className="text-[11px] uppercase tracking-[0.08em] text-ink-3">
              <th className="py-4 font-medium">Date</th><th className="font-medium">Description</th><th className="font-medium">Amount</th><th className="font-medium">Status</th><th className="text-right font-medium">Action</th>
            </tr></thead>
            <tbody>
              {s.invoices.map((i) => (
                <tr key={i.id} className="border-t border-line text-[15px]">
                  <td className="py-4 text-ink">{fmt.date(i.issuedAt)}</td>
                  <td className="text-body">{i.description}</td>
                  <td className="text-ink">{i.amount} {s.currency}</td>
                  <td><Badge tone={i.status === 'Paid' ? 'success' : 'warning'} className="!font-normal">{i.status}</Badge></td>
                  <td className="text-right"><a href="#" onClick={async (e) => {
                    e.preventDefault()
                    const res = await api.get(`/billing/invoices/${i.id}`, { responseType: 'blob' })
                    const a = document.createElement('a'); a.href = URL.createObjectURL(res.data); a.download = `${i.number}.html`; a.click()
                  }} className="link text-sm text-ink-3">Download invoice</a></td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </Card>

      {!cancelled && (
        <Card>
          <CardHeader title="Subscription" />
          <div className="p-6">
            <ListRow tone="danger" icon={<Trash2 className="size-[18px]" strokeWidth={1.5} />} title="Cancel subscription"
              subtitle={`You will still have access until ${fmt.dateLong(s.renewsAt)}. Your live deals go offline then.`}
              right={<button onClick={() => setCancel(true)} className="text-sm text-danger underline underline-offset-[3px]">Cancel plan</button>} />
          </div>
        </Card>
      )}
      <CancelModal s={s} open={cancel} onClose={() => setCancel(false)} />
    </div>
  )
}

export default function Settings() {
  const [params, setParams] = useSearchParams()
  const tab = (params.get('tab') as Tab) || 'account'
  const { user, refresh } = useAuth()
  const toast = useToast()
  const set = (t: Tab) => setParams({ tab: t }, { replace: true })
  const linked = params.get('linked')
  const handledLink = useRef<string | null>(null)
  useEffect(() => {
    if (!linked || handledLink.current === linked) return
    handledLink.current = linked
    const name = PROVIDERS.find((p) => p.id === linked)?.name ?? linked
    void refresh().then(() => toast(`${name} connected`))
    setParams({ tab: 'account' }, { replace: true })
  }, [linked]) // eslint-disable-line react-hooks/exhaustive-deps
  if (!user) return <PageLoader />
  return (
    <div className="mx-auto max-w-[1100px]">
      <PageHeader title="Settings" sub="Update your profile, manage your notifications and plan." />
      <div className="mb-8"><PageTabs value={tab} onChange={set} items={[{ value: 'account', label: 'Account' }, { value: 'notifications', label: 'Notifications' }, { value: 'billing', label: 'Plans & billing' }]} /></div>
      {tab === 'account' && (
        <div className={cx('space-y-10')}>
          <Details />
          <Security />
          <Preferences />
          <DangerZone />
        </div>
      )}
      {tab === 'notifications' && <Notifications goAccount={() => set('account')} />}
      {tab === 'billing' && <Billing />}
    </div>
  )
}
