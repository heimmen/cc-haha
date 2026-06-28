#!/bin/bash
# test-protection/scripts/compare-results.sh
# 测试结果对比脚本

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
RESULTS_DIR="$SCRIPT_DIR/../results"
REPORTS_DIR="$SCRIPT_DIR/../reports/comparison-reports"

# 显示用法
show_usage() {
    echo "用法: $0 <baseline-dir> <current-dir> [output-report]"
    echo ""
    echo "参数:"
    echo "  baseline-dir   基线测试结果目录 (如: results/baseline/20240101_120000)"
    echo "  current-dir    当前测试结果目录 (如: results/phase-1-20240101_130000)"
    echo "  output-report  输出报告文件路径 (可选)"
    echo ""
    echo "示例:"
    echo "  $0 results/baseline/latest results/phase-1/latest"
    echo "  $0 results/baseline/20240101_120000 results/phase-1-20240101_130000 comparison.md"
}

# 检查目录是否存在
check_directory() {
    local dir="$1"
    if [ ! -d "$dir" ]; then
        echo "错误: 目录不存在: $dir"
        return 1
    fi
    return 0
}

# 对比CLI测试结果
compare_cli_results() {
    local baseline_dir="$1"
    local current_dir="$2"
    local output_file="$3"

    echo "## CLI测试对比" >> "$output_file"

    # 查找所有CLI结果文件
    local baseline_cli_files=("$baseline_dir"/*-cli-results.json "$baseline_dir"/cli-results.json)
    local current_cli_files=("$current_dir"/*-cli-results.json "$current_dir"/cli-results.json)

    for base_file in "${baseline_cli_files[@]}"; do
        if [ -f "$base_file" ]; then
            local filename=$(basename "$base_file")
            local current_file=""

            # 尝试在current_dir中找到对应的文件
            for curr_file in "${current_cli_files[@]}"; do
                if [ -f "$curr_file" ] && [ "$(basename "$curr_file")" = "$filename" ]; then
                    current_file="$curr_file"
                    break
                fi
            done

            if [ -n "$current_file" ] && [ -f "$current_file" ]; then
                local base_total=$(jq '. | length' "$base_file" 2>/dev/null || echo "0")
                local base_passed=$(jq '[.[] | select(.exitCode == 0)] | length' "$base_file" 2>/dev/null || echo "0")
                local curr_total=$(jq '. | length' "$current_file" 2>/dev/null || echo "0")
                local curr_passed=$(jq '[.[] | select(.exitCode == 0)] | length' "$current_file" 2>/dev/null || echo "0")

                if [ "$base_total" -gt 0 ] && [ "$curr_total" -gt 0 ]; then
                    local base_pass_rate=$((base_passed * 100 / base_total))
                    local curr_pass_rate=$((curr_passed * 100 / curr_total))
                    local rate_change=$((curr_pass_rate - base_pass_rate))

                    echo "### $(basename "$base_file" .json)" >> "$output_file"
                    echo "" >> "$output_file"
                    echo "| 指标 | 基线 | 当前 | 变化 |" >> "$output_file"
                    echo "|------|------|------|------|" >> "$output_file"
                    echo "| 测试总数 | $base_total | $curr_total | +$((curr_total - base_total)) |" >> "$output_file"
                    echo "| 通过数 | $base_passed | $curr_passed | +$((curr_passed - base_passed)) |" >> "$output_file"
                    echo "| 通过率 | ${base_pass_rate}% | ${curr_pass_rate}% | ${rate_change:+${rate_change}}% |" >> "$output_file"

                    if [ "$curr_pass_rate" -lt "$base_pass_rate" ]; then
                        echo "" >> "$output_file"
                        echo "⚠️ **警告**: 通过率下降 ${rate_change#-}%" >> "$output_file"
                    fi

                    echo "" >> "$output_file"
                fi
            fi
        fi
    done

    echo "" >> "$output_file"
}

# 对比单元测试结果
compare_unit_results() {
    local baseline_dir="$1"
    local current_dir="$2"
    local output_file="$3"

    echo "## 单元测试对比" >> "$output_file"

    # 查找所有单元测试结果文件
    local baseline_unit_files=("$baseline_dir"/*-unit-results.json "$baseline_dir"/unit-results.json)
    local current_unit_files=("$current_dir"/*-unit-results.json "$current_dir"/unit-results.json)

    for base_file in "${baseline_unit_files[@]}"; do
        if [ -f "$base_file" ]; then
            local filename=$(basename "$base_file")
            local current_file=""

            # 尝试在current_dir中找到对应的文件
            for curr_file in "${current_unit_files[@]}"; do
                if [ -f "$curr_file" ] && [ "$(basename "$curr_file")" = "$filename" ]; then
                    current_file="$curr_file"
                    break
                fi
            done

            if [ -n "$current_file" ] && [ -f "$current_file" ]; then
                local base_passed=$(jq '.numPassedTests // 0' "$base_file" 2>/dev/null || echo "0")
                local base_failed=$(jq '.numFailedTests // 0' "$base_file" 2>/dev/null || echo "0")
                local base_total=$((base_passed + base_failed))

                local curr_passed=$(jq '.numPassedTests // 0' "$current_file" 2>/dev/null || echo "0")
                local curr_failed=$(jq '.numFailedTests // 0' "$current_file" 2>/dev/null || echo "0")
                local curr_total=$((curr_passed + curr_failed))

                if [ "$base_total" -gt 0 ] && [ "$curr_total" -gt 0 ]; then
                    local base_pass_rate=$((base_passed * 100 / base_total))
                    local curr_pass_rate=$((curr_passed * 100 / curr_total))
                    local rate_change=$((curr_pass_rate - base_pass_rate))

                    echo "### $(basename "$base_file" .json)" >> "$output_file"
                    echo "" >> "$output_file"
                    echo "| 指标 | 基线 | 当前 | 变化 |" >> "$output_file"
                    echo "|------|------|------|------|" >> "$output_file"
                    echo "| 测试总数 | $base_total | $curr_total | +$((curr_total - base_total)) |" >> "$output_file"
                    echo "| 通过数 | $base_passed | $curr_passed | +$((curr_passed - base_passed)) |" >> "$output_file"
                    echo "| 失败数 | $base_failed | $curr_failed | +$((curr_failed - base_failed)) |" >> "$output_file"
                    echo "| 通过率 | ${base_pass_rate}% | ${curr_pass_rate}% | ${rate_change:+${rate_change}}% |" >> "$output_file"

                    if [ "$curr_pass_rate" -lt "$base_pass_rate" ]; then
                        echo "" >> "$output_file"
                        echo "⚠️ **警告**: 通过率下降 ${rate_change#-}%" >> "$output_file"
                    fi

                    echo "" >> "$output_file"
                fi
            fi
        fi
    done

    echo "" >> "$output_file"
}

# 对比导入检查结果
compare_imports_results() {
    local baseline_dir="$1"
    local current_dir="$2"
    local output_file="$3"

    echo "## 导入依赖对比" >> "$output_file"

    # 检查桌面相关导入
    local current_desktop_imports=0
    if [ -f "$current_dir/desktop-imports.txt" ]; then
        current_desktop_imports=$(wc -l < "$current_dir/desktop-imports.txt" 2>/dev/null || echo "0")
    fi

    local current_adapter_imports=0
    if [ -f "$current_dir/adapter-imports.txt" ]; then
        current_adapter_imports=$(wc -l < "$current_dir/adapter-imports.txt" 2>/dev/null || echo "0")
    fi

    echo "| 导入类型 | 当前数量 | 状态 |" >> "$output_file"
    echo "|----------|----------|------|" >> "$output_file"

    if [ "$current_desktop_imports" -gt 0 ]; then
        echo "| 桌面相关导入 | $current_desktop_imports | ⚠️ 需要清理 |" >> "$output_file"
    else
        echo "| 桌面相关导入 | $current_desktop_imports | ✅ 已清理 |" >> "$output_file"
    fi

    if [ "$current_adapter_imports" -gt 0 ]; then
        echo "| 适配器相关导入 | $current_adapter_imports | ⚠️ 需要清理 |" >> "$output_file"
    else
        echo "| 适配器相关导入 | $current_adapter_imports | ✅ 已清理 |" >> "$output_file"
    fi

    echo "" >> "$output_file"
}

# 对比技能系统完整性
compare_skills_integrity() {
    local baseline_dir="$1"
    local current_dir="$2"
    local output_file="$3"

    if [ -f "$current_dir/skills-system-check.txt" ]; then
        echo "## 技能系统完整性检查" >> "$output_file"
        echo "" >> "$output_file"

        # 提取检查结果
        local skills_check=$(grep -E "(✓|✗) .*目录" "$current_dir/skills-system-check.txt" 2>/dev/null || echo "未找到技能系统检查结果")

        if [ -n "$skills_check" ]; then
            echo "```" >> "$output_file"
            echo "$skills_check" >> "$output_file"
            echo "```" >> "$output_file"
        else
            echo "*无技能系统完整性检查结果*" >> "$output_file"
        fi

        echo "" >> "$output_file"
    fi
}

# 生成对比摘要
generate_comparison_summary() {
    local baseline_dir="$1"
    local current_dir="$2"
    local output_file="$3"

    echo "# 测试结果对比报告" >> "$output_file"
    echo "" >> "$output_file"
    echo "## 对比信息" >> "$output_file"
    echo "" >> "$output_file"
    echo "- **基线目录**: $baseline_dir" >> "$output_file"
    echo "- **当前目录**: $current_dir" >> "$output_file"
    echo "- **对比时间**: $(date)" >> "$output_file"
    echo "" >> "$output_file"

    # 添加各部分的对比
    compare_cli_results "$baseline_dir" "$current_dir" "$output_file"
    compare_unit_results "$baseline_dir" "$current_dir" "$output_file"
    compare_imports_results "$baseline_dir" "$current_dir" "$output_file"
    compare_skills_integrity "$baseline_dir" "$current_dir" "$output_file"

    # 添加总体评估
    echo "## 总体评估" >> "$output_file"
    echo "" >> "$output_file"

    # 这里可以添加更复杂的评估逻辑
    echo "*自动对比完成，请根据上述结果进行详细分析。*" >> "$output_file"
    echo "" >> "$output_file"
    echo "## 建议" >> "$output_file"
    echo "" >> "$output_file"
    echo "1. 如果通过率下降，检查失败的测试用例" >> "$output_file"
    echo "2. 如果存在未清理的导入，进行代码清理" >> "$output_file"
    echo "3. 确保技能系统关键组件完整" >> "$output_file"
    echo "4. 对比性能变化，确保在可接受范围内" >> "$output_file"
    echo "" >> "$output_file"
    echo "---" >> "$output_file"
    echo "*生成时间: $(date)*" >> "$output_file"
    echo "*测试保护框架版本: 1.0*" >> "$output_file"
}

main() {
    if [ $# -lt 2 ]; then
        show_usage
        exit 1
    fi

    local baseline_dir="$1"
    local current_dir="$2"
    local output_report="${3:-}"

    # 检查目录
    check_directory "$baseline_dir" || exit 1
    check_directory "$current_dir" || exit 1

    # 解析目录路径
    baseline_dir=$(realpath "$baseline_dir")
    current_dir=$(realpath "$current_dir")

    echo "=== 测试结果对比 ==="
    echo "基线目录: $baseline_dir"
    echo "当前目录: $current_dir"
    echo ""

    # 创建报告目录
    mkdir -p "$REPORTS_DIR"
    local timestamp=$(date +"%Y%m%d_%H%M%S")

    if [ -z "$output_report" ]; then
        output_report="$REPORTS_DIR/comparison-${timestamp}.md"
    fi

    echo "生成对比报告: $output_report"

    # 生成对比报告
    generate_comparison_summary "$baseline_dir" "$current_dir" "$output_report"

    echo ""
    echo "=== 对比完成 ==="
    echo "报告已生成: $output_report"
    echo ""
    echo "建议查看报告内容，特别注意:"
    echo "1. 测试通过率变化"
    echo "2. 导入依赖清理情况"
    echo "3. 技能系统完整性"
    echo "4. 任何警告信息"
}

main "$@"