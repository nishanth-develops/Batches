'use client'

import { useState } from 'react'
import { useCompanyHeadcount, useCompanies, useCompanyEmployees } from '@/hooks/useQueries'
import { BarChart, Bar, XAxis, YAxis, Tooltip, ResponsiveContainer, Cell } from 'recharts'
import { Building2, ExternalLink, CheckCircle, Mail } from 'lucide-react'
import Link from 'next/link'

const COLLEGE_ID = 'c1000000-0000-4000-a000-000000000001'

function EmployeeList({ companyId }: { companyId: string }) {
  const { data: employees, isLoading } = useCompanyEmployees(companyId)

  if (isLoading) return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
      {Array.from({ length: 2 }).map((_, i) => (
        <div key={i} className="skeleton" style={{ height: 64, borderRadius: 6 }} />
      ))}
    </div>
  )

  if (!employees?.length) return (
    <p className="font-mono" style={{ fontSize: 12, color: 'var(--text-faint)' }}>No visible employees.</p>
  )

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
      {employees.map(emp => (
        <Link key={emp.id} href={`/profile/${emp.roll_number}`} style={{ textDecoration: 'none' }}>
          <div style={{
            padding: '12px 16px', borderRadius: 6, background: 'var(--surface)',
            border: '1px solid var(--border)', display: 'flex', alignItems: 'center',
            justifyContent: 'space-between', transition: 'border-color 0.15s',
          }}
            onMouseEnter={e => (e.currentTarget.style.borderColor = 'var(--amber)')}
            onMouseLeave={e => (e.currentTarget.style.borderColor = 'var(--border)')}
          >
            <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
              <div style={{
                width: 36, height: 36, borderRadius: '50%',
                background: 'rgba(245,166,35,0.1)', border: '1px solid rgba(245,166,35,0.2)',
                display: 'flex', alignItems: 'center', justifyContent: 'center',
                fontFamily: 'Syne, sans-serif', fontWeight: 700, fontSize: 13, color: 'var(--amber)',
              }}>
                {emp.users?.name?.charAt(0)}
              </div>
              <div>
                <div style={{ display: 'flex', alignItems: 'center', gap: 6 }}>
                  <span className="font-syne" style={{ fontSize: 13, fontWeight: 600 }}>{emp.users?.name}</span>
                  {emp.is_verified && <CheckCircle size={12} color="var(--green)" />}
                </div>
                <div className="font-mono" style={{ fontSize: 11, color: 'var(--text-dim)' }}>
                  {emp.job_title} · {emp.department}
                </div>
              </div>
            </div>
            <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
              <span className="tag" style={{ textTransform: 'capitalize' }}>{emp.users?.role}</span>
              <span className="font-mono" style={{ fontSize: 10, color: 'var(--text-faint)' }}>
                {emp.joined_date ? new Date(emp.joined_date).getFullYear() : '—'}
              </span>
            </div>
          </div>
        </Link>
      ))}
    </div>
  )
}

function CompanyCard({ company, headcount }: { company: any; headcount: number }) {
  const [open, setOpen] = useState(false)

  return (
    <div className="card animate-fade-up" style={{ overflow: 'hidden' }}>
      <div style={{ padding: '20px 24px', display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: 14 }}>
          <div style={{
            width: 44, height: 44, borderRadius: 8,
            background: 'var(--surface-2)', border: '1px solid var(--border)',
            display: 'flex', alignItems: 'center', justifyContent: 'center',
          }}>
            <Building2 size={20} color="var(--text-dim)" />
          </div>
          <div>
            <div className="font-syne" style={{ fontSize: 16, fontWeight: 700 }}>{company.name}</div>
            <div className="font-mono" style={{ fontSize: 11, color: 'var(--text-dim)' }}>
              {company.industry}
            </div>
          </div>
        </div>

        <div style={{ display: 'flex', alignItems: 'center', gap: 16 }}>
          <div style={{ textAlign: 'right' }}>
            <div className="font-syne" style={{ fontSize: 22, fontWeight: 800, color: 'var(--amber)' }}>
              {headcount}
            </div>
            <div className="font-mono" style={{ fontSize: 10, color: 'var(--text-dim)' }}>from college</div>
          </div>
          {company.website_url && (
            <a href={company.website_url} target="_blank" rel="noreferrer"
              onClick={e => e.stopPropagation()}
              style={{ color: 'var(--text-dim)', display: 'flex' }}>
              <ExternalLink size={14} />
            </a>
          )}
          <button
            onClick={() => setOpen(o => !o)}
            className="font-mono"
            style={{
              padding: '6px 14px', borderRadius: 6, fontSize: 11,
              background: open ? 'rgba(245,166,35,0.1)' : 'var(--surface-2)',
              border: '1px solid var(--border)', color: open ? 'var(--amber)' : 'var(--text-dim)',
              cursor: 'pointer', transition: 'all 0.15s',
            }}
          >
            {open ? 'Hide' : 'View people'}
          </button>
        </div>
      </div>

      {open && (
        <div style={{ padding: '0 24px 20px', borderTop: '1px solid var(--border)' }}>
          <div className="font-mono" style={{ fontSize: 11, color: 'var(--text-dim)', padding: '12px 0 10px', letterSpacing: '0.08em' }}>
            PEOPLE FROM YOUR COLLEGE AT {company.name.toUpperCase()}
          </div>
          <EmployeeList companyId={company.id} />
        </div>
      )}
    </div>
  )
}

