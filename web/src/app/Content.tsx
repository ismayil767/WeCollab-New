import { useState } from 'react'
import { useQuery } from '@tanstack/react-query'
import { Eye, Image as ImageIcon } from 'lucide-react'
import { api, type Campaign, type ContentItem } from '@/lib/api'
import { fmt } from '@/lib/format'
import { Button, Card, MenuItem, PageLoader } from '@/components/ui'
import ContentViewer, { type ViewerItem } from '@/components/ContentViewer'
import { PageHeader } from './Layout'
import { EmptyInbox } from './Campaigns'
import { FilterButton } from './Reports'
import { typeLabel } from './bookings/parts'

type Row = { item: ContentItem; creator: { id: string; name: string; handle: string; avatarUrl?: string }; campaign: { id: string; name: string }; visitDate?: string }

const TYPES = [{ v: '', l: 'All types' }, { v: 'Reel', l: 'Reels' }, { v: 'Story', l: 'Stories' }, { v: 'Post', l: 'Posts' }, { v: 'Video', l: 'TikTok videos' }]
const TIMES = [{ v: 0, l: 'All time' }, { v: 7, l: 'Last 7 days' }, { v: 30, l: 'Last 30 days' }, { v: 90, l: 'Last 90 days' }]

export default function Content() {
  const [campaignId, setCampaignId] = useState<string | null>(null)
  const [type, setType] = useState('')
  const [days, setDays] = useState(0)
  const [viewer, setViewer] = useState<number | null>(null)
  const { data: campaigns } = useQuery({ queryKey: ['campaigns'], queryFn: async () => (await api.get<{ items: Campaign[] }>('/campaigns')).data })
  const { data, isLoading } = useQuery({
    queryKey: ['content', campaignId, type, days],
    queryFn: async () => (await api.get<Row[]>('/content', { params: { campaignId: campaignId ?? undefined, type: type || undefined, days: days || undefined } })).data,
  })
  const items: ViewerItem[] = (data ?? []).map((r) => ({ item: r.item, creator: r.creator, campaign: r.campaign, visitDate: r.visitDate }))
  const filtered = campaignId || type || days

  return (
    <div className="mx-auto max-w-[1100px]">
      <PageHeader
        title="Content"
        sub="All your creator content in one place."
        right={
          <div className="flex flex-wrap gap-3">
            <FilterButton label={campaigns?.items.find((c) => c.id === campaignId)?.name ?? 'All campaigns'}>
              {(close) => (
                <>
                  <MenuItem onClick={() => { close(); setCampaignId(null) }}>All campaigns</MenuItem>
                  {campaigns?.items.filter((c) => c.status !== 'Draft').map((c) => <MenuItem key={c.id} onClick={() => { close(); setCampaignId(c.id) }}>{c.name}</MenuItem>)}
                </>
              )}
            </FilterButton>
            <FilterButton label={TYPES.find((t) => t.v === type)!.l}>{(close) => TYPES.map((t) => <MenuItem key={t.v} onClick={() => { close(); setType(t.v) }}>{t.l}</MenuItem>)}</FilterButton>
            <FilterButton label={TIMES.find((t) => t.v === days)!.l}>{(close) => TIMES.map((t) => <MenuItem key={t.v} onClick={() => { close(); setDays(t.v) }}>{t.l}</MenuItem>)}</FilterButton>
          </div>
        }
      />
      {isLoading ? <PageLoader /> : !data?.length ? (
        <Card className="flex flex-col items-center px-6 py-12 text-center">
          <EmptyInbox />
          <h3 className="mt-6 text-xl text-ink">{filtered ? 'No content matches these filters' : 'No content yet'}</h3>
          <p className="mt-1 text-[15px] text-body">{filtered ? 'Try a different campaign, type or period.' : 'Approved content from creators appears here'}</p>
          {filtered
            ? <Button className="mt-6" variant="secondary" onClick={() => { setCampaignId(null); setType(''); setDays(0) }}>Clear filters</Button>
            : <Button to="/app/campaigns/new" className="mt-6">New campaign</Button>}
        </Card>
      ) : (
        <div className="grid grid-cols-2 gap-x-5 gap-y-8 sm:grid-cols-3 lg:grid-cols-5">
          {data.map((r, i) => (
            <button key={r.item.id} onClick={() => setViewer(i)} className="group text-left transition duration-300 hover:-translate-y-1">
              <div className="relative aspect-[193/256] overflow-hidden rounded-lg border border-line bg-tint transition-shadow duration-300 group-hover:shadow-[0_18px_36px_-18px_rgba(42,26,62,.4)]">
                {r.item.thumbnailUrl ? <img src={r.item.thumbnailUrl} alt="" loading="lazy" className="size-full object-cover transition duration-300 group-hover:scale-[1.03]" /> : <div className="flex size-full items-center justify-center"><ImageIcon className="size-5 text-ink-3" /></div>}
                <span className="absolute left-3 top-3 flex items-center gap-1 rounded-full bg-white/90 px-2 py-0.5 text-[11px] text-ink"><Eye className="size-3" />{fmt.compact(r.item.views)}</span>
              </div>
              <div className="mt-3 text-[17px] text-ink">{fmt.shortName(r.creator.name)}</div>
              <div className="text-[13px] text-muted">{typeLabel(r.item)} · {r.campaign.name}</div>
            </button>
          ))}
        </div>
      )}
      <ContentViewer items={items} index={viewer} onIndex={setViewer} onClose={() => setViewer(null)} />
    </div>
  )
}
