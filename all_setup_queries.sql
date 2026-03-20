-- ==========================================
-- CRITICAL FIX: INSERT INTO AUTH.USERS
-- ==========================================

INSERT INTO auth.users (id, email, aud, role, encrypted_password, created_at, updated_at) VALUES 
('11111111-1111-1111-1111-111111111111', 'alex@student.com', 'authenticated', 'authenticated', 'hashed_pwd_1', now(), now()),
('22222222-2222-2222-2222-222222222222', 'jordan@student.com', 'authenticated', 'authenticated', 'hashed_pwd_2', now(), now()),
('33333333-3333-3333-3333-333333333333', 'casey@student.com', 'authenticated', 'authenticated', 'hashed_pwd_3', now(), now()),
('44444444-4444-4444-4444-444444444444', 'morgan@student.com', 'authenticated', 'authenticated', 'hashed_pwd_4', now(), now()),
('55555555-5555-5555-5555-555555555555', 'mrs.jones@teacher.com', 'authenticated', 'authenticated', 'hashed_pwd_5', now(), now()),
('66666666-6666-6666-6666-666666666666', 'mr.davis@teacher.com', 'authenticated', 'authenticated', 'hashed_pwd_6', now(), now()),
('2bdb017b-3a56-4df0-9a08-c24de74b548b', 'ghost.teacher@school.com', 'authenticated', 'authenticated', 'hashed_pwd_ghost', now(), now()),
('77777777-7777-7777-7777-777777777777', 'parent1@home.com', 'authenticated', 'authenticated', 'hashed_pwd_7', now(), now()),
('88888888-8888-8888-8888-888888888888', 'parent2@home.com', 'authenticated', 'authenticated', 'hashed_pwd_8', now(), now()),
('99999999-9999-9999-9999-999999999999', 'admin@school.com', 'authenticated', 'authenticated', 'hashed_pwd_9', now(), now()),
('58e96145-a948-4eae-ad46-a8bb299e43b9', 'ghost.student@school.com', 'authenticated', 'authenticated', 'hashed_pwd_ghost_student', now(), now())
ON CONFLICT (id) DO NOTHING;


-- ==========================================
-- SCRIPT: 01-create-schema.sql
-- ==========================================

-- Style Learning Database Schema
-- Comprehensive adaptive learning platform

-- Users table (base user info for all roles)
CREATE TABLE IF NOT EXISTS users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email VARCHAR(255) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  first_name VARCHAR(100),
  last_name VARCHAR(100),
  role VARCHAR(50) NOT NULL CHECK (role IN ('student', 'teacher', 'parent', 'admin')),
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- Student Profiles
CREATE TABLE IF NOT EXISTS student_profiles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID UNIQUE NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  current_class VARCHAR(100),
  enrollment_date TIMESTAMP DEFAULT NOW(),
  overall_mastery_score DECIMAL(5, 2) DEFAULT 0,
  engagement_index DECIMAL(5, 2) DEFAULT 50,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- Teacher Profiles
CREATE TABLE IF NOT EXISTS teacher_profiles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID UNIQUE NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  department VARCHAR(100),
  subject_area VARCHAR(100),
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- Parent Profiles
CREATE TABLE IF NOT EXISTS parent_profiles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID UNIQUE NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- Parent-Student relationships
CREATE TABLE IF NOT EXISTS parent_student (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  parent_id UUID NOT NULL REFERENCES parent_profiles(id) ON DELETE CASCADE,
  student_id UUID NOT NULL REFERENCES student_profiles(id) ON DELETE CASCADE,
  created_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(parent_id, student_id)
);

-- Admin Profiles
CREATE TABLE IF NOT EXISTS admin_profiles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID UNIQUE NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  school_id VARCHAR(100),
  permissions VARCHAR(255)[],
  created_at TIMESTAMP DEFAULT NOW()
);

-- Teacher-Student relationships (class enrollment)
CREATE TABLE IF NOT EXISTS teacher_student (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  teacher_id UUID NOT NULL REFERENCES teacher_profiles(id) ON DELETE CASCADE,
  student_id UUID NOT NULL REFERENCES student_profiles(id) ON DELETE CASCADE,
  class_name VARCHAR(100),
  enrollment_date TIMESTAMP DEFAULT NOW(),
  UNIQUE(teacher_id, student_id, class_name)
);

-- Learning Concepts/Topics
CREATE TABLE IF NOT EXISTS learning_concepts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name VARCHAR(255) NOT NULL UNIQUE,
  description TEXT,
  category VARCHAR(100),
  created_at TIMESTAMP DEFAULT NOW()
);

-- Mastery Records (per student, per concept)
CREATE TABLE IF NOT EXISTS mastery_records (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  student_id UUID NOT NULL REFERENCES student_profiles(id) ON DELETE CASCADE,
  concept_id UUID NOT NULL REFERENCES learning_concepts(id) ON DELETE CASCADE,
  mastery_score DECIMAL(5, 2) DEFAULT 0,
  last_updated TIMESTAMP DEFAULT NOW(),
  assessment_count INT DEFAULT 0,
  created_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(student_id, concept_id)
);

-- VARK Learning Preference Profiles
CREATE TABLE IF NOT EXISTS vark_profiles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  student_id UUID UNIQUE NOT NULL REFERENCES student_profiles(id) ON DELETE CASCADE,
  visual_score DECIMAL(5, 2) DEFAULT 25,
  auditory_score DECIMAL(5, 2) DEFAULT 25,
  reading_score DECIMAL(5, 2) DEFAULT 25,
  kinesthetic_score DECIMAL(5, 2) DEFAULT 25,
  dominant_style VARCHAR(20),
  secondary_style VARCHAR(20),
  last_updated TIMESTAMP DEFAULT NOW(),
  created_at TIMESTAMP DEFAULT NOW()
);

-- Engagement Logs (track student activity)
CREATE TABLE IF NOT EXISTS engagement_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  student_id UUID NOT NULL REFERENCES student_profiles(id) ON DELETE CASCADE,
  activity_type VARCHAR(100),
  activity_description TEXT,
  timestamp TIMESTAMP DEFAULT NOW(),
  duration_minutes INT
);

-- Learning Content
CREATE TABLE IF NOT EXISTS learning_content (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title VARCHAR(255) NOT NULL,
  description TEXT,
  concept_id UUID NOT NULL REFERENCES learning_concepts(id),
  difficulty_level VARCHAR(50) CHECK (difficulty_level IN ('beginner', 'intermediate', 'advanced')),
  learning_mode VARCHAR(50) CHECK (learning_mode IN ('visual', 'auditory', 'reading', 'kinesthetic')),
  content_url VARCHAR(500),
  created_at TIMESTAMP DEFAULT NOW(),
  created_by UUID REFERENCES users(id)
);

-- Student Content Interactions
CREATE TABLE IF NOT EXISTS content_interactions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  student_id UUID NOT NULL REFERENCES student_profiles(id) ON DELETE CASCADE,
  content_id UUID NOT NULL REFERENCES learning_content(id),
  completed BOOLEAN DEFAULT FALSE,
  completion_date TIMESTAMP,
  time_spent_minutes INT,
  feedback_score DECIMAL(5, 2),
  viewed_at TIMESTAMP DEFAULT NOW()
);

-- AI Interaction Logs
CREATE TABLE IF NOT EXISTS ai_interaction_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  student_id UUID NOT NULL REFERENCES student_profiles(id) ON DELETE CASCADE,
  query TEXT NOT NULL,
  response TEXT,
  learning_style VARCHAR(20),
  context_topic VARCHAR(255),
  helpful_rating INT,
  created_at TIMESTAMP DEFAULT NOW()
);

-- Projects (Project-Based Learning)
CREATE TABLE IF NOT EXISTS projects (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title VARCHAR(255) NOT NULL,
  description TEXT,
  teacher_id UUID NOT NULL REFERENCES teacher_profiles(id),
  concept_id UUID REFERENCES learning_concepts(id),
  created_at TIMESTAMP DEFAULT NOW(),
  due_date TIMESTAMP,
  updated_at TIMESTAMP DEFAULT NOW()
);

-- Project Teams
CREATE TABLE IF NOT EXISTS project_teams (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  team_name VARCHAR(255),
  created_at TIMESTAMP DEFAULT NOW()
);

-- Project Team Members
CREATE TABLE IF NOT EXISTS project_team_members (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  team_id UUID NOT NULL REFERENCES project_teams(id) ON DELETE CASCADE,
  student_id UUID NOT NULL REFERENCES student_profiles(id),
  joined_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(team_id, student_id)
);

-- Project Milestones
CREATE TABLE IF NOT EXISTS project_milestones (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  milestone_name VARCHAR(255),
  due_date TIMESTAMP,
  created_at TIMESTAMP DEFAULT NOW()
);

-- Project Submissions
CREATE TABLE IF NOT EXISTS project_submissions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  team_id UUID NOT NULL REFERENCES project_teams(id),
  milestone_id UUID REFERENCES project_milestones(id),
  submission_url VARCHAR(500),
  submitted_at TIMESTAMP DEFAULT NOW(),
  feedback TEXT,
  score DECIMAL(5, 2)
);

-- Create indexes for common queries
CREATE INDEX IF NOT EXISTS idx_student_profiles_user_id ON student_profiles(user_id);
CREATE INDEX IF NOT EXISTS idx_mastery_records_student_id ON mastery_records(student_id);
CREATE INDEX IF NOT EXISTS idx_mastery_records_concept_id ON mastery_records(concept_id);
CREATE INDEX IF NOT EXISTS idx_vark_profiles_student_id ON vark_profiles(student_id);
CREATE INDEX IF NOT EXISTS idx_engagement_logs_student_id ON engagement_logs(student_id);
CREATE INDEX IF NOT EXISTS idx_content_interactions_student_id ON content_interactions(student_id);
CREATE INDEX IF NOT EXISTS idx_ai_interaction_logs_student_id ON ai_interaction_logs(student_id);
CREATE INDEX IF NOT EXISTS idx_projects_teacher_id ON projects(teacher_id);
CREATE INDEX IF NOT EXISTS idx_teacher_student_teacher_id ON teacher_student(teacher_id);
CREATE INDEX IF NOT EXISTS idx_teacher_student_student_id ON teacher_student(student_id);


-- ==========================================
-- SCRIPT: 02-seed-data.sql
-- ==========================================

-- Seed data for Style Learning
-- Mock data for demonstration

-- Clear existing data
TRUNCATE users CASCADE;

-- Insert Users
INSERT INTO users (id, email, password_hash, first_name, last_name, role) VALUES
-- Students
('11111111-1111-1111-1111-111111111111', 'alex@student.com', 'hashed_pwd_1', 'Alex', 'Johnson', 'student'),
('22222222-2222-2222-2222-222222222222', 'jordan@student.com', 'hashed_pwd_2', 'Jordan', 'Smith', 'student'),
('33333333-3333-3333-3333-333333333333', 'casey@student.com', 'hashed_pwd_3', 'Casey', 'Williams', 'student'),
('44444444-4444-4444-4444-444444444444', 'morgan@student.com', 'hashed_pwd_4', 'Morgan', 'Brown', 'student'),
-- Teachers
('55555555-5555-5555-5555-555555555555', 'mrs.jones@teacher.com', 'hashed_pwd_5', 'Margaret', 'Jones', 'teacher'),
('66666666-6666-6666-6666-666666666666', 'mr.davis@teacher.com', 'hashed_pwd_6', 'David', 'Davis', 'teacher'),
('2bdb017b-3a56-4df0-9a08-c24de74b548b', 'ghost.teacher@school.com', 'hashed_pwd_ghost', 'Ghost', 'Teacher', 'teacher'),
-- Parents
('77777777-7777-7777-7777-777777777777', 'parent1@home.com', 'hashed_pwd_7', 'Patricia', 'Johnson', 'parent'),
('88888888-8888-8888-8888-888888888888', 'parent2@home.com', 'hashed_pwd_8', 'Paul', 'Smith', 'parent'),
-- Admin
('99999999-9999-9999-9999-999999999999', 'admin@school.com', 'hashed_pwd_9', 'Admin', 'User', 'admin');

-- Insert Student Profiles
INSERT INTO student_profiles (id, user_id, current_class, overall_mastery_score, engagement_index) VALUES
('a1111111-1111-1111-1111-111111111111', '11111111-1111-1111-1111-111111111111', 'Math 101', 75.5, 82),
('a2222222-2222-2222-2222-222222222222', '22222222-2222-2222-2222-222222222222', 'Math 101', 62.3, 65),
('a3333333-3333-3333-3333-333333333333', '33333333-3333-3333-3333-333333333333', 'Physics 201', 88.7, 78),
('a4444444-4444-4444-4444-444444444444', '44444444-4444-4444-4444-444444444444', 'Physics 201', 71.2, 55);

-- Insert Teacher Profiles
INSERT INTO teacher_profiles (id, user_id, department, subject_area) VALUES
('b5555555-5555-5555-5555-555555555555', '55555555-5555-5555-5555-555555555555', 'Mathematics', 'Algebra & Calculus'),
('b6666666-6666-6666-6666-666666666666', '66666666-6666-6666-6666-666666666666', 'Physics', 'Mechanics & Thermodynamics');

-- Insert Parent Profiles
INSERT INTO parent_profiles (id, user_id) VALUES
('c7777777-7777-7777-7777-777777777777', '77777777-7777-7777-7777-777777777777'),
('c8888888-8888-8888-8888-888888888888', '88888888-8888-8888-8888-888888888888');

-- Insert Parent-Student relationships
INSERT INTO parent_student (parent_id, student_id) VALUES
('c7777777-7777-7777-7777-777777777777', 'a1111111-1111-1111-1111-111111111111'),
('c7777777-7777-7777-7777-777777777777', 'a2222222-2222-2222-2222-222222222222'),
('c8888888-8888-8888-8888-888888888888', 'a3333333-3333-3333-3333-333333333333');

-- Insert Admin Profiles
INSERT INTO admin_profiles (id, user_id, school_id, permissions) VALUES
('d9999999-9999-9999-9999-999999999999', '99999999-9999-9999-9999-999999999999', 'SCHOOL001', '{"view_all", "manage_users", "manage_content"}');

