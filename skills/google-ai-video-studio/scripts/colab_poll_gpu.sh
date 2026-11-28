#!/usr/bin/env bash
set -euo pipefail

# Polite, fast-fail GPU polling script for google-colab-cli.
# - Sets COLAB_CLI_ASSIGN_RETRIES=0 so 503 out-of-stock returns immediately instead of hanging 3 minutes.
# - Checks existing `colab sessions` to skip GPU types already held (avoids 412 errors).
#
# Usage:
#   bash colab_poll_gpu.sh [--gpus "L4 A100"] [--interval 30] [--max-rounds 20]

GPUS="L4 A100"
INTERVAL=30
MAX_ROUNDS=20

while [ $# -gt 0 ]; do
  case "$1" in
    --gpus) GPUS="$2"; shift 2 ;;
    --interval) INTERVAL="$2"; shift 2 ;;
    --max-rounds) MAX_ROUNDS="$2"; shift 2 ;;
    -h|--help)
      echo "Usage: $0 [--gpus \"L4 A100\"] [--interval 30] [--max-rounds 20]"
      exit 0
      ;;
    *) echo "Unknown argument: $1" >&2; exit 1 ;;
  esac
done

if ! command -v colab >/dev/null 2>&1; then
  echo "ERROR: google-colab-cli ('colab') is not installed." >&2
  exit 1
fi

export COLAB_CLI_ASSIGN_RETRIES=0

for round in $(seq 1 "$MAX_ROUNDS"); do
  active_sessions="$(colab sessions 2>/dev/null || true)"
  echo "[$(date '+%H:%M:%S')] Round ${round}/${MAX_ROUNDS}: checking GPUs (${GPUS})..."

  for gpu in $GPUS; do
    if echo "$active_sessions" | grep -qi "$gpu"; then
      echo "  - Skip ${gpu}: already held in active sessions (avoids 412)."
      continue
    fi

    echo "  - Requesting ${gpu}..."
    if output="$(colab new --gpu "$gpu" 2>&1)"; then
      echo "SUCCESS: Allocated ${gpu}!"
      echo "$output"
      colab status || true
      exit 0
    else
      if echo "$output" | grep -qiE "quota|eligible|eligibility|not available for your tier"; then
        echo "  - ${gpu} denied by tier/quota: ${output}"
      elif echo "$output" | grep -q "412"; then
        echo "  - ${gpu} returned 412 (same GPU already held)."
      else
        echo "  - ${gpu} unavailable (503/busy)."
      fi
    fi
  done

  if [ "$round" -lt "$MAX_ROUNDS" ]; then
    sleep "$INTERVAL"
  fi
done

echo "TIMEOUT: Could not allocate any GPU in (${GPUS}) after ${MAX_ROUNDS} rounds." >&2
exit 2
