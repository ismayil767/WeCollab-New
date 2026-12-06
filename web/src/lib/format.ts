const MONTHS = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec']
const MONTHS_LONG = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December']
const DAYS = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
const DAYS_LONG = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday']

const d = (v: string | Date) => (typeof v === 'string' ? new Date(v) : v)
const pad = (n: number) => String(n).padStart(2, '0')

export const fmt = {
  /** 34.5k / 1.5M */
  compact(n: number): string {
    if (n >= 1_000_000) return `${+(n / 1_000_000).toFixed(1)}M`
    if (n >= 1000) return `${+(n / 1000).toFixed(1)}k`
    return String(n)
  },
  /** 08 Nov, 10:23 PM */
  stamp(v: string | Date) {
    const x = d(v)
    let h = x.getHours()
    const ap = h >= 12 ? 'PM' : 'AM'
    h = h % 12 || 12
    return `${pad(x.getDate())} ${MONTHS[x.getMonth()]}, ${pad(h)}:${pad(x.getMinutes())} ${ap}`
  },
  /** 8 Nov */
  dayMonth: (v: string | Date) => `${d(v).getDate()} ${MONTHS[d(v).getMonth()]}`,
  /** 15 Sep 2026 */
  date: (v: string | Date) => `${d(v).getDate()} ${MONTHS[d(v).getMonth()]} ${d(v).getFullYear()}`,
  /** 15 October 2026 */
  dateLong: (v: string | Date) => `${d(v).getDate()} ${MONTHS_LONG[d(v).getMonth()]} ${d(v).getFullYear()}`,
  /** 15 October */
  dayMonthLong: (v: string | Date) => `${d(v).getDate()} ${MONTHS_LONG[d(v).getMonth()]}`,
  /** Sat 14 Nov */
  dow: (v: string | Date) => `${DAYS[d(v).getDay()]} ${d(v).getDate()} ${MONTHS[d(v).getMonth()]}`,
  /** Saturday 14 Nov, 11:00 */
  visit: (v: string | Date) => `${DAYS_LONG[d(v).getDay()]} ${d(v).getDate()} ${MONTHS[d(v).getMonth()]}, ${pad(d(v).getHours())}:${pad(d(v).getMinutes())}`,
  /** Sat 14 Nov, 11:00 */
  visitShort: (v: string | Date) => `${DAYS[d(v).getDay()]} ${d(v).getDate()} ${MONTHS[d(v).getMonth()]}, ${pad(d(v).getHours())}:${pad(d(v).getMinutes())}`,
  time: (v: string | Date) => `${pad(d(v).getHours())}:${pad(d(v).getMinutes())}`,
  monthYear: (v: Date) => `${MONTHS_LONG[v.getMonth()]} ${v.getFullYear()}`,
  /** Jan 4, 2026 */
  blog: (v: string | Date) => `${MONTHS[d(v).getMonth()]} ${d(v).getDate()}, ${d(v).getFullYear()}`,
  /** "2 days ago" */
  ago(v: string | Date) {
    const s = (Date.now() - d(v).getTime()) / 1000
    if (s < 60) return 'just now'
    const m = s / 60, h = m / 60, day = h / 24, mo = day / 30
    if (m < 60) return `${Math.floor(m)} min ago`
    if (h < 24) return `${Math.floor(h)} hour${Math.floor(h) > 1 ? 's' : ''} ago`
    if (day < 30) return `${Math.floor(day)} day${Math.floor(day) > 1 ? 's' : ''} ago`
    return `${Math.floor(mo)} month${Math.floor(mo) > 1 ? 's' : ''} ago`
  },
  daysLeft(v: string | Date) {
    return Math.max(0, Math.ceil((d(v).getTime() - Date.now()) / 86_400_000))
  },
  /** 3-10 November */
  range(a?: string, b?: string) {
    if (!a) return '—'
    const x = d(a)
    if (!b) return `From ${x.getDate()} ${MONTHS_LONG[x.getMonth()]} · Ongoing`
    const y = d(b)
    if (x.getMonth() === y.getMonth()) return `${x.getDate()}-${y.getDate()} ${MONTHS_LONG[y.getMonth()]}`
    return `${x.getDate()} ${MONTHS[x.getMonth()]} - ${y.getDate()} ${MONTHS[y.getMonth()]}`
  },
  initials: (first?: string, last?: string) => `${(first ?? '').charAt(0)}${(last ?? '').charAt(0)}`.toUpperCase() || '·',
  nameInitials: (name: string) => name.split(' ').map((p) => p[0]).slice(0, 2).join('').toUpperCase(),
  shortName: (name: string) => { const [a, b] = name.split(' '); return b ? `${a} ${b[0]}.` : a },
  pct: (n: number) => `${String(Math.round(n * 10) / 10).replace('.', ',')}%`,
}

export { MONTHS, MONTHS_LONG, DAYS, DAYS_LONG }

export function deliverableLabel(type: string, count: number) {
  const map: Record<string, [string, string]> = {
    instagram_reel: ['Reel', 'Reels'],
    instagram_story: ['Story', 'Stories'],
    instagram_post: ['Post', 'Posts'],
    tiktok_video: ['TikTok', 'TikToks'],
  }
  const [one, many] = map[type] ?? [type, type]
  return `${count} ${count === 1 ? one : many}`
}

export function deliverablesSummary(list?: { type: string; count: number }[], handles?: string[]) {
  if (!list?.length) return '—'
  const parts = list.map((x) => deliverableLabel(x.type, x.count))
  const joined = parts.length > 1 ? `${parts.slice(0, -1).join(', ')} and ${parts.at(-1)}` : parts[0]
  return handles?.length ? `${joined}, tag ${handles[0]}` : joined
}
