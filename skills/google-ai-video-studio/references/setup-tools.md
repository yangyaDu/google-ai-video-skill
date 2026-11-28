# Guided Environment Preflight & Tool Setup

Run preflight checks **lazily**—only check and guide installation for the tools actually required by the user's current task (e.g., if the user only needs Mode A Deep Research planning, **zero** local tools are required; if they only need clip merging, only `ffmpeg` is required).

## 1. Quick Preflight Check

Check only what the planned route needs:
```bash
# Check local executables as needed
command -v gflow || echo "MISSING: gflow"
command -v colab || echo "MISSING: colab"
command -v ffmpeg || echo "MISSING: ffmpeg"
command -v uv || echo "MISSING: uv"
```
- Also check whether a **`gflow` MCP server** is already available in the current agent session before falling back to the `gflow` CLI.
- **Never force-install tools without user consent**, and **never attempt to automate Google login or CAPTCHAs**—always let the user complete interactive OAuth / browser login themselves.

---

## 2. Installing & Connecting `gflow-cli` / `gflow` MCP (Google Flow)

Needed when automating Imagen / Nano Banana keyframes, Veo / Omni video generation, or Flow native upscaling.

1. **Install `gflow-cli`** (prefer `uv` for isolated tool environments):
   ```bash
   # Recommended (uv)
   uv tool install gflow-cli

   # Alternative (pip)
   pip install --user gflow-cli
   ```
   *(If `uv` is missing on macOS: `brew install uv`; Linux/macOS universal: `curl -LsSf https://astral.sh/uv/install.sh | sh`.)*

2. **Authenticate Google Account (interactive — user completes in Chrome)**:
   ```bash
   gflow auth login --browser chrome
   ```
   Verify authentication & remaining Flow credits:
   ```bash
   gflow auth status
   ```

3. **Connect `gflow` MCP Server to the User's Coding Agent**:
   - **Auto-setup** (supported IDEs/agents):
     ```bash
     gflow mcp setup
     ```
   - **Antigravity (`agy`)**:
     ```bash
     agy mcp add gflow "$(command -v gflow)" mcp run
     agy mcp list
     ```
   - **Claude Code**:
     ```bash
     claude mcp add gflow -- "$(command -v gflow)" mcp run
     ```
   - **Generic MCP JSON** (Cursor / Windsurf / Cline / Claude Desktop):
     ```json
     {
       "mcpServers": {
         "gflow": {
           "command": "gflow",
           "args": ["mcp", "run"]
         }
       }
     }
     ```
   - Remind the user to **open a new session or refresh MCP servers** after registering so the new tools appear.

4. **Graceful Fallback**: If the user prefers not to install unofficial `gflow-cli`, output ready-to-paste prompts for the Google Flow web UI (`labs.google/fx/tools/flow`) and continue orchestrating Colab + local `ffmpeg`.

---

## 3. Installing Official `google-colab-cli` (Google Colab GPU)

Needed for Colab L4/A100 upscaling, Blender 3D rendering, or ComfyUI open-source video models.

1. **Install `google-colab-cli`**:
   ```bash
   # Recommended (uv)
   uv tool install google-colab-cli

   # Alternative (pip)
   pip install --user google-colab-cli
   ```

2. **Authenticate & Verify Compute Units**:
   ```bash
   colab usage
   colab status
   ```
   *(First run opens a Google OAuth flow—remind the user to sign in with their Google AI subscription account.)*

3. **Optional macOS Companion (Recommended for GUI monitoring & auto-shutdown)**:
   - On Apple Silicon macOS, users who want menu-bar CU/VRAM monitoring, polite GPU queueing, and idle auto-shutdown can optionally install **`Colab Tools.app`** from `https://github.com/LJMStark/Colab-Tools/releases/latest`.

---

## 4. Installing Local `ffmpeg` (Zero-Cost Merging & Audio Mastering)

Needed for concatenating multi-clip outputs, normalizing frame rates/resolutions, mixing BGM, and loudness normalization.

- **macOS**: `brew install ffmpeg`
- **Ubuntu / Debian**: `sudo apt-get update && sudo apt-get install -y ffmpeg`
- **Windows**: `winget install Gyan.FFmpeg`

Verify with:
```bash
ffmpeg -version
```
