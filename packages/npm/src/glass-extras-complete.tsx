'use client'

import { createContext, useContext, useState, type ReactNode } from 'react'

import { GlassBadge } from './glass-badge'
import { GlassCard } from './glass-card'
import { GlassAvatar, GlassChip, GlassDivider } from './glass-display'
import type { GlassOptics, GlassMaterial } from './glass-layer'
import { GlassFilledButton, GlassOutlinedButton } from './glass-navigation'

export type GlassThemeTokens = {
  accent?: string
  defaultMaterial?: GlassMaterial
  defaultBlur?: number
  defaultTint?: number
  defaultOptics?: GlassOptics
  radius?: string
}

const GlassThemeContext = createContext<GlassThemeTokens>({})

export type GlassThemeProviderProps = {
  theme: GlassThemeTokens
  children: ReactNode
}

export function GlassThemeProvider({ theme, children }: GlassThemeProviderProps) {
  return <GlassThemeContext.Provider value={theme}>{children}</GlassThemeContext.Provider>
}

export function useGlassTheme(): GlassThemeTokens {
  return useContext(GlassThemeContext)
}

export type GlassStatusTone = 'info' | 'success' | 'warning' | 'danger' | 'neutral'

export type GlassBadgeOverlayProps = {
  children: ReactNode
  label?: string
  count?: number
  showZero?: boolean
  dot?: boolean
  color?: string
  className?: string
}

export function GlassBadgeOverlay({
  children,
  label,
  count,
  showZero = false,
  dot = false,
  color,
  className = '',
}: GlassBadgeOverlayProps) {
  const effectiveLabel =
    label ??
    (count != null && (count > 0 || showZero) ? (count > 99 ? '99+' : String(count)) : undefined)
  const visible = dot || effectiveLabel != null
  return (
    <span className={`relative inline-flex ${className}`}>
      {children}
      {visible && (
        <span
          className={`absolute -top-1 -right-1 flex items-center justify-center rounded-full border border-white/80 font-bold text-white shadow-sm ${
            dot ? 'size-2.5' : 'min-h-4.5 min-w-4.5 px-1.5 text-[10px]'
          }`}
          style={{ backgroundColor: color ?? '#EF4444' }}
        >
          {dot ? null : effectiveLabel}
        </span>
      )}
    </span>
  )
}

export type GlassStatusPillProps = {
  label: string
  tone?: GlassStatusTone
  pulse?: boolean
  className?: string
}

const TONE_DOT: Record<GlassStatusTone, string> = {
  info: 'bg-sky-500 shadow-sky-500/50',
  success: 'bg-emerald-500 shadow-emerald-500/50',
  warning: 'bg-amber-500 shadow-amber-500/50',
  danger: 'bg-rose-500 shadow-rose-500/50',
  neutral: 'bg-neutral-400 shadow-neutral-400/50',
}

export function GlassStatusPill({
  label,
  tone = 'success',
  pulse = true,
  className = '',
}: GlassStatusPillProps) {
  return (
    <GlassCard blur={6} tint={0.65} className={`inline-flex items-center gap-2 rounded-full px-3 py-1 ${className}`}>
      <span
        className={`size-2 rounded-full shadow-sm ${TONE_DOT[tone]} ${pulse ? 'animate-pulse' : ''}`}
      />
      <span className="text-xs font-semibold text-neutral-900 dark:text-white">{label}</span>
    </GlassCard>
  )
}

export type GlassCalloutProps = {
  title: string
  description?: string
  tone?: GlassStatusTone
  icon?: ReactNode
  action?: ReactNode
  className?: string
}

const TONE_BORDER: Record<GlassStatusTone, string> = {
  info: 'border-sky-500/35 bg-sky-500/10',
  success: 'border-emerald-500/35 bg-emerald-500/10',
  warning: 'border-amber-500/35 bg-amber-500/10',
  danger: 'border-rose-500/35 bg-rose-500/10',
  neutral: 'border-neutral-500/25 bg-neutral-500/10',
}

export function GlassCallout({
  title,
  description,
  tone = 'info',
  icon,
  action,
  className = '',
}: GlassCalloutProps) {
  return (
    <GlassCard blur={8} tint={0.55} className={`rounded-[20px] border p-4 ${TONE_BORDER[tone]} ${className}`}>
      <div className="flex items-start gap-3">
        {icon && <div className="mt-0.5 shrink-0">{icon}</div>}
        <div className="min-w-0 flex-1">
          <h4 className="text-sm font-bold text-neutral-900 dark:text-white">{title}</h4>
          {description && (
            <p className="mt-1 text-[13px] text-neutral-600 dark:text-neutral-300">
              {description}
            </p>
          )}
          {action && <div className="mt-2.5">{action}</div>}
        </div>
      </div>
    </GlassCard>
  )
}

