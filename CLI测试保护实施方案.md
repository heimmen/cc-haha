# CLI核心功能测试保护实施方案

## 概述
基于对现有测试结构的分析，制定在精简过程中保护核心CLI功能的自动化测试方案。

## 现有测试分析结果

### 测试文件分布
- 总测试文件: **480个**
- 桌面相关测试: **172个** (位于 `desktop/` 目录，可移除)
- 适配器相关测试: **35个** (位于 `adapters/` 目录，可移除)
- 核心功能测试: **约273个** (需要筛选保护)

### 关键发现
1. **测试覆盖不均衡**: 技能系统和MCP协议缺乏专门的单元测试
2. **存在核心测试**: Bash工具、命令系统等有良好的测试覆盖
3. **测试运行复杂**: 通过复杂的质量检查脚本运行测试

## 核心测试保护清单

### 🟢 基础功能测试 (必须保留)

#### 1. CLI启动和初始化
- `src/commands/headless.test.ts` - 无头模式命令过滤测试
- CLI启动参数解析测试

#### 2. 工具系统测试
- `src/tools/BashTool/bashPermissions.test.ts` - Bash权限控制测试
- `src/tools/AgentTool/*.test.*` - Agent工具相关测试
- `src/tools/WebFetchTool/utils.test.ts` - 网络工具测试
- `src/tools/WebSearchTool/backend.test.ts` - 搜索工具测试

#### 3. 命令系统测试
- `src/commands/agent.test.ts` - Agent命令测试
- `src/commands/goal/goal.test.tsx` - Goal命令测试

#### 4. 工具链核心测试
- `src/utils/ShellCommand.test.ts` - Shell命令执行测试
- `src/utils/terminalShellEnvironment.test.ts` - 终端环境测试
- `src/cli/__tests__/structuredIO.test.ts` - 结构化IO测试

### 🟡 集成功能测试 (需要创建或增强)

#### 1. 技能系统测试 (需要创建)
- 技能目录加载测试
- 内置技能执行测试
- MCP技能构建测试

#### 2. MCP协议测试 (需要创建)
- MCP客户端连接测试
- MCP资源访问测试
- MCP工具调用测试

#### 3. 文件操作集成测试
- 文件读写编辑的端到端测试
- 工具间协作测试

### 🔴 性能和质量测试 (可选保留)
- 现有的质量检查脚本中的测试
- 性能基准测试

## 测试保护实施策略

### 阶段1: 建立测试基线 (精简前)
1. **识别核心测试文件** - 创建必须保留的测试清单
2. **运行基线测试** - 记录当前测试通过状态
3. **创建测试保护脚本** - 自动化测试验证

### 阶段2: 实施精简监控 (精简中)
1. **分阶段测试验证** - 每个精简步骤后运行测试
2. **测试结果对比** - 比较与基线的差异
3. **问题快速定位** - 测试失败时快速诊断

### 阶段3: 最终验证 (精简后)
1. **完整功能测试** - 运行所有核心测试
2. **集成场景测试** - 验证实际使用场景
3. **性能基准测试** - 确认性能可接受

## 测试保护工具和脚本

### 1. 测试基线采集脚本
```bash
#!/bin/bash
# scripts/test-baseline.sh
echo "收集CLI核心功能测试基线..."

# 创建测试结果目录
mkdir -p test-results/baseline

# 1. 运行核心工具测试
echo "运行核心工具测试..."
bun test src/tools/BashTool/bashPermissions.test.ts --reporter=json > test-results/baseline/bash-tools.json

# 2. 运行命令系统测试
echo "运行命令系统测试..."
bun test src/commands/headless.test.ts --reporter=json > test-results/baseline/commands.json

# 3. 运行Agent相关测试
echo "运行Agent相关测试..."
bun test src/tools/AgentTool/*.test.* --reporter=json > test-results/baseline/agent-tools.json

# 4. 运行工具链核心测试
echo "运行工具链核心测试..."
bun test src/utils/ShellCommand.test.ts --reporter=json > test-results/baseline/utils.json

# 5. CLI基础功能测试
echo "测试CLI基础功能..."
./bin/claude-haha --version > test-results/baseline/cli-version.txt
./bin/claude-haha --help > test-results/baseline/cli-help.txt

echo "测试基线收集完成！"
```

