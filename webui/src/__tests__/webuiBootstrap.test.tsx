import React from 'react'
import '@testing-library/jest-dom'
import { afterEach, describe, expect, it, vi } from 'vitest'
import { act, screen } from '@testing-library/react'

vi.mock('../theme/globals.css', () => ({}))

vi.mock('../App', () => ({
  App: () => <div>WebUI App</div>,
}))

vi.mock('../components/ErrorBoundary', () => ({
  ErrorBoundary: ({ children }: { children: React.ReactNode }) => <>{children}</>,
}))

vi.mock('../lib/diagnosticsCapture', () => ({
  installClientDiagnosticsCapture: vi.fn(),
}))

vi.mock('../stores/uiStore', () => ({
  initializeTheme: vi.fn(),
}))

describe('webui bootstrap without Electron', () => {
  afterEach(() => {
    document.body.innerHTML = ''
    delete window.__CC_HAHA_BOOTSTRAPPED__
  })

  it('renders the app into the root element', async () => {
    document.body.innerHTML = '<div id="root"></div>'

    const { bootstrapWebUIApp } = await import('../main')

    await act(async () => {
      await bootstrapWebUIApp()
    })

    expect(await screen.findByText('WebUI App')).toBeInTheDocument()
    expect(window.__CC_HAHA_BOOTSTRAPPED__).toBe(true)
  })

  it('surfaces module-load failures in the root textContent', async () => {
    const { bootstrapWebUIApp } = await import('../main')
    const root = document.createElement('div')

    await bootstrapWebUIApp(root, async () => {
      throw new Error('module load failed')
    })

    expect(root.textContent).toBe('module load failed')
  })

  it('does not reference Electron-specific APIs', async () => {
    const originalDesktopHost = window.desktopHost
    Reflect.deleteProperty(window, 'desktopHost')

    document.body.innerHTML = '<div id="root"></div>'

    const { bootstrapWebUIApp } = await import('../main')

    await act(async () => {
      await bootstrapWebUIApp()
    })

    expect(window.__CC_HAHA_BOOTSTRAPPED__).toBe(true)

    if (typeof originalDesktopHost === 'undefined') {
      Reflect.deleteProperty(window, 'desktopHost')
    } else {
      window.desktopHost = originalDesktopHost
    }
  })
})
