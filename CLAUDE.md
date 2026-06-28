# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Claude Code Haha is a desktop coding agent workbench based on leaked Claude Code source code. It provides a desktop app (Electron + React) alongside the original CLI, with features like multi-session management, branch/worktree launching, code diff visualization, permission controls, multi-model provider support, Computer Use, H5 remote access, IM integrations, and scheduled tasks.

## Architecture

### Three-Layer Architecture

1. **Electron Host** (`desktop/electron/`): Manages windows, sidecar processes, and native API bridging
2. **Server Sidecar** (`src/server/`): Bun HTTP/WebSocket server providing API services and session management  
3. **CLI Subprocess**: AI conversation and tool execution via Ink TUI

### Key Directories

- `src/`: CLI/runtime surface with entrypoints, TUI components, commands, tools, services
- `desktop/`: Desktop Electron app with React UI, API clients, and build scripts
- `adapters/`: IM adapter sidecars (Telegram, Feishu, WeChat, DingTalk, WhatsApp)
- `scripts/`: Quality gates, release automation, and development utilities
- `docs/`: VitePress documentation
- `runtime/`: Runtime utilities and sandbox execution
- `release-notes/`: Release documentation

### Module Organization

- `src/entrypoints/cli.tsx`: Main CLI entry point with fast paths for `--version` etc.
- `src/main.tsx`: Primary TUI logic with Commander.js + React/Ink
- `src/commands/`: Slash command implementations (`/commit`, `/review`, etc.)
- `src/tools/`: Agent tools (Bash, Edit, Grep, etc.)
- `src/services/`: API/MCP/OAuth services
- `desktop/src/`: React UI components
- `desktop/src/api/`: Desktop API clients
- `desktop/electron/`: Electron host code

## Common Development Commands

### Root Commands
```bash
# Install dependencies
bun install

# Run CLI locally
./bin/claude-haha
bun run start
```

### Desktop Development
```bash
# Run desktop frontend in Vite
cd desktop && bun run dev

# Type-check, lint, and build desktop
cd desktop && bun run lint
cd desktop && bun run build

# Run desktop tests
cd desktop && bun run test

# Build and run Electron
cd desktop && bun run electron:dev
cd desktop && bun run electron:build

# Package Electron app
cd desktop && bun run electron:package
```

### Adapter Development
```bash
# Run adapter tests
cd adapters && bun run test
cd adapters && bun run test:telegram  # or test:feishu, test:wechat, test:dingtalk
```

### Server/CLI Development
```bash
# Start local API/WebSocket server
SERVER_PORT=3456 bun run src/server/index.ts

# Run server/runtime tests
bun run check:server

# Run focused tests
bun test <test-file>
```

### Documentation
```bash
# Preview docs
bun run docs:dev

# Build docs  
bun run docs:build
```

### Quality Gates & Verification
```bash
# Check changed area impact
bun run check:impact

# Desktop-specific checks (lint, test, build)
bun run check:desktop

# Adapter checks
bun run check:adapters

# Native/Electron/sidecar checks
bun run check:native

# Documentation checks
bun run check:docs

# Persistence upgrade checks
bun run check:persistence-upgrade

# Full PR verification
bun run verify  # Equivalent to bun run quality:pr

# Fast development verification (skips coverage)
bun run quality:push

# Live provider confidence checks
bun run quality:providers
bun run quality:smoke --provider-model <provider:model[:label]>

# Release readiness checks
bun run quality:gate --mode release --allow-live --provider-model <provider:model[:label]>
```

## Testing Strategy

### Test Types by Surface
- **Pure logic**: Unit tests
- **Server/API/provider/runtime**: Request-shape tests  
- **Desktop UI/store/API**: Vitest + Testing Library
- **User-facing desktop flows**: Browser/agent-browser smoke tests
- **Agent loop/tool execution**: Mock/fixture tests + live smoke when possible

### Coverage Requirements
- New or changed executable lines must meet changed-line coverage thresholds in `scripts/quality-gate/coverage-thresholds.json`
- Maintain coverage ratchet: don't lower baselines without `allow-coverage-baseline-change`
- Areas below target are technical debt; new work should improve coverage

## Build & Release

### Desktop Release Process
1. Update version in `desktop/package.json`
2. Create `release-notes/vX.Y.Z.md` 
3. Run release script: `bun run scripts/release.ts <version> --dry`
4. Verify: `bun run verify`
5. Release check: `bun run quality:gate --mode release --allow-live`
6. Create tag: `bun run scripts/release.ts <version>`
7. Push: `git push origin main --tags`

### Platform-Specific Builds
```bash
# macOS ARM64
cd desktop && bun run build:macos-arm64

# Windows x64  
cd desktop && bun run build:windows-x64

# Linux x64/ARM64
cd desktop && bun run build:linux-x64
cd desktop && bun run build:linux-arm64
```

## Development Guidelines

