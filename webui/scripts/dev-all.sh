#!/usr/bin/env bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
WEBUI_DIR="$SCRIPT_DIR/.."
CLEANUP_DONE=0

kill_server_by_port() {
  local pid
  pid=$(lsof -ti :33057 2>/dev/null)
  if [ -n "$pid" ]; then
    kill $pid 2>/dev/null || true
    # Wait for the process to actually exit
    for _ in 1 2 3; do
      pid=$(lsof -ti :33057 2>/dev/null)
      [ -z "$pid" ] && break
      sleep 0.5
    done
    # Force kill if still running
    pid=$(lsof -ti :33057 2>/dev/null)
    [ -n "$pid" ] && kill -9 $pid 2>/dev/null || true
  fi
}

cleanup() {
  if [ "$CLEANUP_DONE" -ne 0 ]; then return; fi
  CLEANUP_DONE=1
  echo ""
  echo "Shutting down both processes..."
  kill_server_by_port
  wait 2>/dev/null || true
}
trap cleanup EXIT INT TERM

echo "Starting backend server (port 33057)..."
cd "$PROJECT_ROOT"
# Run server in a new session (setsid) with stdin from /dev/null.
# setsid creates a new session so the server has no controlling terminal,
# preventing SIGTTIN/SIGTSTP when the spawned CLI agent accesses terminal.
SERVER_PORT=33057 setsid bun run src/server/index.ts </dev/null &
cd "$WEBUI_DIR"

sleep 2

echo "Starting frontend dev server (port 33056)..."
VITE_DESKTOP_SERVER_URL=http://127.0.0.1:33057 bun run vite
