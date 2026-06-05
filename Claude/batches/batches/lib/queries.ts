import { supabase } from './supabase'
import type {
  College, User, Profile, Batch, Branch, Section,
  SectionMember, Skill, UserSkill, Project, Company,
  CompanyEmployee, BatchBranchCount, CompanyHeadcount, OpenProject
} from '@/types'

// ── Colleges ──────────────────────────────────────────────────

export async function getColleges(): Promise<College[]> {
  const { data, error } = await supabase
    .from('colleges')
    .select('*')
    .order('name')
  if (error) throw error
  return data
}

export async function getCollegeById(id: string): Promise<College> {
  const { data, error } = await supabase
    .from('colleges')
    .select('*')
    .eq('id', id)
    .single()
  if (error) throw error
  return data
}

// ── Users ─────────────────────────────────────────────────────

export async function getUsersByCollege(collegeId: string): Promise<User[]> {
  const { data, error } = await supabase
    .from('users')
    .select('*')
    .eq('college_id', collegeId)
    .eq('status', 'active')
    .order('name')
  if (error) throw error
  return data
}

export async function getUserByRollNumber(rollNumber: string): Promise<User> {
  const { data, error } = await supabase
    .from('users')
    .select('*')
    .eq('roll_number', rollNumber)
    .single()
  if (error) throw error
  return data
}

export async function getAlumniByCollege(collegeId: string): Promise<User[]> {
  const { data, error } = await supabase
    .from('users')
    .select('*')
    .eq('college_id', collegeId)
    .eq('role', 'alumni')
    .eq('status', 'active')
  if (error) throw error
  return data
}

// ── Profiles ──────────────────────────────────────────────────

export async function getProfile(rollNumber: string): Promise<Profile> {
  const { data, error } = await supabase
    .from('profiles')
    .select('*')
    .eq('roll_number', rollNumber)
    .single()
  if (error) throw error
  return data
}

// ── Batches ───────────────────────────────────────────────────

export async function getBatchesByCollege(collegeId: string): Promise<Batch[]> {
  const { data, error } = await supabase
    .from('batches')
    .select('*')
    .eq('college_id', collegeId)
    .order('year', { ascending: false })
  if (error) throw error
  return data
}

// ── Branches ──────────────────────────────────────────────────

export async function getBranchesByCollege(collegeId: string): Promise<Branch[]> {
  const { data, error } = await supabase
    .from('branches')
    .select('*')
    .eq('college_id', collegeId)
    .order('code')
  if (error) throw error
  return data
}

// ── Sections ──────────────────────────────────────────────────

export async function getSectionsByBatch(batchId: string): Promise<Section[]> {
  const { data, error } = await supabase
    .from('sections')
    .select('*, branches(name, code)')
    .eq('batch_id', batchId)
    .order('name')
  if (error) throw error
  return data
}

export async function getSectionMembers(sectionId: string): Promise<(SectionMember & { users: User })[]> {
  const { data, error } = await supabase
    .from('section_members')
    .select('*, users(*)')
    .eq('section_id', sectionId)
  if (error) throw error
  return data
}

// ── Skills ────────────────────────────────────────────────────

export async function getAllSkills(): Promise<Skill[]> {
  const { data, error } = await supabase
    .from('skills')
    .select('*')
    .order('category')
  if (error) throw error
  return data
}

export async function getUserSkills(rollNumber: string): Promise<UserSkill[]> {
  const { data, error } = await supabase
    .from('user_skills')
    .select('*, skills(*)')
    .eq('roll_number', rollNumber)
  if (error) throw error
  return data
}

// ── Projects ──────────────────────────────────────────────────

export async function getOpenProjects(collegeId: string): Promise<OpenProject[]> {
  const { data, error } = await supabase
    .from('vw_open_projects')
    .select('*')
    .eq('college_id', collegeId)
    .order('created_at', { ascending: false })
  if (error) throw error
  return data
}

export async function getAllProjects(collegeId: string): Promise<Project[]> {
  const { data, error } = await supabase
    .from('projects')
    .select('*, users(name, roll_number, avatar_url), project_members(roll_number, role, users(name))')
    .eq('college_id', collegeId)
    .order('created_at', { ascending: false })
  if (error) throw error
  return data
}

export async function getProjectsByUser(rollNumber: string): Promise<Project[]> {
  const { data, error } = await supabase
    .from('projects')
    .select('*')
    .eq('created_by', rollNumber)
  if (error) throw error
  return data
}

// ── Companies ─────────────────────────────────────────────────

export async function getCompanyHeadcount(collegeId: string): Promise<CompanyHeadcount[]> {
  const { data, error } = await supabase
    .from('vw_company_headcount')
    .select('*')
    .eq('college_id', collegeId)
    .order('employee_count', { ascending: false })
  if (error) throw error
  return data
}

export async function getCompanyEmployees(companyId: string): Promise<(CompanyEmployee & { users: User })[]> {
  const { data, error } = await supabase
    .from('company_employees')
    .select('*, users(name, roll_number, college_email, avatar_url, role)')
    .eq('company_id', companyId)
    .eq('is_visible', true)
  if (error) throw error
  return data
}

export async function getCompaniesByCollege(collegeId: string): Promise<Company[]> {
  const { data, error } = await supabase
    .from('companies')
    .select('*')
    .eq('college_id', collegeId)
    .order('name')
  if (error) throw error
  return data
}

// ── Analytics Views ───────────────────────────────────────────

export async function getBatchBranchCounts(collegeId: string): Promise<BatchBranchCount[]> {
  const { data, error } = await supabase
    .from('vw_batch_branch_counts')
    .select('*')
    .eq('college_id', collegeId)
    .order('batch_year', { ascending: false })
  if (error) throw error
  return data
}

// ── Aggregates ────────────────────────────────────────────────

export async function getCollegeStats(collegeId: string) {
  const [users, batches, companies, projects] = await Promise.all([
    supabase.from('users').select('roll_number', { count: 'exact', head: true }).eq('college_id', collegeId),
    supabase.from('batches').select('id', { count: 'exact', head: true }).eq('college_id', collegeId),
    supabase.from('companies').select('id', { count: 'exact', head: true }).eq('college_id', collegeId),
    supabase.from('projects').select('id', { count: 'exact', head: true }).eq('college_id', collegeId).eq('status', 'open'),
  ])
  return {
    totalStudents: users.count ?? 0,
    totalBatches: batches.count ?? 0,
    totalCompanies: companies.count ?? 0,
    openProjects: projects.count ?? 0,
  }
}
