'use client'

import { useState, type ReactNode } from 'react'

import { GlassButton, type GlassButtonSize } from './glass-button'
import { GlassCard } from './glass-card'
import { GlassLayer, type GlassMaterial } from './glass-layer'

export type GlassNavDestination = {
  id: string
  label: string
  icon: ReactNode
  selectedIcon?: ReactNode
  badge?: string | number
}

export type GlassScaffoldProps = {
  children?: ReactNode
  appBar?: ReactNode
  bottomNavigationBar?: ReactNode
  floatingActionButton?: ReactNode
  drawer?: ReactNode
  endDrawer?: ReactNode
  className?: string
  contentClassName?: string
}

export function GlassScaffold({
  children,
  appBar,
  bottomNavigationBar,
  floatingActionButton,
  drawer,
  endDrawer,
  className = '',
  contentClassName = '',
}: GlassScaffoldProps) {
  return (
    <div className={`relative flex min-h-screen w-full flex-col overflow-x-clip ${className}`}>
      {appBar && <div className="sticky top-0 z-30">{appBar}</div>}
      <div className="flex flex-1">
        {drawer && <aside className="hidden lg:block">{drawer}</aside>}
        <main className={`flex-1 ${contentClassName}`}>{children}</main>
        {endDrawer && <aside className="hidden xl:block">{endDrawer}</aside>}
      </div>
      {floatingActionButton && (
        <div className="pointer-events-auto fixed right-5 bottom-24 z-40">
          {floatingActionButton}
        </div>
      )}
      {bottomNavigationBar && (
        <div className="sticky bottom-0 z-30">{bottomNavigationBar}</div>
      )}
    </div>
  )
}

export type GlassAppBarProps = {
  title?: ReactNode
  leading?: ReactNode
  actions?: ReactNode
  bottom?: ReactNode
  className?: string
}

export function GlassAppBar({
  title,
  leading,
  actions,
  bottom,
  className = '',
}: GlassAppBarProps) {
  return (
    <header className={`px-3 pt-2 ${className}`}>
      <div
        data-glass-host
        className="relative flex flex-col rounded-[26px] border border-black/10 bg-white/70 px-3 py-2 backdrop-blur-xl dark:border-white/15 dark:bg-neutral-900/65"
      >
        <GlassLayer material="clear" swell={false} pull={false} blur={10} tint={0.68} />
        <div className="relative z-10 flex min-h-11 items-center justify-between gap-2">
          <div className="flex min-w-10 items-center gap-2">{leading}</div>
          <div className="truncate text-center text-base font-semibold text-neutral-900 dark:text-white">
            {title}
          </div>
          <div className="flex min-w-10 items-center justify-end gap-1.5">{actions}</div>
        </div>
        {bottom && <div className="relative z-10 mt-1.5">{bottom}</div>}
      </div>
    </header>
  )
}

export type GlassNavigationBarProps = {
  destinations: GlassNavDestination[]
  selectedIndex: number
  onDestinationSelected: (index: number) => void
  className?: string
}

export function GlassNavigationBar({
  destinations,
  selectedIndex,
  onDestinationSelected,
  className = '',
}: GlassNavigationBarProps) {
  return (
    <nav className={`px-3 pb-3 ${className}`} aria-label="Bottom navigation">
      <div
        data-glass-host
        className="relative mx-auto flex max-w-2xl items-center justify-around rounded-full border border-black/10 bg-white/75 px-2 py-1.5 backdrop-blur-xl dark:border-white/15 dark:bg-neutral-900/70"
      >
        <GlassLayer material="clear" swell={false} pull={false} blur={14} tint={0.72} />
        {destinations.map((dest, i) => {
          const active = i === selectedIndex
          return (
            <button
              key={dest.id}
              type="button"
              onClick={() => onDestinationSelected(i)}
              className={`relative z-10 flex flex-1 flex-col items-center gap-0.5 rounded-full px-2 py-1.5 text-[11px] font-medium transition ${
                active
                  ? 'bg-sky-500/15 font-semibold text-sky-600 dark:text-sky-400'
                  : 'text-neutral-600 hover:text-neutral-900 dark:text-neutral-400 dark:hover:text-white'
              }`}
            >
              <span className="relative inline-flex items-center justify-center">
                {active && dest.selectedIcon ? dest.selectedIcon : dest.icon}
                {dest.badge != null && (
                  <span className="absolute -top-1.5 -right-2.5 rounded-full bg-rose-500 px-1.5 py-0.2 text-[9px] font-bold text-white">
                    {dest.badge}
                  </span>
                )}
              </span>
              <span className="truncate">{dest.label}</span>
            </button>
          )
        })}
      </div>
    </nav>
  )
}