### 2. 精简阶段验证脚本
```bash
#!/bin/bash
# scripts/test-simplify-verify.sh
PHASE=$1
RESULTS_DIR="test-results/phase-$PHASE"

echo "验证精简阶段: $PHASE"
mkdir -p $RESULTS_DIR

case $PHASE in
  "desktop-removed")
    echo "验证桌面组件移除..."
    
    # 验证核心工具依然工作
    bun test src/tools/BashTool/bashPermissions.test.ts --reporter=json > $RESULTS_DIR/bash-tools.json
    
    # 验证CLI依然能启动
    ./bin/claude-haha --version > $RESULTS_DIR/cli-version.txt
    ./bin/claude-haha --help > $RESULTS_DIR/cli-help.txt
    
    # 检查是否有桌面相关的导入错误
    echo "检查桌面相关导入..."
    grep -r "desktop" src/ --include="*.ts" --include="*.tsx" | grep -i "import\|from" > $RESULTS_DIR/desktop-imports.txt || true
    ;;
    
  "adapters-removed")
    echo "验证适配器移除..."
    
    # 运行核心测试
    bun test src/commands/headless.test.ts --reporter=json > $RESULTS_DIR/commands.json
    bun test src/tools/AgentTool/*.test.* --reporter=json > $RESULTS_DIR/agent-tools.json
    
    # 检查适配器相关导入
    echo "检查适配器相关导入..."
    grep -r "adapters\|telegram\|wechat\|feishu\|dingtalk" src/ --include="*.ts" --include="*.tsx" | grep -i "import\|from" > $RESULTS_DIR/adapter-imports.txt || true
    ;;
    
  "cli-simplified")
    echo "验证CLI简化..."
    
    # 测试简化后的CLI入口
    if [ -f "src/entrypoints/simplified-cli.ts" ]; then
      echo "测试简化CLI..."
      bun run src/entrypoints/simplified-cli.ts -- --version > $RESULTS_DIR/simplified-version.txt
    fi
    
    # 运行所有核心测试
    echo "运行核心测试套件..."
    bun test src/tools/ --exclude "**/*.test.tsx" --reporter=json > $RESULTS_DIR/all-tools.json
    bun test src/commands/ --exclude "**/*.test.tsx" --reporter=json > $RESULTS_DIR/all-commands.json
    ;;
    
  *)
    echo "未知阶段: $PHASE"
    exit 1
    ;;
esac

echo "阶段验证完成！"
```

### 3. 测试结果对比脚本
```bash
#!/bin/bash
# scripts/compare-test-results.sh
BASELINE=$1
CURRENT=$2

echo "对比测试结果: $BASELINE vs $CURRENT"

# 对比CLI版本输出
echo "=== CLI版本输出对比 ==="
diff test-results/$BASELINE/cli-version.txt test-results/$CURRENT/cli-version.txt || echo "无差异"

# 对比测试通过率
echo "=== 测试通过率对比 ==="
python3 -c "
import json
import sys

def get_test_stats(filepath):
    try:
        with open(filepath) as f:
            data = json.load(f)
        passed = len([t for t in data.get('testResults', []) if t.get('status') == 'pass'])
        total = len(data.get('testResults', []))
        return passed, total
    except:
        return 0, 0

base_passed, base_total = get_test_stats('test-results/$BASELINE/bash-tools.json')
curr_passed, curr_total = get_test_stats('test-results/$CURRENT/bash-tools.json')

print(f'Bash工具测试: {base_passed}/{base_total} -> {curr_passed}/{curr_total}')

if curr_passed < base_passed:
    print('警告: 测试通过率下降！')
else:
    print('测试通过率保持或提升')
"
```

## 需要创建的关键测试

### 1. 技能系统测试文件
```typescript
// test/skills/loadSkillsDir.test.ts
import { describe, expect, test, beforeEach, afterEach } from 'bun:test'
import { mkdir, writeFile, rm } from 'fs/promises'
import { join } from 'path'
import { loadSkillsDir } from '../../src/skills/loadSkillsDir'

describe('技能系统测试', () => {
  let testSkillDir: string
  
  beforeEach(async () => {
    // 创建测试技能目录
    testSkillDir = join(process.cwd(), 'test-skills-temp')
    await mkdir(testSkillDir, { recursive: true })
    
    // 创建测试技能文件
    const skillContent = `---
name: test-skill
description: 测试技能
---

