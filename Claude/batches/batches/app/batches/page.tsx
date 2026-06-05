'use client'

import { useState } from 'react'
import Link from 'next/link'
import { useBatches, useBranches, useSections, useSectionMembers } from '@/hooks/useQueries'
import { ChevronRight, Users } from 'lucide-react'

const COLLEGE_ID = 'c1000000-0000-4000-a000-000000000001'

function SectionMemberList({ sectionId }: { sectionId: string }) {
  const { data: members, isLoading } = useSectionMembers(sectionId)

  if (isLoading) return (
    <div style={{ padding: '16px 0', display: 'flex', flexDirection: 'column', gap: 8 }}>
      {Array.from({ length: 3 }).map((_, i) => (
        <div key={i} className="skeleton" style={{ height: 40, borderRadius: 6 }} />
      ))}
    </div>
  )

  if (!members?.length) return (
    <p className="font-mono" style={{ fontSize: 12, color: 'var(--text-faint)', padding: '16px 0' }}>No members yet.</p>
  )

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 6, padding: '12px 0' }}>
      {members.map(m => (
        <Link key={m.roll_number} href={`/profile/${m.roll_number}`} style={{ textDecoration: 'none' }}>
          <div style={{
            display: 'flex', alignItems: 'center', justifyContent: 'space-between',
            padding: '10px 14px', borderRadius: 6,
            background: 'var(--surface-2)', border: '1px solid transparent',
            transition: 'border-color 0.15s',
          }}
            onMouseEnter={e => (e.currentTarget.style.borderColor = 'var(--border)')}
            onMouseLeave={e => (e.currentTarget.style.borderColor = 'transparent')}
          >
            <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
              <div style={{
                width: 32, height: 32, borderRadius: '50%',
                background: 'rgba(245,166,35,0.15)', border: '1px solid rgba(245,166,35,0.2)',
                display: 'flex', alignItems: 'center', justifyContent: 'center',
                fontFamily: 'Syne, sans-serif', fontSize: 12, fontWeight: 700, color: 'var(--amber)',
              }}>
                {m.users?.name.charAt(0)}
              </div>
              <div>
                <div className="font-syne" style={{ fontSize: 13, fontWeight: 600 }}>{m.users?.name}</div>
                <div className="font-mono" style={{ fontSize: 11, color: 'var(--text-dim)' }}>{m.roll_number}</div>
              </div>
            </div>
            <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
              {m.role === 'section_admin' && (
                <span className="tag" style={{ color: 'var(--amber)', borderColor: 'rgba(245,166,35,0.3)' }}>admin</span>
              )}
              <span className="tag" style={{ textTransform: 'capitalize' }}>{m.users?.role}</span>
            </div>
          </div>
        </Link>
      ))}
    </div>
  )
}

function SectionAccordion({ section }: { section: any }) {
  const [open, setOpen] = useState(false)
  const { data: members } = useSectionMembers(section.id)

  return (
    <div style={{ border: '1px solid var(--border)', borderRadius: 6, overflow: 'hidden' }}>
      <button
        onClick={() => setOpen(o => !o)}
        style={{
          width: '100%', display: 'flex', alignItems: 'center', justifyContent: 'space-between',
          padding: '12px 16px', background: 'var(--surface-2)',
          border: 'none', cursor: 'pointer', color: 'var(--text)',
        }}
      >
        <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
          <ChevronRight size={14} color="var(--text-dim)" style={{ transform: open ? 'rotate(90deg)' : 'none', transition: 'transform 0.2s' }} />
          <span className="font-syne" style={{ fontSize: 13, fontWeight: 600 }}>{section.name}</span>
          <span className="font-mono" style={{ fontSize: 11, color: 'var(--text-dim)' }}>{section.branches?.code}</span>
        </div>
        <div style={{ display: 'flex', alignItems: 'center', gap: 6 }}>
          <Users size={12} color="var(--text-dim)" />
          <span className="font-mono" style={{ fontSize: 11, color: 'var(--text-dim)' }}>
            {members?.length ?? '—'}
          </span>
        </div>
      </button>
      {open && (
        <div style={{ padding: '0 16px', borderTop: '1px solid var(--border)', background: 'var(--surface)' }}>
          <SectionMemberList sectionId={section.id} />
        </div>
      )}
    </div>
  )
}

function BatchPanel({ batch }: { batch: any }) {
  const [open, setOpen] = useState(false)
  const { data: sections, isLoading } = useSections(open ? batch.id : '')

  return (
    <div className="card animate-fade-up" style={{ overflow: 'hidden' }}>
      <button
        onClick={() => setOpen(o => !o)}
        style={{
          width: '100%', display: 'flex', alignItems: 'center', justifyContent: 'space-between',
          padding: '24px 28px', background: 'transparent',
          border: 'none', cursor: 'pointer', color: 'var(--text)',
        }}
      >
        <div style={{ display: 'flex', alignItems: 'center', gap: 16 }}>
          <ChevronRight
            size={16} color="var(--amber)"
            style={{ transform: open ? 'rotate(90deg)' : 'none', transition: 'transform 0.25s' }}
          />
          <div style={{ textAlign: 'left' }}>
            <div className="font-syne" style={{ fontSize: 22, fontWeight: 800, letterSpacing: '-0.5px' }}>{batch.label}</div>
            <div className="font-mono" style={{ fontSize: 11, color: 'var(--text-dim)', marginTop: 2 }}>BATCH · {batch.year}</div>
          </div>
        </div>
        <div className="font-mono" style={{ fontSize: 11, color: 'var(--amber)' }}>
          {open ? 'Collapse' : 'View sections →'}
        </div>
      </button>

      {open && (
        <div style={{ padding: '0 28px 28px', borderTop: '1px solid var(--border)' }}>
          {isLoading ? (
            <div style={{ display: 'flex', flexDirection: 'column', gap: 8, paddingTop: 16 }}>
              {Array.from({ length: 3 }).map((_, i) => (
                <div key={i} className="skeleton" style={{ height: 44, borderRadius: 6 }} />
              ))}
            </div>
          ) : sections?.length ? (
            <div style={{ display: 'flex', flexDirection: 'column', gap: 8, paddingTop: 16 }}>
              {sections.map(s => <SectionAccordion key={s.id} section={s} />)}
            </div>
          ) : (
            <p className="font-mono" style={{ fontSize: 12, color: 'var(--text-faint)', paddingTop: 16 }}>No sections found.</p>
          )}
        </div>
      )}
    </div>
  )
}

export default function BatchesPage() {
  const { data: batches, isLoading } = useBatches(COLLEGE_ID)

  return (
    <div style={{ maxWidth: 1200, margin: '0 auto', padding: '48px 24px' }}>
      <div className="animate-fade-up" style={{ marginBottom: 48 }}>
        <div className="font-mono" style={{ fontSize: 11, color: 'var(--amber)', letterSpacing: '0.15em', marginBottom: 12 }}>
          IITH / BATCHES
        </div>
        <h1 className="font-syne" style={{ fontSize: 44, fontWeight: 800, letterSpacing: '-1px', marginBottom: 12 }}>
          Batch Directory
        </h1>
        <p className="font-lora" style={{ fontSize: 16, color: 'var(--text-dim)' }}>
          Browse students by graduation year, branch, and section.
        </p>
      </div>

      <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
        {isLoading ? (
          Array.from({ length: 4 }).map((_, i) => (
            <div key={i} className="skeleton" style={{ height: 80, borderRadius: 8 }} />
          ))
        ) : (
          batches?.map(batch => <BatchPanel key={batch.id} batch={batch} />)
        )}
      </div>
    </div>
  )
}
