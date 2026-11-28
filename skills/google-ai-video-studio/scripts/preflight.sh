#!/usr/bin/env bash
set -euo pipefail

# Deterministic environment preflight check for google-ai-video-studio.
# Prints JSON summary of available local tools so the agent only guides installation for missing pieces.

check_bin() {
  local name="$1"
  local path
  if path="$(command -v "$name" 2>/dev/null)"; then
    printf '{"installed":true,"path":"%s"}' "$path"
  else
    printf '{"installed":false,"path":null}'
  fi
}

gflow_json="$(check_bin gflow)"
colab_json="$(check_bin colab)"
ffmpeg_json="$(check_bin ffmpeg)"
uv_json="$(check_bin uv)"
python3_json="$(check_bin python3)"

colab_tools_installed=false
if [ -d "/Applications/Colab Tools.app" ]; then
  colab_tools_installed=true
fi

cat <<EOF
{
  "os": "$(uname -s)",
  "arch": "$(uname -m)",
  "tools": {
    "gflow": ${gflow_json},
    "colab": ${colab_json},
    "ffmpeg": ${ffmpeg_json},
    "uv": ${uv_json},
    "python3": ${python3_json},
    "colab_tools_macos_app": ${colab_tools_installed}
  }
}
EOF
