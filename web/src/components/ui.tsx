import {
  createContext, forwardRef, useCallback, useContext, useEffect, useId, useRef, useState,
  type ButtonHTMLAttributes, type InputHTMLAttributes, type ReactNode, type SelectHTMLAttributes, type TextareaHTMLAttributes,
} from 'react'
import { createPortal } from 'react-dom'
import { Link } from 'react-router-dom'
import clsx from 'clsx'
import { Check, ChevronDown, Eye, EyeOff, Image as ImageIcon, Info, Loader2, X } from 'lucide-react'
import { fmt } from '@/lib/format'

export const cx = clsx

// ---------------- Buttons ----------------
type BtnVariant = 'primary' | 'secondary' | 'ghost' | 'danger' | 'dark' | 'link'
type BtnSize = 'sm' | 'md' | 'lg'
type BtnProps = ButtonHTMLAttributes<HTMLButtonElement> & { variant?: BtnVariant; size?: BtnSize; loading?: boolean; to?: string; block?: boolean }

const btnBase = 'inline-flex items-center justify-center gap-2 rounded-lg font-medium transition-[background-color,border-color,color,transform,box-shadow] duration-200 whitespace-nowrap active:translate-y-px disabled:opacity-50 disabled:active:translate-y-0 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-accent'
const btnVariants: Record<BtnVariant, string> = {
  primary: 'bg-primary text-ink hover:bg-primary-hover hover:shadow-[0_8px_20px_-10px_rgba(239,171,44,.9)]',
  secondary: 'bg-white text-ink border border-line-2 hover:bg-soft hover:border-ink-3/40',
  ghost: 'text-ink hover:bg-tint',
  danger: 'bg-white text-danger border border-line-2 hover:bg-danger-soft',
  dark: 'bg-ink text-white hover:bg-ink-2',
  link: 'link !p-0 !h-auto font-normal',
}
const btnSizes: Record<BtnSize, string> = {
  sm: 'h-8 px-3 text-[13px]',
  md: 'h-10 px-4 text-sm',
  lg: 'h-12 px-6 text-base',
}

export const Button = forwardRef<HTMLButtonElement, BtnProps>(function Button(
  { variant = 'primary', size = 'md', loading, className, children, to, block, disabled, ...rest }, ref,
) {
  const cls = cx(btnBase, btnVariants[variant], btnSizes[size], block && 'w-full', className)
  if (to) return <Link to={to} className={cls} onClick={rest.onClick as unknown as React.MouseEventHandler<HTMLAnchorElement>}>{children}</Link>
  return (
    <button ref={ref} className={cls} disabled={disabled || loading} {...rest}>
      {loading && <Loader2 className="size-4 animate-spin" />}
      {children}
    </button>
  )
})

export function IconButton({ className, ...rest }: ButtonHTMLAttributes<HTMLButtonElement>) {
  return <button className={cx('inline-flex size-8 items-center justify-center rounded-lg text-ink hover:bg-tint', className)} {...rest} />
}

// ---------------- Form fields ----------------
export function Label({ children, htmlFor, required, optional, hint, right }: { children: ReactNode; htmlFor?: string; required?: boolean; optional?: boolean; hint?: ReactNode; right?: ReactNode }) {
  return (
    <div className="mb-2">
      <div className="flex items-center justify-between gap-2">
        <label htmlFor={htmlFor} className="text-[13px] font-medium text-ink">
          {children}{required && <span className="text-danger"> *</span>}
        </label>
        {optional && <span className="text-xs text-muted">Optional</span>}
        {right}
      </div>
      {hint && <p className="mt-0.5 text-xs text-muted">{hint}</p>}
    </div>
  )
}

export function Field({ label, required, optional, hint, error, children, className, right, htmlFor }: {
  label?: ReactNode; required?: boolean; optional?: boolean; hint?: ReactNode; error?: string; children: ReactNode; className?: string; right?: ReactNode; htmlFor?: string
}) {
  return (
    <div className={className}>
      {label && <Label htmlFor={htmlFor} required={required} optional={optional} hint={hint} right={right}>{label}</Label>}
      {children}
      {error && <p className="mt-1.5 text-xs text-danger">{error}</p>}
    </div>
  )
}

