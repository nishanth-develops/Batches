-- ============================================================
--  BATCHES PLATFORM — SEED DATA
--  Run AFTER batches_schema.sql
--  All UUIDs use valid hex characters (0-9, a-f) only
-- ============================================================


-- ── Colleges ─────────────────────────────────────────────────

INSERT INTO colleges (id, name, domain, code, city, state) VALUES
  ('c1000000-0000-4000-a000-000000000001', 'IIT Hyderabad',         'iith.ac.in',                  'IITH',  'Hyderabad', 'Telangana'),
  ('c1000000-0000-4000-a000-000000000002', 'BITS Pilani Hyderabad', 'hyderabad.bits-pilani.ac.in', 'BITSH', 'Hyderabad', 'Telangana'),
  ('c1000000-0000-4000-a000-000000000003', 'NIT Warangal',          'nitw.ac.in',                  'NITW',  'Warangal',  'Telangana');


-- ── Branches ─────────────────────────────────────────────────

INSERT INTO branches (id, college_id, name, code) VALUES
  ('b1000000-0000-4000-a000-000000000001', 'c1000000-0000-4000-a000-000000000001', 'Computer Science and Engineering',         'CSE'),
  ('b1000000-0000-4000-a000-000000000002', 'c1000000-0000-4000-a000-000000000001', 'Electrical Engineering',                   'EE'),
  ('b1000000-0000-4000-a000-000000000003', 'c1000000-0000-4000-a000-000000000001', 'Artificial Intelligence and Data Science',  'AIDS'),
  ('b1000000-0000-4000-a000-000000000004', 'c1000000-0000-4000-a000-000000000001', 'Mechanical Engineering',                   'ME'),
  ('b1000000-0000-4000-a000-000000000005', 'c1000000-0000-4000-a000-000000000002', 'Computer Science',                         'CS'),
  ('b1000000-0000-4000-a000-000000000006', 'c1000000-0000-4000-a000-000000000002', 'Electronics and Communication',            'ECE'),
  ('b1000000-0000-4000-a000-000000000007', 'c1000000-0000-4000-a000-000000000003', 'Computer Science and Engineering',         'CSE'),
  ('b1000000-0000-4000-a000-000000000008', 'c1000000-0000-4000-a000-000000000003', 'Civil Engineering',                        'CE');


-- ── Batches ──────────────────────────────────────────────────

INSERT INTO batches (id, college_id, year, label) VALUES
  ('ba000000-0000-4000-a000-000000000001', 'c1000000-0000-4000-a000-000000000001', 2022, 'Batch of 2022'),
  ('ba000000-0000-4000-a000-000000000002', 'c1000000-0000-4000-a000-000000000001', 2023, 'Batch of 2023'),
  ('ba000000-0000-4000-a000-000000000003', 'c1000000-0000-4000-a000-000000000001', 2024, 'Batch of 2024'),
  ('ba000000-0000-4000-a000-000000000004', 'c1000000-0000-4000-a000-000000000001', 2025, 'Batch of 2025'),
  ('ba000000-0000-4000-a000-000000000005', 'c1000000-0000-4000-a000-000000000002', 2024, 'Batch of 2024'),
  ('ba000000-0000-4000-a000-000000000006', 'c1000000-0000-4000-a000-000000000003', 2024, 'Batch of 2024');


-- ── Users ────────────────────────────────────────────────────
--
--  roll_number  = PK
--  college_email must match college domain (trigger enforced)
--  personal_email is optional — no domain restriction
--  auth_email = active login email (college or personal)
--  auth_id = NULL here; populated on first Supabase Auth login
--
--  Alumni rows use personal_email as auth_email — simulating
--  the case where they switched to personal login post-graduation.

INSERT INTO users
  (roll_number, college_id, college_email, personal_email, auth_email, name, role, status, college_email_verified_at)
