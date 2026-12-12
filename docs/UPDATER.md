# 更新通道（desktop#188）

`SECURITY.md` 的支持口径是「latest ✅ / 旧版本 ❌ 请升级」。没有更新通道时，
安全修复到不了已安装的客户端——本目录描述自动更新通道的接线与密钥保管。

## 组成

| 件 | 落点 | 作用 |
|---|---|---|
| `tauri-plugin-updater` | `src-tauri/Cargo.toml` + `lib.rs` | 应用内检查 / 下载 / 安装更新 |
| 公钥 | `src-tauri/tauri.conf.json` → `plugins.updater.pubkey` | **编译期固定**，校验更新包签名 |
| 私钥 | 离线保管 + GitHub secret `TAURI_SIGNING_PRIVATE_KEY` | 签 `*.sig`，不出现在仓库 |
| `latest.json` | Release 产物（`createUpdaterArtifacts: true`） | 元数据：版本、下载地址、签名 |
| 检查入口 | 设置页「检查更新」+ 启动静默查 | 只检查；下载/安装须用户显式确认 |

端点：`https://github.com/pigeonbox/desktop/releases/latest/download/latest.json`

## 一次性设置（发版前做完）

```bash
# 1. 在可信机器上生成密钥对（私钥写到仓库外）
./scripts/gen-updater-key.sh
#    → ~/.config/pigeonbox/updater.key       （私钥，chmod 600）
#    → ~/.config/pigeonbox/updater.key.pub   （公钥）
#    → 自动写入 src-tauri/tauri.conf.json

# 2. 私钥进 GitHub secrets（公钥本来就可公开）
gh secret set TAURI_SIGNING_PRIVATE_KEY -R pigeonbox/desktop < ~/.config/pigeonbox/updater.key
# 若设了口令：
gh secret set TAURI_SIGNING_PRIVATE_KEY_PASSWORD -R pigeonbox/desktop

# 3. 提交公钥（唯一进 git 的件）
git add src-tauri/tauri.conf.json
git commit -m "build(updater): 固定更新器公钥（desktop#188）"
```

之后每个 `desktop-v*` 发版，`release.yml` 会自动：

1. 用 secrets 里的私钥给更新产物签 `*.sig`；
2. 发布 `latest.json`（含各平台下载地址与签名）。

## fail-closed 口径

- **公钥未配置**（`tauri.conf.json` 仍是占位符 `UPDATER_PUBKEY_NOT_CONFIGURED`）：
  - 构建可过（插件在运行期构造失败）；
  - 应用内「检查更新」如实报「更新器不可用」，**不假装没更新**；
  - Release **不出** `latest.json` / `.sig`（安装包照发，旁加载路径不受影响）。
- **签名不匹配**（公钥私钥不是一对、或包被篡改）：更新器拒绝安装，保留旧版本。
- **无 latest.json**：检查更新报错/无更新，用户走 GitHub Releases 手动下载。

## 验收对照（issue #188）

- [ ] Release 产物含 `latest.json` 与 `.sig` —— 依赖私钥 secret 就位后的首次发版
- [ ] 旧版本客户端能在应用内收到更新提示并完成升级 —— 依赖上一条 + 上一版本已带更新器
- [x] 应用内可见版本号 —— PR #194（设置页 + 托盘）

## 轮换公钥

私钥泄露或轮换时：

1. 离线重新生成（先备份旧钥以便吊销叙事）；
2. 更新 `tauri.conf.json` 公钥并提交；
3. `gh secret set` 用新私钥覆盖；
4. **新公钥编译出的客户端**才能验证新签名——旧客户端仍信旧公钥，
   轮换后它们收不到更新（除非旧公钥签名还能发一版「引导更新」）。
   因此轮换要在安全窗口内完成，并在 `SECURITY.md` 公告。
