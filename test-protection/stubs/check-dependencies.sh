#!/bin/bash
# 依赖检查脚本
# 用于分析项目中的模块依赖关系

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

echo "=== 项目依赖检查 ==="
echo "项目根目录: $PROJECT_ROOT"
echo "检查时间: $(date)"
echo ""

# 创建结果目录
RESULTS_DIR="$SCRIPT_DIR/../results/dependency-check"
mkdir -p "$RESULTS_DIR"

# 检查对特定模块的依赖
check_module_dependencies() {
    local module="$1"
    local output_file="$RESULTS_DIR/deps-$2.txt"

    echo "检查对 $module 的依赖..." | tee -a "$output_file"
    echo "时间: $(date)" >> "$output_file"
    echo "" >> "$output_file"

    # 搜索导入语句
    echo "## 导入 $module 的文件:" >> "$output_file"
    grep -r "import.*from.*$module" src/ 2>/dev/null | sed 's/^/- /' >> "$output_file" || echo "- 未找到导入" >> "$output_file"

    echo "" >> "$output_file"
    echo "## 引用 $module 的文件:" >> "$output_file"
    grep -r "$module" src/ --include="*.ts" --include="*.tsx" 2>/dev/null | grep -v "import.*from" | head -20 | sed 's/^/- /' >> "$output_file" || echo "- 未找到引用" >> "$output_file"

    echo "完成" | tee -a "$output_file"
    echo ""
}

# 检查关键模块
echo "开始检查关键模块依赖..."
check_module_dependencies "desktop" "desktop"
check_module_dependencies "adapters" "adapters"
check_module_dependencies "src/services/analytics" "analytics"
check_module_dependencies "src/assistant" "assistant"
check_module_dependencies "src/bridge" "bridge"
check_module_dependencies "src/coordinator" "coordinator"
check_module_dependencies "src/buddy" "buddy"
check_module_dependencies "src/server" "server"

# 检查外部包依赖
echo "检查外部包依赖..."
echo "## 外部包依赖分析" > "$RESULTS_DIR/external-deps.txt"
echo "时间: $(date)" >> "$RESULTS_DIR/external-deps.txt"
echo "" >> "$RESULTS_DIR/external-deps.txt"

# 收集所有导入语句中的外部包
echo "从导入语句中提取外部包..." >> "$RESULTS_DIR/external-deps.txt"
grep -r "import.*from" src/ --include="*.ts" --include="*.tsx" 2>/dev/null | \
  grep -v "import.*from.*src/" | \
  grep -v "import.*from.*\." | \
  sed 's/.*import.*from.*["'\'']\([^"'\'']*\)["'\''].*/\1/' | \
  sort | uniq | head -50 >> "$RESULTS_DIR/external-deps.txt"

echo "" >> "$RESULTS_DIR/external-deps.txt"
echo "## 实际 package.json 依赖" >> "$RESULTS_DIR/external-deps.txt"
if [ -f "$PROJECT_ROOT/package.json" ]; then
    echo "dependencies:" >> "$RESULTS_DIR/external-deps.txt"
    grep -A 100 "\"dependencies\":" "$PROJECT_ROOT/package.json" | grep -E '^\s*"' | head -30 >> "$RESULTS_DIR/external-deps.txt"

    echo "" >> "$RESULTS_DIR/external-deps.txt"
    echo "devDependencies:" >> "$RESULTS_DIR/external-deps.txt"
    grep -A 100 "\"devDependencies\":" "$PROJECT_ROOT/package.json" | grep -E '^\s*"' | head -30 >> "$RESULTS_DIR/external-deps.txt"
fi

# 依赖图分析
echo "生成简化依赖图..."
echo "## 模块依赖关系图" > "$RESULTS_DIR/dependency-graph.md"
echo "时间: $(date)" >> "$RESULTS_DIR/dependency-graph.md"
echo "" >> "$RESULTS_DIR/dependency-graph.md"
echo "```mermaid" >> "$RESULTS_DIR/dependency-graph.md"
echo "graph TD" >> "$RESULTS_DIR/dependency-graph.md"

# 添加关键依赖关系
echo "  subgraph 核心工具" >> "$RESULTS_DIR/dependency-graph.md"
echo "    A[BashTool] --> B[Tool系统]" >> "$RESULTS_DIR/dependency-graph.md"
echo "    C[FileReadTool] --> B" >> "$RESULTS_DIR/dependency-graph.md"
echo "    D[SkillTool] --> E[技能系统]" >> "$RESULTS_DIR/dependency-graph.md"
echo "    F[MCP工具] --> G[MCP服务]" >> "$RESULTS_DIR/dependency-graph.md"
echo "  end" >> "$RESULTS_DIR/dependency-graph.md"
echo "" >> "$RESULTS_DIR/dependency-graph.md"
echo "  subgraph 可选依赖" >> "$RESULTS_DIR/dependency-graph.md"
echo "    H[分析服务] -.-> B" >> "$RESULTS_DIR/dependency-graph.md"
echo "    I[Agent模块] -.-> B" >> "$RESULTS_DIR/dependency-graph.md"
echo "  end" >> "$RESULTS_DIR/dependency-graph.md"
echo "" >> "$RESULTS_DIR/dependency-graph.md"
echo "  subgraph 可移除组件" >> "$RESULTS_DIR/dependency-graph.md"
echo "    J[桌面组件] --> K[外部依赖]" >> "$RESULTS_DIR/dependency-graph.md"
echo "    L[适配器] --> K" >> "$RESULTS_DIR/dependency-graph.md"
echo "  end" >> "$RESULTS_DIR/dependency-graph.md"
echo "```" >> "$RESULTS_DIR/dependency-graph.md"

echo "" >> "$RESULTS_DIR/dependency-graph.md"
echo "**图例**: " >> "$RESULTS_DIR/dependency-graph.md"
echo "- 实线箭头: 强依赖 (必须保留)" >> "$RESULTS_DIR/dependency-graph.md"
echo "- 虚线箭头: 弱依赖 (可存根化)" >> "$RESULTS_DIR/dependency-graph.md"
echo "- 独立框: 可安全移除" >> "$RESULTS_DIR/dependency-graph.md"

echo ""
echo "=== 依赖检查完成 ==="
echo "所有结果已保存到: $RESULTS_DIR/"
echo ""
echo "**下一步建议**:"
echo "1. 根据依赖分析结果制定精简计划"
echo "2. 优先移除无依赖的组件 (桌面、适配器)"
echo "3. 为可选依赖准备存根实现"
echo "4. 保留核心依赖链"