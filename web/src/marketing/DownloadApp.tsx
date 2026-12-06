import { Link } from 'react-router-dom'
import { Button } from '@/components/ui'
import { Logo } from './Layout'

function QrCode() {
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
    <svg viewBox={`0 0 ${size} ${size}`} className="size-[150px]" shapeRendering="crispEdges" role="img" aria-label="QR code to download the WeCollab app">
      <rect width={size} height={size} fill="#fff" />
      {cells.map(([x, y]) => <rect key={`${x}-${y}`} x={x} y={y} width="1" height="1" fill="#000" />)}
      {finder(0, 0)}{finder(size - 7, 0)}{finder(0, size - 7)}
    </svg>
  )
}

function StoreBadge({ store }: { store: 'apple' | 'google' }) {
  return (
    <a href={store === 'apple' ? 'https://apps.apple.com' : 'https://play.google.com'} target="_blank" rel="noreferrer" className="flex h-12 items-center gap-2 rounded-lg bg-black px-4 text-white">
      {store === 'apple' ? (
        <svg viewBox="0 0 24 24" className="size-6" fill="currentColor" aria-hidden><path d="M16.4 12.6c0-2.6 2.1-3.8 2.2-3.9-1.2-1.8-3.1-2-3.7-2-1.6-.2-3.1.9-3.9.9-.8 0-2-.9-3.4-.9-1.7 0-3.3 1-4.2 2.6-1.8 3.1-.5 7.7 1.3 10.2.9 1.2 1.9 2.6 3.2 2.6 1.3-.1 1.8-.8 3.3-.8 1.6 0 2 .8 3.4.8 1.4 0 2.3-1.3 3.1-2.5 1-1.4 1.4-2.8 1.4-2.9-.1 0-2.7-1-2.7-4.1zM13.9 5c.7-.9 1.2-2 1-3.2-1 .1-2.2.7-3 1.5-.6.7-1.2 1.9-1 3.1 1.1.1 2.3-.6 3-1.4z" /></svg>
      ) : (
        <svg viewBox="0 0 24 24" className="size-6" aria-hidden><path fill="#34A853" d="M3.6 2.3 13.4 12l-9.8 9.7c-.4-.2-.6-.6-.6-1.1V3.4c0-.5.2-.9.6-1.1z" /><path fill="#FBBC04" d="m17 8.4 3.2 1.8c.9.5.9 1.8 0 2.3L17 14.3 13.4 12z" /><path fill="#EA4335" d="M3.6 21.7 13.4 12l3.6 2.3-11.5 6.6c-.6.4-1.3.4-1.9.8z" /><path fill="#4285F4" d="M3.6 2.3c.6-.3 1.3-.3 1.9.1L17 9 13.4 12z" /></svg>
      )}
      <div className="leading-tight">
        <div className="text-[10px]">{store === 'apple' ? 'Download on the' : 'GET IT ON'}</div>
        <div className="text-[17px] font-medium -mt-0.5">{store === 'apple' ? 'App Store' : 'Google Play'}</div>
      </div>
    </a>
  )
}

export default function DownloadApp() {
  return (
    <div className="flex min-h-screen flex-col bg-white">
      <header className="mx-auto flex h-[82px] w-full max-w-[1440px] items-center justify-between px-5 md:px-[60px]">
        <Logo />
        <nav className="hidden gap-10 text-[15px] text-ink md:flex">
          <Link to="/">For Brands</Link><Link to="/creators">For Creators</Link><Link to="/pricing">Pricing</Link>
        </nav>
        <div className="flex gap-3">
          <Button to="/login" variant="secondary">Log in</Button>
          <Button to="/signup">Get started</Button>
        </div>
      </header>
      <main className="flex flex-1 flex-col items-center justify-center px-5 pb-24 text-center">
        <h1 className="text-[36px] tracking-[-0.035em] text-ink md:text-[52px]">Get the WeCollab app</h1>
        <p className="mt-4 text-base text-body">Scan the QR code or download it from the App Store or Google Play.</p>
        <div className="mt-10"><QrCode /></div>
        <div className="mt-10 flex flex-wrap justify-center gap-3">
          <StoreBadge store="apple" />
          <StoreBadge store="google" />
        </div>
        <p className="mt-10 text-[15px] text-body">Are you a business owner? <Link to="/signup/business" className="link text-ink">Sign up here</Link></p>
      </main>
    </div>
  )
}