export type GlassExpansionTileProps = {
  title: ReactNode
  subtitle?: ReactNode
  leading?: ReactNode
  children: ReactNode
  defaultExpanded?: boolean
  className?: string
}

export function GlassExpansionTile({
  title,
  subtitle,
  leading,
  children,
  defaultExpanded = false,
  className = '',
}: GlassExpansionTileProps) {
  const [open, setOpen] = useState(defaultExpanded)
  return (
    <GlassCard blur={8} tint={0.68} className={`overflow-hidden rounded-[20px] p-0 ${className}`}>
      <button
        type="button"
        onClick={() => setOpen((v) => !v)}
        className="flex w-full items-center gap-3 px-4 py-3 text-left"
      >
        {leading && <span className="shrink-0">{leading}</span>}
        <span className="min-w-0 flex-1">
          <span className="block text-sm font-semibold text-neutral-900 dark:text-white">
            {title}
          </span>
          {subtitle && (
            <span className="block text-xs text-neutral-500 dark:text-neutral-400">
              {subtitle}
            </span>
          )}
        </span>
        <span className={`transition-transform ${open ? 'rotate-180' : ''}`}>▾</span>
      </button>
      {open && <div className="px-4 pt-1 pb-4">{children}</div>}
    </GlassCard>
  )
}

export type GlassSwipeActionItem = {
  label: string
  onClick: () => void
  className?: string
}

export type GlassSwipeActionProps = {
  children: ReactNode
  actions: GlassSwipeActionItem[]
  className?: string
}

export function GlassSwipeAction({ children, actions, className = '' }: GlassSwipeActionProps) {
  const [revealed, setRevealed] = useState(false)
  return (
    <div className={`relative overflow-hidden rounded-[20px] ${className}`}>
      <div className="flex items-center justify-between gap-2">
        <div className="flex-1" onClick={() => setRevealed((v) => !v)}>
          {children}
        </div>
        {revealed && (
          <div className="flex shrink-0 items-center gap-1.5 pr-2">
            {actions.map((act) => (
              <button
                key={act.label}
                type="button"
                onClick={act.onClick}
                className={`rounded-full bg-sky-500 px-3 py-1.5 text-xs font-semibold text-white ${act.className ?? ''}`}
              >
                {act.label}
              </button>
            ))}
          </div>
        )}
      </div>
    </div>
  )
}

export type GlassAvatarGroupProps = {
  avatars: Array<{ src?: string; initials?: string }>
  maxVisible?: number
  size?: number
  className?: string
}

export function GlassAvatarGroup({
  avatars,
  maxVisible = 4,
  size = 38,
  className = '',
}: GlassAvatarGroupProps) {
  const shown = avatars.slice(0, maxVisible)
  const overflow = Math.max(0, avatars.length - shown.length)
  return (
    <div className={`inline-flex items-center -space-x-2.5 ${className}`}>
      {shown.map((a, i) => (
        <GlassAvatar key={i} src={a.src} initials={a.initials} size={size} className="ring-2 ring-white dark:ring-neutral-900" />
      ))}
      {overflow > 0 && (
        <span
          className="inline-flex items-center justify-center rounded-full border border-white/80 bg-sky-500/20 text-xs font-bold text-sky-600 dark:text-sky-300"
          style={{ width: size, height: size }}
        >
          +{overflow}
        </span>
      )}
    </div>
  )
}

export type GlassCodeBlockProps = {
  code: string
  language?: string
  title?: string
  className?: string
}

export function GlassCodeBlock({
  code,
  language = 'tsx',
  title,
  className = '',
}: GlassCodeBlockProps) {
  const [copied, setCopied] = useState(false)
  const copy = async () => {
    if (typeof navigator !== 'undefined' && navigator.clipboard) {
      await navigator.clipboard.writeText(code)
      setCopied(true)
      setTimeout(() => setCopied(false), 2000)
    }
  }
  return (
    <GlassCard blur={10} tint={0.7} className={`rounded-[20px] p-4 ${className}`}>
      <div className="mb-2.5 flex items-center justify-between gap-2">
        <div className="flex items-center gap-2">
          <GlassBadge>{language}</GlassBadge>
          {title && <span className="text-xs text-neutral-500">{title}</span>}
        </div>
        <button
          type="button"
          onClick={copy}
          className="text-xs font-semibold text-sky-600 dark:text-sky-400"
        >
          {copied ? 'Copied' : 'Copy'}
        </button>
      </div>
      <pre className="overflow-x-auto font-mono text-xs leading-relaxed text-neutral-900 dark:text-neutral-100">
        <code>{code}</code>
      </pre>
    </GlassCard>
  )
}

