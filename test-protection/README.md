# CLI测试保护框架

## 概述
这是一个用于在cliu-cc-haha项目精简过程中保护核心CLI功能的自动化测试框架。框架提供测试基线收集、阶段验证、结果对比等功能，确保精简过程中核心功能不被破坏。

## 目录结构
```
test-protection/
├── README.md                    # 本文件
├── scripts/                     # 测试脚本
│   ├── collect-baseline.sh      # 收集测试基线
│   ├── verify-phase.sh          # 阶段验证脚本
│   ├── compare-results.sh       # 结果对比脚本
│   └── run-core-tests.sh        # 运行核心测试套件 (待创建)
├── config/                      # 配置文件
│   ├── critical-tests.json      # 关键测试清单
│   ├── test-phases.json         # 测试阶段配置
│   └── expected-outputs/        # 预期输出文件 (待创建)
├── results/                     # 测试结果存储
│   ├── baseline/               # 基线测试结果
│   ├── phase-1/                # 阶段1测试结果
│   ├── phase-2/                # 阶段2测试结果
│   ├── comparison-reports/     # 对比报告
│   └── latest -> ...           # 最新结果符号链接
├── reports/                    # 生成的报告
│   ├── coverage-report.md      # 测试覆盖率报告 (待创建)
│   ├── regression-report.md    # 回归测试报告 (待创建)
│   └── summary-report.md       # 测试摘要报告 (待创建)
└── test-suites/                # 自定义测试套件
    ├── integration/           # 集成测试
    ├── skills/               # 技能系统测试
    └── mcp/                  # MCP协议测试
```

## 快速开始

### 1. 环境准备
确保已安装以下依赖：
- **Bun**: 项目运行时
- **jq**: JSON处理工具
- **git**: 版本控制

### 2. 收集测试基线
在开始精简前，首先收集当前完整项目的测试基线：

```bash
# 进入项目根目录
cd /home/liuchong/git/cliu-cc-haha

# 运行基线收集脚本
./test-protection/scripts/collect-baseline.sh
```

基线数据将保存到 `test-protection/results/baseline/<时间戳>/`

### 3. 精简阶段验证
在精简过程中的每个阶段，运行验证脚本：

```bash
# 验证阶段1: 移除桌面组件后
./test-protection/scripts/verify-phase.sh phase-1

# 验证阶段2: 移除适配器后  
./test-protection/scripts/verify-phase.sh phase-2

# 验证阶段3: 简化CLI后
./test-protection/scripts/verify-phase.sh phase-3
```

### 4. 对比测试结果
将当前阶段结果与基线对比：

```bash
# 对比阶段1结果与基线
./test-protection/scripts/compare-results.sh \
  test-protection/results/baseline/latest \
  test-protection/results/latest-phase-1 \
  test-protection/reports/comparison-phase1.md
```

## 配置说明

### 关键测试配置 (`config/critical-tests.json`)
定义必须保护的核心测试：
- **cliStartup**: CLI启动和基础功能测试
- **coreTools**: 核心工具系统测试
- **commands**: 命令系统测试  
- **utils**: 工具链核心测试
- **skillsSystem**: 技能系统功能测试

### 测试阶段配置 (`config/test-phases.json`)
定义精简阶段：
- **phase-0**: 基线测试 (精简前)
- **phase-1**: 移除桌面组件
- **phase-2**: 移除适配器系统
- **phase-3**: 简化CLI入口

## 工作流程

### 完整保护流程
```mermaid
graph TD
    A[开始] --> B[收集测试基线]
    B --> C{开始精简}
    
    C --> D[阶段1: 移除桌面]
    D --> E[验证阶段1]
    E --> F{测试通过?}
    F -->|是| G[阶段2: 移除适配器]
    F -->|否| H[问题诊断和修复]
    H --> D
    
    G --> I[验证阶段2]
    I --> J{测试通过?}
    J -->|是| K[阶段3: 简化CLI]
    J -->|否| L[问题诊断和修复]
    L --> G
    
    K --> M[验证阶段3]
    M --> N{测试通过?}
    N -->|是| O[完成精简]
    N -->|否| P[问题诊断和修复]
    P --> K
    
    O --> Q[生成最终报告]
    Q --> R[结束]
```

