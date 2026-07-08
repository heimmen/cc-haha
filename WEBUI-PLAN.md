# Plan: Create Standalone Web UI from Desktop Code

## Overview

The existing `desktop/` folder contains an Electron + React + Vite app. It is already **well-abstracted** — Electron-specific features are behind a `DesktopHost` interface with a browser fallback (`browserHost.ts`). The goal is to copy it to `webui/` and adapt it to run as a pure web app served by Vite.

## Key Architecture Finding

The desktop React code has **three runtime environments** already handled:

| Runtime | How it connects | DesktopHost |
|---------|----------------|-------------|
| Electron desktop | IPC to Electron main → server | `electronHost.ts` |
| Desktop browser | Direct fetch to `localhost:3456` | `browserHost.ts` (fallback) |
| Mobile/H5 browser | Fetch to configured remote URL + token auth | `browserHost.ts` |

The `desktop/src/lib/desktopHost/index.ts` auto-detects: if `window.desktopHost` (Electron preload) exists, use Electron; otherwise use `browserHost`. In a plain web context, it already falls back to `browserHost` with graceful stubs for terminal, dialogs, window controls, etc.

## What Electron-Specific Code Exists

1. **`desktop/electron/`** — Electron main process, preload scripts, services (15 files)
2. **`desktop/src-tauri/`** — Legacy Tauri resources (icons, sidecar binaries)
3. **`desktop/src/lib/desktopHost/electronHost.ts`** — Electron IPC bridge
4. **Dependencies**: `electron`, `electron-updater`, `@xterm/xterm`, `@xterm/addon-fit`, `node-pty`, `react-shiki`
5. **Vite config**: Tauri-specific port/HMR settings, safari15 ES target
6. **index.html**: Electron-specific CSP and startup watchdog

## Files to Remove Checklist

- [ ] `webui/electron/` (entire directory)
- [ ] `webui/src-tauri/` (entire directory)
- [ ] `webui/src/lib/desktopHost/electronHost.ts` and `electronHost.test.ts`
- [ ] `webui/scripts/` — sidecar/build scripts referencing Tauri/Electron
- [ ] `webui/src/preview-agent/` — only relevant to Electron preview window
- [ ] `webui/build/` — Electron entitlements and build config

## Files to Modify Checklist

### `webui/package.json`
- [ ] Remove: `electron`, `electron-updater`, `node-pty`, `@xterm/xterm`, `@xterm/addon-fit`
- [ ] Remove: `electron-builder` devDep
- [ ] Remove: all `electron:*` scripts
- [ ] Rename: `package.name` to `claude-code-webui`
- [ ] Remove: `build` config section (electron-builder)

### `webui/vite.config.ts`
- [ ] Remove: `TAURI_DEV_HOST` env var usage
- [ ] Remove: `safari15` target (use modern targets)
- [ ] Remove: `clearScreen: false` Tauri workaround
- [ ] Change: server port from 1420 → a distinct port
- [ ] Remove: HMR host override
- [ ] Remove: `src-tauri` watch ignore

### `webui/index.html`
- [ ] Simplify CSP (remove Electron-specific connect-src)
- [ ] Remove startup watchdog script (the 8s timeout + error overlay — the server startup is different for web)
- [ ] Update lang/title

### `webui/src/main.tsx`
- [ ] Remove `runDesktopPersistenceMigrations` (or keep it — localStorage migrations are still useful)
- [ ] Keep `initializeTouchH5` (handles mobile viewport)

### `webui/src/App.tsx`
- [ ] Remove `useElectronWindowDragRegions` (not needed in browser)
- [ ] Remove native menu navigation listener

### `webui/src/lib/desktopRuntime.ts`
- [ ] The `initializeDesktopServerUrl` function already handles browser fallback with H5 auth — verify it works as-is (prefers URL from `?serverUrl=`, then localStorage, then `127.0.0.1:3456`)

## What GUI Pages Become Unavailable (Graceful)

