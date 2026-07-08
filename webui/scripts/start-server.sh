#!/usr/bin/env bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

cd "$PROJECT_ROOT"
# Run in a new session (setsid -w) to fully detach from terminal job control.
# The server and any CLI agents it spawns will have no controlling terminal,
# preventing SIGTTIN/SIGTSTP that would otherwise stop the process group when
# the Ink TUI attempts terminal access.
#
# setsid -w: create new session, exec the command, and wait for it to exit.
# The command inherits our stdin/stdout/stderr so logs are still visible.
SERVER_PORT=33055 setsid -w bun run src/server/index.ts </dev/null
