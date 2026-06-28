# CLI 核心功能模块分析

## 分析目的
确认在精简过程中必须保留的 CLI 核心模块，确保核心功能不被误删。

## 核心模块分类

### 1. 入口点模块 (Entrypoints)
```
src/entrypoints/
├── cli.tsx                 # 主要 CLI 入口 (包含 fast-path)
├── init.ts                 # 初始化系统
├── mcp.ts                  # MCP 协议入口
├── agentSdkTypes.ts        # Agent SDK 类型定义
├── sandboxTypes.ts         # 沙箱类型定义
└── sdk/                    # SDK 相关
```

### 2. 核心执行引擎 (Core Execution)
```
src/main.tsx               # 主执行逻辑 (Commander.js + React/Ink)
src/localRecoveryCli.ts    # 本地恢复 CLI (简化版本)
src/daemon/main.js         # 守护进程管理 (可能依赖)
src/environment-runner/    # 环境运行器 (工具执行环境)
src/self-hosted-runner/    # 自托管运行器
```

### 3. 工具系统 (Tool System) - 核心
```
src/tools.ts               # 工具注册和管理
src/Tool.ts                # 工具接口定义
src/tools/                 # 所有工具实现
├── BashTool.ts           # Bash 执行 (核心)
├── FileReadTool.ts       # 文件读取 (核心)
├── FileWriteTool.ts      # 文件写入 (核心)
├── FileEditTool.ts       # 文件编辑 (核心)
├── GlobTool.ts           # 文件搜索 (核心)
├── NotebookEditTool.ts   # Notebook 编辑
├── WebFetchTool.ts       # 网络请求
├── AgentTool.ts          # Agent 调用 (核心)
├── SkillTool.ts          # 技能调用 (核心)
├── TaskStopTool.ts       # 任务停止
├── BriefTool.ts          # 简要工具
└── ... 其他工具
```

### 4. 技能系统 (Skill System) - 必须保留
```
src/skills/
├── loadSkillsDir.ts      # 技能目录加载器 (核心)
├── bundledSkills.ts      # 捆绑技能注册器 (核心)
├── mcpSkillBuilders.ts   # MCP 技能构建器 (核心)
└── bundled/              # 内置技能
    ├── claudeInChrome.ts # 浏览器自动化技能
    └── ... 其他技能
```

### 5. 命令系统 (Command System)
```
src/commands.ts          # 命令注册器 (核心)
src/commands/
├── skills/              # 技能管理命令 (核心)
├── commit.ts           # 提交命令
├── review.ts           # 审查命令
├── init.ts             # 初始化命令
├── headless.ts         # 无头模式命令
├── bridge.ts           # 桥接命令
└── ... 其他基础命令
```

### 6. Agent 核心 (Agent Core)
```
src/assistant/           # Agent 助手相关
src/bridge/              # 通信桥接
src/buddy/               # 协作者系统
src/coordinator/         # 协调器
src/context.ts           # 上下文管理 (核心)
src/query.ts             # 查询引擎
src/QueryEngine.ts       # 查询引擎实现
```

### 7. MCP 协议支持 (MCP Support) - 必须保留
```
src/services/mcp/
├── client.ts           # MCP 客户端
├── officialRegistry.ts # MCP 服务器注册
├── serverManager.ts    # MCP 服务器管理
├── types.ts            # MCP 类型定义
└── ... 其他 MCP 支持
```

### 8. 状态管理 (State Management)
```
src/bootstrap/state.js   # 应用状态 (核心)
src/state/               # 状态管理
src/history.ts           # 历史记录 (核心)
src/cost-tracker.ts      # 成本跟踪
src/costHook.ts          # 成本钩子
```

### 9. 配置系统 (Configuration System)
```
src/utils/config.js      # 配置管理 (核心)
src/utils/settings/      # 设置管理
src/utils/managedEnv.js  # 环境变量管理
src/utils/gracefulShutdown.js # 优雅关闭
```

### 10. UI/渲染系统 (UI/Rendering System) - 可选精简
```
src/ink.ts               # Ink TUI 渲染器
src/ink/                 # Ink 组件
├── devtools.ts
├── inkHooks.ts
├── render.ts
└── ... 其他组件
src/cli/                 # CLI 特定组件
src/components/          # React 组件 (大部分可移除)
```

### 11. 服务层 (Services) - 部分可移除
```
src/services/
├── mcp/                 # ✅ 必须保留 (MCP 支持)
├── api/                 # API 服务 (可能需要)
├── oauth/               # OAuth 认证 (可能需要)
├── analytics/           # 分析服务 (可选)
├── policyLimits/        # 策略限制 (可选)
└── remoteManagedSettings/ # 远程管理设置 (可选)
```

## 关键依赖链分析

