# Phase 1: Pre-Production via Local Taste Profile + Gemini App Deep Research

Divide responsibilities cleanly by what each system does best:
- **Local Coding Agent**: Captures the user's private taste/preferences locally (something Gemini App cannot directly access for Douyin/Bilibili) without asking for raw cookies, and formats a precision prompt.
- **Gemini App (Deep Research)**: Performs live web-wide trend research (Douyin / Bilibili / YouTube public trends), proposes 5 tailored directions, and—once the user picks one in the same chat—expands it into an executable Production Plan at **0 Flow credits, 0 Colab CU, and 0 local coding-agent quota**.

---

## Path 1A: User Has NO Direction Yet (0 → 5 Directions → Full Plan)

### Step 1: Extract a Compact "User Taste Profile" Locally
Offer the lightest privacy-safe method (never ask for raw Douyin/Bilibili cookies):
1. **30-Second Quick Q&A (Default)**:
   - 平时刷抖音 / B站 / YouTube 时，哪类视频最容易让你停下来看完？（如名画/历史复活、3D 城市航拍、治愈微观/ASMR、潮玩脑洞短剧、高密度视觉科普等）
   - 目标偏向：**流量变现（强网感快节奏）** 还是 **作品集/电影质感**？
   - 平台偏好（抖音 9:16 / B站 16:9 / YouTube）与当前 Google AI 订阅档位（Free / Plus / Pro / Ultra）？
2. **Link or Screenshot Drop (Higher Precision)**: Invite the user to share 3–5 liked video links or local screenshots of their favorites so the agent can summarize shared visual style, pacing, and hooks.
3. **Optional Authorized Local Browser / MCP**: Only if the user already has a logged-in browser tool or public-feed MCP and explicitly authorizes reading their public favorites.

### Step 2: Hand the User a Two-Turn Gemini App Deep Research Prompt

Fill in the bracketed fields and give the user this copy-ready block:

```markdown
请开启 Deep Research。我将分两步完成视频前期策划，请先只执行【第一步】，等我选定方向后再执行【第二步】。

【我的个人偏好画像与条件】
- 我的观看偏好与审美倾向：<本地 Agent 提炼的偏好画像>
- 目标平台与画幅：<抖音 9:16 / B站 16:9 / YouTube 16:9 或 Shorts>
- 创作目标：<涨粉变现 / 商业广告质感 / 个人作品集>
- 我的 Google AI 订阅档位：<Free / Plus / Pro / Ultra>（拥有 Gemini、Google Flow 与 Colab 算力）

【第一步：全网热点调研 → 输出 5 个差异化视频制作方向】
请联网调研当前抖音、B站、YouTube 上适合「AI 视觉化创作（不依赖真人长时间口播）」的热门高互动赛道，与我的偏好交叉匹配，输出 **5 个差异化视频方向**。
每个方向请包含：
1. 方向名称与核心看点（一句话）
2. 匹配依据（结合了我的哪个偏好 + 哪个平台的当下热点）
3. 第 1 期样片的 15–30 秒具体创意
4. 推荐发布平台、画幅与大致制作难度
5. 结合我的 Google AI 档位，粗略建议哪些环节用 Google Flow、哪些用 Colab

请先输出这 5 个方向并停下来等我选择编号。

【第二步：等我回复选定编号后，直接输出可执行 Production Plan】
当我回复选定方向后，请直接输出以下 5 个模块（用于交给本地 Agent 自动生产）：
1. **爆款结构**：前 3 秒钩子、中段升级/转折、结尾首尾闭环设计。
2. **视觉圣经（Visual Bible）**：英文描述固定主角外貌/服装/光影色板/镜头质感，确保全片一致。
3. **高密度分镜脚本表**（建议每 15 秒 6–10 镜，避免 PPT 感）：
   | 镜号(shot_01起) | 时长(s) | 景别与运镜 | 首帧生图 Prompt (EN) | 视频动态 Prompt (EN) | 音效/环境音/BGM与BPM | 尾帧/转场 | 建议引擎(omni_1_2_flash / veo_3_1_lite / Colab L4) |
4. **声画节拍清单**：BGM 风格、BPM、卡点切镜时间点与 SFX 清单。
5. **试错与避坑标注**：标出哪 1–2 镜先用 Flow 每日 50 刷新积分做 `360p` 2秒试跑验证（人脸镜头必须 ≥720p），并避开已退役或 100 积分/条的 `veo_3_1_quality` 高耗能模型。
```

---

## Path 1B: User Already Has a Concrete Idea (Skip Step 1 → Direct to Plan)

Confirm at most 3 essentials (**platform/aspect**, **duration**, **style & whether human faces appear**), then give the user the **Step 2** block above with their concrete idea filled in directly so Gemini App Deep Research outputs the full Production Plan in a single run.

---

## Handoff Back to Local Agent (Phase 2)

Tell the user:
1. 在 **Gemini App**（`gemini.google.com` 或手机 App）开启 **Deep Research** 跑完上述策划。
2. 拿到最终分镜方案后，直接复制回当前对话。
3. 本地 Agent 将自动运行 `scripts/init_project.sh` 建好标准工程目录并写入 `plan.md` 与 `manifest.json`，正式进入 **Phase 2 生产与交付**。
