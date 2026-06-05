-- ============================================================
--  BATCHES PLATFORM — SUPABASE SCHEMA v2
--  Identity: roll_number as PK, college_email as auth anchor
--  Full schema: enums, tables, indexes, RLS, triggers, seed
-- ============================================================


-- ============================================================
--  EXTENSIONS
-- ============================================================

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";


-- ============================================================
--  ENUMS
-- ============================================================

CREATE TYPE user_role           AS ENUM ('student', 'alumni', 'faculty', 'admin');
CREATE TYPE user_status         AS ENUM ('pending_verification', 'active', 'suspended');
CREATE TYPE member_role         AS ENUM ('member', 'section_admin');
CREATE TYPE skill_proficiency   AS ENUM ('beginner', 'intermediate', 'expert');
CREATE TYPE project_status      AS ENUM ('open', 'in_progress', 'completed', 'archived');
CREATE TYPE project_visibility  AS ENUM ('public', 'college');
CREATE TYPE project_member_role AS ENUM ('owner', 'collaborator');
CREATE TYPE request_status      AS ENUM ('pending', 'approved', 'rejected');
CREATE TYPE media_type          AS ENUM ('image', 'video', 'document');


-- ============================================================
--  COLLEGES
-- ============================================================

CREATE TABLE colleges (
    id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name        TEXT NOT NULL,
    domain      TEXT NOT NULL UNIQUE,  -- e.g. "iith.ac.in"
    code        TEXT NOT NULL UNIQUE,  -- e.g. "IITH" — for future cross-college prefix
    logo_url    TEXT,
    city        TEXT,
    state       TEXT,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE colleges ENABLE ROW LEVEL SECURITY;

CREATE POLICY "colleges_read_all"
    ON colleges FOR SELECT
    USING (true);

CREATE POLICY "colleges_write_service"
    ON colleges FOR ALL
    USING (auth.role() = 'service_role');


-- ============================================================
--  USERS
--
--  roll_number    — PRIMARY KEY. Issued by the college.
--                   Unique within a college; globally unique
--                   in practice (cross-college prefix via
--                   colleges.code planned for the future).
--
--  college_email  — Institutional email (@iith.ac.in).
--                   Must match the college domain. Primary
--                   Supabase Auth identity at registration.
--
--  personal_email — Optional. Student may add a Gmail etc.
--                   Supabase Auth can link both emails to
--                   the same auth.users row.
--
--  auth_email     — The email currently active for login
--                   (college_email OR personal_email).
--                   Used to resolve roll_number on session.
--
--  auth_id        — UUID FK to auth.users.id. NULL until the
--                   student first logs in via Supabase Auth.
--                   Set by trigger / application on first login.
-- ============================================================

CREATE TABLE users (
    roll_number                 TEXT        PRIMARY KEY,
    college_id                  UUID        NOT NULL REFERENCES colleges(id) ON DELETE RESTRICT,
    auth_id                     UUID        UNIQUE,
    college_email               TEXT        NOT NULL UNIQUE,
    personal_email              TEXT        UNIQUE,
    auth_email                  TEXT        NOT NULL UNIQUE,
    name                        TEXT        NOT NULL,
    avatar_url                  TEXT,
    role                        user_role   NOT NULL DEFAULT 'student',
    status                      user_status NOT NULL DEFAULT 'pending_verification',
    college_email_verified_at   TIMESTAMPTZ,
    created_at                  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_users_college        ON users(college_id);
CREATE INDEX idx_users_college_email  ON users(college_email);
CREATE INDEX idx_users_auth_id        ON users(auth_id);

ALTER TABLE users ENABLE ROW LEVEL SECURITY;

-- ── Session helpers ──────────────────────────────────────────
-- Resolve the current Supabase session UUID → roll_number
CREATE OR REPLACE FUNCTION current_roll_number()
RETURNS TEXT AS $$
    SELECT roll_number FROM users WHERE auth_id = auth.uid()
$$ LANGUAGE sql STABLE SECURITY DEFINER;

-- Resolve the current Supabase session UUID → college_id
CREATE OR REPLACE FUNCTION current_college_id()
RETURNS UUID AS $$
    SELECT college_id FROM users WHERE auth_id = auth.uid()
$$ LANGUAGE sql STABLE SECURITY DEFINER;

CREATE POLICY "users_read_same_college"
    ON users FOR SELECT
    USING (college_id = current_college_id());

CREATE POLICY "users_update_own"
    ON users FOR UPDATE
    USING (roll_number = current_roll_number());


-- ============================================================
--  TRIGGER: Validate college_email domain on INSERT
--  Ensures college_email matches the college domain.
--  personal_email is unrestricted.
--  auth_email defaults to college_email if not set.
-- ============================================================

CREATE OR REPLACE FUNCTION validate_college_email()
RETURNS TRIGGER AS $$
DECLARE
    v_college_domain TEXT;
    v_user_domain    TEXT;
BEGIN
    SELECT domain INTO v_college_domain
    FROM colleges WHERE id = NEW.college_id;

    v_user_domain := split_part(NEW.college_email, '@', 2);

    IF lower(v_user_domain) <> lower(v_college_domain) THEN
        RAISE EXCEPTION
            'college_email domain "%" does not match college domain "%".',
            v_user_domain, v_college_domain;
    END IF;

    -- auth_email defaults to college_email on registration
    IF NEW.auth_email IS NULL THEN
        NEW.auth_email := NEW.college_email;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER trg_validate_college_email
    BEFORE INSERT ON users
    FOR EACH ROW
    EXECUTE FUNCTION validate_college_email();


-- ============================================================
--  TRIGGER: Keep auth_email consistent on UPDATE
--  auth_email must always be college_email or personal_email.
-- ============================================================

CREATE OR REPLACE FUNCTION validate_auth_email()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.auth_email <> NEW.college_email
       AND (NEW.personal_email IS NULL OR NEW.auth_email <> NEW.personal_email)
    THEN
        RAISE EXCEPTION
            'auth_email must be either college_email or personal_email.';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER trg_validate_auth_email
    BEFORE UPDATE OF auth_email ON users
    FOR EACH ROW
    EXECUTE FUNCTION validate_auth_email();


-- ============================================================
--  BATCHES
-- ============================================================

CREATE TABLE batches (
    id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    college_id  UUID NOT NULL REFERENCES colleges(id) ON DELETE CASCADE,
    year        INT  NOT NULL,
    label       TEXT NOT NULL,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (college_id, year)
);

CREATE INDEX idx_batches_college ON batches(college_id);

ALTER TABLE batches ENABLE ROW LEVEL SECURITY;

CREATE POLICY "batches_read_same_college"
    ON batches FOR SELECT
    USING (college_id = current_college_id());

CREATE POLICY "batches_write_admin"
    ON batches FOR ALL
    USING (
        EXISTS (
            SELECT 1 FROM users
            WHERE auth_id = auth.uid()
            AND college_id = batches.college_id
            AND role = 'admin'
        )
    );


-- ============================================================
--  BRANCHES
-- ============================================================

CREATE TABLE branches (
    id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    college_id  UUID NOT NULL REFERENCES colleges(id) ON DELETE CASCADE,
    name        TEXT NOT NULL,
    code        TEXT NOT NULL,
    UNIQUE (college_id, code)
);

CREATE INDEX idx_branches_college ON branches(college_id);

ALTER TABLE branches ENABLE ROW LEVEL SECURITY;

CREATE POLICY "branches_read_same_college"
    ON branches FOR SELECT
    USING (college_id = current_college_id());

CREATE POLICY "branches_write_admin"
    ON branches FOR ALL
    USING (
        EXISTS (
            SELECT 1 FROM users
            WHERE auth_id = auth.uid()
            AND college_id = branches.college_id
            AND role = 'admin'
        )
    );


-- ============================================================
--  SECTIONS
-- ============================================================

CREATE TABLE sections (
    id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    batch_id    UUID NOT NULL REFERENCES batches(id)  ON DELETE CASCADE,
    branch_id   UUID NOT NULL REFERENCES branches(id) ON DELETE CASCADE,
    name        TEXT NOT NULL,
    created_by  TEXT REFERENCES users(roll_number) ON DELETE SET NULL,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (batch_id, branch_id, name)
);

CREATE INDEX idx_sections_batch  ON sections(batch_id);
CREATE INDEX idx_sections_branch ON sections(branch_id);

ALTER TABLE sections ENABLE ROW LEVEL SECURITY;

CREATE POLICY "sections_read_same_college"
    ON sections FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM batches b
            WHERE b.id = sections.batch_id
            AND b.college_id = current_college_id()
        )
    );

