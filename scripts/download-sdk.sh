#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
CLI="${CONTAINER_CLI:-docker}"
IMAGE="${CIQ_MANAGER_IMAGE:-ghcr.io/local/ciq-sdk-manager:local}"

run_args=(--rm -it --entrypoint /usr/local/bin/ciq-download-sdk)

if [[ "$CLI" == "podman" ]]; then
  # Podman rootless bind mounts can block writes from non-root container users.
  run_args+=(--security-opt label=disable --user 0 -v "$ROOT_DIR":/workspace:Z)
else
  run_args+=(--user "$(id -u):$(id -g)" -v "$ROOT_DIR":/workspace)
fi

exec "$CLI" run "${run_args[@]}" "$IMAGE" "$@"
