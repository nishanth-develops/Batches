export type UserRole = 'student' | 'alumni' | 'faculty' | 'admin'
export type UserStatus = 'pending_verification' | 'active' | 'suspended'
export type ProjectStatus = 'open' | 'in_progress' | 'completed' | 'archived'
export type RequestStatus = 'pending' | 'approved' | 'rejected'
export type SkillProficiency = 'beginner' | 'intermediate' | 'expert'

export interface College {
  id: string
  name: string
  domain: string
  code: string
  logo_url: string | null
  city: string | null
  state: string | null
  created_at: string
}

export interface User {
  roll_number: string
  college_id: string
  auth_id: string | null
  college_email: string
  personal_email: string | null
  auth_email: string
  name: string
  avatar_url: string | null
  role: UserRole
  status: UserStatus
  college_email_verified_at: string | null
  created_at: string
}

export interface Profile {
  roll_number: string
  bio: string | null
  linkedin_url: string | null
  github_url: string | null
  portfolio_url: string | null
  phone: string | null
  social_links: Record<string, string>
  updated_at: string
}

export interface Batch {
  id: string
  college_id: string
  year: number
  label: string
  created_at: string
}

export interface Branch {
  id: string
  college_id: string
  name: string
  code: string
}

export interface Section {
  id: string
  batch_id: string
  branch_id: string
  name: string
  created_by: string | null
  created_at: string
}

export interface SectionMember {
  id: string
  section_id: string
  roll_number: string
  role: 'member' | 'section_admin'
  joined_at: string
}

export interface Skill {
  id: string
  name: string
  category: string
}

export interface UserSkill {
  id: string
  roll_number: string
  skill_id: string
  proficiency: SkillProficiency
  skills?: Skill
}

export interface Project {
  id: string
  college_id: string
  created_by: string
  title: string
  description: string | null
  repo_url: string | null
  demo_url: string | null
  tags: string[]
  max_members: number
  status: ProjectStatus
  visibility: 'public' | 'college'
  created_at: string
  users?: User
  project_members?: ProjectMember[]
}

export interface ProjectMember {
  id: string
  project_id: string
  roll_number: string
  role: 'owner' | 'collaborator'
  joined_at: string
  users?: User
}

export interface ProjectRequest {
  id: string
  project_id: string
  roll_number: string
  message: string | null
  status: RequestStatus
  created_at: string
}

export interface Company {
  id: string
  college_id: string
  name: string
  logo_url: string | null
  website_url: string | null
  industry: string | null
  description: string | null
  created_at: string
}

export interface CompanyEmployee {
  id: string
  company_id: string
  roll_number: string
  job_title: string | null
  department: string | null
  joined_date: string | null
  is_verified: boolean
  is_visible: boolean
  created_at: string
  users?: User
}

export interface Memory {
  id: string
  section_id: string
  uploaded_by: string | null
  title: string | null
  media_url: string
  media_type: 'image' | 'video' | 'document'
  caption: string | null
  created_at: string
}

// View types
export interface BatchBranchCount {
  college_id: string
  batch_year: number
  batch_label: string
  branch_code: string
  branch_name: string
  student_count: number
}

export interface CompanyHeadcount {
  college_id: string
  company_id: string
  company_name: string
  industry: string | null
  employee_count: number
}

export interface OpenProject {
  id: string
  college_id: string
  title: string
  description: string | null
  tags: string[]
  max_members: number
  status: ProjectStatus
  created_at: string
  creator_roll: string
  creator_name: string
  creator_avatar: string | null
  current_members: number
}