| Feature | Web UI Behavior |
|---------|----------------|
| **Terminal** | Already shows "unavailable" — `terminalApi.isAvailable()` returns false in browser |
| **Native file dialogs** | Browser `input[type=file]` / `showDirectoryPicker` alternatives exist |
| **Window controls** | Not applicable |
| **Desktop updates** | Not applicable — no-op in `browserHost` |
| **Preview webview** | Not applicable — no-op |
| **Everything else** | Works as-is (chat, sessions, settings, MCP, workspace, etc.) |

## Project Setup Checklist

- [ ] Step 1: Create `webui/` directory structure (copy from `desktop/`, excluding Electron/Tauri files)
- [ ] Step 2: Create `webui/package.json` (stripped of Electron deps)
- [ ] Step 3: Create `webui/tsconfig.json` (copied from desktop, minor tweaks)
- [ ] Step 4: Create `webui/vite.config.ts` (pure web)
- [ ] Step 5: Create `webui/index.html` (simplified)
- [ ] Step 6: Create `webui/src/main.tsx` (simplified init)
- [ ] Step 7: Create `webui/src/App.tsx` (simplified — no drag regions, no native menu)
- [ ] Step 8: Create `webui/README.md` explaining usage
- [ ] Step 9: Update root `.gitignore` for webui build output
- [ ] Step 10: Create `webui/vitest.config.ts` (copy from `desktop/vitest.config.ts`)
- [ ] Step 11: Run `cd webui && bun install` to install dependencies
- [ ] Step 12: Run `cd webui && bun test` — all ported/adjusted tests pass
- [ ] Step 13: Run `cd webui && bun run build` — production build succeeds

## Ported Tests Checklist (copy from `desktop/`, keep as-is)

