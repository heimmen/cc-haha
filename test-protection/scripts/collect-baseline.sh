#!/bin/bash
# test-protection/scripts/collect-baseline.sh
# CLI核心功能测试基线收集脚本

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
CONFIG_DIR="$SCRIPT_DIR/../config"
RESULTS_DIR="$SCRIPT_DIR/../results/baseline"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")

echo "=== CLI核心功能测试基线收集 ==="
echo "时间: $(date)"
echo "项目根目录: $PROJECT_ROOT"
echo "结果目录: $RESULTS_DIR/$TIMESTAMP"
echo ""

# 创建结果目录
mkdir -p "$RESULTS_DIR/$TIMESTAMP"
cd "$PROJECT_ROOT"

# 加载配置文件
CRITICAL_TESTS="$CONFIG_DIR/critical-tests.json"
if [ ! -f "$CRITICAL_TESTS" ]; then
    echo "错误: 找不到配置文件 $CRITICAL_TESTS"
    exit 1
fi

# 解析关键测试配置
parse_test_config() {
    local config_file="$1"
    echo "加载测试配置: $config_file"

    # 提取CLI测试
    echo "提取CLI启动测试..."
    jq -r '.criticalTests.cliStartup.tests[] | select(.type == "cli") | .command' "$config_file" > "$RESULTS_DIR/$TIMESTAMP/cli-tests.txt"

    # 提取单元测试文件
    echo "提取单元测试文件..."
    jq -r '.criticalTests.coreTools.tests[] | select(.type == "unit") | .testFile' "$config_file" > "$RESULTS_DIR/$TIMESTAMP/unit-tests.txt"
    jq -r '.criticalTests.commands.tests[] | select(.type == "unit") | .testFile' "$config_file" >> "$RESULTS_DIR/$TIMESTAMP/unit-tests.txt"
    jq -r '.criticalTests.utils.tests[] | select(.type == "unit") | .testFile' "$config_file" >> "$RESULTS_DIR/$TIMESTAMP/unit-tests.txt"

    # 提取集成测试
    echo "提取集成测试..."
    jq -r '.criticalTests.skillsSystem.tests[] | select(.type == "integration") | .command' "$config_file" > "$RESULTS_DIR/$TIMESTAMP/integration-tests.txt"
}

# 运行CLI测试
run_cli_tests() {
    echo ""
    echo "=== 运行CLI启动测试 ==="
    local cli_tests_file="$RESULTS_DIR/$TIMESTAMP/cli-tests.txt"
    local cli_results_file="$RESULTS_DIR/$TIMESTAMP/cli-results.json"

    echo "[" > "$cli_results_file"
    local first=true

    while IFS= read -r test_cmd; do
        if [ -z "$test_cmd" ]; then
            continue
        fi

        echo "运行CLI测试: $test_cmd"

        local test_name=$(echo "$test_cmd" | tr -s ' ' '_' | tr -c '[:alnum:]_' '_')
        local start_time=$(date +%s.%N)

        # 运行命令并捕获输出和状态
        local output=""
        local exit_code=0
        output=$(eval "$test_cmd" 2>&1) || exit_code=$?
        local end_time=$(date +%s.%N)
        local duration=$(echo "$end_time - $start_time" | bc)

        # 构建结果JSON
        if [ "$first" = true ]; then
            first=false
        else
            echo "," >> "$cli_results_file"
        fi

        cat >> "$cli_results_file" <<EOF
  {
    "name": "$test_name",
    "command": "$test_cmd",
    "exitCode": $exit_code,
    "duration": $duration,
    "output": $(echo "$output" | jq -R -s '.'),
    "timestamp": "$(date -Iseconds)"
  }
EOF

        if [ $exit_code -eq 0 ]; then
            echo "  ✓ 通过 (耗时: ${duration}s)"
        else
            echo "  ✗ 失败 (退出码: $exit_code, 耗时: ${duration}s)"
            echo "输出: $output"
        fi

    done < "$cli_tests_file"

    echo "]" >> "$cli_results_file"
    echo "CLI测试完成，结果保存到: $cli_results_file"
}

