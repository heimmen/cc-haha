import '@testing-library/jest-dom'
import { describe, expect, it } from 'vitest'

describe('webui page smoke tests', { timeout: 15000 }, () => {
  it('Error boundary component can be imported without crashing', async () => {
    const mod = await import('../components/ErrorBoundary')
    expect(mod.ErrorBoundary).toBeDefined()
  })

  it('ContentRouter can be imported without Electron errors', async () => {
    const mod = await import('../components/layout/ContentRouter')
    expect(mod.ContentRouter).toBeDefined()
  })
})
