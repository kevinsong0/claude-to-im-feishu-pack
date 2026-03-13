# Skill: Claude-to-IM 故障诊断与修复

## 描述
诊断和修复 Claude-to-IM 桥接服务的常见问题，包括 WebSocket 连接错误和 Claude Code SDK 配置问题。

## 触发条件
- 飞书/其他平台无法连接
- WebSocket 400 错误
- Claude Code 执行错误
- 消息无回复

## 诊断流程

### Step 1: 检查服务状态
```bash
cat ~/.claude-to-im/runtime/status.json
tail -30 ~/.claude-to-im/logs/bridge.log
```

### Step 2: 识别问题类型

**问题 A: WebSocket 400 错误**
- 症状：日志出现 `[ws] Request failed with status code 400`
- 原因：HTTP_PROXY 环境变量干扰
- 修复：使用 launcher-clean.mjs 启动

**问题 B: Claude Code 二进制找不到**
- 症状：`SDK query error: Claude Code native binary not found`
- 原因：配置指向 npm wrapper 而非原生二进制
- 修复：更新 CTI_CLAUDE_CODE_EXECUTABLE 指向 _bundled/claude.exe

**问题 C: 进程崩溃/无响应**
- 症状：status.json 显示 running 但实际无进程
- 原因： stale PID 文件或进程异常退出
- 修复：清理并重启

## 修复方案

### 修复 WebSocket 400 错误

1. **验证 launcher-clean.mjs 存在：**
   ```bash
   ls ~/.claude/skills/Claude-to-IM-skill/launcher-clean.mjs
   ```

2. **验证 supervisor-windows.ps1 使用 launcher：**
   - 确认 `$LauncherMjs` 变量存在
   - 确认 `Start-Fallback` 使用 `$LauncherMjs`

3. **重启服务：**
   ```bash
   taskkill //F //PID {old_pid}
   rm -f ~/.claude-to-im/runtime/*
   cd ~/.claude/skills/Claude-to-IM-skill
   node launcher-clean.mjs > ~/.claude-to-im/logs/bridge.log 2>&1 &
   ```

### 修复 Claude Code 路径

1. **查找原生二进制：**
   ```bash
   find "$HOME" -name "claude.exe" -type f 2>/dev/null | grep _bundled
   ```

2. **更新配置：**
   ```bash
   # 编辑 ~/.claude-to-im/config.env
   CTI_CLAUDE_CODE_EXECUTABLE=C:\path\to\_bundled\claude.exe
   ```

3. **重启服务**

## 验证清单

- [ ] status.json 显示 running: true
- [ ] 日志显示 `[ws] ws client ready`
- [ ] 无 400 错误
- [ ] 日志显示 `Using Claude CLI: xxx\_bundled\claude.exe`
- [ ] 消息发送后能收到回复

## 相关文档
- `troubleshooting-guide.md` - 详细故障排除指南
- `setup-guides.md` - 平台配置指南
- `SKILL.md` - 主 skill 文档