const inputCls = 'w-full h-11 rounded-lg border border-line bg-white px-3 text-sm text-ink outline-none transition focus:border-accent focus:ring-2 focus:ring-accent/15 disabled:bg-soft disabled:text-muted'

export const Input = forwardRef<HTMLInputElement, InputHTMLAttributes<HTMLInputElement> & { invalid?: boolean; right?: ReactNode; left?: ReactNode }>(
  function Input({ className, invalid, right, left, ...rest }, ref) {
    if (right || left) {
      return (
        <div className={cx('relative flex items-center', className)}>
          {left && <div className="absolute left-3 flex items-center text-muted">{left}</div>}
          <input ref={ref} className={cx(inputCls, invalid && 'border-danger', left && 'pl-10', right && 'pr-10')} {...rest} />
          {right && <div className="absolute right-3 flex items-center text-muted">{right}</div>}
        </div>
      )
    }
    return <input ref={ref} className={cx(inputCls, invalid && 'border-danger', className)} {...rest} />
  },
)

export function PasswordInput(props: InputHTMLAttributes<HTMLInputElement>) {
  const [show, setShow] = useState(false)
  return (
    <Input
      {...props}
      type={show ? 'text' : 'password'}
      right={
        <button type="button" onClick={() => setShow((s) => !s)} aria-label={show ? 'Hide password' : 'Show password'} className="text-ink-3 hover:text-ink">
          {show ? <EyeOff className="size-4" /> : <Eye className="size-4" />}
        </button>
      }
    />
  )
}

export const Textarea = forwardRef<HTMLTextAreaElement, TextareaHTMLAttributes<HTMLTextAreaElement>>(function Textarea({ className, ...rest }, ref) {
  return <textarea ref={ref} className={cx('w-full min-h-[110px] rounded-lg border border-line bg-white px-3 py-3 text-sm text-ink outline-none transition focus:border-accent focus:ring-2 focus:ring-accent/15 resize-y', className)} {...rest} />
})

export function Select({ className, children, placeholder, ...rest }: SelectHTMLAttributes<HTMLSelectElement> & { placeholder?: string }) {
  return (
    <div className={cx('relative', className)}>
      <select
        className={cx(inputCls, 'appearance-none pr-9', !rest.value && placeholder && 'text-faint')}
        {...rest}
      >
        {placeholder && <option value="" disabled>{placeholder}</option>}
        {children}
      </select>
      <ChevronDown className="pointer-events-none absolute right-3 top-1/2 size-4 -translate-y-1/2 text-ink-3" />
    </div>
  )
}

export function PhoneInput({ value, onChange }: { value: string; onChange: (v: string) => void }) {
  const code = value.startsWith('+') ? value.split(' ')[0] : '+994'
  const rest = value.startsWith('+') ? value.slice(code.length).trim() : value
  return (
    <div className="flex h-11 rounded-lg border border-line bg-white focus-within:border-accent focus-within:ring-2 focus-within:ring-accent/15">
      <div className="relative flex items-center border-r border-line bg-soft rounded-l-lg">
        <select value={code} onChange={(e) => onChange(`${e.target.value} ${rest}`)} className="h-full appearance-none bg-transparent pl-3 pr-7 text-sm text-ink-3 outline-none" aria-label="Country code">
          {['+994', '+90', '+7', '+1', '+44', '+49', '+971'].map((c) => <option key={c}>{c}</option>)}
        </select>
        <ChevronDown className="pointer-events-none absolute right-2 size-3.5 text-ink-3" />
      </div>
      <input value={rest} onChange={(e) => onChange(`${code} ${e.target.value}`)} placeholder="50 380 4565" className="flex-1 rounded-r-lg px-3 text-sm outline-none" inputMode="tel" />
    </div>
  )
}

export function Toggle({ checked, onChange, disabled, label, tone = 'ink' }: { checked: boolean; onChange: (v: boolean) => void; disabled?: boolean; label?: string; tone?: 'ink' | 'accent' }) {
  return (
    <button
      type="button"
      role="switch"
      aria-checked={checked}
      aria-label={label}
      disabled={disabled}
      onClick={() => onChange(!checked)}
      className={cx('relative h-6 w-[46px] shrink-0 rounded-full transition-colors', checked ? (tone === 'accent' ? 'bg-accent' : 'bg-ink') : 'bg-tint')}
    >
      <span className={cx('absolute top-[3px] size-[18px] rounded-full bg-white shadow transition-all', checked ? 'left-[25px]' : 'left-[3px]')} />
    </button>
  )
}

