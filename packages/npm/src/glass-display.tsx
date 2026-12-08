'use client'

import { useState, type ReactNode } from 'react'

import { GlassCard } from './glass-card'
import { Checkbox } from './controls/Checkbox'
import { Switch } from './controls/Switch'

export type GlassContainerProps = {
  children?: ReactNode
  blur?: number
  tint?: number
  className?: string
}

export function GlassContainer({
  children,
  blur = 8,
  tint = 0.65,
  className = '',
}: GlassContainerProps) {
  return (
    <GlassCard blur={blur} tint={tint} className={`rounded-[22px] p-4 ${className}`}>
      {children}
    </GlassCard>
  )
}

export type GlassAvatarProps = {
  src?: string
  initials?: string
  size?: number
  badgeColor?: string
  className?: string
}

export function GlassAvatar({
  src,
  initials,
  size = 44,
  badgeColor,
  className = '',
}: GlassAvatarProps) {
  return (
    <div
      className={`relative inline-flex shrink-0 items-center justify-center rounded-full border border-white/50 bg-sky-500/18 font-semibold text-sky-700 shadow-sm dark:border-white/20 dark:text-sky-300 ${className}`}
      style={{ width: size, height: size, fontSize: size * 0.36 }}
    >
      {src ? (
        <img
          src={src}
          alt={initials ?? 'Avatar'}
          className="size-full rounded-full object-cover"
        />
      ) : (
        <span>{(initials ?? '?').toUpperCase()}</span>
      )}
      {badgeColor && (
        <span
          className="absolute right-0 bottom-0 rounded-full border-2 border-white dark:border-neutral-900"
          style={{
            width: Math.max(10, size * 0.28),
            height: Math.max(10, size * 0.28),
            backgroundColor: badgeColor,
          }}
        />
      )}
    </div>
  )
}

export type GlassChipProps = {
  label: string
  icon?: ReactNode
  selected?: boolean
  onClick?: () => void
  onDelete?: () => void
  className?: string
}

export function GlassChip({
  label,
  icon,
  selected = false,
  onClick,
  onDelete,
  className = '',
}: GlassChipProps) {
  return (
    <div
      onClick={onClick}
      role={onClick ? 'button' : undefined}
      tabIndex={onClick ? 0 : undefined}
      className={`inline-flex items-center gap-1.5 rounded-full border px-3 py-1.5 text-[13px] transition ${
        onClick ? 'cursor-pointer select-none' : ''
      } ${
        selected
          ? 'border-sky-500/50 bg-sky-500 text-white font-semibold shadow-sm'
          : 'border-black/10 bg-white/65 text-neutral-800 backdrop-blur-md dark:border-white/15 dark:bg-white/10 dark:text-neutral-100'
      } ${className}`}
    >
      {icon}
      <span>{label}</span>
      {onDelete && (
        <button
          type="button"
          onClick={(e) => {
            e.stopPropagation()
            onDelete()
          }}
          aria-label={`Remove ${label}`}
          className="ml-0.5 opacity-75 hover:opacity-100"
        >
          ✕
        </button>
      )}
    </div>
  )
}

export type GlassDividerProps = {
  insetStart?: number
  className?: string
}

export function GlassDivider({ insetStart = 0, className = '' }: GlassDividerProps) {
  return (
    <div
      className={`h-px w-full bg-neutral-900/10 dark:bg-white/12 ${className}`}
      style={{ marginLeft: insetStart }}
    />
  )
}

export type GlassGroupedSectionProps = {
  title?: string
  footer?: string
  children?: ReactNode
  className?: string
}

export function GlassGroupedSection({
  title,
  footer,
  children,
  className = '',
}: GlassGroupedSectionProps) {
  return (
    <section className={`flex flex-col ${className}`}>
      {title && (
        <h3 className="px-3 pb-2 text-xs font-semibold tracking-wider text-neutral-500 uppercase dark:text-neutral-400">
          {title}
        </h3>
      )}
      <GlassCard blur={10} tint={0.68} className="overflow-hidden rounded-[24px] p-0">
        {children}
      </GlassCard>
      {footer && (
        <p className="px-3 pt-2 text-xs text-neutral-500 dark:text-neutral-400">{footer}</p>
      )}
    </section>
  )
}

export type GlassListTileProps = {
  title: ReactNode
  subtitle?: ReactNode
  leading?: ReactNode
  trailing?: ReactNode
  onClick?: () => void
  className?: string
}

