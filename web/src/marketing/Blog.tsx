import { useState } from 'react'
import { Button, PageLoader } from '@/components/ui'
import { Newsletter } from './Layout'
import { useI18n } from '@/lib/i18n'
import { Container, FeaturedPost, PostCard, PostRow, useBlog } from './sections'

export default function Blog() {
  const { lang, t } = useI18n()
  const { data, isLoading } = useBlog()
  const [shown, setShown] = useState(4)
  if (isLoading || !data) return <PageLoader />
  const [featured, ...rest] = data
  const grid = rest.slice(0, 6)
  const list = [...rest, ...rest].slice(0, shown)
  return (
    <Container className="py-16 md:py-[90px]">
      <h1 className="text-[40px] tracking-[-0.035em] text-ink md:text-[52px]">{t.blog.posts}</h1>
      {lang !== 'en' && <p className="mt-3 text-sm text-body">{t.blog.englishOnly}</p>}
      {featured && <FeaturedPost post={featured} className="mt-10 md:mt-12 md:max-w-[1080px]" />}
      <div className="mt-16 grid gap-x-8 gap-y-12 sm:grid-cols-2 lg:grid-cols-3">
        {grid.map((p) => <PostCard key={p.slug} post={p} />)}
      </div>
      <div className="mt-16 grid gap-10 lg:grid-cols-[1fr_320px] lg:gap-20">
        <div>
          {list.map((p, i) => <PostRow key={`${p.slug}-${i}`} post={p} />)}
          {shown < rest.length * 2 && (
            <Button block className="mt-8" onClick={() => setShown((s) => s + 4)}>{t.blog.loadMore}</Button>
          )}
        </div>
        <aside className="self-start rounded-lg bg-soft p-5">
          <Newsletter dark={false} />
        </aside>
      </div>
    </Container>
  )
}