export function Checkbox({ checked, onChange, children, className }: { checked: boolean; onChange: (v: boolean) => void; children?: ReactNode; className?: string }) {
  return (
    <label className={cx('flex cursor-pointer items-start gap-2.5 text-sm text-ink select-none', className)}>
      <span className={cx('mt-0.5 flex size-[18px] shrink-0 items-center justify-center rounded border transition', checked ? 'border-ink bg-ink text-white' : 'border-line-2 bg-white')}>
        {checked && <Check className="size-3" strokeWidth={3} />}
      </span>
      <input type="checkbox" className="sr-only" checked={checked} onChange={(e) => onChange(e.target.checked)} />
      {children && <span>{children}</span>}
    </label>
  )
}

export function Radio({ checked }: { checked: boolean }) {
  return (
    <span className={cx('flex size-[18px] shrink-0 items-center justify-center rounded-full border', checked ? 'border-accent' : 'border-line-2')}>
      {checked && <span className="size-2.5 rounded-full bg-accent" />}
    </span>
  )
}

/** Selectable card (radio-like) used for options such as location type, campaign choice, "How did you find us". */
export function OptionCard({ selected, onClick, title, subtitle, right, disabled, className }: {
  selected: boolean; onClick?: () => void; title: ReactNode; subtitle?: ReactNode; right?: ReactNode; disabled?: boolean; className?: string
}) {
  return (
    <button
      type="button"
      disabled={disabled}
      onClick={onClick}
      className={cx(
        'w-full rounded-lg border px-4 py-3 text-left transition',
        selected ? 'border-accent bg-accent-soft/60' : 'border-line bg-white hover:border-line-2',
        disabled && 'opacity-50 hover:border-line',
        className,
      )}
    >
      <div className="flex items-center justify-between gap-3">
        <div>
          <div className="text-sm text-ink">{title}</div>
          {subtitle && <div className="mt-0.5 text-[13px] text-muted">{subtitle}</div>}
        </div>
        {right}
      </div>
    </button>
  )
}

export function Segmented<T extends string>({ value, onChange, options, className, variant = 'pill' }: { value: T; onChange: (v: T) => void; options: { value: T; label: ReactNode }[]; className?: string; variant?: 'pill' | 'boxed' }) {
  if (variant === 'boxed') {
    // Joined button group used across the campaign form (Paid | Barter | Hybrid).
    return (
      <div className={cx('inline-flex flex-wrap rounded-lg border border-line bg-white', className)} role="radiogroup">
        {options.map((o, i) => (
          <button
            key={o.value}
            type="button"
            role="radio"
            aria-checked={value === o.value}
            onClick={() => onChange(o.value)}
            className={cx('-ml-px h-10 px-3.5 text-sm transition first:ml-0 first:rounded-l-lg last:rounded-r-lg',
              value === o.value ? 'relative z-10 border border-accent bg-accent-soft/70 text-accent' : 'border border-transparent text-ink-3 hover:text-ink',
              i > 0 && value !== o.value && 'border-l-line')}
          >
            {o.label}
          </button>
        ))}
      </div>
    )
  }
  return (
    <div className={cx('inline-flex rounded-lg bg-tint p-1', className)}>
      {options.map((o) => (
        <button
          key={o.value}
          type="button"
          onClick={() => onChange(o.value)}
          className={cx('h-8 rounded-md px-3 text-[13px] transition', value === o.value ? 'bg-white text-ink shadow-sm' : 'text-muted hover:text-ink')}
        >
          {o.label}
        </button>
      ))}
    </div>
  )
}

// ---------------- Layout primitives ----------------
export function Card({ children, className }: { children: ReactNode; className?: string }) {
  return <section className={cx('rounded-xl border border-line bg-white', className)}>{children}</section>
}

