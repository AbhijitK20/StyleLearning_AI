-- ===============================================
-- Style Learning Database Setup - RUN THIS FIRST
-- ===============================================
-- Execute all migration scripts in order to set up the complete database schema
-- This file consolidates the essential tables needed for Style Learning to function

-- 1. CREATE CORE TABLES (from 01-create-schema.sql)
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

CREATE TABLE IF NOT EXISTS teacher_profiles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID UNIQUE NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  department VARCHAR(100),
  subject_area VARCHAR(100),
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS learning_concepts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name VARCHAR(255) NOT NULL UNIQUE,
  description TEXT,
  category VARCHAR(100),
  created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS mastery_records (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  student_id UUID NOT NULL REFERENCES student_profiles(id) ON DELETE CASCADE,
  concept_id UUID NOT NULL REFERENCES learning_concepts(id) ON DELETE CASCADE,
  mastery_score DECIMAL(5, 2) DEFAULT 0,
  last_updated TIMESTAMP DEFAULT NOW(),
  assessment_count INT DEFAULT 0,
  checkpoints_passed INT DEFAULT 0,
  total_checkpoints INT DEFAULT 0,
  lessons_completed INT DEFAULT 0,
  total_lessons INT DEFAULT 1,
  last_activity TIMESTAMP DEFAULT NOW(),
  created_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(student_id, concept_id)
);

-- 2. CREATE CLASSES TABLE (for course/class management)
CREATE TABLE IF NOT EXISTS classes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  class_code VARCHAR(50) UNIQUE NOT NULL,
  class_name VARCHAR(255) NOT NULL,
  teacher_id UUID NOT NULL,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- 3. CREATE CLASS_STUDENTS TABLE (enrollment linking)
CREATE TABLE IF NOT EXISTS class_students (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  class_id UUID NOT NULL REFERENCES classes(id) ON DELETE CASCADE,
  student_id UUID NOT NULL REFERENCES student_profiles(id) ON DELETE CASCADE,
  enrolled_at TIMESTAMP DEFAULT NOW(),
  created_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(class_id, student_id)
);

-- 4. CREATE LESSONS TABLE (course content)
CREATE TABLE IF NOT EXISTS lessons (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title VARCHAR(255) NOT NULL,
  description TEXT,
  concept_id UUID REFERENCES learning_concepts(id) ON DELETE SET NULL,
  teacher_id UUID NOT NULL,
  class_id UUID REFERENCES classes(id) ON DELETE SET NULL,
  learning_mode VARCHAR(50),
  difficulty VARCHAR(50),
  blocks JSONB,
  published BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- 5. CREATE LESSON_PROGRESS TABLE
CREATE TABLE IF NOT EXISTS lesson_progress (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  student_id UUID NOT NULL REFERENCES student_profiles(id) ON DELETE CASCADE,
  lesson_id UUID NOT NULL REFERENCES lessons(id) ON DELETE CASCADE,
  current_block_index INT DEFAULT 0,
  completed_blocks TEXT[] DEFAULT '{}',
  checkpoint_attempts INT DEFAULT 0,
  overall_score DECIMAL(5, 2) DEFAULT 0,
  time_spent INT DEFAULT 0,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(student_id, lesson_id)
);

-- 6. CREATE PROJECTS TABLE
CREATE TABLE IF NOT EXISTS projects (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title VARCHAR(255) NOT NULL,
  description TEXT,
  class_id UUID REFERENCES classes(id) ON DELETE CASCADE,
  teacher_id UUID NOT NULL,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- 7. CREATE SUBMISSIONS TABLE
CREATE TABLE IF NOT EXISTS submissions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  student_id UUID NOT NULL REFERENCES student_profiles(id) ON DELETE CASCADE,
  project_id UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  content TEXT,
  submitted_at TIMESTAMP DEFAULT NOW(),
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(student_id, project_id)
);

-- CREATE INDICES FOR PERFORMANCE
CREATE INDEX IF NOT EXISTS idx_mastery_records_student_id ON mastery_records(student_id);
CREATE INDEX IF NOT EXISTS idx_mastery_records_last_activity ON mastery_records(last_activity DESC);
CREATE INDEX IF NOT EXISTS idx_lesson_progress_student_id ON lesson_progress(student_id);
CREATE INDEX IF NOT EXISTS idx_lesson_progress_lesson_id ON lesson_progress(lesson_id);
CREATE INDEX IF NOT EXISTS idx_class_students_student_id ON class_students(student_id);
CREATE INDEX IF NOT EXISTS idx_class_students_class_id ON class_students(class_id);
CREATE INDEX IF NOT EXISTS idx_projects_class_id ON projects(class_id);
CREATE INDEX IF NOT EXISTS idx_submissions_student_id ON submissions(student_id);
CREATE INDEX IF NOT EXISTS idx_submissions_project_id ON submissions(project_id);

-- ===============================================
-- SETUP COMPLETE
-- ===============================================
-- Your database is now configured with all essential tables.
-- The voice API (Deepgram + OpenAI) will now work without database errors.
