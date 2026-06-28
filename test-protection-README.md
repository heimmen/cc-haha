# CLI测试保护框架

## 目录结构
```
test-protection/
├── README.md                    # 测试保护框架说明
├── scripts/                     # 测试脚本
│   ├── collect-baseline.sh      # 收集测试基线
│   ├── verify-phase.sh          # 阶段验证脚本
│   ├── compare-results.sh       # 结果对比脚本
│   └── run-core-tests.sh        # 运行核心测试套件
├── config/                      # 配置文件
│   ├── critical-tests.json      # 关键测试清单
│   ├── test-phases.json         # 测试阶段配置
│   └── expected-outputs/        # 预期输出文件
├── results/                     # 测试结果存储
│   ├── baseline/               # 基线测试结果
│   ├── phase-1/                # 阶段1测试结果
│   ├── phase-2/                # 阶段2测试结果
│   └── comparison-reports/     # 对比报告
└── reports/                    # 生成的报告
    ├── coverage-report.md      # 测试覆盖率报告
    ├── regression-report.md    # 回归测试报告
    └── summary-report.md       # 测试摘要报告
```

## 配置示例

### critical-tests.json
```json
{
  "criticalTests": {
    "cliStartup": [
      "./bin/claude-haha --version",
      "./bin/claude-haha --help",
      "./bin/claude-haha --dump-system-prompt"
    ],
    "coreTools": [
      "src/tools/BashTool/bashPermissions.test.ts",
      "src/tools/AgentTool/builtInAgents.test.ts",
      "src/tools/AgentTool/agentToolUtils.test.ts"
    ],
    "commands": [
      "src/commands/headless.test.ts",
      "src/commands/agent.test.ts"
    ],
    "utils": [
      "src/utils/ShellCommand.test.ts",
      "src/utils/terminalShellEnvironment.test.ts"
    ]
  },
  "integrationTests": [
    {
      "name": "file-operations-chain",
      "description": "文件操作工具链集成测试",
      "script": "test/integration/file-operations.test.ts"
    },
    {
      "name": "skill-loading",
      "description": "技能系统加载测试",
      "script": "test/skills/loadSkillsDir.test.ts"
    }
  ]
}
```

### test-phases.json
```json
{
  "phases": [
    {
      "name": "desktop-removed",
      "description": "移除桌面组件",
      "criticalTests": ["cliStartup", "coreTools"],
      "verificationSteps": [
        "检查桌面相关导入",
        "验证CLI启动",
        "运行核心工具测试"
      ]
    },
    {
      "name": "adapters-removed",
      "description": "移除适配器系统",
      "criticalTests": ["cliStartup", "commands", "coreTools"],
      "verificationSteps": [
        "检查适配器相关导入",
        "验证命令系统",
        "运行Agent工具测试"
      ]
    },
    {
      "name": "cli-simplified",
      "description": "简化CLI入口",
      "criticalTests": ["cliStartup", "coreTools", "commands", "utils"],
      "verificationSteps": [
        "测试简化CLI入口",
        "运行完整核心测试套件",
        "验证技能系统"
      ]
    }
  ]
}
```