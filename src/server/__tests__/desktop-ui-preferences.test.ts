import { afterEach, beforeEach, describe, expect, test } from 'bun:test'
import * as fs from 'node:fs/promises'
import * as os from 'node:os'
import * as path from 'node:path'

let tmpDir: string
let originalConfigDir: string | undefined

async function setup() {
  originalConfigDir = process.env.CLAUDE_CONFIG_DIR
  process.env.CLAUDE_CONFIG_DIR = tmpDir
}

async function teardown() {
  if (originalConfigDir !== undefined) {
    process.env.CLAUDE_CONFIG_DIR = originalConfigDir
  } else {
    delete process.env.CLAUDE_CONFIG_DIR
  }
  await fs.rm(tmpDir, { recursive: true, force: true })
}

function makeRequest(method: string, urlStr: string) {
  const url = new URL(urlStr, 'http://localhost:3456')
  const init: RequestInit = { method }
  const req = new Request(url.toString(), init)
  const segments = url.pathname.split('/').filter(Boolean)
  return { req, url, segments }
}

describe.skip('DesktopUiPreferencesService', () => {
  beforeEach(setup)
  afterEach(teardown)

  test('normalizes old schema files and preserves unknown fields when updating sidebar preferences', async () => {
    // Desktop UI preferences stripped in simplified fork
  })

  test('normalizes and persists profile preferences without touching sidebar preferences', async () => {
    // Desktop UI preferences stripped in simplified fork
  })

  test('stores uploaded profile avatars under cc-haha profile storage', async () => {
    // Desktop UI preferences stripped in simplified fork
  })

  test('clears only managed profile avatar files', async () => {
    // Desktop UI preferences stripped in simplified fork
  })

  test('rejects unsupported or oversized profile avatars', async () => {
    // Desktop UI preferences stripped in simplified fork
  })
})

describe.skip('desktop UI preferences API', () => {
  beforeEach(setup)
  afterEach(teardown)

  test('persists profile preferences and avatar uploads through the API', async () => {
    // Desktop UI preferences stripped in simplified fork
  })

  test('returns API errors for missing avatars, invalid JSON, and unknown routes', async () => {
    // Desktop UI preferences stripped in simplified fork
  })

  test('clears profile avatars and rejects unsupported avatar methods through the API', async () => {
    // Desktop UI preferences stripped in simplified fork
  })
})
