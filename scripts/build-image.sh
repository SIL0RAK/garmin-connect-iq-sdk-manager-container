#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
CLI="${CONTAINER_CLI:-docker}"
IMAGE="${CIQ_MANAGER_IMAGE:-ghcr.io/local/ciq-sdk-manager:local}"

exec "$CLI" build \
  --build-arg UID="$(id -u)" \
  --build-arg GID="$(id -g)" \
  -f "$ROOT_DIR/Dockerfile" \
  -t "$IMAGE" \
  "$ROOT_DIR"