-- Insert Teacher-Student relationships
INSERT INTO teacher_student (teacher_id, student_id, class_name) VALUES
('b5555555-5555-5555-5555-555555555555', 'a1111111-1111-1111-1111-111111111111', 'Math 101'),
('b5555555-5555-5555-5555-555555555555', 'a2222222-2222-2222-2222-222222222222', 'Math 101'),
('b6666666-6666-6666-6666-666666666666', 'a3333333-3333-3333-3333-333333333333', 'Physics 201'),
('b6666666-6666-6666-6666-666666666666', 'a4444444-4444-4444-4444-444444444444', 'Physics 201');

-- Insert Learning Concepts
INSERT INTO learning_concepts (id, name, description, category) VALUES
('e1111111-1111-1111-1111-111111111111', 'Linear Equations', 'Understanding and solving linear equations', 'Mathematics'),
('e2222222-2222-2222-2222-222222222222', 'Quadratic Functions', 'Analyzing parabolas and quadratic expressions', 'Mathematics'),
('e3333333-3333-3333-3333-333333333333', 'Kinematics', 'Motion, velocity, and acceleration', 'Physics'),
('e4444444-4444-4444-4444-444444444444', 'Newton Laws', 'Forces and Newton''s laws of motion', 'Physics'),
('e5555555-5555-5555-5555-555555555555', 'Thermodynamics', 'Heat, temperature, and energy transfer', 'Physics');

-- Insert Mastery Records
INSERT INTO mastery_records (student_id, concept_id, mastery_score, assessment_count) VALUES
('a1111111-1111-1111-1111-111111111111', 'e1111111-1111-1111-1111-111111111111', 85, 5),
('a1111111-1111-1111-1111-111111111111', 'e2222222-2222-2222-2222-222222222222', 72, 3),
('a2222222-2222-2222-2222-222222222222', 'e1111111-1111-1111-1111-111111111111', 58, 4),
('a2222222-2222-2222-2222-222222222222', 'e2222222-2222-2222-2222-222222222222', 45, 2),
('a3333333-3333-3333-3333-333333333333', 'e3333333-3333-3333-3333-333333333333', 92, 6),
('a3333333-3333-3333-3333-333333333333', 'e4444444-4444-4444-4444-444444444444', 88, 5),
('a3333333-3333-3333-3333-333333333333', 'e5555555-5555-5555-5555-555555555555', 82, 4),
('a4444444-4444-4444-4444-444444444444', 'e3333333-3333-3333-3333-333333333333', 75, 3),
('a4444444-4444-4444-4444-444444444444', 'e4444444-4444-4444-4444-444444444444', 68, 3);

-- Insert VARK Profiles
INSERT INTO vark_profiles (student_id, visual_score, auditory_score, reading_score, kinesthetic_score, dominant_style, secondary_style) VALUES
('a1111111-1111-1111-1111-111111111111', 35, 20, 30, 15, 'visual', 'reading'),
('a2222222-2222-2222-2222-222222222222', 15, 40, 25, 20, 'auditory', 'reading'),
('a3333333-3333-3333-3333-333333333333', 25, 30, 20, 25, 'auditory', 'kinesthetic'),
('a4444444-4444-4444-4444-444444444444', 20, 25, 15, 40, 'kinesthetic', 'auditory');

-- Insert Learning Content
INSERT INTO learning_content (id, title, description, concept_id, difficulty_level, learning_mode, content_url) VALUES
('f1111111-1111-1111-1111-111111111111', 'Linear Equations Explained', 'Visual guide to solving linear equations', 'e1111111-1111-1111-1111-111111111111', 'beginner', 'visual', 'https://example.com/linear-visual'),
('f2222222-2222-2222-2222-222222222222', 'Linear Equations Podcast', 'Audio explanation of linear equations', 'e1111111-1111-1111-1111-111111111111', 'beginner', 'auditory', 'https://example.com/linear-audio'),
('f3333333-3333-3333-3333-333333333333', 'Step-by-Step Linear Solutions', 'Kinesthetic practice with linear equations', 'e1111111-1111-1111-1111-111111111111', 'intermediate', 'kinesthetic', 'https://example.com/linear-practice'),
('f4444444-4444-4444-4444-444444444444', 'Quadratic Deep Dive', 'Advanced visual analysis of quadratics', 'e2222222-2222-2222-2222-222222222222', 'advanced', 'visual', 'https://example.com/quadratic-visual'),
('f5555555-5555-5555-5555-555555555555', 'Kinematics in Motion', 'Video simulation of kinematic principles', 'e3333333-3333-3333-3333-333333333333', 'intermediate', 'visual', 'https://example.com/kinematics-video'),
('f6666666-6666-6666-6666-666666666666', 'Newton Laws Explained', 'Text-based comprehensive guide', 'e4444444-4444-4444-4444-444444444444', 'intermediate', 'reading', 'https://example.com/newton-text');

-- Insert Engagement Logs
INSERT INTO engagement_logs (student_id, activity_type, activity_description, duration_minutes) VALUES
('a1111111-1111-1111-1111-111111111111', 'content_view', 'Watched Linear Equations video', 25),
('a1111111-1111-1111-1111-111111111111', 'assessment', 'Completed quiz on linear equations', 15),
('a1111111-1111-1111-1111-111111111111', 'ai_chat', 'Asked AI about quadratic problems', 10),
('a2222222-2222-2222-2222-222222222222', 'content_view', 'Listened to Linear Equations podcast', 30),
('a2222222-2222-2222-2222-222222222222', 'content_view', 'Started kinesthetic linear practice', 20),
('a3333333-3333-3333-3333-333333333333', 'content_view', 'Viewed kinematics simulation', 35),
('a3333333-3333-3333-3333-333333333333', 'assessment', 'Completed physics test', 45),
('a3333333-3333-3333-3333-333333333333', 'ai_chat', 'Asked AI about Newton Laws', 8),
('a4444444-4444-4444-4444-444444444444', 'content_view', 'Watched kinematics video', 20);

-- Insert Content Interactions
INSERT INTO content_interactions (student_id, content_id, completed, time_spent_minutes, feedback_score) VALUES
('a1111111-1111-1111-1111-111111111111', 'f1111111-1111-1111-1111-111111111111', TRUE, 25, 4.5),
('a1111111-1111-1111-1111-111111111111', 'f3333333-3333-3333-3333-333333333333', TRUE, 30, 4.0),
('a2222222-2222-2222-2222-222222222222', 'f2222222-2222-2222-2222-222222222222', TRUE, 30, 3.8),
('a2222222-2222-2222-2222-222222222222', 'f3333333-3333-3333-3333-333333333333', FALSE, 15, 3.2),
('a3333333-3333-3333-3333-333333333333', 'f5555555-5555-5555-5555-555555555555', TRUE, 35, 4.7),
('a3333333-3333-3333-3333-333333333333', 'f6666666-6666-6666-6666-666666666666', TRUE, 28, 4.6),
('a4444444-4444-4444-4444-444444444444', 'f5555555-5555-5555-5555-555555555555', FALSE, 20, 3.5);

-- Insert AI Interaction Logs
INSERT INTO ai_interaction_logs (student_id, query, response, learning_style, context_topic, helpful_rating) VALUES
('a1111111-1111-1111-1111-111111111111', 'How do I solve 2x + 5 = 13?', 'Let me show you a visual step-by-step diagram: 1) Start with 2x + 5 = 13 2) Subtract 5: 2x = 8 3) Divide by 2: x = 4', 'visual', 'Linear Equations', 5),
('a1111111-1111-1111-1111-111111111111', 'What is a parabola?', 'A parabola is a U-shaped curve. Here''s a visual representation...', 'visual', 'Quadratic Functions', 4),
('a3333333-3333-3333-3333-333333333333', 'Explain Newton''s first law', 'Newton''s first law states that an object in motion stays in motion unless acted upon by an external force. Imagine a ball rolling on a frictionless surface...', 'kinesthetic', 'Newton Laws', 5),
('a4444444-4444-4444-4444-444444444444', 'Help me understand velocity', 'Velocity is the rate of change of position. Think of it as: velocity = distance / time. Let''s work through a practical example...', 'kinesthetic', 'Kinematics', 4);

-- Insert Projects
INSERT INTO projects (id, title, description, teacher_id, concept_id, due_date) VALUES
('aa111111-1111-1111-1111-111111111111', 'Real-World Linear Equations', 'Apply linear equations to real-world scenarios', 'b5555555-5555-5555-5555-555555555555', 'e1111111-1111-1111-1111-111111111111', NOW() + INTERVAL '30 days'),
('aa222222-2222-2222-2222-222222222222', 'Ramp Experiment', 'Hands-on kinematics with physical ramps', 'b6666666-6666-6666-6666-666666666666', 'e3333333-3333-3333-3333-333333333333', NOW() + INTERVAL '25 days');

-- Insert Project Teams
INSERT INTO project_teams (id, project_id, team_name) VALUES
('ab111111-1111-1111-1111-111111111111', 'aa111111-1111-1111-1111-111111111111', 'Team Alpha'),
('ab222222-2222-2222-2222-222222222222', 'aa111111-1111-1111-1111-111111111111', 'Team Beta'),
('ab333333-3333-3333-3333-333333333333', 'aa222222-2222-2222-2222-222222222222', 'Physics Team');

-- Insert Project Team Members
INSERT INTO project_team_members (team_id, student_id) VALUES
('ab111111-1111-1111-1111-111111111111', 'a1111111-1111-1111-1111-111111111111'),
('ab111111-1111-1111-1111-111111111111', 'a2222222-2222-2222-2222-222222222222'),
('ab222222-2222-2222-2222-222222222222', 'a3333333-3333-3333-3333-333333333333'),
('ab333333-3333-3333-3333-333333333333', 'a3333333-3333-3333-3333-333333333333'),
('ab333333-3333-3333-3333-333333333333', 'a4444444-4444-4444-4444-444444444444');

-- Insert Project Milestones
INSERT INTO project_milestones (id, project_id, milestone_name, due_date) VALUES
('ac111111-1111-1111-1111-111111111111', 'aa111111-1111-1111-1111-111111111111', 'Research & Planning', NOW() + INTERVAL '10 days'),
('ac222222-2222-2222-2222-222222222222', 'aa111111-1111-1111-1111-111111111111', 'Draft Report', NOW() + INTERVAL '20 days'),
('ac333333-3333-3333-3333-333333333333', 'aa222222-2222-2222-2222-222222222222', 'Setup Experiment', NOW() + INTERVAL '8 days'),
('ac444444-4444-4444-4444-444444444444', 'aa222222-2222-2222-2222-222222222222', 'Data Collection', NOW() + INTERVAL '18 days');

-- Insert Project Submissions
INSERT INTO project_submissions (team_id, milestone_id, submission_url, feedback, score) VALUES
('ab111111-1111-1111-1111-111111111111', 'ac111111-1111-1111-1111-111111111111', 'https://example.com/team-alpha-research', 'Great research focus', 9.0),
('ab333333-3333-3333-3333-333333333333', 'ac333333-3333-3333-3333-333333333333', 'https://example.com/physics-setup', 'Well organized experiment', 9.5);


-- ==========================================
-- SCRIPT: 03-additional-tables.sql
-- ==========================================

-- Style Learning Additional Tables
-- Tables needed for the app to work with Supabase
-- Run this in Supabase SQL Editor

-- =============================================================================
-- STEP 1: CREATE ALL TABLES FIRST
-- =============================================================================

-- PROFILES TABLE (linked to Supabase Auth)
CREATE TABLE IF NOT EXISTS profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email VARCHAR(255),
  full_name VARCHAR(255),
  role VARCHAR(50) CHECK (role IN ('student', 'teacher', 'parent', 'admin')),
  overall_mastery DECIMAL(5, 2) DEFAULT 0,
  engagement_index DECIMAL(5, 2) DEFAULT 50,
  department VARCHAR(100),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- CLASSES TABLE
CREATE TABLE IF NOT EXISTS classes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  class_code VARCHAR(10) UNIQUE NOT NULL,
  class_name VARCHAR(255) NOT NULL,
  subject VARCHAR(100),
  grade VARCHAR(50),
  teacher_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  description TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- CLASS STUDENTS TABLE (enrollment)
CREATE TABLE IF NOT EXISTS class_students (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  class_id UUID REFERENCES classes(id) ON DELETE CASCADE,
  class_code VARCHAR(10) NOT NULL,
  student_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  name VARCHAR(255),
  email VARCHAR(255),
  roll_number VARCHAR(50),
  dominant_styles VARCHAR(50)[],
  mastery_average DECIMAL(5, 2) DEFAULT 0,
  engagement_level DECIMAL(5, 2) DEFAULT 50,
  last_active TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(class_code, student_id)
);

