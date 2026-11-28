# Google AI Video Studio

<p align="center">
  <b>简体中文</b> | <b><a href="README_EN.md">English</a></b>
</p>

> 一个面向 **Google AI 全档位订阅用户**（Free / Plus / Pro / Ultra）的通用 AI 视频制作 Agent Skill。  
> 严格遵循 **Anthropic Agent Skills 开放规范**，原生兼容 **Antigravity (`agy`)、Claude Code、Codex、Cursor、OpenCode**。

很多 Google AI 订阅用户手里同时握着 **Gemini App、Google Flow 积分、Colab 算力单元（CU）和本机电脑** 四个独立资源池，却常常不知道怎么搭配：要么用昂贵的 Flow 积分干本地 `ffmpeg` 就能免费干的活，要么直接拿一句话盲抽视频导致“脸崩、楼歪、像 PPT”，要么忘了关 Colab 显卡一晚上烧光几十算力分。

**Google AI Video Studio** 把整套视频生产抽象成一套**「思考与执行解耦、按订阅档位自动算账」**的工程化工作流：
- **Agent 与 Gemini App** 只做需要思考、审美、热点调研与分镜策划的活；
- **内置 `scripts/` 脚本** 接管所有重复、易错、确定性的脏活累活（建目录、查环境、抢 GPU、防忘关机保险丝、本地无损合并交付）。

---

## 核心全景：从 0 选题到成品视频交付

```mermaid
flowchart TD
    S0["0. 确认档位与起点"] --> Q{"已有素材/方案？"}

    Q -->|"否"| P1["1. 本地提炼偏好画像"]
    P1 --> P2["2. Gemini 深研：5 方向 → 分镜 Plan"]
    P2 --> P3

    Q -->|"是"| P3["3. 建目录 & 环境自检"]
    P3 --> P4["4. 锁首帧定妆图"]
    P4 --> P5["5. 2秒试跑 & 分镜出片"]
    P5 --> P6["6. 按需超分增强"]
    P6 --> P7["7. 本机合成 & Drive 归档"]
```

### 流程说明

**0. 确认档位与起点**  
识别 Google AI 订阅档位（Free / Plus / Pro / Ultra）与项目形态（单视频或系列连载），锁定可用积分与显卡范围。

**1. 本地提炼偏好画像**  
通过 30 秒快问，或直接丢 3～5 条喜欢的抖音/B站/YouTube 链接或点赞截图，凝练出个人审美偏好（不索取隐私 Cookie）。

**2. Gemini 深研：5 方向 → 分镜 Plan**  
在 Gemini App 开启 Deep Research（0 消耗 Flow 积分与 Colab 算力），联网结合平台热点先出 5 个方向，选定后同对话生成完整分镜 Plan。

**3. 建目录 & 环境自检**  
运行 `init_project.sh` 初始化 `00_inputs`～`05_deliverables`（系列模式自动建 `shared/`），再跑 `preflight.sh` 查本机工具，缺啥才引导装啥。

**4. 锁首帧定妆图**  
用 Google Flow（Imagen / Nano Banana）先出清晰正面定妆首帧图，锁死人物颜值与画风（系列作品复用 `shared/characters/`）。

**5. 2 秒试跑 & 分镜出片**  
先在 `pilot/` 跑 1 帧或 2 秒验证构图与显存（含人脸 ≥720p 起步），再按性价比分流：常规质感走 Flow (Veo)，精准 3D 运镜走 Colab Blender → Flow，省积分批量走 Colab L4 (ComfyUI + H3)。

**6. 按需超分增强**  
Flow 自产且在档位上限内直接走 Flow 原生超分；外部视频、Pro 升 4K、60fps 补帧或修脸再走 Colab L4 管道超分。

**7. 本机合成 & Drive 归档**  
用 `merge_clips.py` 在本机零成本无损合并（可套系列片头片尾）、混 BGM 并做 `-14 LUFS` 响度均衡；最后用 `sync_drive.sh` 归档到 Google Drive，并确认 Colab 停机归零。

---

## 各档位 Google AI 权益怎么分配最划算？

Skill 会先确认你当前的订阅档位，再按不同资源池的边际成本自动做路由决策：

| 订阅档位 | Gemini App（策划深研） | Google Flow（主力出图/出片） | Google Colab（重算力/开源模型） | 推荐主力打法 |
| :--- | :--- | :--- | :--- | :--- |
| **Free** | 免费滚动额度 | 每日 **50 刷新积分**（不结转） | `0 CU`（免费排队 CPU/T4） | Gemini 策划 + 每日 50 积分试跑 + 本地 `ffmpeg` |
| **Google AI Plus** | 更高滚动额度 | 每日 50 + **200 积分/月** | 需按量另购 CU | 优先用 `Veo 3.1 Lite` (10 积分/条) / `Omni Flash 1.2`，合成全走本机 |
| **Google AI Pro** | 高滚动额度 | 每日 50 + **1,000 积分/月**<br/>原生超分上限 **1080p** | **200 CU/月**（90 天有效）<br/>主力 **L4 (24GB)**，跳过 H100 | **性价比黄金组合**：Flow (`Omni Flash 1.2` / `Veo 3.1 Lite`) + 1080p 原生超分；Colab L4 管 4K/60fps/Blender/MiniMax H3 |
| **Google AI Ultra** | 最高滚动额度 | 每日 50 + **10,000–25,000+ 积分/月**<br/>原生超分上限 **4K** | **1,000–2,000 CU/月**<br/>支持 **A100 / G4 / H100** | 效率与画质优先：Flow 直出 4K；Colab 高配卡跑重型 3D 与批量开源模型 |

