'use client'

import { useState, type ReactNode } from 'react'

import { GlassCard } from './glass-card'

export type GlassTextAreaProps = {
  label?: string
  value?: string
  placeholder?: string
  rows?: number
  onChange?: (value: string) => void
  className?: string
}

export function GlassTextArea({
  label,
  value,
  placeholder,
  rows = 4,
  onChange,
  className = '',
}: GlassTextAreaProps) {
  return (
    <div className={`flex flex-col gap-1.5 ${className}`}>
      {label && (
        <label className="pl-1 text-[13px] font-semibold text-neutral-900 dark:text-white">
          {label}
        </label>
      )}
      <GlassCard blur={8} tint={0.62} className="rounded-[20px] px-4 py-3">
        <textarea
          value={value}
          rows={rows}
          placeholder={placeholder}
          onChange={onChange ? (e) => onChange(e.target.value) : undefined}
          className="w-full resize-y bg-transparent text-[14.5px] text-neutral-900 placeholder-neutral-400 outline-none dark:text-white"
        />
      </GlassCard>
    </div>
  )
}

export type GlassPasswordFieldProps = {
  label?: string
  value?: string
  placeholder?: string
  onChange?: (value: string) => void
  className?: string
}

export function GlassPasswordField({
  label = 'Password',
  value,
  placeholder = '••••••••',
  onChange,
  className = '',
}: GlassPasswordFieldProps) {
  const [obscure, setObscure] = useState(true)
  return (
    <div className={`flex flex-col gap-1.5 ${className}`}>
      {label && (
        <label className="pl-1 text-[13px] font-semibold text-neutral-900 dark:text-white">
          {label}
        </label>
      )}
      <GlassCard blur={8} tint={0.62} className="flex items-center gap-2 rounded-full px-4 py-2.5">
        <input
          type={obscure ? 'password' : 'text'}
          value={value}
          placeholder={placeholder}
          onChange={onChange ? (e) => onChange(e.target.value) : undefined}
          className="flex-1 bg-transparent text-[14.5px] text-neutral-900 placeholder-neutral-400 outline-none dark:text-white"
        />
        <button
          type="button"
          onClick={() => setObscure((v) => !v)}
          className="text-xs font-medium text-neutral-500 hover:text-neutral-900 dark:hover:text-white"
        >
          {obscure ? 'Show' : 'Hide'}
        </button>
      </GlassCard>
    </div>
  )
}

export type GlassNumberInputProps = {
  value: number
  onChange: (value: number) => void
  min?: number
  max?: number
  step?: number
  label?: string
  className?: string
}

export function GlassNumberInput({
  value,
  onChange,
  min = 0,
  max = 999,
  step = 1,
  label,
  className = '',
}: GlassNumberInputProps) {
  return (
    <div className={`flex flex-col gap-1.5 ${className}`}>
      {label && (
        <span className="pl-1 text-[13px] font-semibold text-neutral-900 dark:text-white">
          {label}
        </span>
      )}
      <GlassCard blur={8} tint={0.62} className="inline-flex items-center rounded-full p-1">
        <button
          type="button"
          onClick={() => onChange(Math.max(min, value - step))}
          disabled={value <= min}
          className="flex size-8 items-center justify-center rounded-full text-base font-semibold disabled:opacity-40"
        >
          −
        </button>
        <span className="min-w-12 text-center text-[15px] font-semibold text-neutral-900 tabular-nums dark:text-white">
          {value}
        </span>
        <button
          type="button"
          onClick={() => onChange(Math.min(max, value + step))}
          disabled={value >= max}
          className="flex size-8 items-center justify-center rounded-full text-base font-semibold disabled:opacity-40"
        >
          +
        </button>
      </GlassCard>
    </div>
  )
}

export type GlassOtpInputProps = {
  length?: number
  value?: string
  onChange?: (code: string) => void
  onCompleted?: (code: string) => void
  className?: string
}