### 单个阶段工作流
```mermaid
graph LR
    A[开始阶段] --> B[运行阶段配置的测试]
    B --> C[检查导入依赖]
    C --> D[验证技能系统]
    D --> E[生成阶段报告]
    E --> F{测试通过?}
    F -->|是| G[进入下一阶段]
    F -->|否| H[停止并诊断]
```

## 脚本详细说明

### `collect-baseline.sh`
收集精简前的测试基线。

**功能**:
1. 解析关键测试配置
2. 运行CLI启动测试
3. 运行核心单元测试
4. 运行集成测试
5. 收集系统信息
6. 生成测试摘要

**输出**:
- CLI测试结果 (`cli-results.json`)
- 单元测试结果 (`unit-results.json`)
- 集成测试结果 (`integration-results.json`)
- 系统信息 (`system-info.json`)
- 测试摘要 (`summary.md`)

### `verify-phase.sh`
验证精简阶段的功能完整性。

**支持的阶段**:
- `phase-1`: 桌面组件移除验证
- `phase-2`: 适配器系统移除验证  
- `phase-3`: CLI入口简化验证

**每个阶段验证**:
1. 运行阶段特定的测试组
2. 检查相关导入依赖
3. 验证技能系统完整性
4. 生成阶段报告

### `compare-results.sh`
对比测试结果，分析变化。

**对比维度**:
1. CLI测试通过率变化
2. 单元测试通过率变化
3. 导入依赖清理情况
4. 技能系统完整性

**输出**:
- 详细对比报告 (Markdown格式)
- 警告和建议

## 自定义和扩展

### 添加新测试
1. 在 `config/critical-tests.json` 中添加测试定义
2. 创建测试文件到 `test-suites/` 相应目录
3. 更新阶段配置以包含新测试

### 创建新阶段
1. 在 `config/test-phases.json` 中添加新阶段
2. 定义该阶段需要运行的测试组
3. 添加阶段特定的验证步骤

### 扩展报告功能
1. 创建新的报告生成脚本
2. 添加数据分析和可视化
3. 集成到现有工作流中

## 最佳实践

### 测试保护原则
1. **先测试后精简**: 每个精简步骤前确保测试通过
2. **分阶段验证**: 小步快跑，频繁验证
3. **自动化监控**: 使用脚本自动化测试和验证
4. **快速回滚**: 测试失败时能快速恢复到稳定状态

### 故障处理
1. **测试失败**: 立即停止，分析失败原因
2. **性能下降**: 对比性能基准，确定可接受范围
3. **功能缺失**: 检查是否误删关键模块
4. **依赖问题**: 验证模块依赖关系

### 报告解读
1. **通过率下降**: 优先检查失败的测试用例
2. **导入未清理**: 需要手动清理相关代码
3. **系统告警**: 关注技能系统等核心组件
4. **性能变化**: 监控启动时间和资源使用

## 常见问题

### Q: 基线收集失败怎么办？
A: 检查依赖是否安装（jq、bun），确保项目能正常编译运行。

### Q: 阶段验证提示导入未清理？
A: 需要手动清理相关导入语句，可参考 `desktop-imports.txt` 或 `adapter-imports.txt` 中的提示。

### Q: 测试通过率下降如何定位问题？
A: 查看详细测试结果文件，分析失败的测试用例，检查相关功能是否被破坏。

### Q: 如何添加自定义验证步骤？
A: 编辑 `verify-phase.sh` 脚本，在相应阶段添加自定义验证逻辑。

## 接下来做什么？

### 立即开始
1. 运行 `collect-baseline.sh` 收集当前基线
2. 查看基线报告，了解当前状态
3. 基于基线开始精简工作

### 进一步优化
1. 创建缺失的集成测试
2. 添加性能基准测试
3. 完善报告和可视化
4. 集成到CI/CD流程

## 贡献和反馈

这个测试保护框架是专门为cliu-cc-haha项目精简设计的。如果您在使用过程中发现任何问题或有改进建议，请：

1. 查看测试报告中的详细日志
2. 分析问题原因
3. 提出具体的改进方案
4. 或者直接修改配置和脚本

---
**版本**: 1.0  
**创建时间**: 2026年6月28日  
**最后更新**: 2026年6月28日