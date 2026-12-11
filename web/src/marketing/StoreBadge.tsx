import { cx } from '@/components/ui'

const STORES = {
  apple: { href: 'https://apps.apple.com', top: 'Download on the', name: 'App Store' },
  google: { href: 'https://play.google.com', top: 'GET IT ON', name: 'Google Play' },
} as const

/** App Store / Google Play download badge. `sm` matches the 40px badges used in page heroes and the footer. */
export function StoreBadge({ store, size = 'md', className }: { store: 'apple' | 'google'; size?: 'sm' | 'md'; className?: string }) {
  const s = STORES[store]
  const sm = size === 'sm'
  return (
    <a href={s.href} target="_blank" rel="noreferrer" aria-label={`${s.top} ${s.name}`}
      className={cx('flex items-center gap-2 rounded-lg bg-black text-white ring-1 ring-white/20 transition hover:-translate-y-px hover:bg-ink-2', sm ? 'h-10 px-3' : 'h-12 px-4', className)}>
      {store === 'apple' ? (
        <svg viewBox="0 0 24 24" className={sm ? 'size-5' : 'size-6'} fill="currentColor" aria-hidden><path d="M16.4 12.6c0-2.6 2.1-3.8 2.2-3.9-1.2-1.8-3.1-2-3.7-2-1.6-.2-3.1.9-3.9.9-.8 0-2-.9-3.4-.9-1.7 0-3.3 1-4.2 2.6-1.8 3.1-.5 7.7 1.3 10.2.9 1.2 1.9 2.6 3.2 2.6 1.3-.1 1.8-.8 3.3-.8 1.6 0 2 .8 3.4.8 1.4 0 2.3-1.3 3.1-2.5 1-1.4 1.4-2.8 1.4-2.9-.1 0-2.7-1-2.7-4.1zM13.9 5c.7-.9 1.2-2 1-3.2-1 .1-2.2.7-3 1.5-.6.7-1.2 1.9-1 3.1 1.1.1 2.3-.6 3-1.4z" /></svg>
      ) : (
        <svg viewBox="0 0 24 24" className={sm ? 'size-5' : 'size-6'} aria-hidden><path fill="#34A853" d="M3.6 2.3 13.4 12l-9.8 9.7c-.4-.2-.6-.6-.6-1.1V3.4c0-.5.2-.9.6-1.1z" /><path fill="#FBBC04" d="m17 8.4 3.2 1.8c.9.5.9 1.8 0 2.3L17 14.3 13.4 12z" /><path fill="#EA4335" d="M3.6 21.7 13.4 12l3.6 2.3-11.5 6.6c-.6.4-1.3.4-1.9.8z" /><path fill="#4285F4" d="M3.6 2.3c.6-.3 1.3-.3 1.9.1L17 9 13.4 12z" /></svg>
      )}
      <div className="text-left leading-tight">
        <div className={sm ? 'text-[9px]' : 'text-[10px]'}>{s.top}</div>
        <div className={cx('-mt-0.5 font-medium', sm ? 'text-[15px]' : 'text-[17px]')}>{s.name}</div>
      </div>
    </a>
  )
}

export function StoreBadges({ size = 'md', className }: { size?: 'sm' | 'md'; className?: string }) {
  return (
    <div className={cx('flex flex-wrap gap-3', className)}>
      <StoreBadge store="apple" size={size} />
      <StoreBadge store="google" size={size} />
    </div>
  )
}
