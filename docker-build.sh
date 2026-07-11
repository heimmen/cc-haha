#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_DIR="${SKILLS_DIR:-/home/liuchong/git/MF_Skill}"
IMAGE_TAG="${IMAGE_TAG:-mf-cc}"

if [ ! -d "$SKILLS_DIR" ]; then
  echo "ERROR: Skills directory not found: $SKILLS_DIR"
  echo "Set SKILLS_DIR env var to point at the MF_Skill source, e.g.:"
  echo "  SKILLS_DIR=/path/to/MF_Skill ./docker-build.sh"
  exit 1
fi

echo "Building mf-cc image..."
echo "  Skills dir: $SKILLS_DIR"
echo "  Image tag:  $IMAGE_TAG"
echo "  Context:    $SCRIPT_DIR"
echo ""

docker build \
  --build-context mf-skill="$SKILLS_DIR" \
  -t "$IMAGE_TAG" \
  "$SCRIPT_DIR"

echo ""
echo "Done. Run the container:"
echo "  docker run -d --network host -v mf-cc-data:/root/.claude --name mf-cc $IMAGE_TAG"
echo "  # Open http://localhost:33055"
