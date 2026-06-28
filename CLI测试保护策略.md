# CLI核心功能自动化测试保护策略

## 目的
在精简过程中确保CLI核心功能不被破坏，通过自动化测试验证关键功能。

## 测试文件统计
- 总测试文件: **480个**
- 桌面相关测试: **172个** (可移除)
- 适配器相关测试: **35个** (可移除)
- 核心功能测试: **约273个** (需要筛选保留)

## 核心功能测试分类

### ✅ 必须保留的关键测试

#### 1. CLI入口和启动测试
```bash
# 检查相关测试
find src -name "*.test.*" | xargs grep -l "cli\|main\|entrypoint" | head -10
```

#### 2. 工具系统测试
- `src/tools/*.test.*` - 所有核心工具的测试
- 特别是: BashTool、文件操作工具、AgentTool、SkillTool测试

#### 3. 技能系统测试
- `src/skills/*.test.*` - 技能加载和管理的测试
- MCP技能相关的测试

#### 4. 命令系统测试
- `src/commands/*.test.*` - 核心命令的测试
- 特别是: init、headless、commit、review等命令

#### 5. MCP协议测试
- `src/services/mcp/*.test.*` - MCP客户端和服务器测试

### 🔍 需要评估的测试

#### 1. Agent相关模块测试
- `src/assistant/*.test.*`
- `src/bridge/*.test.*`
- `src/coordinator/*.test.*`

#### 2. 服务层测试
- `src/services/api/*.test.*` - API服务测试
- `src/services/oauth/*.test.*` - 认证测试

#### 3. 配置系统测试
- `src/utils/*.test.*` - 配置和工具测试

### 🗑️ 可安全移除的测试

#### 1. 桌面相关测试
```bash
find desktop -name "*.test.*"  # 所有桌面测试
```

#### 2. 适配器测试
```bash
find adapters -name "*.test.*"  # 所有适配器测试
```

#### 3. 文档相关测试
- 文档构建和渲染测试

## 测试保护策略

### 阶段1: 建立核心测试基线
1. **识别关键测试** - 标记必须保留的测试文件
2. **创建测试清单** - 文档化核心功能测试
3. **建立测试运行脚本** - 简化测试执行

### 阶段2: 测试验证机制
1. **精简前测试** - 运行所有核心测试，记录基线
2. **分阶段测试** - 每个简化阶段后运行测试
3. **回归测试** - 确保已通过测试不失败

### 阶段3: 自动化验证流水线
1. **创建验证脚本** - 自动运行核心测试套件
2. **集成到精简流程** - 每个步骤后自动验证
3. **测试报告生成** - 记录测试结果和趋势

## 核心测试套件设计

### 基础测试套件 (精简前必须运行)
```bash
# 测试脚本: test-core-baseline.sh
#!/bin/bash
echo "=== CLI核心功能基线测试 ==="

# 1. CLI启动测试
echo "1. 测试CLI启动..."
./bin/claude-haha --version
./bin/claude-haha --help

# 2. 运行核心单元测试
echo "2. 运行核心单元测试..."
bun test src/tools/BashTool/*.test.*
bun test src/tools/FileReadTool/*.test.*
bun test src/tools/FileWriteTool/*.test.*
bun test src/tools/FileEditTool/*.test.*
bun test src/tools/GlobTool/*.test.*
bun test src/tools/AgentTool/*.test.*
bun test src/tools/SkillTool/*.test.*

# 3. 运行技能系统测试
echo "3. 运行技能系统测试..."
bun test src/skills/*.test.*

# 4. 运行MCP测试
echo "4. 运行MCP协议测试..."
bun test src/services/mcp/*.test.*

# 5. 运行核心命令测试
echo "5. 运行核心命令测试..."
bun test src/commands/headless.test.ts
bun test src/commands/init.test.ts  # 如果有的话
bun test src/commands/commit.test.ts # 如果有的话
bun test src/commands/review.test.ts # 如果有的话

echo "=== 基线测试完成 ==="
```

### 精简阶段测试套件
```bash
# 测试脚本: test-simplify-phase.sh
#!/bin/bash
PHASE=$1
echo "=== 阶段 ${PHASE} 验证测试 ==="

case $PHASE in
  "phase1")
    # 阶段1: 移除桌面组件后测试
    echo "测试桌面组件移除后的兼容性..."
    bun test src/ --exclude "desktop/**/*" --exclude "adapters/**/*"
    ;;
  "phase2")
    # 阶段2: 代码清理后测试
    echo "测试代码引用清理后的功能..."
    bun test src/tools/ --exclude "**/*.test.tsx"  # 排除UI相关测试
    ;;
  "phase3")
    # 阶段3: 简化CLI后测试
    echo "测试简化CLI入口..."
    ./bin/claude-haha-simplified --version
    ./bin/claude-haha-simplified --help
    ;;
  *)
    echo "未知阶段"
    exit 1
    ;;
esac
```