export function GlassListTile({
  title,
  subtitle,
  leading,
  trailing,
  onClick,
  className = '',
}: GlassListTileProps) {
  return (
    <div
      onClick={onClick}
      role={onClick ? 'button' : undefined}
      tabIndex={onClick ? 0 : undefined}
      className={`flex items-center gap-3 px-4 py-3 ${
        onClick ? 'cursor-pointer hover:bg-black/[0.03] dark:hover:bg-white/[0.04]' : ''
      } ${className}`}
    >
      {leading && <div className="shrink-0">{leading}</div>}
      <div className="min-w-0 flex-1">
        <div className="truncate text-[15px] font-medium text-neutral-900 dark:text-white">
          {title}
        </div>
        {subtitle && (
          <div className="truncate text-[12.5px] text-neutral-500 dark:text-neutral-400">
            {subtitle}
          </div>
        )}
      </div>
      {trailing && <div className="shrink-0">{trailing}</div>}
    </div>
  )
}

export type GlassSwitchListTileProps = {
  title: ReactNode
  subtitle?: ReactNode
  leading?: ReactNode
  checked: boolean
  onChange: (checked: boolean) => void
  className?: string
}

export function GlassSwitchListTile({
  title,
  subtitle,
  leading,
  checked,
  onChange,
  className = '',
}: GlassSwitchListTileProps) {
  return (
    <GlassListTile
      title={title}
      subtitle={subtitle}
      leading={leading}
      onClick={() => onChange(!checked)}
      trailing={<Switch checked={checked} onChange={onChange} />}
      className={className}
    />
  )
}

export type GlassCheckboxListTileProps = {
  title: ReactNode
  subtitle?: ReactNode
  leading?: ReactNode
  checked: boolean
  onChange: (checked: boolean) => void
  className?: string
}

export function GlassCheckboxListTile({
  title,
  subtitle,
  leading,
  checked,
  onChange,
  className = '',
}: GlassCheckboxListTileProps) {
  return (
    <GlassListTile
      title={title}
      subtitle={subtitle}
      leading={leading}
      onClick={() => onChange(!checked)}
      trailing={<Checkbox checked={checked} onChange={onChange} />}
      className={className}
    />
  )
}

export type GlassTimelineItem = {
  title: string
  description?: string
  timestamp?: string
  completed?: boolean
  color?: string
}

export type GlassTimelineProps = {
  items: GlassTimelineItem[]
  className?: string
}

export function GlassTimeline({ items, className = '' }: GlassTimelineProps) {
  return (
    <div className={`flex flex-col ${className}`}>
      {items.map((item, i) => {
        const last = i === items.length - 1
        return (
          <div key={`${item.title}-${i}`} className="flex gap-3">
            <div className="flex w-6 flex-col items-center">
              <div
                className={`mt-1 flex size-4 items-center justify-center rounded-full border-2 ${
                  item.completed
                    ? 'border-sky-500 bg-sky-500 text-white'
                    : 'border-neutral-400/50 bg-transparent'
                }`}
                style={item.color ? { borderColor: item.color, backgroundColor: item.completed ? item.color : undefined } : undefined}
              />
              {!last && <div className="my-1 w-0.5 flex-1 bg-neutral-400/25" />}
            </div>
            <div className={last ? 'flex-1 pb-1' : 'flex-1 pb-5'}>
              <div className="flex items-center justify-between gap-2">
                <span className="text-[14.5px] font-semibold text-neutral-900 dark:text-white">
                  {item.title}
                </span>
                {item.timestamp && (
                  <span className="text-[11.5px] text-neutral-500">{item.timestamp}</span>
                )}
              </div>
              {item.description && (
                <p className="mt-0.5 text-[13px] text-neutral-500 dark:text-neutral-400">
                  {item.description}
                </p>
              )}
            </div>
          </div>
        )
      })}
    </div>
  )
}

export type GlassStepData = {
  title: string
  subtitle?: string
  content: ReactNode
}

export type GlassStepperProps = {
  steps: GlassStepData[]
  currentStep: number
  onStepContinue?: () => void
  onStepCancel?: () => void
  onStepSelect?: (index: number) => void
  className?: string
}