export type GlassNavigationRailProps = {
  destinations: GlassNavDestination[]
  selectedIndex: number
  onDestinationSelected: (index: number) => void
  header?: ReactNode
  footer?: ReactNode
  extended?: boolean
  className?: string
}

export function GlassNavigationRail({
  destinations,
  selectedIndex,
  onDestinationSelected,
  header,
  footer,
  extended = false,
  className = '',
}: GlassNavigationRailProps) {
  return (
    <GlassCard
      blur={14}
      tint={0.72}
      className={`flex h-full flex-col justify-between rounded-[28px] p-3 ${extended ? 'w-56' : 'w-20 items-center'} ${className}`}
    >
      <div className="flex w-full flex-col gap-2">
        {header && <div className="mb-2">{header}</div>}
        {destinations.map((dest, i) => {
          const active = i === selectedIndex
          return (
            <button
              key={dest.id}
              type="button"
              onClick={() => onDestinationSelected(i)}
              className={`flex items-center gap-3 rounded-2xl px-3 py-2.5 text-sm font-medium transition ${
                extended ? 'justify-start' : 'flex-col gap-1 px-1.5 text-[11px]'
              } ${
                active
                  ? 'bg-sky-500/15 font-semibold text-sky-600 dark:text-sky-400'
                  : 'text-neutral-600 hover:bg-black/5 dark:text-neutral-400 dark:hover:bg-white/10'
              }`}
            >
              <span>{active && dest.selectedIcon ? dest.selectedIcon : dest.icon}</span>
              <span className="truncate">{dest.label}</span>
            </button>
          )
        })}
      </div>
      {footer && <div className="mt-4 w-full">{footer}</div>}
    </GlassCard>
  )
}

export type GlassNavigationDrawerProps = {
  destinations: GlassNavDestination[]
  selectedIndex: number
  onDestinationSelected: (index: number) => void
  header?: ReactNode
  footer?: ReactNode
  className?: string
}

export function GlassNavigationDrawer({
  destinations,
  selectedIndex,
  onDestinationSelected,
  header,
  footer,
  className = '',
}: GlassNavigationDrawerProps) {
  return (
    <GlassNavigationRail
      destinations={destinations}
      selectedIndex={selectedIndex}
      onDestinationSelected={onDestinationSelected}
      header={header}
      footer={footer}
      extended
      className={`w-72 ${className}`}
    />
  )
}

export type GlassBottomAppBarProps = {
  actions: ReactNode
  trailingAction?: ReactNode
  className?: string
}

export function GlassBottomAppBar({ actions, trailingAction, className = '' }: GlassBottomAppBarProps) {
  return (
    <div className={`px-3 pb-3 ${className}`}>
      <GlassCard blur={14} tint={0.72} className="flex items-center justify-between rounded-full px-4 py-2">
        <div className="flex items-center gap-2">{actions}</div>
        {trailingAction && <div>{trailingAction}</div>}
      </GlassCard>
    </div>
  )
}

export type GlassTabBarProps = {
  tabs: string[]
  selectedIndex: number
  onChange: (index: number) => void
  className?: string
}

export function GlassTabBar({ tabs, selectedIndex, onChange, className = '' }: GlassTabBarProps) {
  return (
    <GlassCard blur={8} tint={0.6} className={`inline-flex items-center gap-1 rounded-full p-1 ${className}`}>
      {tabs.map((tab, i) => {
        const active = i === selectedIndex
        return (
          <button
            key={tab}
            type="button"
            onClick={() => onChange(i)}
            className={`rounded-full px-3.5 py-1.5 text-[13px] transition ${
              active
                ? 'bg-sky-500/18 font-semibold text-sky-600 dark:text-sky-400'
                : 'font-medium text-neutral-600 hover:text-neutral-900 dark:text-neutral-400 dark:hover:text-white'
            }`}
          >
            {tab}
          </button>
        )
      })}
    </GlassCard>
  )
}