### 集成测试套件
```bash
# 测试脚本: test-integration.sh
#!/bin/bash
echo "=== 集成功能测试 ==="

# 1. 技能系统集成测试
echo "1. 测试技能加载..."
# 模拟技能目录并测试加载

# 2. MCP集成测试
echo "2. 测试MCP协议..."
# 启动简单的MCP服务器并测试连接

# 3. 工具链集成测试
echo "3. 测试工具链集成..."
# 测试工具间的协作

# 4. BPM集成场景测试
echo "4. 测试BPM集成场景..."
# 模拟无头模式调用

echo "=== 集成测试完成 ==="
```

## 测试保护清单

### 必须通过的测试 (Critical Tests)
1. **CLI启动测试**
   - `--version` 命令输出正确
   - `--help` 命令显示帮助信息
   - 基本命令行参数解析正常

2. **核心工具测试**
   - BashTool: 命令执行和结果解析
   - FileReadTool: 文件读取和内容返回
   - FileWriteTool: 文件创建和写入
   - FileEditTool: 文件编辑和更新
   - GlobTool: 文件搜索和模式匹配
   - AgentTool: Agent调用和结果处理
   - SkillTool: 技能调用和参数传递

3. **技能系统测试**
   - 技能目录加载
   - 内置技能注册
   - MCP技能构建
   - 技能参数解析

4. **MCP协议测试**
   - MCP客户端连接
   - 资源列表获取
   - 资源内容读取
   - 工具调用执行

### 应该通过的测试 (Important Tests)
1. **命令系统测试**
   - init命令初始化流程
   - headless无头模式
   - commit代码提交
   - review代码审查

2. **配置系统测试**
   - 配置文件读取
   - 环境变量处理
   - 设置管理

3. **上下文管理测试**
   - 历史记录保存
   - 会话状态管理

### 可选的测试 (Optional Tests)
1. **性能测试**
2. **边缘情况测试**
3. **兼容性测试**

## 测试实施计划

### 步骤1: 测试环境准备
1. 创建测试专用目录: `test-protection/`
2. 复制核心测试文件到保护目录
3. 创建测试运行脚本
4. 建立测试结果记录系统

### 步骤2: 基线测试执行
1. 在当前完整代码库上运行核心测试
2. 记录测试通过率和执行时间
3. 保存测试输出作为基线
4. 识别和标记关键测试用例

### 步骤3: 测试监控机制
1. 为每个精简阶段创建测试检查点
2. 设置测试失败自动告警
3. 建立测试结果对比系统
4. 创建测试覆盖率报告

### 步骤4: 回归测试自动化
1. 集成测试到精简工作流
2. 每次代码变更后自动运行测试
3. 生成测试差异报告
4. 建立测试驱动的精简流程

## 风险缓解策略

### 测试失败处理流程
1. **立即停止** - 测试失败时停止当前精简操作
2. **问题分析** - 分析测试失败原因
3. **恢复验证** - 恢复到上一个通过测试的状态
4. **修复或调整** - 修复问题或调整精简方案

### 测试覆盖率保障
1. **关键路径覆盖** - 确保所有核心功能都有测试
2. **边界条件测试** - 测试异常和边界情况
3. **集成场景测试** - 测试模块间协作
4. **性能基准测试** - 监控性能变化

### 测试数据管理
1. **测试数据隔离** - 使用独立的测试数据
2. **测试环境清理** - 每次测试后清理环境
3. **测试数据备份** - 备份重要的测试数据
4. **测试结果存档** - 保存历史测试结果

## 工具和脚本

### 推荐工具
1. **Bun Test Runner** - 项目现有的测试运行器
2. **测试覆盖率工具** - 监控测试覆盖率变化
3. **性能分析工具** - 监控性能变化
4. **差异对比工具** - 比较测试结果差异

### 自定义脚本
1. `run-core-tests.sh` - 运行核心测试套件
2. `compare-test-results.sh` - 比较测试结果
3. `monitor-test-coverage.sh` - 监控测试覆盖率
4. `generate-test-report.sh` - 生成测试报告

## 成功标准

### 精简过程成功标准
1. ✅ 所有核心测试通过率 ≥ 95%
2. ✅ 关键测试100%通过
3. ✅ 性能下降 ≤ 10%
4. ✅ 测试覆盖率下降 ≤ 5%

### 最终交付物成功标准
1. ✅ CLI启动时间 ≤ 原始版本150%
2. ✅ 内存占用 ≤ 原始版本120%
3. ✅ 所有核心功能正常工作
4. ✅ 技能系统完整可用

## 附录

### 测试文件维护清单
创建 `TEST-PROTECTION.md` 文件记录：
1. 必须保留的测试文件列表
2. 测试运行命令和参数
3. 测试预期结果
4. 已知问题和解决方案

### 紧急恢复方案
1. 测试失败时的快速恢复步骤
2. 关键测试的备用方案
3. 测试环境重建流程