CREATE POLICY "sections_write_admin_faculty"
    ON sections FOR ALL
    USING (
        EXISTS (
            SELECT 1 FROM batches b
            JOIN users u ON u.college_id = b.college_id
            WHERE b.id = sections.batch_id
            AND u.auth_id = auth.uid()
            AND u.role IN ('admin', 'faculty')
        )
    );


-- ============================================================
--  SECTION MEMBERS
-- ============================================================

CREATE TABLE section_members (
    id          UUID        PRIMARY KEY DEFAULT uuid_generate_v4(),
    section_id  UUID        NOT NULL REFERENCES sections(id) ON DELETE CASCADE,
    roll_number TEXT        NOT NULL REFERENCES users(roll_number) ON DELETE CASCADE,
    role        member_role NOT NULL DEFAULT 'member',
    joined_at   TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (section_id, roll_number)
);

CREATE INDEX idx_section_members_section ON section_members(section_id);
CREATE INDEX idx_section_members_roll    ON section_members(roll_number);

ALTER TABLE section_members ENABLE ROW LEVEL SECURITY;

CREATE POLICY "section_members_read_same_section"
    ON section_members FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM section_members sm
            WHERE sm.section_id = section_members.section_id
            AND sm.roll_number = current_roll_number()
        )
    );

CREATE POLICY "section_members_insert_self"
    ON section_members FOR INSERT
    WITH CHECK (roll_number = current_roll_number());

CREATE POLICY "section_members_delete_self_or_admin"
    ON section_members FOR DELETE
    USING (
        roll_number = current_roll_number()
        OR EXISTS (
            SELECT 1 FROM users
            WHERE auth_id = auth.uid() AND role = 'admin'
        )
    );


-- ============================================================
--  PROFILES
-- ============================================================

