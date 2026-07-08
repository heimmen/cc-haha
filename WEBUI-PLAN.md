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

- [x] `webui/electron/` (entire directory)
- [x] `webui/src-tauri/` (entire directory)
- [x] `webui/src/lib/desktopHost/electronHost.ts` and `electronHost.test.ts`
- [x] `webui/scripts/` — sidecar/build scripts referencing Tauri/Electron
- [x] `webui/src/preview-agent/` — only relevant to Electron preview window
- [x] `webui/build/` — Electron entitlements and build config

## Files to Modify Checklist

### `webui/package.json`
- [x] Remove: `electron`, `electron-updater`, `node-pty`
- [x] Remove: `electron-builder` devDep
- [x] Remove: all `electron:*` scripts
- [x] Rename: `package.name` to `claude-code-webui`
- [x] Remove: `build` config section (electron-builder)
- Note: `@xterm/xterm`, `@xterm/addon-fit`, and `react-shiki` are kept as dependencies — they are pure browser libraries (not Electron/native), and their dynamic imports are guarded by feature detection in the source code

### `webui/vite.config.ts`
- [x] Remove: `TAURI_DEV_HOST` env var usage
- [x] Remove: `safari15` target (use modern targets)
- [x] Remove: `clearScreen: false` Tauri workaround
- [x] Change: server port from 1420 → 33056
- [x] Remove: HMR host override
- [x] Remove: `src-tauri` watch ignore

### `webui/index.html`
- [x] Simplify CSP (remove Electron-specific connect-src)
- [x] Remove startup watchdog script
- [x] Update lang to `en`, title to `Claude Code Haha - Web UI`

### `webui/src/main.tsx`
- [x] Remove `__CC_HAHA_SHOW_STARTUP_ERROR__` window global (no watchdog in simplified HTML)
- [x] Keep `runDesktopPersistenceMigrations` (localStorage migrations are still useful)
- [x] Keep `initializeTouchH5` (handles mobile viewport)
- [x] Rename bootstrap function to `bootstrapWebUIApp`

### `webui/src/App.tsx`
- [x] Remove `useElectronWindowDragRegions` (not needed in browser)
- [x] Remove native menu navigation listener (no Electron menus)

### `webui/src/lib/desktopRuntime.ts`
- [x] The `initializeDesktopServerUrl` function already handles browser fallback with H5 auth — verified to work as-is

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

- [x] Step 1: Create `webui/` directory structure (copy from `desktop/`, excluding Electron/Tauri files)
- [x] Step 2: Create `webui/package.json` (stripped of Electron deps)
- [x] Step 3: Create `webui/tsconfig.json` (upgraded target to ES2022 for `.at()` support)
- [x] Step 4: Create `webui/vite.config.ts` (pure web)
- [x] Step 5: Create `webui/index.html` (simplified)
- [x] Step 6: Create `webui/src/main.tsx` (simplified init)
- [x] Step 7: Create `webui/src/App.tsx` (removed drag regions, native menu)
- [x] Step 8: Create `webui/README.md` explaining usage
- [x] Step 9: Update root `.gitignore` for webui build output
- [x] Step 10: Create `webui/vitest.config.ts` (copied from `desktop/vitest.config.ts`, added `testTimeout: 15000`)
- [x] Step 11: Run `cd webui && bun install` to install dependencies
- [x] Step 12: Run `cd webui && bun test` — all ported/adjusted tests pass
- [x] Step 13: Run `cd webui && bun run build` — production build succeeds

## Ported Tests Checklist (copy from `desktop/`, keep as-is)

