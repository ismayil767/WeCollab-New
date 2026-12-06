import { useEffect, useState } from 'react'
import { ArrowUp } from 'lucide-react'
import { cx } from './ui'

/** Floating button that appears after scrolling down and smoothly returns to the top. */
export default function ScrollToTop({ threshold = 500 }: { threshold?: number }) {
  const [visible, setVisible] = useState(false)
  useEffect(() => {
    const onScroll = () => setVisible(window.scrollY > threshold)
    onScroll()
    window.addEventListener('scroll', onScroll, { passive: true })
    return () => window.removeEventListener('scroll', onScroll)
  }, [threshold])
  return (
    <button
      type="button"
      aria-label="Scroll to top"
      tabIndex={visible ? 0 : -1}
      onClick={() => window.scrollTo({ top: 0, behavior: 'smooth' })}
      className={cx(
        'group fixed bottom-6 right-6 z-40 flex size-12 items-center justify-center rounded-full bg-primary text-ink shadow-[0_12px_28px_-10px_rgba(42,26,62,.45)] transition-all duration-300 hover:-translate-y-1 hover:bg-primary-hover md:bottom-8 md:right-8',
        visible ? 'translate-y-0 opacity-100' : 'pointer-events-none translate-y-4 opacity-0',
      )}
    >
      <ArrowUp className="size-5 transition-transform group-hover:-translate-y-0.5" />
    </button>
  )
}