CREATE TABLE profiles (
    roll_number     TEXT PRIMARY KEY REFERENCES users(roll_number) ON DELETE CASCADE,
    bio             TEXT,
    linkedin_url    TEXT,
    github_url      TEXT,
    portfolio_url   TEXT,
    phone           TEXT,
    social_links    JSONB DEFAULT '{}',
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "profiles_read_same_college"
    ON profiles FOR SELECT
    USING (
        EXISTS (
            SELECT 1
            FROM users u1
            JOIN users u2 ON u1.college_id = u2.college_id
            WHERE u1.roll_number = profiles.roll_number
            AND u2.auth_id = auth.uid()
        )
    );

CREATE POLICY "profiles_update_own"
    ON profiles FOR UPDATE
    USING (roll_number = current_roll_number());

-- Auto-create blank profile on user insert
CREATE OR REPLACE FUNCTION create_user_profile()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO profiles (roll_number)
    VALUES (NEW.roll_number)
    ON CONFLICT (roll_number) DO NOTHING;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER trg_create_user_profile
    AFTER INSERT ON users
    FOR EACH ROW
    EXECUTE FUNCTION create_user_profile();


-- ============================================================
--  SKILLS
-- ============================================================

CREATE TABLE skills (
    id       UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name     TEXT NOT NULL UNIQUE,
    category TEXT NOT NULL
);


-- ============================================================
--  USER SKILLS
-- ============================================================

CREATE TABLE user_skills (
    id          UUID              PRIMARY KEY DEFAULT uuid_generate_v4(),
    roll_number TEXT              NOT NULL REFERENCES users(roll_number) ON DELETE CASCADE,
    skill_id    UUID              NOT NULL REFERENCES skills(id) ON DELETE CASCADE,
    proficiency skill_proficiency NOT NULL DEFAULT 'beginner',
    UNIQUE (roll_number, skill_id)
);

CREATE INDEX idx_user_skills_roll  ON user_skills(roll_number);
CREATE INDEX idx_user_skills_skill ON user_skills(skill_id);

ALTER TABLE user_skills ENABLE ROW LEVEL SECURITY;

CREATE POLICY "user_skills_read_same_college"
    ON user_skills FOR SELECT
    USING (
        EXISTS (
            SELECT 1
            FROM users u1
            JOIN users u2 ON u1.college_id = u2.college_id
            WHERE u1.roll_number = user_skills.roll_number
            AND u2.auth_id = auth.uid()
        )
    );

CREATE POLICY "user_skills_manage_own"
    ON user_skills FOR ALL
    USING (roll_number = current_roll_number());


-- ============================================================
--  PROJECTS
-- ============================================================

CREATE TABLE projects (
    id          UUID               PRIMARY KEY DEFAULT uuid_generate_v4(),
    college_id  UUID               NOT NULL REFERENCES colleges(id) ON DELETE CASCADE,
    created_by  TEXT               NOT NULL REFERENCES users(roll_number) ON DELETE CASCADE,
    title       TEXT               NOT NULL,
    description TEXT,
    repo_url    TEXT,
    demo_url    TEXT,
    tags        JSONB              DEFAULT '[]',
    max_members INT                DEFAULT 5,
    status      project_status     NOT NULL DEFAULT 'open',
    visibility  project_visibility NOT NULL DEFAULT 'college',
    created_at  TIMESTAMPTZ        NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_projects_college    ON projects(college_id);
CREATE INDEX idx_projects_created_by ON projects(created_by);
CREATE INDEX idx_projects_status     ON projects(status);

ALTER TABLE projects ENABLE ROW LEVEL SECURITY;

CREATE POLICY "projects_read_college"
    ON projects FOR SELECT
    USING (college_id = current_college_id());

CREATE POLICY "projects_insert_own"
    ON projects FOR INSERT
    WITH CHECK (
        created_by = current_roll_number()
        AND college_id = current_college_id()
    );

CREATE POLICY "projects_update_owner"
    ON projects FOR UPDATE
    USING (created_by = current_roll_number());

CREATE POLICY "projects_delete_owner"
    ON projects FOR DELETE
    USING (created_by = current_roll_number());


-- ============================================================
--  PROJECT MEMBERS
-- ============================================================

CREATE TABLE project_members (
    id          UUID                PRIMARY KEY DEFAULT uuid_generate_v4(),
    project_id  UUID                NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    roll_number TEXT                NOT NULL REFERENCES users(roll_number) ON DELETE CASCADE,
    role        project_member_role NOT NULL DEFAULT 'collaborator',
    joined_at   TIMESTAMPTZ         NOT NULL DEFAULT NOW(),
    UNIQUE (project_id, roll_number)
);

CREATE INDEX idx_project_members_project ON project_members(project_id);
CREATE INDEX idx_project_members_roll    ON project_members(roll_number);

ALTER TABLE project_members ENABLE ROW LEVEL SECURITY;

CREATE POLICY "project_members_read_college"
    ON project_members FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM projects p
            WHERE p.id = project_members.project_id
            AND p.college_id = current_college_id()
        )
    );


-- ============================================================
--  PROJECT REQUESTS
-- ============================================================

CREATE TABLE project_requests (
    id          UUID           PRIMARY KEY DEFAULT uuid_generate_v4(),
    project_id  UUID           NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    roll_number TEXT           NOT NULL REFERENCES users(roll_number) ON DELETE CASCADE,
    message     TEXT,
    status      request_status NOT NULL DEFAULT 'pending',
    created_at  TIMESTAMPTZ    NOT NULL DEFAULT NOW(),
    UNIQUE (project_id, roll_number)
);

CREATE INDEX idx_project_requests_project ON project_requests(project_id);
CREATE INDEX idx_project_requests_roll    ON project_requests(roll_number);

ALTER TABLE project_requests ENABLE ROW LEVEL SECURITY;

CREATE POLICY "project_requests_read"
    ON project_requests FOR SELECT
    USING (
        roll_number = current_roll_number()
        OR EXISTS (
            SELECT 1 FROM projects
            WHERE id = project_requests.project_id
            AND created_by = current_roll_number()
        )
    );

CREATE POLICY "project_requests_insert_self"
    ON project_requests FOR INSERT
    WITH CHECK (roll_number = current_roll_number());

CREATE POLICY "project_requests_update_owner"
    ON project_requests FOR UPDATE
    USING (
        EXISTS (
            SELECT 1 FROM projects
            WHERE id = project_requests.project_id
            AND created_by = current_roll_number()
        )
    );

-- Auto-add approved requester into project_members
CREATE OR REPLACE FUNCTION handle_project_request_approval()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.status = 'approved' AND OLD.status = 'pending' THEN
        INSERT INTO project_members (project_id, roll_number, role)
        VALUES (NEW.project_id, NEW.roll_number, 'collaborator')
        ON CONFLICT (project_id, roll_number) DO NOTHING;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER trg_project_request_approval
    AFTER UPDATE ON project_requests
    FOR EACH ROW
    EXECUTE FUNCTION handle_project_request_approval();


-- ============================================================
--  PROJECT SKILLS
-- ============================================================

CREATE TABLE project_skills (
    id         UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    project_id UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    skill_id   UUID NOT NULL REFERENCES skills(id)   ON DELETE CASCADE,
    UNIQUE (project_id, skill_id)
);

CREATE INDEX idx_project_skills_project ON project_skills(project_id);


-- ============================================================
--  COMPANIES
-- ============================================================

