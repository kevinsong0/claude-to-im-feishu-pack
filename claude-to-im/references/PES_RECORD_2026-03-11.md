# PES 记录: Claude-to-IM 飞书连接问题修复

## 任务概述
修复 Claude-to-IM 桥接服务与飞书的连接问题，包括 WebSocket 400 错误和 Claude Code SDK 执行错误。

---

## Plan (规划)

### 问题识别
1. WebSocket 400 连接错误
2. Claude Code SDK 找不到原生二进制文件
3. 消息无回复

### 诊断策略
- 分析日志定位错误根源
- 检查环境变量配置
- 验证二进制文件路径

---

## Execute (执行)

### 迭代 1: 分析 WebSocket 400 错误

**观察:**
```
[ws] Request failed with status code 400
```

**假设:** 代理设置导致 SDK 无法正确连接 Feishu

**尝试:**
1. 在 main.ts 中清除代理环境变量 ❌ (失败)
2. 修改 SDK 的 axios 配置 ❌ (失败)
3. 设置 NO_PROXY ❌ (失败)

**原因:** bundled 的 daemon.mjs 在模块初始化时就捕获了代理设置，后期的清除无效

**解决方案:** 创建 launcher-clean.mjs 在模块加载前清除代理

### 迭代 2: 修复 Claude Code SDK 错误

**观察:**
```
SDK query error: Claude Code native binary not found at ...
```

**分析:**
- 配置指向: `C:/Users/xxx/AppData/Roaming/npm/claude.exe` (npm wrapper)
- SDK 需要: 原生编译的 `claude.exe`

**解决方案:**
- 找到 bundled 二进制: `.../claude_agent_sdk/_bundled/claude.exe`
- 更新 config.env 配置

### 迭代 3: 验证修复

**验证步骤:**
1. ✅ 清理旧进程和状态文件
2. ✅ 使用 launcher-clean.mjs 启动
3. ✅ 检查日志: `[ws] ws client ready`
4. ✅ 确认 Claude CLI 路径正确
5. ✅ 飞书消息测试成功

---

## Summary (总结)

### 核心问题
1. **代理污染**: Node.js 模块系统在 import 时捕获环境变量，后期修改无效
2. **路径混淆**: npm wrapper 和原生二进制文件的区别

### 关键洞察
- Node.js 的模块缓存机制使得环境变量需要在模块加载前设置
- SDK bundled 的二进制文件通常隐藏在 site-packages 中

### 可复用的解决方案

**方案 1: Pre-load Launcher 模式**
```javascript
// launcher-clean.mjs
// 1. 立即修改环境
// 2. 然后 import 主程序
```

**方案 2: 原生二进制定位**
```bash
find "$HOME" -name "claude.exe" | grep _bundled
# 优先使用 SDK bundled 版本
```

### 预防建议
1. 始终在独立文件中先修改环境，再 import 依赖
2. 使用绝对路径配置可执行文件
3. 区分 wrapper 脚本和原生二进制

### 相关文件
- `launcher-clean.mjs` - 代理清除启动器
- `references/troubleshooting-guide.md` - 详细指南
- `SKILL_DIAGNOSE.md` - 诊断流程

---

**记录日期:** 2026-03-11
**状态:** ✅ 已完成
**下次复查:** 如有类似代理/路径问题参考此记录
