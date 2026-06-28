# cliu-cc-haha 项目精简方案

## 项目背景

cliu-cc-haha 是一个基于泄露的 Claude Code 源代码的桌面编码代理工作台，采用三层架构（Electron 桌面应用 + HTTP/WebSocket 服务器 + CLI 子进程）。当前项目包含完整的桌面应用、IM 适配器、文档系统等组件。

## 精简目标

将项目精简为**纯 CLI 工程**，**保留技能 (skill) 系统支持**，用于嵌入到魔方网表 BPM 系统中作为轻量级 AI Agent。

## 精简原则

1. **保留核心 AI Agent 能力**
2. **保留技能扩展系统**
3. **保持 MCP (Model Context Protocol) 支持**
4. **移除非必要的桌面和服务器组件**
5. **保持 CLI 的轻量化和易集成性**

## 保留的核心组件

### 1. CLI 核心系统
- `src/entrypoints/cli.tsx` - 主要 CLI 入口点
- `src/main.tsx` - CLI 主逻辑
- `src/localRecoveryCli.ts` - 简化的纯文本交互版本（可作为基础）

### 2. 技能系统 ⭐ (必须保留)
- `src/skills/` - 技能系统的完整实现
  - `loadSkillsDir.ts` - 从目录加载技能
  - `bundledSkills.ts` - 捆绑技能注册
  - `mcpSkillBuilders.ts` - MCP 技能构建器
  - `bundled/` - 内置技能（如浏览器自动化等）
- `src/commands/skills/` - 技能管理命令
- `src/components/skills/` - 技能菜单组件（简化为 CLI 版本）

### 3. 工具执行系统
- `src/tools/` - 核心工具实现
  - `BashTool.ts` - Bash 命令执行
  - `FileReadTool.ts` - 文件读取
  - `FileWriteTool.ts` - 文件写入
  - `FileEditTool.ts` - 文件编辑
  - `GlobTool.ts` - 文件搜索
  - 以及其他必要的工具
- `src/Tool.ts` - 工具接口定义

### 4. 命令系统
- `src/commands/` - 命令框架（过滤掉桌面相关命令）
- `src/commands.ts` - 命令注册和管理

### 5. MCP 协议支持
- `src/services/mcp/` - MCP 协议实现
- `src/services/mcp/officialRegistry.ts` - MCP 服务器注册
- `src/services/mcp/types.ts` - MCP 类型定义

### 6. Agent 核心逻辑
- `src/` 中的核心 AI 对话逻辑
- `src/context.ts` - 上下文管理
- `src/tools.ts` - 工具注册和匹配

### 7. 配置和设置系统
- 必要的配置管理代码
- 技能配置支持

## 需要移除的组件

### 1. 桌面应用 (`desktop/`) [9.2M]
- 完整的 Electron + React 应用
- 桌面 UI 组件
- Electron 特定的原生 API 桥接
- 桌面构建和打包脚本

### 2. 适配器系统 (`adapters/`) [868K]
- IM 聊天机器人适配器：
  - Telegram
  - 微信 (WeChat)
  - 飞书 (Feishu)
  - 钉钉 (DingTalk)
  - WhatsApp
- 适配器侧进程管理

### 3. 文档系统 (`docs/`) [100M]
- 完整的 VitePress 文档
- 桌面操作指南
- 可保留最小化的使用说明文档

### 4. 服务器组件 (`src/server/`)
- HTTP/WebSocket 服务器（除非需要作为独立进程）
- 服务器端会话管理
- 桌面与 CLI 的通信层

### 5. 复杂构建和质量检查 (`scripts/`)
- `scripts/quality-gate/` - 复杂的质量检查
- `scripts/pr/` - PR 检查脚本
- 保留基本的构建和测试脚本

### 6. 桌面特定代码
- `src/components/desktop/` - 桌面 UI 组件
- `src/commands/desktop/` - 桌面特定命令
- `preload.ts` - Electron 预加载脚本
- 所有引用 React 组件的桌面特定代码

## 简化后的目录结构

```
cliu-cc-haha-simplified/
├── bin/
│   └── claude-haha                 # 简化后的启动脚本
├── src/
│   ├── entrypoints/
│   │   ├── cli.tsx                 # 主要 CLI 入口（可选保留）
│   │   └── simplified-cli.ts       # 新的极简化 CLI 入口
│   ├── skills/                     # ✅ 保留：技能系统（核心扩展机制）
│   │   ├── loadSkillsDir.ts       # 技能加载器
│   │   ├── bundledSkills.ts       # 捆绑技能注册
│   │   ├── mcpSkillBuilders.ts    # MCP 技能构建器
│   │   └── bundled/               # 内置技能
│   ├── tools/                      # ✅ 保留：工具执行系统
│   │   ├── BashTool.ts
│   │   ├── FileReadTool.ts
│   │   ├── FileWriteTool.ts
│   │   ├── FileEditTool.ts
│   │   └── ...
│   ├── commands/                   # ✅ 保留：命令系统
│   │   ├── skills/                 # 技能管理命令
│   │   ├── commit.ts              # 代码提交
│   │   ├── review.ts              # 代码审查
│   │   └── ...（过滤掉桌面相关命令）
│   ├── services/mcp/              # ✅ 保留：MCP 协议支持
│   ├── components/                 # 精简：只保留必要的 CLI 组件
│   │   └── skills/                # 简化的技能菜单（CLI 版本）
│   ├── utils/                      # 精简：移除桌面相关工具
│   └── types/                      # 类型定义
├── package.json                   # 精简依赖，移除 desktop/react 相关
├── tsconfig.json                  # TypeScript 配置
├── README-simplified.md          # 简化使用说明
└── .env.example                  # 环境变量示例
```

