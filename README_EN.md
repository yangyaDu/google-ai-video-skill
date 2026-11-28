# Google AI Video Studio

<p align="center">
  <b><a href="README.md">简体中文</a></b> | <b>English</b>
</p>

> A universal AI video production Agent Skill tailored for **Google AI subscribers across all tiers** (Free / Plus / Pro / Ultra).  
> Built strictly adhering to the **Anthropic Agent Skills open standard**, natively compatible with **Antigravity (`agy`), Claude Code, Codex, Cursor, and OpenCode**.

Many Google AI subscribers hold four distinct compute and asset pools simultaneously: **Gemini App, Google Flow credits, Colab Compute Units (CU), and local machine horsepower**. However, orchestrating them effectively is challenging: users often burn expensive Flow credits on tasks that local `ffmpeg` can handle for free, blind-prompt videos from a single sentence resulting in inconsistent faces and warped structures, or forget to shut down Colab GPUs and burn dozens of compute units overnight.

**Google AI Video Studio** abstracts full-cycle video production into an engineered workflow featuring **"Decoupled Thinking & Execution, Automatic Tier-Based Cost Routing"**:
- **Agents & Gemini App** handle aesthetic decisions, prompt engineering, trend analysis, and shot planning;
- **Built-in `scripts/`** handle all repetitive, error-prone, deterministic heavy lifting (scaffolding directories, preflight environment checks, GPU polling, shutdown safety fuses, and lossless local audio/video assembly).

---

## Architecture: From Topic Ideation to Master Delivery

```mermaid
flowchart TD
    S0["0. Confirm Tier & Starting Point"] --> Q{"Already have assets or plan?"}

    Q -->|"No"| P1["1. Local Taste Profiling"]
    P1 --> P2["2. Gemini Deep Research: 5 Directions → Shot Plan"]
    P2 --> P3

    Q -->|"Yes"| P3["3. Directory Scaffolding & Preflight"]
    P3 --> P4["4. Lock Character / Keyframe"]
    P4 --> P5["5. 2s Pilot & Clip Generation"]
    P5 --> P6["6. On-Demand Upscaling & Enhancement"]
    P6 --> P7["7. Local Mastering & Drive Archive"]
```

### Workflow Highlights

**0. Confirm Tier & Starting Point**  
Identify current Google AI subscription tier (Free / Plus / Pro / Ultra) and project type (single standalone clip or multi-episode series) to lock available quotas and GPU tier constraints.

**1. Local Taste Profiling**  
Extract user aesthetic taste via a 30-second rapid Q&A or by reviewing 3–5 favored sample links or screenshot collages (no private cookie access needed).

**2. Gemini Deep Research: 5 Directions → Shot Plan**  
Use Gemini App Deep Research (consumes 0 Flow credits and 0 Colab CUs) with real-time web browsing to yield 5 differentiated angles, then expand the picked angle into a structured shot-by-shot production plan.

**3. Directory Scaffolding & Preflight**  
Run `init_project.sh` to initialize the pipeline from `00_inputs` to `05_deliverables` (series mode scaffolds top-level `shared/`), followed by `preflight.sh` to check CLI readiness.

**4. Lock Character / Keyframe**  
Generate frontal, high-clarity keyframes via Google Flow (Imagen / Nano Banana) before animation to freeze character consistency and style (reusable via `shared/characters/`).

**5. 2s Pilot & Clip Generation**  
Generate a 1-frame or 2-second pilot in `pilot/` to verify composition and VRAM limits (always ≥720p when faces are present). Route shots by cost-efficiency: Flow (Veo) for cinematic realism, Colab Blender → Flow for 3D camera paths, or Colab L4 (ComfyUI / open models) for bulk generation.

**6. On-Demand Upscaling & Enhancement**  
Native Flow video under tier limit upscales via native Flow pipeline; external footage, Pro 4K mastering, 60fps frame interpolation, or face-restoration routes to Colab L4.

**7. Local Mastering & Drive Archive**  
Assemble clips locally using `merge_clips.py` at zero cost with seamless concat, BGM ducking, and `-14 LUFS` loudness normalization; sync archives to Google Drive via `sync_drive.sh` and verify Colab shutdown.

---

## Tier Quotas & Cost-Optimal Routing

The skill inspects your current Google AI subscription tier and routes jobs based on marginal operational costs:

| Subscription Tier | Gemini App (Ideation & Research) | Google Flow (Image & Video Gen) | Google Colab (Heavy Compute / Open Models) | Recommended Strategy |
| :--- | :--- | :--- | :--- | :--- |
| **Free** | Free rolling quota | **50 daily credits** (non-rollover) | `0 CU` (Free queue CPU / T4) | Gemini planning + daily 50 credits + local `ffmpeg` |
| **Google AI Plus** | Higher rolling quota | 50 daily + **200 credits/mo** | Pay-as-you-go CU purchase | Conserve credits via `Veo 3.1 Lite` (10 cr/clip) & `Omni Flash 1.2`; master locally |
| **Google AI Pro** | High rolling quota | 50 daily + **1,000 credits/mo**<br/>Native upscale up to **1080p** | **200 CU/mo** (90-day validity)<br/>Primary workhorse: **L4 (24GB)** | **Golden Value Duo**: Flow (`Omni Flash 1.2` / `Veo 3.1 Lite`) & 1080p upscaling; Colab L4 for 4K/60fps/Blender/MiniMax H3 |
| **Google AI Ultra** | Maximum rolling quota | 50 daily + **10,000–25,000+ credits/mo**<br/>Native upscale up to **4K** | **1,000–2,000 CU/mo**<br/>Access to **A100 / G4 / H100** | Quality & velocity first: Flow direct 4K output; Colab high-spec cards for 3D camera tracks & bulk open models |

