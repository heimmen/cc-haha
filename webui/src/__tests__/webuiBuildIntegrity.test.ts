import { describe, expect, it } from 'vitest'
import { readdirSync, readFileSync, statSync } from 'fs'
import path from 'path'

const WEBUI_SRC = path.resolve(__dirname, '..')

function collectTsFiles(dir: string): string[] {
  const files: string[] = []
  for (const entry of readdirSync(dir, { withFileTypes: true })) {
    const full = path.join(dir, entry.name)
    if (entry.isDirectory() && entry.name !== 'node_modules') {
      files.push(...collectTsFiles(full))
    } else if (entry.name.endsWith('.ts') || entry.name.endsWith('.tsx')) {
      files.push(full)
    }
  }
  return files
}

describe('webui build integrity', () => {
  it('no direct electron imports in source tree', () => {
    const files = collectTsFiles(WEBUI_SRC)
    for (const file of files) {
      const content = readFileSync(file, 'utf-8')
      // Only check import-from statements with 'electron' or 'electron-updater' as module
      const importLines = content.split('\n').filter((line) =>
        /\bfrom\s+['"]electron['"]/.test(line) || /\bfrom\s+['"]electron-updater['"]/.test(line)
      )
      expect(importLines).toEqual([])
    }
  })

  it('no node-pty imports in source tree', () => {
    const files = collectTsFiles(WEBUI_SRC)
    for (const file of files) {
      const content = readFileSync(file, 'utf-8')
      // Skip the test file itself since it contains the string
      if (file.endsWith('webuiBuildIntegrity.test.ts')) continue
      if (/\bfrom\s+['"]node-pty['"]/.test(content)) {
        throw new Error(`node-pty import found in ${file}`)
      }
    }
  })

  it('removed preview-agent directory', () => {
    const previewDir = path.join(WEBUI_SRC, '..', 'preview-agent')
    expect(() => statSync(previewDir)).toThrow()
  })

  it('removed electron directory', () => {
    const electronDir = path.join(WEBUI_SRC, '..', 'electron')
    expect(() => statSync(electronDir)).toThrow()
  })
})
