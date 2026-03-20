/**
 * Hindsight: Memory Client (Real SDK)
 *
 * Uses @vectorize-io/hindsight-client to provide LLM agent memory.
 * All embedding, storage, and retrieval is handled by the Hindsight server.
 *
 * Three core operations:
 *   retain()  — store a new memory (user message or AI response)
 *   recall()  — semantic search for relevant past memories
 *   reflect() — format recalled memories as LLM context string
 *
 * Environment variables required (add to .env.local):
 *   HINDSIGHT_BASE_URL  — your Hindsight cloud or Docker API endpoint
 *                         e.g. https://your-id.hindsight.vectorize.io
 *                              or http://localhost:8888
 */

import { HindsightClient } from '@vectorize-io/hindsight-client'

// ─── Types ────────────────────────────────────────────────────────────────────

export interface MemoryEntry {
  /** UUID from student_profiles.id — used as the Hindsight bank_id */
  studentId: string
  /** Who said this — the student or the AI */
  role: 'user' | 'assistant'
  /** The raw message content */
  content: string
  /** Current learning topic / concept */
  topic?: string
  /** VARK learning style active during this interaction */
  learningStyle?: string
  /** Student mastery % at the time */
  masteryAtTime?: number
}

export interface RecalledMemory {
  content: string
  role?: string
  topic?: string
  similarity?: number
}

// ─── Singleton Client ─────────────────────────────────────────────────────────

let _client: HindsightClient | null = null

function getClient(): HindsightClient | null {
  const baseUrl = process.env.HINDSIGHT_BASE_URL
  const apiKey = process.env.HINDSIGHT_API_KEY

  if (!baseUrl) {
    console.warn('[Hindsight] HINDSIGHT_BASE_URL is not set — memory disabled')
    return null
  }
  if (!_client) {
    _client = new HindsightClient({ baseUrl, apiKey })
  }
  return _client
}

// ─── Core Operations ──────────────────────────────────────────────────────────

/**
 * RETAIN — Store a message in Hindsight memory.
 *
 * Each student has their own memory bank (bank_id = studentId).
 * The Hindsight server handles embedding, entity extraction, and storage.
 *
 * Fire-and-forget: call with `.catch(console.error)` to avoid blocking.
 */
export async function retain(entry: MemoryEntry): Promise<void> {
  const client = getClient()
  if (!client) return

  // Build a rich content string so Hindsight extracts all relevant facts
  const roleLabel = entry.role === 'user' ? 'Student' : 'AI Tutor'
  const contextParts: string[] = []
  if (entry.topic) contextParts.push(`Topic: ${entry.topic}`)
  if (entry.learningStyle) contextParts.push(`Learning style: ${entry.learningStyle}`)
  if (entry.masteryAtTime != null) contextParts.push(`Mastery: ${entry.masteryAtTime}%`)

  const enrichedContent = contextParts.length > 0
    ? `[${contextParts.join(' | ')}]\n${roleLabel}: ${entry.content}`
    : `${roleLabel}: ${entry.content}`

  try {
    await (client as any).retain(entry.studentId, enrichedContent)
  } catch (error) {
    console.error('[Hindsight] retain() failed:', error)
  }
}

/**
 * RECALL — Retrieve relevant past memories for a student.
 *
 * Hindsight runs 4 retrieval strategies in parallel:
 *   Semantic (vector), Keyword (BM25), Graph, Temporal
 * Results are ranked using reciprocal rank fusion.
 *
 * @param studentId  UUID used as the bank_id
 * @param query      Current student question / topic
 * @returns          Array of recalled memory snippets
 */
export async function recall(
  studentId: string,
  query: string,
): Promise<RecalledMemory[]> {
  const client = getClient()
  if (!client) return []

  try {
    const results = await (client as any).recall(studentId, query)

    // Normalize SDK result to our interface (shape may vary by SDK version)
    if (!results) return []
    if (typeof results === 'string') {
      return [{ content: results }]
    }
    if (Array.isArray(results)) {
      return results.map((r: any) => ({
        content: typeof r === 'string' ? r : (r.content ?? r.text ?? JSON.stringify(r)),
        role: r.role,
        topic: r.topic,
        similarity: r.score ?? r.similarity,
      }))
    }
    // Some SDK versions return { memories: [...] } or { result: "..." }
    if (results.memories) return recall(studentId, query)
    if (results.result) return [{ content: results.result }]

    return []
  } catch (error) {
    console.error('[Hindsight] recall() failed:', error)
    return []
  }
}

/**
 * REFLECT — Format recalled memories into a compact LLM context string.
 *
 * This string is appended to the AI's system prompt so it "remembers"
 * this student's history. Returns '' if no memories (safe to concatenate).
 */
export function reflect(memories: RecalledMemory[]): string {
  if (memories.length === 0) return ''

  const lines = memories.map((m) => {
    const preview = m.content.slice(0, 300).replace(/\n+/g, ' ')
    return `  • ${preview}`
  })

  return [
    '',
    '--- STUDENT MEMORY (Hindsight — past interactions) ---',
    ...lines,
    '--- END MEMORY ---',
  ].join('\n')
}
