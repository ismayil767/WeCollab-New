import { useState } from 'react'
import { Link, useLocation, useNavigate } from 'react-router-dom'
import { api, errorMessage } from '@/lib/api'
import { useAuth } from '@/lib/auth'
import { Button, Field, Input, PasswordInput } from '@/components/ui'
import { AuthLayout, AuthTitle, OrDivider, SocialButtons } from './AuthLayout'

export default function Login() {
  const nav = useNavigate()
  const loc = useLocation()
  const { setSession } = useAuth()
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [err, setErr] = useState('')
  const [busy, setBusy] = useState(false)
  const from = (loc.state as { from?: string } | null)?.from ?? '/app/campaigns'

  const after = (verified: boolean) => nav(verified ? from : '/signup/verify', { replace: true })

  const submit = async (e: React.FormEvent) => {
    e.preventDefault()
    setBusy(true); setErr('')
    try {
      const { data } = await api.post('/auth/login', { email, password })
      setSession(data)
      after(data.user.emailVerified)
    } catch (ex) {
      setErr(errorMessage(ex, 'Incorrect email or password'))
    } finally {
      setBusy(false)
    }
  }

  return (
    <AuthLayout back="/" footer={<>Don't have an account? <Link to="/signup" className="link text-ink">Sign up</Link></>}>
      <AuthTitle title="Welcome back!" sub="Log in to manage your deals and creators." />
      <SocialButtons returnTo={from} />
      <OrDivider />
      <form onSubmit={submit} className="space-y-5" noValidate>
        <Field label="Email address" htmlFor="email">
          <Input id="email" type="email" autoComplete="email" required placeholder="user@company.az" value={email} onChange={(e) => setEmail(e.target.value)} invalid={!!err} />
        </Field>
        <Field label="Password" htmlFor="password" right={<Link to="/forgot-password" className="link text-xs text-ink-3">Forgot password?</Link>}>
          <PasswordInput id="password" autoComplete="current-password" required placeholder="••••••••••" value={password} onChange={(e) => setPassword(e.target.value)} />
        </Field>
        {err && <p className="text-sm text-danger" role="alert">{err}</p>}
        <Button block size="lg" loading={busy} className="!text-sm">Continue</Button>
        <p className="text-center text-xs text-muted">Demo: demo@wecollab.az / Password123!</p>
      </form>
    </AuthLayout>
  )
}