-- LESSONS TABLE
CREATE TABLE IF NOT EXISTS lessons (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title VARCHAR(255) NOT NULL,
  description TEXT,
  class_id UUID REFERENCES classes(id) ON DELETE SET NULL,
  class_code VARCHAR(10),
  teacher_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  subject VARCHAR(100),
  grade VARCHAR(50),
  difficulty VARCHAR(50) DEFAULT 'beginner',
  estimated_time INTEGER DEFAULT 30,
  learning_objectives TEXT[],
  published BOOLEAN DEFAULT FALSE,
  blocks JSONB DEFAULT '[]'::jsonb,
  checkpoints JSONB DEFAULT '[]'::jsonb,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- LESSON PROGRESS TABLE
CREATE TABLE IF NOT EXISTS lesson_progress (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  lesson_id UUID REFERENCES lessons(id) ON DELETE CASCADE,
  student_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  current_block_index INTEGER DEFAULT 0,
  completed_blocks INTEGER[] DEFAULT '{}',
  checkpoint_scores JSONB DEFAULT '{}'::jsonb,
  overall_score DECIMAL(5, 2) DEFAULT 0,
  time_spent INTEGER DEFAULT 0,
  started_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  last_accessed_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  completed_at TIMESTAMP WITH TIME ZONE,
  UNIQUE(lesson_id, student_id)
);

-- =============================================================================
-- STEP 2: ENABLE ROW LEVEL SECURITY
-- =============================================================================
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE classes ENABLE ROW LEVEL SECURITY;
ALTER TABLE class_students ENABLE ROW LEVEL SECURITY;
ALTER TABLE lessons ENABLE ROW LEVEL SECURITY;
ALTER TABLE lesson_progress ENABLE ROW LEVEL SECURITY;

-- =============================================================================
-- STEP 3: CREATE RLS POLICIES
-- =============================================================================

-- Profiles Policies
DROP POLICY IF EXISTS "Users can view own profile" ON profiles;
CREATE POLICY "Users can view own profile" ON profiles
  FOR SELECT USING (auth.uid() = id);

DROP POLICY IF EXISTS "Users can update own profile" ON profiles;
CREATE POLICY "Users can update own profile" ON profiles
  FOR UPDATE USING (auth.uid() = id);

DROP POLICY IF EXISTS "Users can insert own profile" ON profiles;
CREATE POLICY "Users can insert own profile" ON profiles
  FOR INSERT WITH CHECK (auth.uid() = id);

-- Classes Policies
DROP POLICY IF EXISTS "Teachers can manage their classes" ON classes;
CREATE POLICY "Teachers can manage their classes" ON classes
  FOR ALL USING (auth.uid() = teacher_id);

DROP POLICY IF EXISTS "Students can view classes" ON classes;
CREATE POLICY "Students can view classes" ON classes
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM class_students 
      WHERE class_students.class_code = classes.class_code 
      AND class_students.student_id = auth.uid()
    )
  );

-- Class Students Policies
DROP POLICY IF EXISTS "Teachers can view their class students" ON class_students;
CREATE POLICY "Teachers can view their class students" ON class_students
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM classes 
      WHERE classes.class_code = class_students.class_code 
      AND classes.teacher_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "Students can view their own enrollment" ON class_students;
CREATE POLICY "Students can view their own enrollment" ON class_students
  FOR SELECT USING (auth.uid() = student_id);

DROP POLICY IF EXISTS "Students can manage their enrollment" ON class_students;
CREATE POLICY "Students can manage their enrollment" ON class_students
  FOR INSERT WITH CHECK (auth.uid() = student_id);

DROP POLICY IF EXISTS "Students can update their enrollment" ON class_students;
CREATE POLICY "Students can update their enrollment" ON class_students
  FOR UPDATE USING (auth.uid() = student_id);

DROP POLICY IF EXISTS "Students can delete their enrollment" ON class_students;
CREATE POLICY "Students can delete their enrollment" ON class_students
  FOR DELETE USING (auth.uid() = student_id);

-- Lessons Policies
DROP POLICY IF EXISTS "Teachers can manage their lessons" ON lessons;
CREATE POLICY "Teachers can manage their lessons" ON lessons
  FOR ALL USING (auth.uid() = teacher_id);

DROP POLICY IF EXISTS "Students can view published lessons" ON lessons;
CREATE POLICY "Students can view published lessons" ON lessons
  FOR SELECT USING (published = true);

-- Lesson Progress Policies
DROP POLICY IF EXISTS "Students can manage their progress" ON lesson_progress;
CREATE POLICY "Students can manage their progress" ON lesson_progress
  FOR ALL USING (auth.uid() = student_id);

DROP POLICY IF EXISTS "Teachers can view student progress" ON lesson_progress;
CREATE POLICY "Teachers can view student progress" ON lesson_progress
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM lessons 
      WHERE lessons.id = lesson_progress.lesson_id 
      AND lessons.teacher_id = auth.uid()
    )
  );

-- =============================================================================
-- STEP 4: CREATE INDEXES
-- =============================================================================
CREATE INDEX IF NOT EXISTS idx_profiles_email ON profiles(email);
CREATE INDEX IF NOT EXISTS idx_classes_teacher_id ON classes(teacher_id);
CREATE INDEX IF NOT EXISTS idx_classes_class_code ON classes(class_code);
CREATE INDEX IF NOT EXISTS idx_class_students_class_code ON class_students(class_code);
CREATE INDEX IF NOT EXISTS idx_class_students_student_id ON class_students(student_id);
CREATE INDEX IF NOT EXISTS idx_lessons_teacher_id ON lessons(teacher_id);
CREATE INDEX IF NOT EXISTS idx_lessons_class_id ON lessons(class_id);
CREATE INDEX IF NOT EXISTS idx_lessons_published ON lessons(published);
CREATE INDEX IF NOT EXISTS idx_lesson_progress_student_id ON lesson_progress(student_id);
CREATE INDEX IF NOT EXISTS idx_lesson_progress_lesson_id ON lesson_progress(lesson_id);

-- =============================================================================
-- STEP 5: CREATE PROJECT TABLES
-- =============================================================================

-- PROJECTS TABLE (Project-Based Learning)
-- First create the table if it doesn't exist (with minimal columns)
CREATE TABLE IF NOT EXISTS projects (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title VARCHAR(255) NOT NULL,
  description TEXT,
  teacher_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  concept_id VARCHAR(255),
  due_date TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add missing columns if they don't exist
DO $$ 
BEGIN
  -- Add class_id column
  IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                 WHERE table_name='projects' AND column_name='class_id') THEN
    ALTER TABLE projects ADD COLUMN class_id UUID REFERENCES classes(id) ON DELETE SET NULL;
  END IF;

  -- Add difficulty column
  IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                 WHERE table_name='projects' AND column_name='difficulty') THEN
    ALTER TABLE projects ADD COLUMN difficulty VARCHAR(50) CHECK (difficulty IN ('Easy', 'Medium', 'Hard'));
  END IF;

  -- Add learning_styles column
  IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                 WHERE table_name='projects' AND column_name='learning_styles') THEN
    ALTER TABLE projects ADD COLUMN learning_styles TEXT[];
  END IF;
END $$;

-- PROJECT TEAMS TABLE
CREATE TABLE IF NOT EXISTS project_teams (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  team_name VARCHAR(255),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- PROJECT TEAM MEMBERS TABLE
CREATE TABLE IF NOT EXISTS project_team_members (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  team_id UUID NOT NULL REFERENCES project_teams(id) ON DELETE CASCADE,
  student_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  joined_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(team_id, student_id)
);

-- PROJECT MILESTONES TABLE
CREATE TABLE IF NOT EXISTS project_milestones (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  milestone_name VARCHAR(255),
  due_date TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- PROJECT SUBMISSIONS TABLE
CREATE TABLE IF NOT EXISTS project_submissions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  team_id UUID NOT NULL REFERENCES project_teams(id) ON DELETE CASCADE,
  milestone_id UUID REFERENCES project_milestones(id) ON DELETE SET NULL,
  submission_url VARCHAR(500),
  submitted_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  feedback TEXT,
  score DECIMAL(5, 2)
);

-- Enable RLS on project tables
ALTER TABLE projects ENABLE ROW LEVEL SECURITY;
ALTER TABLE project_teams ENABLE ROW LEVEL SECURITY;
ALTER TABLE project_team_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE project_milestones ENABLE ROW LEVEL SECURITY;
ALTER TABLE project_submissions ENABLE ROW LEVEL SECURITY;

-- Projects Policies
DROP POLICY IF EXISTS "Teachers can manage their projects" ON projects;
CREATE POLICY "Teachers can manage their projects" ON projects
  FOR ALL USING (auth.uid() = teacher_id);

DROP POLICY IF EXISTS "Students can view projects for their classes" ON projects;
CREATE POLICY "Students can view projects for their classes" ON projects
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM class_students 
      WHERE class_students.class_id = projects.class_id 
      AND class_students.student_id = auth.uid()
    )
    OR class_id IS NULL
  );

-- Project Teams Policies
DROP POLICY IF EXISTS "Teachers can manage project teams" ON project_teams;
CREATE POLICY "Teachers can manage project teams" ON project_teams
  FOR ALL USING (
    EXISTS (
      SELECT 1 FROM projects 
      WHERE projects.id = project_teams.project_id 
      AND projects.teacher_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "Students can view their teams" ON project_teams;
CREATE POLICY "Students can view their teams" ON project_teams
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM project_team_members 
      WHERE project_team_members.team_id = project_teams.id 
      AND project_team_members.student_id = auth.uid()
    )
  );

