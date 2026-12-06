import { useRef, useState } from 'react'
import { MailOpen, Phone } from 'lucide-react'
import { api, errorMessage } from '@/lib/api'
import { Accordion, Button, Card, CardHeader, Field, PageTabs, Select, Textarea, useToast } from '@/components/ui'
import { PageHeader } from './Layout'

const FAQ = [
  { q: 'How much does WeCollab cost?', a: 'One flat plan: ₼100 per month, or ₼80 per month billed yearly. No commissions per collab and no hidden fees.' },
  { q: 'How do I know creators are real?', a: 'Every creator connects their Instagram or TikTok. Followers, reach and engagement are synced from the platform, not self-reported.' },
  { q: 'Do I have to pay creators in cash?', a: "No. Barter campaigns trade your product or service for content. You only pay creators if you choose a paid or hybrid campaign." },
  { q: 'What if no one applies to my deal?', a: "Try a more specific offer, widen your available days, or invite creators directly from their profile. We'll also reach out with tips if a deal is about to close with no applications." },
  { q: 'Can I choose which creator I work with?', a: 'Yes. With manual approval you review every applicant. Smart approval auto-accepts only creators who meet your requirements.' },
]
const TOPICS = ['Something is broken', 'Billing and payments', 'A problem with a creator', 'Account and login', 'Feature request', 'Other']

export default function Support() {
  const [tab, setTab] = useState<'faq' | 'report' | 'contact'>('faq')
  const refs = { faq: useRef<HTMLDivElement>(null), report: useRef<HTMLDivElement>(null), contact: useRef<HTMLDivElement>(null) }
  const go = (t: typeof tab) => { setTab(t); refs[t].current?.scrollIntoView({ behavior: 'smooth', block: 'start' }) }
  const [topic, setTopic] = useState('')
  const [message, setMessage] = useState('')
  const [errors, setErrors] = useState<Record<string, string>>({})
  const [busy, setBusy] = useState(false)
  const toast = useToast()
  const send = async () => {
    const e: Record<string, string> = {}
    if (!topic) e.topic = 'Select a reason'
    if (message.trim().length < 10) e.message = 'Tell us a bit more (at least 10 characters)'
    setErrors(e)
    if (Object.keys(e).length) return
    setBusy(true)
    try { await api.post('/support', { topic, message }); setTopic(''); setMessage(''); toast("Thanks! We'll get back to you within a day.") } catch (err) { toast(errorMessage(err), 'error') } finally { setBusy(false) }
  }
  return (
    <div className="mx-auto max-w-[1100px]">
      <PageHeader title="Help and support" sub="Find answers or reach out, we're here to help." />
      <div className="mb-8"><PageTabs value={tab} onChange={go} items={[{ value: 'faq', label: 'FAQs' }, { value: 'report', label: 'Report an issue' }, { value: 'contact', label: 'Contact us' }]} /></div>
      <div className="space-y-10">
        <div ref={refs.faq} className="scroll-mt-6">
          <Card>
            <CardHeader title="Frequently Asked Questions" subtitle="Quick answers to the things businesses ask most." />
            <div className="px-6 pb-6 pt-2">
              <Accordion items={FAQ} />
              <div className="mt-10 rounded-lg border border-line bg-soft px-6 py-8 text-center">
                <p className="text-[15px] text-ink">Still have questions?</p>
                <Button size="sm" className="mt-4" onClick={() => go('contact')}>Contact Us</Button>
              </div>
            </div>
          </Card>
        </div>
        <div ref={refs.report} className="scroll-mt-6">
          <Card>
            <CardHeader title="Report an issue" subtitle="Something not working right? Tell us what happened and we'll take a look." />
            <div className="space-y-5 p-6">
              <Field label="What went wrong?" error={errors.topic}>
                <Select value={topic} onChange={(e) => setTopic(e.target.value)} placeholder="Select a reason..">{TOPICS.map((t) => <option key={t}>{t}</option>)}</Select>
              </Field>
              <Field label="Message" error={errors.message}>
                <Textarea value={message} onChange={(e) => setMessage(e.target.value)} placeholder="Describe your issue" maxLength={2000} />
              </Field>
              <Button loading={busy} onClick={() => void send()}>Send message</Button>
            </div>
          </Card>
        </div>
        <div ref={refs.contact} className="scroll-mt-6">
          <Card>
            <CardHeader title="Contact us directly" subtitle="Prefer to reach out yourself? Here's how to find us." />
            <div className="grid gap-8 p-6 md:grid-cols-2">
              <a href="mailto:hello@wecollab.az" className="flex flex-col items-center rounded-lg border border-line bg-soft px-6 py-8 text-center hover:border-line-2">
                <MailOpen className="size-6 text-accent" strokeWidth={1.5} />
                <span className="mt-4 text-lg text-ink">hello@wecollab.az</span>
                <span className="text-sm text-body">Drop us a line</span>
              </a>
              <a href="https://wa.me/994503804545" target="_blank" rel="noreferrer" className="flex flex-col items-center rounded-lg border border-line bg-soft px-6 py-8 text-center hover:border-line-2">
                <Phone className="size-6 text-accent" strokeWidth={1.5} />
                <span className="mt-4 text-lg text-ink">+994 50 380 4545</span>
                <span className="text-sm text-body">Drop us a Whatsapp</span>
              </a>
            </div>
          </Card>
        </div>
      </div>
    </div>
  )
}
