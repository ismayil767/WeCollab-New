import { createContext, useCallback, useContext, useEffect, useMemo, useState, type ReactNode } from 'react'
import { useQueryClient } from '@tanstack/react-query'
import { api, tokenStore, type User } from './api'

type Session = { token: string; user: User }

type AuthCtx = {
  user: User | null
  loading: boolean
  setSession: (s: Session) => void
  setUser: (u: User) => void
  logout: () => void
  refresh: () => Promise<void>
}

const Ctx = createContext<AuthCtx | null>(null)

export function AuthProvider({ children }: { children: ReactNode }) {
  const qc = useQueryClient()
  const [user, setUser] = useState<User | null>(null)
  const [loading, setLoading] = useState(!!tokenStore.get())

  const refresh = useCallback(async () => {
    if (!tokenStore.get()) { setUser(null); setLoading(false); return }
    try {
      const { data } = await api.get<User>('/auth/me')
      setUser(data)
    } catch {
      tokenStore.clear()
      setUser(null)
    } finally {
      setLoading(false)
    }
  }, [])

  useEffect(() => { void refresh() }, [refresh])

  const value = useMemo<AuthCtx>(() => ({
    user,
    loading,
    setSession: (s) => { tokenStore.set(s.token); setUser(s.user) },
    setUser,
    logout: () => { tokenStore.clear(); setUser(null); qc.clear() },
    refresh,
  }), [user, loading, refresh, qc])

  return <Ctx.Provider value={value}>{children}</Ctx.Provider>
}

export function useAuth() {
  const c = useContext(Ctx)
  if (!c) throw new Error('useAuth must be used in AuthProvider')
  return c
}