> **Key Rule**: Gemini App utilizes an independent 5-hour/weekly rolling pool, **never deducting from Flow credits or Colab CUs**. Conducting all topic trend analysis and scriptwriting in Gemini App Deep Research is strictly the most cost-effective approach.

---

## Project Directory Standard (Single Video & Series Support)

All input materials and intermediate artifacts are strictly partitioned from `00_` to `05_`. This prevents overwriting raw assets and allows **single-shot reruns, resume-on-failure, and multi-episode asset reuse**.

### Single Video (`init_project.sh ./my-video`)
```text
my-video/
├── plan.md                   # Shot breakdown copied from Gemini App Deep Research
├── manifest.json             # State machine (tier, per-shot status, credit/CU ledger)
├── 00_inputs/                # [READ-ONLY] User raw assets, never overwritten by Agent
│   ├── refs/                 # Character design references, art style moodboards
│   ├── clips/                # External clips awaiting upscaling, remixing, or fusion
│   ├── audio/                # Voiceovers, BGMs, sound effects
│   └── data/                 # Optional: Blender files, 3D assets, GIS data
├── 01_keyframes/             # [Phase 1: Spatial Lock] Frontal start/end keyframes (shot_01_start.png)
├── 02_raw_clips/             # [Phase 2: Temporal Motion] Raw clips generated by Flow / Colab
│   └── pilot/                # 2s / 1-frame low-cost test runs (excluded from final merge & Drive)
├── 03_enhanced/              # [Phase 3: Visual Polish] Upscaled, 60fps-interpolated, face-fixed clips
├── 04_audio_subs/            # Selected BGM, voiceovers, SRT subtitle files
├── 05_deliverables/          # [Phase 4: Delivery] Master video assembled by local merge_clips.py
└── logs/                     # Colab GPU polling logs, auto-shutdown fuse logs, balance snapshots
```

### Multi-Episode Series (`init_project.sh ./my-series --series` & `--add-episode ep02`)
Shared IP assets across episodes are centralized into top-level `shared/`. Each episode automatically inherits identical character identities, branding intros, and outros:
```text
my-series/
├── series.json               # Series ledger (tier, default aspect ratio, Drive path, episode list)
├── shared/                   # [Cross-Episode Shared Assets] Lock IP consistency
│   ├── visual_bible.md       # Visual style guide (character prompts, lighting keywords, Flow Character IDs)
│   ├── characters/           # Protagonist turnarounds, multi-angle reference sheets
│   ├── style_refs/           # Unified aesthetic references
│   ├── audio/                # Signature series BGM, transition sound effects
│   └── templates/            # Static intro.mp4 and outro.mp4
└── episodes/
    ├── ep01/                 # Standard single episode workspace (00_inputs ~ 05_deliverables)
    └── ep02/
```

### Best Practices for Google Drive Storage (Pro 2TB/5TB · Ultra 20TB)
* **What to store in Drive**: `00_inputs/` raw assets, `shared/` series assets, `01_keyframes/`, `03_enhanced/`, `05_deliverables/`, `plan.md`, and `manifest.json`. Solves the ephemeral loss issue of Colab `/content/` while keeping local disk space clean.
* **What NEVER to store directly in Drive for inference**: 20GB–42GB model weights (`*.safetensors` / `*.gguf`). Always fetch weights to Colab local scratch disks using `aria2c` rather than through Drive FUSE mounts to prevent I/O bottlenecks. `scripts/sync_drive.sh` automatically ignores model caches and `pilot/` drafts.

---

## 6 Built-in Deterministic Utility Scripts (`scripts/`)

Agents never need to improvise fragile one-liners. Call battle-tested scripts directly:

| Script | Purpose | Example Command |
| :--- | :--- | :--- |
| `init_project.sh` | 1-second directory scaffolding for single/series projects (`--series` / `--add-episode`) with `manifest.json` | `bash scripts/init_project.sh ./demo --series --tier pro --aspect 9:16` |
| `preflight.sh` | One-shot diagnostic tool checking `gflow`, `colab`, `ffmpeg`, `uv`, and `Colab Tools.app` outputting JSON | `bash scripts/preflight.sh` |
| `colab_poll_gpu.sh` | Rapid GPU allocation polling with `COLAB_CLI_ASSIGN_RETRIES=0`, auto-skipping busy GPU types to prevent `412` errors | `bash scripts/colab_poll_gpu.sh --gpus "L4 A100" --interval 30` |
| `colab_fuse.sh` | Local detached background fuse triggering `colab stop` at deadline, preventing accidental quota burn | `bash scripts/colab_fuse.sh --minutes 90` |
| `merge_clips.py` | Zero-cost local `ffmpeg` mastering: dimension unification, silent track padding, concat, BGM ducking, `-14 LUFS` loudness norm | `python3 scripts/merge_clips.py -o 05_deliverables/final.mp4 --aspect 16:9 03_enhanced/shot_*.mp4` |
| `sync_drive.sh` | One-click bi-directional sync between local workspace and Google Drive (auto-ignores weights & test pilots) | `bash scripts/sync_drive.sh ./demo` (add `--pull` to download) |