CREATE TABLE companies (
    id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    college_id  UUID NOT NULL REFERENCES colleges(id) ON DELETE CASCADE,
    name        TEXT NOT NULL,
    logo_url    TEXT,
    website_url TEXT,
    industry    TEXT,
    description TEXT,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (college_id, name)
);

CREATE INDEX idx_companies_college ON companies(college_id);

ALTER TABLE companies ENABLE ROW LEVEL SECURITY;

CREATE POLICY "companies_read_same_college"
    ON companies FOR SELECT
    USING (college_id = current_college_id());

CREATE POLICY "companies_write_admin"
    ON companies FOR ALL
    USING (
        EXISTS (
            SELECT 1 FROM users
            WHERE auth_id = auth.uid()
            AND college_id = companies.college_id
            AND role = 'admin'
        )
    );


-- ============================================================
--  COMPANY EMPLOYEES
-- ============================================================

CREATE TABLE company_employees (
    id          UUID    PRIMARY KEY DEFAULT uuid_generate_v4(),
    company_id  UUID    NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
    roll_number TEXT    NOT NULL REFERENCES users(roll_number) ON DELETE CASCADE,
    job_title   TEXT,
    department  TEXT,
    joined_date DATE,
    is_verified BOOLEAN NOT NULL DEFAULT FALSE,
    is_visible  BOOLEAN NOT NULL DEFAULT TRUE,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (company_id, roll_number)
);

CREATE INDEX idx_company_employees_company ON company_employees(company_id);
CREATE INDEX idx_company_employees_roll    ON company_employees(roll_number);

ALTER TABLE company_employees ENABLE ROW LEVEL SECURITY;

CREATE POLICY "company_employees_read_same_college"
    ON company_employees FOR SELECT
    USING (
        is_visible = TRUE
        AND EXISTS (
            SELECT 1 FROM companies c
            WHERE c.id = company_employees.company_id
            AND c.college_id = current_college_id()
        )
    );

CREATE POLICY "company_employees_manage_own"
    ON company_employees FOR ALL
    USING (roll_number = current_roll_number());


-- ============================================================
--  MEMORIES
-- ============================================================

CREATE TABLE memories (
    id          UUID       PRIMARY KEY DEFAULT uuid_generate_v4(),
    section_id  UUID       NOT NULL REFERENCES sections(id) ON DELETE CASCADE,
    uploaded_by TEXT       REFERENCES users(roll_number) ON DELETE SET NULL,
    title       TEXT,
    media_url   TEXT       NOT NULL,
    media_type  media_type NOT NULL DEFAULT 'image',
    caption     TEXT,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_memories_section ON memories(section_id);

ALTER TABLE memories ENABLE ROW LEVEL SECURITY;

CREATE POLICY "memories_read_section_members"
    ON memories FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM section_members
            WHERE section_id = memories.section_id
            AND roll_number = current_roll_number()
        )
    );

CREATE POLICY "memories_insert_section_members"
    ON memories FOR INSERT
    WITH CHECK (
        uploaded_by = current_roll_number()
        AND EXISTS (
            SELECT 1 FROM section_members
            WHERE section_id = memories.section_id
            AND roll_number = current_roll_number()
        )
    );

CREATE POLICY "memories_delete_own_or_admin"
    ON memories FOR DELETE
    USING (
        uploaded_by = current_roll_number()
        OR EXISTS (
            SELECT 1 FROM users
            WHERE auth_id = auth.uid() AND role = 'admin'
        )
    );


-- ============================================================
--  ANALYTICS VIEWS
-- ============================================================

-- Students per batch per branch
CREATE VIEW vw_batch_branch_counts AS
SELECT
    b.college_id,
    b.year                  AS batch_year,
    b.label                 AS batch_label,
    br.code                 AS branch_code,
    br.name                 AS branch_name,
    COUNT(sm.roll_number)   AS student_count
FROM batches b
JOIN sections s          ON s.batch_id    = b.id
JOIN branches br         ON br.id         = s.branch_id
JOIN section_members sm  ON sm.section_id = s.id
GROUP BY b.college_id, b.year, b.label, br.code, br.name;

-- Company headcount per college
CREATE VIEW vw_company_headcount AS
SELECT
    c.college_id,
    c.id                    AS company_id,
    c.name                  AS company_name,
    c.industry,
    COUNT(ce.roll_number)   AS employee_count
FROM companies c
LEFT JOIN company_employees ce
    ON ce.company_id = c.id AND ce.is_visible = TRUE
GROUP BY c.college_id, c.id, c.name, c.industry;

-- Open projects with live member count
CREATE VIEW vw_open_projects AS
SELECT
    p.id,
    p.college_id,
    p.title,
    p.description,
    p.tags,
    p.max_members,
    p.status,
    p.created_at,
    p.created_by            AS creator_roll,
    u.name                  AS creator_name,
    u.avatar_url            AS creator_avatar,
    COUNT(pm.roll_number)   AS current_members
FROM projects p
JOIN users u             ON u.roll_number = p.created_by
LEFT JOIN project_members pm ON pm.project_id = p.id
WHERE p.status = 'open'
GROUP BY p.id, p.created_by, u.name, u.avatar_url;


-- ============================================================
--  DUMMY DATA
-- ============================================================

-- ── Colleges ─────────────────────────────────────────────────

INSERT INTO colleges (id, name, domain, code, city, state) VALUES
  ('c1000000-0000-0000-0000-000000000001', 'IIT Hyderabad',         'iith.ac.in',                  'IITH',  'Hyderabad', 'Telangana'),
  ('c1000000-0000-0000-0000-000000000002', 'BITS Pilani Hyderabad', 'hyderabad.bits-pilani.ac.in', 'BITSH', 'Hyderabad', 'Telangana'),
  ('c1000000-0000-0000-0000-000000000003', 'NIT Warangal',          'nitw.ac.in',                  'NITW',  'Warangal',  'Telangana');


-- ── Branches ─────────────────────────────────────────────────