export function CardHeader({ title, subtitle, right, className }: { title: ReactNode; subtitle?: ReactNode; right?: ReactNode; className?: string }) {
  return (
    <header className={cx('flex items-center justify-between gap-4 border-b border-line px-6 py-5', className)}>
      <div>
        <h2 className="text-lg text-ink tracking-[-0.01em]">{title}</h2>
        {subtitle && <p className="mt-1 text-sm text-muted">{subtitle}</p>}
      </div>
      {right}
    </header>
  )
}

export function CardFooter({ children, className }: { children: ReactNode; className?: string }) {
  return <footer className={cx('flex items-center justify-between gap-3 border-t border-line px-6 py-4', className)}>{children}</footer>
}

/** Row item inside a card: icon tile + title/subtitle + right action. */
export function ListRow({ icon, title, subtitle, right, className, tone }: { icon?: ReactNode; title: ReactNode; subtitle?: ReactNode; right?: ReactNode; className?: string; tone?: 'danger' }) {
  return (
    <div className={cx('flex items-center gap-4 rounded-lg border border-line px-4 py-4 transition-colors hover:border-line-2 hover:bg-soft/60', className)}>
      {icon && <div className={cx('flex size-10 shrink-0 items-center justify-center rounded-lg', tone === 'danger' ? 'bg-danger-soft text-danger' : 'bg-tint text-ink-3')}>{icon}</div>}
      <div className="min-w-0 flex-1">
        <div className="flex flex-wrap items-center gap-2 text-[15px] text-ink">{title}</div>
        {subtitle && <div className="mt-0.5 text-[13px] text-muted">{subtitle}</div>}
      </div>
      {right}
    </div>
  )
}

type Tone = 'neutral' | 'success' | 'warning' | 'danger' | 'info' | 'accent' | 'dark'
const tones: Record<Tone, string> = {
  neutral: 'bg-tint text-ink-3',
  success: 'bg-success-soft text-success',
  warning: 'bg-primary-soft text-primary-ink',
  danger: 'bg-danger-soft text-danger',
  info: 'bg-info-soft text-info',
  accent: 'bg-accent-soft text-accent',
  dark: 'bg-ink text-white',
}
export function Badge({ children, tone = 'neutral', className }: { children: ReactNode; tone?: Tone; className?: string }) {
  return <span className={cx('inline-flex h-5 items-center rounded px-1.5 text-[11px] font-medium leading-none', tones[tone], className)}>{children}</span>
}

export function CountPill({ n, active }: { n: number; active?: boolean }) {
  return <span className={cx('inline-flex h-[18px] min-w-[18px] items-center justify-center rounded-full px-1 text-[11px] font-medium', active ? 'bg-primary text-ink' : 'bg-tint text-ink-3')}>{n}</span>
}

export function Avatar({ src, name, size = 40, className }: { src?: string | null; name?: string; size?: number; className?: string }) {
  const [err, setErr] = useState(false)
  const style = { width: size, height: size, fontSize: Math.max(10, size * 0.34) }
  if (src && !err) return <img src={src} alt={name ?? ''} onError={() => setErr(true)} style={style} className={cx('shrink-0 rounded-full object-cover bg-tint', className)} />
  return <div style={style} className={cx('flex shrink-0 items-center justify-center rounded-full bg-tint font-medium text-ink-3', className)}>{name ? fmt.nameInitials(name) : ''}</div>
}

export function VerifiedBadge({ className }: { className?: string }) {
  return (
    <svg viewBox="0 0 24 24" className={cx('size-4 shrink-0', className)} aria-label="Verified">
      <path fill="#3B97F3" d="M12 1.5l2.4 1.8 3-.2.9 2.9 2.5 1.7-.9 2.9.9 2.9-2.5 1.7-.9 2.9-3-.2L12 22.5l-2.4-1.8-3 .2-.9-2.9-2.5-1.7.9-2.9-.9-2.9 2.5-1.7.9-2.9 3 .2z" />
      <path fill="none" stroke="#fff" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" d="M8 12.3l2.6 2.5L16 9.5" />
    </svg>
  )
}

