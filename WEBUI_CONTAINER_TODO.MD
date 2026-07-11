# WebUI Containerization Plan

## Architecture

The Bun backend server (`src/server/index.ts`) already serves **both** API/WebSocket + static frontend files. This means only **a single port** needs to be exposed — the server handles everything:

```
Container (port 33055)
┌─────────────────────────────────────────────┐
│  Bun HTTP Server                            │
│  ┌────────────────────────────────────────┐ │
│  │  /api/*    → REST API                 │ │
│  │  /ws/*     → WebSocket                │ │
│  │  /sdk/*    → Internal SDK WebSocket   │ │
│  │  /proxy/*  → OpenAI proxy             │ │
│  │  /health   → Health check             │ │
│  │  /*        → Static files (webui)     │ │
│  └────────────────────────────────────────┘ │
│  Skills: ~/.claude/skills/                  │
│    ├── mofang-form/                         │
│    ├── mofang-page-builder/                 │
│    ├── mofang-records/                      │
│    └── demo-procurement-page/               │
└─────────────────────────────────────────────┘
```

## Files to Create

| File | Purpose |
|------|---------|
| `Dockerfile` | Multi-stage build (build → slim runtime) |
| `.dockerignore` | Exclude unnecessary files from build context |

## Task Breakdown

### Task 1: Create `.dockerignore` [x]

- [x] Exclude `node_modules/`
- [x] Exclude `.git/`
- [x] Exclude `.env` files
- [x] Exclude `desktop/` (Electron app — not needed in pure web container)
- [x] Exclude `adapters/` (IM adapters — not needed)
- [x] Exclude `docs/` (VitePress docs — not needed)
- [x] Exclude `.github/`, `artifacts/`, `scripts/`, `bin/`
- [x] Exclude `__tests__/` and `*.test.ts`
- [x] Exclude `*.md` except `README.md`, `CLAUDE.md`, `SKILL.md`

### Task 2: Dockerfile — Build Stage [x]

- [x] Base image: `oven/bun:1`
- [x] Install root dependencies (`bun install --frozen-lockfile`)
- [x] Install webui dependencies (`cd webui && bun install`)
- [x] Build webui frontend (`cd webui && bun run build`)
- [x] Install skill `mofang-form/` → `~/.claude/skills/mofang-form/` + `npm install && npm run build`
- [x] Install skill `mofang_records/` → `~/.claude/skills/mofang-records/` + `npm install && npm run build`
- [x] Install skill `mofang-page-builder/` → `~/.claude/skills/mofang-page-builder/`
- [x] Install skill `demo-procurement-page/` → `~/.claude/skills/demo-procurement-page/`
- [x] Copy root `src/`, `tsconfig.json`, `package.json`

### Task 3: Dockerfile — Runtime Stage [x]

- [x] Base image: `oven/bun:1-slim`
- [x] Copy `node_modules/` from build stage
- [x] Copy `src/` from build stage
- [x] Copy `webui/dist/` from build stage
- [x] Copy `~/.claude/skills/` from build stage
- [x] Set env: `CLAUDE_H5_DIST_DIR=/app/webui/dist`
- [x] Set env: `SERVER_HOST=0.0.0.0`
- [x] Set env: `SERVER_PORT=33055`
- [x] Expose port `33055`
- [x] Entrypoint: `bun run /app/src/server/index.ts`

### Task 4: Build + Smoke Test [x]

- [x] `docker build -t mf-cc .` succeeds
- [x] Container starts (`docker run -d --network host --name mf-cc mf-cc`)
- [x] Health endpoint returns OK (`curl http://localhost:33055/health`)
- [x] Frontend HTML serves (`curl -s http://localhost:33055 | head -5`)
- [x] Skills API returns installed skills list (`curl http://localhost:33055/api/skills`)

## How the User Runs It

**Option A — Linux host with host networking (recommended):**
```bash
# Build once (or use docker-build.sh)
SKILLS_DIR=/home/liuchong/git/MF_Skill ./docker-build.sh

# Run (with persistent data volume)
docker run -d \
  --network host \
  -v mf-cc-data:/root/.claude \
  --name mf-cc \
  mf-cc

# Open http://localhost:33055 in browser
# Configure API keys/settings in the web UI
```

**Option B — Port-mapped (Docker Desktop Mac/Windows):**
Not currently supported. The server's H5 access system blocks API requests from non-loopback IPs. To use port mapping, inject a pre-shared `ANTHROPIC_API_KEY` and set `SERVER_AUTH_REQUIRED=1`.

## Key Design Decisions

### Single Port + Host Networking
The Bun server serves both API and static frontend on port `33055`. With `--network host`, the server sees `127.0.0.1` as the client IP, which passes the server's loopback trust check. This avoids the H5 access token complexity entirely.

### Why Not Port Mapping (`-p`)
The server's `shouldBlockDisabledH5Access()` blocks `/api/`, `/ws/`, and other sensitive paths from non-loopback IPs to protect against unauthorized external access. Port mapping routes through the Docker bridge proxy, so the client IP appears as `172.17.0.x` (bridge gateway), not `127.0.0.1`. This causes the H5 access block to trigger.

### Persistent Data
`~/.claude/` inside the container holds:
- `settings.json` — user configuration, API keys
- `projects/` — chat transcripts
- `providers.json` — provider config
- `skills/` — installed skills

Mount a Docker volume at `/root/.claude` to persist across restarts.

### Skills Configuration
Skills like `mofang-form` have their own `.env` files for configuration (e.g., `BASE_URL`, `USERNAME`, `PASSWORD`). The user needs to configure these after starting the container — either by mounting a config volume or editing through the CLI.

## Edge Cases

| Concern | Mitigation |
|---------|------------|
| Port already in use | Kill the process or use `--network host` with a non-conflicting port |
| Skills fail to build | Each skill build is independent; guarded with `|| true` |
| Large image size | Multi-stage build + slim base keeps it under control (~800MB) |
| Host networking only on Linux | Port mapping + H5 token injection needs further development |
| Missing `bun.lock` in webui | WebUI uses `--no-frozen-lockfile` |
| TS warnings in webui build | Vite build skips `tsc` type-check; bundle output is unaffected |