INSERT INTO branches (id, college_id, name, code) VALUES
  ('b1000000-0000-0000-0000-000000000001', 'c1000000-0000-0000-0000-000000000001', 'Computer Science and Engineering',        'CSE'),
  ('b1000000-0000-0000-0000-000000000002', 'c1000000-0000-0000-0000-000000000001', 'Electrical Engineering',                  'EE'),
  ('b1000000-0000-0000-0000-000000000003', 'c1000000-0000-0000-0000-000000000001', 'Artificial Intelligence and Data Science', 'AIDS'),
  ('b1000000-0000-0000-0000-000000000004', 'c1000000-0000-0000-0000-000000000001', 'Mechanical Engineering',                  'ME'),
  ('b1000000-0000-0000-0000-000000000005', 'c1000000-0000-0000-0000-000000000002', 'Computer Science',                        'CS'),
  ('b1000000-0000-0000-0000-000000000006', 'c1000000-0000-0000-0000-000000000002', 'Electronics and Communication',           'ECE'),
  ('b1000000-0000-0000-0000-000000000007', 'c1000000-0000-0000-0000-000000000003', 'Computer Science and Engineering',        'CSE'),
  ('b1000000-0000-0000-0000-000000000008', 'c1000000-0000-0000-0000-000000000003', 'Civil Engineering',                       'CE');


-- ── Batches ──────────────────────────────────────────────────

INSERT INTO batches (id, college_id, year, label) VALUES
  ('ba000000-0000-0000-0000-000000000001', 'c1000000-0000-0000-0000-000000000001', 2022, 'Batch of 2022'),
  ('ba000000-0000-0000-0000-000000000002', 'c1000000-0000-0000-0000-000000000001', 2023, 'Batch of 2023'),
  ('ba000000-0000-0000-0000-000000000003', 'c1000000-0000-0000-0000-000000000001', 2024, 'Batch of 2024'),
  ('ba000000-0000-0000-0000-000000000004', 'c1000000-0000-0000-0000-000000000001', 2025, 'Batch of 2025'),
  ('ba000000-0000-0000-0000-000000000005', 'c1000000-0000-0000-0000-000000000002', 2024, 'Batch of 2024'),
  ('ba000000-0000-0000-0000-000000000006', 'c1000000-0000-0000-0000-000000000003', 2024, 'Batch of 2024');


-- ── Users ────────────────────────────────────────────────────
--
--  roll_number  = PK (college-issued)
--  college_email must match college domain (trigger enforced)
--  personal_email is optional — no domain restriction
--  auth_email = active login email (college or personal)
--  auth_id = NULL here; set on first Supabase Auth login
--
--  Alumni (CS21B005, CS21B008, f20190001) use personal_email
--  as auth_email — simulating the case where they registered
--  their personal mail as the active login after graduating.

INSERT INTO users
    (roll_number, college_id, college_email, personal_email, auth_email, name, role, status, college_email_verified_at)
VALUES
  ('CS22B001', 'c1000000-0000-0000-0000-000000000001', 'cs22b001@iith.ac.in', 'arjun.sharma@gmail.com',  'cs22b001@iith.ac.in',    'Arjun Sharma',   'student', 'active', NOW()),
  ('CS22B002', 'c1000000-0000-0000-0000-000000000001', 'cs22b002@iith.ac.in', 'priya.nair@gmail.com',    'cs22b002@iith.ac.in',    'Priya Nair',     'student', 'active', NOW()),
  ('CS23B001', 'c1000000-0000-0000-0000-000000000001', 'cs23b001@iith.ac.in', NULL,                      'cs23b001@iith.ac.in',    'Kiran Reddy',    'student', 'active', NOW()),
  ('AI24B001', 'c1000000-0000-0000-0000-000000000001', 'ai24b001@iith.ac.in', 'ananya.rao@gmail.com',    'ai24b001@iith.ac.in',    'Ananya Rao',     'student', 'active', NOW()),
  ('EE22B010', 'c1000000-0000-0000-0000-000000000001', 'ee22b010@iith.ac.in', NULL,                      'ee22b010@iith.ac.in',    'Rohit Mehra',    'student', 'active', NOW()),
  ('CS21B005', 'c1000000-0000-0000-0000-000000000001', 'cs21b005@iith.ac.in', 'sneha.pillai@gmail.com',  'sneha.pillai@gmail.com', 'Sneha Pillai',   'alumni',  'active', NOW()),
  ('CS21B008', 'c1000000-0000-0000-0000-000000000001', 'cs21b008@iith.ac.in', 'dev.menon@gmail.com',     'dev.menon@gmail.com',    'Dev Menon',      'alumni',  'active', NOW()),
  ('ME24B003', 'c1000000-0000-0000-0000-000000000001', 'me24b003@iith.ac.in', NULL,                      'me24b003@iith.ac.in',    'Lakshmi Venkat', 'student', 'active', NOW()),
  ('CS24B012', 'c1000000-0000-0000-0000-000000000001', 'cs24b012@iith.ac.in', 'varun.gupta@outlook.com', 'cs24b012@iith.ac.in',    'Varun Gupta',    'student', 'active', NOW()),
  -- Admin has no roll number in the traditional sense; using a placeholder convention
  ('ADMIN001', 'c1000000-0000-0000-0000-000000000001', 'admin@iith.ac.in',    NULL,                      'admin@iith.ac.in',       'IITH Admin',     'admin',   'active', NOW());

INSERT INTO users
    (roll_number, college_id, college_email, personal_email, auth_email, name, role, status, college_email_verified_at)
VALUES
  ('f20190001', 'c1000000-0000-0000-0000-000000000002', 'f20190001@hyderabad.bits-pilani.ac.in', 'aditya.kumar@gmail.com', 'aditya.kumar@gmail.com',              'Aditya Kumar', 'alumni',  'active', NOW()),
  ('f20230045', 'c1000000-0000-0000-0000-000000000002', 'f20230045@hyderabad.bits-pilani.ac.in', NULL,                     'f20230045@hyderabad.bits-pilani.ac.in','Meera Iyer',   'student', 'active', NOW());


-- ── Profiles ─────────────────────────────────────────────────
-- Trigger auto-creates blank rows on INSERT above.
-- These UPDATEs fill in the details.

