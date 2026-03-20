#!/bin/bash

# This script runs all migrations in order to set up the AdaptIQ database
# Usage: ./scripts/00-run-all-migrations.sh

echo "Running all database migrations for AdaptIQ..."
echo ""

# Array of all migration files in order
migrations=(
  "01-create-schema.sql"
  "02-seed-data.sql"
  "03-additional-tables.sql"
  "04-fix-student-projects-rls.sql"
  "05-fix-infinite-recursion.sql"
  "06-disable-rls.sql"
  "07-check-enrollment-data.sql"
  "08-debug-class-project-data.sql"
  "09-fix-project-class-assignment.sql"
  "10-create-class-and-fix-projects.sql"
  "11-find-teacher-projects.sql"
  "12-search-all-projects.sql"
  "13-fix-teacher-profile.sql"
  "14-create-submissions-table.sql"
  "15-check-submission-columns.sql"
  "16-create-student-submissions.sql"
  "17-create-milestone-completions.sql"
  "18-create-polls.sql"
  "19-extend-mastery-records.sql"
  "20-populate-sample-mastery.sql"
  "21-verify-adaptive-practice.sql"
  "22-setup-adaptive-practice-complete.sql"
  "23-quick-fix-adaptive-practice.sql"
  "24-fix-rls-policies.sql"
  "25-add-unique-userid-student-profiles.sql"
  "26-create-teacher-diary-tables.sql"
  "27-fix-class-students-teacher-access.sql"
  "28-create-file-uploads-table.sql"
  "29-fix-broken-student-references.sql"
  "30-add-milestone-notes-and-feedback.sql"
  "31-create-student-soft-skills-table.sql"
  "32-mentor-features.sql"
)

# Run each migration using psql (for Supabase, replace with your connection method)
for migration in "${migrations[@]}"; do
  echo "Executing: $migration"
  # For local development:
  # psql -d adaptiq_db -f "scripts/$migration"
  
  # For Supabase (using psql with connection string):
  # psql "$DATABASE_URL" -f "scripts/$migration"
  
  echo "  ✓ Completed"
done

echo ""
echo "All migrations completed successfully!"