### Code Style
- TypeScript with 2-space indentation, ESM imports, no semicolons
- `PascalCase` for React components, `camelCase` for functions/hooks/stores
- Descriptive file names (e.g., `teamWatcher.ts`, `AgentTranscript.tsx`)

### Verification Routing
Use the narrowest meaningful verification while iterating:
1. Focused regression tests for pure logic
2. Surface-specific gates (`check:desktop`, `check:server`, etc.)
3. Full `verify` only for PR-ready changes or user request

### Persistence Compatibility
    - Storage format changes require forward migration + `check:persistence-upgrade`
    - Preserve unknown fields in `~/.claude/settings.json`
    - Doctor/repair flows must be deny-by-default

### IM Adapters
- Each adapter (`telegram/`, `feishu/`, etc.) runs as a sidecar process
- Shared utilities in `adapters/common/`
- Test with `cd adapters && bun run test:<adapter>`

### Desktop UX Patterns
- Use `lucide-react` icons for common actions
- Keep UI dense and work-focused
- Validate visible changes with browser smoke when feasible

## Environment Configuration

### Key Environment Variables
- Copy `.env.example` to `.env` for local development
- `CC_HAHA_SKIP_DOTENV=1` when spawned by desktop (prevents stale key overrides)
- `CLAUDE_CODE_FORCE_RECOVERY_CLI=1` for simple readline REPL (no Ink TUI)

### Provider Configuration
- Supports Anthropic-compatible API, third-party models, WebSearch fallback
- Configure via desktop settings or `~/.claude/cc-haha/providers.json`

## Important Notes

- The repository follows the contract in `AGENTS.md` - review it before editing code
- Every change must identify the affected surface: `desktop`, `server`, `adapter`, `native`, `docs`, `provider/runtime`, `agent-loop`, or `release`
- Add same-area tests with production changes (override with `allow-missing-tests`)
- For local handoff vs. PR-ready: state what checks were run vs. skipped
- Desktop releases are built by GitHub Actions from version tags

## CLI 精简项目方案

### 项目目标
将 `cliu-cc-haha` 项目精简为**纯 CLI 工程**，**保留技能 (skill) 系统支持**，用于嵌入到魔方网表 BPM 系统中作为轻量级 AI Agent。

### 核心原则
1. **保留核心 AI Agent 能力** - 工具调用、命令执行等基础功能
2. **保留技能扩展系统** - 技能管理、加载和执行（双重关键）
3. **保持 MCP (Model Context Protocol) 支持** - MCP 工具和协议支持（双重关键）
4. **移除非必要的桌面和服务器组件** - 移除桌面应用、适配器等
5. **保持 CLI 的轻量化和易集成性** - 简化启动脚本和依赖

### 关键保留组件
- ✅ **技能系统** (`src/skills/`) - 完整保留，包括技能加载器和内置技能
- ✅ **MCP 协议支持** (`src/services/mcp/`) - 完整保留，支持 MCP 工具调用
- ✅ **核心工具集** - Bash、文件操作、Agent、Skill、MCP 相关工具
- ✅ **命令系统核心** - 基础命令和无头模式支持
- ✅ **CLI入口和启动** - 简化但功能完整的 CLI 入口点

### 测试保护策略
- **测试优先**: 先建立测试基线，确保功能不被破坏
- **分阶段验证**: 每个精简步骤后有完整的测试验证
- **自动化监控**: 使用 `test-protection/` 框架进行自动化测试保护

### 实施指南
1. **遵循《CLI精简实施todo清单.md》**: 严格按照清单中的步骤顺序执行
2. **测试保护框架**: 每个关键步骤前运行 `./test-protection/scripts/verify-phase.sh`
3. **回滚策略**: 保持可回滚的提交历史，每个阶段都有明确检查点
4. **工具调用验证**: 特别关注 MCP 和技能相关的工具调用功能

### 当前状态
项目正处于**简化过程中**，遵循《CLI核心精简方案文档-v2.md》和《CLI精简实施todo清单.md》的执行计划。所有修改都需确保：
- 技能系统不受影响
- MCP 协议支持完整
- 核心工具调用功能正常
- 测试保护框架验证通过

### 针对 Claude Code 的工作指导
当在此项目中工作时，请：
1. 先查看《CLI精简实施todo清单.md》了解当前阶段
2. 使用测试保护框架验证更改
3. 特别关注工具调用功能的完整性
4. 保持技能和 MCP 系统的完整性
5. 遵循分阶段、可回滚的实施方法

### 当前分支状态
- **主开发分支**: `simplify-cli-with-skills` - 用于实施精简方案
- **测试保护**: 框架已就绪，位于 `test-protection/`
- **下一步行动**: 按照《CLI精简实施todo清单.md》中的阶段1开始

### 关键文档链接
- [CLI精简实施todo清单.md](CLI精简实施todo清单.md) - 详细实施步骤
- [CLI核心精简方案文档-v2.md](CLI核心精简方案文档-v2.md) - 总体设计方案
- [CLI测试保护实施方案.md](CLI测试保护实施方案.md) - 测试保护策略