# Engineering Video Workspace & Google Drive Storage Spec

Organize assets and outputs in a deterministic, resumable workspace directory supporting both **single videos** and **multi-episode series**, paired with **Google Drive** for durable storage.

## 1. Single-Video Workspace

Initialize with:
```bash
bash scripts/init_project.sh ./my-video --tier pro --aspect 16:9 --fps 24
```

```text
my-video/
├── plan.md                   # Production Plan & storyboard pasted from Gemini App
├── manifest.json             # Resumable state machine (tier, per-shot route/status, cost ledger)
├── 00_inputs/                # READ-ONLY user source files (agent NEVER overwrites)
│   ├── refs/                 # Character sheets, style references, source paintings/photos
│   ├── clips/                # User clips to upscale, restyle, or merge
│   ├── audio/                # Voiceovers, BGM tracks, SFX
│   └── data/                 # Optional 3D models, GIS/OpenStreetMap data, Blender files
├── 01_keyframes/             # Stage 1 (Lock Space): shot_01_start.png, shot_01_end.png
├── 02_raw_clips/             # Stage 2 (Add Motion): raw clips from Flow / Colab
│   └── pilot/                # 1-frame / 2-second sanity tests (excluded from final merge & Drive sync)
├── 03_enhanced/              # Stage 3 (Enhance): 1080p/4K upscaled, 60fps, or face-restored clips
├── 04_audio_subs/            # Final BGM, voiceover, SRT subtitles
├── 05_deliverables/          # Stage 4 (Deliver): final MP4s from scripts/merge_clips.py
└── logs/                     # Colab polling logs, safety-fuse logs, balance snapshots
```

## 2. Multi-Episode Series Workspace

When producing a recurring IP or multi-episode series (`ep01`, `ep02`, ...), promote cross-episode assets into a top-level `shared/` library so characters, visual style, and intros stay 100% consistent:

```bash
# Initialize series + ep01
bash scripts/init_project.sh ./my-series --series --tier pro --aspect 9:16 --fps 24

# Add subsequent episodes anytime
bash scripts/init_project.sh ./my-series --add-episode ep02
```

```text
my-series/
├── series.json               # Series index (tier, global spec, Drive archive path, episode list)
├── shared/                   # Cross-episode read-only assets (reused by all episodes)
│   ├── visual_bible.md       # Recurring character/lighting/palette anchors & Flow Character IDs
│   ├── characters/           # Turnarounds, front-facing character sheets
│   ├── style_refs/           # Shared style anchor images
│   ├── audio/                # Theme BGM, signature transition SFX
│   └── templates/            # Reusable intro.mp4 / outro.mp4
└── episodes/
    ├── ep01/                 # Standard 00_inputs ~ 05_deliverables + plan.md + manifest.json
    └── ep02/
```

**Series Optimization Tips**:
- **Colab Cross-Episode Batching**: When an L4 GPU is already warm with ComfyUI/weights loaded, batch matching shots across `ep01`–`ep03` in one session before shutting down.
- **Template Wrapping**: Pass `shared/templates/intro.mp4` and `outro.mp4` alongside `03_enhanced/shot_*.mp4` into `scripts/merge_clips.py` for consistent series packaging.

## 3. Smart Google Drive Storage Strategy (2TB / 5TB / 20TB Plans)

Google AI subscriptions include generous Google Drive storage. Use it strategically—**archive assets & finished clips to Drive, never stream 20GB+ model weights over Drive FUSE during GPU inference**:

| What to Store on Google Drive | Why |
| :--- | :--- |
| ✅ `00_inputs/`, `shared/` (characters, visual bible, intro/outro) | Durable single source of truth across machines & episodes |
| ✅ `01_keyframes/`, `03_enhanced/`, `05_deliverables/`, `plan.md`, `manifest.json` | Survives Colab `/content/` resets and frees local laptop SSD |
| ❌ 20GB–42GB AI model weights (`*.safetensors`, `*.ckpt`, `*.gguf`) | Download directly to Colab VM local NVMe disk with `aria2c`; FUSE symlinks cause stalls |
| ❌ Temporary `pilot/` clips & intermediate PNG frame dumps | Ephemeral scratch data; keep Drive clean |

- **Local → Drive / Drive → Local Sync**:
  ```bash
  bash scripts/sync_drive.sh ./my-series          # Push assets & deliverables to Drive
  bash scripts/sync_drive.sh ./my-series --pull   # Pull back on another machine
  ```
- **From Colab Runtimes**: Mount Drive (`/content/drive/MyDrive/GoogleAIVideoStudio/<project>/`) only to **copy finished clips out of `/content/` immediately after each shot finishes**, before stopping the VM.
