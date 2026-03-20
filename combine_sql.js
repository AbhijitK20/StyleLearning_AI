const fs = require('fs');
const path = require('path');

const files = [
  "01-create-schema.sql",
  "02-seed-data.sql",
  "03-additional-tables.sql",
  "04-fix-student-projects-rls.sql",
  "05-fix-infinite-recursion.sql",
  "06-disable-rls.sql",
  "07-check-enrollment-data.sql",
  "08-debug-class-project-data.sql",
  "09-fix-project-class-assignment.sql",
  "10-create-class-and-fix-projects.sql",
  "11-find-teacher-projects.sql",
  "12-search-all-projects.sql",
  "13-fix-teacher-profile.sql",
  "14-create-submissions-table.sql",
  "15-check-submission-columns.sql",
  "16-create-student-submissions.sql",
  "17-create-milestone-completions.sql",
  "18-create-polls.sql",
  "19-extend-mastery-records.sql",
  "20-populate-sample-mastery.sql",
  "21-verify-adaptive-practice.sql",
  "22-setup-adaptive-practice-complete.sql",
  "23-quick-fix-adaptive-practice.sql",
  "24-fix-rls-policies.sql",
  "25-add-unique-userid-student-profiles.sql",
  "26-create-teacher-diary-tables.sql",
  "27-fix-class-students-teacher-access.sql",
  "28-create-file-uploads-table.sql",
  "29-fix-broken-student-references.sql",
  "30-add-milestone-notes-and-feedback.sql",
  "31-create-student-soft-skills-table.sql",
  "32-mentor-features.sql"
];

let out = '';

// PREPEND AUTH.USERS SEED DATA to fix the foreign key issue!
out += `-- ==========================================\n`;
out += `-- CRITICAL FIX: INSERT INTO AUTH.USERS\n`;
out += `-- ==========================================\n`;
out += `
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
\n\n`;


for (const f of files) {
  try {
    let content = fs.readFileSync(path.join(__dirname, 'scripts', f), 'utf8');
    
    // Make CREATE TABLE idempotent
    content = content.replace(/CREATE TABLE\s+(?!IF NOT EXISTS\s+)([A-Za-z0-9_]+)/gi, 'CREATE TABLE IF NOT EXISTS $1');
    
    // Make CREATE INDEX idempotent
    content = content.replace(/CREATE INDEX\s+(?!IF NOT EXISTS\s+)([A-Za-z0-9_]+)/gi, 'CREATE INDEX IF NOT EXISTS $1');
    
    out += `-- ==========================================\n`;
    out += `-- SCRIPT: ${f}\n`;
    out += `-- ==========================================\n\n`;
    out += content + '\n\n';
    console.log(`Processed ${f}`);
  } catch (e) {
    console.error(`Failed to read ${f}:`, e.message);
  }
}

// APPEND GRANTS to fix "permission denied for table"!
out += `-- ==========================================\n`;
out += `-- CRITICAL FIX: GRANT PERMISSIONS TO ANON/AUTHENTICATED\n`;
out += `-- ==========================================\n`;
out += `
GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT ALL ON ALL TABLES IN SCHEMA public TO anon, authenticated;
GRANT ALL ON ALL ROUTINES IN SCHEMA public TO anon, authenticated;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO anon, authenticated;
\n\n`;

fs.writeFileSync(path.join(__dirname, 'all_setup_queries.sql'), out);
console.log('Successfully created idempotent all_setup_queries.sql!');