export type GlassPropertyItem = {
  label: string
  value: string
}

export type GlassKeyValueListProps = {
  items: GlassPropertyItem[]
  header?: string
  className?: string
}

export function GlassKeyValueList({ items, header, className = '' }: GlassKeyValueListProps) {
  return (
    <div className={className}>
      {header && (
        <h3 className="px-3 pb-2 text-xs font-semibold tracking-wider text-neutral-500 uppercase">
          {header}
        </h3>
      )}
      <GlassCard blur={10} tint={0.68} className="overflow-hidden rounded-[22px] p-0">
        {items.map((item, i) => (
          <div key={`${item.label}-${i}`}>
            {i > 0 && <GlassDivider insetStart={16} />}
            <div className="flex items-center justify-between gap-4 px-4 py-3 text-[13.5px]">
              <span className="text-neutral-500 dark:text-neutral-400">{item.label}</span>
              <span className="font-semibold text-neutral-900 dark:text-white">{item.value}</span>
            </div>
          </div>
        ))}
      </GlassCard>
    </div>
  )
}

export type GlassToggleButtonsProps<T extends string> = {
  options: Array<{ value: T; label: string; icon?: ReactNode }>
  selected: T[]
  onChange: (selected: T[]) => void
  className?: string
}

export function GlassToggleButtons<T extends string>({
  options,
  selected,
  onChange,
  className = '',
}: GlassToggleButtonsProps<T>) {
  const toggle = (val: T) => {
    onChange(selected.includes(val) ? selected.filter((v) => v !== val) : [...selected, val])
  }
  return (
    <div className={`flex flex-wrap gap-2 ${className}`}>
      {options.map((opt) => (
        <GlassChip
          key={opt.value}
          label={opt.label}
          icon={opt.icon}
          selected={selected.includes(opt.value)}
          onClick={() => toggle(opt.value)}
        />
      ))}
    </div>
  )
}

export type GlassFilterBarProps = {
  filters: string[]
  selected: string[]
  onToggle: (filter: string) => void
  onClear?: () => void
  className?: string
}

export function GlassFilterBar({
  filters,
  selected,
  onToggle,
  onClear,
  className = '',
}: GlassFilterBarProps) {
  return (
    <div className={`flex items-center gap-2 overflow-x-auto py-1 ${className}`}>
      {selected.length > 0 && onClear && (
        <GlassChip label={`Clear (${selected.length})`} onClick={onClear} />
      )}
      {filters.map((f) => (
        <GlassChip key={f} label={f} selected={selected.includes(f)} onClick={() => onToggle(f)} />
      ))}
    </div>
  )
}

export type GlassSpeedDialAction = {
  label: string
  icon: ReactNode
  onClick: () => void
}

export type GlassSpeedDialProps = {
  actions: GlassSpeedDialAction[]
  icon?: ReactNode
  className?: string
}

export function GlassSpeedDial({ actions, icon = '+', className = '' }: GlassSpeedDialProps) {
  const [open, setOpen] = useState(false)
  return (
    <div className={`inline-flex flex-col items-end gap-2 ${className}`}>
      {open &&
        actions.map((act) => (
          <GlassCard key={act.label} blur={8} tint={0.75} className="rounded-full px-3.5 py-1.5">
            <button
              type="button"
              onClick={() => {
                setOpen(false)
                act.onClick()
              }}
              className="inline-flex items-center gap-2 text-xs font-semibold text-neutral-900 dark:text-white"
            >
              {act.icon}
              <span>{act.label}</span>
            </button>
          </GlassCard>
        ))}
      <GlassFilledButton onClick={() => setOpen((v) => !v)}>{open ? '✕' : icon}</GlassFilledButton>
    </div>
  )
}

export type GlassDockItem = {
  id: string
  label: string
  icon: ReactNode
  onClick: () => void
  badgeCount?: number
}

export type GlassFloatingDockProps = {
  items: GlassDockItem[]
  selectedId?: string
  className?: string
}

