import { Link } from 'react-router-dom'
import { Button } from '@/components/ui'
import { LanguageSwitch, Logo } from './Layout'
import { useT } from '@/lib/i18n'
import { StoreBadges } from './StoreBadge'

function QrCode({ label }: { label: string }) {
  // Decorative QR-style pattern pointing to the app download page.
  const size = 25
  const cells: [number, number][] = []
  let seed = 7
  const rnd = () => ((seed = (seed * 9301 + 49297) % 233280) / 233280)
  for (let y = 0; y < size; y++) for (let x = 0; x < size; x++) {
    const inFinder = (x < 8 && y < 8) || (x > size - 9 && y < 8) || (x < 8 && y > size - 9)
    if (!inFinder && rnd() > 0.52) cells.push([x, y])
  }
  const finder = (x: number, y: number) => (
    <g key={`${x}-${y}`}>
      <rect x={x} y={y} width="7" height="7" fill="#000" />
      <rect x={x + 1} y={y + 1} width="5" height="5" fill="#fff" />
      <rect x={x + 2} y={y + 2} width="3" height="3" fill="#000" />
    </g>
  )
  return (
    <svg viewBox={`0 0 ${size} ${size}`} className="size-[150px]" shapeRendering="crispEdges" role="img" aria-label={label}>
      <rect width={size} height={size} fill="#fff" />
      {cells.map(([x, y]) => <rect key={`${x}-${y}`} x={x} y={y} width="1" height="1" fill="#000" />)}
      {finder(0, 0)}{finder(size - 7, 0)}{finder(0, size - 7)}
    </svg>
  )
}

export default function DownloadApp() {
  const t = useT()
  return (
    <div className="flex min-h-screen flex-col bg-white">
      <header className="mx-auto flex h-[82px] w-full max-w-[1440px] items-center justify-between px-5 md:px-[60px]">
        <Logo />
        <nav className="hidden gap-10 text-[15px] text-ink md:flex">
          <Link to="/">{t.nav.brands}</Link><Link to="/creators">{t.nav.creators}</Link><Link to="/pricing">{t.nav.pricing}</Link>
        </nav>
        <div className="flex items-center gap-3">
          <LanguageSwitch className="hidden sm:inline-flex" />
          <Button to="/login" variant="secondary">{t.nav.login}</Button>
          <Button to="/signup">{t.nav.getStarted}</Button>
        </div>
      </header>
      <main className="flex flex-1 flex-col items-center justify-center px-5 pb-24 text-center">
        <h1 className="text-[36px] tracking-[-0.035em] text-ink md:text-[52px]">{t.download.title}</h1>
        <p className="mt-4 text-base text-body">{t.download.sub}</p>
        <div className="mt-10"><QrCode label={t.download.qr} /></div>
        <StoreBadges className="mt-10 justify-center" />
        <p className="mt-10 text-[15px] text-body">{t.download.business} <Link to="/signup/business" className="link text-ink">{t.download.businessLink}</Link></p>
        <LanguageSwitch className="mt-8 sm:hidden" />
      </main>
    </div>
  )
}
