#!/usr/bin/env bash
set -euo pipefail

# Sync a local video workspace (single or series) to Google Drive for long-term archival & cross-device access.
# Excludes temporary pilot tests, OS junk, and huge model weights so Drive stays clean and fast.
#
# Usage:
#   bash sync_drive.sh <local_project_dir> [--drive-root "/path/to/My Drive"] [--pull]

if [ $# -lt 1 ]; then
  echo "Usage: $0 <local_project_dir> [--drive-root \"/path/to/My Drive\"] [--pull]" >&2
  exit 1
fi

LOCAL_DIR="$(cd "$1" && pwd)"
shift
DRIVE_ROOT=""
DIRECTION="push"

while [ $# -gt 0 ]; do
  case "$1" in
    --drive-root) DRIVE_ROOT="$2"; shift 2 ;;
    --pull) DIRECTION="pull"; shift ;;
    -h|--help)
      echo "Usage: $0 <local_project_dir> [--drive-root \"/path/to/My Drive\"] [--pull]"
      exit 0
      ;;
    *) echo "Unknown argument: $1" >&2; exit 1 ;;
  esac
done

# Auto-detect macOS Google Drive desktop mount if not explicitly specified
if [ -z "$DRIVE_ROOT" ]; then
  for candidate in "${HOME}/Library/CloudStorage"/GoogleDrive-*/"My Drive" "${HOME}/Google Drive/My Drive"; do
    if [ -d "$candidate" ]; then
      DRIVE_ROOT="$candidate"
      break
    fi
  done
fi

if [ -z "$DRIVE_ROOT" ] || [ ! -d "$DRIVE_ROOT" ]; then
  echo "ERROR: Could not find local Google Drive mount directory." >&2
  echo "Pass --drive-root \"/path/to/GoogleDrive/My Drive\", or install Google Drive for Desktop / rclone." >&2
  exit 1
fi

PROJECT_NAME="$(basename "$LOCAL_DIR")"
REMOTE_DIR="${DRIVE_ROOT}/GoogleAIVideoStudio/${PROJECT_NAME}"
mkdir -p "$REMOTE_DIR"

RSYNC_EXCLUDES=(
  --exclude ".DS_Store"
  --exclude "*/pilot/"
  --exclude "pilot/"
  --exclude "*.safetensors"
  --exclude "*.ckpt"
  --exclude "*.gguf"
  --exclude "*.tmp"
)

if [ "$DIRECTION" = "push" ]; then
  echo "Syncing local -> Google Drive: ${REMOTE_DIR}"
  rsync -avh --progress "${RSYNC_EXCLUDES[@]}" "${LOCAL_DIR}/" "${REMOTE_DIR}/"
else
  echo "Syncing Google Drive -> local: ${LOCAL_DIR}"
  rsync -avh --progress "${RSYNC_EXCLUDES[@]}" "${REMOTE_DIR}/" "${LOCAL_DIR}/"
fi

echo "Done! Synced ${PROJECT_NAME} (${DIRECTION})."