-- Project Team Members Policies
DROP POLICY IF EXISTS "Teachers can manage team members" ON project_team_members;
CREATE POLICY "Teachers can manage team members" ON project_team_members
  FOR ALL USING (
    EXISTS (
      SELECT 1 FROM project_teams 
      JOIN projects ON projects.id = project_teams.project_id
      WHERE project_teams.id = project_team_members.team_id 
      AND projects.teacher_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "Students can view team members" ON project_team_members;
CREATE POLICY "Students can view team members" ON project_team_members
  FOR SELECT USING (auth.uid() = student_id);

-- Project Milestones Policies
DROP POLICY IF EXISTS "Teachers can manage milestones" ON project_milestones;
CREATE POLICY "Teachers can manage milestones" ON project_milestones
  FOR ALL USING (
    EXISTS (
      SELECT 1 FROM projects 
      WHERE projects.id = project_milestones.project_id 
      AND projects.teacher_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "Students can view milestones" ON project_milestones;
CREATE POLICY "Students can view milestones" ON project_milestones
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM projects 
      JOIN class_students ON class_students.class_id = projects.class_id
      WHERE projects.id = project_milestones.project_id 
      AND class_students.student_id = auth.uid()
    )
  );

-- Project Submissions Policies
DROP POLICY IF EXISTS "Teachers can view submissions" ON project_submissions;
CREATE POLICY "Teachers can view submissions" ON project_submissions
  FOR ALL USING (
    EXISTS (
      SELECT 1 FROM project_teams 
      JOIN projects ON projects.id = project_teams.project_id
      WHERE project_teams.id = project_submissions.team_id 
      AND projects.teacher_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "Students can manage their submissions" ON project_submissions;
CREATE POLICY "Students can manage their submissions" ON project_submissions
  FOR ALL USING (
    EXISTS (
      SELECT 1 FROM project_team_members 
      WHERE project_team_members.team_id = project_submissions.team_id 
      AND project_team_members.student_id = auth.uid()
    )
  );

-- Create indexes for project tables
CREATE INDEX IF NOT EXISTS idx_projects_teacher_id ON projects(teacher_id);
CREATE INDEX IF NOT EXISTS idx_projects_class_id ON projects(class_id);
CREATE INDEX IF NOT EXISTS idx_project_teams_project_id ON project_teams(project_id);
CREATE INDEX IF NOT EXISTS idx_project_team_members_team_id ON project_team_members(team_id);
CREATE INDEX IF NOT EXISTS idx_project_team_members_student_id ON project_team_members(student_id);
CREATE INDEX IF NOT EXISTS idx_project_milestones_project_id ON project_milestones(project_id);
CREATE INDEX IF NOT EXISTS idx_project_submissions_team_id ON project_submissions(team_id);

-- =============================================================================
-- STEP 6: CREATE TRIGGER FOR AUTO-PROFILE CREATION
-- =============================================================================
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, email, full_name, role)
  VALUES (
    NEW.id,
    NEW.email,
    COALESCE(NEW.raw_user_meta_data->>'firstName', '') || ' ' || COALESCE(NEW.raw_user_meta_data->>'lastName', ''),
    COALESCE(NEW.raw_user_meta_data->>'role', 'student')
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();


-- ==========================================
-- SCRIPT: 04-fix-student-projects-rls.sql
-- ==========================================

-- Fix RLS policies for students to view their enrollments and projects
-- Run this in Supabase SQL Editor

-- Update Class Students Policies to allow students to read their enrollments
DROP POLICY IF EXISTS "Students can manage their enrollment" ON class_students;
DROP POLICY IF EXISTS "Students can view their own enrollment" ON class_students;
DROP POLICY IF EXISTS "Students can update their enrollment" ON class_students;
DROP POLICY IF EXISTS "Students can delete their enrollment" ON class_students;

-- Allow students to SELECT their own enrollments
CREATE POLICY "Students can view their own enrollment" ON class_students
  FOR SELECT USING (auth.uid() = student_id);

-- Allow students to INSERT their own enrollments
CREATE POLICY "Students can insert their enrollment" ON class_students
  FOR INSERT WITH CHECK (auth.uid() = student_id);

-- Allow students to UPDATE their own enrollments
CREATE POLICY "Students can update their enrollment" ON class_students
  FOR UPDATE USING (auth.uid() = student_id);

-- Allow students to DELETE their own enrollments
CREATE POLICY "Students can delete their enrollment" ON class_students
  FOR DELETE USING (auth.uid() = student_id);

-- Update Projects Policy to ensure students can view projects from their classes
DROP POLICY IF EXISTS "Students can view projects for their classes" ON projects;
CREATE POLICY "Students can view projects for their classes" ON projects
  FOR SELECT USING (
    class_id IS NULL OR EXISTS (
      SELECT 1 FROM class_students 
      WHERE class_students.class_id = projects.class_id 
      AND class_students.student_id = auth.uid()
    )
  );

-- Verify the policies
SELECT schemaname, tablename, policyname, permissive, roles, cmd, qual, with_check
FROM pg_policies
WHERE tablename IN ('class_students', 'projects')
ORDER BY tablename, policyname;


-- ==========================================
-- SCRIPT: 05-fix-infinite-recursion.sql
-- ==========================================

-- Fix infinite recursion in RLS policies
-- Run this in Supabase SQL Editor

-- First, drop ALL existing policies on class_students and projects
DO $$ 
DECLARE
    r RECORD;
BEGIN
    -- Drop all policies on class_students
    FOR r IN (SELECT policyname FROM pg_policies WHERE tablename = 'class_students') LOOP
        EXECUTE 'DROP POLICY IF EXISTS "' || r.policyname || '" ON class_students';
    END LOOP;
    
    -- Drop all policies on projects
    FOR r IN (SELECT policyname FROM pg_policies WHERE tablename = 'projects') LOOP
        EXECUTE 'DROP POLICY IF EXISTS "' || r.policyname || '" ON projects';
    END LOOP;
END $$;

-- Create simple, non-recursive policies for class_students
CREATE POLICY "Students can read their enrollments" ON class_students
  FOR SELECT 
  USING (student_id = auth.uid());

CREATE POLICY "Students can insert their enrollments" ON class_students
  FOR INSERT 
  WITH CHECK (student_id = auth.uid());

CREATE POLICY "Students can update their enrollments" ON class_students
  FOR UPDATE 
  USING (student_id = auth.uid());

CREATE POLICY "Students can delete their enrollments" ON class_students
  FOR DELETE 
  USING (student_id = auth.uid());

CREATE POLICY "Teachers can view class students" ON class_students
  FOR SELECT 
  USING (
    EXISTS (
      SELECT 1 FROM classes 
      WHERE classes.class_code = class_students.class_code 
      AND classes.teacher_id = auth.uid()
    )
  );

-- Create simple policies for projects
CREATE POLICY "Teachers can manage projects" ON projects
  FOR ALL 
  USING (teacher_id = auth.uid());

CREATE POLICY "Students can view class projects" ON projects
  FOR SELECT 
  USING (
    -- Allow if no class assigned OR if student is in that class
    class_id IS NULL 
    OR 
    class_id IN (
      SELECT class_id 
      FROM class_students 
      WHERE student_id = auth.uid()
    )
  );

-- Verify policies were created
SELECT 
  tablename, 
  policyname, 
  cmd,
  CASE 
    WHEN qual IS NOT NULL THEN 'Has USING clause'
    ELSE 'No USING clause'
  END as using_clause,
  CASE 
    WHEN with_check IS NOT NULL THEN 'Has WITH CHECK clause'
    ELSE 'No WITH CHECK clause'
  END as with_check_clause
FROM pg_policies
WHERE tablename IN ('class_students', 'projects')
ORDER BY tablename, policyname;


-- ==========================================
-- SCRIPT: 06-disable-rls.sql
-- ==========================================

-- Disable RLS on all project-related tables to avoid infinite recursion issues
-- This can be re-enabled later with proper policies

-- Disable RLS on class_students table
ALTER TABLE class_students DISABLE ROW LEVEL SECURITY;

-- Disable RLS on projects table
ALTER TABLE projects DISABLE ROW LEVEL SECURITY;

-- Disable RLS on project_teams table
ALTER TABLE project_teams DISABLE ROW LEVEL SECURITY;

-- Disable RLS on project_team_members table
ALTER TABLE project_team_members DISABLE ROW LEVEL SECURITY;

-- Disable RLS on project_milestones table
ALTER TABLE project_milestones DISABLE ROW LEVEL SECURITY;

-- Disable RLS on project_submissions table
ALTER TABLE project_submissions DISABLE ROW LEVEL SECURITY;

-- Also disable RLS on classes table for consistency
ALTER TABLE classes DISABLE ROW LEVEL SECURITY;

-- Verify that RLS is disabled
SELECT 
    schemaname,
    tablename,
    rowsecurity
FROM pg_tables
WHERE schemaname = 'public'
AND tablename IN (
    'class_students',
    'projects',
    'project_teams',
    'project_team_members',
    'project_milestones',
    'project_submissions',
    'classes'
)
ORDER BY tablename;


-- ==========================================
-- SCRIPT: 07-check-enrollment-data.sql
-- ==========================================

-- Check if the student is actually enrolled in any classes
-- Student ID: 58e96145-a948-4eae-ad46-a8bb299e43b9

-- 1. First, check the structure of classes table
SELECT column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_name = 'classes'
ORDER BY ordinal_position;

-- 2. Check all classes available (to see column names)
SELECT * FROM classes LIMIT 5;

-- 3. Check class_students table for this student
SELECT * FROM class_students
WHERE student_id = '58e96145-a948-4eae-ad46-a8bb299e43b9';

-- 4. Check all class_students records (to see if table has data)
SELECT * FROM class_students LIMIT 10;

-- 5. Check if there are any projects
SELECT * FROM projects LIMIT 10;

-- 6. Check the structure of class_students table
SELECT column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_name = 'class_students'
ORDER BY ordinal_position;


-- ==========================================
-- SCRIPT: 08-debug-class-project-data.sql
-- ==========================================

-- Debug script to check class data and student enrollment
-- Student ID: 58e96145-a948-4eae-ad46-a8bb299e43b9

-- 1. Check all classes and their IDs/codes
SELECT id, class_code, class_name, teacher_id, created_at 
FROM classes 
ORDER BY created_at DESC 
LIMIT 20;

-- 2. Check student enrollment in class_students
SELECT * 
FROM class_students 
WHERE student_id = '58e96145-a948-4eae-ad46-a8bb299e43b9';

-- 3. Check all projects and which class they're assigned to
SELECT id, title, class_id, teacher_id, created_at 
FROM projects 
ORDER BY created_at DESC 
LIMIT 20;

-- 4. Find class by code VU5YQQ
SELECT id, class_code, class_name, teacher_id 
FROM classes 
WHERE class_code ILIKE '%VU5YQQ%' OR class_name ILIKE '%VU5YQQ%';

-- 5. Alternative: Find any class with similar code pattern
SELECT id, class_code, class_name, teacher_id 
FROM classes 
WHERE class_code IS NOT NULL
LIMIT 50;


-- ==========================================
-- SCRIPT: 09-fix-project-class-assignment.sql
-- ==========================================

-- Fix project class assignment issue
-- Projects are showing class_id = NULL

-- 1. First, let's see what classes exist (RUN THIS FIRST!)
SELECT id, class_code, class_name, teacher_id 
FROM classes
ORDER BY created_at DESC;

-- 2. Check the projects - which ones have NULL class_id?
SELECT id, title, class_id, teacher_id, created_at 
FROM projects 
WHERE class_id IS NULL;

-- 3. Update projects to assign them to a class
-- Replace 'YOUR_CLASS_ID_HERE' with the actual class ID from step 1
-- Example: If class_code = 'VU5YQQ' has id = 'abc123...', use that

-- UPDATE projects 
-- SET class_id = 'YOUR_CLASS_ID_HERE'
-- WHERE class_id IS NULL;

-- 4. Verify the update worked
-- SELECT id, title, class_id, teacher_id 
-- FROM projects;


-- ==========================================
-- SCRIPT: 10-create-class-and-fix-projects.sql
-- ==========================================

-- Complete fix: Create class, assign projects, enroll student
-- Student ID: 58e96145-a948-4eae-ad46-a8bb299e43b9

-- Step 1: Check if any classes exist
SELECT COUNT(*) as class_count FROM classes;

-- Step 2: Get teacher ID from users table (find actual teachers)
SELECT id, email FROM auth.users WHERE raw_user_meta_data->>'role' = 'teacher' LIMIT 5;
-- OR if that doesn't work:
-- SELECT id FROM auth.users LIMIT 5;

-- Step 3: Create the class that the student thinks they joined
INSERT INTO classes (
  id,
  class_code,
  class_name,
  teacher_id,
  created_at,
  updated_at
) VALUES (
  '2aabdf3a-086d-42f3-aa7d-bc7cb5e3d44c',
  'VU5YQQ',
  'SE B COMPS 2025',
  '2bdb017b-3a56-4df0-9a08-c24de74b548b',
  NOW(),
  NOW()
)
RETURNING id, class_code, class_name;

-- Step 4: Get the class ID we just created
SELECT id, class_code, class_name FROM classes WHERE class_code = 'VU5YQQ';

-- Step 5: See all projects (not just NULL class_id ones)
SELECT id, title, class_id, teacher_id, created_at 
FROM projects 
ORDER BY created_at DESC;

-- Step 6: Assign ALL projects to the class we created
UPDATE projects 
SET class_id = '2aabdf3a-086d-42f3-aa7d-bc7cb5e3d44c'
WHERE class_id IS NULL;

-- Step 7: Add student to the class
INSERT INTO class_students (
  id,
  class_id,
  student_id,
  class_code,
  created_at
) VALUES (
  gen_random_uuid(),
  '2aabdf3a-086d-42f3-aa7d-bc7cb5e3d44c',
  '58e96145-a948-4eae-ad46-a8bb299e43b9',
  'VU5YQQ',
  NOW()
)
ON CONFLICT DO NOTHING;

-- Step 8: Verify everything is set up correctly
SELECT 
  'Classes' as table_name,
  COUNT(*) as count
FROM classes
UNION ALL
SELECT 
  'Projects with class_id',
  COUNT(*)
FROM projects
WHERE class_id IS NOT NULL
UNION ALL
SELECT 
  'Student enrollments',
  COUNT(*)
FROM class_students
WHERE student_id = '58e96145-a948-4eae-ad46-a8bb299e43b9';


-- ==========================================
-- SCRIPT: 11-find-teacher-projects.sql
-- ==========================================

-- Find the teacher's actual projects
-- Teacher ID: 2bdb017b-3a56-4df0-9a08-c24de74b548b
-- Class ID: 2aabdf3a-086d-42f3-aa7d-bc7cb5e3d44c

-- 1. Check ALL projects in the database
SELECT id, title, class_id, teacher_id, created_at, updated_at
FROM projects
ORDER BY created_at DESC;

-- 2. Find projects by the teacher (should show "Mini Project" and "test")
SELECT id, title, class_id, teacher_id, created_at
FROM projects
WHERE teacher_id = '2bdb017b-3a56-4df0-9a08-c24de74b548b'
ORDER BY created_at DESC;

-- 3. Update the teacher's projects to the correct class
UPDATE projects
SET class_id = '2aabdf3a-086d-42f3-aa7d-bc7cb5e3d44c'
WHERE teacher_id = '2bdb017b-3a56-4df0-9a08-c24de74b548b'
  AND (class_id IS NULL OR class_id != '2aabdf3a-086d-42f3-aa7d-bc7cb5e3d44c');

-- 4. Verify the update
SELECT id, title, class_id, teacher_id
FROM projects
WHERE teacher_id = '2bdb017b-3a56-4df0-9a08-c24de74b548b';


-- ==========================================
-- SCRIPT: 12-search-all-projects.sql
-- ==========================================

-- Find all projects with any title containing "Mini" or "test"
SELECT id, title, class_id, teacher_id, created_at
FROM projects
WHERE title ILIKE '%Mini%' 
   OR title ILIKE '%test%'
ORDER BY created_at DESC;

-- Check if there are any projects besides the seed data
SELECT COUNT(*) as total_projects FROM projects;

-- See all project titles
SELECT title, teacher_id, created_at 
FROM projects 
ORDER BY created_at DESC 
LIMIT 20;


-- ==========================================
-- SCRIPT: 13-fix-teacher-profile.sql
-- ==========================================

-- Fix teacher profile missing issue
-- Teacher ID: 2bdb017b-3a56-4df0-9a08-c24de74b548b

-- 1. Check if teacher_profiles table exists and what columns it has
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'teacher_profiles';

-- 2. Check if this teacher has a profile
SELECT * FROM teacher_profiles WHERE id = '2bdb017b-3a56-4df0-9a08-c24de74b548b';

-- 3. Create teacher profile
INSERT INTO teacher_profiles (
  id,
  user_id,
  created_at,
  updated_at
) VALUES (
  '2bdb017b-3a56-4df0-9a08-c24de74b548b',
  '2bdb017b-3a56-4df0-9a08-c24de74b548b',
  NOW(),
  NOW()
)
ON CONFLICT (id) DO NOTHING;

-- 4. Verify it was created
SELECT * FROM teacher_profiles WHERE id = '2bdb017b-3a56-4df0-9a08-c24de74b548b';

-- 5. Drop the foreign key constraint - allows projects without requiring teacher_profiles
ALTER TABLE projects DROP CONSTRAINT IF EXISTS projects_teacher_id_fkey;

-- 6. Verify constraint is gone
SELECT conname 
FROM pg_constraint 
WHERE conrelid = 'projects'::regclass 
  AND conname = 'projects_teacher_id_fkey';


-- ==========================================
-- SCRIPT: 14-create-submissions-table.sql
-- ==========================================

-- Create project_submissions table if it doesn't exist

-- 1. Check if table exists
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
  AND table_name = 'project_submissions';

-- 2. Create the table
CREATE TABLE IF NOT EXISTS project_submissions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  student_id UUID NOT NULL,
  content TEXT NOT NULL,
  file_url TEXT,
  submitted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  feedback TEXT,
  grade INTEGER,
  UNIQUE(project_id, student_id)
);

-- 3. Verify table structure
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'project_submissions'
ORDER BY ordinal_position;

-- 4. Check if RLS is enabled (should be disabled)
SELECT tablename, rowsecurity 
FROM pg_tables 
WHERE tablename = 'project_submissions';

-- 5. Disable RLS if enabled
ALTER TABLE project_submissions DISABLE ROW LEVEL SECURITY;


-- ==========================================
-- SCRIPT: 15-check-submission-columns.sql
-- ==========================================

-- Check actual column names in project_submissions
SELECT column_name 
FROM information_schema.columns 
WHERE table_name = 'project_submissions'
ORDER BY ordinal_position;

-- Check all data
SELECT * FROM project_submissions LIMIT 5;


-- ==========================================
-- SCRIPT: 16-create-student-submissions.sql
-- ==========================================

-- Create student_project_submissions table for individual student submissions

CREATE TABLE IF NOT EXISTS student_project_submissions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  student_id UUID NOT NULL,
  content TEXT NOT NULL,
  file_url TEXT,
  submitted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  feedback TEXT,
  grade INTEGER,
  UNIQUE(project_id, student_id)
);

-- Disable RLS
ALTER TABLE student_project_submissions DISABLE ROW LEVEL SECURITY;

-- Verify it was created
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'student_project_submissions'
ORDER BY ordinal_position;


-- ==========================================
-- SCRIPT: 17-create-milestone-completions.sql
-- ==========================================

-- Create project_milestone_completions table for tracking individual student milestone completion

CREATE TABLE IF NOT EXISTS project_milestone_completions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  milestone_id UUID NOT NULL REFERENCES project_milestones(id) ON DELETE CASCADE,
  student_id UUID NOT NULL,
  completed BOOLEAN NOT NULL DEFAULT false,
  completed_at TIMESTAMPTZ DEFAULT NOW(),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(project_id, milestone_id, student_id)
);

-- Create indexes for faster queries
CREATE INDEX IF NOT EXISTS idx_milestone_completions_project_student 
  ON project_milestone_completions(project_id, student_id);

CREATE INDEX IF NOT EXISTS idx_milestone_completions_milestone 
  ON project_milestone_completions(milestone_id);

-- Disable RLS for now
ALTER TABLE project_milestone_completions DISABLE ROW LEVEL SECURITY;

-- Verify table was created
SELECT column_name, data_type, is_nullable
FROM information_schema.columns 
WHERE table_name = 'project_milestone_completions'
ORDER BY ordinal_position;


-- ==========================================
-- SCRIPT: 18-create-polls.sql
-- ==========================================

-- Migration: create polls and poll_responses tables
-- Run this in your Supabase SQL editor

create table if not exists polls (
  id text primary key,
  teacher_id text not null,
  class_id text not null,
  title text not null,
  question text not null,
  type text not null,
  options jsonb,
  scale_min int,
  scale_max int,
  is_anonymous boolean default true,
  is_active boolean default true,
  created_at timestamptz default now(),
  closed_at timestamptz
);

create table if not exists poll_responses (
  id text primary key,
  poll_id text references polls(id) on delete cascade,
  student_id text not null,
  student_name text,
  response text,
  submitted_at timestamptz default now()
);

create index if not exists idx_polls_class on polls(class_id);
create index if not exists idx_polls_teacher on polls(teacher_id);
create index if not exists idx_responses_poll on poll_responses(poll_id);

-- Optionally disable RLS for quick testing (enable/adjust based on your security model)
-- alter table polls disable row level security;
-- alter table poll_responses disable row level security;


-- ==========================================
-- SCRIPT: 19-extend-mastery-records.sql
-- ==========================================

-- Extend mastery_records table with additional tracking fields
-- This adds fields needed for the adaptive practice system

-- Add new columns to mastery_records
ALTER TABLE mastery_records
ADD COLUMN IF NOT EXISTS checkpoints_passed INT DEFAULT 0,
ADD COLUMN IF NOT EXISTS total_checkpoints INT DEFAULT 0,
ADD COLUMN IF NOT EXISTS lessons_completed INT DEFAULT 0,
ADD COLUMN IF NOT EXISTS total_lessons INT DEFAULT 1,
ADD COLUMN IF NOT EXISTS last_activity TIMESTAMP DEFAULT NOW();

-- Update existing records to have sensible defaults
UPDATE mastery_records
SET 
  checkpoints_passed = CASE 
    WHEN mastery_score >= 80 THEN 3
    WHEN mastery_score >= 50 THEN 2
    WHEN mastery_score >= 30 THEN 1
    ELSE 0
  END,
  total_checkpoints = 3,
  lessons_completed = CASE
    WHEN mastery_score >= 70 THEN 1
    ELSE 0
  END,
  total_lessons = 1,
  last_activity = COALESCE(last_updated, NOW())
WHERE checkpoints_passed IS NULL OR checkpoints_passed = 0;

-- Create an index on last_activity for efficient sorting
CREATE INDEX IF NOT EXISTS idx_mastery_records_last_activity ON mastery_records(last_activity DESC);

-- Insert sample mastery data for testing (using student IDs from your system)
-- You can customize these based on your actual student IDs

-- Example: Insert weak areas for a student to test adaptive practice
-- Replace 'STUDENT_ID_HERE' with an actual student UUID from your profiles table
-- 
-- INSERT INTO mastery_records (student_id, concept_id, mastery_score, checkpoints_passed, total_checkpoints, lessons_completed, total_lessons, last_activity)
-- SELECT 
--   'STUDENT_ID_HERE'::uuid,
--   id,
--   CASE 
--     WHEN name LIKE '%Linear%' THEN 25
--     WHEN name LIKE '%Quadratic%' THEN 45
--     WHEN name LIKE '%Algebra%' THEN 60
--     WHEN name LIKE '%Geometry%' THEN 75
--     ELSE 50
--   END as mastery_score,
--   CASE 
--     WHEN name LIKE '%Linear%' THEN 1
--     WHEN name LIKE '%Quadratic%' THEN 2
--     WHEN name LIKE '%Algebra%' THEN 2
--     WHEN name LIKE '%Geometry%' THEN 3
--     ELSE 2
--   END as checkpoints_passed,
--   3 as total_checkpoints,
--   CASE 
--     WHEN name LIKE '%Linear%' THEN 0
--     WHEN name LIKE '%Quadratic%' THEN 1
--     WHEN name LIKE '%Algebra%' THEN 1
--     WHEN name LIKE '%Geometry%' THEN 1
--     ELSE 1
--   END as lessons_completed,
--   1 as total_lessons,
--   NOW() - (random() * interval '7 days') as last_activity
-- FROM learning_concepts
-- LIMIT 10
-- ON CONFLICT (student_id, concept_id) DO UPDATE
-- SET 
--   mastery_score = EXCLUDED.mastery_score,
--   checkpoints_passed = EXCLUDED.checkpoints_passed,
--   total_checkpoints = EXCLUDED.total_checkpoints,
--   lessons_completed = EXCLUDED.lessons_completed,
--   total_lessons = EXCLUDED.total_lessons,
--   last_activity = EXCLUDED.last_activity;


-- ==========================================
-- SCRIPT: 20-populate-sample-mastery.sql
-- ==========================================

-- Populate sample mastery records for testing adaptive practice
-- This creates realistic weak areas for students to practice

-- First, let's check what students exist
-- Uncomment to see available students:
-- SELECT id, full_name, email FROM student_profiles LIMIT 10;

-- Then populate mastery records for a specific student
-- Replace 'YOUR_STUDENT_ID_HERE' with an actual student UUID

DO $$
DECLARE
  target_student_id UUID;
BEGIN
  -- Get the first student from your system (or specify a specific ID)
  SELECT id INTO target_student_id 
  FROM student_profiles 
  LIMIT 1;
  
  IF target_student_id IS NOT NULL THEN
    -- Insert mastery records with varied scores to create realistic gaps
    INSERT INTO mastery_records (
      student_id, 
      concept_id, 
      mastery_score, 
      checkpoints_passed, 
      total_checkpoints, 
      lessons_completed, 
      total_lessons, 
      last_activity
    )
    SELECT 
      target_student_id,
      lc.id,
      -- Create varied mastery scores: some strong (80+), some weak (20-40), some medium (50-70)
      CASE 
        WHEN row_number() OVER (ORDER BY lc.name) % 5 = 0 THEN 25 + (random() * 15)::int  -- Critical (25-40)
        WHEN row_number() OVER (ORDER BY lc.name) % 5 = 1 THEN 40 + (random() * 15)::int  -- High priority (40-55)
        WHEN row_number() OVER (ORDER BY lc.name) % 5 = 2 THEN 55 + (random() * 15)::int  -- Medium priority (55-70)
        WHEN row_number() OVER (ORDER BY lc.name) % 5 = 3 THEN 70 + (random() * 10)::int  -- Low priority (70-80)
        ELSE 80 + (random() * 20)::int  -- Mastered (80-100)
      END as mastery_score,
      -- Checkpoints passed correlates with mastery
      CASE 
        WHEN (random() * 100) < 30 THEN 0
        WHEN (random() * 100) < 60 THEN 1
        WHEN (random() * 100) < 85 THEN 2
        ELSE 3
      END as checkpoints_passed,
      3 as total_checkpoints,
      -- Some lessons completed, some not
      CASE 
        WHEN (random() * 100) < 40 THEN 0
        ELSE 1
      END as lessons_completed,
      1 as total_lessons,
      NOW() - (random() * interval '14 days') as last_activity
    FROM learning_concepts lc
    LIMIT 15  -- Create 15 concepts to practice
    ON CONFLICT (student_id, concept_id) 
    DO UPDATE SET
      mastery_score = EXCLUDED.mastery_score,
      checkpoints_passed = EXCLUDED.checkpoints_passed,
      lessons_completed = EXCLUDED.lessons_completed,
      last_activity = EXCLUDED.last_activity;
    
    RAISE NOTICE 'Created mastery records for student: %', target_student_id;
  ELSE
    RAISE NOTICE 'No student found - please create a student profile first';
  END IF;
END $$;

-- Verify the data was created
SELECT 
  mr.mastery_score,
  lc.name as concept_name,
  lc.category,
  mr.checkpoints_passed,
  mr.total_checkpoints,
  mr.lessons_completed,
  mr.last_activity,
  CASE 
    WHEN mr.mastery_score < 30 THEN 'critical'
    WHEN mr.mastery_score < 50 THEN 'high'
    WHEN mr.mastery_score < 65 THEN 'medium'
    ELSE 'low'
  END as priority
FROM mastery_records mr
JOIN learning_concepts lc ON lc.id = mr.concept_id
ORDER BY mr.mastery_score ASC
LIMIT 20;


-- ==========================================
-- SCRIPT: 21-verify-adaptive-practice.sql
-- ==========================================

-- Quick verification script to check if adaptive practice data is ready
-- Run this to verify everything is set up correctly

-- 1. Check if mastery_records table has the new columns
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'mastery_records'
ORDER BY ordinal_position;

-- 2. Count how many mastery records exist per student
SELECT 
  (u.first_name || ' ' || COALESCE(u.last_name, '')) AS full_name,
  u.email,
  COUNT(mr.id) as record_count,
  AVG(mr.mastery_score) as avg_mastery
FROM student_profiles sp
LEFT JOIN mastery_records mr ON mr.student_id = sp.id
LEFT JOIN users u ON sp.user_id = u.id
GROUP BY u.id, u.first_name, u.last_name, u.email
ORDER BY record_count DESC;

-- 3. Show sample mastery records with concept names
SELECT 
  (u.first_name || ' ' || COALESCE(u.last_name, '')) AS student_name,
  lc.name as concept_name,
  lc.category,
  mr.mastery_score,
  mr.checkpoints_passed,
  mr.total_checkpoints,
  mr.lessons_completed,
  mr.last_activity,
  CASE 
    WHEN mr.mastery_score < 30 THEN 'critical'
    WHEN mr.mastery_score < 50 THEN 'high'
    WHEN mr.mastery_score < 65 THEN 'medium'
    ELSE 'low'
  END as priority
FROM mastery_records mr
JOIN student_profiles sp ON sp.id = mr.student_id
JOIN users u ON sp.user_id = u.id
JOIN learning_concepts lc ON lc.id = mr.concept_id
ORDER BY mr.mastery_score ASC, u.first_name, u.last_name
LIMIT 20;

-- 4. Check if learning_concepts has data
SELECT 
  category,
  COUNT(*) as concept_count
FROM learning_concepts
GROUP BY category
ORDER BY concept_count DESC;

-- 5. For a specific student (replace with actual email), show their adaptive practice focus areas
-- Uncomment and modify this query:
/*
SELECT 
  lc.name as concept_name,
  lc.category,
  mr.mastery_score,
  mr.checkpoints_passed || '/' || mr.total_checkpoints as checkpoints,
  mr.lessons_completed || '/' || mr.total_lessons as lessons,
  mr.last_activity,
  CASE 
    WHEN mr.mastery_score < 30 THEN '🔴 CRITICAL'
    WHEN mr.mastery_score < 50 THEN '🟠 HIGH'
    WHEN mr.mastery_score < 65 THEN '🟡 MEDIUM'
    WHEN mr.mastery_score < 80 THEN '🟢 LOW'
    ELSE '✅ MASTERED'
  END as priority_status
FROM mastery_records mr
JOIN learning_concepts lc ON lc.id = mr.concept_id
WHERE mr.student_id = (
  SELECT sp.id FROM student_profiles sp
  JOIN users u ON sp.user_id = u.id
  WHERE u.email = 'student@example.com' LIMIT 1
)
ORDER BY 
  CASE 
    WHEN mr.mastery_score < 30 THEN 1
    WHEN mr.mastery_score < 50 THEN 2
    WHEN mr.mastery_score < 65 THEN 3
    WHEN mr.mastery_score < 80 THEN 4
    ELSE 5
  END,
  mr.mastery_score ASC;
*/


-- ==========================================
-- SCRIPT: 22-setup-adaptive-practice-complete.sql
-- ==========================================

-- COMPREHENSIVE SETUP FOR ADAPTIVE PRACTICE
-- Run this script in Supabase SQL Editor to set up adaptive practice completely

-- ============================================================================
-- STEP 1: Extend mastery_records table
-- ============================================================================
ALTER TABLE mastery_records
ADD COLUMN IF NOT EXISTS checkpoints_passed INT DEFAULT 0,
ADD COLUMN IF NOT EXISTS total_checkpoints INT DEFAULT 0,
ADD COLUMN IF NOT EXISTS lessons_completed INT DEFAULT 0,
ADD COLUMN IF NOT EXISTS total_lessons INT DEFAULT 1,
ADD COLUMN IF NOT EXISTS last_activity TIMESTAMP DEFAULT NOW();

CREATE INDEX IF NOT EXISTS idx_mastery_records_last_activity 
ON mastery_records(last_activity DESC);

-- Update existing records
UPDATE mastery_records
SET 
  checkpoints_passed = CASE 
    WHEN mastery_score >= 80 THEN 3
    WHEN mastery_score >= 50 THEN 2
    WHEN mastery_score >= 30 THEN 1
    ELSE 0
  END,
  total_checkpoints = 3,
  lessons_completed = CASE WHEN mastery_score >= 70 THEN 1 ELSE 0 END,
  total_lessons = 1,
  last_activity = COALESCE(last_updated, NOW())
WHERE checkpoints_passed IS NULL OR checkpoints_passed = 0;

-- ============================================================================
-- STEP 2: Populate sample data for ALL students
-- ============================================================================
DO $$
DECLARE
  student_record RECORD;
  concept_record RECORD;
  mastery_val INT;
  checkpoints_val INT;
  lessons_val INT;
BEGIN
  -- Loop through all students (join to users for names)
  FOR student_record IN 
    SELECT sp.id as id, u.first_name as first_name, u.last_name as last_name
    FROM student_profiles sp
    JOIN users u ON sp.user_id = u.id
  LOOP
    RAISE NOTICE 'Creating mastery records for student: % (%)', (student_record.first_name || ' ' || COALESCE(student_record.last_name, '')), student_record.id;
    
    -- Create 10-15 mastery records per student with varied scores
    INSERT INTO mastery_records (
      student_id, 
      concept_id, 
      mastery_score, 
      checkpoints_passed, 
      total_checkpoints, 
      lessons_completed, 
      total_lessons, 
      last_activity
    )
    SELECT 
      student_record.id,
      lc.id,
      -- Create realistic distribution of mastery scores
      CASE 
        WHEN row_number() OVER (ORDER BY random()) % 5 = 0 THEN 20 + (random() * 20)::int  -- Critical (20-40)
        WHEN row_number() OVER (ORDER BY random()) % 5 = 1 THEN 40 + (random() * 15)::int  -- High (40-55)
        WHEN row_number() OVER (ORDER BY random()) % 5 = 2 THEN 55 + (random() * 15)::int  -- Medium (55-70)
        WHEN row_number() OVER (ORDER BY random()) % 5 = 3 THEN 70 + (random() * 15)::int  -- Low (70-85)
        ELSE 85 + (random() * 15)::int  -- Mastered (85-100)
      END as mastery_score,
      -- Checkpoints correlate with mastery
      (random() * 3)::int as checkpoints_passed,
      3 as total_checkpoints,
      CASE WHEN random() < 0.6 THEN 1 ELSE 0 END as lessons_completed,
      1 as total_lessons,
      NOW() - (random() * interval '30 days') as last_activity
    FROM learning_concepts lc
    ORDER BY random()
    LIMIT 12  -- 12 concepts per student
    ON CONFLICT (student_id, concept_id) 
    DO UPDATE SET
      mastery_score = EXCLUDED.mastery_score,
      checkpoints_passed = EXCLUDED.checkpoints_passed,
      lessons_completed = EXCLUDED.lessons_completed,
      last_activity = EXCLUDED.last_activity;
  END LOOP;
END $$;

-- ============================================================================
-- STEP 3: Verify the setup
-- ============================================================================
SELECT 
  '✅ SETUP COMPLETE' as status,
  COUNT(DISTINCT mr.student_id) as students_with_data,
  COUNT(mr.id) as total_mastery_records,
  ROUND(AVG(mr.mastery_score), 2) as avg_mastery_score
FROM mastery_records mr;

-- Show sample data per student
SELECT 
  (u.first_name || ' ' || COALESCE(u.last_name, '')) as student,
  COUNT(mr.id) as concepts_tracked,
  ROUND(AVG(mr.mastery_score), 1) as avg_mastery,
  COUNT(CASE WHEN mr.mastery_score < 30 THEN 1 END) as critical_concepts,
  COUNT(CASE WHEN mr.mastery_score < 50 THEN 1 END) as high_priority_concepts,
  COUNT(CASE WHEN mr.mastery_score >= 80 THEN 1 END) as mastered_concepts
FROM student_profiles sp
LEFT JOIN mastery_records mr ON mr.student_id = sp.id
LEFT JOIN users u ON sp.user_id = u.id
GROUP BY sp.id, u.first_name, u.last_name
ORDER BY concepts_tracked DESC;

-- Show concept gaps for verification
SELECT 
  lc.name as concept,
  lc.category,
  mr.mastery_score,
  CASE 
    WHEN mr.mastery_score < 30 THEN '🔴 CRITICAL'
    WHEN mr.mastery_score < 50 THEN '🟠 HIGH'
    WHEN mr.mastery_score < 65 THEN '🟡 MEDIUM'
    WHEN mr.mastery_score < 80 THEN '🟢 LOW'
    ELSE '✅ MASTERED'
  END as priority
FROM mastery_records mr
JOIN learning_concepts lc ON lc.id = mr.concept_id
WHERE mr.mastery_score < 80  -- Only show gaps
ORDER BY mr.mastery_score ASC
LIMIT 15;


-- ==========================================
-- SCRIPT: 23-quick-fix-adaptive-practice.sql
-- ==========================================

-- QUICK FIX: Disable RLS and populate mastery data immediately
-- Run this in Supabase SQL Editor to get adaptive practice working NOW

-- ============================================================================
-- STEP 1: Disable RLS on mastery_records and learning_concepts
-- ============================================================================
ALTER TABLE mastery_records DISABLE ROW LEVEL SECURITY;
ALTER TABLE learning_concepts DISABLE ROW LEVEL SECURITY;

-- ============================================================================
-- STEP 2: Add missing columns if they don't exist
-- ============================================================================
DO $$ 
BEGIN
  -- Add checkpoints_passed if it doesn't exist
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_name = 'mastery_records' AND column_name = 'checkpoints_passed'
  ) THEN
    ALTER TABLE mastery_records ADD COLUMN checkpoints_passed INT DEFAULT 0;
  END IF;
  
  -- Add total_checkpoints if it doesn't exist
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_name = 'mastery_records' AND column_name = 'total_checkpoints'
  ) THEN
    ALTER TABLE mastery_records ADD COLUMN total_checkpoints INT DEFAULT 0;
  END IF;
  
  -- Add lessons_completed if it doesn't exist
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_name = 'mastery_records' AND column_name = 'lessons_completed'
  ) THEN
    ALTER TABLE mastery_records ADD COLUMN lessons_completed INT DEFAULT 0;
  END IF;
  
  -- Add total_lessons if it doesn't exist
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_name = 'mastery_records' AND column_name = 'total_lessons'
  ) THEN
    ALTER TABLE mastery_records ADD COLUMN total_lessons INT DEFAULT 1;
  END IF;
  
  -- Add last_activity if it doesn't exist
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_name = 'mastery_records' AND column_name = 'last_activity'
  ) THEN
    ALTER TABLE mastery_records ADD COLUMN last_activity TIMESTAMP DEFAULT NOW();
  END IF;