VALUES
  ('CS22B001', 'c1000000-0000-4000-a000-000000000001', 'cs22b001@iith.ac.in', 'arjun.sharma@gmail.com',  'cs22b001@iith.ac.in',    'Arjun Sharma',   'student', 'active', NOW()),
  ('CS22B002', 'c1000000-0000-4000-a000-000000000001', 'cs22b002@iith.ac.in', 'priya.nair@gmail.com',    'cs22b002@iith.ac.in',    'Priya Nair',     'student', 'active', NOW()),
  ('CS23B001', 'c1000000-0000-4000-a000-000000000001', 'cs23b001@iith.ac.in', NULL,                      'cs23b001@iith.ac.in',    'Kiran Reddy',    'student', 'active', NOW()),
  ('AI24B001', 'c1000000-0000-4000-a000-000000000001', 'ai24b001@iith.ac.in', 'ananya.rao@gmail.com',    'ai24b001@iith.ac.in',    'Ananya Rao',     'student', 'active', NOW()),
  ('EE22B010', 'c1000000-0000-4000-a000-000000000001', 'ee22b010@iith.ac.in', NULL,                      'ee22b010@iith.ac.in',    'Rohit Mehra',    'student', 'active', NOW()),
  ('CS21B005', 'c1000000-0000-4000-a000-000000000001', 'cs21b005@iith.ac.in', 'sneha.pillai@gmail.com',  'sneha.pillai@gmail.com', 'Sneha Pillai',   'alumni',  'active', NOW()),
  ('CS21B008', 'c1000000-0000-4000-a000-000000000001', 'cs21b008@iith.ac.in', 'dev.menon@gmail.com',     'dev.menon@gmail.com',    'Dev Menon',      'alumni',  'active', NOW()),
  ('ME24B003', 'c1000000-0000-4000-a000-000000000001', 'me24b003@iith.ac.in', NULL,                      'me24b003@iith.ac.in',    'Lakshmi Venkat', 'student', 'active', NOW()),
  ('CS24B012', 'c1000000-0000-4000-a000-000000000001', 'cs24b012@iith.ac.in', 'varun.gupta@outlook.com', 'cs24b012@iith.ac.in',    'Varun Gupta',    'student', 'active', NOW()),
  ('ADMIN001', 'c1000000-0000-4000-a000-000000000001', 'admin@iith.ac.in',    NULL,                      'admin@iith.ac.in',       'IITH Admin',     'admin',   'active', NOW());

INSERT INTO users
  (roll_number, college_id, college_email, personal_email, auth_email, name, role, status, college_email_verified_at)
VALUES
  ('f20190001', 'c1000000-0000-4000-a000-000000000002', 'f20190001@hyderabad.bits-pilani.ac.in', 'aditya.kumar@gmail.com', 'aditya.kumar@gmail.com',               'Aditya Kumar', 'alumni',  'active', NOW()),
  ('f20230045', 'c1000000-0000-4000-a000-000000000002', 'f20230045@hyderabad.bits-pilani.ac.in', NULL,                     'f20230045@hyderabad.bits-pilani.ac.in', 'Meera Iyer',   'student', 'active', NOW());


-- ── Profiles ─────────────────────────────────────────────────
-- Trigger auto-creates blank rows on user INSERT.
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
  ('a1000000-0000-4000-a000-000000000001', 'ba000000-0000-4000-a000-000000000003', 'b1000000-0000-4000-a000-000000000001', 'Section A', 'ADMIN001'),
  ('a1000000-0000-4000-a000-000000000002', 'ba000000-0000-4000-a000-000000000003', 'b1000000-0000-4000-a000-000000000001', 'Section B', 'ADMIN001'),
  ('a1000000-0000-4000-a000-000000000003', 'ba000000-0000-4000-a000-000000000003', 'b1000000-0000-4000-a000-000000000001', 'Section C', 'ADMIN001'),
  ('a1000000-0000-4000-a000-000000000004', 'ba000000-0000-4000-a000-000000000003', 'b1000000-0000-4000-a000-000000000003', 'Section A', 'ADMIN001'),
  ('a1000000-0000-4000-a000-000000000005', 'ba000000-0000-4000-a000-000000000004', 'b1000000-0000-4000-a000-000000000001', 'Section A', 'ADMIN001'),
  ('a1000000-0000-4000-a000-000000000006', 'ba000000-0000-4000-a000-000000000002', 'b1000000-0000-4000-a000-000000000001', 'Section A', 'ADMIN001');


-- ── Section Members ──────────────────────────────────────────

