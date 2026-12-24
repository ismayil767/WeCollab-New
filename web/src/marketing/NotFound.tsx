import { Button } from '@/components/ui'
import { useT } from '@/lib/i18n'

export function BrokenPageIllustration() {
  return (
    <svg viewBox="0 0 200 140" className="h-[140px] w-[200px]" fill="none" aria-hidden>
      <ellipse cx="100" cy="128" rx="72" ry="6" fill="#EFEBF4" />
      <g stroke="#B9B1C6" strokeWidth="2" strokeLinejoin="round">
        <path d="M42 30 L96 24 L92 50 L100 60 L94 92 L48 98 Z" fill="#fff" />
        <path d="M106 22 L156 28 L152 96 L104 92 L110 62 L102 50 Z" fill="#fff" />
      </g>
      <rect x="54" y="50" width="34" height="12" rx="2" fill="#E3DEEA" transform="rotate(-5 54 50)" />
      <rect x="114" y="46" width="30" height="12" rx="2" fill="#E3DEEA" transform="rotate(4 114 46)" />
      <path d="M54 72 L84 69 M56 80 L80 78" stroke="#B9B1C6" strokeWidth="2" strokeLinecap="round" />
      <path d="M118 70 L132 71" stroke="#B9B1C6" strokeWidth="2" strokeLinecap="round" />
      <circle cx="54" cy="36" r="1.6" fill="#B9B1C6" /><circle cx="60" cy="35.5" r="1.6" fill="#B9B1C6" /><circle cx="66" cy="35" r="1.6" fill="#B9B1C6" />
      <path d="M100 52 l2 5 5 2 -5 2 -2 5 -2 -5 -5 -2 5 -2z" fill="#F7B844" />
      <path d="M28 40 l1.5 3.5 3.5 1.5 -3.5 1.5 -1.5 3.5 -1.5 -3.5 -3.5 -1.5 3.5 -1.5z" fill="#F7B844" />
      <path d="M172 34 l2 4.5 4.5 2 -4.5 2 -2 4.5 -2 -4.5 -4.5 -2 4.5 -2z" fill="#F7B844" />
      <circle cx="152" cy="10" r="3" fill="#DCD6E4" /><circle cx="18" cy="104" r="3" fill="#DCD6E4" /><circle cx="184" cy="110" r="3.5" fill="#DCD6E4" />
    </svg>
  )
}

export default function NotFound({ embedded }: { embedded?: boolean }) {
  const t = useT()
  return (
    <div className={`flex flex-col items-center justify-center px-5 text-center ${embedded ? 'py-32' : 'min-h-screen'}`}>
      <BrokenPageIllustration />
      <h1 className="mt-8 text-[40px] tracking-[-0.035em] text-ink md:text-[52px]">{t.notFound.title}</h1>
      <p className="mt-3 text-base text-body">{t.notFound.sub}</p>
      <Button to="/" className="mt-8">{t.notFound.back}</Button>
    </div>
  )
}