### 核心依赖路径:
```
bin/claude-haha
    ↓
src/entrypoints/cli.tsx  (主要入口)
    ↓
src/main.tsx             (主执行逻辑)
    ↓
src/tools.ts             (工具注册)
    ↓
src/tools/*              (工具实现)
    ↓
src/commands.ts          (命令注册)
    ↓  
src/commands/*           (命令实现)
```

### 技能系统依赖:
```
src/skills/loadSkillsDir.ts
    ↓
src/skills/bundledSkills.ts
    ↓
src/skills/bundled/*     (内置技能)
    ↓
src/services/mcp/        (MCP 技能)
```

## 必须保留的核心文件清单

### 绝对必须保留 (Critical):
1. `src/entrypoints/cli.tsx` - 主入口
2. `src/main.tsx` - 主执行逻辑
3. `src/tools.ts` - 工具管理器
4. `src/Tool.ts` - 工具接口
5. `src/commands.ts` - 命令管理器
6. `src/context.ts` - 上下文管理
7. `src/localRecoveryCli.ts` - 备份入口

### 工具实现 (必须保留):
1. `src/tools/BashTool.ts` - Bash 执行
2. `src/tools/FileReadTool.ts` - 文件读取
3. `src/tools/FileWriteTool.ts` - 文件写入
4. `src/tools/FileEditTool.ts` - 文件编辑
5. `src/tools/GlobTool.ts` - 文件搜索
6. `src/tools/AgentTool.ts` - Agent 调用
7. `src/tools/SkillTool.ts` - 技能调用

### 技能系统 (必须完整保留):
1. `src/skills/` - 整个目录
2. `src/commands/skills/` - 技能命令

### MCP 支持 (必须保留):
1. `src/services/mcp/` - 整个目录
2. `src/entrypoints/mcp.ts` - MCP 入口

### 基础命令 (建议保留):
1. `src/commands/init.ts` - 初始化
2. `src/commands/headless.ts` - 无头模式
3. `src/commands/commit.ts` - 提交
4. `src/commands/review.ts` - 审查

## 可安全移除的模块

### 桌面相关 (安全移除):
1. `desktop/` - 整个目录
2. `src/components/desktop/` - 桌面组件
3. `src/commands/desktop/` - 桌面命令
4. `preload.ts` - Electron 预加载

### 适配器相关 (安全移除):
1. `adapters/` - 整个目录
2. 所有 IM 相关的引用

### 服务器相关 (可选保留):
1. `src/server/` - HTTP/WebSocket 服务器 (如不需要独立服务器)
2. 相关的服务器端会话管理

### 文档和测试 (安全移除):
1. `docs/` - 文档系统 (保留最小 README)
2. 大部分测试文件 (保留核心功能测试)

### 复杂构建脚本 (安全移除):
1. `scripts/quality-gate/` - 复杂质量检查
2. `scripts/pr/` - PR 检查脚本
3. 繁琐的构建流程

## 风险评估

### 高风险区域 (仔细处理):
1. **技能系统依赖** - 确保 MCP 和技能加载完整
2. **工具链完整性** - 基础工具不能缺失
3. **配置系统** - 保留必要的配置管理
4. **状态管理** - 应用状态需要正确处理

### 中风险区域:
1. **UI 组件移除** - 确保 CLI 渲染正常
2. **服务层精简** - API 和认证可能需要
3. **命令系统** - 保留基础命令集

### 低风险区域:
1. **桌面组件** - 完全移除安全
2. **适配器** - 完全移除安全  
3. **文档** - 精简安全

## 验证清单

精简后必须验证以下功能:
1. ✅ CLI 启动正常
2. ✅ 基础工具执行 (Bash, 文件操作)
3. ✅ 技能系统加载
4. ✅ MCP 支持和技能调用
5. ✅ 基础命令工作 (commit, review 等)
6. ✅ 配置和环境变量
7. ✅ 上下文和历史管理
8. ✅ 成本跟踪 (可选)

## 实施建议

### 第一阶段 (安全移除):
1. 移除 `desktop/` 目录
2. 移除 `adapters/` 目录  
3. 移除 `docs/` 目录 (保留 README)
4. 移除桌面相关组件和命令

### 第二阶段 (谨慎精简):
1. 清理桌面相关导入
2. 精简 `src/components/` (保留 CLI 必要组件)
3. 精简 `src/services/` (保留 MCP 和基础服务)
4. 移除复杂构建脚本

### 第三阶段 (验证测试):
1. 创建简化测试
2. 验证核心功能
3. 修复发现的依赖问题

### 第四阶段 (优化):
1. 进一步精简可选组件
2. 优化依赖项
3. 更新文档

## 备用方案

如果遇到依赖问题，考虑:
1. **保留精简的服务器组件** - 如果 MCP 或技能系统依赖
2. **创建适配层** - 对于必要的依赖
3. **分阶段精简** - 逐步测试每个模块

---

**分析完成时间**: 2026年6月28日  
**核心模块确认**: 已完成清单  
**风险评估**: 已识别关键区域