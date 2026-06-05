'use client'

import Link from 'next/link'
import { useColleges, useCollegeStats, useBatchBranchCounts, useCompanyHeadcount } from '@/hooks/useQueries'
import { BarChart, Bar, XAxis, YAxis, Tooltip, ResponsiveContainer, Cell } from 'recharts'
import { Building2, GraduationCap, FolderOpen, Users } from 'lucide-react'

// Use first college from seed (IITH)
const COLLEGE_ID = 'c1000000-0000-4000-a000-000000000001'

function StatCard({ label, value, icon: Icon }: { label: string; value: number | string; icon: any }) {
  return (
    <div className="card animate-fade-up" style={{ padding: '24px 28px', display: 'flex', alignItems: 'center', gap: 20 }}>
      <div style={{
        width: 44, height: 44, borderRadius: 8,
        background: 'rgba(245,166,35,0.1)', border: '1px solid rgba(245,166,35,0.2)',
        display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0,
      }}>
        <Icon size={20} color="var(--amber)" />
      </div>
      <div>
        <div className="font-syne" style={{ fontSize: 28, fontWeight: 800, color: 'var(--text)', lineHeight: 1 }}>
          {value}
        </div>
        <div style={{ fontSize: 12, color: 'var(--text-dim)', marginTop: 4, fontFamily: 'JetBrains Mono, monospace' }}>
          {label}
        </div>
      </div>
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
      <div style={{ color: 'var(--amber)', fontWeight: 600 }}>{payload[0].value} students</div>
    </div>
  )
}

