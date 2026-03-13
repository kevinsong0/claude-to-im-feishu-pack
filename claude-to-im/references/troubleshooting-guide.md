# Claude-to-IM 故障排除与解决方案记录

本文档记录 Claude-to-IM 桥接服务常见问题的诊断和解决方案，方便快速复用。

---

## 问题1：飞书 WebSocket 400 连接错误

### 症状
- 桥接服务启动成功
- 日志中每隔 ~30 秒出现：`[ws] Request failed with status code 400`
- 飞书无法收到/发送消息

### 根因分析
HTTP_PROXY/HTTPS_PROXY 环境变量导致 Feishu SDK 的 axios 实例使用代理连接 WebSocket 配置端点，返回 400 错误。

**关键发现：**
- bundled 的 `daemon.mjs` 在模块初始化时就捕获了代理设置
- `main.ts` 中的代理清除代码在 bundled 文件加载后才执行，为时已晚
- SDK 内部的 axios 实例在 import 时就已配置完成

### 解决方案

**创建预加载启动器** (`launcher-clean.mjs`)：

```javascript
// Pre-load script to clear proxy env vars before any other imports
// This must be run BEFORE the main daemon imports to ensure proxy is cleared

// Clear proxy env vars to fix Feishu WebSocket connection issues
delete process.env.HTTP_PROXY;
delete process.env.HTTPS_PROXY;
delete process.env.http_proxy;
delete process.env.https_proxy;
process.env.NO_PROXY = 'localhost,127.0.0.1,open.feishu.cn,open.larksuite.com,msg-frontier.feishu.cn';

// Also set axios-specific flag
process.env.axios_proxy_off = 'true';

console.log('[preload] Proxy env vars cleared');

// Now import and run the daemon
import('./dist/daemon.mjs').catch(err => {
  console.error('[preload] Failed to start daemon:', err);
  process.exit(1);
});
```

**修改启动脚本** (`scripts/supervisor-windows.ps1`)：
- 添加 `$LauncherMjs` 变量指向 `launcher-clean.mjs`
- 修改 `Start-Fallback` 函数使用 `$LauncherMjs` 而不是 `$DaemonMjs`

### 验证方法
```bash
# 查看日志确认 WebSocket 连接成功
tail -20 ~/.claude-to-im/logs/bridge.log

# 预期输出：
# [preload] Proxy env vars cleared
# [info]: [ '[ws]', 'ws client ready' ]
```

---

## 问题2：Claude Code SDK 找不到原生二进制文件

### 症状
- 飞书消息能接收但无回复
- 日志出现：`SDK query error: ReferenceError: Claude Code native binary not found`

### 根因分析
Claude Agent SDK 需要调用**原生编译**的 `claude.exe`，而不是 npm 安装的 wrapper 脚本。

**区别：**
- ❌ `C:/Users/xxx/AppData/Roaming/npm/claude.exe` - npm wrapper (Node.js 脚本)
- ✅ `.../claude_agent_sdk/_bundled/claude.exe` - 原生二进制文件

### 解决方案

**更新配置文件** (`~/.claude-to-im/config.env`)：

```bash
# 使用 SDK bundled 的原生二进制文件
CTI_CLAUDE_CODE_EXECUTABLE=C:\Users\sksua\LoongFlow-main\.venv\Lib\site-packages\claude_agent_sdk\_bundled\claude.exe
```

**查找 bundled 二进制文件：**
```bash
# 搜索路径
find "$HOME" -name "claude.exe" -type f 2>/dev/null | grep _bundled

# 常见位置
# Python venv: {venv}/Lib/site-packages/claude_agent_sdk/_bundled/claude.exe
# 全局安装: {python}/Lib/site-packages/claude_agent_sdk/_bundled/claude.exe
```

### 验证方法
```bash
# 确认文件存在且可执行
ls -la /path/to/claude_agent_sdk/_bundled/claude.exe

# 查看日志确认使用正确路径
tail -20 ~/.claude-to-im/logs/bridge.log | grep "Using Claude CLI"
```

---

## 快速诊断命令

```bash
# 1. 检查桥接状态
cat ~/.claude-to-im/runtime/status.json

# 2. 查看最近日志
tail -50 ~/.claude-to-im/logs/bridge.log

# 3. 检查 WebSocket 连接状态
grep -E "(ws client|Request failed)" ~/.claude-to-im/logs/bridge.log

# 4. 检查 Claude Code 路径配置
grep CTI_CLAUDE_CODE_EXECUTABLE ~/.claude-to-im/config.env

# 5. 确认进程运行
tasklist //FI "PID eq {PID}"
```

---

## 完整重启流程

```bash
# 1. 停止旧进程
taskkill //F //PID {old_pid}

# 2. 清理状态文件
rm -f ~/.claude-to-im/runtime/*.pid
rm -f ~/.claude-to-im/runtime/*.json
rm -f ~/.claude-to-im/logs/bridge.log

# 3. 使用 launcher-clean 启动
cd ~/.claude/skills/Claude-to-IM-skill
node launcher-clean.mjs > ~/.claude-to-im/logs/bridge.log 2>&1 &

# 4. 验证启动
tail -30 ~/.claude-to-im/logs/bridge.log
```

---

## 相关文件位置

| 文件 | 路径 |
|------|------|
| 配置 | `~/.claude-to-im/config.env` |
| 日志 | `~/.claude-to-im/logs/bridge.log` |
| 状态 | `~/.claude-to-im/runtime/status.json` |
| 启动器 | `~/.claude/skills/Claude-to-IM-skill/launcher-clean.mjs` |
| 主程序 | `~/.claude/skills/Claude-to-IM-skill/dist/daemon.mjs` |
| Windows 启动脚本 | `~/.claude/skills/Claude-to-IM-skill/scripts/supervisor-windows.ps1` |

---

## 记录时间
- 创建日期：2026-03-11
- 适用版本：claude-to-im-skill 最新版
