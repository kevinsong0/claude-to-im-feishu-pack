# Claude Code + 飞书手机端 一键连接方案

将Claude Code连接到手机端飞书，随时随地使用AI编程助手。

## 快速开始

### Windows 一键安装

```powershell
# 下载并运行安装脚本
irm https://raw.githubusercontent.com/kevinsong0/claude-to-im-feishu-pack/main/install.ps1 | iex
```

### 手动安装

```bash
# 1. 克隆仓库
git clone https://github.com/kevinsong0/claude-to-im-feishu-pack.git
cd claude-to-im-feishu-pack

# 2. 安装Claude Code CLI
npm install -g @anthropic-ai/claude-code

# 3. 安装并构建skill
cd claude-to-im
npm install
npm run build

# 4. 配置
cp ../config.env.template ~/.claude-to-im/config.env
# 编辑 ~/.claude-to-im/config.env 填入飞书凭据

# 5. 启动
node launcher-clean.mjs
```

## 前置要求

- Node.js >= 20
- 飞书开放平台账号
- Claude Code CLI（或Anthropic API Key）

## 飞书配置步骤

1. 前往 [飞书开放平台](https://open.feishu.cn/app)
2. 创建自建应用 → 获取 App ID 和 App Secret
3. 权限管理 → 批量添加权限（见 `permissions.json`）
4. 添加应用能力 → 启用机器人
5. 事件与回调 → 长连接 → 添加 `im.message.receive_v1` 事件
6. 版本管理与发布 → 创建版本 → 提交审核

## 配置文件说明

编辑 `~/.claude-to-im/config.env`：

```bash
# 运行时
CTI_RUNTIME=claude
CTI_ENABLED_CHANNELS=feishu
CTI_DEFAULT_WORKDIR=C:\Users\YourName\Projects

# 飞书凭据
CTI_FEISHU_APP_ID=your_app_id
CTI_FEISHU_APP_SECRET=your_app_secret

# Claude Code路径（可选，自动检测）
CTI_CLAUDE_CODE_EXECUTABLE=
```

## 启动方式

```bash
# 推荐：使用预加载启动器（解决代理问题）
node launcher-clean.mjs

# 或使用Claude Code skill命令
/claude-to-im start
```

## 故障排查

运行诊断：

```bash
/claude-to-im doctor
```

常见问题：
- WebSocket 400错误：使用 `launcher-clean.mjs` 启动
- SDK找不到二进制：检查 `CTI_CLAUDE_CODE_EXECUTABLE` 配置
- 消息无响应：检查飞书应用是否已发布审核通过

## 文件结构

```
claude-to-im-feishu-pack/
├── install.ps1              # Windows一键安装脚本
├── install.sh               # Linux/macOS安装脚本
├── config.env.template      # 配置模板
├── permissions.json         # 飞书权限配置
├── claude-to-im/            # 修复版skill
│   ├── launcher-clean.mjs   # 预加载启动器
│   ├── SKILL_DIAGNOSE.md    # 诊断文档
│   └── ...
└── README.md
```

## 相关资源

- [Claude Code 官方文档](https://docs.anthropic.com/en/docs/claude-code)
- [飞书开放平台](https://open.feishu.cn)
- [skills-vetter](https://github.com/kevinsong0/skills-vetter) - Skill安全审核工具

## License

MIT