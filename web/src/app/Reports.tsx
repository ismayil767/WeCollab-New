import { useMemo, useState } from 'react'
import { Link } from 'react-router-dom'
import { useQuery } from '@tanstack/react-query'
import { Bookmark, ChevronDown, ChevronRight, Download, Heart, Image as ImageIcon, Info, MessageCircle, Send } from 'lucide-react'
import { api, type Campaign } from '@/lib/api'
import { fmt, MONTHS } from '@/lib/format'
import { Card, Menu, MenuItem, PageLoader, Segmented, cx } from '@/components/ui'
import { PageHeader } from './Layout'

type Kpi = { value: number; delta: number; note: string }
type ReportRes = {
  kpis: { reach: Kpi; views: Kpi; engagementRate: Kpi; visitIntent: Kpi }
  series: { date: string; views: number; engagement: number }[]
  engagement: { total: number; delta: number; likes: number; shares: number; saves: number; comments: number }
  topCampaigns: { id: string; name: string; content: number; reach: number; views: number; engagement: number }[]
  topContent: { id: string; creator: string; type: string; thumbnailUrl?: string; views: number; likes: number; comments: number; saves: number; shares: number }[]
}

const PERIODS = [{ v: 7, l: 'Last 7 days' }, { v: 30, l: 'Last 30 days' }, { v: 90, l: 'Last 90 days' }, { v: 365, l: 'Last 12 months' }]

export function FilterButton({ label, children }: { label: string; children: (close: () => void) => React.ReactNode }) {
  return (
    <Menu trigger={({ toggle }) => (
      <button onClick={toggle} className="flex h-10 items-center gap-2 rounded-lg border border-line bg-white px-4 text-[15px] text-ink hover:bg-soft">{label}<ChevronDown className="size-4 text-ink-3" /></button>
    )}>
      {children}
    </Menu>
  )
}

function Delta({ v, suffix = '%' }: { v: number; suffix?: string }) {
  const up = v >= 0
  return (
    <span className={cx('inline-flex h-5 items-center gap-0.5 rounded-full px-1.5 text-xs', up ? 'bg-success-soft text-success' : 'bg-primary-soft text-primary-ink')}>
      <span className="text-[8px]">{up ? '▲' : '▼'}</span>{Math.abs(v)}{suffix}
    </span>
  )
}

function KpiCard({ title, value, k, info, suffix }: { title: string; value: string; k: Kpi; info: string; suffix?: string }) {
  return (
    <Card className="px-5 py-5">
      <div className="flex items-center justify-between">
        <span className="flex items-center gap-1.5 text-[15px] text-ink">{title}<span title={info}><Info className="size-3.5 text-ink-3" /></span></span>
        <Delta v={k.delta} suffix={suffix} />
      </div>
      <div className="mt-3 text-[32px] tracking-[-0.03em] text-ink">{value}</div>
      <div className="mt-2 truncate text-[13px] text-muted">{k.note}</div>
    </Card>
  )
}

