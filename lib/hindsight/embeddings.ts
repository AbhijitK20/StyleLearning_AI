/**
 * Hindsight: Embeddings Utility
 * Uses OpenAI text-embedding-3-small to convert text to vector embeddings.
 * These vectors are stored in Supabase (pgvector) and used for semantic recall.
 */

import OpenAI from 'openai'

// Re-use OpenAI client (falls back gracefully if key is missing)
function getEmbeddingClient(): OpenAI | null {
  if (!process.env.OPENAI_API_KEY) {
    console.warn('[Hindsight] OPENAI_API_KEY is not set — embeddings disabled')
    return null
  }
  // Always use OpenAI for embeddings even if Groq is preferred for chat,
  // because Groq does not provide an embeddings API.
  return new OpenAI({ apiKey: process.env.OPENAI_API_KEY })
}

/**
 * Generate a 1536-dimension embedding vector for the given text.
 * Uses `text-embedding-3-small` which is fast and cost-effective.
 *
 * @param text  The text to embed (truncated to 8000 chars for safety)
 * @returns     A float32 array of length 1536, or null on failure
 */
export async function embed(text: string): Promise<number[] | null> {
  const client = getEmbeddingClient()
  if (!client) return null

  try {
    const response = await client.embeddings.create({
      model: 'text-embedding-3-small',
      input: text.slice(0, 8000), // Stay well within token limits
    })
    return response.data[0].embedding
  } catch (error) {
    console.error('[Hindsight] Embedding generation failed:', error)
    return null
  }
}