> **关键常识**：Gemini App 走的是独立的 5 小时/周滚动额度，**不会扣除你的 Flow 月度积分或 Colab CU**；因此把前期全网热点调研和写长分镜全部交给 Gemini App Deep Research 是最划算的。

---

## 工程化视频项目目录规范（支持单视频 & 系列连载）

交付给 Agent 生产时，所有素材与中间产物按 `00_`–`05_` 流水线顺序严格隔离，既不污染原素材，又支持**单镜返工、断点续跑与跨集复用**。

### 单视频模式（`init_project.sh ./my-video`）
```text
my-video/
├── plan.md                   # 从 Gemini App Deep Research 贴回来的分镜方案
├── manifest.json             # 生产状态机（档位、每镜路由/状态、积分与CU记账，断线可续跑）
├── 00_inputs/                # 【只读】用户自带原始素材，Agent 绝不覆写
│   ├── refs/                 # 角色参考图、风格原画
│   ├── clips/                # 待超分/待二创/待合并的外部视频
│   ├── audio/                # 自带配音、BGM、音效
│   └── data/                 # 可选：Blender 工程、3D/GIS 城市数据
├── 01_keyframes/             # 【阶段1·锁空间】按镜号命名的定妆首/尾帧（shot_01_start.png）
├── 02_raw_clips/             # 【阶段2·赋时间】Flow / Colab 生成的原始镜头
│   └── pilot/                # 2秒 / 1帧低成本试跑样片（不混入正片，不同步到 Drive）
├── 03_enhanced/              # 【阶段3·提画质】超分、60fps补帧、修脸后的正片镜头
├── 04_audio_subs/            # 最终采用的 BGM、配音、SRT 字幕
├── 05_deliverables/          # 【阶段4·交付】本机 merge_clips.py 合成的最终成片
└── logs/                     # Colab 抢卡日志、自动停机保险丝日志、余额快照
```

### 系列视频模式（`init_project.sh ./my-series --series` & `--add-episode ep02`）
把跨集不变的 IP 资产抽到顶层 `shared/`，每集自动复用同一套主角与片头片尾，Colab 抢到一次 L4 还可**跨集连续喂活**：
```text
my-series/
├── series.json               # 系列总账本（档位、全局画幅、Drive归档路径、分集索引）
├── shared/                   # 【全系列共享资产】锁死 IP 一致性
│   ├── visual_bible.md       # 系列视觉圣经（固定主角/光影/色调词与 Flow Character ID）
│   ├── characters/           # 主角定妆照、三视图
│   ├── style_refs/           # 统一画风参考图
│   ├── audio/                # 系列主题 BGM、招牌转场音效
│   └── templates/            # 固定片头 intro.mp4 / 片尾 outro.mp4
└── episodes/
    ├── ep01/                 # 标准单集工程（00_inputs ~ 05_deliverables + plan.md + manifest.json）
    └── ep02/
```

### 合理利用 Google Drive 大容量存储（Pro 2TB/5TB · Ultra 20TB）
* **该存进 Drive 的**：`00_inputs/` 原始素材、`shared/` 系列共享资产、`01_keyframes/` 定妆图、`03_enhanced/` 增强镜头、`05_deliverables/` 最终成片与 `plan.md`/`manifest.json` —— 解决 Colab `/content/` 关机清空痛点，同时不占满本机硬盘。
* **绝不放进 Drive 直接推理的**：20GB–42GB 的开源模型主权重（`*.safetensors`/`*.gguf`）一律用 `aria2c` 拉到 Colab 临时高速盘跑，不走 Drive FUSE 软链防卡死；`scripts/sync_drive.sh` 已默认自动排除权重和 `pilot/` 临时废片。

---

## 内置的 6 个确定性脚本（`scripts/`）

不需要 Agent 每次现编命令，直接调用经过验证的零依赖脚本：