export function GlassStepper({
  steps,
  currentStep,
  onStepContinue,
  onStepCancel,
  onStepSelect,
  className = '',
}: GlassStepperProps) {
  return (
    <div className={`flex flex-col gap-3 ${className}`}>
      {steps.map((step, i) => {
        const active = i === currentStep
        const done = i < currentStep
        return (
          <GlassCard key={step.title} blur={8} tint={0.62} className="rounded-[20px] p-4">
            <button
              type="button"
              onClick={onStepSelect ? () => onStepSelect(i) : undefined}
              className="flex w-full items-center gap-3 text-left"
            >
              <span
                className={`flex size-7 shrink-0 items-center justify-center rounded-full text-xs font-bold ${
                  done || active
                    ? 'bg-sky-500 text-white'
                    : 'bg-neutral-500/15 text-neutral-500'
                }`}
              >
                {done ? '✓' : i + 1}
              </span>
              <div>
                <div className="text-[14.5px] font-semibold text-neutral-900 dark:text-white">
                  {step.title}
                </div>
                {step.subtitle && (
                  <div className="text-xs text-neutral-500 dark:text-neutral-400">
                    {step.subtitle}
                  </div>
                )}
              </div>
            </button>
            {active && (
              <div className="mt-3 pl-10">
                <div>{step.content}</div>
                {(onStepContinue || onStepCancel) && (
                  <div className="mt-3 flex items-center gap-2">
                    {onStepContinue && (
                      <button
                        type="button"
                        onClick={onStepContinue}
                        className="rounded-full bg-sky-500 px-4 py-1.5 text-xs font-semibold text-white"
                      >
                        {i == steps.length - 1 ? 'Finish' : 'Continue'}
                      </button>
                    )}
                    {onStepCancel && (
                      <button
                        type="button"
                        onClick={onStepCancel}
                        className="rounded-full px-3 py-1.5 text-xs font-medium text-neutral-500 hover:text-neutral-900 dark:hover:text-white"
                      >
                        Back
                      </button>
                    )}
                  </div>
                )}
              </div>
            )}
          </GlassCard>
        )
      })}
    </div>
  )
}

export type GlassDataColumn<T> = {
  key: string
  label: string
  align?: 'left' | 'right' | 'center'
  render: (row: T) => ReactNode
}

export type GlassDataTableProps<T> = {
  columns: GlassDataColumn<T>[]
  rows: T[]
  onRowClick?: (row: T, index: number) => void
  className?: string
}

export function GlassDataTable<T>({
  columns,
  rows,
  onRowClick,
  className = '',
}: GlassDataTableProps<T>) {
  return (
    <GlassCard blur={10} tint={0.68} className={`overflow-x-auto rounded-[22px] p-0 ${className}`}>
      <table className="w-full border-collapse text-left text-[13.5px]">
        <thead>
          <tr className="border-b border-black/10 dark:border-white/12">
            {columns.map((col) => (
              <th
                key={col.key}
                className={`px-4 py-3 text-xs font-semibold text-neutral-500 uppercase dark:text-neutral-400 ${
                  col.align === 'right' ? 'text-right' : col.align === 'center' ? 'text-center' : ''
                }`}
              >
                {col.label}
              </th>
            ))}
          </tr>
        </thead>
        <tbody>
          {rows.map((row, idx) => (
            <tr
              key={idx}
              onClick={onRowClick ? () => onRowClick(row, idx) : undefined}
              className={`border-b border-black/5 last:border-none dark:border-white/8 ${
                onRowClick ? 'cursor-pointer hover:bg-black/[0.025] dark:hover:bg-white/[0.04]' : ''
              }`}
            >
              {columns.map((col) => (
                <td
                  key={col.key}
                  className={`px-4 py-3 text-neutral-900 dark:text-neutral-100 ${
                    col.align === 'right' ? 'text-right' : col.align === 'center' ? 'text-center' : ''
                  }`}
                >
                  {col.render(row)}
                </td>
              ))}
            </tr>
          ))}
        </tbody>
      </table>
    </GlassCard>
  )
}

export type GlassPageControlProps = {
  count: number
  currentIndex: number
  onSelect?: (index: number) => void
  className?: string
}

export function GlassPageControl({
  count,
  currentIndex,
  onSelect,
  className = '',
}: GlassPageControlProps) {
  return (
    <GlassCard blur={6} tint={0.55} className={`inline-flex items-center gap-1.5 rounded-full px-3 py-1.5 ${className}`}>
      {Array.from({ length: count }, (_, i) => {
        const active = i === currentIndex
        return (
          <button
            key={i}
            type="button"
            aria-label={`Page ${i + 1}`}
            onClick={onSelect ? () => onSelect(i) : undefined}
            className={`h-2 rounded-full transition-all ${
              active ? 'w-5 bg-sky-500' : 'w-2 bg-neutral-400/50'
            }`}
          />
        )
      })}
    </GlassCard>
  )
}

