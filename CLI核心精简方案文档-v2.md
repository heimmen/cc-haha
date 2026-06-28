# cliu-cc-haha 项目精简方案 (更新版)

## 项目背景

cliu-cc-haha 是一个基于泄露的 Claude Code 源代码的桌面编码代理工作台，采用三层架构（Electron 桌面应用 + HTTP/WebSocket 服务器 + CLI 子进程）。当前项目包含完整的桌面应用、IM 适配器、文档系统等组件。

## 精简目标

将项目精简为**纯 CLI 工程**，**保留技能 (skill) 系统支持**，用于嵌入到魔方网表 BPM 系统中作为轻量级 AI Agent。

## 精简原则

1. **保留核心 AI Agent 能力**
2. **保留技能扩展系统** (⭐⭐ 双重关键)
3. **保持 MCP (Model Context Protocol) 支持** (⭐⭐ 双重关键)
4. **移除非必要的桌面和服务器组件**
5. **保持 CLI 的轻量化和易集成性**
6. **基于详细模块分析实施** (参考《CLI核心模块确认表.md》)

## 保留的核心组件 (已验证清单)

### ✅ 入口点系统 (必须保留)
1. `src/entrypoints/cli.tsx` - 主 CLI 入口 (包含 fast-path 优化)
2. `src/entrypoints/init.ts` - 初始化系统 (配置、环境、状态初始化)
3. `src/entrypoints/mcp.ts` - MCP 协议入口 (必须保留，支持技能系统)
4. `bin/claude-haha` - 启动脚本 (需要简化但保留)

### ✅ 主执行引擎 (必须保留)
1. `src/main.tsx` - 主执行逻辑 (Commander.js + React/Ink TUI)
2. `src/localRecoveryCli.ts` - 备用轻量入口 (可作为简化基础)

### ✅ 工具系统核心 (必须保留)
#### 基础文件操作工具
1. `src/tools/FileReadTool/` - 文件读取 (核心能力)
2. `src/tools/FileWriteTool/` - 文件写入 (核心能力)  
3. `src/tools/FileEditTool/` - 文件编辑 (核心能力)
4. `src/tools/GlobTool/` - 文件搜索 (核心能力)

#### 命令行工具
5. `src/tools/BashTool/` - Bash 执行 (核心能力)

#### Agent 和技能工具
6. `src/tools/AgentTool/` - Agent 调用 (核心，用于技能执行)
7. `src/tools/SkillTool/` - 技能调用 (核心，技能系统依赖)

#### MCP 相关工具
8. `src/tools/ListMcpResourcesTool/` - MCP 资源列表 (必须)
9. `src/tools/ReadMcpResourceTool/` - MCP 资源读取 (必须)

#### 其他核心工具
10. `src/tools/WebFetchTool/` - 网络请求 (有用)
11. `src/tools/NotebookEditTool/` - Notebook 编辑 (可选)

### ⭐⭐ 技能系统 (双重关键 - 必须完整保留)
1. `src/skills/` - **全部内容** (技能加载和管理的核心)
   - `loadSkillsDir.ts` - 技能目录加载器
   - `bundledSkills.ts` - 内置技能注册
   - `mcpSkillBuilders.ts` - MCP 技能构建器
   - `bundled/` - 内置技能实现

2. `src/commands/skills/` - **技能管理命令**
   - 技能列表、调用等命令

### ⭐⭐ MCP 协议支持 (双重关键 - 必须完整保留)
1. `src/services/mcp/` - **全部内容**
   - `client.ts` - MCP 客户端
   - `serverManager.ts` - MCP 服务器管理
   - `officialRegistry.ts` - MCP 服务器注册

### ✅ 命令系统核心 (必须保留)
1. `src/commands.ts` - 命令注册管理器 (核心)
2. `src/commands/init.ts` - 初始化命令
3. `src/commands/headless.ts` - 无头模式命令 (BPM 集成重要)
4. `src/commands/commit.ts` - 提交命令 (代码操作)
5. `src/commands/review.ts` - 审查命令 (代码审查)

### ✅ 状态和上下文管理 (必须保留)
1. `src/context.ts` - 上下文管理器 (会话状态)
2. `src/history.ts` - 历史记录 (对话历史)
3. `src/bootstrap/state.js` - 应用状态 (运行时状态)

### ✅ 配置系统 (必须保留)
1. `src/utils/config.js` - 配置管理器
2. `src/utils/managedEnv.js` - 环境变量管理
3. `src/utils/settings/` - 设置管理 (精简版)