// ---------------- Tabs ----------------
export function Tabs<T extends string>({ value, onChange, items, className, right, size = 'md', tone = 'accent' }: {
  value: T; onChange: (v: T) => void; items: { value: T; label: ReactNode; count?: number }[]; className?: string; right?: ReactNode; size?: 'md' | 'sm'; tone?: 'accent' | 'ink'
}) {
  return (
    <div className={cx('no-scrollbar min-w-0 max-w-full overflow-x-auto border-b border-line', className)}>
      <div className="flex min-w-max items-end" role="tablist">
        {items.map((it) => {
          const active = it.value === value
          return (
            <button
              key={it.value}
              role="tab"
              aria-selected={active}
              onClick={() => onChange(it.value)}
              className={cx(
                'relative flex items-center gap-2 whitespace-nowrap px-2 pb-3 transition-colors -mb-px border-b-2',
                size === 'md' ? 'text-base' : 'text-[15px]',
                active ? (tone === 'accent' ? 'border-accent text-accent' : 'border-ink-3 text-ink') : 'border-transparent text-ink-3 hover:text-ink',
                'first:pl-1.5 mr-4',
              )}
            >
              {it.label}
              {it.count !== undefined && <CountPill n={it.count} active={active && it.count > 0} />}
            </button>
          )
        })}
        {right && <div className="ml-auto pl-6">{right}</div>}
      </div>
    </div>
  )
}

/** Settings-style tabs: active item darker text with ink underline. */
export function PageTabs<T extends string>({ value, onChange, items }: { value: T; onChange: (v: T) => void; items: { value: T; label: string }[] }) {
  return (
    <div className="no-scrollbar overflow-x-auto border-b border-line">
      <div className="flex min-w-max" role="tablist">
        {items.map((it) => (
          <button
            key={it.value}
            role="tab"
            aria-selected={it.value === value}
            onClick={() => onChange(it.value)}
            className={cx('-mb-px whitespace-nowrap border-b-2 px-2 pb-3 text-base transition-colors mr-4 last:mr-0',
              it.value === value ? 'border-ink-3 text-ink' : 'border-transparent text-ink-3 hover:border-line-2 hover:text-ink')}
          >
            {it.label}
          </button>
        ))}
      </div>
    </div>
  )
}

// ---------------- Overlays ----------------
function useEscape(onClose: () => void, enabled = true) {
  useEffect(() => {
    if (!enabled) return
    const h = (e: KeyboardEvent) => { if (e.key === 'Escape') onClose() }
    window.addEventListener('keydown', h)
    return () => window.removeEventListener('keydown', h)
  }, [onClose, enabled])
}

function useLockScroll(enabled = true) {
  useEffect(() => {
    if (!enabled) return
    const prev = document.body.style.overflow
    document.body.style.overflow = 'hidden'
    return () => { document.body.style.overflow = prev }
  }, [enabled])
}

export function Modal({ open, onClose, children, width = 520, className, labelledBy }: { open: boolean; onClose: () => void; children: ReactNode; width?: number; className?: string; labelledBy?: string }) {
  useEscape(onClose, open)
  useLockScroll(open)
  if (!open) return null
  return createPortal(
    <div className="anim-fade fixed inset-0 z-50 flex items-start justify-center overflow-y-auto bg-[#2a1a3e]/45 px-4 py-[6vh]" onMouseDown={(e) => e.target === e.currentTarget && onClose()}>
      <div role="dialog" aria-modal="true" aria-labelledby={labelledBy} style={{ maxWidth: width }} className={cx('anim-pop w-full rounded-xl bg-white shadow-2xl', className)}>
        {children}
      </div>
    </div>,
    document.body,
  )
}

export function ModalHeader({ title, onClose, left }: { title?: ReactNode; onClose: () => void; left?: ReactNode }) {
  return (
    <div className="flex items-center justify-between gap-3 border-b border-line px-5 py-4">
      {left ?? <h2 className="text-base text-ink">{title}</h2>}
      <IconButton onClick={onClose} aria-label="Close"><X className="size-[18px]" /></IconButton>
    </div>
  )
}

