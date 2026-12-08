'use client'

import { useState, type ReactNode } from 'react'

import { GlassCard } from './glass-card'

export type GlassProgressStyle = 'linear' | 'circular'

export type GlassProgressIndicatorProps = {
  value?: number
  variant?: GlassProgressStyle
  size?: number
  label?: string
  className?: string
}

export function GlassProgressIndicator({
  value = 0.65,
  variant = 'linear',
  size = 44,
  label,
  className = '',
}: GlassProgressIndicatorProps) {
  const clamped = Math.max(0, Math.min(1, value))
  if (variant === 'linear') {
    return (
      <div className={`flex flex-col gap-1.5 ${className}`}>
        {label && (
          <div className="flex justify-between text-xs font-medium text-neutral-600 dark:text-neutral-300">
            <span>{label}</span>
            <span>{Math.round(clamped * 100)}%</span>
          </div>
        )}
        <div className="h-2.5 w-full overflow-hidden rounded-full bg-neutral-900/10 dark:bg-white/15">
          <div
            className="h-full rounded-full bg-sky-500 transition-all duration-300"
            style={{ width: `${clamped * 100}%` }}
          />
        </div>
      </div>
    )
  }

  const r = (size - 8) / 2
  const c = 2 * Math.PI * r
  return (
    <svg width={size} height={size} className={`-rotate-90 ${className}`}>
      <circle
        cx={size / 2}
        cy={size / 2}
        r={r}
        fill="none"
        stroke="currentColor"
        strokeWidth={4}
        className="text-neutral-900/10 dark:text-white/15"
      />
      <circle
        cx={size / 2}
        cy={size / 2}
        r={r}
        fill="none"
        stroke="currentColor"
        strokeWidth={4}
        strokeLinecap="round"
        strokeDasharray={c}
        strokeDashoffset={c * (1 - clamped)}
        className="text-sky-500 transition-all duration-300"
      />
    </svg>
  )
}

export type GlassActivityIndicatorProps = {
  size?: number
  className?: string
}

export function GlassActivityIndicator({
  size = 22,
  className = '',
}: GlassActivityIndicatorProps) {
  return (
    <span
      role="status"
      aria-label="Loading"
      className={`inline-block animate-spin rounded-full border-2 border-sky-500/25 border-t-sky-500 ${className}`}
      style={{ width: size, height: size }}
    />
  )
}

export type GlassSkeletonLoaderProps = {
  width?: number | string
  height?: number
  rounded?: string
  className?: string
}

export function GlassSkeletonLoader({
  width = '100%',
  height = 18,
  rounded = 'rounded-xl',
  className = '',
}: GlassSkeletonLoaderProps) {
  return (
    <div
      className={`animate-pulse bg-neutral-900/10 dark:bg-white/12 ${rounded} ${className}`}
      style={{ width, height }}
    />
  )
}

export type GlassBannerProps = {
  message: string
  icon?: ReactNode
  actionLabel?: string
  onAction?: () => void
  onDismiss?: () => void
  className?: string
}

export function GlassBanner({
  message,
  icon,
  actionLabel,
  onAction,
  onDismiss,
  className = '',
}: GlassBannerProps) {
  return (
    <GlassCard blur={10} tint={0.7} className={`flex items-center gap-3 rounded-[20px] p-3.5 ${className}`}>
      {icon && <span className="shrink-0 text-sky-500">{icon}</span>}
      <span className="flex-1 text-[13.5px] font-medium text-neutral-900 dark:text-white">
        {message}
      </span>
      {actionLabel && onAction && (
        <button
          type="button"
          onClick={onAction}
          className="text-[13px] font-bold text-sky-600 dark:text-sky-400"
        >
          {actionLabel}
        </button>
      )}
      {onDismiss && (
        <button
          type="button"
          onClick={onDismiss}
          aria-label="Dismiss"
          className="text-neutral-400 hover:text-neutral-800 dark:hover:text-white"
        >
          ✕
        </button>
      )}
    </GlassCard>
  )
}

