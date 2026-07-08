import { afterEach, describe, expect, it } from 'vitest'
import { createDesktopHost, detectDesktopHostEnvironment, getDesktopHost } from '../lib/desktopHost'

describe('webui runtime detection', () => {
  afterEach(() => {
    Reflect.deleteProperty(window, 'desktopHost')
  })

  it('detectDesktopHostEnvironment returns null in plain browser', () => {
    expect(detectDesktopHostEnvironment()).toEqual({ electronHost: null })
  })

  it('getDesktopHost returns browserHost in plain browser', () => {
    const host = getDesktopHost()
    expect(host.isDesktop).toBe(false)
    expect(host.kind).toBe('browser')
  })

  it('browserHost terminal returns unavailable status', () => {
    const host = getDesktopHost()
    expect(host.capabilities.terminal).toBe(false)
  })

  it('createDesktopHost returns browserHost when no electronHost', () => {
    const host = createDesktopHost({ electronHost: null })
    expect(host.kind).toBe('browser')
    expect(host.isDesktop).toBe(false)
  })
})
