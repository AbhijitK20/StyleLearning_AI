/**
 * Hindsight Integration Test Script (Real SDK version)
 *
 * Tests the full retain → recall pipeline using the @vectorize-io/hindsight-client SDK.
 * Run with:
 *
 *   node --env-file=.env.local scripts/test-hindsight.mjs
 *
 * Prerequisites:
 *   1. .env.local has HINDSIGHT_BASE_URL set to your vectorize.io endpoint.
 *
 * The script creates a dummy student UUID, retains two memories using the SDK,
 * recalls them via the SDK's semantic search, and prints the results.
 */

import { HindsightClient } from '@vectorize-io/hindsight-client'

const BASE_URL = process.env.HINDSIGHT_BASE_URL
const API_KEY = process.env.HINDSIGHT_API_KEY

if (!BASE_URL || BASE_URL.includes('YOUR_INSTANCE_ID')) {
  console.error('❌  HINDSIGHT_BASE_URL is missing or invalid in .env.local.')
  console.error('    Please configure it with your vectorize.io endpoint.')
  process.exit(1)
}

// ── Test ─────────────────────────────────────────────────────────────────────

async function run() {
  console.log('\n🧠  Hindsight SDK Integration Test\n')

  const client = new HindsightClient({ baseUrl: BASE_URL, apiKey: API_KEY })
  
  // 1. Generate a dummy student ID to act as the "bank_id"
  const studentId = `test-student-${Date.now()}`
  console.log('1️⃣   Using test student ID as memory bank:')
  console.log(`   ✅  student_id = ${studentId}`)

  // 2. Retain two sample memories
  console.log('\n2️⃣   Retaining 2 memories...')

  const memories = [
    { role: 'Student', content: 'Can you explain photosynthesis with a diagram?' },
    { role: 'AI Tutor', content: 'Photosynthesis converts sunlight, water, and CO2 into glucose and oxygen. Plants absorb sunlight via chlorophyll.' },
  ]

  for (const m of memories) {
    const enrichedContent = `[Topic: Photosynthesis]\n${m.role}: ${m.content}`
    try {
      // @ts-ignore - Some versions of the SDK use a slightly different signature, 
      // but standard is retail(bankId, content)
      await client.retain(studentId, enrichedContent)
      console.log(`   ✅  Retained [${m.role}]: "${m.content.slice(0, 60)}..."`)
    } catch (err) {
      console.error('❌  retain failed:', err)
      process.exit(1)
    }
  }
  
  // Give the server a moment to process the embeddings
  console.log('   ⏳  Waiting for indexing...')
  await new Promise(resolve => setTimeout(resolve, 2000))

  // 3. Recall — semantic search with a related query
  console.log('\n3️⃣   Recalling memories for "how does photosynthesis work?"...')

  try {
    // @ts-ignore
    const results = await client.recall(studentId, 'how does photosynthesis work?')
    
    // Normalize response shape based on possible SDK versions
    let recalled = []
    if (typeof results === 'string') {
      recalled = [{ content: results }]
    } else if (Array.isArray(results)) {
      recalled = results.map(r => ({
        content: typeof r === 'string' ? r : (r.content ?? r.text ?? JSON.stringify(r)),
        similarity: r.score ?? r.similarity ?? 'unknown'
      }))
    } else if (results && results.memories) {
      recalled = results.memories
    } else if (results && results.result) {
      recalled = [{ content: results.result }]
    }

    console.log(`   ✅  Recalled ${recalled.length} memor${recalled.length === 1 ? 'y' : 'ies'}:`)
    recalled.forEach((r, i) => {
      console.log(`      [${i + 1}] similarity=${r.similarity}: "${String(r.content).slice(0, 70).replace(/\n/g, ' ')}..."`)
    })

    if (recalled.length === 0) {
      console.error('\n❌  FAIL: Expected at least 1 recalled memory.')
    } else {
      console.log('\n✅  ALL TESTS PASSED — Hindsight SDK is working correctly!\n')
    }
  } catch (err) {
    console.error('❌  recall failed:', err)
    process.exit(1)
  }
}

run().catch((err) => {
  console.error('\n❌  Unexpected error:', err)
  process.exit(1)
})
