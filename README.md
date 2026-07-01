# Claude Code CLI (精简版)

<p align="center">
  <strong>基于 Claude Code 泄露源码的精简 CLI 工程，保留核心 AI Agent 能力、技能系统与 MCP 协议支持</strong>
</p>

<div align="center">

[![License](https://img.shields.io/github/license/NanmiCoder/cc-haha)](LICENSE)
[![中文](https://img.shields.io/badge/🇨🇳_中文-当前-blue)](README.md)

</div>

---

## 项目简介

本项目是 [claude-code-haha](https://github.com/NanmiCoder/cc-haha) 的**纯 CLI 精简版本**。移除了桌面端应用、IM 适配器和文档系统，专注于提供**轻量级的 AI Agent CLI**，适合嵌入到 BPM 系统（如魔方网表）中作为 AI Agent 引擎。

### 核心保留能力

| 能力 | 说明 |
|------|------|
| 🤖 **AI Agent 核心** | 完整的工具调用、命令执行、AI 对话能力 |
| 🧩 **技能系统** | 可扩展能力插件、自定义工作流与条件激活 |
| 🔗 **MCP 协议支持** | Model Context Protocol 工具和协议支持 |
| 🛠️ **核心工具集** | Bash、文件操作、Agent、WebFetch 等完整 |
| 📋 **命令系统** | headless 模式、commit、review、goal 等命令 |

---

## 快速开始

### 环境要求

- [Bun](https://bun.sh) >= 1.0 (推荐 1.3+)

### 安装与运行

```bash
# 安装依赖
bun install

# 复制环境变量配置
cp .env.example .env
# 编辑 .env 文件，配置 ANTHROPIC_API_KEY

# 启动交互式 CLI
./bin/claude-haha

# 查看版本
./bin/claude-haha --version

# 查看帮助
./bin/claude-haha --help
```

---

## 使用方式

### 交互式模式（默认）

直接运行 `./bin/claude-haha` 进入交互式终端界面（Ink TUI），支持多轮对话、工具调用和技能加载。

### Headless 模式（BPM 集成）

适用于嵌入到其他系统中执行一次性任务：

```bash
# 单次执行，输出结果后退出
./bin/claude-haha --print "列出当前目录的文件"

# 指定模型
./bin/claude-haha --model claude-sonnet-4-6 --print "分析 package.json"

# 指定输出格式
./bin/claude-haha --output-format json --print "检查 git 状态"
```

### 简化 Recovery CLI（极简模式）

适用于资源受限环境或纯文本交互：

```bash
# 环境变量控制
CLAUDE_CODE_FORCE_RECOVERY_CLI=1 ./bin/claude-haha
```

---

## 技能系统

技能系统是本项目的核心特性之一，允许通过插件化方式扩展 AI Agent 的能力：

```bash
# 列出可用技能（运行时）
# 在 CLI 中执行: /skills list

# 技能目录
ls src/skills/
```

技能目录 `src/skills/` 包含内置技能，包括：
- 技能加载器 (`loadSkillsDir.ts`)
- 内置技能 (`bundled/`)
- MCP 技能支持 (`mcpSkills.ts`, `mcpSkillBuilders.ts`)

---

## MCP 协议支持

MCP (Model Context Protocol) 支持完整保留，通过 `src/services/mcp/` 提供服务：

- MCP 客户端连接管理
- MCP 工具注册与调用
- 多服务器配置支持

---

## 项目结构

```
├── bin/
│   └── claude-haha              # 启动脚本
├── src/
│   ├── entrypoints/
│   │   └── cli.tsx              # 主 CLI 入口
│   ├── main.tsx                 # 主 TUI 逻辑
│   ├── commands/                # 命令实现
│   ├── tools/                   # 核心工具集
│   │   ├── BashTool/            # Bash 执行
│   │   ├── FileReadTool/        # 文件读取
│   │   ├── FileWriteTool/       # 文件写入
│   │   ├── FileEditTool/        # 文件编辑
│   │   ├── GlobTool/            # 文件搜索
│   │   ├── AgentTool/           # Agent 调用
│   │   ├── SkillTool/           # 技能调用
│   │   ├── WebFetchTool/        # 网络请求
│   │   └── ...                  # 其他工具
│   ├── skills/                  # 技能系统（核心保留）
│   ├── services/
│   │   └── mcp/                 # MCP 协议支持（核心保留）
│   ├── utils/                   # 工具函数
│   └── bootstrap/               # 启动逻辑
├── test-protection/             # 测试保护框架
├── preload.ts                   # 启动预加载
├── package.json                 # 项目配置（精简后）
└── tsconfig.json
```

---

## 开发命令

```bash
# 安装依赖
bun install

# 启动 CLI
./bin/claude-haha

# 运行单元测试
bun test src/tools/BashTool/bashPermissions.test.ts
bun test src/tools/AgentTool/builtInAgents.test.ts

# 运行全部核心测试
bun test src/tools/BashTool/ src/tools/AgentTool/ src/tools/WebFetchTool/ \
  src/commands/ src/utils/ src/cli/

# 运行保护测试套件
./test-protection/scripts/verify-phase.sh phase-3
```

---

## 测试保护

项目包含测试保护框架 (`test-protection/`)，确保核心功能不被意外破坏：

```bash
# 运行阶段验证
./test-protection/scripts/verify-phase.sh phase-3

# 收集基线
./test-protection/scripts/collect-baseline.sh

# 比较结果
./test-protection/scripts/compare-results.sh <基线目录> <新结果目录> <输出报告>
```

核心测试覆盖：
- CLI 启动测试 (`--version`, `--help`, `--print`)
- 核心工具测试 (Bash, Agent, WebFetch)
- 命令系统测试 (Headless, Agent, Goal)
- 工具函数测试 (Shell, Terminal, StructuredIO)
- 技能和 MCP 完整性检查

---

## 环境变量

| 变量 | 说明 | 必需 |
|------|------|------|
| `ANTHROPIC_API_KEY` | Anthropic API 密钥 | 是 |
| `ANTHROPIC_BASE_URL` | API 基础 URL | 否 |
| `ANTHROPIC_MODEL` | 默认模型 | 否 |
| `API_TIMEOUT_MS` | API 超时时间 | 否 |
| `CC_HAHA_SKIP_DOTENV` | 跳过 .env 加载 | 否 |

---

## 技术栈

| 类别 | 技术 |
|------|------|
| 语言 | TypeScript |
| 运行时 | [Bun](https://bun.sh) |
| 终端 UI | React + [Ink](https://github.com/vadimdemedes/ink) |
| CLI 解析 | Commander.js |
| API | Anthropic SDK |
| 协议 | MCP, LSP |
| 测试 | Bun Test |

---

## 精简历史

本项目经历了以下精简阶段：

| 阶段 | 变更 | 节省 |
|------|------|------|
| 桌面组件移除 | 删除 `desktop/`, `preload.ts` | ~9.3M |
| 适配器移除 | 删除 `adapters/` | ~868K |
| 文档移除 | 删除 `docs/`, vitepress 依赖 | ~100M |
| 分析服务存根化 | 3847 行 → 113 行存根 | 3,734 行 |
| 依赖精简 | 移除 vitepress, vue, mermaid 等 | 5 个依赖 |

**总计节省**: ~110M 磁盘, ~3,734 行代码, 900+ 文件移除

---

## License

本仓库基于从 Anthropic npm registry 泄露的 Claude Code 源码。所有原始源码版权归 [Anthropic](https://www.anthropic.com) 所有。仅供学习和研究用途。
