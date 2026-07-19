# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Claude Code Haha is a **desktop coding agent workbench** — an Electron + React desktop app wrapping a Bun-based CLI agent runtime. It provides a graphical interface for multi-session AI coding, code diff viewing, permission approval, multi-provider model config, IM adapters, and scheduled tasks. The CLI uses React + Ink for terminal UI; the server bridges CLI state to the desktop via HTTP + WebSocket.

A **standalone Web UI** (`webui/`) is extracted from the desktop code — a pure browser app that connects to the same server. The brand name in the webui is **"MF-CC"**.

**Important**: This repo's detailed operating contract lives in `AGENTS.md`. Read it before making changes. The `.github/copilot-instructions.md` file delegates to it.

## Development Commands

### Install
```bash
bun install                    # root (CLI/server/runtime)
cd desktop && bun install      # desktop app
cd adapters && bun install     # IM adapters
cd webui && bun install        # web UI
```

### Run Web UI (backed + frontend)
```bash
cd webui && bun run dev:all    # Starts backend (:33057) + Vite dev server (:33056)
cd webui && bun run stop:all   # Stops both
cd webui && bun run start:server  # Backend only
cd webui && bun run dev           # Frontend only
```

### Run CLI / Desktop
```bash
./bin/claude-haha              # CLI with Ink TUI
bun run start                  # same as above
cd desktop && bun run dev      # desktop Vite dev server
```

### Test (use narrowest meaningful check while iterating)
```bash
bun test <file>                         # single test file
cd webui && node ./node_modules/vitest/vitest.mjs run  # webui tests (use local vitest, not global)
bun run check:server                    # server/API/provider/runtime tests
bun run check:desktop                   # desktop lint + Vitest + production build
bun run check:adapters                  # all adapter tests (or test:telegram, test:feishu, etc.)
bun run check:native                    # sidecar build + Electron host + packaging smoke
bun run check:docs                      # VitePress build (uses npm ci, not Bun)
bun run check:persistence-upgrade       # storage migration tests
bun run check:impact                    # print changed-area impact report
bun run verify                          # PR-ready full gate (quality:pr)
```

### Live provider smoke (when credentials are available)
```bash
bun run quality:providers
bun run quality:smoke --provider-model <provider:model[:label]>
```

## Architecture

### Three Runtime Surfaces

| Surface | Entrypoint | Tech |
|---------|-----------|------|
| **CLI** | `bin/claude-haha` → `src/entrypoints/cli.tsx` | Bun + React/Ink TUI |
| **Server** | `src/server/index.ts` | Bun HTTP + WebSocket server |
| **Desktop** | `desktop/src/main.tsx` | Electron + React + Vite |
| **Web UI** | `webui/src/main.tsx` | React + Vite (pure browser) |

All surfaces share the same filesystem state (`~/.claude/`, project `.claude/`). The server reads/writes identical session data as the CLI. The desktop app and web UI both connect to the local server via HTTP/WebSocket.

### Key Source Directories

- `src/entrypoints/` — Startup paths: `cli.tsx` (Ink TUI), `init.ts` (first-run init), `mcp.ts`, `sdk/`
- `src/screens/` — Ink TUI screens: `REPL.tsx` (main chat loop), `ResumeConversation.tsx`, `Doctor.tsx`
- `src/components/` — Ink TUI components (agent progress, dialogs, onboarding, auto-updater, etc.)
- `src/commands/` — Slash commands (`/review`, `/commit`, `/goal`, `/mcp`, `/skills`, etc.)
- `src/tools/` — Agent tools (BashTool, FileEditTool, GrepTool, WebFetchTool, MCPTool, SkillTool, TaskCreateTool, WorkflowTool, etc.)
- `src/services/` — API, MCP, OAuth, LSP, analytics, memory, rate-limiting, voice, session management
- `src/server/` — HTTP API router, WebSocket handler, middleware (CORS, auth), proxy, session manager, cron scheduler, team watcher
- `src/daemon/` — Background worker process for scheduled tasks and team coordination
- `src/coordinator/` — Multi-agent coordinator mode and worker agent logic
- `src/remote/` — Remote session bridge (H5 mobile access with token auth)
- `src/state/` — Shared application state
- `src/utils/` — Runtime helpers (config, session management, tool utilities)

### Web UI (`webui/`)

- `webui/src/` — React app: pages, components (UI kit), stores (Zustand), hooks
- `webui/src/api/` — HTTP/WebSocket clients for the local server
- `webui/src/stores/` — Zustand stores for web UI state management
- `webui/vite.config.ts` — Pure web Vite config (port 33056)
- `webui/vitest.config.ts` — Vitest config (uses jsdom, testTimeout: 15000)
- **Container backend port**: 33055
- **Dev backend server port**: 33057
- **Dev frontend server port**: 33056
- **Settings UI**: Only "General" and "Providers" tabs are shown; General tab only displays Appearance/theme selector

### IM Adapters (`adapters/`)

Sidecar processes for Telegram (grammy), Feishu (Lark), WeChat, DingTalk, WhatsApp (Baileys). Each adapter runs independently and communicates with the core via WebSocket.

### Agent Loop Flow

1. User input enters via CLI (Ink REPL), desktop (WebSocket), or IM adapter
2. Request is routed through `src/commands/agent.ts` (the main `/agent` command)
3. Agent loop manages tool execution, permission checks, MCP integration, and context compaction
4. `src/services/compact/` handles context window management
5. `src/services/mcp/` manages MCP server connections and tool discovery
6. Results stream back to the originating surface

## Code Conventions

- TypeScript with 2-space indent, ESM imports, no semicolons
- PascalCase for React components, camelCase for functions/hooks/stores
- Descriptive file names: `teamWatcher.ts`, `AgentTranscript.tsx`
- Conventional Commits: `feat:`, `fix:`, `docs:` prefixes
- Bun as the runtime — use Bun APIs (`Bun.file()`, `Bun.write()`, etc.) where appropriate

## Before Marking Work Complete

1. Identify the changed surface: `webui`, `desktop`, `server`, `adapter`, `native`, `docs`, `provider/runtime`, `agent-loop`, or `release`
2. Run the narrowest relevant check from the test commands above
3. For PR-ready work, run `bun run verify` and address failures by reading `artifacts/quality-runs/<timestamp>/report.md`
4. Include changed files, tests run, and remaining risk in your handoff
5. For webui changes specifically, run `cd webui && node ./node_modules/vitest/vitest.mjs run` (use local vitest, not `npx vitest`)

## Protected Files & State

- `~/.claude/settings.json` — user-owned shared state; preserve unknown fields, merge additively
- `~/.claude/projects/**/*.jsonl` — chat transcripts
- `~/.claude/cc-haha/providers.json`, `settings.json` — desktop provider config
- `~/.claude/adapters.json`, `adapter-sessions.json` — IM adapter state
- `.mcp.json`, `~/.claude/skills/`, `~/.claude/plugins/` — MCP/skills/plugin config
- Coverage baselines in `scripts/quality-gate/` — do not lower without maintainer approval
- Any persistence format change requires a forward migration + old-fixture regression test
