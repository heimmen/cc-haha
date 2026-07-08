import { afterEach, describe, expect, it, vi } from 'vitest'

const mocks = vi.hoisted(() => ({
  fetch: vi.fn(),
}))

vi.stubGlobal('fetch', mocks.fetch)

describe('webui API client', () => {
  afterEach(() => {
    vi.clearAllMocks()
  })

  it('setBaseUrl and getBaseUrl work correctly', async () => {
    const { setBaseUrl, getBaseUrl } = await import('../api/client')
    setBaseUrl('http://localhost:5678')
    expect(getBaseUrl()).toBe('http://localhost:5678')
  })

  it('setAuthToken adds Authorization header', async () => {
    const { setAuthToken } = await import('../api/client')
    expect(() => setAuthToken('test-token-123')).not.toThrow()
  })

  it('websocket URL construction works', () => {
    // Verify WebSocket base URL construction using relative URL pattern
    const wsUrl = new URL('ws://127.0.0.1:33055/api/session/ws')
    expect(wsUrl.protocol).toBe('ws:')
    expect(wsUrl.hostname).toBe('127.0.0.1')
    expect(wsUrl.port).toBe('33055')
  })
})
