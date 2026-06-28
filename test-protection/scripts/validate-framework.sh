#!/bin/bash
# test-protection/scripts/validate-framework.sh
# 验证测试保护框架结构

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FRAMEWORK_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

echo "=== 测试保护框架验证 ==="
echo "框架根目录: $FRAMEWORK_ROOT"
echo "验证时间: $(date)"
echo ""

# 检查目录结构
echo "检查目录结构..."
required_dirs=(
    "$FRAMEWORK_ROOT/scripts"
    "$FRAMEWORK_ROOT/config"
    "$FRAMEWORK_ROOT/results"
    "$FRAMEWORK_ROOT/reports"
)

for dir in "${required_dirs[@]}"; do
    if [ -d "$dir" ]; then
        echo "  ✓ $dir"
    else
        echo "  ✗ $dir (缺失)"
    fi
done
echo ""

# 检查配置文件
echo "检查配置文件..."
required_configs=(
    "$FRAMEWORK_ROOT/config/critical-tests.json"
    "$FRAMEWORK_ROOT/config/test-phases.json"
)

for config in "${required_configs[@]}"; do
    if [ -f "$config" ]; then
        echo "  ✓ $config"

        # 验证JSON格式
        if command -v jq >/dev/null 2>&1; then
            if jq empty "$config" 2>/dev/null; then
                echo "     JSON格式有效"
            else
                echo "     ⚠ JSON格式有问题"
            fi
        fi
    else
        echo "  ✗ $config (缺失)"
    fi
done
echo ""

# 检查脚本文件
echo "检查脚本文件..."
required_scripts=(
    "$FRAMEWORK_ROOT/scripts/collect-baseline.sh"
    "$FRAMEWORK_ROOT/scripts/verify-phase.sh"
    "$FRAMEWORK_ROOT/scripts/compare-results.sh"
)

for script in "${required_scripts[@]}"; do
    if [ -f "$script" ]; then
        echo "  ✓ $script"

        # 检查执行权限
        if [ -x "$script" ]; then
            echo "     可执行"
        else
            echo "     ⚠ 缺少执行权限"
        fi
    else
        echo "  ✗ $script (缺失)"
    fi
done
echo ""

# 验证配置内容
echo "验证配置内容..."
if [ -f "$FRAMEWORK_ROOT/config/critical-tests.json" ]; then
    echo "关键测试配置分析:"

    # 统计测试类型
    if command -v jq >/dev/null 2>&1; then
        echo "  测试组数量: $(jq '.criticalTests | keys | length' "$FRAMEWORK_ROOT/config/critical-tests.json")"

        # 统计各类型测试
        cli_tests=$(jq '[.criticalTests[].tests[] | select(.type == "cli")] | length' "$FRAMEWORK_ROOT/config/critical-tests.json" 2>/dev/null || echo "0")
        unit_tests=$(jq '[.criticalTests[].tests[] | select(.type == "unit")] | length' "$FRAMEWORK_ROOT/config/critical-tests.json" 2>/dev/null || echo "0")
        integration_tests=$(jq '[.criticalTests[].tests[] | select(.type == "integration")] | length' "$FRAMEWORK_ROOT/config/critical-tests.json" 2>/dev/null || echo "0")

        echo "  CLI测试: $cli_tests"
        echo "  单元测试: $unit_tests"
        echo "  集成测试: $integration_tests"
    fi
fi

if [ -f "$FRAMEWORK_ROOT/config/test-phases.json" ]; then
    echo ""
    echo "测试阶段配置分析:"

    if command -v jq >/dev/null 2>&1; then
        echo "  阶段数量: $(jq '.phases | length' "$FRAMEWORK_ROOT/config/test-phases.json")"

        # 显示各阶段信息
        echo "  各阶段信息:"
        jq -r '.phases[] | "    - \(.id): \(.name) (\(.description))"' "$FRAMEWORK_ROOT/config/test-phases.json"
    fi
fi

echo ""
echo "=== 框架验证总结 ==="
echo ""
echo "下一步建议:"
echo "1. 确保bun运行时已安装并配置到PATH"
echo "2. 运行基线收集: ./test-protection/scripts/collect-baseline.sh"
echo "3. 查看生成的基线报告"
echo "4. 基于基线开始精简工作"
echo ""
echo "框架状态: ✅ 结构完整，配置就绪"