export type GlassTooltipProps = {
  content: string
  children: ReactNode
  className?: string
}

export function GlassTooltip({ content, children, className = '' }: GlassTooltipProps) {
  const [visible, setVisible] = useState(false)
  return (
    <span
      className={`relative inline-flex ${className}`}
      onMouseEnter={() => setVisible(true)}
      onMouseLeave={() => setVisible(false)}
      onFocus={() => setVisible(true)}
      onBlur={() => setVisible(false)}
    >
      {children}
      {visible && (
        <span
          role="tooltip"
          className="pointer-events-none absolute bottom-full left-1/2 z-50 mb-2 -translate-x-1/2 rounded-full border border-white/20 bg-neutral-900/90 px-3 py-1 text-xs font-medium whitespace-nowrap text-white shadow-lg backdrop-blur-md"
        >
          {content}
        </span>
      )}
    </span>
  )
}

export type GlassBottomSheetProps = {
  open: boolean
  onClose: () => void
  title?: string
  children?: ReactNode
  className?: string
}

export function GlassBottomSheet({
  open,
  onClose,
  title,
  children,
  className = '',
}: GlassBottomSheetProps) {
  if (!open) return null
  return (
    <div className="fixed inset-0 z-50 flex items-end justify-center bg-black/35 p-3 backdrop-blur-xs" onClick={onClose}>
      <div onClick={(e) => e.stopPropagation()} className={`w-full max-w-lg ${className}`}>
        <GlassCard blur={16} tint={0.78} className="rounded-[30px] p-5 shadow-2xl">
          <div className="mx-auto mb-3 h-1 w-10 rounded-full bg-neutral-400/50" />
          {title && (
            <h3 className="mb-3 text-base font-semibold text-neutral-900 dark:text-white">
              {title}
            </h3>
          )}
          {children}
        </GlassCard>
      </div>
    </div>
  )
}

export type GlassActionSheetItem = {
  label: string
  destructive?: boolean
  onSelect?: () => void
}

export type GlassActionSheetProps = {
  open: boolean
  onClose: () => void
  title?: string
  message?: string
  actions: GlassActionSheetItem[]
  cancelLabel?: string
}

export function GlassActionSheet({
  open,
  onClose,
  title,
  message,
  actions,
  cancelLabel = 'Cancel',
}: GlassActionSheetProps) {
  if (!open) return null
  return (
    <div className="fixed inset-0 z-50 flex items-end justify-center bg-black/35 p-3 backdrop-blur-xs" onClick={onClose}>
      <div onClick={(e) => e.stopPropagation()} className="flex w-full max-w-md flex-col gap-2">
        <GlassCard blur={16} tint={0.8} className="overflow-hidden rounded-[24px] p-0">
          {(title || message) && (
            <div className="border-b border-black/8 px-4 py-3 text-center dark:border-white/10">
              {title && <div className="text-xs font-semibold text-neutral-500">{title}</div>}
              {message && <div className="mt-0.5 text-xs text-neutral-500">{message}</div>}
            </div>
          )}
          {actions.map((action) => (
            <button
              key={action.label}
              type="button"
              onClick={() => {
                onClose()
                action.onSelect?.()
              }}
              className={`w-full border-b border-black/8 py-3.5 text-center text-[15px] font-medium last:border-none dark:border-white/10 ${
                action.destructive ? 'text-rose-500' : 'text-sky-600 dark:text-sky-400'
              }`}
            >
              {action.label}
            </button>
          ))}
        </GlassCard>
        <GlassCard blur={16} tint={0.85} className="rounded-[20px] p-0">
          <button
            type="button"
            onClick={onClose}
            className="w-full py-3.5 text-center text-[15px] font-bold text-neutral-900 dark:text-white"
          >
            {cancelLabel}
          </button>
        </GlassCard>
      </div>
    </div>
  )
}

export type GlassCommand = {
  id: string
  title: string
  subtitle?: string
  shortcut?: string
  onSelect: () => void
}

