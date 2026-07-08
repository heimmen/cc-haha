#!/usr/bin/env bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
WEBUI_DIR="$SCRIPT_DIR/.."
CLEANUP_DONE=0

cleanup() {
  if [ "$CLEANUP_DONE" -ne 0 ]; then return; fi
  CLEANUP_DONE=1
  echo ""
  echo "Shutting down both processes..."
  kill $(jobs -p) 2>/dev/null || true
  wait 2>/dev/null || true
}
trap cleanup EXIT INT TERM

echo "Starting backend server (port 33055)..."
cd "$PROJECT_ROOT"
SERVER_PORT=33055 bun run src/server/index.ts </dev/null &
cd "$WEBUI_DIR"

sleep 2

echo "Starting frontend dev server (port 33056)..."
bun run vite
