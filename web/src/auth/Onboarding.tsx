import { useEffect, useState } from 'react'
import { Navigate, useNavigate } from 'react-router-dom'
import { useQueryClient } from '@tanstack/react-query'
import { api, errorMessage, type Business } from '@/lib/api'
import { useAuth } from '@/lib/auth'
import { Button, Field, Input, PageLoader, PhoneInput, Radio, Select, cx, useToast } from '@/components/ui'
import { AuthLayout, AuthTitle, CodeInput, useCountdown } from './AuthLayout'

export const CATEGORIES = ['Restaurant', 'Café', 'Coffee shop', 'Bar', 'Bakery', 'Pastry and dessert', 'Fast food', 'Hotel', 'Other']
const SOURCES = ['Instagram', 'TikTok', 'Google search', 'WeCollab creator', 'WeCollab business', 'WeCollab reached out', 'Friend/colleague', 'Other']

type Step = 'verify' | 'company' | 'feedback' | 'welcome'

function Verify() {
  const nav = useNavigate()
  const { user, setUser, logout } = useAuth()
  const toast = useToast()
  const [code, setCode] = useState('')
  const [err, setErr] = useState('')
  const [busy, setBusy] = useState(false)
  const [left, setLeft] = useCountdown(30)
  const [devCode, setDevCode] = useState(() => sessionStorage.getItem('wc_dev_code'))

  const submit = async (e: React.FormEvent) => {
    e.preventDefault()
    if (code.length !== 6) { setErr('Enter the 6-digit code'); return }
    setBusy(true); setErr('')
    try {
      const { data } = await api.post('/auth/verify', { code })
      setUser(data)
      sessionStorage.removeItem('wc_dev_code')
      nav('/signup/company')
    } catch (ex) { setErr(errorMessage(ex)) } finally { setBusy(false) }
  }
  const resend = async () => {
    try {
      const { data } = await api.post('/auth/resend')
      if (data.devCode) { sessionStorage.setItem('wc_dev_code', data.devCode); setDevCode(data.devCode) }
      setLeft(30)
      toast('We sent you a new code')
    } catch (ex) { toast(errorMessage(ex), 'error') }
  }
  // Every other page needs a verified email, so Back signs out: a new sign up returns to the
  // form (to fix a mistyped email), an existing account returns to log in.
  const back = () => {
    const isNew = !user?.firstName
    logout()
    nav(isNew ? '/signup/business' : '/login', { replace: true })
  }
  return (
    <AuthLayout back={back} step={0}>
      <AuthTitle title="Verify email address" sub={<>We sent you a 6-digit code to <span className="text-ink">{user?.email}</span>. Enter it below to confirm your email.</>} />
      <form onSubmit={submit} className="mx-auto max-w-[360px] space-y-6">
        <CodeInput value={code} onChange={setCode} />
        {err && <p className="text-center text-sm text-danger" role="alert">{err}</p>}
        <Button block size="lg" loading={busy} className="!text-sm">Continue</Button>
        <p className="text-center text-sm text-body">
          Didn't receive a code?{' '}
          {left > 0 ? <span className="text-ink underline underline-offset-[3px]">Resend ({left}s)</span> : <button type="button" onClick={resend} className="link text-ink">Resend</button>}
        </p>
        {devCode && <p className="text-center text-xs text-muted">Dev mode: your code is <span className="font-medium text-ink">{devCode}</span></p>}
      </form>
    </AuthLayout>
  )
}

function Company() {
  const nav = useNavigate()
  const qc = useQueryClient()
  const { user, setUser } = useAuth()
  const [f, setF] = useState({ firstName: user?.firstName ?? '', lastName: user?.lastName ?? '', phone: user?.phone ?? '+994 ', company: '', category: '' })
  const [errors, setErrors] = useState<Record<string, string>>({})
  const [busy, setBusy] = useState(false)

  useEffect(() => {
    api.get<Business>('/business').then(({ data }) => setF((x) => ({ ...x, company: data.name || x.company, category: data.category ?? x.category }))).catch(() => {})
  }, [])

  const submit = async (e: React.FormEvent) => {
    e.preventDefault()
    const errs: Record<string, string> = {}
    if (!f.firstName.trim()) errs.firstName = 'Required'
    if (!f.lastName.trim()) errs.lastName = 'Required'
    if (!f.company.trim()) errs.company = 'Required'
    if (!f.category) errs.category = 'Choose a category'
    setErrors(errs)
    if (Object.keys(errs).length) return
    setBusy(true)
    try {
      // Don't store a bare country code when no number was typed.
      const phone = /\d/.test(f.phone.replace(/^\+\d+/, '')) ? f.phone.trim() : ''
      const { data } = await api.put('/account', { firstName: f.firstName.trim(), lastName: f.lastName.trim(), phone })
      setUser(data)
      await api.put('/business', { name: f.company, category: f.category })
      void qc.invalidateQueries()
      nav('/signup/feedback')
    } catch (ex) { setErrors({ form: errorMessage(ex) }) } finally { setBusy(false) }
  }
  const set = (k: keyof typeof f) => (e: React.ChangeEvent<HTMLInputElement | HTMLSelectElement>) => setF({ ...f, [k]: e.target.value })
  return (
    <AuthLayout step={1}>
      <AuthTitle title="Tell us more about you" sub="The more we know about you, the better we can assist." />
      <form onSubmit={submit} className="space-y-5" noValidate>
        <div className="grid grid-cols-2 gap-4">
          <Field label="First name" error={errors.firstName}><Input value={f.firstName} onChange={set('firstName')} placeholder="Farhad" autoComplete="given-name" /></Field>
          <Field label="Last name" error={errors.lastName}><Input value={f.lastName} onChange={set('lastName')} placeholder="Gasimov" autoComplete="family-name" /></Field>
        </div>
        <Field label="Phone number"><PhoneInput value={f.phone} onChange={(v) => setF({ ...f, phone: v })} /></Field>
        <Field label="Company name" error={errors.company}><Input value={f.company} onChange={set('company')} placeholder="CupCup" autoComplete="organization" /></Field>
        <Field label="Business category" error={errors.category}>
          <Select value={f.category} onChange={set('category')} placeholder="Select one">
            {CATEGORIES.map((c) => <option key={c}>{c}</option>)}
          </Select>
        </Field>
        {errors.form && <p className="text-sm text-danger">{errors.form}</p>}
        <Button block size="lg" loading={busy} className="!text-sm">Confirm</Button>
      </form>
    </AuthLayout>
  )
}

