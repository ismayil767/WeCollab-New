import { lazy, Suspense, useEffect, type ReactNode } from 'react'
import { Navigate, Route, Routes, useLocation } from 'react-router-dom'
import { useAuth } from '@/lib/auth'
import { PageLoader } from '@/components/ui'
import MarketingLayout from '@/marketing/Layout'
import Home from '@/marketing/Home'

const Pricing = lazy(() => import('@/marketing/Pricing'))
const ForCreators = lazy(() => import('@/marketing/ForCreators'))
const Blog = lazy(() => import('@/marketing/Blog'))
const Article = lazy(() => import('@/marketing/Article'))
const Legal = lazy(() => import('@/marketing/Legal'))
const DownloadApp = lazy(() => import('@/marketing/DownloadApp'))
const NotFound = lazy(() => import('@/marketing/NotFound'))

const Login = lazy(() => import('@/auth/Login'))
const SignupFork = lazy(() => import('@/auth/SignupFork'))
const Signup = lazy(() => import('@/auth/Signup'))
const Onboarding = lazy(() => import('@/auth/Onboarding'))
const Forgot = lazy(() => import('@/auth/Forgot'))
const OAuthCallback = lazy(() => import('@/auth/OAuth').then((m) => ({ default: m.OAuthCallback })))
const DevConsent = lazy(() => import('@/auth/OAuth').then((m) => ({ default: m.DevConsent })))

const AppLayout = lazy(() => import('@/app/Layout'))
const Campaigns = lazy(() => import('@/app/Campaigns'))
const CampaignEditor = lazy(() => import('@/app/CampaignEditor'))
const Bookings = lazy(() => import('@/app/Bookings'))
const Reports = lazy(() => import('@/app/Reports'))
const Content = lazy(() => import('@/app/Content'))
const Profile = lazy(() => import('@/app/Profile'))
const Settings = lazy(() => import('@/app/Settings'))
const Support = lazy(() => import('@/app/Support'))

function ScrollTop() {
  const { pathname } = useLocation()
  useEffect(() => { window.scrollTo(0, 0) }, [pathname])
  return null
}

function RequireAuth({ children }: { children: ReactNode }) {
  const { user, loading } = useAuth()
  const loc = useLocation()
  if (loading) return <PageLoader />
  if (!user) return <Navigate to="/login" replace state={{ from: loc.pathname }} />
  if (!user.emailVerified) return <Navigate to="/signup/verify" replace />
  return <>{children}</>
}

function GuestOnly({ children }: { children: ReactNode }) {
  const { user, loading } = useAuth()
  if (loading) return <PageLoader />
  if (user?.emailVerified) return <Navigate to="/app/campaigns" replace />
  return <>{children}</>
}

export default function App() {
  return (
    <>
      <ScrollTop />
      <Suspense fallback={<PageLoader />}>
        <Routes>
          <Route element={<MarketingLayout />}>
            <Route index element={<Home />} />
            <Route path="pricing" element={<Pricing />} />
            <Route path="creators" element={<ForCreators />} />
            <Route path="blog" element={<Blog />} />
            <Route path="blog/:slug" element={<Article />} />
            <Route path="terms" element={<Legal kind="terms" />} />
            <Route path="privacy" element={<Legal kind="privacy" />} />
          </Route>
          <Route path="download" element={<DownloadApp />} />

          <Route path="login" element={<GuestOnly><Login /></GuestOnly>} />
          <Route path="signup" element={<GuestOnly><SignupFork /></GuestOnly>} />
          <Route path="signup/business" element={<GuestOnly><Signup /></GuestOnly>} />
          <Route path="signup/verify" element={<Onboarding step="verify" />} />
          <Route path="signup/company" element={<Onboarding step="company" />} />
          <Route path="signup/feedback" element={<Onboarding step="feedback" />} />
          <Route path="signup/welcome" element={<Onboarding step="welcome" />} />
          <Route path="forgot-password" element={<Forgot />} />
          <Route path="auth/callback" element={<OAuthCallback />} />
          <Route path="auth/dev" element={<DevConsent />} />

          <Route path="app" element={<RequireAuth><AppLayout /></RequireAuth>}>
            <Route index element={<Navigate to="campaigns" replace />} />
            <Route path="campaigns" element={<Campaigns />} />
            <Route path="campaigns/new" element={<CampaignEditor />} />
            <Route path="campaigns/:id" element={<CampaignEditor />} />
            <Route path="bookings" element={<Bookings />} />
            <Route path="reports" element={<Reports />} />
            <Route path="content" element={<Content />} />
            <Route path="profile" element={<Profile />} />
            <Route path="settings" element={<Settings />} />
            <Route path="support" element={<Support />} />
          </Route>

          <Route path="*" element={<NotFound />} />
        </Routes>
      </Suspense>
    </>
  )
}
