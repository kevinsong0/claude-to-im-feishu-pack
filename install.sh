#!/bin/bash
# Linux/macOS 安装脚本

set -e

echo "========================================"
echo "Claude Code + 飞书 一键连接方案"
echo "========================================"
echo ""

# 检查 Node.js
echo "[1/5] 检查 Node.js..."
if ! command -v node &> /dev/null; then
    echo "错误: 未安装 Node.js，请先安装 Node.js 20+"
    exit 1
fi
echo "Node.js 版本: $(node --version)"

# 检查 Claude Code CLI
echo "[2/5] 检查 Claude Code CLI..."
if ! command -v claude &> /dev/null; then
    echo "未找到 Claude Code CLI，正在安装..."
    npm install -g @anthropic-ai/claude-code
fi
echo "Claude Code CLI: $(which claude)"

# 创建目录
echo "[3/5] 创建目录结构..."
mkdir -p ~/.claude-to-im/{data/messages,logs,runtime}
mkdir -p ~/.claude/skills/claude-to-im

# 安装 skill
echo "[4/5] 安装 Claude-to-IM skill..."
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
if [ -d "$SCRIPT_DIR/claude-to-im" ]; then
    cp -r "$SCRIPT_DIR/claude-to-im/"* ~/.claude/skills/claude-to-im/
    cd ~/.claude/skills/claude-to-im
    npm install --silent
    npm run build --silent
fi

# 创建配置
echo "[5/5] 创建配置文件..."
if [ ! -f ~/.claude-to-im/config.env ]; then
    cp "$SCRIPT_DIR/config.env.template" ~/.claude-to-im/config.env
fi

echo ""
echo "========================================"
echo "安装完成!"
echo "========================================"
echo ""
echo "下一步:"
echo "1. 编辑 ~/.claude-to-im/config.env 填入飞书凭据"
echo "2. 在飞书开放平台配置机器人并发布"
echo "3. 运行: node ~/.claude/skills/claude-to-im/launcher-clean.mjs"
echo ""