- [ ] `api/client.test.ts`
- [ ] `api/desktopUiPreferences.test.ts`
- [ ] `api/openTargets.test.ts`
- [ ] `api/sessions.test.ts`
- [ ] `api/websocket.test.ts`
- [ ] `components/browser/BrowserAddressBar.test.tsx`
- [ ] `components/browser/BrowserSurface.test.tsx`
- [ ] `components/browser/computeWebviewBounds.test.ts`
- [ ] `components/chat/AskUserQuestion.test.tsx`
- [ ] `components/chat/AssistantMessage.linkrouting.test.tsx`
- [ ] `components/chat/AssistantOutputTargetCard.test.tsx`
- [ ] `components/chat/AttachmentGallery.test.tsx`
- [ ] `components/chat/chatBlocks.test.tsx`
- [ ] `components/chat/ChatInput.test.tsx`
- [ ] `components/chat/CodeViewer.test.tsx`
- [ ] `components/chat/composerUtils.test.ts`
- [ ] `components/chat/ComputerUsePermissionModal.test.tsx`
- [ ] `components/chat/ContextUsageIndicator.test.tsx`
- [ ] `components/chat/CurrentTurnChangeCard.test.tsx`
- [ ] `components/chat/DiffViewer.test.tsx`
- [ ] `components/chat/FileSearchMenu.test.tsx`
- [ ] `components/chat/ImageGalleryModal.test.tsx`
- [ ] `components/chat/InlineImageGallery.test.tsx`
- [ ] `components/chat/InlineVideoGallery.test.tsx`
- [ ] `components/chat/LocalSlashCommandPanel.test.tsx`
- [ ] `components/chat/MermaidRenderer.integration.test.tsx`
- [ ] `components/chat/MermaidRenderer.test.tsx`
- [ ] `components/chat/MessageList.test.tsx`
- [ ] `components/chat/PlanModePermissionDialog.test.tsx`
- [ ] `components/chat/SessionTaskBar.test.tsx`
- [ ] `components/chat/StreamingIndicator.test.tsx`
- [ ] `components/chat/ThinkingBlock.test.tsx`
- [ ] `components/chat/UserMessage.test.tsx`
- [ ] `components/chat/virtualHeightCache.test.ts`
- [ ] `components/common/OpenWithMenu.test.tsx`
- [ ] `components/controls/ModelSelector.test.tsx`
- [ ] `components/controls/PermissionModeSelector.test.tsx`
- [ ] `components/ErrorBoundary.test.tsx`
- [ ] `components/layout/AppShell.test.tsx`
- [ ] `components/layout/ContentRouter.test.tsx`
- [ ] `components/layout/OpenProjectMenu.test.tsx`
- [ ] `components/layout/Sidebar.test.tsx`
- [ ] `components/layout/StartupErrorView.test.tsx`
- [ ] `components/layout/TabBar.test.tsx`
- [ ] `components/markdown/MarkdownRenderer.test.tsx`
- [ ] `components/search/GlobalSearchModal.test.tsx`
- [ ] `components/shared/Modal.test.tsx`
- [ ] `components/shared/ProjectContextChip.test.tsx`
- [ ] `components/shared/RepositoryLaunchControls.test.tsx`
- [ ] `components/skills/SkillDetail.test.tsx`
- [ ] `components/workbench/WorkbenchPanel.test.tsx`
- [ ] `components/workbench/WorkbenchPanel.webview.test.tsx`
- [ ] `components/workspace/WorkspacePanel.test.tsx`
- [ ] `components/workspace/WorkspaceFileOpenWith.test.tsx`
- [ ] `hooks/useMobileViewport.test.tsx`
- [ ] `hooks/useKeyboardShortcuts.test.tsx`
- [ ] `hooks/useScheduledTaskDesktopNotifications.test.tsx`
- [ ] `i18n/index.test.tsx`
- [ ] `lib/assistantOutputTargets.test.ts`
- [ ] `lib/composerAttachments.test.ts`
- [ ] `lib/formatMessageTimestamp.test.ts`
- [ ] `lib/formatTokenCount.test.ts`
- [ ] `lib/htmlPreviewPolicy.test.ts`
- [ ] `lib/imageCompress.test.ts`
- [ ] `lib/openWithItems.test.ts`
- [ ] `lib/openWithContextForHref.test.ts`
- [ ] `lib/sessionTitle.test.ts`
- [ ] `lib/selectionComposer.test.ts`
- [ ] `lib/__tests__/cronDescribe.test.ts`
- [ ] `lib/__tests__/providerSettingsJson.test.ts`
- [ ] `lib/trace/callCache.test.ts`
- [ ] `lib/trace/formatters.test.ts`
- [ ] `lib/trace/requestParse.test.ts`
- [ ] `lib/trace/sse.test.ts`
- [ ] `lib/traceLaunch.test.ts`
- [ ] `lib/traceViewModel.test.ts`
- [ ] `pages/ActiveSession.test.tsx`
- [ ] `pages/ActivitySettings.test.tsx`
- [ ] `pages/AdapterSettings.test.tsx`
- [ ] `pages/ComputerUseSettings.test.tsx`
- [ ] `pages/EmptySession.test.tsx`
- [ ] `pages/SettingsOutputStyle.test.tsx`
- [ ] `pages/TraceList.test.tsx`
- [ ] `pages/TraceSession.test.tsx`
- [ ] `stores/adapterStore.test.ts`
- [ ] `stores/browserPanelStore.test.ts`
- [ ] `stores/chatStore.test.ts`
- [ ] `stores/cliTaskStore.test.ts`
- [ ] `stores/hahaOAuthStore.test.ts`
- [ ] `stores/hahaOpenAIOAuthStore.test.ts`
- [ ] `stores/openTargetStore.test.ts`
- [ ] `stores/overlayStore.test.ts`
- [ ] `stores/pluginStore.test.ts`
- [ ] `stores/providerStore.test.ts`
- [ ] `stores/sessionStore.test.ts`
- [ ] `stores/settingsStore.test.ts`
- [ ] `stores/settingsStoreOutputStyle.test.ts`
- [ ] `stores/tabStore.test.ts`
- [ ] `stores/uiStore.test.ts`
- [ ] `stores/workspaceChatContextStore.test.ts`
- [ ] `stores/workspacePanelStore.test.ts`
- [ ] `theme/globals.test.ts`
- [ ] `__tests__/agentsSettings.test.tsx`
- [ ] `__tests__/diagnosticsSettings.test.tsx`
- [ ] `__tests__/generalSettings.test.tsx`
- [ ] `__tests__/mcpSettings.test.tsx`
- [ ] `__tests__/memorySettings.test.tsx`
- [ ] `__tests__/pages.test.tsx`
- [ ] `__tests__/pluginsSettings.test.tsx`
- [ ] `__tests__/skillsSettings.test.tsx`

