/**
 * Hindsight — Public API
 *
 * Uses the real @vectorize-io/hindsight-client SDK.
 * Requires HINDSIGHT_BASE_URL in .env.local
 *
 * Usage:
 *   import { retain, recall, reflect } from '@/lib/hindsight'
 */
export { retain, recall, reflect } from './memory-client'
export type { MemoryEntry, RecalledMemory } from './memory-client'