END $$;

-- ============================================================================
-- STEP 3: Clear existing mastery records and repopulate with fresh data
-- ============================================================================
-- Delete old records to start fresh
DELETE FROM mastery_records;

-- Populate for ALL students with realistic varied scores
DO $$
DECLARE
  student_rec RECORD;
BEGIN
  -- Loop through all students
  FOR student_rec IN 
    SELECT sp.id as student_id
    FROM student_profiles sp
  LOOP
    -- Insert 12 concepts per student with varied mastery scores
    INSERT INTO mastery_records (
      student_id, 
      concept_id, 
      mastery_score, 
      checkpoints_passed, 
      total_checkpoints, 
      lessons_completed, 
      total_lessons, 
      last_activity
    )
    SELECT 
      student_rec.student_id,
      lc.id,
      -- Realistic distribution: 20% critical, 20% high, 20% medium, 20% low, 20% mastered
      CASE 
        WHEN row_number() OVER (ORDER BY random()) % 5 = 0 THEN 20 + (random() * 20)::int  -- Critical (20-40)
        WHEN row_number() OVER (ORDER BY random()) % 5 = 1 THEN 40 + (random() * 15)::int  -- High (40-55)
        WHEN row_number() OVER (ORDER BY random()) % 5 = 2 THEN 55 + (random() * 15)::int  -- Medium (55-70)
        WHEN row_number() OVER (ORDER BY random()) % 5 = 3 THEN 70 + (random() * 15)::int  -- Low (70-85)
        ELSE 85 + (random() * 15)::int  -- Mastered (85-100)
      END as mastery_score,
      (random() * 3)::int as checkpoints_passed,
      3 as total_checkpoints,
      CASE WHEN random() < 0.6 THEN 1 ELSE 0 END as lessons_completed,
      1 as total_lessons,
      NOW() - (random() * interval '30 days') as last_activity
    FROM learning_concepts lc
    ORDER BY random()
    LIMIT 12;
    
    RAISE NOTICE 'Created 12 mastery records for student: %', student_rec.student_id;
  END LOOP;