## 需要评估的模块

### 🔍 Agent 相关模块 (需要依赖分析)
1. `src/assistant/` - Agent 助手相关
2. `src/bridge/` - 桥接通信
3. `src/coordinator/` - 协调器
4. `src/buddy/` - 协作者系统

**处理原则**: 检查这些模块是否被技能系统或工具系统依赖，再决定保留或移除

### 🔍 服务层模块 (需要选择性保留)
1. `src/services/api/` - API 服务 (可能需要)
2. `src/services/oauth/` - OAuth 认证 (可能需要)
3. `src/services/analytics/` - 分析服务 (可移除)

**处理原则**: 保留必要的 API 和认证支持

### 🔍 服务器组件 (`src/server/`)
**处理原则**: 如不需要独立 HTTP/WebSocket 服务器，可移除。否则保留必要的服务器功能。

### 🔍 UI 组件 (`src/components/`, `src/cli/`)
**处理原则**: 保留 CLI 渲染必需的组件，移除桌面专用组件

## 需要移除的组件 (已验证可安全移除)

### 🟢 低风险 - 安全移除
1. **桌面应用 (`desktop/`)** [9.2M] - 完整的 Electron + React 应用
2. **适配器系统 (`adapters/`)** [868K] - IM 聊天机器人适配器
3. **文档系统 (`docs/`)** [100M] - 完整文档系统
4. **桌面特定代码** - `src/components/desktop/`, `src/commands/desktop/`, `preload.ts`

### 🟡 中等风险 - 需要测试后移除
1. **复杂构建脚本** - `scripts/quality-gate/`, `scripts/pr/` 等
2. **可选服务模块** - 非核心的服务层组件
3. **多余的测试文件** - 不影响核心功能的测试

## 简化后的目录结构 (基于验证清单)

```
cliu-cc-haha-simplified/
├── bin/
│   └── claude-haha                 # 简化后的启动脚本
├── src/
│   ├── entrypoints/
│   │   ├── cli.tsx                 # ✅ 主 CLI 入口
│   │   ├── init.ts                 # ✅ 初始化系统
│   │   ├── mcp.ts                  # ✅ MCP 协议入口
│   │   └── simplified-cli.ts       # 🆕 新的极简化 CLI 入口
│   ├── skills/                     # ⭐⭐ 技能系统 (完整保留)
│   │   ├── loadSkillsDir.ts       # 技能加载器
│   │   ├── bundledSkills.ts       # 捆绑技能注册
│   │   ├── mcpSkillBuilders.ts    # MCP 技能构建器
│   │   └── bundled/               # 内置技能实现
│   ├── tools/                      # ✅ 核心工具集
│   │   ├── BashTool/              # Bash 执行
│   │   ├── FileReadTool/          # 文件读取
│   │   ├── FileWriteTool/         # 文件写入
│   │   ├── FileEditTool/          # 文件编辑
│   │   ├── GlobTool/              # 文件搜索
│   │   ├── AgentTool/             # Agent 调用
│   │   ├── SkillTool/             # 技能调用
│   │   ├── ListMcpResourcesTool/  # MCP 资源列表
│   │   ├── ReadMcpResourceTool/   # MCP 资源读取
│   │   └── WebFetchTool/          # 网络请求
│   ├── commands/                   # ✅ 核心命令集
│   │   ├── skills/                 # 技能管理命令
│   │   ├── init.ts                 # 初始化命令
│   │   ├── headless.ts             # 无头模式命令
│   │   ├── commit.ts               # 提交命令
│   │   └── review.ts               # 审查命令
│   ├── services/mcp/              # ⭐⭐ MCP 协议支持
│   │   ├── client.ts               # MCP 客户端
│   │   ├── serverManager.ts        # 服务器管理
│   │   └── officialRegistry.ts     # 官方注册
│   ├── utils/                      # 🔧 配置和工具
│   │   ├── config.js               # 配置管理
│   │   ├── managedEnv.js           # 环境变量
│   │   └── settings/               # 设置管理
│   └── types/                      # 📊 类型定义
├── package.json                   # 📦 精简依赖
├── tsconfig.json                  # ⚙️ TypeScript 配置
├── README-simplified.md          # 📖 简化使用说明
└── .env.example                  # 🔑 环境变量示例
```

## 实施步骤 (更新版)