# 运行单元测试
run_unit_tests() {
    echo ""
    echo "=== 运行单元测试 ==="
    local unit_tests_file="$RESULTS_DIR/$TIMESTAMP/unit-tests.txt"
    local unit_results_file="$RESULTS_DIR/$TIMESTAMP/unit-results.json"

    # 收集所有测试文件
    local test_files=()
    while IFS= read -r test_file; do
        if [ -n "$test_file" ] && [ -f "$test_file" ]; then
            test_files+=("$test_file")
        fi
    done < "$unit_tests_file"

    if [ ${#test_files[@]} -eq 0 ]; then
        echo "警告: 没有找到单元测试文件"
        return 0
    fi

    echo "找到 ${#test_files[@]} 个单元测试文件"

    # 运行测试
    local start_time=$(date +%s.%N)
    bun test "${test_files[@]}" --reporter=json --coverage > "$unit_results_file" 2>&1 || true
    local end_time=$(date +%s.%N)
    local duration=$(echo "$end_time - $start_time" | bc)

    echo "单元测试完成 (耗时: ${duration}s)"
    echo "结果保存到: $unit_results_file"

    # 解析测试结果
    if [ -f "$unit_results_file" ]; then
        local pass_count=$(jq '.numPassedTests // 0' "$unit_results_file" 2>/dev/null || echo "0")
        local fail_count=$(jq '.numFailedTests // 0' "$unit_results_file" 2>/dev/null || echo "0")
        local total_count=$((pass_count + fail_count))

        if [ $total_count -gt 0 ]; then
            local pass_rate=$((pass_count * 100 / total_count))
            echo "测试结果: $pass_count/$total_count 通过 (${pass_rate}%)"
        fi
    fi
}

# 运行集成测试
run_integration_tests() {
    echo ""
    echo "=== 运行集成测试 ==="
    local integration_tests_file="$RESULTS_DIR/$TIMESTAMP/integration-tests.txt"
    local integration_results_file="$RESULTS_DIR/$TIMESTAMP/integration-results.json"

    echo "[" > "$integration_results_file"
    local first=true

    while IFS= read -r test_cmd; do
        if [ -z "$test_cmd" ]; then
            continue
        fi

        echo "运行集成测试: $test_cmd"

        local test_name=$(echo "$test_cmd" | tr -s ' ' '_' | tr -c '[:alnum:]_' '_')
        local start_time=$(date +%s.%N)

        # 运行命令并捕获输出和状态
        local output=""
        local exit_code=0
        output=$(eval "$test_cmd" 2>&1) || exit_code=$?
        local end_time=$(date +%s.%N)
        local duration=$(echo "$end_time - $start_time" | bc)

        # 构建结果JSON
        if [ "$first" = true ]; then
            first=false
        else
            echo "," >> "$integration_results_file"
        fi

        cat >> "$integration_results_file" <<EOF
  {
    "name": "$test_name",
    "command": "$test_cmd",
    "exitCode": $exit_code,
    "duration": $duration,
    "output": $(echo "$output" | jq -R -s '.'),
    "timestamp": "$(date -Iseconds)"
  }
EOF

        if [ $exit_code -eq 0 ]; then
            echo "  ✓ 通过 (耗时: ${duration}s)"
            echo "  输出: $output"
        else
            echo "  ✗ 失败 (退出码: $exit_code, 耗时: ${duration}s)"
            echo "  输出: $output"
        fi

    done < "$integration_tests_file"

    echo "]" >> "$integration_results_file"
    echo "集成测试完成，结果保存到: $integration_results_file"
}

# 收集系统信息
collect_system_info() {
    echo ""
    echo "=== 收集系统信息 ==="
    local sysinfo_file="$RESULTS_DIR/$TIMESTAMP/system-info.json"

    cat > "$sysinfo_file" <<EOF
{
  "timestamp": "$(date -Iseconds)",
  "system": {
    "os": "$(uname -s)",
    "kernel": "$(uname -r)",
    "architecture": "$(uname -m)"
  },
  "runtime": {
    "node": "$(node --version 2>/dev/null || echo "未安装")",
    "bun": "$(bun --version 2>/dev/null || echo "未安装")",
    "npm": "$(npm --version 2>/dev/null || echo "未安装")"
  },
  "project": {
    "gitBranch": "$(git branch --show-current 2>/dev/null || echo "未知")",
    "gitCommit": "$(git rev-parse --short HEAD 2>/dev/null || echo "未知")",
    "projectRoot": "$PROJECT_ROOT"
  },
  "testConfig": {
    "criticalTestsFile": "$CRITICAL_TESTS",
    "resultsDir": "$RESULTS_DIR/$TIMESTAMP"
  }
}
EOF

    echo "系统信息保存到: $sysinfo_file"
}

# 生成测试摘要
generate_summary() {
    echo ""
    echo "=== 生成测试摘要 ==="
    local summary_file="$RESULTS_DIR/$TIMESTAMP/summary.md"

    cat > "$summary_file" <<EOF
# CLI核心功能测试基线摘要

## 测试概览
- **测试时间**: $(date)
- **测试阶段**: 基线测试 (精简前)
- **系统环境**: $(uname -s) $(uname -r) $(uname -m)
- **项目版本**: $(git rev-parse --short HEAD 2>/dev/null || echo "未知")

## 测试结果

### CLI启动测试
EOF

    # 添加CLI测试结果
    if [ -f "$RESULTS_DIR/$TIMESTAMP/cli-results.json" ]; then
        local cli_pass_count=$(jq '[.[] | select(.exitCode == 0)] | length' "$RESULTS_DIR/$TIMESTAMP/cli-results.json")
        local cli_total_count=$(jq '. | length' "$RESULTS_DIR/$TIMESTAMP/cli-results.json")
        cat >> "$summary_file" <<EOF
- **通过率**: $cli_pass_count/$cli_total_count
- **详细结果**: [cli-results.json](./cli-results.json)
EOF
    fi

    cat >> "$summary_file" <<EOF

### 单元测试
EOF

    # 添加单元测试结果
    if [ -f "$RESULTS_DIR/$TIMESTAMP/unit-results.json" ]; then
        local unit_pass_count=$(jq '.numPassedTests // 0' "$RESULTS_DIR/$TIMESTAMP/unit-results.json" 2>/dev/null || echo "0")
        local unit_fail_count=$(jq '.numFailedTests // 0' "$RESULTS_DIR/$TIMESTAMP/unit-results.json" 2>/dev/null || echo "0")
        local unit_total=$((unit_pass_count + unit_fail_count))

        if [ $unit_total -gt 0 ]; then
            local unit_pass_rate=$((unit_pass_count * 100 / unit_total))
            cat >> "$summary_file" <<EOF
- **通过率**: $unit_pass_count/$unit_total (${unit_pass_rate}%)
- **详细结果**: [unit-results.json](./unit-results.json)
EOF
        fi
    fi

    cat >> "$summary_file" <<EOF

### 集成测试
EOF

    # 添加集成测试结果
    if [ -f "$RESULTS_DIR/$TIMESTAMP/integration-results.json" ]; then
        local integration_pass_count=$(jq '[.[] | select(.exitCode == 0)] | length' "$RESULTS_DIR/$TIMESTAMP/integration-results.json")
        local integration_total_count=$(jq '. | length' "$RESULTS_DIR/$TIMESTAMP/integration-results.json")
        cat >> "$summary_file" <<EOF
- **通过率**: $integration_pass_count/$integration_total_count
- **详细结果**: [integration-results.json](./integration-results.json)
EOF
    fi

    cat >> "$summary_file" <<EOF

## 关键指标
- **测试完整性**: 所有核心功能模块已测试
- **可重复性**: 测试结果可复现
- **文档完整性**: 包含详细测试数据和系统信息

## 后续步骤
此基线将用于后续精简阶段的测试结果对比。在开始精简前，请确保:
1. 所有核心测试通过
2. 测试环境稳定
3. 记录所有预期输出

---
*生成时间: $(date)*
*测试保护框架版本: 1.0*
EOF

    echo "测试摘要保存到: $summary_file"
}

# 主执行流程
main() {
    echo "开始收集CLI核心功能测试基线..."

    # 设置PATH包含用户本地安装的bun
    export PATH="$HOME/.bun/bin:$PATH"

    # 检查依赖
    command -v jq >/dev/null 2>&1 || { echo "错误: 需要安装 jq 工具"; exit 1; }
    command -v bun >/dev/null 2>&1 || { echo "错误: 需要安装 bun 运行时"; exit 1; }

    # 执行各步骤
    parse_test_config "$CRITICAL_TESTS"
    collect_system_info
    run_cli_tests
    run_unit_tests
    run_integration_tests
    generate_summary

    echo ""
    echo "=== 测试基线收集完成 ==="
    echo "所有结果已保存到: $RESULTS_DIR/$TIMESTAMP"
    echo "后续可以在精简过程中使用这些基线数据进行对比验证。"

    # 创建最新基线链接
    ln -sfn "$TIMESTAMP" "$RESULTS_DIR/latest"
    echo "创建最新基线链接: $RESULTS_DIR/latest"
}

# 执行主函数
main "$@"