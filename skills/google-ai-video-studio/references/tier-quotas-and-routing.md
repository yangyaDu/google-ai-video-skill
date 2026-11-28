# Google AI Subscription Tiers, Quotas & Routing Matrix

Use this reference to adapt video production strategy and cost guardrails to the user's actual Google AI subscription tier.

## 1. Tier Capability & Quota Reference

| Tier | Flow Monthly AI Credits | Flow Native Upscale Ceiling | Colab Monthly Compute Units (CU) | Recommended Colab GPUs | Routing Bias |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Free** | `50 daily` (non-rollover) | Limited | `0 CU` (dynamic free CPU / queued T4) | CPU / free T4 only | Heavy reliance on Gemini App free quotas + daily 50 credits + local `ffmpeg` |
| **Google AI Plus** | `50 daily` + **200 / month** | 1080p (plan-dependent) | Pay-as-you-go if purchased separately | T4 / L4 (if CU available) | Conserve Flow credits strictly; use `veo_3_1_lite` / `omni_1_2_flash`; assemble locally |
| **Google AI Pro** | `50 daily` + **1,000 / month** | **1080p** (≤10s native upscale free; 1 credit/s beyond) | **200 CU / month** (90-day validity, stackable) | **L4 (24GB)** primary; **T4 (16GB)** fallback; **A100** off-peak; **skip H100** (denied) | Balanced hybrid: Flow (`omni_1_2_flash` / `veo_3_1_lite`) + 1080p native upscale; Colab L4 for external/4K/60fps upscale, Blender 3D, and MiniMax H3 batching |
| **Google AI Ultra (5x / 20x)** | `50 daily` + **10,000 – 25,000+ / month** | **4K native** | **1,000 – 2,000 CU / month** (90-day validity) | **L4 / A100 / G4 (96GB) / H100** + 24h background execution | Speed & quality first: Flow native 4K directly; Colab A100/G4/H100 for heavy Blender/ComfyUI/custom LoRA pipelines |

> **Important Quota Separation Rule**:
> - **Gemini App** (chat, Deep Research, built-in quick image/video) uses rolling 5-hour / weekly rate windows and **does not deduct** from Flow's monthly AI Credits or Colab's monthly CU.
> - **Google Flow (`gflow-cli` / web)** deducts from the monthly **AI Credits** ledger.
> - **Google Colab (`colab` CLI / `Colab Tools`)** deducts from **Compute Units (CU)** (90-day expiration per grant).
> - Only separately purchased **AI Credit top-up packs** are shared across Gemini App, Flow, and Antigravity.

## 2. Task-to-Tool Decision Matrix

| Task | Best Tool | Cost Benchmark | Notes / Guardrails |
| :--- | :--- | :--- | :--- |
| Idea research, competitor breakdown, storyboard & prompt writing | **Gemini App Deep Research** | **0 Flow credits, 0 CU** | Best for Mode A (no assets); outputs structured Plan to paste back |
| Character-locked keyframes & style frames | **`gflow` MCP / CLI** (Imagen / Nano Banana) | Low Flow credits | Always lock face/costume before generating video |
| Cinematic I2V / T2V / start-to-end-frame loops | **`gflow` MCP / CLI** (Veo / Omni) | ~1 credit/s (360p) to 3+ credits/s (720p+) | Pure scenery can test at low res; **human faces must start ≥720p** |
| Upscaling a Flow-generated clip to 1080p (Pro) or 4K (Ultra) | **Flow native upscale** | Free (≤10s) or 1 credit/s | **Never** spin up Colab just to upscale Flow clips within Flow's tier ceiling |
| Upscaling non-Flow clips, Pro→4K, 60fps interpolation, face restore | **Colab L4** (Real-ESRGAN / GFPGAN) | **0.1 – 0.5 CU** per 30s clip | Pipe ffmpeg → GPU → `h264_nvenc`; batch size = 1 on 720p×4 to avoid OOM |
| Exact multi-second architectural/aerial camera motion | **Colab L4 (Blender)** → **Flow V2V** | **~2.7 CU** (144 frames) + Flow V2V | Blender locks geometry & camera path; Flow adds photoreal lighting/texture |
| Zero-Flow-credit batch shorts / open-source video models | **Colab L4 / A100** (ComfyUI + MiniMax H3 / Wan) | **~1.6 – 2.2 CU** per 12–15s clip with audio | Keep VM warm for consecutive clips (0s re-deploy); obey ToS & license |
| Multi-clip concatenation, transitions, BGM mixing, subtitles | **Local `ffmpeg`** | **0 Flow credits, 0 CU** | Always run locally; normalize fps, resolution, `yuv420p`, and audio loudness |

## 3. Colab GPU Cost & Selection Cheat Sheet

| GPU | VRAM | Typical Rate (CU/hr) | Best Use |
| :--- | :--- | :--- | :--- |
| **CPU** | — | ~0.08 | Pure Python/Pillow/FFmpeg prep & testing |
| **T4** | 16 GB | ~1.1 – 1.6 (paid) | Instant fallback, audio transcription, light upscaling (too slow for heavy video/Blender) |
| **L4** | 24 GB | ~3.0 – 4.8 | **Pro workhorse**: quantized video models (MiniMax H3), Real-ESRGAN, Blender Cycles |
| **G4** | 96 GB | ~6.4 – 10.0 | Ultra-large models / heavy multi-model workflows (hard to allocate) |
| **A100** | 40 / 80 GB | ~10.5 – 15.0 | Heavy training / fast batch rendering (often cheaper per job than slow T4) |
| **H100** | 80 GB | ~18.0 | Ultra tier only (Pro accounts are rejected immediately) |

**Counter-intuitive cost rule**: For heavy rendering (e.g., Blender or long upscales), a faster GPU (`L4` / `A100`) often costs **fewer total CU** than a slow `T4` because runtime shrinks dramatically.

## 4. Flow Model Lifecycle & Credit Pricing (Avoid Deprecated Burn Traps)

Run `gflow models --json` (or `gflow_list_models`) before dispatching jobs. As of late 2026:

* **Retiring on `2026-12-05` (DO NOT rely on for new pipelines)**:
  * `veo_3_1_quality` — **100 credits/clip**, `ref_cap: 0` (Pro's 1,000/mo pool only yields 10 rolls; never use for blind trial-and-error).
  * `veo_3_1_fast` — **20 credits/clip** (10 on Ultra).
  * `omni_flash` (Omni Flash 1.1).
* **Active Primary Video Models (`retires_on: null`)**:
  * **`omni_1_2_flash` (Omni Flash 1.2)** — `3–15s`, up to **7 reference images**. Dynamic cost: `360p` = **1 credit/s** (use daily 50-credit pool for pilots!), `720p` = **3 credits/s** (`11–15s` extensions = 6 credits/s).
  * **`veo_3_1_lite` / `veo_3_1_lite_lower_priority`** — `4 / 6 / 8s` at `720p`, up to **3 reference images**. Flat **10 credits/clip** (5 credits on Ultra).
* **Active Keyframe Image Models**:
  * **`NARWHAL` (`Nano Banana 2.1`, default)** & **`GEM_PIX_2` (`Nano Banana Pro`)** — up to **10 reference images**, low credit cost; always lock keyframes here before video generation.