INSERT INTO section_members (section_id, roll_number, role) VALUES
  ('a1000000-0000-4000-a000-000000000003', 'CS22B001', 'section_admin'),
  ('a1000000-0000-4000-a000-000000000003', 'CS22B002', 'member'),
  ('a1000000-0000-4000-a000-000000000003', 'CS23B001', 'member'),
  ('a1000000-0000-4000-a000-000000000004', 'AI24B001',  'section_admin'),
  ('a1000000-0000-4000-a000-000000000001', 'EE22B010', 'member'),
  ('a1000000-0000-4000-a000-000000000005', 'CS24B012', 'member'),
  ('a1000000-0000-4000-a000-000000000001', 'ME24B003', 'member');


-- ── Skills ───────────────────────────────────────────────────

INSERT INTO skills (id, name, category) VALUES
  ('e1000000-0000-4000-a000-000000000001', 'Python',           'Programming'),
  ('e1000000-0000-4000-a000-000000000002', 'JavaScript',       'Programming'),
  ('e1000000-0000-4000-a000-000000000003', 'TypeScript',       'Programming'),
  ('e1000000-0000-4000-a000-000000000004', 'React',            'Framework'),
  ('e1000000-0000-4000-a000-000000000005', 'Next.js',          'Framework'),
  ('e1000000-0000-4000-a000-000000000006', 'Node.js',          'Framework'),
  ('e1000000-0000-4000-a000-000000000007', 'PostgreSQL',       'Database'),
  ('e1000000-0000-4000-a000-000000000008', 'Machine Learning', 'Domain'),
  ('e1000000-0000-4000-a000-000000000009', 'Deep Learning',    'Domain'),
  ('e1000000-0000-4000-a000-000000000010', 'Docker',           'Tool'),
  ('e1000000-0000-4000-a000-000000000011', 'Git',              'Tool'),
  ('e1000000-0000-4000-a000-000000000012', 'Figma',            'Design'),
  ('e1000000-0000-4000-a000-000000000013', 'C++',              'Programming'),
  ('e1000000-0000-4000-a000-000000000014', 'Rust',             'Programming'),
  ('e1000000-0000-4000-a000-000000000015', 'Go',               'Programming');


-- ── User Skills ──────────────────────────────────────────────

INSERT INTO user_skills (roll_number, skill_id, proficiency) VALUES
  ('CS22B001', 'e1000000-0000-4000-a000-000000000001', 'expert'),
  ('CS22B001', 'e1000000-0000-4000-a000-000000000002', 'intermediate'),
  ('CS22B001', 'e1000000-0000-4000-a000-000000000007', 'expert'),
  ('CS22B001', 'e1000000-0000-4000-a000-000000000010', 'intermediate'),
  ('CS22B001', 'e1000000-0000-4000-a000-000000000011', 'expert'),

  ('CS22B002', 'e1000000-0000-4000-a000-000000000001', 'expert'),
  ('CS22B002', 'e1000000-0000-4000-a000-000000000008', 'intermediate'),
  ('CS22B002', 'e1000000-0000-4000-a000-000000000009', 'beginner'),

  ('CS23B001', 'e1000000-0000-4000-a000-000000000002', 'expert'),
  ('CS23B001', 'e1000000-0000-4000-a000-000000000003', 'intermediate'),
  ('CS23B001', 'e1000000-0000-4000-a000-000000000004', 'intermediate'),
  ('CS23B001', 'e1000000-0000-4000-a000-000000000005', 'beginner'),

  ('AI24B001', 'e1000000-0000-4000-a000-000000000008', 'expert'),
  ('AI24B001', 'e1000000-0000-4000-a000-000000000009', 'intermediate'),
  ('AI24B001', 'e1000000-0000-4000-a000-000000000001', 'expert'),

  ('CS21B005', 'e1000000-0000-4000-a000-000000000001', 'expert'),
  ('CS21B005', 'e1000000-0000-4000-a000-000000000007', 'expert'),
  ('CS21B005', 'e1000000-0000-4000-a000-000000000010', 'expert'),
  ('CS21B005', 'e1000000-0000-4000-a000-000000000015', 'intermediate'),

  ('CS21B008', 'e1000000-0000-4000-a000-000000000002', 'expert'),
  ('CS21B008', 'e1000000-0000-4000-a000-000000000003', 'expert'),
  ('CS21B008', 'e1000000-0000-4000-a000-000000000004', 'expert'),
  ('CS21B008', 'e1000000-0000-4000-a000-000000000006', 'expert');


