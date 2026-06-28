# CLI 核心功能模块确认表

## 已验证的核心模块清单

### ✅ 入口点系统 (已确认必须保留)
1. `src/entrypoints/cli.tsx` - **主 CLI 入口** (包含 fast-path 优化)
2. `src/entrypoints/init.ts` - **初始化系统** (配置、环境、状态初始化)
3. `src/entrypoints/mcp.ts` - **MCP 协议入口** (必须保留，支持技能系统)
4. `bin/claude-haha` - **启动脚本** (需要简化但保留)

### ✅ 主执行引擎 (已确认必须保留)
1. `src/main.tsx` - **主执行逻辑** (Commander.js + React/Ink TUI)
2. `src/localRecoveryCli.ts` - **备用轻量入口** (可作为简化基础)

### ✅ 工具系统核心 (已确认必须保留)
#### 基础文件操作工具
1. `src/tools/FileReadTool/` - **文件读取** (核心能力)
2. `src/tools/FileWriteTool/` - **文件写入** (核心能力)  
3. `src/tools/FileEditTool/` - **文件编辑** (核心能力)
4. `src/tools/GlobTool/` - **文件搜索** (核心能力)

#### 命令行工具
5. `src/tools/BashTool/` - **Bash 执行** (核心能力)

#### Agent 和技能工具
6. `src/tools/AgentTool/` - **Agent 调用** (核心，用于技能执行)
7. `src/tools/SkillTool/` - **技能调用** (核心，技能系统依赖)

#### MCP 相关工具
8. `src/tools/ListMcpResourcesTool/` - **MCP 资源列表** (必须)
9. `src/tools/ReadMcpResourceTool/` - **MCP 资源读取** (必须)

#### 其他核心工具
10. `src/tools/WebFetchTool/` - **网络请求** (有用)
11. `src/tools/NotebookEditTool/` - **Notebook 编辑** (可选)

### ✅ 技能系统 (已确认必须完整保留)
1. `src/skills/` - **全部内容** (技能加载和管理的核心)
   - `loadSkillsDir.ts` - 技能目录加载器
   - `bundledSkills.ts` - 内置技能注册
   - `mcpSkillBuilders.ts` - MCP 技能构建器
   - `bundled/` - 内置技能实现

2. `src/commands/skills/` - **技能管理命令**
   - 技能列表、调用等命令

### ✅ MCP 协议支持 (已确认必须保留)
1. `src/services/mcp/` - **全部内容**
   - `client.ts` - MCP 客户端
   - `serverManager.ts` - MCP 服务器管理
   - `officialRegistry.ts` - MCP 服务器注册

### ✅ 命令系统核心 (已确认必须保留)
1. `src/commands.ts` - **命令注册管理器** (核心)
2. `src/commands/init.ts` - **初始化命令**
3. `src/commands/headless.ts` - **无头模式命令** (BPM 集成重要)
4. `src/commands/commit.ts` - **提交命令** (代码操作)
5. `src/commands/review.ts` - **审查命令** (代码审查)

### ✅ 状态和上下文管理 (已确认必须保留)
1. `src/context.ts` - **上下文管理器** (会话状态)
2. `src/history.ts` - **历史记录** (对话历史)
3. `src/bootstrap/state.js` - **应用状态** (运行时状态)

### ✅ 配置系统 (已确认必须保留)
1. `src/utils/config.js` - **配置管理器**
2. `src/utils/managedEnv.js` - **环境变量管理**
3. `src/utils/settings/` - **设置管理** (精简版)

## 需要重新评估的模块

### 🔍 Agent 相关模块 (需要进一步分析)
1. `src/assistant/` - Agent 助手相关
2. `src/bridge/` - 桥接通信
3. `src/coordinator/` - 协调器
4. `src/buddy/` - 协作者系统

**分析建议**: 检查这些模块是否被技能系统或工具系统依赖

### 🔍 服务层模块 (需要选择性保留)
1. `src/services/api/` - API 服务
2. `src/services/oauth/` - OAuth 认证
3. `src/services/analytics/` - 分析服务 (可移除)

**分析建议**: 保留必要的 API 和认证支持

## 可安全移除的模块 (已验证)

### 🗑️ 桌面相关 (安全移除)
- `desktop/` - 完整的 Electron 应用
- `preload.ts` - Electron 预加载脚本
- 所有 React 桌面组件引用

### 🗑️ 适配器相关 (安全移除)  
- `adapters/` - IM 聊天机器人适配器
- Telegram、微信、飞书等集成

### 🗑️ 文档系统 (安全移除)
- `docs/` - 完整文档 (保留 README-simplified.md 即可)

### 🗑️ 复杂构建脚本 (安全移除)
- `scripts/quality-gate/` - 复杂质量检查
- `scripts/pr/` - PR 检查脚本

## 关键依赖链验证

### 核心执行路径 (已验证)
```
bin/claude-haha
    ↓
src/entrypoints/cli.tsx (fast-path检查)
    ↓
src/main.tsx (主执行逻辑)
    ↓
src/tools.ts (工具注册)
    ↓
src/tools/* (工具实现，特别是 AgentTool 和 SkillTool)
    ↓
src/skills/ (技能系统) ←→ src/services/mcp/ (MCP支持)
```

### 技能系统路径 (已验证)
```
src/tools/SkillTool/ (技能调用工具)
    ↓
src/skills/loadSkillsDir.ts (技能加载)
    ↓
src/skills/bundled/ (内置技能)
    ↓
src/services/mcp/client.ts (MCP 技能执行)
```

## 风险点识别

### 🟢 低风险移除
- 桌面 UI 组件
- 适配器系统  
- 文档和复杂脚本

### 🟡 中等风险 (需要仔细测试)
- Agent 相关模块 (确保技能系统不依赖)
- 部分服务层模块 (确保 API 调用正常)

### 🔴 高风险 (必须保留)
- MCP 协议支持 (技能系统依赖)
- 技能加载器 (核心扩展能力)
- 基础工具集 (Bash、文件操作等)

## 实施验证清单

精简后必须测试:

### 第一阶段测试 (基础功能)
1. ✅ CLI 启动: `./bin/claude-haha --version`
2. ✅ 工具执行: Bash、文件读写测试
3. ✅ 命令执行: 基础命令工作

### 第二阶段测试 (核心能力)
1. ✅ 技能加载: `ls ~/.claude/skills/` 技能目录识别
2. ✅ MCP 支持: MCP 工具调用测试
3. ✅ 技能调用: 内置技能执行测试

### 第三阶段测试 (集成能力)
1. ✅ BPM 集成: 无头模式测试
2. ✅ 配置管理: 环境变量和配置读取
3. ✅ 上下文保持: 多轮对话测试

## 下一步建议

基于以上分析，建议按以下顺序实施:

1. **创建备份分支**: `git checkout -b simplify-cli-core`
2. **移除安全模块**: desktop/, adapters/, docs/
3. **创建简化入口**: 基于 `localRecoveryCli.ts` 创建 `simplified-cli.ts`
4. **逐步精简**: 按模块依赖关系逐步移除
5. **分层测试**: 每阶段进行功能验证

**关键提醒**: 在移除任何模块前，先检查其被引用情况:
```bash
grep -r "module_name" src/ --include="*.ts" --include="*.tsx"
```