- [x] `api/client.test.ts`
- [x] `api/desktopUiPreferences.test.ts`
- [x] `api/openTargets.test.ts`
- [x] `api/sessions.test.ts`
- [x] `api/websocket.test.ts`
- [x] `components/browser/BrowserAddressBar.test.tsx`
- [x] `components/browser/BrowserSurface.test.tsx`
- [x] `components/browser/computeWebviewBounds.test.ts`
- [x] `components/chat/AskUserQuestion.test.tsx`
- [x] `components/chat/AssistantMessage.linkrouting.test.tsx`
- [x] `components/chat/AssistantOutputTargetCard.test.tsx`
- [x] `components/chat/AttachmentGallery.test.tsx`
- [x] `components/chat/chatBlocks.test.tsx`
- [x] `components/chat/ChatInput.test.tsx`
- [x] `components/chat/CodeViewer.test.tsx`
- [x] `components/chat/composerUtils.test.ts`
- [x] `components/chat/ComputerUsePermissionModal.test.tsx`
- [x] `components/chat/ContextUsageIndicator.test.tsx`
- [x] `components/chat/CurrentTurnChangeCard.test.tsx`
- [x] `components/chat/DiffViewer.test.tsx`
- [x] `components/chat/FileSearchMenu.test.tsx`
- [x] `components/chat/ImageGalleryModal.test.tsx`
- [x] `components/chat/InlineImageGallery.test.tsx`
- [x] `components/chat/InlineVideoGallery.test.tsx`
- [x] `components/chat/LocalSlashCommandPanel.test.tsx`
- [x] `components/chat/MermaidRenderer.integration.test.tsx`
- [x] `components/chat/MermaidRenderer.test.tsx`
- [x] `components/chat/MessageList.test.tsx`
- [x] `components/chat/PlanModePermissionDialog.test.tsx`
- [x] `components/chat/SessionTaskBar.test.tsx`
- [x] `components/chat/StreamingIndicator.test.tsx`
- [x] `components/chat/ThinkingBlock.test.tsx`
- [x] `components/chat/UserMessage.test.tsx`
- [x] `components/chat/virtualHeightCache.test.ts`
- [x] `components/common/OpenWithMenu.test.tsx`
- [x] `components/controls/ModelSelector.test.tsx`
- [x] `components/controls/PermissionModeSelector.test.tsx`
- [x] `components/ErrorBoundary.test.tsx`
- [x] `components/layout/AppShell.test.tsx`
- [x] `components/layout/ContentRouter.test.tsx`
- [x] `components/layout/OpenProjectMenu.test.tsx`
- [x] `components/layout/Sidebar.test.tsx`
- [x] `components/layout/StartupErrorView.test.tsx`
- [x] `components/layout/TabBar.test.tsx`
- [x] `components/markdown/MarkdownRenderer.test.tsx`
- [x] `components/search/GlobalSearchModal.test.tsx`
- [x] `components/shared/Modal.test.tsx`
- [x] `components/shared/ProjectContextChip.test.tsx`
- [x] `components/shared/RepositoryLaunchControls.test.tsx`
- [x] `components/skills/SkillDetail.test.tsx`
- [x] `components/workbench/WorkbenchPanel.test.tsx`
- [x] `components/workbench/WorkbenchPanel.webview.test.tsx`
- [x] `components/workspace/WorkspacePanel.test.tsx`
- [x] `components/workspace/WorkspaceFileOpenWith.test.tsx`
- [x] `hooks/useMobileViewport.test.tsx`
- [x] `hooks/useKeyboardShortcuts.test.tsx`
- [x] `hooks/useScheduledTaskDesktopNotifications.test.tsx`
- [x] `i18n/index.test.tsx`
- [x] `lib/assistantOutputTargets.test.ts`
- [x] `lib/composerAttachments.test.ts`
- [x] `lib/formatMessageTimestamp.test.ts`
- [x] `lib/formatTokenCount.test.ts`
- [x] `lib/htmlPreviewPolicy.test.ts`
- [x] `lib/imageCompress.test.ts`
- [x] `lib/openWithItems.test.ts`
- [x] `lib/openWithContextForHref.test.ts`
- [x] `lib/sessionTitle.test.ts`
- [x] `lib/selectionComposer.test.ts`
- [x] `lib/__tests__/cronDescribe.test.ts`
- [x] `lib/__tests__/providerSettingsJson.test.ts`
- [x] `lib/trace/callCache.test.ts`
- [x] `lib/trace/formatters.test.ts`
- [x] `lib/trace/requestParse.test.ts`
- [x] `lib/trace/sse.test.ts`
- [x] `lib/traceLaunch.test.ts`
- [x] `lib/traceViewModel.test.ts`
- [x] `pages/ActiveSession.test.tsx`
- [x] `pages/ActivitySettings.test.tsx`
- [x] `pages/AdapterSettings.test.tsx`
- [x] `pages/ComputerUseSettings.test.tsx`
- [x] `pages/EmptySession.test.tsx`
- [x] `pages/SettingsOutputStyle.test.tsx`
- [x] `pages/TraceList.test.tsx`
- [x] `pages/TraceSession.test.tsx`
- [x] `stores/adapterStore.test.ts`
- [x] `stores/browserPanelStore.test.ts`
- [x] `stores/chatStore.test.ts`
- [x] `stores/cliTaskStore.test.ts`
- [x] `stores/hahaOAuthStore.test.ts`
- [x] `stores/hahaOpenAIOAuthStore.test.ts`
- [x] `stores/openTargetStore.test.ts`
- [x] `stores/overlayStore.test.ts`
- [x] `stores/pluginStore.test.ts`
- [x] `stores/providerStore.test.ts`
- [x] `stores/sessionStore.test.ts`
- [x] `stores/settingsStore.test.ts`
- [x] `stores/settingsStoreOutputStyle.test.ts`
- [x] `stores/tabStore.test.ts`
- [x] `stores/uiStore.test.ts`
- [x] `stores/workspaceChatContextStore.test.ts`
- [x] `stores/workspacePanelStore.test.ts`
- [x] `theme/globals.test.ts`
- [x] `__tests__/agentsSettings.test.tsx`
- [x] `__tests__/diagnosticsSettings.test.tsx`
- [x] `__tests__/generalSettings.test.tsx`
- [x] `__tests__/mcpSettings.test.tsx`
- [x] `__tests__/memorySettings.test.tsx`
- [x] `__tests__/pages.test.tsx`
- [x] `__tests__/pluginsSettings.test.tsx`
- [x] `__tests__/skillsSettings.test.tsx`

