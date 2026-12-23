#!/usr/bin/env bash
# TestPilot 端侧数据工作台 · macOS 安装 / 升级脚本（一条命令）
#
# 公开版：
#   curl -fsSL https://github.com/wangjl726/testpilot-workbench-releases/releases/latest/download/install-mac.sh | bash
# 内测版（beta）：
#   curl -fsSL https://github.com/wangjl726/testpilot-workbench-releases/releases/latest/download/install-mac.sh | bash -s -- --beta
#
set -euo pipefail

REPO="wangjl726/testpilot-workbench-releases"
CHANNEL="stable"
for arg in "$@"; do
  case "$arg" in
    --beta|--channel=beta) CHANNEL="beta" ;;
  esac
done

if [ "$CHANNEL" = "beta" ]; then
  BASE="https://github.com/${REPO}/releases/download/beta"
else
  BASE="https://github.com/${REPO}/releases/latest/download"
fi

APP_NAME="TestPilot工作台"
ASSET="testpilot-workbench-mac.zip"
DEST_DIR="$HOME/Applications"
APP_DIR="$DEST_DIR/${APP_NAME}.app"

echo "→ 下载 ${ASSET}（${CHANNEL}）…"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
curl -fL --retry 2 -o "$TMP/$ASSET" "$BASE/$ASSET"

echo "→ 安装到 $APP_DIR …"
mkdir -p "$TMP/unpack" "$DEST_DIR"
ditto -xk "$TMP/$ASSET" "$TMP/unpack"
rm -rf "$APP_DIR"
mv "$TMP/unpack/${APP_NAME}.app" "$APP_DIR"
xattr -dr com.apple.quarantine "$APP_DIR" 2>/dev/null || true

# 建 CLI 命令 testpilot-workbench（优先 /opt/homebrew/bin，其次 ~/.local/bin）
CLI_DIR=""
for d in /opt/homebrew/bin /usr/local/bin; do
  if [ -d "$d" ] && [ -w "$d" ]; then CLI_DIR="$d"; break; fi
done
if [ -z "$CLI_DIR" ]; then
  CLI_DIR="$HOME/.local/bin"
  mkdir -p "$CLI_DIR"
  if [ -f "$HOME/.zshrc" ] && ! grep -qs "$CLI_DIR" "$HOME/.zshrc"; then
    printf '\nexport PATH="%s:$PATH"\n' "$CLI_DIR" >> "$HOME/.zshrc"
  fi
  case ":$PATH:" in
    *":$CLI_DIR:"*) ;;
    *) echo "提示：重新打开终端后 testpilot-workbench 命令生效（已把 $CLI_DIR 写入 ~/.zshrc）" ;;
  esac
fi
ln -sf "$APP_DIR/Contents/MacOS/${APP_NAME}" "$CLI_DIR/testpilot-workbench"

echo "✅ 已安装 ${APP_NAME} → $APP_DIR"
echo "   用法：testpilot-workbench ｜ doctor ｜ version ｜ update"
