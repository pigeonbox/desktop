# Security Policy / 安全策略

> 本仓是 [PigeonBox](https://github.com/pigeonbox) 生态的一员，完整安全策略与基线见
> [pigeonbox/pigeonbox SECURITY.md](https://github.com/pigeonbox/pigeonbox/blob/main/SECURITY.md)。

## 支持版本

| 版本 | 支持状态 |
|---|---|
| latest（main 分支 + 最新 release） | ✅ 支持 |
| 旧版本 | ❌ 请升级 |

## 安装包签名状态与校验

当前 macOS 与 Windows 安装包**未进行商业代码签名或 Apple 公证**（已知限制，见 desktop#187）。下载安装前请以 `pigeonbox/desktop` 对应 `desktop-v*` Release 中的 `release-complete.json` 校验安装包 SHA-256 摘要，具体放行与校验命令见 [README.md](./README.md)。

## 报告漏洞

**请不要在公开 Issue/PR/Discussion 中披露安全漏洞。**

1. 首选 GitHub [Private Vulnerability Reporting（desktop 仓）](https://github.com/pigeonbox/desktop/security/advisories/new)；若该入口不可用，改用 [hub 的披露入口](https://github.com/pigeonbox/pigeonbox/security/advisories/new) 或邮件联系仓库 Owners。
2. 请包含：影响范围、复现步骤/POC、涉及的模块仓与版本、可能的修复思路。
3. 我们承诺 72 小时内确认收到，7 天内给出评估与修复计划。

## 处理流程

确认 → 修复（私有分支）→ 发布补丁版本 → 公开 advisory（含致谢，除非你要求匿名）。
