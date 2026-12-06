import axios, { AxiosError } from 'axios'

const TOKEN_KEY = 'wc_token'

export const api = axios.create({ baseURL: '/api' })

api.interceptors.request.use((config) => {
  const token = localStorage.getItem(TOKEN_KEY)
  if (token) config.headers.Authorization = `Bearer ${token}`
  return config
})

api.interceptors.response.use(
  (r) => r,
  (err: AxiosError) => {
    if (err.response?.status === 401 && localStorage.getItem(TOKEN_KEY) && !err.config?.url?.startsWith('/auth/login')) {
      localStorage.removeItem(TOKEN_KEY)
      if (location.pathname.startsWith('/app')) location.href = '/login'
    }
    return Promise.reject(err)
  },
)

export const tokenStore = {
  get: () => localStorage.getItem(TOKEN_KEY),
  set: (t: string) => localStorage.setItem(TOKEN_KEY, t),
  clear: () => localStorage.removeItem(TOKEN_KEY),
}

export function errorMessage(e: unknown, fallback = 'Something went wrong'): string {
  if (axios.isAxiosError(e)) {
    const data = e.response?.data as { message?: string; title?: string } | undefined
    return data?.message ?? data?.title ?? fallback
  }
  return fallback
}

export function errorCode(e: unknown): string | undefined {
  if (axios.isAxiosError(e)) return (e.response?.data as { code?: string } | undefined)?.code
  return undefined
}

export async function upload(file: File): Promise<string> {
  const fd = new FormData()
  fd.append('file', file)
  const { data } = await api.post<{ url: string }>('/uploads', fd)
  return data.url
}

// ---- Types ----
export type Provider = 'google' | 'apple' | 'instagram'

export type LandingReel = { id: string; handle: string; avatarUrl?: string; posterUrl: string; videoUrl?: string; instagramUrl?: string; venue?: string; views: number }

export type User = {
  id: string
  email: string
  firstName: string
  lastName: string
  phone?: string
  avatarUrl?: string
  language: string
  emailVerified: boolean
  logins: { provider: Provider; email?: string; username?: string }[]
  receiveCreatorOffers: boolean
  hasPassword: boolean
  role: string
  updatedAt: string
}

export type Business = {
  id: string
  name: string
  about?: string
  category?: string
  logoUrl?: string
  coverUrl?: string
  website?: string
  googleMapsUrl?: string
  instagram?: string
  tikTok?: string
  heardFrom?: string
  onboardingDismissed: boolean
  createdAt: string
  updatedAt: string
}

export type OpeningHour = { day: string; open: string; close: string; closed?: boolean; excluded?: boolean }

export type Location = {
  id: string
  name: string
  email?: string
  address: string
  city: string
  postcode?: string
  phone?: string
  lat?: number
  lng?: number
  isPrimary: boolean
  openingHours: OpeningHour[]
}

export type Tier = { minFollowers: number; maxFollowers: number; guests: number; offer: string }
export type PlatformOffer = { enabled: boolean; description: string; tiers: Tier[]; peopleCovered: number }
export type Deliverable = { type: string; count: number; notes: string }

export type CampaignConfig = {
  media: string[]
  categories: string[]
  ageRestriction: string
  dietary: string[]
  requirePhone: boolean
  mustVisit: boolean
  instagram: PlatformOffer
  tiktok: PlatformOffer
  deliverables: Deliverable[]
  handles: string[]
  ongoing: boolean
  visibleBeforeStart: boolean
  noticeDays: number
  availableDays: string[]
  bookingLimit: { enabled: boolean; count: number; period: string; notes: string }
  approval: 'manual' | 'auto'
  locationIds: string[]
}

export type CampaignStatus = 'Draft' | 'Scheduled' | 'Active' | 'Completed'