export default function HomePage() {
  const { data: colleges, isLoading: loadingColleges } = useColleges()
  const { data: stats, isLoading: loadingStats } = useCollegeStats(COLLEGE_ID)
  const { data: batchData, isLoading: loadingBatch } = useBatchBranchCounts(COLLEGE_ID)
  const { data: companyData, isLoading: loadingCompany } = useCompanyHeadcount(COLLEGE_ID)

  const college = colleges?.find(c => c.id === COLLEGE_ID)

  // Group batch data for chart: sum by branch across all years
  const branchTotals = batchData?.reduce((acc: Record<string, number>, row) => {
    acc[row.branch_code] = (acc[row.branch_code] || 0) + row.student_count
    return acc
  }, {}) ?? {}
  const branchChartData = Object.entries(branchTotals).map(([code, count]) => ({ code, count }))

  // Company chart — top 5
  const companyChartData = companyData?.slice(0, 6).map(c => ({
    name: c.company_name,
    count: c.employee_count,
  })) ?? []

  return (
    <div style={{ maxWidth: 1200, margin: '0 auto', padding: '48px 24px' }}>

      {/* Hero */}
      <div className="animate-fade-up" style={{ marginBottom: 64 }}>
        <div className="font-mono" style={{ fontSize: 11, color: 'var(--amber)', letterSpacing: '0.15em', marginBottom: 16 }}>
          {loadingColleges ? '...' : college?.code} / DASHBOARD
        </div>
        <h1 className="font-syne" style={{ fontSize: 56, fontWeight: 800, lineHeight: 1.05, letterSpacing: '-1.5px', marginBottom: 16 }}>
          {loadingColleges ? (
            <div className="skeleton" style={{ width: 400, height: 60 }} />
          ) : (
            <>Welcome to<br /><span style={{ color: 'var(--amber)' }}>{college?.name}</span></>
          )}
        </h1>
        <p className="font-lora" style={{ fontSize: 18, color: 'var(--text-dim)', maxWidth: 480, lineHeight: 1.7 }}>
          Your college network. Students, alumni, companies, and open projects — all in one place.
        </p>
      </div>

      {/* Stats row */}
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4, 1fr)', gap: 16, marginBottom: 64 }}>
        {loadingStats ? (
          Array.from({ length: 4 }).map((_, i) => (
            <div key={i} className="skeleton" style={{ height: 92, borderRadius: 8 }} />
          ))
        ) : (
          <>
            <StatCard label="REGISTERED STUDENTS" value={stats?.totalStudents ?? 0} icon={Users} />
            <StatCard label="BATCHES" value={stats?.totalBatches ?? 0} icon={GraduationCap} />
            <StatCard label="COMPANIES" value={stats?.totalCompanies ?? 0} icon={Building2} />
            <StatCard label="OPEN PROJECTS" value={stats?.openProjects ?? 0} icon={FolderOpen} />
          </>
        )}
      </div>

      {/* Charts row */}
      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 24, marginBottom: 64 }}>

        {/* Branch distribution */}
        <div className="card animate-fade-up stagger-2" style={{ padding: 28 }}>
          <h2 className="font-syne accent-line" style={{ fontSize: 14, fontWeight: 700, marginBottom: 24, letterSpacing: '0.05em' }}>
            STUDENTS BY BRANCH
          </h2>
          {loadingBatch ? (
            <div className="skeleton" style={{ height: 200 }} />
          ) : (
            <ResponsiveContainer width="100%" height={200}>
              <BarChart data={branchChartData} barCategoryGap="30%">
                <XAxis dataKey="code" tick={{ fill: 'var(--text-dim)', fontSize: 11, fontFamily: 'JetBrains Mono' }} axisLine={false} tickLine={false} />
                <YAxis tick={{ fill: 'var(--text-dim)', fontSize: 11, fontFamily: 'JetBrains Mono' }} axisLine={false} tickLine={false} />
                <Tooltip content={<CustomTooltip />} cursor={{ fill: 'rgba(245,166,35,0.05)' }} />
                <Bar dataKey="count" radius={[4, 4, 0, 0]}>
                  {branchChartData.map((_, i) => (
                    <Cell key={i} fill={i === 0 ? 'var(--amber)' : 'var(--surface-2)'} stroke="var(--border)" strokeWidth={1} />
                  ))}
                </Bar>
              </BarChart>
            </ResponsiveContainer>
          )}
        </div>

        {/* Company placements */}
        <div className="card animate-fade-up stagger-3" style={{ padding: 28 }}>
          <h2 className="font-syne accent-line" style={{ fontSize: 14, fontWeight: 700, marginBottom: 24, letterSpacing: '0.05em' }}>
            PLACEMENTS BY COMPANY
          </h2>
          {loadingCompany ? (
            <div className="skeleton" style={{ height: 200 }} />
          ) : (
            <ResponsiveContainer width="100%" height={200}>
              <BarChart data={companyChartData} layout="vertical" barCategoryGap="25%">
                <XAxis type="number" tick={{ fill: 'var(--text-dim)', fontSize: 11, fontFamily: 'JetBrains Mono' }} axisLine={false} tickLine={false} />
                <YAxis dataKey="name" type="category" tick={{ fill: 'var(--text-dim)', fontSize: 11, fontFamily: 'JetBrains Mono' }} axisLine={false} tickLine={false} width={72} />
                <Tooltip content={<CustomTooltip />} cursor={{ fill: 'rgba(245,166,35,0.05)' }} />
                <Bar dataKey="count" radius={[0, 4, 4, 0]} fill="var(--amber)" opacity={0.85} />
              </BarChart>
            </ResponsiveContainer>
          )}
        </div>
      </div>

      {/* Quick nav */}
      <div className="animate-fade-up stagger-4">
        <h2 className="font-syne accent-line" style={{ fontSize: 14, fontWeight: 700, marginBottom: 20, letterSpacing: '0.05em' }}>
          EXPLORE
        </h2>
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3, 1fr)', gap: 16 }}>
          {[
            { href: '/batches',   title: 'Batches',   desc: 'Browse students by year, branch, and section.' },
            { href: '/companies', title: 'Companies',  desc: 'See where your seniors are working.' },
            { href: '/projects',  title: 'Projects',   desc: 'Find open initiatives to contribute to.' },
          ].map((item, i) => (
            <Link key={item.href} href={item.href} style={{ textDecoration: 'none' }}>
              <div
                className="card"
                style={{ padding: '24px', cursor: 'pointer', animationDelay: `${0.1 * (i + 1)}s` }}
              >
                <div className="font-syne" style={{ fontSize: 18, fontWeight: 700, marginBottom: 8 }}>{item.title}</div>
                <div className="font-lora" style={{ fontSize: 14, color: 'var(--text-dim)', lineHeight: 1.6 }}>{item.desc}</div>
                <div className="font-mono" style={{ fontSize: 11, color: 'var(--amber)', marginTop: 16 }}>Explore →</div>
              </div>
            </Link>
          ))}
        </div>
      </div>
    </div>
  )
}
