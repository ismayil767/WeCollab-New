import { createContext, useCallback, useContext, useEffect, useMemo, useState, type ReactNode } from 'react'
import { en, type Dict } from '@/i18n/en'
import { az } from '@/i18n/az'
import { ru } from '@/i18n/ru'

export type Lang = 'az' | 'ru' | 'en'
export const LANGS: { code: Lang; label: string; name: string }[] = [
  { code: 'az', label: 'AZ', name: 'Azərbaycan' },
  { code: 'ru', label: 'RU', name: 'Русский' },
  { code: 'en', label: 'EN', name: 'English' },
]
const DICTS: Record<Lang, Dict> = { az, ru, en }
const STORAGE_KEY = 'wc-lang'
const isLang = (v: unknown): v is Lang => v === 'az' || v === 'ru' || v === 'en'

/** ?lang=… wins (shareable links), then the visitor's last choice, then the browser language, then Azerbaijani. */
function initialLang(): Lang {
  if (typeof window === 'undefined') return 'az'
  const fromUrl = new URLSearchParams(window.location.search).get('lang')
  if (isLang(fromUrl)) return fromUrl
  try {
    const saved = localStorage.getItem(STORAGE_KEY)
    if (isLang(saved)) return saved
  } catch { /* storage blocked */ }
  for (const l of navigator.languages ?? [navigator.language]) {
    const code = l?.slice(0, 2).toLowerCase()
    if (isLang(code)) return code
  }
  return 'az'
}

type Ctx = { lang: Lang; setLang: (l: Lang) => void; t: Dict }
const I18nCtx = createContext<Ctx>({ lang: 'en', setLang: () => {}, t: en })

export function I18nProvider({ children }: { children: ReactNode }) {
  const [lang, setLangState] = useState<Lang>(initialLang)
  const setLang = useCallback((l: Lang) => {
    setLangState(l)
    try { localStorage.setItem(STORAGE_KEY, l) } catch { /* storage blocked */ }
  }, [])
  useEffect(() => {
    document.documentElement.lang = lang
    document.title = DICTS[lang].meta.title
    document.querySelector('meta[name="description"]')?.setAttribute('content', DICTS[lang].meta.description)
  }, [lang])
  const value = useMemo(() => ({ lang, setLang, t: DICTS[lang] }), [lang, setLang])
  return <I18nCtx.Provider value={value}>{children}</I18nCtx.Provider>
}

/** Language state for the marketing site. `t` is the dictionary for the current language. */
export const useI18n = () => useContext(I18nCtx)
export const useT = () => useContext(I18nCtx).t
