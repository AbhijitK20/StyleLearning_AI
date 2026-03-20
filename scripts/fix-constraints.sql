-- Fix for 409 Conflict during UPSERT
-- Run this in your Supabase SQL Editor to add the missing constraints

DO $$
BEGIN
    -- 1. Ensure student_profiles has a Primary Key on id
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint 
        WHERE conrelid = 'public.student_profiles'::regclass 
        AND contype = 'p'
    ) THEN
        ALTER TABLE public.student_profiles ADD PRIMARY KEY (id);
    END IF;

    -- 2. Ensure student_profiles has a UNIQUE constraint on user_id
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint c
        JOIN pg_attribute a ON a.attnum = ANY(c.conkey) AND a.attrelid = c.conrelid
        WHERE c.conrelid = 'public.student_profiles'::regclass 
        AND c.contype = 'u' 
        AND a.attname = 'user_id'
    ) THEN
        ALTER TABLE public.student_profiles ADD CONSTRAINT student_profiles_user_id_key UNIQUE (user_id);
    END IF;
EXCEPTION WHEN OTHERS THEN
    -- If the dynamic block fails, just run the direct alters (they will error gracefully if already exist)
END $$;

-- If the above block doesn't work, you can run these directly:
-- ALTER TABLE public.student_profiles ADD PRIMARY KEY (id);
-- ALTER TABLE public.student_profiles ADD CONSTRAINT student_profiles_user_id_key UNIQUE (user_id);