UPDATE profiles SET
    bio          = 'Final year CSE student. Into distributed systems and open source.',
    linkedin_url = 'https://linkedin.com/in/arjunsharma',
    github_url   = 'https://github.com/arjunsharma',
    phone        = '+91-9876543210',
    social_links = '{"twitter": "https://twitter.com/arjunsharma"}'
WHERE roll_number = 'CS22B001';

UPDATE profiles SET
    bio          = 'ML enthusiast. Working on NLP research with Prof. Rao.',
    linkedin_url = 'https://linkedin.com/in/priyanair',
    github_url   = 'https://github.com/priyanair',
    social_links = '{"kaggle": "https://kaggle.com/priyanair"}'
WHERE roll_number = 'CS22B002';

UPDATE profiles SET
    bio          = 'Passionate about AI and computer vision. Research intern at IIIT-H.',
    linkedin_url = 'https://linkedin.com/in/ananyarao',
    github_url   = 'https://github.com/ananyarao'
WHERE roll_number = 'AI24B001';

UPDATE profiles SET
    bio           = 'SDE-2 at Google. IITH CSE 2021 alum. Happy to mentor juniors.',
    linkedin_url  = 'https://linkedin.com/in/sneha-pillai',
    github_url    = 'https://github.com/snehapillai',
    portfolio_url = 'https://snehapillai.dev'
WHERE roll_number = 'CS21B005';

UPDATE profiles SET
    bio          = 'Product at Razorpay. Built the checkout SDK. Open to coffee chats.',
    linkedin_url = 'https://linkedin.com/in/devmenon',
    github_url   = 'https://github.com/devmenon'
WHERE roll_number = 'CS21B008';


-- ── Sections ─────────────────────────────────────────────────

INSERT INTO sections (id, batch_id, branch_id, name, created_by) VALUES
  ('s1000000-0000-0000-0000-000000000001', 'ba000000-0000-0000-0000-000000000003', 'b1000000-0000-0000-0000-000000000001', 'Section A', 'ADMIN001'),
  ('s1000000-0000-0000-0000-000000000002', 'ba000000-0000-0000-0000-000000000003', 'b1000000-0000-0000-0000-000000000001', 'Section B', 'ADMIN001'),
  ('s1000000-0000-0000-0000-000000000003', 'ba000000-0000-0000-0000-000000000003', 'b1000000-0000-0000-0000-000000000001', 'Section C', 'ADMIN001'),
  ('s1000000-0000-0000-0000-000000000004', 'ba000000-0000-0000-0000-000000000003', 'b1000000-0000-0000-0000-000000000003', 'Section A', 'ADMIN001'),
  ('s1000000-0000-0000-0000-000000000005', 'ba000000-0000-0000-0000-000000000004', 'b1000000-0000-0000-0000-000000000001', 'Section A', 'ADMIN001'),
  ('s1000000-0000-0000-0000-000000000006', 'ba000000-0000-0000-0000-000000000002', 'b1000000-0000-0000-0000-000000000001', 'Section A', 'ADMIN001');


-- ── Section Members ──────────────────────────────────────────

INSERT INTO section_members (section_id, roll_number, role) VALUES
  ('s1000000-0000-0000-0000-000000000003', 'CS22B001', 'section_admin'),
  ('s1000000-0000-0000-0000-000000000003', 'CS22B002', 'member'),
  ('s1000000-0000-0000-0000-000000000003', 'CS23B001', 'member'),
  ('s1000000-0000-0000-0000-000000000004', 'AI24B001',  'section_admin'),
  ('s1000000-0000-0000-0000-000000000001', 'EE22B010', 'member'),
  ('s1000000-0000-0000-0000-000000000005', 'CS24B012', 'member'),
  ('s1000000-0000-0000-0000-000000000001', 'ME24B003', 'member');


-- ── Skills ───────────────────────────────────────────────────

INSERT INTO skills (id, name, category) VALUES
  ('sk000000-0000-0000-0000-000000000001', 'Python',           'Programming'),
  ('sk000000-0000-0000-0000-000000000002', 'JavaScript',       'Programming'),
  ('sk000000-0000-0000-0000-000000000003', 'TypeScript',       'Programming'),
  ('sk000000-0000-0000-0000-000000000004', 'React',            'Framework'),
  ('sk000000-0000-0000-0000-000000000005', 'Next.js',          'Framework'),
  ('sk000000-0000-0000-0000-000000000006', 'Node.js',          'Framework'),
  ('sk000000-0000-0000-0000-000000000007', 'PostgreSQL',       'Database'),
  ('sk000000-0000-0000-0000-000000000008', 'Machine Learning', 'Domain'),
  ('sk000000-0000-0000-0000-000000000009', 'Deep Learning',    'Domain'),
  ('sk000000-0000-0000-0000-000000000010', 'Docker',           'Tool'),
  ('sk000000-0000-0000-0000-000000000011', 'Git',              'Tool'),
  ('sk000000-0000-0000-0000-000000000012', 'Figma',            'Design'),
  ('sk000000-0000-0000-0000-000000000013', 'C++',              'Programming'),
  ('sk000000-0000-0000-0000-000000000014', 'Rust',             'Programming'),
  ('sk000000-0000-0000-0000-000000000015', 'Go',               'Programming');


-- ── User Skills ──────────────────────────────────────────────