/** Smooth area chart drawn with a Catmull-Rom → Bezier path. */
function AreaChart({ data, label }: { data: { x: Date; y: number }[]; label: string }) {
  const [hover, setHover] = useState<number | null>(null)
  const W = 620, H = 180, P = { l: 36, r: 8, t: 10, b: 28 }
  const max = Math.max(10, ...data.map((d) => d.y))
  const nice = Math.ceil(max / 2 / Math.pow(10, Math.floor(Math.log10(max / 2)))) * Math.pow(10, Math.floor(Math.log10(max / 2))) * 2
  const sx = (i: number) => P.l + (i / Math.max(1, data.length - 1)) * (W - P.l - P.r)
  const sy = (v: number) => P.t + (1 - v / nice) * (H - P.t - P.b)
  const pts = data.map((d, i) => [sx(i), sy(d.y)] as const)
  const path = pts.reduce((acc, p, i, a) => {
    if (i === 0) return `M${p[0]},${p[1]}`
    const p0 = a[i - 2] ?? a[i - 1], p1 = a[i - 1], p3 = a[i + 1] ?? p
    const c1 = [p1[0] + (p[0] - p0[0]) / 6, p1[1] + (p[1] - p0[1]) / 6]
    const c2 = [p[0] - (p3[0] - p1[0]) / 6, p[1] - (p3[1] - p1[1]) / 6]
    return `${acc} C${c1[0]},${c1[1]} ${c2[0]},${c2[1]} ${p[0]},${p[1]}`
  }, '')
  const area = pts.length ? `${path} L${pts.at(-1)![0]},${H - P.b} L${pts[0][0]},${H - P.b} Z` : ''
  const labels = data.filter((_, i) => i % 2 === 1 || data.length < 7)
  return (
    <div className="relative">
      <svg viewBox={`0 0 ${W} ${H}`} className="h-[230px] w-full" preserveAspectRatio="none" onMouseLeave={() => setHover(null)}
        onMouseMove={(e) => {
          const r = (e.currentTarget as SVGSVGElement).getBoundingClientRect()
          const x = ((e.clientX - r.left) / r.width) * W
          setHover(Math.max(0, Math.min(data.length - 1, Math.round(((x - P.l) / (W - P.l - P.r)) * (data.length - 1)))))
        }}>
        <defs><linearGradient id="area" x1="0" x2="0" y1="0" y2="1"><stop offset="0%" stopColor="#5E3A8C" stopOpacity=".18" /><stop offset="100%" stopColor="#5E3A8C" stopOpacity="0" /></linearGradient></defs>
        {[0, 0.5, 1].map((f) => (
          <g key={f}>
            <line x1={P.l} x2={W - P.r} y1={sy(nice * f)} y2={sy(nice * f)} stroke="#E9E5EF" strokeDasharray="4 4" vectorEffect="non-scaling-stroke" />
            <text x={4} y={sy(nice * f) + 4} fontSize="11" fill="#6E6680">{fmt.compact(nice * f)}</text>
          </g>
        ))}
        <path d={area} fill="url(#area)" />
        <path d={path} fill="none" stroke="#5E3A8C" strokeWidth="2" vectorEffect="non-scaling-stroke" />
        {hover !== null && pts[hover] && (
          <>
            <line x1={pts[hover][0]} x2={pts[hover][0]} y1={P.t} y2={H - P.b} stroke="#DCD6E4" vectorEffect="non-scaling-stroke" />
            <circle cx={pts[hover][0]} cy={pts[hover][1]} r="4" fill="#5E3A8C" stroke="#fff" strokeWidth="2" vectorEffect="non-scaling-stroke" />
          </>
        )}
      </svg>
      <div className="flex justify-between pl-9 text-xs text-muted">
        {labels.map((d) => <span key={d.x.toISOString()}>{d.x.getDate()} {MONTHS[d.x.getMonth()]}</span>)}
      </div>
      {hover !== null && data[hover] && (
        <div className="pointer-events-none absolute top-0 rounded-md bg-ink px-2.5 py-1.5 text-xs text-white" style={{ left: `calc(${(pts[hover][0] / W) * 100}% - 40px)` }}>
          {fmt.dayMonth(data[hover].x)} · {fmt.compact(data[hover].y)} {label}
        </div>
      )}
    </div>
  )
}

function toCsv(d: ReportRes) {
  const rows = [
    ['Metric', 'Value', 'Change %'],
    ['Reach', d.kpis.reach.value, d.kpis.reach.delta],
    ['Views', d.kpis.views.value, d.kpis.views.delta],
    ['Engagement rate', d.kpis.engagementRate.value, d.kpis.engagementRate.delta],
    ['Visit intent', d.kpis.visitIntent.value, d.kpis.visitIntent.delta],
    [],
    ['Campaign', 'Content', 'Reach', 'Views', 'Engagement'],
    ...d.topCampaigns.map((c) => [c.name, c.content, c.reach, c.views, c.engagement]),
    [],
    ['Creator', 'Type', 'Views', 'Likes', 'Comments', 'Saves', 'Shares'],
    ...d.topContent.map((c) => [c.creator, c.type, c.views, c.likes, c.comments, c.saves, c.shares]),
  ]
  return rows.map((r) => r.map((v) => `"${String(v ?? '').replace(/"/g, '""')}"`).join(',')).join('\n')
}