export type GlassCommandPaletteProps = {
  open: boolean
  onClose: () => void
  commands: GlassCommand[]
  placeholder?: string
}

export function GlassCommandPalette({
  open,
  onClose,
  commands,
  placeholder = 'Type a command or search…',
}: GlassCommandPaletteProps) {
  const [query, setQuery] = useState('')
  if (!open) return null
  const q = query.trim().toLowerCase()
  const filtered = q
    ? commands.filter(
        (c) =>
          c.title.toLowerCase().includes(q) ||
          (c.subtitle?.toLowerCase().includes(q) ?? false),
      )
    : commands

  return (
    <div className="fixed inset-0 z-50 flex items-start justify-center bg-black/35 pt-24 p-4 backdrop-blur-xs" onClick={onClose}>
      <div onClick={(e) => e.stopPropagation()} className="w-full max-w-lg">
        <GlassCard blur={16} tint={0.82} className="overflow-hidden rounded-[26px] p-0 shadow-2xl">
          <input
            type="text"
            autoFocus
            value={query}
            placeholder={placeholder}
            onChange={(e) => setQuery(e.target.value)}
            className="w-full border-b border-black/10 bg-transparent px-4 py-3.5 text-[15px] text-neutral-900 placeholder-neutral-400 outline-none dark:border-white/12 dark:text-white"
          />
          <div className="max-h-72 overflow-y-auto py-1">
            {filtered.map((cmd) => (
              <button
                key={cmd.id}
                type="button"
                onClick={() => {
                  onClose()
                  cmd.onSelect()
                }}
                className="flex w-full items-center justify-between px-4 py-2.5 text-left hover:bg-black/[0.04] dark:hover:bg-white/[0.06]"
              >
                <div>
                  <div className="text-sm font-medium text-neutral-900 dark:text-white">
                    {cmd.title}
                  </div>
                  {cmd.subtitle && (
                    <div className="text-xs text-neutral-500">{cmd.subtitle}</div>
                  )}
                </div>
                {cmd.shortcut && (
                  <kbd className="rounded bg-black/8 px-2 py-0.5 text-[11px] font-medium text-neutral-600 dark:bg-white/12 dark:text-neutral-300">
                    {cmd.shortcut}
                  </kbd>
                )}
              </button>
            ))}
          </div>
        </GlassCard>
      </div>
    </div>
  )
}

export type GlassContextMenuItem = {
  label: string
  destructive?: boolean
  onSelect: () => void
}

export type GlassContextMenuProps = {
  items: GlassContextMenuItem[]
  children: ReactNode
  className?: string
}

export function GlassContextMenu({ items, children, className = '' }: GlassContextMenuProps) {
  const [pos, setPos] = useState<{ x: number; y: number } | null>(null)
  return (
    <div
      className={`relative ${className}`}
      onContextMenu={(e) => {
        e.preventDefault()
        setPos({ x: e.clientX, y: e.clientY })
      }}
    >
      {children}
      {pos && (
        <div className="fixed inset-0 z-50" onClick={() => setPos(null)}>
          <div
            onClick={(e) => e.stopPropagation()}
            className="fixed min-w-44"
            style={{ left: pos.x, top: pos.y }}
          >
            <GlassCard blur={14} tint={0.82} className="overflow-hidden rounded-[18px] p-1 shadow-xl">
              {items.map((item) => (
                <button
                  key={item.label}
                  type="button"
                  onClick={() => {
                    setPos(null)
                    item.onSelect()
                  }}
                  className={`block w-full rounded-xl px-3 py-2 text-left text-[13.5px] font-medium hover:bg-black/5 dark:hover:bg-white/10 ${
                    item.destructive ? 'text-rose-500' : 'text-neutral-900 dark:text-white'
                  }`}
                >
                  {item.label}
                </button>
              ))}
            </GlassCard>
          </div>
        </div>
      )}
    </div>
  )
}