export function Drawer({ open, onClose, title, children, footer, width = 520 }: { open: boolean; onClose: () => void; title: ReactNode; children: ReactNode; footer?: ReactNode; width?: number }) {
  useEscape(onClose, open)
  useLockScroll(open)
  if (!open) return null
  return createPortal(
    <div className="anim-fade fixed inset-0 z-50 bg-[#2a1a3e]/45" onMouseDown={(e) => e.target === e.currentTarget && onClose()}>
      <aside role="dialog" aria-modal="true" style={{ maxWidth: width }} className="anim-slide absolute inset-y-0 right-0 flex w-full flex-col bg-white shadow-2xl">
        <div className="flex items-center justify-between border-b border-line px-5 py-4">
          <h2 className="text-xl text-ink">{title}</h2>
          <IconButton onClick={onClose} aria-label="Close"><X className="size-5" /></IconButton>
        </div>
        <div className="flex-1 overflow-y-auto px-5 py-6">{children}</div>
        {footer && <div className="border-t border-line px-5 py-4">{footer}</div>}
      </aside>
    </div>,
    document.body,
  )
}

/** Lightweight popover menu anchored to a trigger. */
export function Menu({ trigger, children, align = 'right', className }: { trigger: (p: { open: boolean; toggle: () => void }) => ReactNode; children: (close: () => void) => ReactNode; align?: 'left' | 'right'; className?: string }) {
  const [open, setOpen] = useState(false)
  const ref = useRef<HTMLDivElement>(null)
  useEffect(() => {
    if (!open) return
    const h = (e: MouseEvent) => { if (ref.current && !ref.current.contains(e.target as Node)) setOpen(false) }
    document.addEventListener('mousedown', h)
    return () => document.removeEventListener('mousedown', h)
  }, [open])
  useEscape(() => setOpen(false), open)
  return (
    <div ref={ref} className="relative">
      {trigger({ open, toggle: () => setOpen((o) => !o) })}
      {open && (
        <div className={cx('anim-pop absolute z-40 mt-1 min-w-[200px] rounded-lg border border-line bg-white p-1 shadow-xl', align === 'right' ? 'right-0' : 'left-0', className)}>
          {children(() => setOpen(false))}
        </div>
      )}
    </div>
  )
}

export function MenuItem({ children, onClick, danger, icon }: { children: ReactNode; onClick?: () => void; danger?: boolean; icon?: ReactNode }) {
  return (
    <button type="button" onClick={onClick} className={cx('flex w-full items-center gap-2.5 rounded-md px-3 py-2 text-left text-sm hover:bg-soft', danger ? 'text-danger' : 'text-ink')}>
      {icon}{children}
    </button>
  )
}

// ---------------- Toasts ----------------
type ToastT = { id: number; text: string; tone: 'success' | 'error' | 'info' }
const ToastCtx = createContext<(text: string, tone?: ToastT['tone']) => void>(() => {})
export const useToast = () => useContext(ToastCtx)

export function ToastProvider({ children }: { children: ReactNode }) {
  const [items, setItems] = useState<ToastT[]>([])
  const push = useCallback((text: string, tone: ToastT['tone'] = 'success') => {
    const id = Date.now() + Math.random()
    setItems((x) => [...x, { id, text, tone }])
    setTimeout(() => setItems((x) => x.filter((t) => t.id !== id)), 3500)
  }, [])
  return (
    <ToastCtx.Provider value={push}>
      {children}
      {createPortal(
        <div className="pointer-events-none fixed bottom-6 left-1/2 z-[60] flex -translate-x-1/2 flex-col items-center gap-2">
          {items.map((t) => (
            <div key={t.id} role="status" className={cx('anim-pop pointer-events-auto flex items-center gap-2 rounded-lg px-4 py-3 text-sm shadow-xl', t.tone === 'error' ? 'bg-danger text-white' : 'bg-ink text-white')}>
              {t.tone === 'success' && <Check className="size-4 text-primary" />}
              {t.tone === 'error' && <Info className="size-4" />}
              {t.text}
            </div>
          ))}
        </div>,
        document.body,
      )}
    </ToastCtx.Provider>
  )
}