export type GlassCarouselProps = {
  items: ReactNode[]
  className?: string
}

export function GlassCarousel({ items, className = '' }: GlassCarouselProps) {
  const [index, setIndex] = useState(0)
  return (
    <div className={`flex flex-col items-center gap-3 ${className}`}>
      <div className="w-full overflow-hidden rounded-[24px]">{items[index]}</div>
      <div className="flex items-center gap-3">
        <button
          type="button"
          onClick={() => setIndex((i) => Math.max(0, i - 1))}
          disabled={index === 0}
          className="rounded-full border border-black/10 px-2.5 py-1 text-xs disabled:opacity-40 dark:border-white/15"
        >
          ‹
        </button>
        <GlassPageControl count={items.length} currentIndex={index} onSelect={setIndex} />
        <button
          type="button"
          onClick={() => setIndex((i) => Math.min(items.length - 1, i + 1))}
          disabled={index === items.length - 1}
          className="rounded-full border border-black/10 px-2.5 py-1 text-xs disabled:opacity-40 dark:border-white/15"
        >
          ›
        </button>
      </div>
    </div>
  )
}

export type GlassChartPoint = {
  label: string
  value: number
}

export type GlassChartProps = {
  points: GlassChartPoint[]
  title?: string
  height?: number
  className?: string
}

export function GlassChart({
  points,
  title,
  height = 140,
  className = '',
}: GlassChartProps) {
  const maxVal = Math.max(1, ...points.map((p) => p.value))
  return (
    <GlassCard blur={10} tint={0.68} className={`rounded-[24px] p-4 ${className}`}>
      {title && (
        <h4 className="mb-3 text-[15px] font-semibold text-neutral-900 dark:text-white">
          {title}
        </h4>
      )}
      <div className="flex items-end gap-2.5" style={{ height }}>
        {points.map((p) => {
          const pct = Math.max(4, Math.round((p.value / maxVal) * 100))
          return (
            <div key={p.label} className="flex flex-1 flex-col items-center justify-end gap-1.5 h-full">
              <div
                className="w-full max-w-8 rounded-lg bg-gradient-to-b from-sky-400 to-sky-600 transition-all"
                style={{ height: `${pct}%` }}
                title={`${p.label}: ${p.value}`}
              />
              <span className="truncate text-[11px] text-neutral-500 dark:text-neutral-400">
                {p.label}
              </span>
            </div>
          )
        })}
      </div>
    </GlassCard>
  )
}

export type GlassEmptyStateProps = {
  icon?: ReactNode
  title: string
  description?: string
  action?: ReactNode
  className?: string
}

export function GlassEmptyState({
  icon,
  title,
  description,
  action,
  className = '',
}: GlassEmptyStateProps) {
  return (
    <GlassCard blur={10} tint={0.62} className={`flex flex-col items-center rounded-[26px] p-7 text-center ${className}`}>
      {icon && <div className="mb-3 text-sky-500">{icon}</div>}
      <h4 className="text-[17px] font-semibold text-neutral-900 dark:text-white">{title}</h4>
      {description && (
        <p className="mt-1.5 max-w-sm text-[13.5px] text-neutral-500 dark:text-neutral-400">
          {description}
        </p>
      )}
      {action && <div className="mt-4">{action}</div>}
    </GlassCard>
  )
}

export type GlassStatCardProps = {
  label: string
  value: string
  delta?: string
  positive?: boolean
  icon?: ReactNode
  className?: string
}

export function GlassStatCard({
  label,
  value,
  delta,
  positive = true,
  icon,
  className = '',
}: GlassStatCardProps) {
  return (
    <GlassCard blur={10} tint={0.68} className={`rounded-[22px] p-4 ${className}`}>
      <div className="flex items-center justify-between gap-2">
        <span className="text-[12.5px] font-medium text-neutral-500 dark:text-neutral-400">
          {label}
        </span>
        {icon && <span className="text-sky-500">{icon}</span>}
      </div>
      <div className="mt-2 text-2xl font-bold tracking-tight text-neutral-900 dark:text-white">
        {value}
      </div>
      {delta && (
        <div
          className={`mt-1 text-xs font-semibold ${
            positive ? 'text-emerald-600 dark:text-emerald-400' : 'text-rose-600 dark:text-rose-400'
          }`}
        >
          {delta}
        </div>
      )}
    </GlassCard>
  )
}
