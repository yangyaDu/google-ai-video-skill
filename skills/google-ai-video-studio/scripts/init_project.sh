#!/usr/bin/env bash
set -euo pipefail

# Initialize a standardized engineering-grade video workspace (Single Video or Multi-Episode Series).
#
# Usage:
#   # Single video project:
#   bash init_project.sh <project_dir> [--tier pro] [--aspect 16:9] [--fps 24]
#
#   # Multi-episode series project (creates shared/ + episodes/ep01):
#   bash init_project.sh <series_dir> --series [--tier pro] [--aspect 9:16] [--fps 24]
#
#   # Add a new episode to an existing series:
#   bash init_project.sh <series_dir> --add-episode ep02

if [ $# -lt 1 ]; then
  echo "Usage: $0 <project_dir> [--series | --add-episode ep02] [--tier free|plus|pro|ultra] [--aspect 16:9|9:16|1:1|4k] [--fps 24]" >&2
  exit 1
fi

PROJECT_DIR="$1"
shift
MODE="single"
EPISODE_ID="ep01"
TIER="pro"
ASPECT="16:9"
FPS="24"

while [ $# -gt 0 ]; do
  case "$1" in
    --series) MODE="series"; shift ;;
    --add-episode) MODE="add-episode"; EPISODE_ID="$2"; shift 2 ;;
    --tier) TIER="$2"; shift 2 ;;
    --aspect) ASPECT="$2"; shift 2 ;;
    --fps) FPS="$2"; shift 2 ;;
    -h|--help)
      echo "Usage: $0 <project_dir> [--series | --add-episode ep02] [--tier free|plus|pro|ultra] [--aspect 16:9|9:16|1:1|4k] [--fps 24]"
      exit 0
      ;;
    *) echo "Unknown argument: $1" >&2; exit 1 ;;
  esac
done

create_episode_dir() {
  local target_dir="$1"
  local ep_name="$2"
  local shared_rel="$3"

  mkdir -p \
    "${target_dir}/00_inputs/refs" \
    "${target_dir}/00_inputs/clips" \
    "${target_dir}/00_inputs/audio" \
    "${target_dir}/00_inputs/data" \
    "${target_dir}/01_keyframes" \
    "${target_dir}/02_raw_clips/pilot" \
    "${target_dir}/03_enhanced" \
    "${target_dir}/04_audio_subs" \
    "${target_dir}/05_deliverables" \
    "${target_dir}/logs"

  if [ ! -f "${target_dir}/plan.md" ]; then
    cat > "${target_dir}/plan.md" <<EOF
# Video Production Plan (${ep_name})

<!-- Paste the finalized Production Plan & storyboard table from Gemini App Deep Research here. -->
EOF
  fi

  if [ ! -f "${target_dir}/manifest.json" ]; then
    cat > "${target_dir}/manifest.json" <<EOF
{
  "project": "${ep_name}",
  "shared_assets": ${shared_rel},
  "google_ai_tier": "${TIER}",
  "target_spec": {
    "aspect": "${ASPECT}",
    "fps": ${FPS}
  },
  "budget_tracking": {
    "flow_credits_used": 0,
    "colab_cu_used": 0
  },
  "shots": [
    {
      "id": "shot_01",
      "status": "pending",
      "duration_s": 5,
      "has_human_face": false,
      "route": "flow",
      "keyframe_start": "01_keyframes/shot_01_start.png",
      "keyframe_end": null,
      "raw_clip": "02_raw_clips/shot_01_flow.mp4",
      "enhanced_clip": "03_enhanced/shot_01_1080p.mp4"
    }
  ]
}
EOF
  fi
}

case "$MODE" in
  single)
    create_episode_dir "${PROJECT_DIR}" "$(basename "${PROJECT_DIR}")" "null"
    echo "Initialized single-video workspace at: ${PROJECT_DIR}"
    ;;

  series)
    mkdir -p \
      "${PROJECT_DIR}/shared/characters" \
      "${PROJECT_DIR}/shared/style_refs" \
      "${PROJECT_DIR}/shared/audio" \
      "${PROJECT_DIR}/shared/templates" \
      "${PROJECT_DIR}/episodes"

    if [ ! -f "${PROJECT_DIR}/shared/visual_bible.md" ]; then
      cat > "${PROJECT_DIR}/shared/visual_bible.md" <<'EOF'
# Series Visual Bible

<!-- Store recurring character descriptions, Flow Character IDs, lighting/color palette anchors, and series-wide pacing rules here so all episodes stay visually consistent. -->
EOF
    fi

    if [ ! -f "${PROJECT_DIR}/series.json" ]; then
      SERIES_NAME="$(basename "${PROJECT_DIR}")"
      cat > "${PROJECT_DIR}/series.json" <<EOF
{
  "series": "${SERIES_NAME}",
  "google_ai_tier": "${TIER}",
  "target_spec": {
    "aspect": "${ASPECT}",
    "fps": ${FPS}
  },
  "drive_archive_path": "GoogleAIVideoStudio/${SERIES_NAME}",
  "shared_assets": {
    "visual_bible": "shared/visual_bible.md",
    "characters_dir": "shared/characters",
    "intro": "shared/templates/intro.mp4",
    "outro": "shared/templates/outro.mp4"
  },
  "episodes": ["ep01"]
}
EOF
    fi

    create_episode_dir "${PROJECT_DIR}/episodes/ep01" "$(basename "${PROJECT_DIR}")-ep01" '"../../shared"'
    echo "Initialized multi-episode series workspace at: ${PROJECT_DIR} (with episodes/ep01)"
    ;;

  add-episode)
    if [ ! -d "${PROJECT_DIR}/shared" ]; then
      echo "ERROR: ${PROJECT_DIR} does not look like a series workspace (missing shared/). Run with --series first." >&2
      exit 1
    fi
    create_episode_dir "${PROJECT_DIR}/episodes/${EPISODE_ID}" "$(basename "${PROJECT_DIR}")-${EPISODE_ID}" '"../../shared"'
    echo "Added episode ${EPISODE_ID} at: ${PROJECT_DIR}/episodes/${EPISODE_ID}"
    ;;
esac

ls -la "${PROJECT_DIR}"