// ---------------- Misc ----------------
export function Stars({ value, onChange, size = 20 }: { value: number; onChange?: (v: number) => void; size?: number }) {
  const [hover, setHover] = useState(0)
  const shown = hover || value
  return (
    <div className="flex gap-1" onMouseLeave={() => setHover(0)} role={onChange ? 'radiogroup' : undefined} aria-label="Rating">
      {[1, 2, 3, 4, 5].map((i) => (
        <button
          key={i}
          type="button"
          disabled={!onChange}
          aria-label={`${i} star${i > 1 ? 's' : ''}`}
          onMouseEnter={() => onChange && setHover(i)}
          onClick={() => onChange?.(i)}
          className="disabled:cursor-default"
        >
          <svg width={size} height={size} viewBox="0 0 24 24"><path d="M12 2.5l2.9 6.1 6.6.8-4.9 4.6 1.3 6.6L12 17.3l-5.9 3.3 1.3-6.6-4.9-4.6 6.6-.8z" fill={i <= shown ? '#F7B844' : '#DCD6E4'} /></svg>
        </button>
      ))}
    </div>
  )
}

export function ImagePlaceholder({ className, label }: { className?: string; label?: string }) {
  return (
    <div className={cx('flex flex-col items-center justify-center gap-1 bg-tint text-ink-3', className)}>
      <ImageIcon className="size-5" strokeWidth={1.5} />
      {label && <span className="text-[13px] text-accent">{label}</span>}
    </div>
  )
}

export function Spinner({ className }: { className?: string }) {
  return <Loader2 className={cx('size-5 animate-spin text-muted', className)} />
}

export function PageLoader() {
  return <div className="flex min-h-[40vh] items-center justify-center"><Spinner className="size-6" /></div>
}

export function Empty({ icon, title, body, action, className }: { icon?: ReactNode; title: ReactNode; body?: ReactNode; action?: ReactNode; className?: string }) {
  return (
    <div className={cx('flex flex-col items-center justify-center px-6 py-16 text-center', className)}>
      {icon && <div className="mb-5">{icon}</div>}
      <h3 className="text-xl text-ink">{title}</h3>
      {body && <p className="mt-2 max-w-md text-sm text-muted">{body}</p>}
      {action && <div className="mt-6">{action}</div>}
    </div>
  )
}

export function Accordion({ items }: { items: { q: string; a: ReactNode }[] }) {
  const [open, setOpen] = useState<number | null>(null)
  const base = useId()
  return (
    <div>
      {items.map((it, i) => (
        <div key={i} className="border-b border-line">
          <button
            className="flex w-full items-center justify-between gap-4 py-4 text-left text-[15px] text-ink"
            aria-expanded={open === i}
            aria-controls={`${base}-${i}`}
            onClick={() => setOpen(open === i ? null : i)}
          >
            {it.q}
            <ChevronDown className={cx('size-4 shrink-0 text-ink-3 transition', open === i && 'rotate-180')} />
          </button>
          {open === i && <div id={`${base}-${i}`} className="anim-fade pb-5 pr-8 text-sm leading-relaxed text-muted">{it.a}</div>}
        </div>
      ))}
    </div>
  )
}

export function KV({ rows, className }: { rows: [ReactNode, ReactNode][]; className?: string }) {
  return (
    <dl className={className}>
      {rows.map(([k, v], i) => (
        <div key={i} className="grid grid-cols-[150px_1fr] gap-4 border-b border-line py-2.5 last:border-0">
          <dt className="text-sm text-muted">{k}</dt>
          <dd className="text-[15px] text-ink">{v}</dd>
        </div>
      ))}
    </dl>
  )
}

export function Notice({ children, tone = 'warning', icon }: { children: ReactNode; tone?: 'warning' | 'neutral' | 'info'; icon?: ReactNode }) {
  return (
    <div className={cx('flex items-start gap-2.5 rounded-lg border px-3.5 py-3 text-sm',
      tone === 'warning' && 'border-primary/40 bg-primary-soft/60 text-ink',
      tone === 'neutral' && 'border-line bg-soft text-body',
      tone === 'info' && 'border-info/20 bg-info-soft text-ink')}>
      {icon}
      <div>{children}</div>
    </div>
  )
}

export function useDebounced<T>(value: T, ms = 300) {
  const [v, setV] = useState(value)
  useEffect(() => { const t = setTimeout(() => setV(value), ms); return () => clearTimeout(t) }, [value, ms])
  return v
}
