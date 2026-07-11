#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONTAINER_NAME="${CONTAINER_NAME:-mf-cc}"
IMAGE_TAG="${IMAGE_TAG:-mf-cc}"
DATA_VOLUME="${DATA_VOLUME:-mf-cc-data}"

# --network host: shares the host's network stack, so port 33055 inside the
# container is directly available as localhost:33055 on the host — no -p flag
# needed. Port mapping (-p) doesn't work here because the server's H5 access
# system blocks requests from non-loopback IPs (Docker bridge proxy IP).

if [ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ]; then
  echo "Usage: $0 [-l|--logs]"
  echo ""
  echo "Environment variables:"
  echo "  CONTAINER_NAME   Container name (default: mf-cc)"
  echo "  IMAGE_TAG        Docker image tag  (default: mf-cc)"
  echo "  DATA_VOLUME      Volume name/path for /root/.claude (default: mf-cc-data)"
  echo ""
  echo "Options:"
  echo "  -l, --logs   Tail container logs after starting"
  exit 0
fi

# Cleanup any existing container with the same name
if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
  echo "Removing existing container: $CONTAINER_NAME"
  docker rm -f "$CONTAINER_NAME" > /dev/null
fi

echo "Starting mf-cc container..."
echo "  Image:    $IMAGE_TAG"
echo "  Name:     $CONTAINER_NAME"
echo "  Network:  host (port 33055 binds directly to host)"
echo "  Volume:   $DATA_VOLUME -> /root/.claude"
echo ""

docker run -d \
  --network host \
  -v "$DATA_VOLUME:/root/.claude" \
  --name "$CONTAINER_NAME" \
  "$IMAGE_TAG"

echo "Container started: $CONTAINER_NAME"
echo "Open http://localhost:33055 in your browser."

# Optional: tail logs if -l flag is passed
if [ "${1:-}" = "-l" ] || [ "${1:-}" = "--logs" ]; then
  echo ""
  echo "--- Container logs (Ctrl+C to stop following) ---"
  docker logs -f "$CONTAINER_NAME"
fi