export function GlassFloatingDock({ items, selectedId, className = '' }: GlassFloatingDockProps) {
  return (
    <GlassCard blur={14} tint={0.72} className={`inline-flex items-center gap-2 rounded-[28px] px-3 py-2 ${className}`}>
      {items.map((item) => {
        const active = item.id === selectedId
        return (
          <GlassBadgeOverlay key={item.id} count={item.badgeCount}>
            <button
              type="button"
              title={item.label}
              onClick={item.onClick}
              className={`flex size-11 items-center justify-center rounded-2xl transition-transform hover:scale-110 ${
                active ? 'scale-110 bg-sky-500/20 text-sky-600 dark:text-sky-400' : 'bg-black/5 dark:bg-white/10'
              }`}
            >
              {item.icon}
            </button>
          </GlassBadgeOverlay>
        )
      })}
    </GlassCard>
  )
}

export type GlassFileDropzoneProps = {
  onFilesSelected?: (files: FileList) => void
  title?: string
  subtitle?: string
  fileName?: string
  onClear?: () => void
  className?: string
}

export function GlassFileDropzone({
  onFilesSelected,
  title = 'Drop files or click to upload',
  subtitle = 'PNG, JPG, PDF up to 25 MB',
  fileName,
  onClear,
  className = '',
}: GlassFileDropzoneProps) {
  return (
    <GlassCard blur={8} tint={0.62} className={`rounded-[22px] border border-dashed border-sky-500/40 p-6 text-center ${className}`}>
      <label className="flex cursor-pointer flex-col items-center gap-1.5">
        <span className="text-sm font-semibold text-neutral-900 dark:text-white">
          {fileName ?? title}
        </span>
        <span className="text-xs text-neutral-500 dark:text-neutral-400">{subtitle}</span>
        <input
          type="file"
          className="hidden"
          onChange={(e) => {
            if (e.target.files?.length) onFilesSelected?.(e.target.files)
          }}
        />
      </label>
      {fileName && onClear && (
        <button
          type="button"
          onClick={onClear}
          className="mt-2 text-xs font-semibold text-rose-500"
        >
          Remove file
        </button>
      )}
    </GlassCard>
  )
}

export type GlassImageCardProps = {
  media: ReactNode
  title: string
  subtitle?: string
  badge?: ReactNode
  className?: string
}

export function GlassImageCard({
  media,
  title,
  subtitle,
  badge,
  className = '',
}: GlassImageCardProps) {
  return (
    <div className={`relative h-48 overflow-hidden rounded-[26px] ${className}`}>
      <div className="size-full">{media}</div>
      {badge && <div className="absolute top-3 right-3">{badge}</div>}
      <div className="absolute right-2.5 bottom-2.5 left-2.5">
        <GlassCard blur={10} tint={0.72} className="rounded-[18px] px-3.5 py-2.5">
          <div className="text-[15px] font-bold text-neutral-900 dark:text-white">{title}</div>
          {subtitle && (
            <div className="text-xs text-neutral-600 dark:text-neutral-300">{subtitle}</div>
          )}
        </GlassCard>
      </div>
    </div>
  )
}

export type GlassPricingCardProps = {
  plan: string
  price: string
  period?: string
  features: string[]
  ctaLabel: string
  onSelect: () => void
  badge?: string
  highlighted?: boolean
  className?: string
}

export function GlassPricingCard({
  plan,
  price,
  period = '/month',
  features,
  ctaLabel,
  onSelect,
  badge,
  highlighted = false,
  className = '',
}: GlassPricingCardProps) {
  return (
    <GlassCard
      blur={10}
      tint={0.72}
      className={`flex flex-col rounded-[26px] p-5 ${
        highlighted ? 'ring-2 ring-sky-500/60' : ''
      } ${className}`}
    >
      <div className="flex items-center justify-between">
        <h3 className="text-lg font-bold text-neutral-900 dark:text-white">{plan}</h3>
        {badge && <GlassBadge>{badge}</GlassBadge>}
      </div>
      <div className="mt-3 flex items-baseline gap-1">
        <span className="text-3xl font-extrabold text-neutral-900 dark:text-white">{price}</span>
        <span className="text-xs text-neutral-500">{period}</span>
      </div>
      <ul className="my-4 flex flex-col gap-2 text-sm text-neutral-800 dark:text-neutral-200">
        {features.map((f) => (
          <li key={f} className="flex items-center gap-2">
            <span className="text-sky-500">✓</span>
            <span>{f}</span>
          </li>
        ))}
      </ul>
      {highlighted ? (
        <GlassFilledButton onClick={onSelect} className="justify-center">
          {ctaLabel}
        </GlassFilledButton>
      ) : (
        <GlassOutlinedButton onClick={onSelect} className="justify-center">
          {ctaLabel}
        </GlassOutlinedButton>
      )}
    </GlassCard>
  )
}