END $$;

-- ============================================================================
-- STEP 4: Verify the data
-- ============================================================================
SELECT 
  '✅ SETUP COMPLETE!' as status,
  COUNT(DISTINCT student_id) as students_with_data,
  COUNT(*) as total_records,
  ROUND(AVG(mastery_score), 1) as avg_mastery
FROM mastery_records;

-- Show sample data
SELECT 
  lc.name as concept,
  mr.mastery_score,
  CASE 
    WHEN mr.mastery_score < 30 THEN '🔴 CRITICAL'
    WHEN mr.mastery_score < 50 THEN '🟠 HIGH'
    WHEN mr.mastery_score < 65 THEN '🟡 MEDIUM'
    WHEN mr.mastery_score < 80 THEN '🟢 LOW'
    ELSE '✅ MASTERED'
  END as priority
FROM mastery_records mr
JOIN learning_concepts lc ON lc.id = mr.concept_id
WHERE mr.mastery_score < 80
ORDER BY mr.mastery_score ASC
LIMIT 10;


-- ==========================================
-- SCRIPT: 24-fix-rls-policies.sql
-- ==========================================

-- FIX RLS POLICIES: Enable RLS with correct policies (no NEW references)
-- Run this in Supabase SQL Editor

-- ============================================================================
-- STEP 1: Enable RLS and add policies for student_profiles
-- ============================================================================
ALTER TABLE student_profiles ENABLE ROW LEVEL SECURITY;

-- Drop existing policies
DROP POLICY IF EXISTS "Students can select own profile" ON student_profiles;
DROP POLICY IF EXISTS "Students can insert own profile" ON student_profiles;
DROP POLICY IF EXISTS "Students can update own profile" ON student_profiles;

-- SELECT: users can read their own profile
CREATE POLICY "Students can select own profile" ON student_profiles
  FOR SELECT USING (user_id = auth.uid());

-- INSERT: users can create their own profile
CREATE POLICY "Students can insert own profile" ON student_profiles
  FOR INSERT WITH CHECK (user_id = auth.uid());

-- UPDATE: users can update their own profile
CREATE POLICY "Students can update own profile" ON student_profiles
  FOR UPDATE USING (user_id = auth.uid());

-- ============================================================================
-- STEP 2: Enable RLS and add policies for mastery_records
-- ============================================================================
ALTER TABLE mastery_records ENABLE ROW LEVEL SECURITY;

-- Drop existing policies
DROP POLICY IF EXISTS "Students can select own mastery" ON mastery_records;
DROP POLICY IF EXISTS "Students can insert own mastery" ON mastery_records;
DROP POLICY IF EXISTS "Students can update own mastery" ON mastery_records;

-- SELECT: students can read mastery rows belonging to their student_profile
CREATE POLICY "Students can select own mastery" ON mastery_records
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM student_profiles sp
      WHERE sp.id = mastery_records.student_id
        AND sp.user_id = auth.uid()
    )
  );

-- INSERT: students can create mastery records for their profile
-- NOTE: Use column name directly, NOT NEW.student_id
CREATE POLICY "Students can insert own mastery" ON mastery_records
  FOR INSERT WITH CHECK (
    EXISTS (
      SELECT 1 FROM student_profiles sp
      WHERE sp.id = student_id
        AND sp.user_id = auth.uid()
    )
  );

-- UPDATE: students can update their own mastery records
CREATE POLICY "Students can update own mastery" ON mastery_records
  FOR UPDATE USING (
    EXISTS (
      SELECT 1 FROM student_profiles sp
      WHERE sp.id = mastery_records.student_id
        AND sp.user_id = auth.uid()
    )
  );

-- ============================================================================
-- STEP 3: Enable RLS for learning_concepts (public read)
-- ============================================================================
ALTER TABLE learning_concepts ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public select learning_concepts" ON learning_concepts;

-- Public read access (concepts are not user-sensitive)
CREATE POLICY "Public select learning_concepts" ON learning_concepts
  FOR SELECT USING (true);

-- ============================================================================
-- STEP 4: Verify policies are active
-- ============================================================================
SELECT 
  schemaname,
  tablename,
  policyname,
  permissive,
  roles,
  cmd
FROM pg_policies
WHERE tablename IN ('student_profiles', 'mastery_records', 'learning_concepts')
ORDER BY tablename, policyname;

-- ============================================================================
-- SUCCESS MESSAGE
-- ============================================================================
SELECT '✅ RLS policies successfully applied!' as status;


-- ==========================================
-- SCRIPT: 25-add-unique-userid-student-profiles.sql
-- ==========================================

-- Add unique constraint for upsert to work on student_profiles.user_id
DO $$
BEGIN
	IF NOT EXISTS (
		SELECT 1
		FROM pg_constraint
		WHERE conname = 'student_profiles_user_id_unique'
			AND conrelid = 'student_profiles'::regclass
	) THEN
		ALTER TABLE student_profiles
			ADD CONSTRAINT student_profiles_user_id_unique UNIQUE (user_id);
	END IF;
END $$;

-- Verify
SELECT conname, conrelid::regclass, conkey
FROM pg_constraint
WHERE conrelid = 'student_profiles'::regclass AND contype = 'u';

-- Success message (reports whether constraint exists)
SELECT CASE
	WHEN EXISTS (
		SELECT 1
		FROM pg_constraint
		WHERE conname = 'student_profiles_user_id_unique'
			AND conrelid = 'student_profiles'::regclass
	) THEN '✅ Unique constraint present on student_profiles.user_id'
	ELSE '⚠️ Unique constraint not present'
END AS status;


-- ==========================================
-- SCRIPT: 26-create-teacher-diary-tables.sql
-- ==========================================

-- Teacher Diary Feature Tables
-- Attendance, Marks, Topics, and Notes tracking