function CustomTooltip({ active, payload, label }: any) {
  if (!active || !payload?.length) return null
  return (
    <div style={{
      background: 'var(--surface-2)', border: '1px solid var(--border)',
      borderRadius: 6, padding: '8px 12px', fontFamily: 'JetBrains Mono, monospace', fontSize: 12,
    }}>
      <div style={{ color: 'var(--text-dim)' }}>{label}</div>
      <div style={{ color: 'var(--amber)', fontWeight: 600 }}>{payload[0].value} people</div>
    </div>
  )
}

export default function CompaniesPage() {
  const { data: companies, isLoading: loadingCompanies } = useCompanies(COLLEGE_ID)
  const { data: headcounts, isLoading: loadingHeadcount } = useCompanyHeadcount(COLLEGE_ID)

  const headcountMap = Object.fromEntries(
    headcounts?.map(h => [h.company_id, h.employee_count]) ?? []
  )

  const chartData = headcounts?.map(h => ({
    name: h.company_name,
    count: h.employee_count,
  })) ?? []

  return (
    <div style={{ maxWidth: 1200, margin: '0 auto', padding: '48px 24px' }}>
      <div className="animate-fade-up" style={{ marginBottom: 48 }}>
        <div className="font-mono" style={{ fontSize: 11, color: 'var(--amber)', letterSpacing: '0.15em', marginBottom: 12 }}>
          IITH / COMPANIES
        </div>
        <h1 className="font-syne" style={{ fontSize: 44, fontWeight: 800, letterSpacing: '-1px', marginBottom: 12 }}>
          Where Are We?
        </h1>
        <p className="font-lora" style={{ fontSize: 16, color: 'var(--text-dim)' }}>
          Companies that have hired from this college. Click any company to see who you can reach out to.
        </p>
      </div>

      {/* Chart */}
      <div className="card animate-fade-up stagger-2" style={{ padding: 28, marginBottom: 32 }}>
        <h2 className="font-syne accent-line" style={{ fontSize: 13, fontWeight: 700, marginBottom: 20, letterSpacing: '0.05em' }}>
          COLLEGE REPRESENTATION
        </h2>
        {loadingHeadcount ? (
          <div className="skeleton" style={{ height: 160 }} />
        ) : (
          <ResponsiveContainer width="100%" height={160}>
            <BarChart data={chartData} barCategoryGap="30%">
              <XAxis dataKey="name" tick={{ fill: 'var(--text-dim)', fontSize: 11, fontFamily: 'JetBrains Mono' }} axisLine={false} tickLine={false} />
              <YAxis tick={{ fill: 'var(--text-dim)', fontSize: 11, fontFamily: 'JetBrains Mono' }} axisLine={false} tickLine={false} />
              <Tooltip content={<CustomTooltip />} cursor={{ fill: 'rgba(245,166,35,0.05)' }} />
              <Bar dataKey="count" radius={[4, 4, 0, 0]}>
                {chartData.map((_, i) => (
                  <Cell key={i} fill={i === 0 ? 'var(--amber)' : 'rgba(245,166,35,0.3)'} />
                ))}
              </Bar>
            </BarChart>
          </ResponsiveContainer>
        )}
      </div>

      {/* Company list */}
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
        {loadingCompanies ? (
          Array.from({ length: 4 }).map((_, i) => (
            <div key={i} className="skeleton" style={{ height: 84, borderRadius: 8 }} />
          ))
        ) : (
          companies?.map(company => (
            <CompanyCard
              key={company.id}
              company={company}
              headcount={headcountMap[company.id] ?? 0}
            />
          ))
        )}
      </div>
    </div>
  )
}
