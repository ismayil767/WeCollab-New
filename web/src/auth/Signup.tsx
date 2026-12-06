import { useState } from 'react'
import { Link, useNavigate } from 'react-router-dom'
import { api, errorMessage } from '@/lib/api'
import { useAuth } from '@/lib/auth'
import { Button, Field, Input, PasswordInput } from '@/components/ui'
import { AuthLayout, AuthTitle, OrDivider, SocialButtons } from './AuthLayout'

export default function Signup() {
  const nav = useNavigate()
  const { setSession } = useAuth()
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [errors, setErrors] = useState<{ email?: string; password?: string; form?: string }>({})
  const [busy, setBusy] = useState(false)

  const submit = async (e: React.FormEvent) => {
    e.preventDefault()
    const errs: typeof errors = {}
    if (!/^\S+@\S+\.\S+$/.test(email)) errs.email = 'Enter a valid email address'
    if (password.length < 8) errs.password = 'Use at least 8 characters'
    setErrors(errs)
    if (Object.keys(errs).length) return
    setBusy(true)
    try {
      const { data } = await api.post('/auth/register', { email, password })
      setSession(data.session)
      if (data.dev?.devCode) sessionStorage.setItem('wc_dev_code', data.dev.devCode)
      nav('/signup/verify')
    } catch (ex) {
      setErrors({ form: errorMessage(ex) })
    } finally {
      setBusy(false)
    }
  }

  return (
    <AuthLayout back="/signup" footer={<>Already have an account? <Link to="/login" className="link text-ink">Log in</Link></>}>
      <AuthTitle title="Join WeCollab" sub="Tons of creators are waiting for you. Takes less than two minutes to set up." />
      <SocialButtons verb="Sign up" returnTo="/signup/company" />
      <OrDivider />
      <form onSubmit={submit} className="space-y-5" noValidate>
        <Field label="Email address" htmlFor="email" error={errors.email}>
          <Input id="email" type="email" autoComplete="email" placeholder="user@company.az" value={email} onChange={(e) => setEmail(e.target.value)} invalid={!!errors.email} />
        </Field>
        <Field label="Password" htmlFor="password" error={errors.password} hint="At least 8 characters">
          <PasswordInput id="password" autoComplete="new-password" placeholder="••••••••••" value={password} onChange={(e) => setPassword(e.target.value)} />
        </Field>
        {errors.form && <p className="text-sm text-danger" role="alert">{errors.form}</p>}
        <Button block size="lg" loading={busy} className="!text-sm">Continue</Button>
        <p className="text-center text-sm text-body">
          By continuing you agree to WeCollab's <Link to="/terms" className="link text-ink">terms</Link> and <Link to="/privacy" className="link text-ink">privacy policy</Link>
        </p>
      </form>
    </AuthLayout>
  )
}
