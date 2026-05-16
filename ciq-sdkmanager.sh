#!/usr/bin/env bash
set -euo pipefail

find_sdkmanager_bin() {
  if [[ -n "${SDK_MANAGER_BIN:-}" && -x "${SDK_MANAGER_BIN:-}" ]]; then
    printf '%s\n' "$SDK_MANAGER_BIN"
    return
  fi

  if [[ -x /opt/ciq-sdk-manager/bin/sdkmanager ]]; then
    printf '%s\n' "/opt/ciq-sdk-manager/bin/sdkmanager"
    return
  fi

  local mounted_bin
  mounted_bin="$(find /workspace/sdk-manager -type f -path '*/bin/sdkmanager' 2>/dev/null | head -n 1 || true)"
  if [[ -n "$mounted_bin" && -x "$mounted_bin" ]]; then
    printf '%s\n' "$mounted_bin"
    return
  fi

  printf '%s\n' ""
}

SDK_BIN="$(find_sdkmanager_bin)"

if [[ -z "$SDK_BIN" ]]; then
  if [[ "${AUTO_DOWNLOAD_SDK_IF_MISSING:-}" == "1" ]]; then
    echo "SDK Manager not found; downloading into /workspace/sdk-manager..."
    /usr/local/bin/ciq-download-sdk --target-dir /workspace/sdk-manager --force
    SDK_BIN="$(find_sdkmanager_bin)"
  fi
fi

if [[ -z "$SDK_BIN" ]]; then
  echo "SDK Manager binary not found."
  echo "Options:"
  echo "1) Place extracted SDK Manager under sdk-manager/ in this repo (contains bin/sdkmanager)."
  echo "2) Download it in-container: docker run --rm -it --entrypoint /usr/local/bin/ciq-download-sdk -v \"\$PWD\":/workspace ghcr.io/local/ciq-sdk-manager:local"
  exit 1
fi

if [[ "${1:-}" == "--xvfb" ]]; then
  shift
  exec xvfb-run -a "$SDK_BIN" "$@"
fi

if [[ -n "${DISPLAY:-}" ]]; then
  exec "$SDK_BIN" "$@"
fi

cat <<'EOF'
DISPLAY is not set, so SDK Manager UI cannot be shown.

Use one of these:
1) X11 passthrough (interactive):
   docker run --rm -it \
     -e DISPLAY="$DISPLAY" \
     -e XAUTHORITY=/tmp/.Xauthority \
     -v /tmp/.X11-unix:/tmp/.X11-unix:ro \
     -v "$XAUTHORITY":/tmp/.Xauthority:ro \
     -v "$PWD":/workspace \
     -v "$PWD/sdk-home":/home/ciq/.Garmin/ConnectIQ \
     ghcr.io/<owner>/ciq-sdk-manager:latest

2) Headless virtual display (not interactive):
   docker run --rm -it \
     -v "$PWD":/workspace \
     -v "$PWD/sdk-home":/home/ciq/.Garmin/ConnectIQ \
     ghcr.io/<owner>/ciq-sdk-manager:latest --xvfb
EOF
exit 1