INSERT INTO user_skills (roll_number, skill_id, proficiency) VALUES
  ('CS22B001', 'sk000000-0000-0000-0000-000000000001', 'expert'),
  ('CS22B001', 'sk000000-0000-0000-0000-000000000002', 'intermediate'),
  ('CS22B001', 'sk000000-0000-0000-0000-000000000007', 'expert'),
  ('CS22B001', 'sk000000-0000-0000-0000-000000000010', 'intermediate'),
  ('CS22B001', 'sk000000-0000-0000-0000-000000000011', 'expert'),

  ('CS22B002', 'sk000000-0000-0000-0000-000000000001', 'expert'),
  ('CS22B002', 'sk000000-0000-0000-0000-000000000008', 'intermediate'),
  ('CS22B002', 'sk000000-0000-0000-0000-000000000009', 'beginner'),

  ('CS23B001', 'sk000000-0000-0000-0000-000000000002', 'expert'),
  ('CS23B001', 'sk000000-0000-0000-0000-000000000003', 'intermediate'),
  ('CS23B001', 'sk000000-0000-0000-0000-000000000004', 'intermediate'),
  ('CS23B001', 'sk000000-0000-0000-0000-000000000005', 'beginner'),

  ('AI24B001', 'sk000000-0000-0000-0000-000000000008', 'expert'),
  ('AI24B001', 'sk000000-0000-0000-0000-000000000009', 'intermediate'),
  ('AI24B001', 'sk000000-0000-0000-0000-000000000001', 'expert'),

  ('CS21B005', 'sk000000-0000-0000-0000-000000000001', 'expert'),
  ('CS21B005', 'sk000000-0000-0000-0000-000000000007', 'expert'),
  ('CS21B005', 'sk000000-0000-0000-0000-000000000010', 'expert'),
  ('CS21B005', 'sk000000-0000-0000-0000-000000000015', 'intermediate'),

  ('CS21B008', 'sk000000-0000-0000-0000-000000000002', 'expert'),
  ('CS21B008', 'sk000000-0000-0000-0000-000000000003', 'expert'),
  ('CS21B008', 'sk000000-0000-0000-0000-000000000004', 'expert'),
  ('CS21B008', 'sk000000-0000-0000-0000-000000000006', 'expert');


-- ── Projects ─────────────────────────────────────────────────

INSERT INTO projects (id, college_id, created_by, title, description, repo_url, tags, max_members, status, visibility) VALUES
  (
    'p1000000-0000-0000-0000-000000000001',
    'c1000000-0000-0000-0000-000000000001', 'CS22B001',
    'Campus Event Aggregator',
    'Unified platform to track fests, hackathons, and talks at IITH. Tired of missing events scattered across 10 WhatsApp groups.',
    'https://github.com/arjunsharma/campus-events',
    '["web", "Next.js", "PostgreSQL"]', 4, 'open', 'college'
  ),
  (
    'p1000000-0000-0000-0000-000000000002',
    'c1000000-0000-0000-0000-000000000001', 'CS22B002',
    'Lecture Notes OCR + Search',
    'Upload handwritten lecture notes, get searchable text back via OCR and vector search. Need someone for the ML pipeline and someone for the React UI.',
    NULL,
    '["ML", "Python", "React", "OCR"]', 3, 'open', 'college'
  ),
  (
    'p1000000-0000-0000-0000-000000000003',
    'c1000000-0000-0000-0000-000000000001', 'AI24B001',
    'Placement Predictor',
    'Predict placement outcomes from CGPA, skills, and internship history using IITH historical data. Looking for data folks and a backend dev.',
    'https://github.com/ananyarao/placement-predict',
    '["ML", "Python", "FastAPI", "data"]', 5, 'in_progress', 'college'
  ),
  (
    'p1000000-0000-0000-0000-000000000004',
    'c1000000-0000-0000-0000-000000000001', 'CS23B001',
    'Mess Menu App',
    'Mobile app to check today''s mess menu, rate the food, and get notified about special meals. Classic idea — nobody has shipped it yet.',
    NULL,
    '["mobile", "React Native", "Node.js"]', 3, 'open', 'college'
  );


-- ── Project Members ──────────────────────────────────────────

INSERT INTO project_members (project_id, roll_number, role) VALUES
  ('p1000000-0000-0000-0000-000000000001', 'CS22B001', 'owner'),
  ('p1000000-0000-0000-0000-000000000001', 'CS23B001', 'collaborator'),
  ('p1000000-0000-0000-0000-000000000002', 'CS22B002', 'owner'),
  ('p1000000-0000-0000-0000-000000000003', 'AI24B001',  'owner'),
  ('p1000000-0000-0000-0000-000000000003', 'CS22B002', 'collaborator'),
  ('p1000000-0000-0000-0000-000000000004', 'CS23B001', 'owner');


-- ── Project Requests ─────────────────────────────────────────

INSERT INTO project_requests (project_id, roll_number, message, status) VALUES
  ('p1000000-0000-0000-0000-000000000001', 'EE22B010', 'Built event scrapers before — can own the data pipeline.',         'pending'),
  ('p1000000-0000-0000-0000-000000000002', 'AI24B001',  'Worked with Tesseract and CLIP embeddings. Can own ML pipeline.',  'approved'),
  ('p1000000-0000-0000-0000-000000000004', 'CS24B012', 'Know React Native well, can help ship the mobile app.',            'pending');


-- ── Project Skills ───────────────────────────────────────────

INSERT INTO project_skills (project_id, skill_id) VALUES
  ('p1000000-0000-0000-0000-000000000001', 'sk000000-0000-0000-0000-000000000005'),
  ('p1000000-0000-0000-0000-000000000001', 'sk000000-0000-0000-0000-000000000007'),
  ('p1000000-0000-0000-0000-000000000002', 'sk000000-0000-0000-0000-000000000001'),
  ('p1000000-0000-0000-0000-000000000002', 'sk000000-0000-0000-0000-000000000008'),
  ('p1000000-0000-0000-0000-000000000002', 'sk000000-0000-0000-0000-000000000004'),
  ('p1000000-0000-0000-0000-000000000003', 'sk000000-0000-0000-0000-000000000008'),
  ('p1000000-0000-0000-0000-000000000003', 'sk000000-0000-0000-0000-000000000001'),
  ('p1000000-0000-0000-0000-000000000004', 'sk000000-0000-0000-0000-000000000006');


-- ── Companies ────────────────────────────────────────────────

