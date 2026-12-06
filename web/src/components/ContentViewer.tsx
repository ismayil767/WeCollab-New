import { useEffect, useState } from 'react'
import { createPortal } from 'react-dom'
import { ChevronLeft, ChevronRight, Info, Play, X } from 'lucide-react'
import type { ContentItem } from '@/lib/api'
import { fmt } from '@/lib/format'
import { instagramEmbed } from '@/marketing/reels'
import { Button } from './ui'

export type ViewerItem = { item: ContentItem; creator: { name: string; handle: string }; campaign: { name: string }; visitDate?: string }

/** Plays the self-hosted file when we have one, otherwise the Instagram embed for Instagram links. */
function MediaPreview({ c }: { c: ContentItem }) {
  const [playing, setPlaying] = useState(false)
  const embed = !c.mediaUrl && c.url ? instagramEmbed(c.url) : null
  const playable = !!c.mediaUrl || !!embed
  if (playing && embed) {
    return <iframe src={embed} title="Instagram post" className="aspect-[193/264] w-full rounded-lg border border-line bg-white" allow="autoplay; encrypted-media" />
  }
  if (playing && c.mediaUrl) {
    return <video src={c.mediaUrl} poster={c.thumbnailUrl} autoPlay controls playsInline className="aspect-[193/264] w-full rounded-lg bg-black object-cover" />
  }
  return (
    <button type="button" disabled={!playable} onClick={() => setPlaying(true)} aria-label="Play" className="group relative block aspect-[193/264] overflow-hidden rounded-lg bg-tint disabled:cursor-default">
      {c.thumbnailUrl && <img src={c.thumbnailUrl} alt="" className="size-full object-cover transition duration-500 group-hover:scale-105" />}
      {playable && <span className="absolute left-1/2 top-1/2 flex size-11 -translate-x-1/2 -translate-y-1/2 items-center justify-center rounded-full bg-white shadow transition group-hover:scale-110"><Play className="size-4 fill-ink text-ink" /></span>}
    </button>
  )
}

export default function ContentViewer({ items, index, onIndex, onClose }: { items: ViewerItem[]; index: number | null; onIndex: (i: number) => void; onClose: () => void }) {
  useEffect(() => {
    if (index === null) return
    const h = (e: KeyboardEvent) => {
      if (e.key === 'Escape') onClose()
      if (e.key === 'ArrowLeft' && index > 0) onIndex(index - 1)
      if (e.key === 'ArrowRight' && index < items.length - 1) onIndex(index + 1)
    }
    window.addEventListener('keydown', h)
    document.body.style.overflow = 'hidden'
    return () => { window.removeEventListener('keydown', h); document.body.style.overflow = '' }
  }, [index, items.length, onClose, onIndex])
  if (index === null || !items[index]) return null
  const { item: c, creator, campaign, visitDate } = items[index]
  const platform = c.platform === 'TikTok' ? 'TikTok · Video' : `Instagram · ${c.type}`
  const rows: [string, string][] = [
    ['Views', c.views.toLocaleString('en-US')],
    ['Reach', c.reach.toLocaleString('en-US')],
    ['Engagement rate', `${c.engagementRate}%`],
    ['Likes', c.likes.toLocaleString('en-US')],
    ['Comments', c.comments.toLocaleString('en-US')],
    ['Saves', c.saves.toLocaleString('en-US')],
    ['Shares', c.shares.toLocaleString('en-US')],
  ]
  if (c.type !== 'Story' && c.type !== 'Post') rows.push(['Avg watch time', `${c.avgWatchSeconds}s`])
  const download = async () => {
    const src = c.mediaUrl ?? c.thumbnailUrl
    if (!src) return
    const blob = await (await fetch(src)).blob()
    const a = document.createElement('a')
    a.href = URL.createObjectURL(blob)
    a.download = `${creator.handle}-${c.type.toLowerCase()}-${fmt.date(c.postedAt).replace(/ /g, '-')}.${blob.type.includes('png') ? 'png' : blob.type.includes('mp4') ? 'mp4' : 'jpg'}`
    a.click()
    URL.revokeObjectURL(a.href)
  }
  return createPortal(
    <div className="anim-fade fixed inset-0 z-50 bg-[#2a1a3e]/45" onMouseDown={(e) => e.target === e.currentTarget && onClose()}>
      <aside role="dialog" aria-modal="true" aria-label="Content details" className="anim-slide absolute inset-y-0 right-0 flex w-full max-w-[475px] flex-col bg-white shadow-2xl">
        <div className="flex items-center justify-between border-b border-line px-5 py-4">
          <div className="flex gap-2">
            <button disabled={index === 0} onClick={() => onIndex(index - 1)} aria-label="Previous" className="flex size-8 items-center justify-center rounded-md hover:bg-tint disabled:opacity-30"><ChevronLeft className="size-5" /></button>
            <button disabled={index === items.length - 1} onClick={() => onIndex(index + 1)} aria-label="Next" className="flex size-8 items-center justify-center rounded-md hover:bg-tint disabled:opacity-30"><ChevronRight className="size-5" /></button>
          </div>
          <button onClick={onClose} aria-label="Close" className="flex size-8 items-center justify-center rounded-md hover:bg-tint"><X className="size-5" /></button>
        </div>
        <div className="flex-1 overflow-y-auto px-5 py-8">
          <div className="grid grid-cols-[193px_1fr] gap-6">
            <MediaPreview key={c.id} c={c} />
            <dl className="space-y-4 pt-6">
              <div><dt className="text-[13px] text-muted">Campaign</dt><dd className="text-[15px] text-ink">{campaign.name}</dd></div>
              <div><dt className="text-[13px] text-muted">Creator</dt><dd className="text-[15px] text-ink">{fmt.shortName(creator.name)}</dd></div>
              <div><dt className="text-[13px] text-muted">Visit date</dt><dd className="text-[15px] text-ink">{fmt.date(visitDate ?? c.postedAt)}</dd></div>
              <div><dt className="text-[13px] text-muted">Platform</dt><dd className="text-[15px] text-ink">{platform}</dd></div>
            </dl>
          </div>
          <h3 className="mt-10 flex items-center gap-1.5 text-base text-ink">Performance <span title="Synced from the creator's connected account"><Info className="size-3.5 text-ink-3" /></span></h3>
          <dl className="mt-4">
            {rows.map(([k, v]) => (
              <div key={k} className="flex items-center justify-between border-b border-line py-2.5 last:border-0">
                <dt className="text-sm text-body">{k}</dt><dd className="text-[15px] text-ink">{v}</dd>
              </div>
            ))}
          </dl>
        </div>
        <div className="grid grid-cols-2 gap-3 px-5 py-5">
          <Button variant="secondary" size="lg" className="!text-base" onClick={() => c.url && window.open(c.url, '_blank', 'noopener')}>View on {c.platform}</Button>
          <Button size="lg" className="!text-base" onClick={() => void download()}>Download asset</Button>
        </div>
      </aside>
    </div>,
    document.body,
  )
}