---

## 6 Production Guardrails

1. **Lock Keyframes Before Animation**: When characters or complex scenes are involved, never blind-prompt pure text-to-video. Lock a clear frontal keyframe first, specifying start and end frames for smooth loops.
2. **Require ≥720p for Faces**: Landscape scenes can be generated at 360p to save credits and upscaled later. However, scenes featuring distant human faces must never start below 720p (insufficient pixel density causes facial distortion).
3. **Do Not Route Native Flow 1080p to Colab**: Flow membership includes native 1080p upscaling (free under 10 seconds). Reserve Colab L4 for external footage, Pro 4K mastering, 60fps interpolation, or face restoration.
4. **Pilot 1-Frame / 2-Seconds First**: For high-cost GPU renders or batch pipelines, always test a brief sample in `02_raw_clips/pilot/` to verify VRAM headroom and visual balance before executing full runs.
5. **Colab Connection & Budget Protection**: Long-running jobs must set `--timeout 900` or run in remote background sessions. Download model weights to cloud scratch disks with `aria2c` (avoid Google Drive FUSE mounts). Feed batched tasks continuously to reuse initialized environments, pull outputs back to local storage, and verify shutdown.
6. **Strict Compliance**: Open models must adhere to Google Colab Terms of Service (prohibiting unauthorized deepfakes and fraudulent content) as well as respective model open-source licenses.

---

## Getting Started

### 1. Install Skill into Your Agent (Recommended)

Install globally across all supported AI Agents (Antigravity / Claude Code / Codex / Cursor):

```bash
npx skills add yangyaDu/google-ai-video-skill --skill google-ai-video-studio -g
```

Or manually copy `skills/google-ai-video-studio/` into your agent configuration directory:
- Universal: `~/.agents/skills/google-ai-video-studio/`
- Antigravity / `agy` CLI: `~/.gemini/config/skills/google-ai-video-studio/`
- Claude Code: `~/.claude/skills/google-ai-video-studio/`

### 2. Prerequisites (Installed On-Demand)

You **do not** need to install every tool upfront—the skill automatically runs `preflight.sh` during corresponding phases and guides installation when needed:
- **Local Video/Audio Mastering (Recommended)**: `brew install ffmpeg`
- **Google Flow Automation (Optional)**: `uv tool install gflow-cli` → `gflow auth login --browser chrome`
- **Google Colab GPU Dispatch (Optional)**: `uv tool install google-colab-cli` → `colab usage` (macOS users can pair with [`Colab Tools.app`](https://github.com/LJMStark/Colab-Tools))

### 3. Example Prompts for Your Agent

- **No initial direction**: `"I want to create a short video using my Google AI Pro subscription, but I haven't settled on a topic yet. Use google-ai-video-studio to profile my preferences and generate a Gemini App Deep Research prompt."`
- **Have an idea and need planning**: `"I want to produce a 30-second realistic cyberpunk night market video (9:16 vertical). Use google-ai-video-studio to generate a Gemini Deep Research planning prompt."`
- **Have assets/plan and ready to produce**: `"I have prepared the shot breakdown and reference images. Use google-ai-video-studio to scaffold the workspace and generate the video using the most cost-effective Pro tier routing."`

---

## Repository Structure

```text
google-ai-video-skill/
├── LICENSE
├── README.md                                       # Chinese documentation
├── README_EN.md                                    # English documentation
├── scripts/
│   └── install.sh                                  # Multi-agent local installer
└── skills/
    └── google-ai-video-studio/
        ├── SKILL.md                                # Anthropic spec entrypoint (v1.3.1)
        ├── references/
        │   ├── gemini-deep-research-guide.md       # Local taste profiling & Gemini 2-step prompt templates
        │   ├── workspace-layout.md                 # Single/series workspace specs & Google Drive storage strategy
        │   ├── tier-quotas-and-routing.md          # Tier quota tables & Flow/Colab/ffmpeg routing matrix
        │   ├── setup-tools.md                      # gflow / colab / ffmpeg lazy preflight & install recipes
        │   └── colab-and-ffmpeg-recipes.md         # Real-ESRGAN / Blender / MiniMax H3 recipes
        └── scripts/
            ├── init_project.sh
            ├── preflight.sh
            ├── colab_poll_gpu.sh
            ├── colab_fuse.sh
            ├── merge_clips.py
            └── sync_drive.sh
```

## License

[MIT License](LICENSE)
