'use client'

import { use } from 'react'
import { useUser, useProfile, useUserSkills, useUserProjects, useCompanies, useCompanyEmployees } from '@/hooks/useQueries'
import { Link2, ExternalLink, Globe, Phone, Mail, CheckCircle, Code2 } from 'lucide-react'
import Link from 'next/link'

const COLLEGE_ID = 'c1000000-0000-4000-a000-000000000001'

const PROFICIENCY_COLOR: Record<string, string> = {
  expert: 'var(--amber)',
  intermediate: 'var(--blue)',
  beginner: 'var(--text-dim)',
}

function CompanyBadge({ rollNumber }: { rollNumber: string }) {
  const { data: companies } = useCompanies(COLLEGE_ID)

  // Find company for this user by checking each company's employees
  // We use a simpler approach: fetch all company employees and find matches
  // For now show nothing if not found — would be optimised with a dedicated query in production
  return null
}

export default function ProfilePage({ params }: { params: Promise<{ roll_number: string }> }) {
  const { roll_number } = use(params)

  const { data: user, isLoading: loadingUser } = useUser(roll_number)
  const { data: profile, isLoading: loadingProfile } = useProfile(roll_number)
  const { data: skills, isLoading: loadingSkills } = useUserSkills(roll_number)
  const { data: projects, isLoading: loadingProjects } = useUserProjects(roll_number)

  if (loadingUser) return (
    <div style={{ maxWidth: 900, margin: '0 auto', padding: '48px 24px' }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
        <div className="skeleton" style={{ height: 140, borderRadius: 8 }} />
        <div className="skeleton" style={{ height: 100, borderRadius: 8 }} />
        <div className="skeleton" style={{ height: 160, borderRadius: 8 }} />
      </div>
    </div>
  )

  if (!user) return (
    <div style={{ maxWidth: 900, margin: '0 auto', padding: '48px 24px' }}>
      <p className="font-mono" style={{ color: 'var(--text-faint)' }}>Student not found: {roll_number}</p>
    </div>
  )

  // Group skills by category
  const skillsByCategory = skills?.reduce((acc: Record<string, typeof skills>, s) => {
    const cat = s.skills?.category ?? 'Other'
    if (!acc[cat]) acc[cat] = []
    acc[cat].push(s)
    return acc
  }, {}) ?? {}

  const roleColor = user.role === 'alumni' ? 'var(--blue)' : user.role === 'admin' ? 'var(--amber)' : 'var(--green)'

  return (
    <div style={{ maxWidth: 900, margin: '0 auto', padding: '48px 24px' }}>

      {/* Breadcrumb */}
      <div className="font-mono animate-fade-up" style={{ fontSize: 11, color: 'var(--text-faint)', marginBottom: 32, display: 'flex', gap: 8 }}>
        <Link href="/batches" style={{ color: 'var(--text-dim)', textDecoration: 'none' }}>Batches</Link>
        <span>/</span>
        <span style={{ color: 'var(--amber)' }}>{roll_number}</span>
      </div>

      {/* Hero card */}
      <div className="card animate-fade-up" style={{ padding: '32px 36px', marginBottom: 20 }}>
        <div style={{ display: 'flex', alignItems: 'flex-start', justifyContent: 'space-between', gap: 20, flexWrap: 'wrap' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 20 }}>
            {/* Avatar */}
            <div style={{
              width: 72, height: 72, borderRadius: '50%', flexShrink: 0,
              background: 'rgba(245,166,35,0.12)', border: '2px solid rgba(245,166,35,0.3)',
              display: 'flex', alignItems: 'center', justifyContent: 'center',
              fontFamily: 'Syne, sans-serif', fontSize: 28, fontWeight: 800, color: 'var(--amber)',
            }}>
              {user.name.charAt(0)}
            </div>
            <div>
              <div style={{ display: 'flex', alignItems: 'center', gap: 10, marginBottom: 4 }}>
                <h1 className="font-syne" style={{ fontSize: 28, fontWeight: 800, letterSpacing: '-0.5px' }}>
                  {user.name}
                </h1>
                <span style={{
                  padding: '2px 10px', borderRadius: 20, fontSize: 11,
                  fontFamily: 'JetBrains Mono, monospace',
                  background: `${roleColor}18`, color: roleColor,
                  textTransform: 'capitalize',
                }}>
                  {user.role}
                </span>
              </div>
              <div className="font-mono" style={{ fontSize: 13, color: 'var(--amber)', marginBottom: 6 }}>
                {roll_number}
              </div>
              {profile?.bio && (
                <p className="font-lora" style={{ fontSize: 15, color: 'var(--text-dim)', maxWidth: 480, lineHeight: 1.7 }}>
                  {profile.bio}
                </p>
              )}
            </div>
          </div>

          {/* Contact links */}
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, alignItems: 'flex-end' }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: 6 }}>
              <Mail size={13} color="var(--text-dim)" />
              <a href={`mailto:${user.college_email}`} className="font-mono"
                style={{ fontSize: 12, color: 'var(--text-dim)', textDecoration: 'none' }}>
                {user.college_email}
              </a>
            </div>
            {profile?.linkedin_url && (
              <a href={profile.linkedin_url} target="_blank" rel="noreferrer"
                style={{ display: 'flex', alignItems: 'center', gap: 6, color: 'var(--text-dim)', textDecoration: 'none' }}>
              <Link2 size={13} />
                <span className="font-mono" style={{ fontSize: 12 }}>LinkedIn</span>
              </a>
            )}
            {profile?.github_url && (
              <a href={profile.github_url} target="_blank" rel="noreferrer"
                style={{ display: 'flex', alignItems: 'center', gap: 6, color: 'var(--text-dim)', textDecoration: 'none' }}>
              <Code2 size={13} />
                <span className="font-mono" style={{ fontSize: 12 }}>GitHub</span>
              </a>
            )}
            {profile?.portfolio_url && (
              <a href={profile.portfolio_url} target="_blank" rel="noreferrer"
                style={{ display: 'flex', alignItems: 'center', gap: 6, color: 'var(--text-dim)', textDecoration: 'none' }}>
                <Globe size={13} />
                <span className="font-mono" style={{ fontSize: 12 }}>Portfolio</span>
              </a>
            )}
            {profile?.phone && (
              <div style={{ display: 'flex', alignItems: 'center', gap: 6 }}>
                <Phone size={13} color="var(--text-dim)" />
                <span className="font-mono" style={{ fontSize: 12, color: 'var(--text-dim)' }}>{profile.phone}</span>
              </div>
            )}
          </div>
        </div>
      </div>

      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 20 }}>
        {/* Skills */}
        <div className="card animate-fade-up stagger-2" style={{ padding: '24px 28px' }}>
          <h2 className="font-syne accent-line" style={{ fontSize: 13, fontWeight: 700, marginBottom: 20, letterSpacing: '0.05em' }}>
            SKILLS
          </h2>
          {loadingSkills ? (
            <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
              {Array.from({ length: 4 }).map((_, i) => <div key={i} className="skeleton" style={{ height: 28 }} />)}
            </div>
          ) : skills?.length ? (
            Object.entries(skillsByCategory).map(([cat, catSkills]) => (
              <div key={cat} style={{ marginBottom: 16 }}>
                <div className="font-mono" style={{ fontSize: 10, color: 'var(--text-faint)', letterSpacing: '0.1em', marginBottom: 8 }}>
                  {cat.toUpperCase()}
                </div>
                <div style={{ display: 'flex', flexWrap: 'wrap', gap: 6 }}>
                  {catSkills.map(s => (
                    <span key={s.id} style={{
                      padding: '4px 10px', borderRadius: 4, fontSize: 12,
                      fontFamily: 'JetBrains Mono, monospace',
                      background: 'var(--surface-2)', border: '1px solid var(--border)',
                      color: PROFICIENCY_COLOR[s.proficiency],
                    }}>
                      {s.skills?.name}
                    </span>
                  ))}
                </div>
              </div>
            ))
          ) : (
            <p className="font-mono" style={{ fontSize: 12, color: 'var(--text-faint)' }}>No skills listed.</p>
          )}
        </div>

        {/* Projects */}
        <div className="card animate-fade-up stagger-3" style={{ padding: '24px 28px' }}>
          <h2 className="font-syne accent-line" style={{ fontSize: 13, fontWeight: 700, marginBottom: 20, letterSpacing: '0.05em' }}>
            PROJECTS CREATED
          </h2>
          {loadingProjects ? (
            <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
              {Array.from({ length: 2 }).map((_, i) => <div key={i} className="skeleton" style={{ height: 64 }} />)}
            </div>
          ) : projects?.length ? (
            <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
              {projects.map(p => (
                <div key={p.id} style={{
                  padding: '12px 14px', borderRadius: 6,
                  background: 'var(--surface-2)', border: '1px solid var(--border)',
                }}>
                  <div className="font-syne" style={{ fontSize: 13, fontWeight: 600, marginBottom: 4 }}>{p.title}</div>
                  <div style={{ display: 'flex', gap: 6 }}>
                    <span style={{
                      padding: '2px 8px', borderRadius: 3, fontSize: 10,
                      fontFamily: 'JetBrains Mono, monospace',
                      background: 'var(--surface)', color: 'var(--text-dim)',
                    }}>
                      {p.status.replace('_', ' ')}
                    </span>
                  </div>
                </div>
              ))}
            </div>
          ) : (
            <p className="font-mono" style={{ fontSize: 12, color: 'var(--text-faint)' }}>No projects yet.</p>
          )}
        </div>
      </div>

      {/* Social links */}
      {profile?.social_links && Object.keys(profile.social_links).length > 0 && (
        <div className="card animate-fade-up stagger-4" style={{ padding: '24px 28px', marginTop: 20 }}>
          <h2 className="font-syne accent-line" style={{ fontSize: 13, fontWeight: 700, marginBottom: 16, letterSpacing: '0.05em' }}>
            SOCIAL
          </h2>
          <div style={{ display: 'flex', gap: 12, flexWrap: 'wrap' }}>
            {Object.entries(profile.social_links).map(([key, url]) => (
              <a key={key} href={url as string} target="_blank" rel="noreferrer"
                className="tag"
                style={{ color: 'var(--text-dim)', textDecoration: 'none', padding: '6px 12px' }}>
                {key} ↗
              </a>
            ))}
          </div>
        </div>
      )}
    </div>
  )
}