export type GlassBreadcrumbsProps = {
  items: string[]
  onSelect?: (index: number) => void
  className?: string
}

export function GlassBreadcrumbs({ items, onSelect, className = '' }: GlassBreadcrumbsProps) {
  return (
    <GlassCard blur={6} tint={0.58} className={`inline-flex flex-wrap items-center gap-1.5 rounded-full px-4 py-1.5 text-[13px] ${className}`}>
      {items.map((item, i) => (
        <span key={`${item}-${i}`} className="inline-flex items-center gap-1.5">
          {i > 0 && <span className="text-neutral-400">/</span>}
          <button
            type="button"
            onClick={onSelect ? () => onSelect(i) : undefined}
            className={
              i === items.length - 1
                ? 'font-semibold text-neutral-900 dark:text-white'
                : 'font-medium text-neutral-500 hover:text-neutral-900 dark:text-neutral-400'
            }
          >
            {item}
          </button>
        </span>
      ))}
    </GlassCard>
  )
}

export type GlassPaginationProps = {
  pageCount: number
  currentPage: number
  onPageChange: (page: number) => void
  className?: string
}

export function GlassPagination({
  pageCount,
  currentPage,
  onPageChange,
  className = '',
}: GlassPaginationProps) {
  const pages = Array.from({ length: pageCount }, (_, i) => i + 1)
  return (
    <GlassCard blur={8} tint={0.62} className={`inline-flex items-center gap-1 rounded-full p-1 ${className}`}>
      <button
        type="button"
        disabled={currentPage <= 1}
        onClick={() => onPageChange(currentPage - 1)}
        className="flex size-8 items-center justify-center rounded-full text-sm text-neutral-600 disabled:opacity-40 dark:text-neutral-300"
      >
        ‹
      </button>
      {pages.map((p) => (
        <button
          key={p}
          type="button"
          onClick={() => onPageChange(p)}
          className={`flex size-8 items-center justify-center rounded-full text-[13px] font-semibold transition ${
            p === currentPage
              ? 'bg-sky-500 text-white'
              : 'text-neutral-700 hover:bg-black/5 dark:text-neutral-200 dark:hover:bg-white/10'
          }`}
        >
          {p}
        </button>
      ))}
      <button
        type="button"
        disabled={currentPage >= pageCount}
        onClick={() => onPageChange(currentPage + 1)}
        className="flex size-8 items-center justify-center rounded-full text-sm text-neutral-600 disabled:opacity-40 dark:text-neutral-300"
      >
        ›
      </button>
    </GlassCard>
  )
}

export type GlassIconButtonProps = {
  icon: ReactNode
  onClick?: () => void
  size?: GlassButtonSize
  selected?: boolean
  material?: GlassMaterial
  label?: string
  className?: string
}

export function GlassIconButton({
  icon,
  onClick,
  size = 'md',
  selected = false,
  material = 'clear',
  label,
  className = '',
}: GlassIconButtonProps) {
  const dim = { sm: 'size-8', md: 'size-10', lg: 'size-12', xl: 'size-14' }[size]
  return (
    <GlassButton
      material={selected ? 'tinted' : material}
      size={size}
      onClick={onClick}
      aria-label={label}
      className={`${dim} !px-0 justify-center ${selected ? 'bg-sky-500 text-white' : ''} ${className}`}
    >
      {icon}
    </GlassButton>
  )
}

export type GlassFloatingActionButtonProps = {
  icon: ReactNode
  label?: string
  onClick?: () => void
  mini?: boolean
  material?: GlassMaterial
  className?: string
}

