#!/usr/bin/env bash
set -euo pipefail

DEFAULT_URL="https://developer.garmin.com/downloads/connect-iq/sdk-manager/connectiq-sdk-manager-linux.zip"
URL="${SDK_MANAGER_URL:-$DEFAULT_URL}"
TARGET_DIR="${SDK_MANAGER_TARGET_DIR:-/workspace/sdk-manager}"
FORCE=0

usage() {
  cat <<'EOF'
Usage: ciq-download-sdk [--url URL] [--target-dir PATH] [--force]

Downloads Garmin Connect IQ SDK Manager zip and extracts it to a target directory.

Options:
  --url URL           Download URL (default: Garmin official URL)
  --target-dir PATH   Destination directory (default: /workspace/sdk-manager)
  --force             Overwrite existing target directory content
  -h, --help          Show this help
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --url)
      URL="$2"
      shift 2
      ;;
    --target-dir)
      TARGET_DIR="$2"
      shift 2
      ;;
    --force)
      FORCE=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1"
      usage
      exit 2
      ;;
  esac
done

if [[ -d "$TARGET_DIR" ]] && [[ "$FORCE" -ne 1 ]] && [[ -n "$(find "$TARGET_DIR" -mindepth 1 -maxdepth 1 2>/dev/null || true)" ]]; then
  echo "Target directory is not empty: $TARGET_DIR"
  echo "Use --force to overwrite."
  exit 1
fi

tmp_zip="$(mktemp)"
tmp_extract="$(mktemp -d)"
cleanup() {
  rm -rf "$tmp_zip" "$tmp_extract"
}
trap cleanup EXIT

echo "Downloading SDK Manager from: $URL"
curl -fsSL "$URL" -o "$tmp_zip"

echo "Extracting archive..."
unzip -q "$tmp_zip" -d "$tmp_extract"

sdk_root="$(find "$tmp_extract" -type f -path '*/bin/sdkmanager' | head -n 1 | sed 's|/bin/sdkmanager$||')"
if [[ -z "$sdk_root" ]]; then
  echo "Archive does not contain bin/sdkmanager"
  exit 1
fi

mkdir -p "$TARGET_DIR"
if [[ "$FORCE" -eq 1 ]]; then
  rm -rf "$TARGET_DIR"/*
fi
cp -a "$sdk_root"/. "$TARGET_DIR"/
chmod -R u+rwX,go+rX "$TARGET_DIR"

echo "SDK Manager installed to: $TARGET_DIR"
echo "Run container normally to start SDK Manager."