function Feedback() {
  const nav = useNavigate()
  const [src, setSrc] = useState('Instagram')
  const [busy, setBusy] = useState(false)
  const submit = async () => {
    setBusy(true)
    // The answer is optional feedback: a failed save shouldn't block sign up.
    try { await api.put('/business', { heardFrom: src }) } catch { /* ignore */ } finally { setBusy(false) }
    nav('/signup/welcome')
  }
  return (
    <AuthLayout back="/signup/company" step={2}>
      <AuthTitle title="How did you find us?" sub="Help us improve our partners outreach." />
      <div className="grid grid-cols-2 gap-3" role="radiogroup">
        {SOURCES.map((s) => (
          <button
            key={s}
            type="button"
            role="radio"
            aria-checked={src === s}
            onClick={() => setSrc(s)}
            className={cx('flex h-12 items-center justify-between rounded-lg border px-4 text-left text-sm text-ink transition', src === s ? 'border-accent bg-accent-soft/60' : 'border-line hover:border-line-2')}
          >
            {s}<Radio checked={src === s} />
          </button>
        ))}
      </div>
      <Button block size="lg" className="mt-6 !text-sm" loading={busy} onClick={submit}>Continue</Button>
    </AuthLayout>
  )
}

export function RocketIllustration() {
  return (
    <svg viewBox="0 0 140 110" className="mx-auto h-[110px] w-[140px]" fill="none" aria-hidden>
      <ellipse cx="72" cy="100" rx="38" ry="5" fill="#EFEBF4" />
      <rect x="40" y="62" width="62" height="30" rx="5" fill="#fff" stroke="#DCD6E4" strokeWidth="1.5" transform="rotate(-8 40 62)" />
      <rect x="47" y="70" width="12" height="10" rx="2" fill="#FDF3DC" transform="rotate(-8 47 70)" />
      <path d="M64 70 l26 -4 M65 77 l18 -3" stroke="#DCD6E4" strokeWidth="2" strokeLinecap="round" />
      <g transform="translate(76 8) rotate(30)">
        <path d="M0 0 C 10 8 12 26 8 40 L -8 40 C -12 26 -10 8 0 0z" fill="#fff" stroke="#B9B1C6" strokeWidth="1.5" />
        <circle cx="0" cy="18" r="4" fill="#EFEBF4" stroke="#B9B1C6" strokeWidth="1.5" />
        <path d="M-8 30 L -14 42 L -7 40 M8 30 L 14 42 L 7 40" fill="#EFEBF4" stroke="#B9B1C6" strokeWidth="1.5" strokeLinejoin="round" />
        <path d="M-4 42 Q 0 56 4 42" fill="#F7B844" />
      </g>
      <path d="M28 30 l1.5 3.5 3.5 1.5 -3.5 1.5 -1.5 3.5 -1.5 -3.5 -3.5 -1.5 3.5 -1.5z" fill="#F7B844" />
      <path d="M118 62 l1.5 3.5 3.5 1.5 -3.5 1.5 -1.5 3.5 -1.5 -3.5 -3.5 -1.5 3.5 -1.5z" fill="#F7B844" />
      <circle cx="44" cy="16" r="2" fill="#DCD6E4" /><circle cx="112" cy="26" r="2.5" fill="#DCD6E4" /><circle cx="122" cy="44" r="2" fill="#DCD6E4" /><circle cx="36" cy="56" r="2" fill="#DCD6E4" />
    </svg>
  )
}

function Welcome() {
  return (
    <AuthLayout back="/signup/feedback" step={3}>
      <div className="text-center">
        <RocketIllustration />
        <h1 className="mt-6 text-[34px] tracking-[-0.035em] text-ink md:text-[40px]">You're all set!</h1>
        <p className="mx-auto mt-3 max-w-[340px] text-[15px] text-body">Your account is ready! Time to post your first deal and start getting content from creators.</p>
        {/* Lands on the dashboard, where the first-access "You're in" modal walks them into the setup steps. */}
        <Button to="/app/campaigns" className="mt-8">Create your first campaign</Button>
      </div>
    </AuthLayout>
  )
}

export default function Onboarding({ step }: { step: Step }) {
  const { user, loading } = useAuth()
  if (loading) return <PageLoader />
  if (!user) return <Navigate to="/login" replace />
  if (step !== 'verify' && !user.emailVerified) return <Navigate to="/signup/verify" replace />
  if (step === 'verify' && user.emailVerified) return <Navigate to="/signup/company" replace />
  if (step === 'verify') return <Verify />
  if (step === 'company') return <Company />
  if (step === 'feedback') return <Feedback />
  return <Welcome />
}
