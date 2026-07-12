#!/usr/bin/env bash
set -euo pipefail

HOST_PORT=33056 exec "$(dirname "$0")/docker-run.sh" "$@"