| 脚本 | 作用 | 示例命令 |
| :--- | :--- | :--- |
| `init_project.sh` | 1 秒初始化单视频或系列工程目录（`--series` / `--add-episode`）与 `manifest.json` | `bash scripts/init_project.sh ./demo --series --tier pro --aspect 9:16` |
| `preflight.sh` | 一键检测本机 `gflow`、`colab`、`ffmpeg`、`uv` 与 `Colab Tools.app` 并返回 JSON | `bash scripts/preflight.sh` |
| `colab_poll_gpu.sh` | 带 `COLAB_CLI_ASSIGN_RETRIES=0` 快速轮询抢卡，自动跳过已占用卡型防 `412` | `bash scripts/colab_poll_gpu.sh --gpus "L4 A100" --interval 30` |
| `colab_fuse.sh` | 独立于 Agent 会话的本地 `nohup` 保险丝，到点自动 `colab stop` 防忘关机烧分 | `bash scripts/colab_fuse.sh --minutes 90` |
| `merge_clips.py` | 零成本本机 `ffmpeg` 交付：统一画幅/帧率、补静音轨、无损拼接、混 BGM、`-14 LUFS` 响度均衡 | `python3 scripts/merge_clips.py -o 05_deliverables/final.mp4 --aspect 16:9 03_enhanced/shot_*.mp4` |
| `sync_drive.sh` | 一键同步本地视频工程与 Google Drive（自动排除模型大权重和 `pilot/` 废片） | `bash scripts/sync_drive.sh ./demo`（加 `--pull` 反向拉回） |

---

## 内置的 6 条实战防踩坑护栏

1. **先锁首帧再动起来**：有固定主角或复杂场景时，绝不直接文生视频盲抽；先出清晰正面定妆首帧图，需要循环时显式指定尾帧。
2. **有人脸 ≥ 720p 起步**：纯风景可用 360p 省积分再超分；只要画面含远景小人脸，绝不能从 360p 超分（像素太少会导致 AI 瞎猜成鬼畜脸）。
3. **Flow 自产 1080p 不绕 Colab**：Flow 会员自带 1080p 原生超分（10 秒内免费），只有外部视频、Pro 升 4K、60fps 补帧或修脸才值得开 Colab L4。
4. **先 1 帧 / 2 秒试跑，再跑全量**：高成本 GPU 渲染或批量任务先跑样片存进 `02_raw_clips/pilot/`，验证显存和构图后再放量。
5. **Colab 防断线与防烧钱**：长任务必须 `--timeout 900` 或远端后台跑；大权重用 `aria2c` 下到云端临时盘（别放 Google Drive FUSE）；同批次连续喂活复用环境，结束必须拉回 `/content/` 成品并确认停机。
6. **严守合规底线**：开源模型虽无平台内容拦截，但仍须遵守 Google Colab 服务条款（禁止未经授权的 Deepfake / 欺诈）及对应开源模型许可。

---

## 快速开始

### 1. 安装 Skill 到你的 Agent（推荐）

使用通用 Skills CLI 一键全局安装到本机已检测的 Agent（Antigravity / Claude Code / Codex / Cursor）：

```bash
npx skills add yangyaDu/google-ai-video-skill --skill google-ai-video-studio -g
```

或者手动将 `skills/google-ai-video-studio/` 复制到对应目录：
- 通用目录：`~/.agents/skills/google-ai-video-studio/`
- Antigravity / `agy` CLI：`~/.gemini/config/skills/google-ai-video-studio/`
- Claude Code：`~/.claude/skills/google-ai-video-studio/`

### 2. 前置工具（按需安装，Skill 内置引导）

你**不需要**提前装齐所有工具——Skill 会在执行到对应环节时自动运行 `preflight.sh` 并按需引导安装：
- **本机剪辑合并（推荐必装）**：`brew install ffmpeg`
- **Google Flow 自动化（可选）**：`uv tool install gflow-cli` → `gflow auth login --browser chrome`
- **Google Colab GPU 调度（可选）**：`uv tool install google-colab-cli` → `colab usage`（macOS 可选搭配桌面监控 [`Colab Tools`](https://github.com/LJMStark/Colab-Tools)）

### 3. 日常怎么向 Agent 下指令？

新开对话后，直接像下面这样说就行：
- **完全没方向**：`我想用我的 Google AI Pro 账号做短视频，但还没定方向，帮我用 google-ai-video-studio 梳理下偏好并给一份去 Gemini App 选方向的提示词。`
- **已有想法要策划**：`我想做一条 30 秒赛博夜市写实短片（9:16 竖屏），用 google-ai-video-studio 给我生成 Gemini Deep Research 策划提示词。`
- **已有素材/Plan 要生产**：`我把 Gemini 生成的分镜方案和参考图准备好了，用 google-ai-video-studio 建好工程目录并按 Pro 档位最省钱的方式帮我出片合并。`

---

## 仓库结构

```text
google-ai-video-skill/
├── LICENSE
├── README.md                                       # 中文说明文档
├── README_EN.md                                    # 英文说明文档
├── scripts/
│   └── install.sh                                  # 本地多 Agent 安装脚本
└── skills/
    └── google-ai-video-studio/
        ├── SKILL.md                                # Anthropic 规范主入口 (v1.3.0)
        ├── references/
        │   ├── gemini-deep-research-guide.md       # 本地偏好提炼 + Gemini 两步式选题/Plan 模板
        │   ├── workspace-layout.md                 # 单视频/系列工程目录 + Google Drive 存储策略
        │   ├── tier-quotas-and-routing.md          # 各档位额度表与 Flow/Colab/ffmpeg 路由矩阵
        │   ├── setup-tools.md                      # gflow / colab / ffmpeg 懒自检与引导安装
        │   └── colab-and-ffmpeg-recipes.md         # Real-ESRGAN / Blender / MiniMax H3 实战配方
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
