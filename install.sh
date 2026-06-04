#!/usr/bin/env bash
# =============================================================================
# 金融技能一键安装脚本 — Finance Skills One-Click Installer
# =============================================================================
# 适用于: Claude Code / Codex / WorkBuddy / Cursor 等 AI 编程助手
# 使用方法: bash install.sh [--target <目录>]
# =============================================================================

set -euo pipefail

# ── 颜色定义 ───────────────────────────────────────────────────────────────
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; CYAN='\033[0;36m'; NC='\033[0m'
BOLD='\033[1m'

# ── Banner ──────────────────────────────────────────────────────────────────
echo ""
echo -e "${CYAN}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║${NC}     ${BOLD}📊 金融技能一键安装 — Finance Skills Installer${NC}        ${CYAN}║${NC}"
echo -e "${CYAN}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

# ── 参数解析 ───────────────────────────────────────────────────────────────
TARGET_DIR=""

# 检测 AI 工具类型
detect_ai_tool() {
    if [ -d "$HOME/.claude" ]; then
        echo "$HOME/.claude/skills"
    elif [ -d "$HOME/.codex" ]; then
        echo "$HOME/.codex/skills"
    elif [ -d "$HOME/.workbuddy" ]; then
        echo "$HOME/.workbuddy/skills"
    elif [ -d "$HOME/.cursor" ]; then
        echo "$HOME/.cursor/skills"
    else
        echo "$HOME/.claude/skills"
    fi
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --target|-t)
            TARGET_DIR="$2"; shift 2 ;;
        --claude)
            TARGET_DIR="$HOME/.claude/skills"; shift ;;
        --codex)
            TARGET_DIR="$HOME/.codex/skills"; shift ;;
        --workbuddy|-wb)
            TARGET_DIR="$HOME/.workbuddy/skills"; shift ;;
        --cursor)
            TARGET_DIR="$HOME/.cursor/skills"; shift ;;
        --help|-h)
            echo "用法: bash install.sh [选项]"
            echo ""
            echo "选项:"
            echo "  --target, -t <目录>    指定安装目标目录"
            echo "  --claude               安装到 Claude Code"
            echo "  --codex                安装到 Codex"
            echo "  --workbuddy, -wb       安装到 WorkBuddy"
            echo "  --cursor               安装到 Cursor"
            echo "  --help, -h             显示此帮助"
            echo ""
            echo "不指定选项时，自动检测已安装的 AI 工具"
            exit 0
            ;;
        *)
            echo -e "${RED}未知参数: $1${NC}"
            echo "使用 --help 查看帮助"
            exit 1
            ;;
    esac
done

if [ -z "$TARGET_DIR" ]; then
    TARGET_DIR=$(detect_ai_tool)
    echo -e "${BLUE}🔍 自动检测目标: ${BOLD}${TARGET_DIR}${NC}"
else
    echo -e "${BLUE}📁 目标目录: ${BOLD}${TARGET_DIR}${NC}"
fi

# ── 获取脚本所在目录（skills 源目录）─────────────────────────────────────────
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SKILLS_SRC="$SCRIPT_DIR/skills"

if [ ! -d "$SKILLS_SRC" ]; then
    echo -e "${RED}❌ 未找到 skills 源目录: $SKILLS_SRC${NC}"
    echo "请确保 install.sh 与 skills/ 目录在同一文件夹下"
    exit 1
fi

# ── 技能清单 ────────────────────────────────────────────────────────────────
SKILLS=(
    "neodata-financial-search"
    "westock-data"
    "a-stock-data"
    "stock-analyzer"
    "stock-analysis"
    "yingmi-skill"
    "earnings-tracker"
)

# ── 技能描述 ────────────────────────────────────────────────────────────────
declare -A SKILL_DESC
SKILL_DESC["neodata-financial-search"]="自然语言金融数据搜索（股票/基金/宏观/外汇/商品）"
SKILL_DESC["westock-data"]="A股/港股/美股结构化数据（K线/财报/资金流/板块）"
SKILL_DESC["a-stock-data"]="A股全栈数据工具包（7层28端点，直连API）"
SKILL_DESC["stock-analyzer"]="全球股票综合分析（三维评分+买卖建议）"
SKILL_DESC["stock-analysis"]="美股/加密货币8维分析（Yahoo Finance）"
SKILL_DESC["yingmi-skill"]="基金查询、组合诊断与财富规划"
SKILL_DESC["earnings-tracker"]="A股/美股财报日历追踪"

# ── Step 1: 安装技能文件 ──────────────────────────────────────────────────
echo ""
echo -e "${YELLOW}━━━ Step 1/3: 安装技能文件 ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

INSTALLED=0
FAILED=0

for skill in "${SKILLS[@]}"; do
    src="$SKILLS_SRC/$skill"
    dst="$TARGET_DIR/$skill"

    if [ ! -d "$src" ]; then
        echo -e "  ${RED}✗${NC} $skill — 源文件缺失，跳过"
        FAILED=$((FAILED + 1))
        continue
    fi

    # 创建目标目录
    mkdir -p "$dst"

    # 使用 rsync 复制（如不可用则用 cp）
    if command -v rsync &>/dev/null; then
        rsync -a --delete "$src/" "$dst/" 2>/dev/null
    else
        cp -r "$src/"* "$dst/" 2>/dev/null || true
    fi

    echo -e "  ${GREEN}✓${NC} $skill — ${SKILL_DESC[$skill]}"
    INSTALLED=$((INSTALLED + 1))
done

echo ""
echo -e "  ${GREEN}已安装: ${INSTALLED}/7${NC}"
if [ $FAILED -gt 0 ]; then
    echo -e "  ${YELLOW}跳过: ${FAILED}/7${NC}"
