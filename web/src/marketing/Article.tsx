import { Link, useParams } from 'react-router-dom'
import { useQuery } from '@tanstack/react-query'
import { ChevronLeft, Link2 } from 'lucide-react'
import { api, type BlogPostSummary } from '@/lib/api'
import { fmt } from '@/lib/format'
import { Avatar, Badge, Button, PageLoader, useToast } from '@/components/ui'
import { Container, PostCard } from './sections'
import NotFound from './NotFound'
import { useT } from '@/lib/i18n'

type Post = BlogPostSummary & { body: string }

/** Minimal markdown renderer for seeded article bodies (headings, paragraphs, quotes). */
function Markdown({ text }: { text: string }) {
  const blocks = text.trim().split(/\n\s*\n/)
  return (
    <>
      {blocks.map((b, i) => {
        const t = b.trim()
        if (t.startsWith('## ')) return <h2 key={i}>{t.slice(3)}</h2>
        if (t.startsWith('### ')) return <h3 key={i}>{t.slice(4)}</h3>
        if (t.startsWith('> ')) return <blockquote key={i}>{t.slice(2)}</blockquote>
        if (t.startsWith('- ')) return <ul key={i}>{t.split('\n').map((l, k) => <li key={k}>{l.replace(/^- /, '')}</li>)}</ul>
        return <p key={i}>{t}</p>
      })}
    </>
  )
}

function XIcon() {
  return <svg viewBox="0 0 24 24" className="size-4" fill="currentColor" aria-hidden><path d="M17.8 3h3.1l-6.8 7.7L22 21h-6.2l-4.9-6.3L5.3 21H2.2l7.2-8.3L2 3h6.4l4.4 5.8zm-1.1 16.2h1.7L7.4 4.7H5.6z" /></svg>
}
function Linkedin({ className }: { className?: string }) {
  return <svg viewBox="0 0 24 24" className={className} fill="currentColor" aria-hidden><path d="M4.98 3.5a2.5 2.5 0 1 1 0 5 2.5 2.5 0 0 1 0-5zM3 9h4v12H3zm7 0h3.8v1.7h.1c.5-1 1.8-2 3.8-2 4 0 4.8 2.6 4.8 6V21h-4v-5.6c0-1.3 0-3-1.9-3s-2.2 1.5-2.2 2.9V21h-4z" /></svg>
}
function Facebook({ className }: { className?: string }) {
  return <svg viewBox="0 0 24 24" className={className} fill="currentColor" aria-hidden><path d="M14 8V6.2c0-.8.2-1.2 1.4-1.2H17V2h-2.6C11.3 2 10 3.5 10 6v2H8v3h2v11h4V11h2.7l.3-3z" /></svg>
}

export default function Article() {
  const { slug } = useParams()
  const toast = useToast()
  const t = useT()
  const { data, isLoading, isError } = useQuery({
    queryKey: ['blog', slug],
    queryFn: async () => (await api.get<{ post: Post; related: BlogPostSummary[] }>(`/public/blog/${slug}`)).data,
  })
  if (isLoading) return <PageLoader />
  if (isError || !data) return <NotFound embedded />
  const { post, related } = data
  const url = encodeURIComponent(location.href)
  const [intro, ...restBlocks] = post.body.trim().split(/\n\s*\n/)
  const mid = Math.ceil(restBlocks.length / 2)
  return (
    <>
      <Container className="pt-12 md:pt-[70px]">
        <Link to="/blog" className="inline-flex items-center gap-2 text-sm text-ink hover:text-accent"><ChevronLeft className="size-4" />{t.blog.back}</Link>
        <Badge className="mt-10 block w-fit uppercase">{post.category}</Badge>
        <h1 className="mt-4 max-w-[760px] text-[36px] leading-[1.15] tracking-[-0.035em] text-ink md:text-[52px]">{post.title}</h1>
        <p className="mt-5 text-[15px] text-body">{post.excerpt}</p>
        <img src={post.coverUrl} alt="" className="mt-10 aspect-[1320/440] w-full rounded-lg object-cover" />
        <div className="mt-8 flex flex-wrap items-center justify-between gap-6 border-b border-line pb-8">
          <div className="flex flex-wrap gap-10 text-sm">
            <div className="flex items-center gap-3">
              <Avatar src={post.authorAvatarUrl} name={post.author} size={44} />
              <div><div className="text-ink">{t.blog.writtenBy}</div><div className="text-muted">{post.author}</div></div>
            </div>
            <div><div className="text-ink">{t.blog.publishedOn}</div><div className="text-muted">{fmt.dateLong(post.publishedAt)}</div></div>
            <div><div className="text-ink">{t.blog.readTime}</div><div className="text-muted">{post.readMinutes} {t.blog.min}</div></div>
          </div>
          <div className="flex items-center gap-4 text-ink">
            <button aria-label={t.blog.copyLink} onClick={() => { void navigator.clipboard.writeText(location.href); toast(t.blog.linkCopied) }}><Link2 className="size-4" /></button>
            <a aria-label="Share on LinkedIn" href={`https://www.linkedin.com/sharing/share-offsite/?url=${url}`} target="_blank" rel="noreferrer"><Linkedin className="size-4" /></a>
            <a aria-label="Share on X" href={`https://x.com/intent/tweet?url=${url}`} target="_blank" rel="noreferrer"><XIcon /></a>
            <a aria-label="Share on Facebook" href={`https://www.facebook.com/sharer/sharer.php?u=${url}`} target="_blank" rel="noreferrer"><Facebook className="size-4" /></a>
          </div>
        </div>
      </Container>
      <article className="prose-article mx-auto max-w-[880px] px-5 py-16 md:py-20">
        <Markdown text={intro} />
        <Markdown text={restBlocks.slice(0, mid).join('\n\n')} />
        <figure className="my-12">
          <img src="/img/misc/testimonial-1.jpg" alt="" className="aspect-[16/8] w-full rounded object-cover" />
          <figcaption className="mt-3 border-l-2 border-accent pl-2 text-[13px] text-body">{t.blog.caption}</figcaption>
        </figure>
        <Markdown text={restBlocks.slice(mid).join('\n\n')} />
      </article>
      {related.length > 0 && (
        <section className="bg-soft py-20 md:py-[100px]">
          <Container>
            <div className="mb-10 flex items-center justify-between">
              <h2 className="text-[32px] tracking-[-0.03em] text-ink md:text-[44px]">{t.blog.keepReading}</h2>
              <Button to="/blog" variant="secondary">{t.blog.viewAll}</Button>
            </div>
            <div className="grid gap-8 sm:grid-cols-2 lg:grid-cols-3">{related.map((p) => <PostCard key={p.slug} post={p} />)}</div>
          </Container>
        </section>
      )}
    </>
  )
}
