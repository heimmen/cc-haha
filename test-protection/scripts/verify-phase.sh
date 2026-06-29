#!/bin/bash
# test-protection/scripts/verify-phase.sh
# CLI精简阶段验证脚本

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
CONFIG_DIR="$SCRIPT_DIR/../config"
PHASES_CONFIG="$CONFIG_DIR/test-phases.json"
CRITICAL_TESTS_CONFIG="$CONFIG_DIR/critical-tests.json"
RESULTS_DIR="$SCRIPT_DIR/../results"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")

# 显示用法
show_usage() {
    echo "用法: $0 <phase-name>"
    echo ""
    echo "可用阶段:"
    jq -r '.phases[] | "  \(.id): \(.name) - \(.description)"' "$PHASES_CONFIG" 2>/dev/null || echo "  无法读取阶段配置"
    echo ""
    echo "示例:"
    echo "  $0 phase-1        # 验证阶段1 (desktop-removed)"
    echo "  $0 baseline       # 运行基线测试"
}

# 检查依赖
check_dependencies() {
    # 设置PATH包含用户本地安装的bun
    export PATH="$HOME/.bun/bin:$PATH"

    local missing_deps=()

    for dep in jq bun; do
        if ! command -v "$dep" >/dev/null 2>&1; then
            missing_deps+=("$dep")
        fi
    done

    if [ ${#missing_deps[@]} -gt 0 ]; then
        echo "错误: 缺少必要的依赖: ${missing_deps[*]}"
        exit 1
    fi
}

# 获取阶段配置
get_phase_config() {
    local phase_id="$1"
    local phase_config

    if [ "$phase_id" = "baseline" ]; then
        phase_config=$(jq '.phases[] | select(.id == "phase-0")' "$PHASES_CONFIG" 2>/dev/null)
    else
        phase_config=$(jq --arg phase "$phase_id" '.phases[] | select(.id == $phase)' "$PHASES_CONFIG" 2>/dev/null)
    fi

    if [ -z "$phase_config" ]; then
        echo "错误: 找不到阶段 '$phase_id' 的配置"
        return 1
    fi

    echo "$phase_config"
}

# 创建结果目录
create_results_dir() {
    local phase_id="$1"
    local phase_dir="$RESULTS_DIR/$phase_id-$TIMESTAMP"

    mkdir -p "$phase_dir"
    echo "$phase_dir"
}

# 解析测试组
parse_test_groups() {
    local phase_config="$1"
    local phase_dir="$2"

    # 提取测试组名称
    local test_groups=$(echo "$phase_config" | jq -r '.criticalTestGroups[]')

    # 为每个测试组创建测试列表
    for group in $test_groups; do
        echo "处理测试组: $group"

        # 从关键测试配置中提取该组的测试
        local tests=$(jq --arg group "$group" '.criticalTests[$group].tests[]' "$CRITICAL_TESTS_CONFIG" 2>/dev/null)

        if [ -n "$tests" ]; then
            # 分离不同类型的测试
            echo "$tests" | jq -r 'select(.type == "cli") | .command' > "$phase_dir/${group}-cli-tests.txt"
            echo "$tests" | jq -r 'select(.type == "unit") | .testFile' > "$phase_dir/${group}-unit-tests.txt"
            echo "$tests" | jq -r 'select(.type == "integration") | .command' > "$phase_dir/${group}-integration-tests.txt"
        fi
    done
}

# 运行CLI测试
run_cli_tests() {
    local test_file="$1"
    local results_file="$2"
    local group_name="$3"

    if [ ! -s "$test_file" ]; then
        return 0
    fi

    echo "  运行CLI测试..."

    echo "[" > "$results_file"
    local first=true

    while IFS= read -r test_cmd; do
        if [ -z "$test_cmd" ]; then
            continue
        fi

        local test_name=$(echo "$test_cmd" | tr -s ' ' '_' | tr -c '[:alnum:]_' '_')
        local start_time=$(date +%s.%N)

        # 运行命令
        local output=""
        local exit_code=0
        output=$(eval "$test_cmd" 2>&1) || exit_code=$?
        local end_time=$(date +%s.%N)
        local duration=$(echo "$end_time - $start_time" | bc)

        # 添加结果
        if [ "$first" = true ]; then
            first=false
        else
            echo "," >> "$results_file"
        fi

        cat >> "$results_file" <<EOF
  {
    "group": "$group_name",
    "name": "$test_name",
    "command": "$test_cmd",
    "exitCode": $exit_code,
    "duration": $duration,
    "output": $(echo "$output" | jq -R -s '.'),
    "timestamp": "$(date -Iseconds)"
  }
EOF

        if [ $exit_code -eq 0 ]; then
            echo "    ✓ $test_name (${duration}s)"
        else
            echo "    ✗ $test_name 失败 (退出码: $exit_code, ${duration}s)"
        fi

    done < "$test_file"

    echo "]" >> "$results_file"
}

# 运行单元测试
run_unit_tests() {
    local test_file="$1"
    local results_file="$2"
    local group_name="$3"

    if [ ! -s "$test_file" ]; then
        return 0
    fi

    echo "  运行单元测试..."

    # 收集测试文件
    local test_files=()
    while IFS= read -r test_path; do
        if [ -n "$test_path" ] && [ -f "$PROJECT_ROOT/$test_path" ]; then
            test_files+=("$test_path")
        fi
    done < "$test_file"

    if [ ${#test_files[@]} -eq 0 ]; then
        echo "    ⚠ 没有有效的测试文件"
        return 0
    fi

    echo "    找到 ${#test_files[@]} 个测试文件"

    # 运行测试
    local start_time=$(date +%s.%N)
    cd "$PROJECT_ROOT"
    bun test "${test_files[@]}" --reporter=json > "$results_file" 2>&1 || true
    local end_time=$(date +%s.%N)
    local duration=$(echo "$end_time - $start_time" | bc)

    # 添加分组信息
    if [ -s "$results_file" ]; then
        local temp_file="$results_file.tmp"
        jq --arg group "$group_name" '. + {group: $group, duration: '"$duration"'}' "$results_file" > "$temp_file"
        mv "$temp_file" "$results_file"
    fi

    echo "    完成 (${duration}s)"
}

# 运行集成测试
run_integration_tests() {
    local test_file="$1"
    local results_file="$2"
    local group_name="$3"

    if [ ! -s "$test_file" ]; then
        return 0
    fi

    echo "  运行集成测试..."

    echo "[" > "$results_file"
    local first=true

    while IFS= read -r test_cmd; do
        if [ -z "$test_cmd" ]; then
            continue
        fi

        local test_name=$(echo "$test_cmd" | tr -s ' ' '_' | tr -c '[:alnum:]_' '_')
        local start_time=$(date +%s.%N)

        # 运行命令
        local output=""
        local exit_code=0
        output=$(eval "$test_cmd" 2>&1) || exit_code=$?
        local end_time=$(date +%s.%N)
        local duration=$(echo "$end_time - $start_time" | bc)

        # 添加结果
        if [ "$first" = true ]; then
            first=false
        else
            echo "," >> "$results_file"
        fi

        cat >> "$results_file" <<EOF
  {
    "group": "$group_name",
    "name": "$test_name",
    "command": "$test_cmd",
    "exitCode": $exit_code,
    "duration": $duration,
    "output": $(echo "$output" | jq -R -s '.'),
    "timestamp": "$(date -Iseconds)"
  }
EOF

        if [ $exit_code -eq 0 ]; then
            echo "    ✓ $test_name (${duration}s)"
        else
            echo "    ✗ $test_name 失败 (退出码: $exit_code, ${duration}s)"
        fi

    done < "$test_file"

    echo "]" >> "$results_file"
}

# 检查桌面导入
check_desktop_imports() {
    local phase_id="$1"
    local phase_dir="$2"

    if [ "$phase_id" = "phase-1" ] || [ "$phase_id" = "phase-2" ] || [ "$phase_id" = "phase-3" ]; then
        echo "  检查桌面相关导入..."

        local imports_file="$phase_dir/desktop-imports.txt"
        grep -r "desktop" src/ --include="*.ts" --include="*.tsx" 2>/dev/null | \
            grep -i "import\|from\|require" > "$imports_file" || true

        local import_count=$(wc -l < "$imports_file" 2>/dev/null || echo "0")
        echo "    找到 $import_count 个桌面相关导入"

        if [ "$import_count" -gt 0 ]; then
            echo "    ⚠ 警告: 发现桌面相关导入，可能需要清理"
        fi
    fi
}

# 检查适配器导入
check_adapter_imports() {
    local phase_id="$1"
    local phase_dir="$2"

    if [ "$phase_id" = "phase-2" ] || [ "$phase_id" = "phase-3" ]; then
        echo "  检查适配器相关导入..."

        local imports_file="$phase_dir/adapter-imports.txt"
        grep -r "adapters\|telegram\|wechat\|feishu\|dingtalk" src/ --include="*.ts" --include="*.tsx" 2>/dev/null | \
            grep -i "import\|from\|require" > "$imports_file" || true

        local import_count=$(wc -l < "$imports_file" 2>/dev/null || echo "0")
        echo "    找到 $import_count 个适配器相关导入"

        if [ "$import_count" -gt 0 ]; then
            echo "    ⚠ 警告: 发现适配器相关导入，可能需要清理"
        fi
    fi
}

# 验证技能系统完整性
verify_skills_system() {
    local phase_dir="$1"

    echo "  验证技能系统完整性..."

    local skills_check_file="$phase_dir/skills-system-check.txt"

    cat > "$skills_check_file" <<EOF
技能系统完整性检查报告
检查时间: $(date)

1. 目录结构检查:
EOF

    # 检查关键目录
    for dir in "src/skills" "src/services/mcp" "src/tools/SkillTool" "src/commands/skills"; do
        if [ -d "$PROJECT_ROOT/$dir" ]; then
            echo "  ✓ $dir 目录存在" >> "$skills_check_file"
        else
            echo "  ✗ $dir 目录缺失" >> "$skills_check_file"
        fi
    done

    echo "" >> "$skills_check_file"
    echo "2. 关键文件检查:" >> "$skills_check_file"

    # 检查关键文件
    for file in "src/skills/loadSkillsDir.ts" "src/skills/bundledSkills.ts" "src/services/mcp/client.ts"; do
        if [ -f "$PROJECT_ROOT/$file" ]; then
            echo "  ✓ $file 文件存在" >> "$skills_check_file"
        else
            echo "  ✗ $file 文件缺失" >> "$skills_check_file"
        fi
    done

    echo "技能系统检查完成，报告保存到: $skills_check_file"
}

# 收集阶段信息
collect_phase_info() {
    local phase_id="$1"
    local phase_config="$2"
    local phase_dir="$3"

    local info_file="$phase_dir/phase-info.json"

    cat > "$info_file" <<EOF
{
  "phase": {
    "id": "$phase_id",
    "name": $(echo "$phase_config" | jq '.name'),
    "description": $(echo "$phase_config" | jq '.description')
  },
  "timestamp": "$(date -Iseconds)",
  "system": {
    "os": "$(uname -s)",
    "kernel": "$(uname -r)",
    "architecture": "$(uname -m)"
  },
  "git": {
    "branch": "$(git branch --show-current 2>/dev/null || echo "未知")",
    "commit": "$(git rev-parse --short HEAD 2>/dev/null || echo "未知")",
    "status": "$(git status --porcelain | wc -l) 个未提交文件"
  }
}
EOF

    echo "阶段信息保存到: $info_file"
}

# 生成阶段摘要
generate_phase_summary() {
    local phase_id="$1"
    local phase_config="$2"
    local phase_dir="$3"

    local summary_file="$phase_dir/summary.md"

    local phase_name=$(echo "$phase_config" | jq -r '.name')
    local phase_desc=$(echo "$phase_config" | jq -r '.description')

    cat > "$summary_file" <<EOF
# CLI精简阶段验证摘要

## 阶段信息
- **阶段ID**: $phase_id
- **阶段名称**: $phase_name
- **阶段描述**: $phase_desc
- **验证时间**: $(date)
- **系统环境**: $(uname -s) $(uname -r) $(uname -m)
- **Git状态**: $(git rev-parse --short HEAD 2>/dev/null) ($(git branch --show-current 2>/dev/null))

## 验证步骤
EOF

    # 添加验证步骤
    echo "$phase_config" | jq -r '.verificationSteps[]' | while IFS= read -r step; do
        echo "- $step" >> "$summary_file"
    done

    cat >> "$summary_file" <<EOF

## 测试结果
EOF

    # 汇总测试结果
    local total_cli_tests=0
    local passed_cli_tests=0
    local total_unit_tests=0
    local passed_unit_tests=0

    # 统计CLI测试结果
    for cli_result_file in "$phase_dir"/*-cli-results.json; do
        if [ -f "$cli_result_file" ]; then
            local group_cli_total=$(jq '. | length' "$cli_result_file" 2>/dev/null || echo "0")
            local group_cli_passed=$(jq '[.[] | select(.exitCode == 0)] | length' "$cli_result_file" 2>/dev/null || echo "0")

            total_cli_tests=$((total_cli_tests + group_cli_total))
            passed_cli_tests=$((passed_cli_tests + group_cli_passed))
        fi
    done

    # 统计单元测试结果
    for unit_result_file in "$phase_dir"/*-unit-results.json; do
        if [ -f "$unit_result_file" ]; then
            local group_unit_passed=$(jq '.numPassedTests // 0' "$unit_result_file" 2>/dev/null || echo "0")
            local group_unit_failed=$(jq '.numFailedTests // 0' "$unit_result_file" 2>/dev/null || echo "0")
            local group_unit_total=$((group_unit_passed + group_unit_failed))

            total_unit_tests=$((total_unit_tests + group_unit_total))
            passed_unit_tests=$((passed_unit_tests + group_unit_passed))
        fi
    done

    if [ $total_cli_tests -gt 0 ]; then
        local cli_pass_rate=$((passed_cli_tests * 100 / total_cli_tests))
        cat >> "$summary_file" <<EOF
### CLI测试
- **总计**: $total_cli_tests 个测试
- **通过**: $passed_cli_tests 个 (${cli_pass_rate}%)
EOF
    fi

    if [ $total_unit_tests -gt 0 ]; then
        local unit_pass_rate=$((passed_unit_tests * 100 / total_unit_tests))
        cat >> "$summary_file" <<EOF
### 单元测试
- **总计**: $total_unit_tests 个测试
- **通过**: $passed_unit_tests 个 (${unit_pass_rate}%)
EOF
    fi

    cat >> "$summary_file" <<EOF

## 完整性检查
EOF

    # 添加完整性检查结果
    if [ -f "$phase_dir/desktop-imports.txt" ]; then
        local desktop_imports=$(wc -l < "$phase_dir/desktop-imports.txt" 2>/dev/null || echo "0")
        if [ "$desktop_imports" -gt 0 ]; then
            echo "- ⚠ 发现 $desktop_imports 个桌面相关导入" >> "$summary_file"
        else
            echo "- ✓ 无桌面相关导入" >> "$summary_file"
        fi
    fi

    if [ -f "$phase_dir/adapter-imports.txt" ]; then
        local adapter_imports=$(wc -l < "$phase_dir/adapter-imports.txt" 2>/dev/null || echo "0")
        if [ "$adapter_imports" -gt 0 ]; then
            echo "- ⚠ 发现 $adapter_imports 个适配器相关导入" >> "$summary_file"
        else
            echo "- ✓ 无适配器相关导入" >> "$summary_file"
        fi
    fi

    if [ -f "$phase_dir/skills-system-check.txt" ]; then
        echo "- ✓ 技能系统完整性检查完成" >> "$summary_file"
    fi

    cat >> "$summary_file" <<EOF

## 预期结果
$(echo "$phase_config" | jq -r '.expectedOutcome')

## 评估结果
$(if [ "$passed_cli_tests" -eq "$total_cli_tests" ] && [ "$passed_unit_tests" -eq "$total_unit_tests" ]; then
    echo "✅ 阶段验证通过：所有核心测试通过，功能完整性良好"
else
    echo "❌ 阶段验证失败：部分测试未通过，需要检查问题"
fi)

## 详细结果
所有详细测试结果可在当前目录查看：
- 各测试组的详细结果文件
- 导入检查报告
- 技能系统完整性检查

---
*生成时间: $(date)*
*测试保护框架版本: 1.0*
EOF

    echo "阶段摘要保存到: $summary_file"
}

# 主执行函数
main() {
    if [ $# -lt 1 ]; then
        show_usage
        exit 1
    fi

    local phase_id="$1"

    echo "=== CLI精简阶段验证 ==="
    echo "阶段: $phase_id"
    echo "时间: $(date)"
    echo ""

    # 检查依赖
    check_dependencies

    # 获取阶段配置
    echo "加载阶段配置..."
    local phase_config
    phase_config=$(get_phase_config "$phase_id") || exit 1

    local phase_name=$(echo "$phase_config" | jq -r '.name')
    local phase_desc=$(echo "$phase_config" | jq -r '.description')

    echo "阶段名称: $phase_name"
    echo "阶段描述: $phase_desc"
    echo ""

    # 创建结果目录
    echo "创建结果目录..."
    local phase_dir
    phase_dir=$(create_results_dir "$phase_id")
    echo "结果目录: $phase_dir"

    # 切换到项目根目录
    cd "$PROJECT_ROOT"

    # 收集阶段信息
    echo ""
    echo "收集阶段信息..."
    collect_phase_info "$phase_id" "$phase_config" "$phase_dir"

    # 解析测试组
    echo ""
    echo "解析测试组配置..."
    parse_test_groups "$phase_config" "$phase_dir"

    # 运行各测试组的测试
    echo ""
    echo "运行测试..."

    local test_groups=$(echo "$phase_config" | jq -r '.criticalTestGroups[]')
    for group in $test_groups; do
        echo ""
        echo "测试组: $group"

        # CLI测试
        local cli_test_file="$phase_dir/${group}-cli-tests.txt"
        local cli_results_file="$phase_dir/${group}-cli-results.json"
        run_cli_tests "$cli_test_file" "$cli_results_file" "$group"

        # 单元测试
        local unit_test_file="$phase_dir/${group}-unit-tests.txt"
        local unit_results_file="$phase_dir/${group}-unit-results.json"
        run_unit_tests "$unit_test_file" "$unit_results_file" "$group"

        # 集成测试
        local integration_test_file="$phase_dir/${group}-integration-tests.txt"
        local integration_results_file="$phase_dir/${group}-integration-results.json"
        run_integration_tests "$integration_test_file" "$integration_results_file" "$group"
    done

    # 特殊检查
    echo ""
    echo "运行特殊检查..."
    check_desktop_imports "$phase_id" "$phase_dir"
    check_adapter_imports "$phase_id" "$phase_dir"

    # 技能系统完整性检查
    if echo "$phase_config" | jq -r '.criticalTestGroups[]' | grep -q "skillsSystem"; then
        verify_skills_system "$phase_dir"
    fi

    # 生成摘要
    echo ""
    echo "生成阶段摘要..."
    generate_phase_summary "$phase_id" "$phase_config" "$phase_dir"

    echo ""
    echo "=== 阶段验证完成 ==="
    echo "所有验证结果已保存到: $phase_dir"
    echo "请查看摘要文件: $phase_dir/summary.md"

    # 创建最新阶段链接
    ln -sfn "$(basename "$phase_dir")" "$RESULTS_DIR/latest-$phase_id"
    echo "创建最新阶段链接: $RESULTS_DIR/latest-$phase_id"
}

# 执行主函数
main "$@"