## Adjusted Tests Checklist (modify for webui)

- [ ] `main.test.tsx` — remove persistence migration expectation, keep bootstrap/error tests
- [ ] `lib/desktopHost/contract.test.ts` — drop "prefers Electron" test, keep browserHost contract
- [ ] `lib/appZoom.test.ts` — keep CSS fallback tests, remove Electron zoom mocks
- [ ] `lib/persistenceMigrations.test.ts` — clean up Electron-related references
- [ ] `lib/desktopRuntime.test.ts` — keep browser H5 bootstrap tests as-is
- [ ] `lib/touchH5.test.ts` — keep as-is (already Electron-agnostic)

## New WebUI-Specific Tests Checklist

- [ ] `src/__tests__/webuiRuntime.test.ts` — runtime detection in plain browser
- [ ] `src/__tests__/webuiBootstrap.test.tsx` — bootstrap without Electron
- [ ] `src/__tests__/webuiAppShell.test.tsx` — AppShell without Electron hooks
- [ ] `src/__tests__/webuiBuildIntegrity.test.ts` — no Electron imports in source
- [ ] `src/__tests__/webuiApiClient.test.ts` — fetch-based API client
- [ ] `src/__tests__/webuiGlobals.test.ts` — CSS contract for webui
- [ ] `src/__tests__/webuiPages.test.tsx` — page smoke tests

---

## Tests (Reference Details)

Tests live in `webui/src/__tests__/` (new webui-specific tests) and alongside the code they test (ported/adjusted tests). Run with `cd webui && bun test`.

### A. Ported Tests (copy from `desktop/`, keep as-is)

These tests have **no Electron dependency** and verify logic that is identical in webui:

| Desktop source | Verify |
|----------------|--------|
| `api/client.test.ts` | HTTP client request/response handling |
| `api/desktopUiPreferences.test.ts` | Preference API calls |
| `api/openTargets.test.ts` | Open-target API |
| `api/sessions.test.ts` | Session CRUD API |
| `api/websocket.test.ts` | WebSocket manager (connection, reconnect, ping) |
| `components/chat/*.test.tsx` | Chat UI (AskUserQuestion, AssistantMessage, AttachmentGallery, ChatInput, CodeViewer, DiffViewer, etc.) |
| `components/common/OpenWithMenu.test.tsx` | Open-with menu |
| `components/controls/*.test.tsx` | ModelSelector, PermissionModeSelector |
| `components/ErrorBoundary.test.tsx` | Error boundary fallback |
| `components/layout/*.test.tsx` (except WindowControls) | AppShell, ContentRouter, Sidebar, TabBar, OpenProjectMenu, StartupErrorView |
| `components/markdown/MarkdownRenderer.test.tsx` | Markdown rendering |
| `components/search/GlobalSearchModal.test.tsx` | Global search |
| `components/shared/*.test.tsx` (except UpdateChecker, DirectoryPicker) | Modal, ProjectContextChip, RepositoryLaunchControls |
| `components/skills/SkillDetail.test.tsx` | Skill details |
| `components/workbench/*.test.tsx` | Workbench panel |
| `components/workspace/*.test.tsx` | Workspace panel |
| `hooks/useMobileViewport.test.tsx` | Mobile viewport detection |
| `hooks/useKeyboardShortcuts.test.tsx` | Keyboard shortcuts |
| `hooks/useScheduledTaskDesktopNotifications.test.tsx` | Scheduled task notifications |
| `i18n/index.test.tsx` | i18n |
| `lib/assistantOutputTargets.test.ts` | Output target routing |
| `lib/composerAttachments.test.ts` | Attachment composer |
| `lib/desktopRuntime.test.ts` | Browser H5 bootstrap flow (server URL, health check, token auth) |
| `lib/formatMessageTimestamp.test.ts` | Timestamp formatting |
| `lib/formatTokenCount.test.ts` | Token count formatting |
| `lib/htmlPreviewPolicy.test.ts` | HTML preview security policy |
| `lib/imageCompress.test.ts` | Image compression |
| `lib/openWithItems.test.ts` | Open-with items |
| `lib/openWithContextForHref.test.ts` | Open-with href context |
| `lib/persistenceMigrations.test.ts` | localStorage schema migrations |
| `lib/sessionTitle.test.ts` | Session title derivation |
| `lib/selectionComposer.test.ts` | Selection composition |
| `lib/touchH5.test.ts` | Touch-H5 runtime detection and iOS fixes |
| `lib/trace/*.test.ts` | Trace data formatting and parsing |
| `lib/cronDescribe.test.ts` | Cron description |
| `lib/providerSettingsJson.test.ts` | Provider settings JSON |
| `main.test.tsx` | Bootstrap entrypoint (adjusted — see below) |
| `pages/ActiveSession.test.tsx` | Active session page |
| `pages/EmptySession.test.tsx` | Empty session page |
| `pages/*Settings.test.tsx` (all settings pages except TerminalSettings) | Settings pages render correctly |
| `stores/*.test.ts` (all stores) | Zustand store logic |
| `theme/globals.test.ts` | CSS contract checks |