-- ── Projects ─────────────────────────────────────────────────

INSERT INTO projects (id, college_id, created_by, title, description, repo_url, tags, max_members, status, visibility) VALUES
  (
    'f1000000-0000-4000-a000-000000000001',
    'c1000000-0000-4000-a000-000000000001', 'CS22B001',
    'Campus Event Aggregator',
    'Unified platform to track fests, hackathons, and talks at IITH. Tired of missing events scattered across 10 WhatsApp groups.',
    'https://github.com/arjunsharma/campus-events',
    '["web", "Next.js", "PostgreSQL"]', 4, 'open', 'college'
  ),
  (
    'f1000000-0000-4000-a000-000000000002',
    'c1000000-0000-4000-a000-000000000001', 'CS22B002',
    'Lecture Notes OCR + Search',
    'Upload handwritten lecture notes, get searchable text back via OCR and vector search. Need someone for the ML pipeline and someone for the React UI.',
    NULL,
    '["ML", "Python", "React", "OCR"]', 3, 'open', 'college'
  ),
  (
    'f1000000-0000-4000-a000-000000000003',
    'c1000000-0000-4000-a000-000000000001', 'AI24B001',
    'Placement Predictor',
    'Predict placement outcomes from CGPA, skills, and internship history using IITH historical data. Looking for data folks and a backend dev.',
    'https://github.com/ananyarao/placement-predict',
    '["ML", "Python", "FastAPI", "data"]', 5, 'in_progress', 'college'
  ),
  (
    'f1000000-0000-4000-a000-000000000004',
    'c1000000-0000-4000-a000-000000000001', 'CS23B001',
    'Mess Menu App',
    'Mobile app to check today''s mess menu, rate the food, and get notified about special meals. Classic idea — nobody has shipped it yet.',
    NULL,
    '["mobile", "React Native", "Node.js"]', 3, 'open', 'college'
  );


-- ── Project Members ──────────────────────────────────────────

INSERT INTO project_members (project_id, roll_number, role) VALUES
  ('f1000000-0000-4000-a000-000000000001', 'CS22B001', 'owner'),
  ('f1000000-0000-4000-a000-000000000001', 'CS23B001', 'collaborator'),
  ('f1000000-0000-4000-a000-000000000002', 'CS22B002', 'owner'),
  ('f1000000-0000-4000-a000-000000000003', 'AI24B001',  'owner'),
  ('f1000000-0000-4000-a000-000000000003', 'CS22B002', 'collaborator'),
  ('f1000000-0000-4000-a000-000000000004', 'CS23B001', 'owner');


-- ── Project Requests ─────────────────────────────────────────

INSERT INTO project_requests (project_id, roll_number, message, status) VALUES
  ('f1000000-0000-4000-a000-000000000001', 'EE22B010', 'Built event scrapers before — can own the data pipeline.',        'pending'),
  ('f1000000-0000-4000-a000-000000000002', 'AI24B001',  'Worked with Tesseract and CLIP embeddings. Can own ML pipeline.', 'approved'),
  ('f1000000-0000-4000-a000-000000000004', 'CS24B012', 'Know React Native well, can help ship the mobile app.',           'pending');


-- ── Project Skills ───────────────────────────────────────────

INSERT INTO project_skills (project_id, skill_id) VALUES
  ('f1000000-0000-4000-a000-000000000001', 'e1000000-0000-4000-a000-000000000005'),
  ('f1000000-0000-4000-a000-000000000001', 'e1000000-0000-4000-a000-000000000007'),
  ('f1000000-0000-4000-a000-000000000002', 'e1000000-0000-4000-a000-000000000001'),
  ('f1000000-0000-4000-a000-000000000002', 'e1000000-0000-4000-a000-000000000008'),
  ('f1000000-0000-4000-a000-000000000002', 'e1000000-0000-4000-a000-000000000004'),
  ('f1000000-0000-4000-a000-000000000003', 'e1000000-0000-4000-a000-000000000008'),
  ('f1000000-0000-4000-a000-000000000003', 'e1000000-0000-4000-a000-000000000001'),
  ('f1000000-0000-4000-a000-000000000004', 'e1000000-0000-4000-a000-000000000006');


