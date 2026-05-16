#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
CLI="${CONTAINER_CLI:-docker}"
IMAGE="${CIQ_MANAGER_IMAGE:-ghcr.io/local/ciq-sdk-manager:local}"

xhost +SI:localuser:"$(id -un)" >/dev/null 2>&1 || true

exec "$CLI" run --rm -it \
  --security-opt label=disable \
  --userns=keep-id \
  -e DISPLAY="${DISPLAY:-}" \
  -e XAUTHORITY=/tmp/.Xauthority \
  -v /tmp/.X11-unix:/tmp/.X11-unix:ro \
  -v "${XAUTHORITY:-$HOME/.Xauthority}":/tmp/.Xauthority:ro \
  -v "$ROOT_DIR":/workspace \
  -v "$ROOT_DIR/sdk-home":/home/ciq/.Garmin/ConnectIQ \
  "$IMAGE"