export type GlassSplitPaneProps = {
  sidebar: ReactNode
  detail: ReactNode
  inspector?: ReactNode
  className?: string
}

export function GlassSplitPane({
  sidebar,
  detail,
  inspector,
  className = '',
}: GlassSplitPaneProps) {
  return (
    <div className={`grid grid-cols-1 gap-3 md:grid-cols-[260px_1fr] xl:grid-cols-[260px_1fr_280px] ${className}`}>
      <div className="hidden md:block">{sidebar}</div>
      <div className="min-w-0">{detail}</div>
      {inspector && <div className="hidden xl:block">{inspector}</div>}
    </div>
  )
}

export type GlassSideSheetProps = {
  open: boolean
  onClose: () => void
  side?: 'left' | 'right'
  title?: string
  children?: ReactNode
}

export function GlassSideSheet({
  open,
  onClose,
  side = 'right',
  title,
  children,
}: GlassSideSheetProps) {
  if (!open) return null
  return (
    <div
      className={`fixed inset-0 z-50 flex bg-black/30 p-3 backdrop-blur-xs ${
        side === 'right' ? 'justify-end' : 'justify-start'
      }`}
      onClick={onClose}
    >
      <div onClick={(e) => e.stopPropagation()} className="h-full w-full max-w-sm">
        <GlassCard blur={16} tint={0.8} className="flex h-full flex-col rounded-[28px] p-5 shadow-2xl">
          {title && (
            <h3 className="mb-3 text-base font-bold text-neutral-900 dark:text-white">{title}</h3>
          )}
          <div className="flex-1 overflow-y-auto">{children}</div>
        </GlassCard>
      </div>
    </div>
  )
}

export type GlassDraggableSheetProps = {
  children: ReactNode
  title?: string
  className?: string
}

export function GlassDraggableSheet({ children, title, className = '' }: GlassDraggableSheetProps) {
  const [expanded, setExpanded] = useState(false)
  return (
    <GlassCard
      blur={14}
      tint={0.78}
      className={`rounded-t-[30px] p-4 transition-all ${expanded ? 'min-h-80' : 'min-h-36'} ${className}`}
    >
      <button
        type="button"
        aria-label="Toggle sheet height"
        onClick={() => setExpanded((v) => !v)}
        className="mx-auto mb-3 block h-1.5 w-11 rounded-full bg-neutral-400/50"
      />
      {title && (
        <h4 className="mb-2 text-sm font-bold text-neutral-900 dark:text-white">{title}</h4>
      )}
      {children}
    </GlassCard>
  )
}

export type GlassTimePickerRowProps = {
  value: string
  onChange: (time: string) => void
  label?: string
  className?: string
}

export function GlassTimePickerRow({
  value,
  onChange,
  label = 'Time',
  className = '',
}: GlassTimePickerRowProps) {
  return (
    <div className={`flex items-center justify-between gap-3 ${className}`}>
      <span className="text-sm font-medium text-neutral-900 dark:text-white">{label}</span>
      <GlassCard blur={6} tint={0.62} className="rounded-full px-3 py-1">
        <input
          type="time"
          value={value}
          onChange={(e) => onChange(e.target.value)}
          className="bg-transparent text-sm font-semibold text-neutral-900 outline-none dark:text-white"
        />
      </GlassCard>
    </div>
  )
}

export type GlassStepIndicatorProps = {
  currentStep: number
  totalSteps: number
  label?: string
  className?: string
}

export function GlassStepIndicator({
  currentStep,
  totalSteps,
  label,
  className = '',
}: GlassStepIndicatorProps) {
  const safeTotal = Math.max(1, totalSteps)
  const pct = Math.round((Math.min(safeTotal, Math.max(1, currentStep)) / safeTotal) * 100)
  return (
    <GlassCard blur={8} tint={0.65} className={`rounded-[18px] px-4 py-3 ${className}`}>
      <div className="mb-2 flex items-center justify-between text-xs font-semibold">
        <span className="text-neutral-900 dark:text-white">
          {label ?? `Step ${currentStep} of ${safeTotal}`}
        </span>
        <span className="text-sky-600 dark:text-sky-400">{pct}%</span>
      </div>
      <div className="h-2 w-full overflow-hidden rounded-full bg-neutral-900/10 dark:bg-white/15">
        <div className="h-full rounded-full bg-sky-500 transition-all" style={{ width: `${pct}%` }} />
      </div>
    </GlassCard>
  )
}
