# Windows 一键安装脚本
# 以管理员身份运行 PowerShell 执行此脚本

param(
    [string]$FeishuAppId = "",
    [string]$FeishuAppSecret = "",
    [string]$WorkDir = "$env:USERPROFILE\Projects"
)

$ErrorActionPreference = "Stop"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Claude Code + 飞书 一键连接方案" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 检查 Node.js
Write-Host "[1/5] 检查 Node.js..." -ForegroundColor Yellow
$nodeVersion = node --version 2>$null
if (-not $nodeVersion) {
    Write-Host "错误: 未安装 Node.js，请先安装 Node.js 20+" -ForegroundColor Red
    Write-Host "下载地址: https://nodejs.org/" -ForegroundColor Yellow
    exit 1
}
Write-Host "Node.js 版本: $nodeVersion" -ForegroundColor Green

# 检查 Claude Code CLI
Write-Host "[2/5] 检查 Claude Code CLI..." -ForegroundColor Yellow
$claudeCmd = Get-Command claude -ErrorAction SilentlyContinue
if (-not $claudeCmd) {
    Write-Host "未找到 Claude Code CLI，正在安装..." -ForegroundColor Yellow
    npm install -g @anthropic-ai/claude-code
    Write-Host "Claude Code CLI 安装完成" -ForegroundColor Green
} else {
    Write-Host "Claude Code CLI 已安装: $($claudeCmd.Source)" -ForegroundColor Green
}

# 创建目录结构
Write-Host "[3/5] 创建目录结构..." -ForegroundColor Yellow
$claudeToImDir = "$env:USERPROFILE\.claude-to-im"
$skillsDir = "$env:USERPROFILE\.claude\skills\claude-to-im"

New-Item -ItemType Directory -Force -Path "$claudeToImDir\data\messages" | Out-Null
New-Item -ItemType Directory -Force -Path "$claudeToImDir\logs" | Out-Null
New-Item -ItemType Directory -Force -Path "$claudeToImDir\runtime" | Out-Null
New-Item -ItemType Directory -Force -Path "$skillsDir" | Out-Null
Write-Host "目录创建完成" -ForegroundColor Green

# 复制 skill 文件
Write-Host "[4/5] 安装 Claude-to-IM skill..." -ForegroundColor Yellow
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
if (Test-Path "$scriptDir\claude-to-im") {
    Copy-Item -Recurse -Force "$scriptDir\claude-to-im\*" "$skillsDir\"
    Push-Location "$skillsDir"
    npm install --silent
    npm run build --silent
    Pop-Location
    Write-Host "Skill 安装完成" -ForegroundColor Green
} else {
    Write-Host "警告: 未找到 skill 文件，请手动克隆仓库" -ForegroundColor Yellow
}

# 创建配置文件
Write-Host "[5/5] 创建配置文件..." -ForegroundColor Yellow
$configContent = @"
CTI_RUNTIME=claude
CTI_ENABLED_CHANNELS=feishu
CTI_DEFAULT_WORKDIR=$WorkDir
CTI_DEFAULT_MODE=code
CTI_FEISHU_APP_ID=$FeishuAppId
CTI_FEISHU_APP_SECRET=$FeishuAppSecret
"@
$configContent | Out-File -FilePath "$claudeToImDir\config.env" -Encoding utf8
Write-Host "配置文件创建完成" -ForegroundColor Green

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "安装完成!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "下一步:" -ForegroundColor Yellow
Write-Host "1. 编辑 $claudeToImDir\config.env 填入飞书凭据" -ForegroundColor White
Write-Host "2. 在飞书开放平台配置机器人并发布" -ForegroundColor White
Write-Host "3. 运行: node $skillsDir\launcher-clean.mjs" -ForegroundColor White
Write-Host ""