### 阶段 0: 准备工作和备份
1. 创建新分支：`git checkout -b simplify-cli-with-skills`
2. 备份源码：`cp -r src/ src-backup/`
3. 创建实施检查清单

### 阶段 1: 模块依赖分析 (新增关键步骤)
1. 分析技能系统对 Agent 相关模块的依赖
2. 确认 MCP 支持的完整性
3. 识别必须保留的 CLI UI 组件
4. 评估服务器组件的必要性

### 阶段 2: 移除低风险组件
1. 移除 `desktop/` 目录
2. 移除 `adapters/` 目录
3. 移除 `docs/` 目录 (保留最小 README)
4. 移除桌面特定代码引用

### 阶段 3: 代码引用清理
1. 搜索并移除所有 Electron、React 桌面相关导入
2. 清理配置文件中的桌面相关设置
3. 更新 TypeScript 配置

### 阶段 4: 创建简化 CLI 入口
1. 基于 `src/localRecoveryCli.ts` 创建 `src/entrypoints/simplified-cli.ts`
2. 优化依赖项，移除不必要的初始化
3. 确保技能系统能正常初始化
4. 更新 `bin/claude-haha` 启动脚本

### 阶段 5: 精简 package.json
1. 移除桌面相关依赖：`react`, `electron`, `vite` 等
2. 保留核心依赖：`@anthropic-ai/sdk`, `@modelcontextprotocol/sdk`, `ink` 等
3. 更新 `scripts` 部分，移除复杂构建脚本

### 阶段 6: 技能和 MCP 系统优化
1. 确保技能目录加载正常工作
2. 测试 MCP 技能支持
3. 验证技能命令可用性
4. 优化技能加载性能

### 阶段 7: 分阶段测试验证
#### 测试 1: 基础功能
- CLI 启动：`./bin/claude-haha --version`
- 工具执行：Bash、文件读写测试
- 命令执行：基础命令工作

#### 测试 2: 核心能力
- 技能加载：技能目录识别
- MCP 支持：MCP 工具调用测试
- 技能调用：内置技能执行测试

#### 测试 3: 集成能力
- BPM 集成：无头模式测试
- 配置管理：环境变量读取
- 上下文保持：多轮对话测试

### 阶段 8: 进一步优化
1. 移除可选组件
2. 优化依赖项
3. 更新文档

## 风险评估和应对策略

### 🔴 高风险区域 (必须谨慎处理)
1. **技能系统完整性** - 确保所有技能相关模块完整
2. **MCP 协议支持** - 验证 MCP 客户端和服务器的正常运行
3. **工具链完整性** - 基础工具不能缺失

**应对策略**: 保留完整，优先测试

### 🟡 中风险区域 (需要测试验证)
1. **Agent 相关模块** - 可能被技能系统依赖
2. **服务层模块** - API 和认证可能需要
3. **UI 组件精简** - 确保 CLI 渲染正常

**应对策略**: 分阶段测试，逐步移除

### 🟢 低风险区域 (安全移除)
1. **桌面组件** - 完全移除安全
2. **适配器系统** - 完全移除安全
3. **复杂构建脚本** - 精简安全

**应对策略**: 可以直接移除

## 应急恢复方案

如果精简过程中出现功能损坏：

1. **立即恢复**: `cp -r src-backup/ src/` (从备份恢复)
2. **逐步分析**: 使用 `grep` 查找缺失的依赖关系
3. **创建适配层**: 对于必须的依赖项，创建简化实现
4. **分阶段回退**: 回退到上一个稳定状态

## 验证清单 (最终检查)

精简完成后必须验证：

### 基础功能 (必须通过)
1. ✅ CLI 启动正常 (`--version`, `--help`)
2. ✅ 基础工具执行 (Bash, 文件操作)
3. ✅ 命令系统工作 (commit, review 等)

### 核心能力 (必须通过)
1. ✅ 技能系统加载正常
2. ✅ MCP 支持和技能调用
3. ✅ 配置和环境变量管理

### 集成能力 (应该通过)
1. ✅ 无头模式工作 (BPM 集成)
2. ✅ 上下文和历史管理
3. ✅ 多轮对话保持

---

**文档版本**: v2.0 (更新整合版)  
**更新日期**: 2026年6月28日  
**参考文档**: 
- 《CLI核心模块确认表.md》
- 《精简方案匹配度检查.md》  
**目标版本**: cliu-cc-haha-simplified v0.1.0