-- ── Companies ────────────────────────────────────────────────

INSERT INTO companies (id, college_id, name, logo_url, website_url, industry, description) VALUES
  ('d1000000-0000-4000-a000-000000000001', 'c1000000-0000-4000-a000-000000000001', 'Google',    NULL, 'https://google.com',    'Technology',       'Google LLC — search, cloud, and beyond.'),
  ('d1000000-0000-4000-a000-000000000002', 'c1000000-0000-4000-a000-000000000001', 'Microsoft', NULL, 'https://microsoft.com', 'Technology',       'Microsoft — software, cloud, and devices.'),
  ('d1000000-0000-4000-a000-000000000003', 'c1000000-0000-4000-a000-000000000001', 'Amazon',    NULL, 'https://amazon.com',    'Technology',       'Amazon — e-commerce and AWS cloud.'),
  ('d1000000-0000-4000-a000-000000000004', 'c1000000-0000-4000-a000-000000000001', 'Razorpay',  NULL, 'https://razorpay.com',  'Fintech',          'India-based payments infrastructure company.'),
  ('d1000000-0000-4000-a000-000000000005', 'c1000000-0000-4000-a000-000000000001', 'Flipkart',  NULL, 'https://flipkart.com',  'E-commerce',       'Indian e-commerce, Walmart subsidiary.'),
  ('d1000000-0000-4000-a000-000000000006', 'c1000000-0000-4000-a000-000000000001', 'DRDO',      NULL, 'https://drdo.gov.in',   'Defence Research', 'Defence Research and Development Organisation.'),
  ('d1000000-0000-4000-a000-000000000007', 'c1000000-0000-4000-a000-000000000002', 'Qualcomm',  NULL, 'https://qualcomm.com',  'Semiconductors',   'American semiconductor and telecom equipment company.');


-- ── Company Employees ────────────────────────────────────────

INSERT INTO company_employees (company_id, roll_number, job_title, department, joined_date, is_verified, is_visible) VALUES
  ('d1000000-0000-4000-a000-000000000001', 'CS21B005', 'Software Engineer II',          'Search Infrastructure',  '2022-08-01', TRUE,  TRUE),
  ('d1000000-0000-4000-a000-000000000004', 'CS21B008', 'Product Manager',               'Checkout Experience',    '2022-07-15', TRUE,  TRUE),
  ('d1000000-0000-4000-a000-000000000002', 'EE22B010', 'Software Development Engineer', 'Azure Compute',          '2023-01-10', TRUE,  TRUE),
  ('d1000000-0000-4000-a000-000000000003', 'f20190001','SDE-1',                          'Alexa AI',               '2023-06-20', FALSE, TRUE),
  ('d1000000-0000-4000-a000-000000000005', 'ME24B003', 'Data Analyst Intern',            'Supply Chain Analytics', '2025-05-01', FALSE, TRUE);


-- ── Memories ─────────────────────────────────────────────────

INSERT INTO memories (section_id, uploaded_by, title, media_url, media_type, caption) VALUES
  ('a1000000-0000-4000-a000-000000000003', 'CS22B001', 'Hackathon Night Oct 2023', 'https://storage.iith.ac.in/memories/hack_oct2023.jpg',   'image', 'Our team pulling an all-nighter at the CSE lab. We came 2nd!'),
  ('a1000000-0000-4000-a000-000000000003', 'CS22B002', 'Graduation Rehearsal',     'https://storage.iith.ac.in/memories/grad_rehearsal.jpg', 'image', 'Practicing for the big day. Someone tripped on the stage.'),
  ('a1000000-0000-4000-a000-000000000003', 'CS23B001', 'End Sem Grind',            'https://storage.iith.ac.in/memories/endsem_library.jpg', 'image', 'Library at 2 AM. Some of us made it.'),
  ('a1000000-0000-4000-a000-000000000001', 'EE22B010', 'Section A Farewell',       'https://storage.iith.ac.in/memories/seca_farewell.jpg',  'image', 'Last day together before placements. Miss this group every day.');