export function GlassFloatingActionButton({
  icon,
  label,
  onClick,
  mini = false,
  material = 'tinted',
  className = '',
}: GlassFloatingActionButtonProps) {
  return (
    <GlassButton
      material={material}
      size={mini ? 'md' : 'lg'}
      icon={icon}
      iconPosition="start"
      onClick={onClick}
      className={`${material === 'tinted' ? 'bg-sky-500 text-white shadow-lg shadow-sky-500/25' : ''} ${
        label ? '' : mini ? 'size-11 !px-0 justify-center' : 'size-14 !px-0 justify-center'
      } ${className}`}
    >
      {label}
    </GlassButton>
  )
}

export type GlassOutlinedButtonProps = {
  children?: ReactNode
  icon?: ReactNode
  size?: GlassButtonSize
  onClick?: () => void
  className?: string
}

export function GlassOutlinedButton({
  children,
  icon,
  size = 'md',
  onClick,
  className = '',
}: GlassOutlinedButtonProps) {
  return (
    <GlassButton
      tint={0.15}
      size={size}
      icon={icon}
      iconPosition="start"
      onClick={onClick}
      className={`border border-neutral-900/20 dark:border-white/25 ${className}`}
    >
      {children}
    </GlassButton>
  )
}

export type GlassTextButtonProps = {
  children?: ReactNode
  icon?: ReactNode
  size?: GlassButtonSize
  onClick?: () => void
  className?: string
}

export function GlassTextButton({
  children,
  icon,
  size = 'md',
  onClick,
  className = '',
}: GlassTextButtonProps) {
  return (
    <GlassButton
      tint={0.08}
      size={size}
      icon={icon}
      iconPosition="start"
      onClick={onClick}
      className={`border-transparent text-sky-600 shadow-none dark:text-sky-400 ${className}`}
    >
      {children}
    </GlassButton>
  )
}

export type GlassFilledButtonProps = {
  children?: ReactNode
  icon?: ReactNode
  size?: GlassButtonSize
  onClick?: () => void
  className?: string
}

export function GlassFilledButton({
  children,
  icon,
  size = 'md',
  onClick,
  className = '',
}: GlassFilledButtonProps) {
  return (
    <GlassButton
      material="tinted"
      size={size}
      icon={icon}
      iconPosition="start"
      onClick={onClick}
      className={`bg-sky-500 text-white ${className}`}
    >
      {children}
    </GlassButton>
  )
}

export type GlassElevatedButtonProps = {
  children?: ReactNode
  icon?: ReactNode
  size?: GlassButtonSize
  onClick?: () => void
  className?: string
}

export function GlassElevatedButton({
  children,
  icon,
  size = 'md',
  onClick,
  className = '',
}: GlassElevatedButtonProps) {
  return (
    <GlassButton
      material="clear"
      tint={0.78}
      size={size}
      icon={icon}
      iconPosition="start"
      onClick={onClick}
      className={`shadow-md ${className}`}
    >
      {children}
    </GlassButton>
  )
}

export type GlassSplitButtonProps = {
  label: string
  icon?: ReactNode
  onClick?: () => void
  onMenuClick?: () => void
  material?: GlassMaterial
  className?: string
}

export function GlassSplitButton({
  label,
  icon,
  onClick,
  onMenuClick,
  material = 'clear',
  className = '',
}: GlassSplitButtonProps) {
  const [openCount, setOpenCount] = useState(0)
  return (
    <div
      data-glass-host
      className={`relative inline-flex h-10 items-center overflow-hidden rounded-full border border-black/10 bg-white/65 dark:border-white/15 dark:bg-white/10 ${
        material === 'tinted' ? 'bg-sky-500 text-white' : ''
      } ${className}`}
    >
      <GlassLayer material={material} />
      <button
        type="button"
        onClick={onClick}
        className="relative z-10 inline-flex h-full items-center gap-2 pr-3 pl-4 text-sm font-semibold"
      >
        {icon}
        <span>{label}</span>
      </button>
      <span className="relative z-10 h-4 w-px bg-current opacity-20" />
      <button
        type="button"
        aria-label="More options"
        aria-expanded={openCount % 2 === 1}
        onClick={() => {
          setOpenCount((c) => c + 1)
          onMenuClick?.()
        }}
        className="relative z-10 inline-flex h-full items-center px-3 text-xs"
      >
        ▾
      </button>
    </div>
  )
}