export function GlassOtpInput({
  length = 6,
  value = '',
  onChange,
  onCompleted,
  className = '',
}: GlassOtpInputProps) {
  const chars = Array.from({ length }, (_, i) => value[i] ?? '')
  const updateAt = (index: number, nextChar: string) => {
    const clean = nextChar.slice(-1)
    const next = chars.map((c, idx) => (idx === index ? clean : c)).join('')
    onChange?.(next)
    if (next.length === length && !next.includes('')) {
      onCompleted?.(next)
    }
  }
  return (
    <div className={`inline-flex items-center gap-2 ${className}`}>
      {chars.map((char, i) => (
        <GlassCard key={i} blur={6} tint={0.62} className="rounded-[14px] p-0">
          <input
            type="text"
            inputMode="numeric"
            maxLength={1}
            value={char}
            onChange={(e) => updateAt(i, e.target.value)}
            aria-label={`Digit ${i + 1}`}
            className="h-12 w-10 bg-transparent text-center text-lg font-bold text-neutral-900 outline-none dark:text-white"
          />
        </GlassCard>
      ))}
    </div>
  )
}

export type GlassTagInputProps = {
  tags: string[]
  onChange: (tags: string[]) => void
  placeholder?: string
  className?: string
}

export function GlassTagInput({
  tags,
  onChange,
  placeholder = 'Add tag…',
  className = '',
}: GlassTagInputProps) {
  const [draft, setDraft] = useState('')
  const addTag = () => {
    const t = draft.trim()
    if (!t) return
    if (!tags.includes(t)) onChange([...tags, t])
    setDraft('')
  }
  return (
    <GlassCard blur={8} tint={0.62} className={`flex flex-wrap items-center gap-2 rounded-[20px] p-3 ${className}`}>
      {tags.map((tag) => (
        <span
          key={tag}
          className="inline-flex items-center gap-1 rounded-full bg-sky-500/15 px-3 py-1 text-xs font-semibold text-sky-700 dark:text-sky-300"
        >
          {tag}
          <button
            type="button"
            onClick={() => onChange(tags.filter((t) => t !== tag))}
            aria-label={`Remove ${tag}`}
            className="opacity-70 hover:opacity-100"
          >
            ✕
          </button>
        </span>
      ))}
      <input
        type="text"
        value={draft}
        placeholder={placeholder}
        onChange={(e) => setDraft(e.target.value)}
        onKeyDown={(e) => {
          if (e.key === 'Enter') {
            e.preventDefault()
            addTag()
          }
        }}
        className="min-w-28 flex-1 bg-transparent text-sm text-neutral-900 placeholder-neutral-400 outline-none dark:text-white"
      />
    </GlassCard>
  )
}

export type GlassRatingBarProps = {
  value: number
  max?: number
  onChange?: (rating: number) => void
  className?: string
}

export function GlassRatingBar({
  value,
  max = 5,
  onChange,
  className = '',
}: GlassRatingBarProps) {
  return (
    <GlassCard blur={6} tint={0.58} className={`inline-flex items-center gap-1 rounded-full px-3 py-1.5 ${className}`}>
      {Array.from({ length: max }, (_, i) => {
        const star = i + 1
        const filled = star <= value
        return (
          <button
            key={star}
            type="button"
            onClick={onChange ? () => onChange(star) : undefined}
            aria-label={`${star} stars`}
            className={`text-xl leading-none transition ${
              filled ? 'text-amber-400' : 'text-neutral-400/50'
            }`}
          >
            ★
          </button>
        )
      })}
    </GlassCard>
  )
}

export type GlassColorPickerProps = {
  value: string
  onChange: (color: string) => void
  palette?: string[]
  className?: string
}

const DEFAULT_COLORS = [
  '#007AFF',
  '#5856D6',
  '#AF52DE',
  '#FF2D55',
  '#FF3B30',
  '#FF9500',
  '#34C759',
  '#00C7BE',
  '#1C1C1E',
]

export function GlassColorPicker({
  value,
  onChange,
  palette = DEFAULT_COLORS,
  className = '',
}: GlassColorPickerProps) {
  return (
    <GlassCard blur={8} tint={0.62} className={`flex flex-wrap gap-2.5 rounded-[22px] p-3 ${className}`}>
      {palette.map((color) => {
        const selected = color.toLowerCase() === value.toLowerCase()
        return (
          <button
            key={color}
            type="button"
            onClick={() => onChange(color)}
            aria-label={`Color ${color}`}
            className={`size-8 rounded-full transition ${
              selected ? 'ring-2 ring-sky-500 ring-offset-2' : 'ring-1 ring-white/50'
            }`}
            style={{ backgroundColor: color }}
          />
        )
      })}
    </GlassCard>
  )
}