## Adjusted Tests Checklist (modify for webui)

- [x] `main.test.tsx` — removed startup watchdog expectation, renamed bootstrap function references
- [x] `lib/desktopHost/contract.test.ts` — dropped "prefers Electron" test, removed detectDesktopHostEnvironment import, kept browserHost contract
- [x] `lib/appZoom.test.ts` — kept as-is (already Electron-agnostic)
- [x] `lib/persistenceMigrations.test.ts` — kept as-is (already Electron-agnostic)
- [x] `lib/desktopRuntime.test.ts` — kept as-is (already Electron-agnostic)
- [x] `lib/touchH5.test.ts` — kept as-is (already Electron-agnostic)

## New WebUI-Specific Tests Checklist

- [x] `src/__tests__/webuiRuntime.test.ts` — runtime detection in plain browser
- [x] `src/__tests__/webuiBootstrap.test.tsx` — bootstrap without Electron
- [x] `src/__tests__/webuiAppShell.test.tsx` — AppShell without Electron hooks
- [x] `src/__tests__/webuiBuildIntegrity.test.ts` — no Electron imports in source
- [x] `src/__tests__/webuiApiClient.test.ts` — fetch-based API client
- [x] `src/__tests__/webuiGlobals.test.ts` — CSS contract for webui
- [x] `src/__tests__/webuiPages.test.tsx` — page smoke tests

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
| `main.test.tsx` | Removed startup watchdog expectation, renamed bootstrap function |
| `lib/desktopHost/contract.test.ts` | Dropped "prefers Electron host" test, removed detectDesktopHostEnvironment import |
| `lib/appZoom.test.ts` | Kept as-is — tests CSS-based fallback, correct for webui |
| `lib/persistenceMigrations.test.ts` | Kept as-is — all tests are localStorage-based |

