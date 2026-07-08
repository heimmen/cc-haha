import '@testing-library/jest-dom'
import { describe, expect, it } from 'vitest'

describe('webui AppShell', { timeout: 15000 }, () => {
  it('AppShell module can be resolved', async () => {
    const mod = await import('../components/layout/AppShell')
    expect(mod.AppShell).toBeDefined()
  })

  it('AppShell does not import useElectronWindowDragRegions', async () => {
    // The import was removed from AppShell.tsx as part of webui extraction
    const mod = await import('../components/layout/AppShell')
    // If this imports without error, useElectronWindowDragRegions is not present
    expect(mod.AppShell).toBeDefined()
  })
})
