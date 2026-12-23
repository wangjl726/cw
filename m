#!/usr/bin/env bash
# 客户端工作台（Client Workbench）· macOS 安装 / 升级脚本（一条命令）
#
# 公开版（GitHub Pages 短地址）：
#   curl -fsSL https://wangjl726.github.io/cw/m | bash
# 内测版（beta）：末尾加 `-s -- --beta`
#   curl -fsSL https://wangjl726.github.io/cw/m | bash -s -- --beta
# 等价长地址（Release 附件）：
#   curl -fsSL https://github.com/wangjl726/cw/releases/latest/download/install-mac.sh | bash
#
set -euo pipefail

REPO="wangjl726/cw"
PAGES="https://wangjl726.github.io/cw"
CHANNEL="stable"
for arg in "$@"; do
  case "$arg" in
    --beta|--channel=beta) CHANNEL="beta" ;;
  esac
done

if [ "$CHANNEL" = "beta" ]; then
  # 内测版：Pages 上的指针文件（发版脚本维护），内容是当前 beta 的 tag
  BETA_TAG="$(curl -fsSL --retry 2 "$PAGES/beta.txt" | tr -d '\r\n')"
  if [ -z "$BETA_TAG" ]; then
    echo "读取内测版号失败（$PAGES/beta.txt 为空），请稍后重试"
    exit 1
  fi
  BASE="https://github.com/${REPO}/releases/download/${BETA_TAG}"
else
  BASE="https://github.com/${REPO}/releases/latest/download"
fi

APP_NAME="客户端工作台"
ASSET="cw-mac.zip"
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

# 建 CLI 命令 cw（别名 cwb）（优先 /opt/homebrew/bin，其次 ~/.local/bin）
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
    *) echo "提示：重新打开终端后 cw 命令生效（已把 $CLI_DIR 写入 ~/.zshrc）" ;;
  esac
fi
ln -sf "$APP_DIR/Contents/MacOS/${APP_NAME}" "$CLI_DIR/cw"
ln -sf "$APP_DIR/Contents/MacOS/${APP_NAME}" "$CLI_DIR/cwb"

echo "✅ 已安装 ${APP_NAME} → $APP_DIR"
echo "   用法：cw ｜ doctor ｜ version ｜ update"