export default function Reports() {
  const [days, setDays] = useState(30)
  const [campaignId, setCampaignId] = useState<string | null>(null)
  const [metric, setMetric] = useState<'views' | 'engagement'>('views')
  const { data: campaigns } = useQuery({ queryKey: ['campaigns'], queryFn: async () => (await api.get<{ items: Campaign[] }>('/campaigns')).data })
  const { data, isLoading } = useQuery({
    queryKey: ['reports', days, campaignId],
    queryFn: async () => (await api.get<ReportRes>('/reports', { params: { days, campaignId: campaignId ?? undefined } })).data,
  })
  const series = useMemo(() => (data?.series ?? []).map((s) => ({ x: new Date(s.date), y: metric === 'views' ? s.views : s.engagement })), [data, metric])
  const campaignName = campaigns?.items.find((c) => c.id === campaignId)?.name ?? 'All campaigns'
  const download = () => {
    if (!data) return
    const a = document.createElement('a')
    a.href = URL.createObjectURL(new Blob([toCsv(data)], { type: 'text/csv' }))
    a.download = `wecollab-report-${days}d.csv`
    a.click()
  }
  const e = data?.engagement
  const share = (n: number) => (e && e.total ? Math.round((n * 100) / e.total) : 0)
  const bars = e ? [
    { icon: Heart, n: e.likes, label: 'likes' },
    { icon: Send, n: e.shares, label: 'shares' },
    { icon: Bookmark, n: e.saves, label: 'saves' },
    { icon: MessageCircle, n: e.comments, label: 'comments' },
  ] : []

  return (
    <div className="mx-auto max-w-[1100px]">
      <PageHeader
        title="Reports"
        sub="See how your campaigns are performing."
        right={
          <div className="flex flex-wrap gap-3">
            <FilterButton label={PERIODS.find((p) => p.v === days)!.l}>{(close) => PERIODS.map((p) => <MenuItem key={p.v} onClick={() => { close(); setDays(p.v) }}>{p.l}</MenuItem>)}</FilterButton>
            <FilterButton label={campaignName}>
              {(close) => (
                <>
                  <MenuItem onClick={() => { close(); setCampaignId(null) }}>All campaigns</MenuItem>
                  {campaigns?.items.filter((c) => c.status !== 'Draft').map((c) => <MenuItem key={c.id} onClick={() => { close(); setCampaignId(c.id) }}>{c.name}</MenuItem>)}
                </>
              )}
            </FilterButton>
            <button onClick={download} aria-label="Download report" className="flex size-10 items-center justify-center rounded-lg border border-line bg-white hover:bg-soft"><Download className="size-4" /></button>
          </div>
        }
      />
      {isLoading || !data ? <PageLoader /> : (
        <div className="space-y-5">
          <div className="grid gap-5 sm:grid-cols-2 lg:grid-cols-4">
            <KpiCard title="Reach" value={fmt.compact(data.kpis.reach.value)} k={data.kpis.reach} info="Unique accounts that saw your content" />
            <KpiCard title="Views" value={fmt.compact(data.kpis.views.value)} k={data.kpis.views} info="Total plays and impressions" />
            <KpiCard title="Engagement rate" value={`${data.kpis.engagementRate.value}%`} k={data.kpis.engagementRate} info="Interactions divided by views" />
            <KpiCard title="Visit intent" value={fmt.compact(data.kpis.visitIntent.value)} k={data.kpis.visitIntent} info="Saves and shares — the strongest signal someone plans to visit" />
          </div>
          <div className="grid gap-5 lg:grid-cols-[1fr_346px]">
            <Card className="px-5 py-5">
              <div className="mb-4 flex items-center justify-between">
                <span className="flex items-center gap-1.5 text-[15px] text-ink">Performance over time<span title="Cumulative for the selected period"><Info className="size-3.5 text-ink-3" /></span></span>
                <Segmented value={metric} onChange={setMetric} options={[{ value: 'views', label: 'Views' }, { value: 'engagement', label: 'Engagement' }]} className="[&>button]:h-8 [&>button]:text-[15px]" />
              </div>
              <AreaChart data={series} label={metric} />
            </Card>
            <Card className="px-5 py-5">
              <div className="flex items-center justify-between">
                <span className="flex items-center gap-1.5 text-[15px] text-ink">Engagement<span title="All interactions in the period"><Info className="size-3.5 text-ink-3" /></span></span>
                <Delta v={e!.delta} />
              </div>
              <div className="mt-3 text-[32px] tracking-[-0.03em] text-ink">{fmt.compact(e!.total)}</div>
              <div className="mt-6 space-y-3">
                {bars.map(({ icon: Icon, n, label }) => {
                  const pct = share(n)
                  return (
                    <div key={label} className="flex items-center gap-3">
                      <Icon className="size-5 shrink-0 text-ink" strokeWidth={1.5} />
                      <div className="flex flex-1 items-center gap-3">
                        <div className="flex h-8 items-center justify-center rounded-md bg-tint text-xs text-ink" style={{ width: `max(40px, ${pct * 0.75}%)` }}>{pct}%</div>
                        <span className="whitespace-nowrap text-sm text-body">{fmt.compact(n)} {label}</span>
                      </div>
                    </div>
                  )
                })}
              </div>
            </Card>
          </div>
          <Card className="px-5 py-5">
            <div className="mb-4 flex items-center justify-between">
              <span className="flex items-center gap-1.5 text-[15px] text-ink">Top campaigns<span title="Ranked by reach"><Info className="size-3.5 text-ink-3" /></span></span>
              <Link to="/app/campaigns" aria-label="All campaigns"><ChevronRight className="size-4 text-ink-3" /></Link>
            </div>
            <div className="overflow-x-auto">
              <table className="w-full min-w-[600px] text-sm">
                <thead><tr className="bg-soft text-[13px] text-body">
                  <th className="rounded-l-md px-3 py-2.5 text-left font-normal">Campaign</th><th className="px-3 text-right font-normal">Content</th><th className="px-3 text-right font-normal">Reach</th><th className="px-3 text-right font-normal">Views</th><th className="rounded-r-md px-3 text-right font-normal">Engagement</th>
                </tr></thead>
                <tbody>
                  {data.topCampaigns.map((c) => (
                    <tr key={c.id} className="border-b border-line last:border-0">
                      <td className="px-3 py-2.5 text-[15px] text-ink"><Link to={`/app/campaigns/${c.id}`} className="hover:underline">{c.name}</Link></td>
                      <td className="px-3 text-right text-body">{c.content}</td>
                      <td className="px-3 text-right text-body">{c.reach.toLocaleString('en-US')}</td>
                      <td className="px-3 text-right text-body">{c.views.toLocaleString('en-US')}</td>
                      <td className="px-3 text-right text-body">{c.engagement.toLocaleString('en-US')}</td>
                    </tr>
                  ))}
                  {!data.topCampaigns.length && <tr><td colSpan={5} className="py-8 text-center text-muted">No content posted in this period.</td></tr>}
                </tbody>
              </table>
            </div>
          </Card>
          <Card className="px-5 py-5">
            <div className="mb-4 flex items-center justify-between">
              <span className="flex items-center gap-1.5 text-[15px] text-ink">Top content<span title="Ranked by views"><Info className="size-3.5 text-ink-3" /></span></span>
              <Link to="/app/content" aria-label="All content"><ChevronRight className="size-4 text-ink-3" /></Link>
            </div>
            <div className="overflow-x-auto">
              <table className="w-full min-w-[640px] text-sm">
                <thead><tr className="bg-soft text-[13px] text-body">
                  <th className="rounded-l-md px-3 py-2.5 text-left font-normal">Content</th><th className="px-3 text-right font-normal">Views</th><th className="px-3 text-right font-normal">Likes</th><th className="px-3 text-right font-normal">Comments</th><th className="px-3 text-right font-normal">Saves</th><th className="rounded-r-md px-3 text-right font-normal">Shares</th>
                </tr></thead>
                <tbody>
                  {data.topContent.map((c) => (
                    <tr key={c.id} className="border-b border-line last:border-0">
                      <td className="px-3 py-2.5">
                        <div className="flex items-center gap-3">
                          {c.thumbnailUrl ? <img src={c.thumbnailUrl} alt="" className="size-9 rounded-md object-cover" /> : <span className="flex size-9 items-center justify-center rounded-md bg-tint"><ImageIcon className="size-3.5 text-ink-3" /></span>}
                          <div><div className="text-[15px] text-ink">{fmt.shortName(c.creator)}</div><div className="text-xs text-muted">{c.type}</div></div>
                        </div>
                      </td>
                      <td className="px-3 text-right text-body">{c.views.toLocaleString('en-US')}</td>
                      <td className="px-3 text-right text-body">{c.likes.toLocaleString('en-US')}</td>
                      <td className="px-3 text-right text-body">{c.comments.toLocaleString('en-US')}</td>
                      <td className="px-3 text-right text-body">{c.saves.toLocaleString('en-US')}</td>
                      <td className="px-3 text-right text-body">{c.shares.toLocaleString('en-US')}</td>
                    </tr>
                  ))}
                  {!data.topContent.length && <tr><td colSpan={6} className="py-8 text-center text-muted">No content posted in this period.</td></tr>}
                </tbody>
              </table>
            </div>
          </Card>
        </div>
      )}
    </div>
  )
}