-- Attendance table
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'attendance') THEN
    CREATE TABLE IF NOT EXISTS attendance (
      id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
      class_id UUID NOT NULL REFERENCES classes(id) ON DELETE CASCADE,
      student_id UUID NOT NULL REFERENCES student_profiles(id) ON DELETE CASCADE,
      date DATE NOT NULL,
      status VARCHAR(20) NOT NULL CHECK (status IN ('present', 'absent', 'late')),
      created_at TIMESTAMP DEFAULT NOW(),
      updated_at TIMESTAMP DEFAULT NOW(),
      UNIQUE(class_id, student_id, date)
    );
    
    CREATE INDEX IF NOT EXISTS idx_attendance_class_date ON attendance(class_id, date);
    CREATE INDEX IF NOT EXISTS idx_attendance_student ON attendance(student_id);
  END IF;
END $$;

-- Student marks table
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'student_marks') THEN
    CREATE TABLE IF NOT EXISTS student_marks (
      id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
      class_id UUID NOT NULL REFERENCES classes(id) ON DELETE CASCADE,
      student_id UUID NOT NULL REFERENCES student_profiles(id) ON DELETE CASCADE,
      unit INT NOT NULL,
      marks DECIMAL(5,2) NOT NULL,
      total_marks DECIMAL(5,2) DEFAULT 100,
      created_at TIMESTAMP DEFAULT NOW(),
      updated_at TIMESTAMP DEFAULT NOW(),
      UNIQUE(class_id, student_id, unit)
    );
    
    CREATE INDEX IF NOT EXISTS idx_student_marks_class ON student_marks(class_id);
    CREATE INDEX IF NOT EXISTS idx_student_marks_student ON student_marks(student_id);
  END IF;
END $$;

-- Class topics/syllabus table
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'class_topics') THEN
    CREATE TABLE IF NOT EXISTS class_topics (
      id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
      class_id UUID NOT NULL REFERENCES classes(id) ON DELETE CASCADE,
      title VARCHAR(255) NOT NULL,
      description TEXT,
      status VARCHAR(20) NOT NULL DEFAULT 'planned' CHECK (status IN ('planned', 'ongoing', 'completed')),
      date TIMESTAMP DEFAULT NOW(),
      created_at TIMESTAMP DEFAULT NOW(),
      updated_at TIMESTAMP DEFAULT NOW()
    );
    
    CREATE INDEX IF NOT EXISTS idx_class_topics_class ON class_topics(class_id);
    CREATE INDEX IF NOT EXISTS idx_class_topics_status ON class_topics(status);
  END IF;
END $$;

-- Class notes table
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'class_notes') THEN
    CREATE TABLE IF NOT EXISTS class_notes (
      id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
      class_id UUID NOT NULL REFERENCES classes(id) ON DELETE CASCADE,
      date DATE NOT NULL,
      content TEXT NOT NULL,
      created_at TIMESTAMP DEFAULT NOW(),
      updated_at TIMESTAMP DEFAULT NOW()
    );
    
    CREATE INDEX IF NOT EXISTS idx_class_notes_class ON class_notes(class_id);
    CREATE INDEX IF NOT EXISTS idx_class_notes_date ON class_notes(date);
  END IF;
END $$;

-- Enable RLS for all tables
DO $$
BEGIN
  ALTER TABLE attendance ENABLE ROW LEVEL SECURITY;
  ALTER TABLE student_marks ENABLE ROW LEVEL SECURITY;
  ALTER TABLE class_topics ENABLE ROW LEVEL SECURITY;
  ALTER TABLE class_notes ENABLE ROW LEVEL SECURITY;
EXCEPTION
  WHEN OTHERS THEN NULL;
END $$;

-- RLS Policies for attendance
DROP POLICY IF EXISTS "Teachers can manage attendance for their classes" ON attendance;
CREATE POLICY "Teachers can manage attendance for their classes" ON attendance
  FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM classes
      WHERE classes.id = attendance.class_id
      AND classes.teacher_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "Students can view their own attendance" ON attendance;
CREATE POLICY "Students can view their own attendance" ON attendance
  FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM student_profiles
      WHERE student_profiles.id = attendance.student_id
      AND student_profiles.user_id = auth.uid()
    )
  );

-- RLS Policies for student_marks
DROP POLICY IF EXISTS "Teachers can manage marks for their classes" ON student_marks;
CREATE POLICY "Teachers can manage marks for their classes" ON student_marks
  FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM classes
      WHERE classes.id = student_marks.class_id
      AND classes.teacher_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "Students can view their own marks" ON student_marks;
CREATE POLICY "Students can view their own marks" ON student_marks
  FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM student_profiles
      WHERE student_profiles.id = student_marks.student_id
      AND student_profiles.user_id = auth.uid()
    )
  );

-- RLS Policies for class_topics
DROP POLICY IF EXISTS "Teachers can manage topics for their classes" ON class_topics;
CREATE POLICY "Teachers can manage topics for their classes" ON class_topics
  FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM classes
      WHERE classes.id = class_topics.class_id
      AND classes.teacher_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "Students can view topics for their classes" ON class_topics;
CREATE POLICY "Students can view topics for their classes" ON class_topics
  FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM class_students
      WHERE class_students.class_id = class_topics.class_id
      AND class_students.student_id IN (
        SELECT id FROM student_profiles WHERE user_id = auth.uid()
      )
    )
  );

-- RLS Policies for class_notes
DROP POLICY IF EXISTS "Teachers can manage notes for their classes" ON class_notes;
CREATE POLICY "Teachers can manage notes for their classes" ON class_notes
  FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM classes
      WHERE classes.id = class_notes.class_id
      AND classes.teacher_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "Students can view notes for their classes" ON class_notes;
CREATE POLICY "Students can view notes for their classes" ON class_notes
  FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM class_students
      WHERE class_students.class_id = class_notes.class_id
      AND class_students.student_id IN (
        SELECT id FROM student_profiles WHERE user_id = auth.uid()
      )
    )
  );

-- Success message
SELECT '✅ Teacher diary tables created successfully!' as status;


-- ==========================================
-- SCRIPT: 27-fix-class-students-teacher-access.sql
-- ==========================================

-- Fix: Allow teachers to view their class students
-- This enables the diary page to load students

DO $$ 
BEGIN
  -- Drop existing teacher policies if they exist
  DROP POLICY IF EXISTS "Teachers can view their class students" ON class_students;
  
  -- Create policy for teachers to view students in their classes
  CREATE POLICY "Teachers can view their class students" ON class_students
  FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM classes 
      WHERE classes.id = class_students.class_id 
      AND classes.teacher_id = auth.uid()
    )
  );
  
  RAISE NOTICE 'Teacher access policy created for class_students';
END $$;

-- Verify RLS is enabled
SELECT tablename, rowsecurity 
FROM pg_tables 
WHERE schemaname = 'public' 
AND tablename = 'class_students';

-- Show all policies on class_students
SELECT schemaname, tablename, policyname, permissive, roles, cmd, qual
FROM pg_policies
WHERE tablename = 'class_students';


-- ==========================================
-- SCRIPT: 28-create-file-uploads-table.sql
-- ==========================================

-- CREATE TABLE IF NOT EXISTS for storing uploaded files metadata

DO $$ 
BEGIN
  -- Create class_file_uploads table if it doesn't exist
  IF NOT EXISTS (
    SELECT FROM pg_tables 
    WHERE schemaname = 'public' 
    AND tablename = 'class_file_uploads'
  ) THEN
    CREATE TABLE IF NOT EXISTS class_file_uploads (
      id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
      class_id UUID NOT NULL REFERENCES classes(id) ON DELETE CASCADE,
      teacher_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
      file_name TEXT NOT NULL,
      file_path TEXT NOT NULL,
      file_type TEXT NOT NULL, -- 'marks', 'attendance', 'notes', etc.
      uploaded_at TIMESTAMPTZ DEFAULT NOW(),
      created_at TIMESTAMPTZ DEFAULT NOW()
    );

    CREATE INDEX IF NOT EXISTS idx_class_file_uploads_class ON class_file_uploads(class_id);
    CREATE INDEX IF NOT EXISTS idx_class_file_uploads_teacher ON class_file_uploads(teacher_id);
    CREATE INDEX IF NOT EXISTS idx_class_file_uploads_type ON class_file_uploads(file_type);

    RAISE NOTICE 'Table class_file_uploads created successfully';
  ELSE
    RAISE NOTICE 'Table class_file_uploads already exists';
  END IF;

  -- Enable RLS
  ALTER TABLE class_file_uploads ENABLE ROW LEVEL SECURITY;

  -- Drop existing policies if they exist
  DROP POLICY IF EXISTS "Teachers can view their uploaded files" ON class_file_uploads;
  DROP POLICY IF EXISTS "Teachers can insert their uploaded files" ON class_file_uploads;
  DROP POLICY IF EXISTS "Teachers can delete their uploaded files" ON class_file_uploads;

  -- Create RLS policies for teachers
  CREATE POLICY "Teachers can view their uploaded files" ON class_file_uploads
  FOR SELECT
  USING (teacher_id = auth.uid());

  CREATE POLICY "Teachers can insert their uploaded files" ON class_file_uploads
  FOR INSERT
  WITH CHECK (teacher_id = auth.uid());

  CREATE POLICY "Teachers can delete their uploaded files" ON class_file_uploads
  FOR DELETE
  USING (teacher_id = auth.uid());

  RAISE NOTICE 'RLS policies created for class_file_uploads';
END $$;

-- Create storage bucket for teacher files (run separately if needed)
-- INSERT INTO storage.buckets (id, name, public) 
-- VALUES ('teacher-files', 'teacher-files', false)
-- ON CONFLICT (id) DO NOTHING;

-- Verify the table
SELECT * FROM class_file_uploads LIMIT 1;


-- ==========================================
-- SCRIPT: 29-fix-broken-student-references.sql
-- ==========================================

-- Fix broken student references in class_students, attendance, and student_marks
-- This script ensures all student_ids reference valid student_profiles

BEGIN;

-- Step 1: Find all student_ids from class_students that don't have profiles
WITH missing_profiles AS (
  SELECT DISTINCT cs.student_id
  FROM class_students cs
  LEFT JOIN student_profiles sp ON sp.user_id = cs.student_id
  WHERE sp.id IS NULL
)
-- Create placeholder users for these IDs
INSERT INTO users (id, email, password_hash, role, first_name, last_name)
SELECT 
  mp.student_id,
  'student_' || SUBSTRING(mp.student_id::text, 1, 8) || '@placeholder.local',
  'PLACEHOLDER_NO_LOGIN',
  'student',
  'Student',
  SUBSTRING(mp.student_id::text, 1, 8)
FROM missing_profiles mp
ON CONFLICT (id) DO NOTHING;

-- Step 2: Create student_profiles for all users that don't have them
INSERT INTO student_profiles (user_id, enrollment_date, overall_mastery_score, engagement_index)
SELECT 
  mp.student_id,
  NOW(),
  0,
  50
FROM (
  SELECT DISTINCT cs.student_id
  FROM class_students cs
  LEFT JOIN student_profiles sp ON sp.user_id = cs.student_id
  WHERE sp.id IS NULL
) mp
ON CONFLICT (user_id) DO NOTHING;

-- Step 3: Create a function to auto-create profiles when students are added to classes
CREATE OR REPLACE FUNCTION ensure_student_profile()
RETURNS TRIGGER AS $$
BEGIN
  -- Check if user exists in users table
  IF NOT EXISTS (SELECT 1 FROM users WHERE id = NEW.student_id) THEN
    -- Create placeholder user
    INSERT INTO users (id, email, password_hash, role, first_name, last_name)
    VALUES (
      NEW.student_id,
      'student_' || SUBSTRING(NEW.student_id::text, 1, 8) || '@placeholder.local',
      'PLACEHOLDER_NO_LOGIN',
      'student',
      COALESCE(SPLIT_PART(NEW.name, ' ', 1), 'Student'),
      COALESCE(SPLIT_PART(NEW.name, ' ', 2), SUBSTRING(NEW.student_id::text, 1, 8))
    )
    ON CONFLICT (id) DO NOTHING;
  END IF;

  -- Check if student_profile exists
  IF NOT EXISTS (SELECT 1 FROM student_profiles WHERE user_id = NEW.student_id) THEN
    -- Create student_profile
    INSERT INTO student_profiles (user_id, enrollment_date, overall_mastery_score, engagement_index)
    VALUES (NEW.student_id, NOW(), 0, 50)
    ON CONFLICT (user_id) DO NOTHING;
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Step 4: Create trigger on class_students
DROP TRIGGER IF EXISTS ensure_student_profile_trigger ON class_students;
CREATE TRIGGER ensure_student_profile_trigger
  BEFORE INSERT ON class_students
  FOR EACH ROW
  EXECUTE FUNCTION ensure_student_profile();

-- Step 5: Fix broken attendance records
-- Delete attendance records that reference non-existent student_profiles
DELETE FROM attendance a
WHERE NOT EXISTS (
  SELECT 1 FROM student_profiles sp WHERE sp.id = a.student_id
);

-- Step 6: Fix broken marks records  
-- Delete marks records that reference non-existent student_profiles
DELETE FROM student_marks sm
WHERE NOT EXISTS (
  SELECT 1 FROM student_profiles sp WHERE sp.id = sm.student_id
);

-- Step 7: Add constraints to prevent future issues (if not already present)
DO $$
BEGIN
  -- Add FK constraint on attendance if it doesn't exist
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.table_constraints 
    WHERE constraint_name = 'attendance_student_id_fkey' 
    AND table_name = 'attendance'
  ) THEN
    ALTER TABLE attendance
    ADD CONSTRAINT attendance_student_id_fkey
    FOREIGN KEY (student_id) REFERENCES student_profiles(id) ON DELETE CASCADE;
  END IF;

  -- Add FK constraint on student_marks if it doesn't exist
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.table_constraints 
    WHERE constraint_name = 'student_marks_student_id_fkey' 
    AND table_name = 'student_marks'
  ) THEN
    ALTER TABLE student_marks
    ADD CONSTRAINT student_marks_student_id_fkey
    FOREIGN KEY (student_id) REFERENCES student_profiles(id) ON DELETE CASCADE;
  END IF;
END $$;

COMMIT;

-- Verification queries
SELECT 'Students in class_students without profiles:' as check_name, COUNT(*) as count
FROM class_students cs
LEFT JOIN student_profiles sp ON sp.user_id = cs.student_id
WHERE sp.id IS NULL;

