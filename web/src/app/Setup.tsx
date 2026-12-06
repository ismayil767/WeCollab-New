import { useNavigate } from 'react-router-dom'
import { useQuery, useQueryClient } from '@tanstack/react-query'
import { Check, Lock, X } from 'lucide-react'
import { api, type Business } from '@/lib/api'
import { useAuth } from '@/lib/auth'
import { Button, IconButton, Modal, cx } from '@/components/ui'
import { useSetup } from './Layout'

const META: Record<string, { d: string; to?: string; cta?: string }> = {
  profile: { d: 'Provide basic information about your brand, including name, description, and categories. This helps us match you with the right influencers.', to: '/app/profile', cta: 'Complete profile' },
  locations: { d: 'A location can be any physical place for influencer visits', to: '/app/profile?tab=locations', cta: 'Add location' },
  campaign: { d: "Describe what you're offering, and what you'd like in return.", to: '/app/campaigns/new', cta: 'Create campaign' },
  live: { d: 'Publish your campaign so creators can start applying.', to: '/app/campaigns?tab=Draft', cta: 'Publish campaign' },
}

export function SetupModal({ open, onClose }: { open: boolean; onClose: () => void }) {
  const { data } = useSetup()
  const nav = useNavigate()
  if (!data) return null
  const firstOpen = data.steps.findIndex((s) => !s.done)
  return (
    <Modal open={open} onClose={onClose} width={540}>
      <div className="px-6 pb-6 pt-6">
        <div className="flex items-start justify-between">
          <div>
            <h2 className="text-lg text-ink">Get your business ready for creators</h2>
            <p className="mt-1 text-[15px] text-body">Everything you need to go live on WeCollab</p>
          </div>
          <IconButton onClick={onClose} aria-label="Close"><X className="size-[18px]" /></IconButton>
        </div>
        <div className="mt-5 text-[13px] text-primary-ink">{data.done} of {data.total} done</div>
        <div className="mt-2 grid grid-cols-4 gap-1.5">{data.steps.map((_, i) => <span key={i} className={cx('h-[3px] rounded', i < data.done ? 'bg-primary' : 'bg-line-2')} />)}</div>
        <div className="mt-6 space-y-3">
          {data.steps.map((s, i) => {
            const m = META[s.key]
            const active = i === firstOpen
            const locked = s.key === 'live' && !data.steps.find((x) => x.key === 'campaign')?.done
            return (
              <div key={s.key} className="rounded-lg border border-line px-4 py-4">
                <div className="flex items-center gap-3">
                  {s.done
                    ? <span className="flex size-5 items-center justify-center rounded-full bg-accent text-white"><Check className="size-3" strokeWidth={3} /></span>
                    : <span className="size-5 rounded-full border border-line-2" />}
                  <span className="flex-1 text-[15px] text-ink">{s.title}</span>
                  {locked && <span className="flex items-center gap-1 text-[13px] text-muted"><Lock className="size-3.5" />After your first campaign</span>}
                </div>
                {(s.done || active) && !locked && <p className="mt-1 pl-8 text-sm text-body">{m.d}</p>}
                {active && !locked && m.to && <Button className="ml-8 mt-4" onClick={() => { onClose(); nav(m.to!) }}>{m.cta}</Button>}
              </div>
            )
          })}
        </div>
        {firstOpen === -1 && <p className="mt-5 text-center text-sm text-body">You're live! Creators can now find and apply to your campaigns. 🎉</p>}
      </div>
    </Modal>
  )
}

function WelcomeIllustration() {
  return (
    <svg viewBox="0 0 220 150" className="mx-auto h-[150px] w-[220px]" fill="none" aria-hidden>
      <ellipse cx="110" cy="138" rx="66" ry="6" fill="#EFEBF4" />
      <g transform="rotate(-8 80 80)"><rect x="50" y="30" width="62" height="88" rx="6" fill="#fff" stroke="#DCD6E4" strokeWidth="2" /><rect x="56" y="38" width="50" height="40" rx="3" fill="#E3DEEA" /><path d="M56 78 L72 60 L84 70 L94 62 L106 78z" fill="#A99BBE" /><path d="M58 88h40M58 96h28" stroke="#DCD6E4" strokeWidth="3" strokeLinecap="round" /></g>
      <g transform="rotate(8 140 80)"><rect x="110" y="30" width="62" height="88" rx="6" fill="#fff" stroke="#DCD6E4" strokeWidth="2" /><rect x="116" y="38" width="50" height="46" rx="3" fill="#FDF3DC" /><circle cx="141" cy="61" r="10" fill="#fff" /><path d="M138 56l7 5-7 5z" fill="#F7B844" /><path d="M118 94h40M118 102h28" stroke="#DCD6E4" strokeWidth="3" strokeLinecap="round" /></g>
      <circle cx="112" cy="26" r="12" fill="#fff" stroke="#DCD6E4" strokeWidth="2" /><path d="M112 31s-6-3.5-6-7.2a3.2 3.2 0 0 1 6-1.6 3.2 3.2 0 0 1 6 1.6c0 3.7-6 7.2-6 7.2z" fill="#F7B844" />
      <path d="M30 60l1.6 3.6 3.6 1.6-3.6 1.6L30 70.4l-1.6-3.6-3.6-1.6 3.6-1.6z" fill="#F7B844" /><path d="M192 50l1.6 3.6 3.6 1.6-3.6 1.6-1.6 3.6-1.6-3.6-3.6-1.6 3.6-1.6z" fill="#F7B844" />
      <circle cx="170" cy="14" r="2.5" fill="#DCD6E4" /><circle cx="38" cy="108" r="2.5" fill="#DCD6E4" /><circle cx="196" cy="104" r="3" fill="#DCD6E4" />
    </svg>
  )
}

export function WelcomeModal({ onStart }: { onStart: () => void }) {
  const { data } = useSetup()
  const { user } = useAuth()
  const qc = useQueryClient()
  const { data: biz } = useQuery({ queryKey: ['business'], queryFn: async () => (await api.get<Business>('/business')).data })
  if (!data || data.welcomed) return null
  const dismiss = async () => { await api.put('/business', { onboardingDismissed: true }); await qc.invalidateQueries({ queryKey: ['setup'] }) }
  return (
    <Modal open onClose={() => void dismiss()} width={480}>
      <div className="relative px-6 pb-7 pt-8 text-center">
        <IconButton onClick={() => void dismiss()} aria-label="Close" className="absolute right-4 top-4"><X className="size-[18px]" /></IconButton>
        <WelcomeIllustration />
        <h2 className="mt-6 text-[28px] tracking-[-0.03em] text-ink">You're in, {user?.firstName || 'there'}!</h2>
        <p className="mx-auto mt-3 max-w-[400px] text-[15px] text-body">Creators in Baku are looking for places like {biz?.name || 'yours'}. Set up your profile and first campaign, and they can start applying.</p>
        <Button block size="lg" className="mt-7 !text-base" onClick={async () => { await dismiss(); onStart() }}>Let's get started</Button>
        <button onClick={() => void dismiss()} className="mt-5 text-[15px] text-body hover:text-ink">I'll explore on my own</button>
      </div>
    </Modal>
  )
}
