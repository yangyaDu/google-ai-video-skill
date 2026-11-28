#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
SKILL_NAME="google-ai-video-studio"
SRC_DIR="${REPO_ROOT}/skills/${SKILL_NAME}"

TARGETS=(
  "${HOME}/.gemini/config/skills/${SKILL_NAME}"
  "${HOME}/.agents/skills/${SKILL_NAME}"
)

for target in "${TARGETS[@]}"; do
  mkdir -p "$(dirname "${target}")"
  rm -rf "${target}"
  cp -R "${SRC_DIR}" "${target}"
  echo "Installed ${SKILL_NAME} -> ${target}"
done

echo "Done! Restart or open a new Antigravity / agy CLI session to use /${SKILL_NAME}."
