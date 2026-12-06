import { Link, useNavigate } from 'react-router-dom'
import { ChevronRight, Store, UserCheck } from 'lucide-react'
import { AuthLayout, AuthTitle } from './AuthLayout'

export default function SignupFork() {
  const nav = useNavigate()
  const opts = [
    { i: Store, t: "I'm a business", d: 'I run a venue and want content made.', to: '/signup/business' },
    { i: UserCheck, t: "I'm a content creator", d: 'I make content and want to work with venues.', to: '/download' },
  ]
  return (
    <AuthLayout footer={<>Already have an account? <Link to="/login" className="link text-ink">Log in</Link></>}>
      <AuthTitle title="Welcome to WeCollab" sub="What best describes you?" />
      <div className="space-y-3">
        {opts.map(({ i: Icon, t, d, to }) => (
          <button key={t} onClick={() => nav(to)} className="group flex w-full items-center gap-4 rounded-lg border border-line px-4 py-4 text-left transition hover:border-accent hover:bg-accent-soft/50">
            <Icon className="size-6 text-ink-3" strokeWidth={1.5} />
            <div className="flex-1">
              <div className="text-[15px] text-ink">{t}</div>
              <div className="text-[13px] text-muted">{d}</div>
            </div>
            <ChevronRight className="size-5 text-ink-3 transition group-hover:translate-x-0.5" />
          </button>
        ))}
      </div>
    </AuthLayout>
  )
}
