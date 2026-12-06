import { useState } from 'react'
import { Link, useNavigate } from 'react-router-dom'
import { api, errorMessage } from '@/lib/api'
import { useAuth } from '@/lib/auth'
import { Button, Field, Input, PasswordInput, useToast } from '@/components/ui'
import { AuthLayout, AuthTitle, CodeInput, useCountdown } from './AuthLayout'

export default function Forgot() {
  const nav = useNavigate()
  const toast = useToast()
  const { setSession } = useAuth()
  const [stage, setStage] = useState<'email' | 'code' | 'password'>('email')
  const [email, setEmail] = useState('')
  const [code, setCode] = useState('')
  const [pw, setPw] = useState('')
  const [pw2, setPw2] = useState('')
  const [err, setErr] = useState('')
  const [busy, setBusy] = useState(false)
  const [devCode, setDevCode] = useState<string>()
  const [left, setLeft] = useCountdown(0)

  const send = async () => {
    const { data } = await api.post('/auth/forgot', { email })
    setDevCode(data.devCode)
    setLeft(30)
  }

  const submit = async (e: React.FormEvent) => {
    e.preventDefault()
    setErr('')
    setBusy(true)
    try {
      if (stage === 'email') {
        if (!/^\S+@\S+\.\S+$/.test(email)) { setErr('Enter a valid email address'); return }
        await send()
        setStage('code')
      } else if (stage === 'code') {
        if (code.length !== 6) { setErr('Enter the 6-digit code'); return }
        await api.post('/auth/forgot/verify', { email, code })
        setStage('password')
      } else {
        if (pw.length < 8) { setErr('Use at least 8 characters'); return }
        if (pw !== pw2) { setErr("Passwords don't match"); return }
        const { data } = await api.post('/auth/reset', { email, code, password: pw })
        setSession(data)
        toast('Password updated')
        nav('/app/campaigns', { replace: true })
      }
    } catch (ex) {
      setErr(errorMessage(ex))
    } finally {
      setBusy(false)
    }
  }

  const back = stage === 'email' ? '/login' : () => setStage(stage === 'password' ? 'code' : 'email')
  const footer = <>Need help? <a href="mailto:hello@wecollab.az" className="link text-ink">Contact support</a></>

  return (
    <AuthLayout back={back} footer={footer}>
      <form onSubmit={submit} noValidate>
        {stage === 'email' && (
          <>
            <AuthTitle title="Forgot  password" sub="Enter your email and we'll send you a link to set a new one." />
            <Field label="Email address" htmlFor="email"><Input id="email" type="email" autoFocus placeholder="user@company.az" value={email} onChange={(e) => setEmail(e.target.value)} /></Field>
          </>
        )}
        {stage === 'code' && (
          <>
            <AuthTitle title="Enter verification code" sub={<>We sent you a 6-digit code to <span className="text-ink">{email}</span>. Enter it below to confirm your email.</>} />
            <div className="mx-auto max-w-[360px]"><CodeInput value={code} onChange={setCode} /></div>
          </>
        )}
        {stage === 'password' && (
          <>
            <AuthTitle title="Enter new password" sub="Enter your new password. It should be different from the previous one" />
            <div className="space-y-5">
              <Field label="New password"><PasswordInput autoFocus autoComplete="new-password" placeholder="••••••••••" value={pw} onChange={(e) => setPw(e.target.value)} /></Field>
              <Field label="Confirm password"><PasswordInput autoComplete="new-password" placeholder="••••••••••" value={pw2} onChange={(e) => setPw2(e.target.value)} /></Field>
            </div>
          </>
        )}
        {err && <p className="mt-4 text-center text-sm text-danger" role="alert">{err}</p>}
        <div className={stage === 'code' ? 'mx-auto mt-6 max-w-[360px]' : 'mt-6'}>
          <Button block size="lg" loading={busy} className="!text-sm">{stage === 'password' ? 'Confirm' : 'Continue'}</Button>
        </div>
        {stage === 'code' && (
          <>
            <p className="mt-6 text-center text-sm text-body">
              Didn't receive a code?{' '}
              {left > 0 ? <span className="text-ink underline underline-offset-[3px]">Resend ({left}s)</span> : <button type="button" onClick={() => void send()} className="link text-ink">Resend</button>}
            </p>
            {devCode && <p className="mt-2 text-center text-xs text-muted">Dev mode: your code is <span className="font-medium text-ink">{devCode}</span></p>}
          </>
        )}
        {stage === 'email' && <p className="mt-6 text-center text-sm text-body">Remembered it? <Link to="/login" className="link text-ink">Log in</Link></p>}
      </form>
    </AuthLayout>
  )
}
