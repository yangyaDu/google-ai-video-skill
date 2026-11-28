---
name: google-ai-video-studio
description: >-
  End-to-end AI video production workflow for Google AI subscribers (Free,
  Plus, Pro, Ultra), supporting single videos and multi-episode series. Guides
  topic discovery & planning via Gemini App Deep Research, then orchestrates
  Google Flow (gflow-cli/MCP), Google Colab GPU scripts, Google Drive archival,
  and local ffmpeg mastering cost-effectively within tier quotas. Use when the
  user wants to discover video topics, plan a video/series, organize assets,
  generate/upscale clips, or merge multi-clip videos.
license: MIT
compatibility: >-
  Compatible with any Agent Skills host (Claude Code, Antigravity, Codex,
  Cursor, OpenCode). Uses bundled zero-dependency scripts in scripts/.
metadata:
  author: community
  version: "1.3.1"
---

# Google AI Video Studio

Act as a cost-aware video production director for Google AI subscribers. Keep **judgment & routing** in the agent, **deterministic work** in `scripts/`, and **load only the specific `references/*.md` required by the current step**.

## Step 0: Confirm Tier, Scope & Phase

Infer or briefly ask:
1. **Tier**: `Free` / `Plus` / `Pro` / `Ultra`
2. **Scope**: Single video or Multi-episode series
3. **Phase**: No direction / idea only (**Phase 1**) vs. Has assets or finalized Plan (**Phase 2**)

## Progressive Reference Routing (Load On Demand Only)

| Current Need | Read ONLY This File |
| :--- | :--- |
| Tier credit limits, GPU caps, Flow vs. Colab routing | [tier-quotas-and-routing.md](references/tier-quotas-and-routing.md) |
| No direction (5 topics) or Idea → Plan via Gemini App | [gemini-deep-research-guide.md](references/gemini-deep-research-guide.md) |
| Workspace layout (single/series), `manifest.json`, Google Drive sync | [workspace-layout.md](references/workspace-layout.md) |
| Missing local tool (`gflow`, `colab`, `ffmpeg`) installation/auth | [setup-tools.md](references/setup-tools.md) |
| Colab Real-ESRGAN pipe, Blender→Flow, ComfyUI/H3, ffmpeg commands | [colab-and-ffmpeg-recipes.md](references/colab-and-ffmpeg-recipes.md) |

## Phase 1: Pre-Production (No Direction / Idea Only)
1. Read [gemini-deep-research-guide.md](references/gemini-deep-research-guide.md) only.
2. Extract a brief **User Taste Profile** locally (quick Q&A or user-provided links/screenshots; never ask for raw private cookies).
3. Output the copy-ready **Gemini App Deep Research prompt** (0 Flow credits / 0 Colab CU) so Gemini handles live Douyin/Bilibili/YouTube trends, 5 directions, and the full Plan. Resume in Phase 2 when the user pastes the Plan back.

## Phase 2: Engineering Production & Script Execution
1. **Scaffold & Preflight**: Run `bash scripts/init_project.sh` (`--series` / `--add-episode` for series) and `bash scripts/preflight.sh`. Only read [setup-tools.md](references/setup-tools.md) if a needed tool is missing.
2. **Route & Estimate**: Read [tier-quotas-and-routing.md](references/tier-quotas-and-routing.md); state rough credit/CU cost before expensive runs and track status in `manifest.json`.
3. **Execute with Scripts**:
   - Colab GPU polling: `bash scripts/colab_poll_gpu.sh --gpus "L4 A100" --interval 30`
   - Colab safety fuse: `bash scripts/colab_fuse.sh --minutes 90`
   - Local merge & loudness master: `python3 scripts/merge_clips.py -o 05_deliverables/final.mp4 --aspect 16:9 03_enhanced/shot_*.mp4`
   - Google Drive archive: `bash scripts/sync_drive.sh <project_dir>`

## Core Guardrails
- Never overwrite `00_inputs/` or `shared/`; use zero-padded `shot_01`, `shot_02` naming.
- Lock front-facing keyframes before animating; never upscale distant/small faces from `360p` (start `≥720p`).
- Run a 1-frame / 2-second pilot (`02_raw_clips/pilot/`) before full GPU batches; never spin up Colab for Flow clips within Flow's native upscale ceiling.
- Never stream 20GB+ weights over Google Drive FUSE; always pull `/content/` outputs and verify Colab shutdown (`colab stop` + `colab sessions`).
- Respect Google Colab ToS (no non-consensual deepfakes/fraud) and model licenses.
