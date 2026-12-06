import { useEffect, useMemo, useState } from 'react'
import { Link, useNavigate, useSearchParams } from 'react-router-dom'
import { api, errorMessage, tokenStore, type Provider, type User } from '@/lib/api'
import { useAuth } from '@/lib/auth'
import { Button, Field, Input, PageLoader } from '@/components/ui'
import { AuthLayout, AuthTitle, PROVIDERS } from './AuthLayout'

const name = (p?: string | null) => PROVIDERS.find((x) => x.id === p)?.name ?? 'your account'

/** Lands here after the API finishes an OAuth flow; the result is passed in the URL fragment so it never hits server logs. */
export function OAuthCallback() {
  const nav = useNavigate()
  const { setSession } = useAuth()
  const params = useMemo(() => new URLSearchParams(window.location.hash.slice(1)), [])
  const [error, setError] = useState(params.get('error'))
  const pending = params.get('pending')
  const provider = params.get('provider')
  const [email, setEmail] = useState('')
  const [busy, setBusy] = useState(false)

  useEffect(() => {
    const token = params.get('token')
    if (!token) return
    history.replaceState(null, '', '/auth/callback')
    tokenStore.set(token)
    api.get<User>('/auth/me').then(({ data }) => {
      setSession({ token, user: data })
      const isNew = params.get('new') === '1'
      const returnTo = params.get('returnTo') || '/app/campaigns'
      if (!data.emailVerified) nav('/signup/verify', { replace: true })
      else if (isNew) nav('/signup/company', { replace: true })
      else nav(returnTo.startsWith('/signup') ? '/app/campaigns' : returnTo, { replace: true })
    }).catch((e) => { tokenStore.clear(); setError(errorMessage(e)) })
  }, [params, nav, setSession])

  const complete = async (e: React.FormEvent) => {
    e.preventDefault()
    if (!/^\S+@\S+\.\S+$/.test(email)) { setError('Enter a valid email address'); return }
    setBusy(true); setError(null)
    try {
      const { data } = await api.post<{ token: string; devCode?: string }>('/auth/oauth/complete', { pending, email })
      if (data.devCode) sessionStorage.setItem('wc_dev_code', data.devCode)
      tokenStore.set(data.token)
      const me = await api.get<User>('/auth/me')
      setSession({ token: data.token, user: me.data })
      nav('/signup/verify', { replace: true })
    } catch (ex) { setError(errorMessage(ex)) } finally { setBusy(false) }
  }

  if (pending) {
    return (
      <AuthLayout back="/signup" step={0}>
        <AuthTitle title="One more thing" sub={<>{name(provider)} doesn't share your email. Add it so we can send booking updates{params.get('username') ? <> for <span className="text-ink">@{params.get('username')}</span></> : null}.</>} />
        <form onSubmit={complete} className="space-y-5" noValidate>
          <Field label="Email address" htmlFor="pending-email" error={error ?? undefined}>
            <Input id="pending-email" type="email" autoFocus autoComplete="email" placeholder="user@company.az" value={email} onChange={(e) => setEmail(e.target.value)} invalid={!!error} />
          </Field>
          <Button block size="lg" loading={busy} className="!text-sm">Continue</Button>
        </form>
      </AuthLayout>
    )
  }

  if (error) {
    return (
      <AuthLayout back="/login">
        <AuthTitle title="Couldn't sign you in" sub={error} />
        <div className="grid grid-cols-2 gap-3">
          <Button variant="secondary" size="lg" to="/signup">Sign up</Button>
          <Button size="lg" to="/login">Back to log in</Button>
        </div>
      </AuthLayout>
    )
  }
  return <PageLoader />
}

/** Stand-in for the provider's consent screen when no OAuth credentials are configured (development only). */
export function DevConsent() {
  const [sp] = useSearchParams()
  const provider = sp.get('provider') as Provider
  const state = sp.get('state') ?? ''
  const meta = PROVIDERS.find((p) => p.id === provider)
  const [f, setF] = useState({ email: '', firstName: '', lastName: '', username: '' })
  const [err, setErr] = useState('')
  const [busy, setBusy] = useState(false)
  if (!meta) return <AuthLayout back="/login"><AuthTitle title="Unknown provider" /></AuthLayout>
  const insta = provider === 'instagram'
  const submit = async (e: React.FormEvent) => {
    e.preventDefault()
    setBusy(true); setErr('')
    try {
      const { data } = await api.post<{ redirect: string }>(`/auth/oauth/${provider}/dev`, { state, ...f })
      window.location.href = data.redirect
    } catch (ex) { setErr(errorMessage(ex)); setBusy(false) }
  }
  return (
    <div className="flex min-h-screen items-center justify-center bg-page px-5">
      <form onSubmit={submit} className="w-full max-w-[420px] rounded-xl border border-line bg-white p-7 shadow-xl">
        <div className="flex items-center gap-3">
          <span className="flex size-11 items-center justify-center rounded-lg border border-line [&_svg]:size-6">{meta.icon}</span>
          <div>
            <div className="text-lg text-ink">Sign in with {meta.name}</div>
            <div className="text-[13px] text-muted">to continue to WeCollab</div>
          </div>
        </div>
        <p className="mt-5 rounded-lg bg-primary-soft px-3 py-2 text-xs text-primary-ink">
          Development mode: {meta.name} credentials aren't configured, so this screen simulates the provider. Set <code>Auth:{meta.name}</code> in the API settings to use the real {meta.name} login.
        </p>
        <div className="mt-5 space-y-4">
          {insta ? (
            <Field label="Instagram username" htmlFor="dev-username"><Input id="dev-username" autoFocus value={f.username} onChange={(e) => setF({ ...f, username: e.target.value })} left={<span className="text-sm">@</span>} placeholder="yourvenue" /></Field>
          ) : (
            <Field label="Email" htmlFor="dev-email"><Input id="dev-email" autoFocus type="email" value={f.email} onChange={(e) => setF({ ...f, email: e.target.value })} placeholder={provider === 'apple' ? 'you@icloud.com' : 'you@gmail.com'} /></Field>
          )}
          <div className="grid grid-cols-2 gap-3">
            <Field label="First name" htmlFor="dev-first"><Input id="dev-first" value={f.firstName} onChange={(e) => setF({ ...f, firstName: e.target.value })} /></Field>
            <Field label="Last name" htmlFor="dev-last"><Input id="dev-last" value={f.lastName} onChange={(e) => setF({ ...f, lastName: e.target.value })} /></Field>
          </div>
        </div>
        {err && <p className="mt-4 text-sm text-danger" role="alert">{err}</p>}
        <div className="mt-6 grid grid-cols-2 gap-3">
          <Button type="button" variant="secondary" onClick={() => { window.location.href = '/auth/callback#error=' + encodeURIComponent('Sign-in was cancelled') }}>Cancel</Button>
          <Button loading={busy}>Allow</Button>
        </div>
        <p className="mt-5 text-center text-xs text-muted"><Link to="/" className="hover:text-ink">WeCollab</Link></p>
      </form>
    </div>
  )
}
