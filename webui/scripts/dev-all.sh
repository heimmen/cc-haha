#!/usr/bin/env bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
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

SERVER_PORT=33055 bun run "$PROJECT_ROOT/src/server/index.ts" &

echo "Starting backend server (port 33055)..."
sleep 2

echo "Starting frontend dev server (port 33056)..."
cd "$SCRIPT_DIR/.."
bun run vite
