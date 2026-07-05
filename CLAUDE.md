# CLAUDE.md

## Project Overview

**Claude Code Haha** — a simplified CLI-only AI coding agent forked from Claude Code, designed for embedding into BPM systems (魔方网表). Stripped of desktop, adapters, and docs. Retains skills, MCP, and core agent tools.

## Architecture

Single-layer CLI: Ink TUI for interactive use, `--print`/`--headless` for non-interactive BPM integration.

### Key Directories
- `src/` — CLI entrypoints, TUI, commands, tools, services, skills, state, utils
- `scripts/` — quality gates, release automation, dev utilities
- `runtime/` — runtime utils and sandbox execution
- `test-protection/` — regression testing framework
- `fixtures/`, `stubs/` — test fixtures, analytics stubs

### Key Modules
- `src/entrypoints/cli.tsx` — main CLI entry
- `src/main.tsx` — TUI (Commander.js + React/Ink)
- `src/commands/` — slash commands (`/commit`, `/review`, `/skills`, etc.)
- `src/tools/` — agent tools (Bash, Edit, Grep, Agent, Skill, MCP, etc.)
- `src/services/` — API, MCP, OAuth, LSP
- `src/skills/` — skill loader, bundled skills, MCP skill builders
- `src/state/`, `src/utils/`

## Commands

```bash
# Run CLI
./bin/claude-haha                    # interactive
./bin/claude-haha --print "prompt"   # headless / BPM mode
./bin/claude-haha --version

# Tests
bun test                             # all tests
bun test <file>                      # focused

# Quality gates (narrowest → widest)
bun run quality:push                 # fast dev check (no coverage)
bun run quality:pr                   # full PR gate
bun run quality:release              # release gate
bun run check:server                 # server/runtime only
bun run check:coverage               # coverage only
bun run check:persistence-upgrade    # storage migration tests
```

## Code Style
- TypeScript, 2-space indent, ESM imports, no semicolons
- `PascalCase` components, `camelCase` functions/hooks/stores

## Testing Strategy
- Pure logic → unit tests
- Server/API/provider → request-shape tests
- Agent loop/tool execution → mock/fixture tests + live smoke
- Coverage thresholds in `scripts/quality-gate/coverage-thresholds.json`
- Don't lower baselines without `allow-coverage-baseline-change`

## Environment
- `.env.example` → `.env` for local dev
- `CC_HAHA_SKIP_DOTENV=1` when spawned externally
- `CLAUDE_CODE_FORCE_RECOVERY_CLI=1` for simple readline REPL (no Ink)
- Provider config: `~/.claude/cc-haha/providers.json`

## Key Rules
- Every change identifies affected surface: `cli`, `server`, `tools`, `skills`, `mcp`, `provider/runtime`, `agent-loop`
- Add same-area tests with production changes
- Storage format changes require forward migration + `check:persistence-upgrade`
- Use narrowest meaningful verification while iterating
