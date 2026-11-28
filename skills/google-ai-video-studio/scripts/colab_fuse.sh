#!/usr/bin/env bash
set -euo pipefail

# Detached local "safety fuse" for google-colab-cli.
# Automatically runs `colab stop` after N minutes even if the agent session disconnects or hits quota.
#
# Usage:
#   bash colab_fuse.sh --minutes 90 [--log /tmp/colab-fuse.log]

MINUTES=90
LOG_FILE="/tmp/colab-fuse-$(date '+%Y%m%d-%H%M%S').log"

while [ $# -gt 0 ]; do
  case "$1" in
    --minutes) MINUTES="$2"; shift 2 ;;
    --log) LOG_FILE="$2"; shift 2 ;;
    -h|--help)
      echo "Usage: $0 --minutes 90 [--log /tmp/colab-fuse.log]"
      exit 0
      ;;
    *) echo "Unknown argument: $1" >&2; exit 1 ;;
  esac
done

if ! command -v colab >/dev/null 2>&1; then
  echo "ERROR: google-colab-cli ('colab') is not installed." >&2
  exit 1
fi

SECONDS_WAIT=$((MINUTES * 60))

nohup bash -c "
  echo \"[\$(date '+%F %T')] Colab safety fuse armed for ${MINUTES} minutes.\" >> \"${LOG_FILE}\"
  sleep ${SECONDS_WAIT}
  echo \"[\$(date '+%F %T')] Fuse triggered: stopping Colab sessions...\" >> \"${LOG_FILE}\"
  colab stop >> \"${LOG_FILE}\" 2>&1 || true
  echo \"[\$(date '+%F %T')] Active sessions after stop:\" >> \"${LOG_FILE}\"
  colab sessions >> \"${LOG_FILE}\" 2>&1 || true
  echo \"[\$(date '+%F %T')] Usage check:\" >> \"${LOG_FILE}\"
  colab usage >> \"${LOG_FILE}\" 2>&1 || true
" >/dev/null 2>&1 &

FUSE_PID=$!
echo "Colab safety fuse armed: PID=${FUSE_PID}, triggers in ${MINUTES} min."
echo "Log file: ${LOG_FILE}"
echo "To cancel early: kill ${FUSE_PID}"
