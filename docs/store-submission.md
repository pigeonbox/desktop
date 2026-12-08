# 麒麟 / 统信应用商店上架材料包

> ⚠️ **2026-10-06 快照**，对应 desktop-v1.4.0 / 包内版本 1.3.2（desktop#192）。
> 当前列车已是 7.x，产物命名也已变化（如 `PigeonBox_7.7.1_amd64.deb`）——
> **使用前必须按下文结构对当前列车重新生成**：tag、文件名、版本号三处以
> `gh release view desktop-v<列车号> --repo pigeonbox/desktop` 的实际产物为准。

> 商店"提交审核"动作需登录开发者账号完成实名认证后人工执行；本文件把其余一切备齐。

## 0. 上架对象与边界

| 对象 | 系统 | 形态 | 状态 |
|---|---|---|---|
| PigeonBox 桌面客户端 | 统信 UOS **V25(2500)** / 麒麟桌面 **V11** / deepin 23+ | Tauri deb（amd64+arm64） | **本次上架**，deb 依赖 `libwebkit2gtk-4.1-0` |
| PigeonBeam 网页模式 | 统信 UOS V20 全系 / 麒麟 V10 SP1（老底座存量） | 纯静态 Go 二进制打 deb | 可选 follow-up：老底座商店兼容性最好，单独立项 |

老底座**不要**投 Tauri deb——目标系统没有 webkit2gtk-4.1，审核期或用户装机必挂。

## 1. 安装包产物

- Release：`pigeonbox/desktop` tag `desktop-v1.4.0`（同步回挂 `pigeonbox/pigeonbox` Release 同名 tag）
- 文件：`pigeonbox-desktop_1.3.2_amd64.deb`、`pigeonbox-desktop_1.3.2_arm64.deb`
- 包名（identifier）：`com.pigeonbox.desktop`；copyright：`Copyright 2026 PigeonBox`（已写入 deb 元数据）
- 运行时依赖：`libwebkit2gtk-4.1-0`、GTK3、`libsoup-3.0-0` 等（deb Depends 自动生成，apt 自动解决）

## 2. 共用材料

### 2.1 应用文案（两商店通用，可各自微调）

- **应用名称**：PigeonBox 文件快递柜
- **一句话简介**：匿名口令分享文本与文件——私有化部署的文件快递柜，桌面客户端
- **详细描述**：
  > PigeonBox 桌面客户端：托盘常驻，一键连接你的文件快递柜服务器，主窗口即服务器完整界面（分享/取件/管理后台全功能）。设备间点对点直传由独立应用 PigeonBeam（信鸽直传）承担，本客户端不再内置直传组件。连接明文 HTTP 内网服务器时应用会主动提示。
- **分类**：系统工具 → 文件传输（若商店要求单选：**系统工具**）
- **标签/关键词**：文件传输、P2P、匿名分享、私有化、文件快递柜
- **版本**：1.3.2
- **官网/主页**：https://github.com/pigeonbox/pigeonbox
- **开源许可**：Apache-2.0
- **隐私合规要点**（审核常问）：应用不内置任何统计/遥测；用户数据仅在自己部署的服务器与点对端之间流动；开发者不收集任何数据。

### 2.2 图标（已备齐，在 `src-tauri/icons/`）

| 用途 | 文件 | 规格 |
|---|---|---|
| 商店主图/大图标 | `icon.png` | 512×512 PNG ✓ |
| 常规图标 | `128x128@2x.png` | 256×256 ✓ |
| 小图标 | `128x128.png` / `32x32.png` | ✓ |
| Windows/macOS | `icon.ico` / `icon.icns` | ✓ |

### 2.3 截图（**待真机补**，人工步骤）

商店普遍要求 3–6 张，建议 ≥1280×800，PNG/JPG。建议在统信 V25 或麒麟 V11 真机/虚拟机截：

1. 设置页（服务器地址表单 + PigeonBeam 指引，亮色）
2. 连接成功后的服务器 Web UI（分享列表页）
3. 托盘图标与菜单展开态
4. 暗色主题下设置页（如商店支持分组可选）

## 3. 统信 UOS 应用商店（developer.uniontech.com）

1. 注册开发者账号（个人或企业）→ **实名认证**（个人身份证；企业需营业执照，企业主体过审更快更稳）
2. 创建应用：填 2.1 文案 + 包名 `com.pigeonbox.desktop`
3. 按**架构分别上传** deb（amd64 / arm64 各一个，商店按 CPU 型号分发）
4. 上传图标 512×512 + 截图 + 隐私说明
5. 提交审核。审核要点：依赖在目标版本源中可满足、桌面入口与图标正确、卸载无残留、无恶意行为
6. 注意区分 **V25 商店与 V20 商店**：本包只投 V25 一代；V20 老底座走 PigeonBeam 网页模式（见 §5）

## 4. 麒麟软件商店（麒麟开发者平台，入口见 store.kylinos.cn）

1. 入驻麒麟开发者平台 → 签署协议 → 实名/企业认证
2. 提交应用：deb（amd64+arm64）+ 2.1/2.2/2.3 材料，适配版本勾选**银河麒麟桌面 V11**
3. 审核要点同上；麒麟对国产化适配说明（支持的 CPU 架构清单：Intel/AMD/海光/兆芯 + 飞腾/鲲鹏）可在详情页注明

## 5. 可选 follow-up：老底座商店（PigeonBeam 网页模式）

p2pc-web（p2p 仓 `cmd/p2pcweb`）是纯静态二进制，glibc 2.28 可跑，是 V20/麒麟 V10 存量机器的最佳形态。如需上架老底座商店：打 deb（二进制 + `.desktop` 启动器 + 图标）→ 按 §3/§4 同流程投 V20 商店。工作量小（打包脚本半天），单独立项。

## 6. 上架前必做真机验证（一次投入，两商店共用证据）

```bash
# 在统信 V25 / 麒麟 V11 真机或虚拟机上：
ldd --version                                   # 期望 ≥ 2.36
apt policy libwebkit2gtk-4.1-0                  # 期望候选非 (无)
sudo apt install ./pigeonbox-desktop_1.3.2_amd64.deb
# 验证：应用菜单出现图标；启动→连接服务器→分享取件全流程；托盘常驻与菜单；
#       设置页「设备直传」面板明示改用 PigeonBeam；卸载 sudo apt remove pigeonbox-desktop 无残留
```

任一步失败先回来查，不要带病提审。V25/V11 若缺 webkit2gtk-4.1（与预判不符），暂停投商店，回到兼容矩阵重评。