这是一个测试技能。
\`\`\`bash
echo "Hello from test skill"
\`\`\`
`
    await writeFile(join(testSkillDir, 'test-skill.md'), skillContent)
  })
  
  afterEach(async () => {
    // 清理测试目录
    await rm(testSkillDir, { recursive: true, force: true })
  })
  
  test('技能目录加载', async () => {
    const skills = await loadSkillsDir(testSkillDir)
    expect(skills).toHaveLength(1)
    expect(skills[0].name).toBe('test-skill')
  })
  
  test('技能内容解析', async () => {
    const skills = await loadSkillsDir(testSkillDir)
    const skill = skills[0]
    expect(skill.description).toBe('测试技能')
    expect(skill.source).toBe('disk')
  })
})
```

### 2. MCP协议测试文件
```typescript
// test/mcp/client.test.ts
import { describe, expect, test, beforeEach, afterEach } from 'bun:test'
import { Client } from '@modelcontextprotocol/sdk/client/index.js'
import { StdioClientTransport } from '@modelcontextprotocol/sdk/client/stdio.js'

describe('MCP协议测试', () => {
  test('MCP客户端初始化', async () => {
    // 测试MCP客户端基本功能
    const client = new Client({
      name: 'test-client',
      version: '1.0.0'
    })
    
    expect(client).toBeDefined()
    expect(client.name).toBe('test-client')
  })
  
  test('MCP工具注册', async () => {
    // 测试MCP工具注册和调用
    // 这里需要模拟MCP服务器
  })
})
```

### 3. 核心工具集成测试
```typescript
// test/integration/tool-chain.test.ts
import { describe, expect, test } from 'bun:test'
import { exec } from '../../src/utils/Shell'

describe('工具链集成测试', () => {
  test('Bash工具执行', async () => {
    const result = await exec('echo "test"', { cwd: process.cwd() })
    expect(result.stdout.trim()).toBe('test')
    expect(result.exitCode).toBe(0)
  })
  
  test('文件操作工具链', async () => {
    // 测试文件读写编辑的工具链协作
    // 1. 创建文件
    // 2. 读取文件
    // 3. 编辑文件
    // 4. 验证结果
  })
})
```

## 实施时间表

### 第1周: 测试基础设施准备
1. 创建测试保护目录结构
2. 实现测试基线采集脚本
3. 运行并记录初始测试基线
4. 识别并标记关键测试用例

### 第2周: 精简监控实施
1. 实现分阶段验证脚本
2. 创建测试结果对比工具
3. 建立测试失败告警机制
4. 实施第一个精简阶段的测试保护

### 第3周: 关键测试创建
1. 创建技能系统测试
2. 创建MCP协议测试
3. 创建集成场景测试
4. 增强现有核心测试

### 第4周: 全面验证和优化
1. 运行完整测试套件
2. 优化测试性能和稳定性
3. 创建测试报告生成工具
4. 文档化测试保护流程

## 风险管理和应急计划

### 测试失败处理流程
1. **立即回滚**: 测试失败时立即停止并回滚到上一个稳定状态
2. **问题诊断**: 使用测试结果对比工具快速定位问题
3. **测试修复**: 优先修复关键功能测试
4. **重新验证**: 修复后重新运行测试套件

### 测试覆盖率保障
1. **关键路径覆盖**: 确保所有核心功能都有测试覆盖
2. **边界条件测试**: 测试异常输入和边界情况
3. **回归测试套件**: 建立防止功能退化的测试
4. **性能基准测试**: 监控性能变化趋势

### 测试环境管理
1. **环境隔离**: 使用独立的测试环境
2. **数据清理**: 每次测试后自动清理测试数据
3. **环境重建**: 提供快速环境重建脚本
4. **依赖管理**: 确保测试依赖的一致性和可用性

## 成功指标

### 量化指标
1. ✅ 核心测试通过率: ≥ 95%
2. ✅ 关键测试通过率: 100%
3. ✅ 测试执行时间: ≤ 基准时间的120%
4. ✅ 测试覆盖率: ≥ 核心代码的70%

### 质量指标
1. ✅ 所有核心功能正常工作
2. ✅ 技能系统完整可用
3. ✅ MCP协议支持完整
4. ✅ CLI启动和基础命令正常工作

### 过程指标
1. ✅ 测试自动化程度: 90%
2. ✅ 问题发现时间: ≤ 15分钟
3. ✅ 测试报告完整性: 100%
4. ✅ 应急恢复时间: ≤ 30分钟