SELECT 'Attendance records without valid student_profiles:' as check_name, COUNT(*) as count
FROM attendance a
LEFT JOIN student_profiles sp ON sp.id = a.student_id
WHERE sp.id IS NULL;

SELECT 'Marks records without valid student_profiles:' as check_name, COUNT(*) as count
FROM student_marks sm
LEFT JOIN student_profiles sp ON sp.id = sm.student_id
WHERE sp.id IS NULL;

SELECT 'Total student_profiles created:' as check_name, COUNT(*) as count FROM student_profiles;
SELECT 'Total users with student role:' as check_name, COUNT(*) as count FROM users WHERE role = 'student';


-- ==========================================
-- SCRIPT: 30-add-milestone-notes-and-feedback.sql
-- ==========================================

-- Add milestone completion notes and project submission feedback

BEGIN;

-- Add notes column to milestone_completions table (only if table exists)
DO $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM information_schema.tables
    WHERE table_schema = 'public' AND table_name = 'milestone_completions'
  ) THEN
    IF NOT EXISTS (
      SELECT 1 FROM information_schema.columns
      WHERE table_name = 'milestone_completions' AND column_name = 'notes'
    ) THEN
      EXECUTE 'ALTER TABLE public.milestone_completions ADD COLUMN notes TEXT';
    END IF;
  ELSE
    RAISE NOTICE 'Table public.milestone_completions not found; skipping notes column.';
  END IF;
END $$;

-- Add feedback and status columns to student_submissions table (only if table exists)
DO $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM information_schema.tables
    WHERE table_schema = 'public' AND table_name = 'student_submissions'
  ) THEN
    IF NOT EXISTS (
      SELECT 1 FROM information_schema.columns
      WHERE table_name = 'student_submissions' AND column_name = 'status'
    ) THEN
      EXECUTE 'ALTER TABLE public.student_submissions ADD COLUMN status VARCHAR(50) DEFAULT ''pending''';
    END IF;

    IF NOT EXISTS (
      SELECT 1 FROM information_schema.columns
      WHERE table_name = 'student_submissions' AND column_name = 'teacher_feedback'
    ) THEN
      EXECUTE 'ALTER TABLE public.student_submissions ADD COLUMN teacher_feedback TEXT';
    END IF;

    IF NOT EXISTS (
      SELECT 1 FROM information_schema.columns
      WHERE table_name = 'student_submissions' AND column_name = 'reviewed_at'
    ) THEN
      EXECUTE 'ALTER TABLE public.student_submissions ADD COLUMN reviewed_at TIMESTAMP';
    END IF;

    IF NOT EXISTS (
      SELECT 1 FROM information_schema.columns
      WHERE table_name = 'student_submissions' AND column_name = 'reviewed_by'
    ) THEN
      EXECUTE 'ALTER TABLE public.student_submissions ADD COLUMN reviewed_by UUID REFERENCES public.users(id)';
    END IF;
  ELSE
    RAISE NOTICE 'Table public.student_submissions not found; skipping submission columns.';
  END IF;
END $$;

-- Create indexes only if tables exist
DO $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM information_schema.tables
    WHERE table_schema = 'public' AND table_name = 'student_submissions'
  ) THEN
    EXECUTE 'CREATE INDEX IF NOT EXISTS idx_student_submissions_status ON public.student_submissions(status)';
  END IF;

  IF EXISTS (
    SELECT 1 FROM information_schema.tables
    WHERE table_schema = 'public' AND table_name = 'milestone_completions'
  ) THEN
    EXECUTE 'CREATE INDEX IF NOT EXISTS idx_milestone_completions_student ON public.milestone_completions(student_id, project_id)';
  END IF;
END $$;

-- Also support `project_milestone_completions` (common schema variant)
DO $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM information_schema.tables
    WHERE table_schema = 'public' AND table_name = 'project_milestone_completions'
  ) THEN
    IF NOT EXISTS (
      SELECT 1 FROM information_schema.columns
      WHERE table_name = 'project_milestone_completions' AND column_name = 'notes'
    ) THEN
      EXECUTE 'ALTER TABLE public.project_milestone_completions ADD COLUMN notes TEXT';
    END IF;

    EXECUTE 'CREATE INDEX IF NOT EXISTS idx_project_milestone_completions_student ON public.project_milestone_completions(student_id, project_id)';
  END IF;
END $$;

-- Also support schema using `project_submissions` if present (same columns)
DO $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM information_schema.tables
    WHERE table_schema = 'public' AND table_name = 'project_submissions'
  ) THEN
    IF NOT EXISTS (
      SELECT 1 FROM information_schema.columns
      WHERE table_name = 'project_submissions' AND column_name = 'status'
    ) THEN
      EXECUTE 'ALTER TABLE public.project_submissions ADD COLUMN status VARCHAR(50) DEFAULT ''pending''';
    END IF;

    IF NOT EXISTS (
      SELECT 1 FROM information_schema.columns
      WHERE table_name = 'project_submissions' AND column_name = 'teacher_feedback'
    ) THEN
      EXECUTE 'ALTER TABLE public.project_submissions ADD COLUMN teacher_feedback TEXT';
    END IF;

    IF NOT EXISTS (
      SELECT 1 FROM information_schema.columns
      WHERE table_name = 'project_submissions' AND column_name = 'reviewed_at'
    ) THEN
      EXECUTE 'ALTER TABLE public.project_submissions ADD COLUMN reviewed_at TIMESTAMP';
    END IF;

    IF NOT EXISTS (
      SELECT 1 FROM information_schema.columns
      WHERE table_name = 'project_submissions' AND column_name = 'reviewed_by'
    ) THEN
      EXECUTE 'ALTER TABLE public.project_submissions ADD COLUMN reviewed_by UUID REFERENCES public.users(id)';
    END IF;

    EXECUTE 'CREATE INDEX IF NOT EXISTS idx_project_submissions_status ON public.project_submissions(status)';
  END IF;
END $$;

-- Also support `student_project_submissions` (used by app)
DO $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM information_schema.tables
    WHERE table_schema = 'public' AND table_name = 'student_project_submissions'
  ) THEN
    IF NOT EXISTS (
      SELECT 1 FROM information_schema.columns
      WHERE table_name = 'student_project_submissions' AND column_name = 'status'
    ) THEN
      EXECUTE 'ALTER TABLE public.student_project_submissions ADD COLUMN status VARCHAR(50) DEFAULT ''pending''';
    END IF;

    IF NOT EXISTS (
      SELECT 1 FROM information_schema.columns
      WHERE table_name = 'student_project_submissions' AND column_name = 'teacher_feedback'
    ) THEN
      EXECUTE 'ALTER TABLE public.student_project_submissions ADD COLUMN teacher_feedback TEXT';
    END IF;

    IF NOT EXISTS (
      SELECT 1 FROM information_schema.columns
      WHERE table_name = 'student_project_submissions' AND column_name = 'reviewed_at'
    ) THEN
      EXECUTE 'ALTER TABLE public.student_project_submissions ADD COLUMN reviewed_at TIMESTAMP';
    END IF;

    IF NOT EXISTS (
      SELECT 1 FROM information_schema.columns
      WHERE table_name = 'student_project_submissions' AND column_name = 'reviewed_by'
    ) THEN
      EXECUTE 'ALTER TABLE public.student_project_submissions ADD COLUMN reviewed_by UUID REFERENCES public.users(id)';
    END IF;

    EXECUTE 'CREATE INDEX IF NOT EXISTS idx_student_project_submissions_status ON public.student_project_submissions(status)';
  END IF;
END $$;

COMMIT;

-- Verification (show columns if tables exist)
SELECT 'milestone_completions columns:' AS info, column_name, data_type
FROM information_schema.columns
WHERE table_name = 'milestone_completions'
ORDER BY ordinal_position;

SELECT 'student_submissions columns:' AS info, column_name, data_type
FROM information_schema.columns
WHERE table_name = 'student_submissions'
ORDER BY ordinal_position;


-- ==========================================
-- SCRIPT: 31-create-student-soft-skills-table.sql
-- ==========================================

-- CREATE TABLE IF NOT EXISTS for student soft skills detected from uploaded achievements
-- This stores AI-analyzed soft skills from certificates, hackathon entries, etc.

CREATE TABLE IF NOT EXISTS student_soft_skills (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  student_id UUID NOT NULL REFERENCES student_profiles(id) ON DELETE CASCADE,
  skills TEXT[] NOT NULL, -- Array of soft skill names
  source TEXT, -- 'file' or 'description'
  uploaded_at TIMESTAMPTZ DEFAULT NOW(),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Enable RLS
ALTER TABLE student_soft_skills ENABLE ROW LEVEL SECURITY;

-- Policies
-- Students can insert their own records
CREATE POLICY "Students can insert own soft skills"
  ON student_soft_skills
  FOR INSERT
  WITH CHECK (
    auth.uid() IN (
      SELECT user_id FROM student_profiles WHERE id = student_soft_skills.student_id
    )
  );

-- Students can view their own records
CREATE POLICY "Students can view own soft skills"
  ON student_soft_skills
  FOR SELECT
  USING (
    auth.uid() IN (
      SELECT user_id FROM student_profiles WHERE id = student_soft_skills.student_id
    )
  );

-- Teachers can view soft skills of students in their classes
CREATE POLICY "Teachers can view student soft skills in their classes"
  ON student_soft_skills
  FOR SELECT
  USING (
    auth.uid() IN (
      SELECT tp.user_id 
      FROM teacher_profiles tp
      JOIN classes c ON c.teacher_id = tp.id
      JOIN class_students cs ON cs.class_id = c.id
      WHERE cs.student_id = student_soft_skills.student_id
    )
  );

-- CREATE INDEX IF NOT EXISTS for faster lookups
CREATE INDEX IF NOT EXISTS idx_student_soft_skills_student_id 
  ON student_soft_skills(student_id);

CREATE INDEX IF NOT EXISTS idx_student_soft_skills_uploaded_at 
  ON student_soft_skills(uploaded_at DESC);

-- Verify table creation
SELECT 
  table_name, 
  column_name, 
  data_type 
FROM information_schema.columns 
WHERE table_name = 'student_soft_skills'
ORDER BY ordinal_position;


-- ==========================================
-- SCRIPT: 32-mentor-features.sql
-- ==========================================

-- Mentor feature support tables for AMEP
-- Safe to run multiple times.

CREATE TABLE IF NOT EXISTS module_feedback (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  student_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  lesson_id UUID NOT NULL REFERENCES lessons(id) ON DELETE CASCADE,
  concept_id VARCHAR(255),
  concept_name VARCHAR(255) NOT NULL,
  learning_mode VARCHAR(50),
  rating INT NOT NULL CHECK (rating BETWEEN 1 AND 5),
  comment TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(student_id, lesson_id)
);

CREATE TABLE IF NOT EXISTS student_badges (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  student_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  badge_key VARCHAR(100) NOT NULL,
  badge_name VARCHAR(255) NOT NULL,
  description TEXT,
  icon VARCHAR(50),
  awarded_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  metadata JSONB DEFAULT '{}'::jsonb,
  UNIQUE(student_id, badge_key)
);

CREATE TABLE IF NOT EXISTS parent_progress_shares (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  student_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  parent_email VARCHAR(255) NOT NULL,
  parent_name VARCHAR(255),
  delivery_status VARCHAR(50) DEFAULT 'drafted',
  subject VARCHAR(255),
  snapshot JSONB DEFAULT '{}'::jsonb,
  sent_at TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE module_feedback ENABLE ROW LEVEL SECURITY;
ALTER TABLE student_badges ENABLE ROW LEVEL SECURITY;
ALTER TABLE parent_progress_shares ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Students can insert own module feedback" ON module_feedback;
CREATE POLICY "Students can insert own module feedback" ON module_feedback
  FOR INSERT WITH CHECK (auth.uid() = student_id);

DROP POLICY IF EXISTS "Students can update own module feedback" ON module_feedback;
CREATE POLICY "Students can update own module feedback" ON module_feedback
  FOR UPDATE USING (auth.uid() = student_id);

DROP POLICY IF EXISTS "Students can read own module feedback" ON module_feedback;
CREATE POLICY "Students can read own module feedback" ON module_feedback
  FOR SELECT USING (auth.uid() = student_id);

DROP POLICY IF EXISTS "Teachers can read module feedback for their lessons" ON module_feedback;
CREATE POLICY "Teachers can read module feedback for their lessons" ON module_feedback
  FOR SELECT USING (
    EXISTS (
      SELECT 1
      FROM lessons
      WHERE lessons.id = module_feedback.lesson_id
      AND lessons.teacher_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "Students can manage own badges" ON student_badges;
CREATE POLICY "Students can manage own badges" ON student_badges
  FOR ALL USING (auth.uid() = student_id)
  WITH CHECK (auth.uid() = student_id);

DROP POLICY IF EXISTS "Students can insert own progress shares" ON parent_progress_shares;
CREATE POLICY "Students can insert own progress shares" ON parent_progress_shares
  FOR INSERT WITH CHECK (auth.uid() = student_id);

DROP POLICY IF EXISTS "Students can read own progress shares" ON parent_progress_shares;
CREATE POLICY "Students can read own progress shares" ON parent_progress_shares
  FOR SELECT USING (auth.uid() = student_id);

CREATE INDEX IF NOT EXISTS idx_module_feedback_lesson_id ON module_feedback(lesson_id);
CREATE INDEX IF NOT EXISTS idx_module_feedback_concept_name ON module_feedback(concept_name);
CREATE INDEX IF NOT EXISTS idx_student_badges_student_id ON student_badges(student_id);
CREATE INDEX IF NOT EXISTS idx_parent_progress_shares_student_id ON parent_progress_shares(student_id);


-- ==========================================
-- CRITICAL FIX: GRANT PERMISSIONS TO ANON/AUTHENTICATED
-- ==========================================

GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT ALL ON ALL TABLES IN SCHEMA public TO anon, authenticated;
GRANT ALL ON ALL ROUTINES IN SCHEMA public TO anon, authenticated;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO anon, authenticated;


