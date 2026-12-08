# AI-skills

个人集中化 AI Agent Skills 仓库（适配 **Antigravity / Gemini**、**Claude Code**、**OpenAI Codex** 等支持 `SKILL.md` 规范的 Agent 环境）。

## 目录结构

```text
AI-skills/
├── skills/                     # 标准单层 Skills 目录（skills/<skill-name>/SKILL.md）
│   ├── nature-*                # Nature 科研工作流套件（25 个）
│   ├── firecrawl*              # Firecrawl 网页检索与情报采集套件（28 个）
│   ├── research-* / social-*   # 学术文献综述与社科/反防御写作（5 个）
│   ├── brainstorming / ...     # Superpowers & Ponytail 开发工作流（22 个）
│   ├── resume-* / academic-cv* # 简历与求职辅导套件（22 个，默认按需启用）
│   └── artifact-template-*     # 文档模板技能（1 个）
├── skills-config.json          # 技能分类清单与默认启停配置（共 103 个技能）
├── sync.sh                     # 本地 / 云端一键同步与反向收集脚本
└── env-setup.sh                # Antigravity 云端容器启动环境配置脚本（含 Python/LibreOffice/CJK 字体）
```

## 快速开始

### 1. 克隆并一键同步到本地 Agent 目录

```bash
git clone https://github.com/alk-zhao/AI-skills.git
cd AI-skills
chmod +x sync.sh

# 默认同步到 ~/.agents/skills（自动跳过 ~/.gemini/skills 已激活的同名非 nature 技能，避免重复加载）
./sync.sh
```

常用同步参数：

```bash
# 拉取 GitHub 最新更新并同步
./sync.sh --pull

# 启用全部 103 个技能（包含默认按需启用的 career-resume 求职简历类技能）
./sync.sh --enable-all

# 仅同步指定分类（可重复传参）
./sync.sh --category nature-research --category academic-writing

# 同步到 Claude Code 或 Gemini 指定目录
./sync.sh --target ~/.claude/skills --force
./sync.sh --target ~/.gemini/skills --force

# 本地开发模式：使用软链接挂载，修改即时生效
./sync.sh --symlink

# 反向收集：将本地 ~/.agents/skills 与 ~/.gemini/skills 中的修改回收到本仓库以便提交
./sync.sh --collect
```

### 2. Antigravity Project 云端环境连接配置

1. **绑定仓库到 Project Resources**：在 Antigravity Project 的资源管理中添加 GitHub 仓库 `alk-zhao/AI-skills`（新容器启动时将自动预克隆至 `/home/antigravity/alk-zhao/AI-skills` 并获得 Git 推送权限）。
2. **配置 Environment Setup 脚本**：将本仓库根目录下的 `env-setup.sh` 内容配置为 Project 的启动脚本，容器启动时将自动：
   - 安装 LibreOffice、Pandoc、Poppler 与 Noto CJK 中文字体；
   - 初始化 `/home/antigravity/.venvs/skills-python` 共享科研 Python 运行时；
   - 从 `alk-zhao/AI-skills` 秒级同步全部启用技能到 `~/.agents/skills`（替代原先从 Google Drive 逐文件下载的方式）。

## 技能分类总览（103 个）

| 分类 (`category`) | 数量 | 代表技能 | 默认状态 |
| :--- | :---: | :--- | :--- |
| `nature-research` | 25 | `nature-writing`, `nature-academic-search`, `nature-citation`, `nature-figure`, `nature-literature-pipeline`, `nature-paper-xray`, `nature-shared` 等 | 启用 |
| `firecrawl` | 28 | `firecrawl`, `firecrawl-deep-research`, `firecrawl-research-papers`, `firecrawl-scrape`, `firecrawl-crawl` 等 | 启用 |
| `dev-workflow` | 22 | `using-superpowers`, `writing-plans`, `subagent-driven-development`, `systematic-debugging`, `ponytail*`, `frontend-slides` 等 | 启用 |
| `academic-writing` | 5 | `research-systematic-literature-review`, `research-lr-ra`, `social-science-writing`, `anti-defensive-writing` 等 | 启用 |
| `artifact-templates` | 1 | `artifact-template-data-analyst` | 启用 |
| `career-resume` | 22 | `academic-cv-builder`, `resume-tailor`, `cover-letter-generator`, `interview-prep-generator` 等 | 默认按需（`--enable-all` 或 `--category career-resume` 启用） |

## 安全说明

- 仓库内不包含任何 API Key、OAuth Token 或 `.env` 密钥文件；需要外部服务密钥（如 OpenAI / Scopus / Firecrawl）时，请通过运行环境环境变量或 Antigravity Credential Card 注入。
