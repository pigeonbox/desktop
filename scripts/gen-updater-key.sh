#!/usr/bin/env bash
# gen-updater-key.sh —— 生成 tauri-plugin-updater 的签名密钥对（desktop#188）
#
# 一次性脚本，**离线保管私钥**：
#   1. 在一台可信机器上跑本脚本（不要在 CI / 公共环境）；
#   2. 私钥写到仓库外（默认 ~/.config/pigeonbox/updater.key），**绝不进 git**；
#   3. 公钥自动写进 src-tauri/tauri.conf.json 的 plugins.updater.pubkey；
#   4. 把私钥（及可选口令）存进 GitHub secrets，供 release.yml 签名。
#
# 用法:
#   ./scripts/gen-updater-key.sh              # 生成到默认路径
#   KEY_OUT=~/safe/updater.key ./scripts/gen-updater-key.sh
#   KEY_PASSWORD=  ./scripts/gen-updater-key.sh   # 无口令（不推荐）
#
# 依赖: cargo install tauri-cli   (提供 `tauri signer` 子命令)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CONF="$ROOT/src-tauri/tauri.conf.json"
KEY_OUT="${KEY_OUT:-$HOME/.config/pigeonbox/updater.key}"
KEY_DIR="$(dirname "$KEY_OUT")"

if ! command -v cargo >/dev/null 2>&1; then
  echo "需要 cargo（安装 Rust 后再跑）: https://rustup.rs" >&2
  exit 1
fi
if ! cargo tauri signer --help >/dev/null 2>&1; then
  echo "需要 tauri-cli: cargo install tauri-cli" >&2
  exit 1
fi

if [ -f "$KEY_OUT" ] || [ -f "$KEY_OUT.pub" ]; then
  echo "密钥已存在，拒绝覆盖: $KEY_OUT" >&2
  echo "若确要重签，先手工备份再删旧密钥。" >&2
  exit 1
fi

mkdir -p "$KEY_DIR"
chmod 700 "$KEY_DIR"

# 口令：交互输入（或 KEY_PASSWORD 环境变量）。空口令 = 私钥不加密（不推荐）。
if [ -z "${KEY_PASSWORD+x}" ]; then
  read -r -s -p "私钥口令（空 = 不加密，不推荐）: " KEY_PASSWORD
  echo
fi

echo "生成密钥对 → $KEY_OUT"
if [ -n "$KEY_PASSWORD" ]; then
  cargo tauri signer generate -w "$KEY_OUT" --password "$KEY_PASSWORD"
else
  cargo tauri signer generate -w "$KEY_OUT" --password ""
fi
chmod 600 "$KEY_OUT"
chmod 644 "$KEY_OUT.pub"

PUBKEY="$(cat "$KEY_OUT.pub")"
if [ -z "$PUBKEY" ]; then
  echo "公钥为空，生成失败" >&2
  exit 1
fi

# 写进 tauri.conf.json（jq 保证 JSON 不被写坏）
if command -v jq >/dev/null 2>&1; then
  tmp="$(mktemp)"
  jq --arg pk "$PUBKEY" '.plugins.updater.pubkey = $pk' "$CONF" >"$tmp"
  mv "$tmp" "$CONF"
else
  # 无 jq 时退化为精确替换占位符/旧公钥
  python3 - "$CONF" "$PUBKEY" <<'PY'
import json, sys
path, pk = sys.argv[1], sys.argv[2]
with open(path) as f:
    cfg = json.load(f)
cfg.setdefault("plugins", {}).setdefault("updater", {})["pubkey"] = pk
with open(path, "w") as f:
    json.dump(cfg, f, indent=2, ensure_ascii=False)
    f.write("\n")
PY
fi

echo
echo "✅ 公钥已写入 src-tauri/tauri.conf.json"
echo
echo "下一步（一次性，之后每个版本发版自动签名）:"
echo "  1. 确认私钥在仓库外:  $KEY_OUT"
echo "  2. 存进 GitHub secrets:"
echo "       gh secret set TAURI_SIGNING_PRIVATE_KEY -R pigeonbox/desktop < $KEY_OUT"
if [ -n "$KEY_PASSWORD" ]; then
  echo "       gh secret set TAURI_SIGNING_PRIVATE_KEY_PASSWORD -R pigeonbox/desktop -b\"\$KEY_PASSWORD\""
fi
echo "  3. 提交 tauri.conf.json（只含公钥，可以公开）:"
echo "       git add src-tauri/tauri.conf.json && git commit -m 'build(updater): 固定更新器公钥（desktop#188）'"
echo "  4. 之后 desktop-v* 发版会自动产出 latest.json + .sig"