### B. Adjusted Tests (port from `desktop/`, modify for webui)

| Desktop source | Adjustment needed |
|----------------|-------------------|
| `main.test.tsx` | Remove `runDesktopPersistenceMigrations` expectation if removed from webui `main.tsx`. Keep bootstrap and error-surface tests. |
| `lib/desktopHost/contract.test.ts` | Drop the "prefers Electron host" test (no Electron in webui). Keep all `browserHost` contract tests (capabilities, error messages, unlisteners). |
| `lib/appZoom.test.ts` | Keep all tests — they test the CSS-based fallback which is correct for webui. Remove any `desktopHost` mocks that reference zoom capabilities. |
| `lib/persistenceMigrations.test.ts` | Remove references to `APP_ZOOM_STORAGE_KEY` migration from `electronHost` if any. Keep all localStorage migration tests. |

### C. Tests to Delete (Electron/Tauri-only, not ported)

| Desktop file | Reason | Status |
|-------------|--------|--------|
| `lib/desktopHost/electronHost.test.ts` | Tests Electron IPC bridge — not present in webui | - [ ] |
| `lib/desktopHost/contract.test.ts` → "prefers Electron" case | No Electron host in webui | - [ ] |
| `hooks/useElectronWindowDragRegions.test.tsx` | Electron window drag — not applicable | - [ ] |
| `preview-agent/*.test.ts` | Preview agent window — Electron-only feature | - [ ] |
| `__tests__/tauriCapabilities.test.ts` | Tauri permission JSON — not present in webui | - [ ] |
| `components/shared/UpdateChecker.test.tsx` | Update checker relies on `electron-updater` — no-op in browser, skip testing | - [ ] |
| `components/shared/DirectoryPicker.test.tsx` | Native directory picker via Tauri — not applicable | - [ ] |
| `components/layout/WindowControls.test.tsx` | Electron window controls — not applicable | - [ ] |
| `pages/TerminalSettings.test.tsx` | xterm + node-pty — not available in browser | - [ ] |
| `api/terminal.test.ts` | Terminal API — not available in browser | - [ ] |

### D. New WebUI-Specific Tests

These are **new test files** that verify the webui extraction is correct. They live in `webui/src/__tests__/`.

#### D1. Runtime Detection (`webui/src/__tests__/webuiRuntime.test.ts`)

Verify that in a pure browser context (no Electron preload), runtime detection falls back to `browserHost`.

- [ ] detectDesktopHostEnvironment returns null in plain browser (no `window.desktopHost`)
- [ ] getDesktopHost returns browserHost (`isDesktop === false`, `kind === 'browser'`)
- [ ] browserHost terminal returns unavailable status (`terminalApi.isAvailable()` returns `false`)
- [ ] isDesktopRuntime returns false in browser
- [ ] isBrowserH5Runtime returns true in browser without desktopHost

#### D2. Bootstrap Without Electron (`webui/src/__tests__/webuiBootstrap.test.tsx`)

Verify that the simplified `main.tsx` boots up without any Electron dependency.