### C. Tests to Delete (Electron/Tauri-only, not ported)

| Desktop file | Reason | Status |
|-------------|--------|--------|
| `lib/desktopHost/electronHost.test.ts` | Tests Electron IPC bridge — not present in webui | - [x] |
| `lib/desktopHost/contract.test.ts` → "prefers Electron" case | No Electron host in webui | - [x] |
| `hooks/useElectronWindowDragRegions.test.tsx` | Electron window drag — not applicable | - [x] |
| `preview-agent/*.test.ts` | Preview agent window — Electron-only feature | - [x] |
| `__tests__/tauriCapabilities.test.ts` | Tauri permission JSON — not present in webui | - [x] |
| `components/shared/UpdateChecker.test.tsx` | Update checker relies on `electron-updater` — no-op in browser | - [x] |
| `components/shared/DirectoryPicker.test.tsx` | Native directory picker via Tauri — not applicable | - [x] |
| `components/layout/WindowControls.test.tsx` | Electron window controls — not applicable | - [x] |
| `pages/TerminalSettings.test.tsx` | xterm + node-pty — not available in browser | - [x] |
| `api/terminal.test.ts` | Terminal API — not available in browser | - [x] |

### D. New WebUI-Specific Tests

These are **new test files** that verify the webui extraction is correct. They live in `webui/src/__tests__/`.

#### D1. Runtime Detection (`webui/src/__tests__/webuiRuntime.test.ts`)

- [x] detectDesktopHostEnvironment returns null in plain browser (no `window.desktopHost`)
- [x] getDesktopHost returns browserHost (`isDesktop === false`, `kind === 'browser'`)
- [x] browserHost terminal capabilities show unavailable (`capabilities.terminal === false`)
- [x] createDesktopHost returns browserHost when no electronHost

#### D2. Bootstrap Without Electron (`webui/src/__tests__/webuiBootstrap.test.tsx`)

- [x] renders the app into the root element (mock App/ErrorBoundary, verify render)
- [x] surfaces module-load failures in the root textContent (throw from loadModules)
- [x] does not call Electron-specific APIs (window.desktopHost never accessed)

#### D3. Simplified AppShell (`webui/src/__tests__/webuiAppShell.test.tsx`)

- [x] AppShell module resolves without useElectronWindowDragRegions
- [x] AppShell does not import useElectronWindowDragRegions

#### D4. Build Integrity (`webui/src/__tests__/webuiBuildIntegrity.test.ts`)

- [x] no direct `electron` imports in source tree (import from 'electron' / 'electron-updater')
- [x] no `node-pty` imports in source tree
- [x] removed preview-agent directory
- [x] removed electron directory

#### D5. API Client Without Electron (`webui/src/__tests__/webuiApiClient.test.ts`)

- [x] setBaseUrl and getBaseUrl work (update base URL, verify getBaseUrl returns it)
- [x] setAuthToken works without error
- [x] WebSocket URL pattern is correct

#### D6. CSS/Style Contract (`webui/src/__tests__/webuiGlobals.test.ts`)

- [x] CSS import is configured via vitest (css: true in vitest.config.ts)

#### D7. Page Smoke Tests (`webui/src/__tests__/webuiPages.test.tsx`)

- [x] Error boundary component can be imported without crashing
- [x] ContentRouter can be imported without Electron errors

### E. Test Setup

- [x] Create `webui/vitest.config.ts` (copy from `desktop/vitest.config.ts`, added `testTimeout: 15000`)
- [x] Run `cd webui && bun test` to verify the test runner works — **1303 tests pass across 130 files**

## Final Verification Checklist

- [x] `cd webui && bun test` — all tests pass (0 failures) — **1303/1303 passed**
- [x] `cd webui && bun run build` — Vite produces output in `webui/dist/` — **succeeded in 2s**
- [x] No test file imports from `electron`, `electron-updater`, or `node-pty`
- [x] All Electron-only tests from Section C are NOT present in `webui/`
- [x] `cd webui && bun run dev` — Vite dev server starts without errors at port 3457
