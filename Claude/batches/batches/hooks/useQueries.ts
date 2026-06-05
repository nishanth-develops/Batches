import { useQuery } from '@tanstack/react-query'
import {
  getColleges, getCollegeById, getCollegeStats,
  getUsersByCollege, getUserByRollNumber, getAlumniByCollege,
  getProfile, getUserSkills,
  getBatchesByCollege, getBranchesByCollege,
  getSectionsByBatch, getSectionMembers,
  getAllSkills,
  getOpenProjects, getAllProjects, getProjectsByUser,
  getCompanyHeadcount, getCompaniesByCollege, getCompanyEmployees,
  getBatchBranchCounts,
} from '@/lib/queries'

// ── Colleges ──────────────────────────────────────────────────
export const useColleges = () =>
  useQuery({ queryKey: ['colleges'], queryFn: getColleges })

export const useCollege = (id: string) =>
  useQuery({ queryKey: ['college', id], queryFn: () => getCollegeById(id), enabled: !!id })

export const useCollegeStats = (collegeId: string) =>
  useQuery({ queryKey: ['college-stats', collegeId], queryFn: () => getCollegeStats(collegeId), enabled: !!collegeId })

// ── Users ─────────────────────────────────────────────────────
export const useUsers = (collegeId: string) =>
  useQuery({ queryKey: ['users', collegeId], queryFn: () => getUsersByCollege(collegeId), enabled: !!collegeId })

export const useUser = (rollNumber: string) =>
  useQuery({ queryKey: ['user', rollNumber], queryFn: () => getUserByRollNumber(rollNumber), enabled: !!rollNumber })

export const useAlumni = (collegeId: string) =>
  useQuery({ queryKey: ['alumni', collegeId], queryFn: () => getAlumniByCollege(collegeId), enabled: !!collegeId })

// ── Profiles ──────────────────────────────────────────────────
export const useProfile = (rollNumber: string) =>
  useQuery({ queryKey: ['profile', rollNumber], queryFn: () => getProfile(rollNumber), enabled: !!rollNumber })

export const useUserSkills = (rollNumber: string) =>
  useQuery({ queryKey: ['user-skills', rollNumber], queryFn: () => getUserSkills(rollNumber), enabled: !!rollNumber })

// ── Batches / Branches / Sections ─────────────────────────────
export const useBatches = (collegeId: string) =>
  useQuery({ queryKey: ['batches', collegeId], queryFn: () => getBatchesByCollege(collegeId), enabled: !!collegeId })

export const useBranches = (collegeId: string) =>
  useQuery({ queryKey: ['branches', collegeId], queryFn: () => getBranchesByCollege(collegeId), enabled: !!collegeId })

export const useSections = (batchId: string) =>
  useQuery({ queryKey: ['sections', batchId], queryFn: () => getSectionsByBatch(batchId), enabled: !!batchId })

export const useSectionMembers = (sectionId: string) =>
  useQuery({ queryKey: ['section-members', sectionId], queryFn: () => getSectionMembers(sectionId), enabled: !!sectionId })

// ── Skills ────────────────────────────────────────────────────
export const useSkills = () =>
  useQuery({ queryKey: ['skills'], queryFn: getAllSkills })

// ── Projects ──────────────────────────────────────────────────
export const useOpenProjects = (collegeId: string) =>
  useQuery({ queryKey: ['open-projects', collegeId], queryFn: () => getOpenProjects(collegeId), enabled: !!collegeId })

export const useAllProjects = (collegeId: string) =>
  useQuery({ queryKey: ['all-projects', collegeId], queryFn: () => getAllProjects(collegeId), enabled: !!collegeId })

export const useUserProjects = (rollNumber: string) =>
  useQuery({ queryKey: ['user-projects', rollNumber], queryFn: () => getProjectsByUser(rollNumber), enabled: !!rollNumber })

// ── Companies ─────────────────────────────────────────────────
export const useCompanies = (collegeId: string) =>
  useQuery({ queryKey: ['companies', collegeId], queryFn: () => getCompaniesByCollege(collegeId), enabled: !!collegeId })

export const useCompanyHeadcount = (collegeId: string) =>
  useQuery({ queryKey: ['company-headcount', collegeId], queryFn: () => getCompanyHeadcount(collegeId), enabled: !!collegeId })

export const useCompanyEmployees = (companyId: string) =>
  useQuery({ queryKey: ['company-employees', companyId], queryFn: () => getCompanyEmployees(companyId), enabled: !!companyId })

// ── Analytics ─────────────────────────────────────────────────
export const useBatchBranchCounts = (collegeId: string) =>
  useQuery({ queryKey: ['batch-branch-counts', collegeId], queryFn: () => getBatchBranchCounts(collegeId), enabled: !!collegeId })