fi

# ── Step 2: 安装 Python 依赖 ──────────────────────────────────────────────
echo ""
echo -e "${YELLOW}━━━ Step 2/3: 安装 Python 依赖 ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

PYTHON_DEPS=(
    "mootdx"        # a-stock-data: K线+盘口+财务 (TCP)
    "requests"      # a-stock-data: 所有HTTP API
    "pandas"        # a-stock-data: 数据处理
    "stockstats"    # a-stock-data: 技术指标 (RSI/MACD/BOLL)
)

# 检测 Python
PYTHON=""
for py in python3 python; do
    if command -v $py &>/dev/null; then
        PYTHON=$py
        break
    fi
done

if [ -z "$PYTHON" ]; then
    echo -e "  ${RED}⚠ 未检测到 Python，跳过 Python 依赖安装${NC}"
    echo "  a-stock-data 需要 Python 运行，请手动安装:"
    echo "  pip install mootdx requests pandas stockstats"
else
    echo -e "  ${BLUE}使用: $(which $PYTHON) ($($PYTHON --version 2>&1))${NC}"
    echo ""

    # 检查单个包是否已安装
    install_py_pkg() {
        local pkg=$1
        if $PYTHON -c "import ${pkg//-/_}" 2>/dev/null; then
            echo -e "  ${GREEN}✓${NC} $pkg (已安装)"
        else
            echo -ne "  ${YELLOW}⏳ 安装 $pkg...${NC}"
            if pip install "$pkg" -q 2>/dev/null; then
                echo -e "\r  ${GREEN}✓${NC} $pkg"
            else
                echo -e "\r  ${RED}✗${NC} $pkg — 安装失败，请手动安装"
            fi
        fi
    }

    for dep in "${PYTHON_DEPS[@]}"; do
        install_py_pkg "$dep"
    done
fi

# stock-analysis 需要 uv
if command -v uv &>/dev/null; then
    echo -e "  ${GREEN}✓${NC} uv (已安装 — stock-analysis 需要)"
else
    echo -e "  ${YELLOW}⚠ uv 未安装${NC}"
    echo "  stock-analysis 依赖 uv 运行脚本，安装方法: brew install uv 或 pip install uv"
fi

# ── Step 3: 安装 Node.js 依赖 ─────────────────────────────────────────────
echo ""
echo -e "${YELLOW}━━━ Step 3/3: 安装 Node.js 依赖 ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

NODE=""
for n in node node22; do
    if command -v $n &>/dev/null; then
        NODE=$n
        break
    fi
done

if [ -z "$NODE" ]; then
    echo -e "  ${RED}⚠ 未检测到 Node.js，跳过 Node 依赖安装${NC}"
    echo "  westock-data 需要 Node.js >= v18 运行"
    echo "  安装方法: brew install node 或从 https://nodejs.org 下载"
else
    NODE_VERSION=$($NODE -v 2>&1 | sed 's/v//')
    echo -e "  ${BLUE}Node.js: v${NODE_VERSION}${NC}"

    # 检查 westock-data 的依赖
    WESTOCK_PKG="$TARGET_DIR/westock-data/package.json"
    if [ -f "$WESTOCK_PKG" ]; then
        echo -ne "  ${YELLOW}⏳ 安装 westock-data 依赖...${NC}"
        (cd "$TARGET_DIR/westock-data" && npm install --production --silent 2>/dev/null) && \
            echo -e "\r  ${GREEN}✓${NC} westock-data 依赖" || \
            echo -e "\r  ${YELLOW}⊘${NC} westock-data 依赖（可选，脚本为单文件打包）"
    fi
fi

# ── 安装完成总结 ──────────────────────────────────────────────────────────
echo ""
echo -e "${CYAN}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║${NC}                   ${GREEN}${BOLD}✅ 安装完成！${NC}                          ${CYAN}║${NC}"
echo -e "${CYAN}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${BOLD}📦 已安装 7 个金融技能到:${NC}"
echo -e "   ${BLUE}${TARGET_DIR}${NC}"
echo ""
echo -e "${BOLD}📋 技能速查:${NC}"
echo ""
echo "  ┌─────────────────────────────┬────────────────────────────────────┐"
echo "  │ 技能                        │ 一句话说明                         │"
echo "  ├─────────────────────────────┼────────────────────────────────────┤"
echo "  │ neodata-financial-search    │ 自然语言搜股票/基金/宏观/外汇      │"
echo "  │ westock-data                │ A股/港股/美股 K线/财报/板块        │"
echo "  │ a-stock-data                │ A股7层数据工具包（直连API）        │"
echo "  │ stock-analyzer              │ 全球股票三维评分+买卖建议          │"
echo "  │ stock-analysis              │ 美股/加密货币 8维分析+扫描         │"
echo "  │ yingmi-skill                │ 基金诊断+组合分析+财富规划         │"
echo "  │ earnings-tracker            │ 财报日历自动追踪                   │"
echo "  └─────────────────────────────┴────────────────────────────────────┘"
echo ""
echo -e "${BOLD}🚀 试试这些命令:${NC}"
echo ""
echo "  ${GREEN}▸${NC} 查一下腾讯的估值"
echo "  ${GREEN}▸${NC} 分析 AAPL 股票"
echo "  ${GREEN}▸${NC} 新能源板块今天资金流向如何"
echo "  ${GREEN}▸${NC} 帮我诊断一下基金组合"
echo "  ${GREEN}▸${NC} 这周有哪些重要财报"
echo "  ${GREEN}▸${NC} 查 688017 的K线和龙虎榜"
echo ""
echo -e "${YELLOW}💡 提示: 重启 AI 助手后技能会自动加载${NC}"
echo ""