export type Campaign = {
  id: string
  name: string
  details: string
  status: CampaignStatus
  type: 'Paid' | 'Barter' | 'Hybrid'
  offerSummary?: string
  creatorsNeeded: number
  startDate?: string
  endDate?: string
  applicationDeadline?: string
  coverUrl?: string
  config: Partial<CampaignConfig>
  createdAt: string
  updatedAt: string
  publishedAt?: string
  applications: number
  accepted: number
}

export type BookingStatus = 'Applied' | 'Declined' | 'Upcoming' | 'InProgress' | 'Completed' | 'Archived' | 'Cancelled' | 'Expired' | 'NoShow'

export type BookingSummary = {
  id: string
  status: BookingStatus
  appliedAt: string
  expiresAt: string
  visitAt?: string
  guests: number
  completedAt?: string
  contentDueAt?: string
  needsConfirmation: boolean
  rating?: number
  creatorFeedback?: string
  declineReason?: string
  cancelledBy?: string
  cancelReason?: string
  closedAt?: string
  invited: boolean
  reportReason?: string
  creator: { id: string; name: string; handle: string; avatarUrl?: string; followers: number }
  campaign: { id: string; name: string; offerSummary?: string; type: string }
  location?: { id: string; name: string; address: string }
  deliverablesDone: number
  deliverablesTotal: number
}

export type Dist = { label: string; value: number }

export type Creator = {
  id: string
  name: string
  handle: string
  avatarUrl?: string
  bio?: string
  city: string
  verified: boolean
  followers: number
  reach30d: number
  avgViews: number
  engagementRate: number
  instagram?: string
  tikTok?: string
  categories: string
  menPercent: number
  age: Dist[]
  location: Dist[]
  collabsCompleted: number
  collabsCancelled: number
  noShows: number
  rating: number
}

export type ContentItem = {
  id: string
  bookingId: string
  type: 'Reel' | 'Story' | 'Post' | 'Video'
  platform: 'Instagram' | 'TikTok'
  url?: string
  thumbnailUrl?: string
  mediaUrl?: string
  views: number
  reach: number
  likes: number
  comments: number
  saves: number
  shares: number
  avgWatchSeconds: number
  postedAt: string
  engagementRate: number
}

export type HistoryRow = { id: string; campaign: string; visitAt?: string; status: string; content: string }

export type BookingEvent = { id: string; kind: string; title: string; subtitle?: string; at: string }

export type BookingDetail = Omit<BookingSummary, 'creator' | 'campaign' | 'deliverablesDone'> & {
  message?: string
  suggestedSlots: string[]
  proposedSlots: string[]
  proposalNote?: string
  declineNote?: string
  acceptNote?: string
  acceptedAt?: string
  visitedAt?: string
  feedback?: string
  feedbackBy?: string
  feedbackAt?: string
  creatorFeedbackTags: string[]
  creatorFeedbackAt?: string
  reportNote?: string
  inviteNote?: string
  blocked: boolean
  creator: Creator
  campaign: Campaign
  location?: { id: string; name: string; address: string; city: string }
  events: BookingEvent[]
  content: ContentItem[]
  collabsWithYou: HistoryRow[]
  otherCollabs: HistoryRow[]
}

export type Subscription = {
  id: string
  plan: string
  price: number
  currency: string
  interval: 'month' | 'year'
  status: 'Trial' | 'Active' | 'Cancelled' | 'PastDue'
  startedAt: string
  renewsAt: string
  cancelledAt?: string
  cardBrand?: string
  cardLast4?: string
  cardExpiry?: string
  billingEmail?: string
  companyName?: string
  taxId?: string
  billingAddress?: string
  invoices: { id: string; number: string; amount: number; status: string; issuedAt: string; description: string }[]
}

export type BlogPostSummary = {
  slug: string
  title: string
  excerpt: string
  category: string
  coverUrl?: string
  author: string
  authorAvatarUrl?: string
  readMinutes: number
  featured?: boolean
  publishedAt: string
}
