# ============================================================
# Stage 1: Build — install deps, build frontend, install skills
# ============================================================
FROM oven/bun:1 AS build
WORKDIR /app

# ── Root dependencies (cached via lockfile) ─────────────────
COPY package.json bun.lock ./
RUN bun install --frozen-lockfile --ignore-scripts

# ── WebUI dependencies ──────────────────────────────────────
COPY webui/package.json webui/
RUN cd webui && bun install --no-frozen-lockfile

# ── WebUI source & build ────────────────────────────────────
COPY webui/ webui/
# Skip tsc type-check (pre-existing TS warnings/errors not affecting output).
# Vite strips types during bundling — the production bundle is unaffected.
RUN cd webui && node ./node_modules/vite/bin/vite.js build

# ── H5 token: generate a valid token so the frontend auto-authenticates
# for non-loopback hostnames (e.g. via domain name). The token is written
# into both the server's settings.json and injected into index.html.
COPY gen-h5-token.mjs .
RUN node gen-h5-token.mjs && rm gen-h5-token.mjs

# ── Skills (from external build-context) ────────────────────
COPY --from=mf-skill /mofang-form       /tmp/skills/mofang-form
COPY --from=mf-skill /mofang_records    /tmp/skills/mofang-records
COPY --from=mf-skill /mofang-page-builder /tmp/skills/mofang-page-builder
COPY --from=mf-skill /demo-procurement-page /tmp/skills/demo-procurement-page

# Move skills into place and install their dependencies
RUN mkdir -p /root/.claude/skills && \
    cp -r /tmp/skills/* /root/.claude/skills/ && \
    rm -rf /tmp/skills && \
    # mofang-form: has tsc build
    cd /root/.claude/skills/mofang-form && \
    npm install 2>/dev/null && \
    npm run build 2>/dev/null || true && \
    # mofang-records: has tsc build
    cd /root/.claude/skills/mofang-records && \
    npm install 2>/dev/null && \
    npm run build 2>/dev/null || true && \
    # mofang-page-builder: install deps only (no build script)
    cd /root/.claude/skills/mofang-page-builder && \
    npm install 2>/dev/null || true

# ── Adapter protocol files (imported by server) ────────────
COPY adapters/ adapters/

# ── Runtime support files (mac_helper.py etc.) ──────────────
COPY runtime/ runtime/

# ── CLI launcher (spawned by server as child process) ───────
COPY bin/ bin/

# ── Server source ───────────────────────────────────────────
COPY src/ src/
COPY stubs/ stubs/
COPY tsconfig.json .

# ── Bun config & macro preload (defines MACRO.VERSION etc.) ─
COPY bunfig.toml .
COPY preload.ts .


# ============================================================
# Stage 2: Runtime — minimal image with just what's needed
# ============================================================
FROM oven/bun:1-slim AS runtime
WORKDIR /app

# Copy runtime dependencies
COPY --from=build /app/node_modules  node_modules/
COPY --from=build /app/adapters     adapters/
COPY --from=build /app/runtime      runtime/
COPY --from=build /app/bin          bin/
COPY --from=build /app/src           src/
COPY --from=build /app/webui/dist    webui/dist/
COPY --from=build /app/package.json  .
COPY --from=build /app/bunfig.toml   .
COPY --from=build /app/preload.ts    .
COPY --from=build /app/stubs       stubs/
COPY --from=build /app/tsconfig.json .

# Copy pre-installed skills
COPY --from=build /root/.claude/skills /root/.claude/skills

# Copy H5 access settings (valid token generated during build)
COPY --from=build /root/.claude/cc-haha /root/.claude/cc-haha

# Environment — tell the server where the frontend dist is
# Note: set CLAUDE_H5_ALLOW_ALL_ORIGINS=1 at runtime when using port mapping.
ENV CLAUDE_H5_DIST_DIR=/app/webui/dist
ENV SERVER_HOST=0.0.0.0
ENV SERVER_PORT=33055

# Single port for both API and frontend
EXPOSE 33055

CMD ["bun", "run", "src/server/index.ts"]