INSERT INTO companies (id, college_id, name, logo_url, website_url, industry, description) VALUES
  ('co000000-0000-0000-0000-000000000001', 'c1000000-0000-0000-0000-000000000001', 'Google',    NULL, 'https://google.com',    'Technology',       'Google LLC — search, cloud, and beyond.'),
  ('co000000-0000-0000-0000-000000000002', 'c1000000-0000-0000-0000-000000000001', 'Microsoft', NULL, 'https://microsoft.com', 'Technology',       'Microsoft — software, cloud, and devices.'),
  ('co000000-0000-0000-0000-000000000003', 'c1000000-0000-0000-0000-000000000001', 'Amazon',    NULL, 'https://amazon.com',    'Technology',       'Amazon — e-commerce and AWS cloud.'),
  ('co000000-0000-0000-0000-000000000004', 'c1000000-0000-0000-0000-000000000001', 'Razorpay',  NULL, 'https://razorpay.com',  'Fintech',          'India-based payments infrastructure company.'),
  ('co000000-0000-0000-0000-000000000005', 'c1000000-0000-0000-0000-000000000001', 'Flipkart',  NULL, 'https://flipkart.com',  'E-commerce',       'Indian e-commerce company, Walmart subsidiary.'),
  ('co000000-0000-0000-0000-000000000006', 'c1000000-0000-0000-0000-000000000001', 'DRDO',      NULL, 'https://drdo.gov.in',   'Defence Research', 'Defence Research and Development Organisation.'),
  ('co000000-0000-0000-0000-000000000007', 'c1000000-0000-0000-0000-000000000002', 'Qualcomm',  NULL, 'https://qualcomm.com',  'Semiconductors',   'American semiconductor and telecom equipment company.');


-- ── Company Employees ────────────────────────────────────────

INSERT INTO company_employees (company_id, roll_number, job_title, department, joined_date, is_verified, is_visible) VALUES
  ('co000000-0000-0000-0000-000000000001', 'CS21B005', 'Software Engineer II',          'Search Infrastructure',  '2022-08-01', TRUE,  TRUE),
  ('co000000-0000-0000-0000-000000000004', 'CS21B008', 'Product Manager',               'Checkout Experience',    '2022-07-15', TRUE,  TRUE),
  ('co000000-0000-0000-0000-000000000002', 'EE22B010', 'Software Development Engineer', 'Azure Compute',          '2023-01-10', TRUE,  TRUE),
  ('co000000-0000-0000-0000-000000000003', 'f20190001','SDE-1',                          'Alexa AI',               '2023-06-20', FALSE, TRUE),
  ('co000000-0000-0000-0000-000000000005', 'ME24B003', 'Data Analyst Intern',            'Supply Chain Analytics', '2025-05-01', FALSE, TRUE);


-- ── Memories ─────────────────────────────────────────────────

INSERT INTO memories (section_id, uploaded_by, title, media_url, media_type, caption) VALUES
  ('s1000000-0000-0000-0000-000000000003', 'CS22B001', 'Hackathon Night Oct 2023', 'https://storage.iith.ac.in/memories/hack_oct2023.jpg',    'image', 'Our team pulling an all-nighter at the CSE lab. We came 2nd!'),
  ('s1000000-0000-0000-0000-000000000003', 'CS22B002', 'Graduation Rehearsal',     'https://storage.iith.ac.in/memories/grad_rehearsal.jpg',  'image', 'Practicing for the big day. Someone tripped on the stage.'),
  ('s1000000-0000-0000-0000-000000000003', 'CS23B001', 'End Sem Grind',            'https://storage.iith.ac.in/memories/endsem_library.jpg',  'image', 'Library at 2 AM. Some of us made it.'),
  ('s1000000-0000-0000-0000-000000000001', 'EE22B010', 'Section A Farewell',       'https://storage.iith.ac.in/memories/seca_farewell.jpg',   'image', 'Last day together before placements. Miss this group every day.');


-- ============================================================
--  SAMPLE ANALYTICS QUERIES (uncomment to run)
-- ============================================================

-- 1. Students per branch for Batch 2024 at IITH
-- SELECT * FROM vw_batch_branch_counts
-- WHERE college_id = 'c1000000-0000-0000-0000-000000000001' AND batch_year = 2024;

-- 2. Companies ranked by IITH alumni headcount
-- SELECT * FROM vw_company_headcount
-- WHERE college_id = 'c1000000-0000-0000-0000-000000000001'
-- ORDER BY employee_count DESC;

-- 3. Open projects at IITH needing ML skills
-- SELECT op.title, op.creator_name, op.current_members, op.max_members
-- FROM vw_open_projects op
-- JOIN project_skills ps ON ps.project_id = op.id
-- JOIN skills s ON s.id = ps.skill_id
-- WHERE op.college_id = 'c1000000-0000-0000-0000-000000000001'
-- AND s.name = 'Machine Learning';

-- 4. Full profile + skills for a student by roll number
-- SELECT u.name, u.roll_number, u.role,
--        p.bio, p.linkedin_url, p.github_url,
--        array_agg(s.name || ' (' || us.proficiency || ')') AS skills
-- FROM users u
-- JOIN profiles p      ON p.roll_number  = u.roll_number
-- JOIN user_skills us  ON us.roll_number = u.roll_number
-- JOIN skills s        ON s.id = us.skill_id
-- WHERE u.roll_number = 'CS22B001'
-- GROUP BY u.name, u.roll_number, u.role, p.bio, p.linkedin_url, p.github_url;

-- 5. Alumni at a specific company contactable by IITH students
-- SELECT u.name, u.college_email, u.personal_email,
--        ce.job_title, ce.department, ce.joined_date
-- FROM company_employees ce
-- JOIN users u     ON u.roll_number = ce.roll_number
-- JOIN companies c ON c.id = ce.company_id
-- WHERE c.name = 'Google'
-- AND c.college_id = 'c1000000-0000-0000-0000-000000000001'
-- AND ce.is_visible = TRUE;

-- 6. Resolve a login email → roll_number (used in auth middleware)
-- SELECT roll_number, name, role, college_id
-- FROM users
-- WHERE auth_email = 'arjun.sharma@gmail.com';
