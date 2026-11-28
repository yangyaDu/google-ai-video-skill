# Colab GPU & Local FFmpeg Production Recipes

Practical, battle-tested recipes for Mode B execution.

## 1. Colab GPU Allocation & Anti-Burn Rules

### Error Code Meanings
- **`503`**: Requested GPU is temporarily out of stock in the region (common during evening peaks).
- **`412`**: Your account **already holds a runtime of the same GPU type** (you cannot hold two L4s or two T4s simultaneously, but you *can* hold `1× T4 + 1× L4` simultaneously).
- **Quota / eligibility error**: Tier cannot access that GPU (e.g., `H100` on Google AI Pro).

### Fast Polling Without 3-Minute Hangs
When using `google-colab-cli`, disable built-in 3-minute retry backoff so polling switches GPUs quickly:
```bash
COLAB_CLI_ASSIGN_RETRIES=0 colab new --gpu L4
```
- Best off-peak allocation windows (Beijing Time): **06:00–11:00** and **14:00–20:00**.
- If running macOS **`Colab Tools.app`**, prefer letting it manage polite queueing, live CU monitoring, keepalive, and idle auto-shutdown.

### Long-Running Command Safety
- Always pass `--timeout 900` (or run inside `nohup ... > run.log 2>&1 &` on the remote VM and poll every 60s) so 30s of silent GPU inference does not disconnect `colab exec` and trick an agent into spawning a duplicate VM.
- Before shutting down, **always pull outputs from `/content/`** (VM disk is wiped on disconnect) and verify no orphan runtime remains:
  ```bash
  colab stop
  colab sessions
  ```

---

## 2. Recipe: Zero-Disk-Bloat Video Upscaling on Colab L4 (Real-ESRGAN)

Use this **only** for non-Flow videos, Pro→4K upscaling, 60fps interpolation, or custom face restoration (never for Flow clips going to 1080p).

Key engineering rules:
1. Verify GPU first: `nvidia-smi` (confirm L4 ~24 GB VRAM).
2. Stream frames directly from `ffmpeg` → GPU inference → `ffmpeg` (`h264_nvenc`) via pipes; **do not write thousands of PNG frames to disk**.
3. Preserve original audio track (`-map 0:v -map 1:a? -c:a copy`).
4. When upscaling `720p × 4` (intermediate `5120×2880`), set inference **batch size = 1** to avoid L4 VRAM OOM.
5. **Pilot test 2 seconds first** (`-t 2`) before running the full video.

---

## 3. Recipe: Blender 3D Camera Base (Colab L4) → Flow V2V Restyle

Use when a shot requires long, drift-free architectural or aerial camera motion:
1. Build deterministic camera path and 3D geometry in Blender (e.g., OpenStreetMap / city data or procedural scene).
2. Render 1 test frame on Colab L4 to verify framing, lighting, and Cycles GPU acceleration.
3. Render the full base sequence (e.g., 144 frames @ 24fps ≈ 2.7 CU on L4) and download.
4. Feed the rendered base clip into **Google Flow (`gflow-cli`)** for video-to-video photorealistic restyling.

---

## 4. Recipe: Open-Source Video Models (ComfyUI + MiniMax H3 on Colab L4)

Use when conserving Flow AI Credits or generating batch clips with native stereo audio:
1. Download weights (~42 GB) directly to VM local temp disk with `aria2c` (explicit `-o <exact_filename>` so Hugging Face redirects do not save hash filenames).
2. **Never** symlink 20GB+ base weights directly over Google Drive FUSE during inference.
3. Lock the first frame with a clean, high-detail front-facing keyframe image before running video generation.
4. Keep the L4 VM alive across consecutive clips in the same batch (0s re-deploy, ~1.6 CU per 12s clip), then download all outputs and stop immediately.

---

## 5. Recipe: Local `ffmpeg` Multi-Clip Merge & Delivery (Zero Cloud Cost)

Always perform clip assembly locally on the user's machine.

### Normalize Clips to Matching Spec (1080p, 24fps, yuv420p, 48kHz stereo)
```bash
ffmpeg -i input.mp4 \
  -vf "scale=1920:1080:force_original_aspect_ratio=decrease,pad=1920:1080:(ow-iw)/2:(oh-ih)/2,fps=24" \
  -c:v libx264 -crf 18 -preset medium -pix_fmt yuv420p \
  -c:a aac -b:a 192k -ar 48000 -ac 2 \
  normalized_01.mp4
```

### Lossless Concatenation of Normalized Clips
```bash
# files.txt:
# file 'normalized_01.mp4'
# file 'normalized_02.mp4'
ffmpeg -f concat -safe 0 -i files.txt -c copy merged.mp4
```

### Loudness Normalization (Streaming Standard -14 LUFS)
```bash
ffmpeg -i merged.mp4 -c:v copy -af loudnorm=I=-14:TP=-1.5:LRA=11 final_delivery.mp4
```