- [ ] renders the app into the root element (mock App/ErrorBoundary, verify render)
- [ ] surfaces module-load failures in the root textContent (throw from loadModules)
- [ ] does not call Electron-specific APIs (spy on `window.desktopHost`, verify never accessed)
- [ ] initializes theme on boot (verify `initializeTheme` is called)

#### D3. Simplified AppShell (`webui/src/__tests__/webuiAppShell.test.tsx`)

Verify webui AppShell does not use Electron-specific hooks.

- [ ] renders without useElectronWindowDragRegions (no error about missing Electron APIs)
- [ ] handles startup and shows launching state (before server URL resolves)
- [ ] shows H5 connection view when server is unreachable (health check fails with auth required)
- [ ] renders ContentRouter after init (after mock server URL resolves)
- [ ] does not listen for native menu navigation events (no IPC subscription)

#### D4. Build Integrity (`webui/src/__tests__/webuiBuildIntegrity.test.ts`)

Verify the webui source and bundle do not contain Electron imports.

- [ ] no `electron` imports in source tree (grep across `webui/src/`)
- [ ] no `electron-updater` imports (grep across `webui/src/`)
- [ ] no `node-pty` references (grep across `webui/src/`)
- [ ] Vite build succeeds (spawn `bun run build` in webui dir)
- [ ] built bundle does not reference Electron APIs (grep `dist/` JS)

#### D5. API Client Without Electron (`webui/src/__tests__/webuiApiClient.test.ts`)

Verify the API client works in a pure fetch + Web browser environment.

- [ ] setBaseUrl and getBaseUrl work (update base URL, verify getBaseUrl returns it)
- [ ] setAuthToken adds Authorization header (set token, inspect internal state)
- [ ] api.get constructs correct URL (mock fetch, verify URL includes baseUrl + path)
- [ ] websocket manager builds correct WS URL (verify `buildSessionWebSocketUrl` produces `ws://`)
- [ ] websocket manager handles reconnection without Electron IPC (close WS, verify reconnect timer)

#### D6. CSS/Style Contract (`webui/src/__tests__/webuiGlobals.test.ts` or extend `globals.test.ts`)

- [ ] touch-H5 scoping rules still present (same as existing `globals.test.ts` checks)
- [ ] no Electron-specific CSS selectors leak (search for `data-tauri-*`, `electron-*` in CSS)
- [ ] viewport meta fallback for mobile (verify `globals.css` includes viewport-fit=cover for iOS)

#### D7. Page Smoke Tests (`webui/src/__tests__/webuiPages.test.tsx`)

Quick smoke tests that all major pages render without Electron errors. These render tests mock the API client but do NOT mock `desktopHost` — they should work unchanged because `browserHost` is the default fallback.

- [ ] Settings page renders all tabs (General, Providers, MCP, etc.)
- [ ] ScheduledTasks page renders (empty and list states)
- [ ] TraceList and TraceSession render (trace pages open without crash)
- [ ] AgentTeams page renders

### E. Test Setup

- [ ] Create `webui/vitest.config.ts` (copy from `desktop/vitest.config.ts`, no changes needed — it already uses jsdom and has no Electron-specific plugins)
- [ ] Run `cd webui && bun test` to verify the test runner works
- [ ] Run `cd webui && bun test -- --coverage` to verify coverage reporting

### Test Execution

```bash
cd webui
bun test                          # run all tests
bun test -- --run                 # single-run (no watch)
bun test src/__tests__/webuiRuntime.test.ts  # single webui-specific test file
bun run build                     # verify production build succeeds
```

## Final Verification Checklist

- [ ] `cd webui && bun test` — all tests pass (0 failures)
- [ ] `cd webui && bun run build` — Vite produces output in `webui/dist/`
- [ ] `cd webui && bun test -- --coverage` — coverage report generated
- [ ] No test file imports from `electron`, `electron-updater`, `node-pty`, `@xterm/xterm`, or `@xterm/addon-fit`
- [ ] All Electron-only tests from Section C are NOT present in `webui/`
- [ ] `cd webui && bun run dev` — Vite dev server starts without errors
- [ ] Browse to `http://localhost:<port>` — app loads and shows H5 connection view
- [ ] `cd webui && bun test` — re-run after any file changes to confirm nothing broke
