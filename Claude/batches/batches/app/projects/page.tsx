'use client'

import { useState } from 'react'
import { useAllProjects } from '@/hooks/useQueries'
import { GitBranch, Users, ExternalLink, Clock } from 'lucide-react'
import Link from 'next/link'
import type { ProjectStatus } from '@/types'

const COLLEGE_ID = 'c1000000-0000-4000-a000-000000000001'

const STATUS_COLORS: Record<ProjectStatus, { bg: string; color: string; label: string }> = {
  open:        { bg: 'rgba(74,222,128,0.1)',  color: 'var(--green)', label: 'Open' },
  in_progress: { bg: 'rgba(245,166,35,0.1)',  color: 'var(--amber)', label: 'In Progress' },
  completed:   { bg: 'rgba(96,165,250,0.1)',  color: 'var(--blue)',  label: 'Completed' },
  archived:    { bg: 'rgba(100,100,100,0.1)', color: 'var(--text-faint)', label: 'Archived' },
}

function ProjectCard({ project }: { project: any }) {
  const status = STATUS_COLORS[project.status as ProjectStatus]
  const memberCount = project.project_members?.length ?? 0
  const spotsLeft = project.max_members - memberCount

  return (
    <div className="card animate-fade-up" style={{ padding: '24px 28px', display: 'flex', flexDirection: 'column', gap: 16 }}>

      {/* Header */}
      <div style={{ display: 'flex', alignItems: 'flex-start', justifyContent: 'space-between', gap: 12 }}>
        <div style={{ flex: 1 }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 10, marginBottom: 8 }}>
            <span style={{
              padding: '3px 10px', borderRadius: 20, fontSize: 11,
              fontFamily: 'JetBrains Mono, monospace', fontWeight: 500,
              background: status.bg, color: status.color,
            }}>
              {status.label}
            </span>
            {project.repo_url && (
              <a href={project.repo_url} target="_blank" rel="noreferrer"
                style={{ color: 'var(--text-dim)', display: 'flex', alignItems: 'center', gap: 4 }}>
                <GitBranch size={12} />
                <span className="font-mono" style={{ fontSize: 10 }}>repo</span>
              </a>
            )}
          </div>
          <h3 className="font-syne" style={{ fontSize: 18, fontWeight: 700, marginBottom: 8, lineHeight: 1.3 }}>
            {project.title}
          </h3>
          <p className="font-lora" style={{ fontSize: 14, color: 'var(--text-dim)', lineHeight: 1.7 }}>
            {project.description}
          </p>
        </div>
      </div>

      {/* Tags */}
      {project.tags?.length > 0 && (
        <div style={{ display: 'flex', flexWrap: 'wrap', gap: 6 }}>
          {project.tags.map((tag: string) => (
            <span key={tag} className="tag">{tag}</span>
          ))}
        </div>
      )}

      {/* Footer */}
      <div style={{
        display: 'flex', alignItems: 'center', justifyContent: 'space-between',
        paddingTop: 12, borderTop: '1px solid var(--border)',
      }}>
        <Link href={`/profile/${project.created_by}`} style={{ textDecoration: 'none', display: 'flex', alignItems: 'center', gap: 8 }}>
          <div style={{
            width: 28, height: 28, borderRadius: '50%',
            background: 'rgba(245,166,35,0.15)', border: '1px solid rgba(245,166,35,0.2)',
            display: 'flex', alignItems: 'center', justifyContent: 'center',
            fontFamily: 'Syne, sans-serif', fontSize: 11, fontWeight: 700, color: 'var(--amber)',
          }}>
            {project.users?.name?.charAt(0)}
          </div>
          <span className="font-mono" style={{ fontSize: 11, color: 'var(--text-dim)' }}>
            {project.users?.name}
          </span>
        </Link>

        <div style={{ display: 'flex', alignItems: 'center', gap: 16 }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 5 }}>
            <Users size={12} color="var(--text-dim)" />
            <span className="font-mono" style={{ fontSize: 11, color: 'var(--text-dim)' }}>
              {memberCount}/{project.max_members}
            </span>
            {project.status === 'open' && spotsLeft > 0 && (
              <span className="font-mono" style={{ fontSize: 10, color: 'var(--green)' }}>
                ({spotsLeft} open)
              </span>
            )}
          </div>
          <div style={{ display: 'flex', alignItems: 'center', gap: 5 }}>
            <Clock size={12} color="var(--text-faint)" />
            <span className="font-mono" style={{ fontSize: 10, color: 'var(--text-faint)' }}>
              {new Date(project.created_at).toLocaleDateString('en-IN', { month: 'short', year: 'numeric' })}
            </span>
          </div>
        </div>
      </div>
    </div>
  )
}

const ALL_STATUSES: ProjectStatus[] = ['open', 'in_progress', 'completed', 'archived']

export default function ProjectsPage() {
  const [filter, setFilter] = useState<ProjectStatus | 'all'>('all')
  const { data: projects, isLoading } = useAllProjects(COLLEGE_ID)

  const filtered = filter === 'all'
    ? projects
    : projects?.filter(p => p.status === filter)

  const counts = ALL_STATUSES.reduce((acc, s) => {
    acc[s] = projects?.filter(p => p.status === s).length ?? 0
    return acc
  }, {} as Record<ProjectStatus, number>)

  return (
    <div style={{ maxWidth: 1200, margin: '0 auto', padding: '48px 24px' }}>

      <div className="animate-fade-up" style={{ marginBottom: 48 }}>
        <div className="font-mono" style={{ fontSize: 11, color: 'var(--amber)', letterSpacing: '0.15em', marginBottom: 12 }}>
          IITH / PROJECTS
        </div>
        <h1 className="font-syne" style={{ fontSize: 44, fontWeight: 800, letterSpacing: '-1px', marginBottom: 12 }}>
          Open Initiatives
        </h1>
        <p className="font-lora" style={{ fontSize: 16, color: 'var(--text-dim)' }}>
          Ideas that need hands. Find a project to join, or post your own.
        </p>
      </div>

      {/* Filter bar */}
      <div style={{ display: 'flex', gap: 8, marginBottom: 32, flexWrap: 'wrap' }}>
        {[{ key: 'all', label: `All (${projects?.length ?? 0})` },
          ...ALL_STATUSES.map(s => ({ key: s, label: `${STATUS_COLORS[s].label} (${counts[s]})` }))
        ].map(f => (
          <button
            key={f.key}
            onClick={() => setFilter(f.key as any)}
            className="font-mono"
            style={{
              padding: '6px 16px', borderRadius: 20, fontSize: 11, cursor: 'pointer',
              border: '1px solid',
              borderColor: filter === f.key ? 'var(--amber)' : 'var(--border)',
              background: filter === f.key ? 'rgba(245,166,35,0.1)' : 'transparent',
              color: filter === f.key ? 'var(--amber)' : 'var(--text-dim)',
              transition: 'all 0.15s',
            }}
          >
            {f.label}
          </button>
        ))}
      </div>

      {/* Grid */}
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fill, minmax(480px, 1fr))', gap: 20 }}>
        {isLoading ? (
          Array.from({ length: 4 }).map((_, i) => (
            <div key={i} className="skeleton" style={{ height: 220, borderRadius: 8 }} />
          ))
        ) : filtered?.length ? (
          filtered.map(p => <ProjectCard key={p.id} project={p} />)
        ) : (
          <p className="font-mono" style={{ fontSize: 13, color: 'var(--text-faint)', gridColumn: '1/-1' }}>
            No projects found for this filter.
          </p>
        )}
      </div>
    </div>
  )
}