## 实施步骤

### 第一阶段：准备工作
1. 创建新分支：`git checkout -b simplify-cli-with-skills`
2. 备份重要配置文件
3. 创建实施计划检查清单

### 第二阶段：移除大体积目录
1. 移除 `desktop/` 目录
2. 移除 `adapters/` 目录
3. 移除 `docs/` 目录（保留最小文档）
4. 移除 `src/server/` 目录（如不需要独立服务器）

### 第三阶段：清理代码引用
1. 搜索并移除所有 Electron、React、Vite 相关导入
2. 移除桌面特定命令的引用
3. 清理配置文件中的桌面相关设置
4. 更新 TypeScript 配置

### 第四阶段：创建简化 CLI 入口
1. 基于 `src/localRecoveryCli.ts` 创建 `src/entrypoints/simplified-cli.ts`
2. 优化依赖项，移除不必要的初始化
3. 确保技能系统能正常初始化
4. 更新 `bin/claude-haha` 启动脚本

### 第五阶段：精简 package.json
1. 移除桌面相关依赖：
   - `react`, `react-dom`, `react-reconciler`
   - Electron 相关包
   - Vite 相关包
   - 桌面 UI 组件库
2. 保留核心依赖：
   - `@anthropic-ai/sdk` - Anthropic API
   - `@modelcontextprotocol/sdk` - MCP 协议
   - `ink` - CLI React 渲染（可选）
   - 工具执行相关依赖
3. 更新 `scripts` 部分，移除复杂构建脚本

### 第六阶段：技能系统优化
1. 确保技能目录加载正常工作
2. 测试 MCP 技能支持
3. 验证技能命令可用性
4. 优化技能加载性能

### 第七阶段：测试验证
1. 验证基础 CLI 功能
2. 测试核心工具执行
3. 验证技能扩展能力
4. 测试 MCP 协议集成
5. 验证 BPM 集成场景

## 技术挑战与解决方案

### 挑战 1：技能系统依赖关系
**问题**：技能系统可能依赖桌面或服务器组件
**解决方案**：
- 分析技能系统的导入依赖
- 创建必要的替代实现
- 保持技能加载器的接口兼容

### 挑战 2：MCP 协议完整性
**问题**：MCP 支持可能依赖特定运行时环境
**解决方案**：
- 确保 `@modelcontextprotocol/sdk` 正常运作
- 测试 MCP 工具调用
- 验证 MCP 技能构建

### 挑战 3：配置系统简化
**问题**：原始配置系统包含桌面特定设置
**解决方案**：
- 创建精简的配置结构
- 移除桌面特有配置项
- 保持技能配置支持

### 挑战 4：构建过程简化
**问题**：原有构建过程复杂
**解决方案**：
- 创建简单的构建脚本
- 使用 Bun 原生构建能力
- 移除复杂的质量检查

## 预期成果

### 功能特性
1. ✅ 完整的 CLI AI Agent 能力
2. ✅ 技能扩展系统支持
3. ✅ MCP 协议集成
4. ✅ 核心工具执行（文件、Bash、网络等）
5. ✅ 可嵌入到 BPM 系统的轻量化设计
6. ✅ 简单的配置和管理

### 性能指标
1. **体积大小**：从 ~110M 减少到 ~10-20M
2. **启动时间**：显著减少
3. **内存占用**：大幅降低
4. **依赖项数**：从 100+ 减少到 30-40

### 集成能力
1. **BPM 系统集成**：可通过命令行调用
2. **技能扩展**：支持自定义技能添加
3. **配置管理**：简单的环境变量和配置文件
4. **日志输出**：结构化的 CLI 输出

## 维护建议

### 开发指南
1. **技能开发**：在 `src/skills/` 目录添加新技能
2. **工具扩展**：在 `src/tools/` 添加新工具
3. **命令添加**：在 `src/commands/` 添加新命令
4. **配置更新**：通过环境变量和简单配置文件

### 构建发布
1. **本地构建**：`bun run build`
2. **测试验证**：`bun test`
3. **打包分发**：简单的压缩包或 npm 包

### 升级策略
1. **核心升级**：跟随 Anthropic API 更新
2. **技能升级**：独立于核心的插件式升级
3. **安全更新**：定期更新依赖项

## 后续优化方向

1. **进一步精简**：移除更多可选组件
2. **性能优化**：启动时间和内存使用优化
3. **API 简化**：提供更简洁的集成接口
4. **容器化支持**：Docker 镜像提供
5. **配置优化**：更灵活的配置管理

---

**文档版本**：v1.0  
**创建日期**：2026年6月28日  
**目标版本**：cliu-cc-haha-simplified v0.1.0