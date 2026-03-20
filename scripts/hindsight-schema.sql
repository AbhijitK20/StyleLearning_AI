-- ==============================================================================
-- Hindsight: LLM Agent Memory via Supabase pgvector
-- Run this ONCE in your Supabase SQL Editor
-- ==============================================================================

-- 1. Enable the pgvector extension
CREATE EXTENSION IF NOT EXISTS vector;

-- 2. Create the ai_memories table
--    Stores every student AI interaction as a vector embedding so the tutor
--    can recall semantically relevant past conversations.
CREATE TABLE IF NOT EXISTS ai_memories (
  id              UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  student_id      UUID        REFERENCES student_profiles(id) ON DELETE CASCADE,
  role            TEXT        NOT NULL CHECK (role IN ('user', 'assistant')),
  content         TEXT        NOT NULL,
  embedding       vector(1536),            -- OpenAI text-embedding-3-small dimensions
  topic           TEXT,                    -- Learning concept / topic
  learning_style  TEXT,                   -- VARK style at time of interaction
  mastery_at_time DECIMAL(5, 2),          -- Student mastery % at the time
  created_at      TIMESTAMPTZ DEFAULT NOW()
);

-- 3. HNSW index for fast approximate nearest-neighbour cosine similarity search
CREATE INDEX IF NOT EXISTS ai_memories_embedding_idx
  ON ai_memories
  USING hnsw (embedding vector_cosine_ops);

-- 4. Index for fast per-student lookups
CREATE INDEX IF NOT EXISTS ai_memories_student_id_idx
  ON ai_memories (student_id);

-- 5. RPC function: semantic search for a student's relevant past memories
--    Called via supabase.rpc('match_memories', { ... })
CREATE OR REPLACE FUNCTION match_memories(
  query_embedding      vector(1536),
  student_uuid         UUID,
  match_count          INT     DEFAULT 5,
  similarity_threshold FLOAT   DEFAULT 0.2
)
RETURNS TABLE (
  id              UUID,
  content         TEXT,
  role            TEXT,
  topic           TEXT,
  learning_style  TEXT,
  mastery_at_time DECIMAL,
  similarity      FLOAT,
  created_at      TIMESTAMPTZ
)
LANGUAGE SQL STABLE AS $$
  SELECT
    m.id,
    m.content,
    m.role,
    m.topic,
    m.learning_style,
    m.mastery_at_time,
    1 - (m.embedding <=> query_embedding) AS similarity,
    m.created_at
  FROM ai_memories m
  WHERE
    m.student_id = student_uuid
    AND 1 - (m.embedding <=> query_embedding) > similarity_threshold
  ORDER BY m.embedding <=> query_embedding
  LIMIT match_count;
$$;

-- ==============================================================================
-- Optional: Row Level Security
-- Enable if you want users to only access their own memories
-- ==============================================================================
-- ALTER TABLE ai_memories ENABLE ROW LEVEL SECURITY;
-- CREATE POLICY "Students can read own memories"
--   ON ai_memories FOR SELECT
--   USING (student_id IN (
--     SELECT id FROM student_profiles WHERE user_id = auth.uid()
--   ));