export type GlassCalendarPickerProps = {
  value: Date
  onChange: (date: Date) => void
  className?: string
}

const MONTHS = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
]

export function GlassCalendarPicker({
  value,
  onChange,
  className = '',
}: GlassCalendarPickerProps) {
  const [monthCursor, setMonthCursor] = useState(
    () => new Date(value.getFullYear(), value.getMonth(), 1),
  )
  const year = monthCursor.getFullYear()
  const month = monthCursor.getMonth()
  const daysInMonth = new Date(year, month + 1, 0).getDate()
  const leading = monthCursor.getDay()

  return (
    <GlassCard blur={10} tint={0.68} className={`w-full max-w-xs rounded-[24px] p-4 ${className}`}>
      <div className="mb-3 flex items-center justify-between">
        <button
          type="button"
          onClick={() => setMonthCursor(new Date(year, month - 1, 1))}
          className="rounded-full px-2.5 py-1 text-sm hover:bg-black/5 dark:hover:bg-white/10"
        >
          ‹
        </button>
        <span className="text-sm font-semibold text-neutral-900 dark:text-white">
          {MONTHS[month]} {year}
        </span>
        <button
          type="button"
          onClick={() => setMonthCursor(new Date(year, month + 1, 1))}
          className="rounded-full px-2.5 py-1 text-sm hover:bg-black/5 dark:hover:bg-white/10"
        >
          ›
        </button>
      </div>
      <div className="mb-1 grid grid-cols-7 text-center text-[11px] font-semibold text-neutral-400">
        {['S', 'M', 'T', 'W', 'T', 'F', 'S'].map((d, idx) => (
          <span key={idx}>{d}</span>
        ))}
      </div>
      <div className="grid grid-cols-7 gap-1 text-center text-[13px]">
        {Array.from({ length: leading }, (_, i) => (
          <span key={`empty-${i}`} />
        ))}
        {Array.from({ length: daysInMonth }, (_, i) => {
          const day = i + 1
          const selected =
            value.getFullYear() === year &&
            value.getMonth() === month &&
            value.getDate() === day
          return (
            <button
              key={day}
              type="button"
              onClick={() => onChange(new Date(year, month, day))}
              className={`mx-auto flex size-8 items-center justify-center rounded-full transition ${
                selected
                  ? 'bg-sky-500 font-bold text-white'
                  : 'text-neutral-800 hover:bg-black/5 dark:text-neutral-100 dark:hover:bg-white/10'
              }`}
            >
              {day}
            </button>
          )
        })}
      </div>
    </GlassCard>
  )
}

export type GlassFormSectionProps = {
  title: string
  subtitle?: string
  children?: ReactNode
  className?: string
}

export function GlassFormSection({
  title,
  subtitle,
  children,
  className = '',
}: GlassFormSectionProps) {
  return (
    <section className={`flex flex-col ${className}`}>
      <h3 className="text-base font-semibold text-neutral-900 dark:text-white">{title}</h3>
      {subtitle && (
        <p className="mt-0.5 text-[12.5px] text-neutral-500 dark:text-neutral-400">
          {subtitle}
        </p>
      )}
      <div className="mt-2.5 flex flex-col gap-3">{children}</div>
    </section>
  )
}

export type GlassFormRowProps = {
  label: string
  hint?: string
  required?: boolean
  control: ReactNode
  className?: string
}

export function GlassFormRow({
  label,
  hint,
  required = false,
  control,
  className = '',
}: GlassFormRowProps) {
  return (
    <div className={`flex flex-col gap-1.5 ${className}`}>
      <div className="flex items-center justify-between px-1">
        <span className="text-[13px] font-semibold text-neutral-900 dark:text-white">
          {label}
          {required ? ' *' : ''}
        </span>
        {hint && <span className="text-[11.5px] text-neutral-500">{hint}</span>}
      </div>
      {control}
    </div>
  )
}
