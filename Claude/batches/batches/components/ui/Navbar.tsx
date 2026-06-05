'use client'

import Link from 'next/link'
import { usePathname } from 'next/navigation'

const links = [
  { href: '/',          label: 'Home' },
  { href: '/batches',   label: 'Batches' },
  { href: '/companies', label: 'Companies' },
  { href: '/projects',  label: 'Projects' },
]

export function Navbar() {
  const pathname = usePathname()

  return (
    <header
      style={{
        borderBottom: '1px solid var(--border)',
        background: 'rgba(12,12,15,0.85)',
        backdropFilter: 'blur(12px)',
        position: 'sticky',
        top: 0,
        zIndex: 50,
      }}
    >
      <div
        style={{
          maxWidth: 1200,
          margin: '0 auto',
          padding: '0 24px',
          height: 60,
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'space-between',
        }}
      >
        {/* Logo */}
        <Link href="/" style={{ textDecoration: 'none' }}>
          <span
            className="font-syne"
            style={{ fontSize: 20, fontWeight: 800, color: 'var(--text)', letterSpacing: '-0.5px' }}
          >
            bat<span style={{ color: 'var(--amber)' }}>ch</span>es
          </span>
        </Link>

        {/* Nav links */}
        <nav style={{ display: 'flex', gap: 4 }}>
          {links.map(link => {
            const active = pathname === link.href || (link.href !== '/' && pathname.startsWith(link.href))
            return (
              <Link
                key={link.href}
                href={link.href}
                className="font-syne"
                style={{
                  padding: '6px 14px',
                  borderRadius: 6,
                  fontSize: 13,
                  fontWeight: 600,
                  letterSpacing: '0.02em',
                  textDecoration: 'none',
                  color: active ? 'var(--amber)' : 'var(--text-dim)',
                  background: active ? 'rgba(245,166,35,0.08)' : 'transparent',
                  transition: 'color 0.15s, background 0.15s',
                }}
              >
                {link.label}
              </Link>
            )
          })}
        </nav>

        {/* Right slot */}
        <div style={{ width: 100 }} />
      </div>
    </header>
  )
}
