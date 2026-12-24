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

PAGES="https://wangjl726.github.io/cw"
CHANNEL="stable"
for arg in "$@"; do
  case "$arg" in
    --beta|--channel=beta) CHANNEL="beta" ;;
  esac
done

APP_NAME="客户端工作台"
ASSET="cw-mac.zip"
DEST_DIR="$HOME/Applications"
if [ "$CHANNEL" = "beta" ]; then
  APP_DIR="$DEST_DIR/${APP_NAME}内测版.app"   # 内测版单独一个 App，和正式版可同时装
else
  APP_DIR="$DEST_DIR/${APP_NAME}.app"
fi

# 渠道清单（发版脚本维护）：tag=... / cw-mac.zip=<直连> / cw-mac.zip.api=<GitHub API 资产地址>
SPEC="$(curl -fsSL --http1.1 --connect-timeout 20 --max-time 60 "${PAGES}/${CHANNEL}.txt")" || {
  echo "读取版本清单失败：${PAGES}/${CHANNEL}.txt（检查网络后重试）"
  exit 1
}
spec_get() { printf '%s\n' "$SPEC" | sed -n "s/^$1=//p" | head -n 1; }

# 单次下载：强制 HTTP/1.1（部分公司网络 HTTP/2 会报 curl (16) framing 错误），失败重试
fetch() {  # $1=url $2=dest $3=尝试次数 [额外 curl 参数...]
  local url="$1" dest="$2" tries="$3"; shift 3
  local attempt=1
  while [ "$attempt" -le "$tries" ]; do
    if curl -fSL --http1.1 --connect-timeout 15 "$@" -o "$dest" "$url"; then
      return 0
    fi
    if [ "$attempt" -lt "$tries" ]; then
      echo "   下载中断，重试（${attempt}/${tries}）…"
      sleep 2
    fi
    attempt=$((attempt + 1))
  done
  return 1
}

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# 先直连 GitHub Release；被网络拦住时走 GitHub API 资产通道（api.github.com，公司网络通常可达）
download_asset() {
  local name="$1" primary api
  primary="$(spec_get "$name")"
  api="$(spec_get "${name}.api")"
  if [ -n "$primary" ] && fetch "$primary" "$TMP/$name" 2; then
    return 0
  fi
  if [ -n "$api" ]; then
    echo "→ 直连下载失败，改走 GitHub API 通道…"
    if fetch "$api" "$TMP/$name" 3 -H "Accept: application/octet-stream"; then
      return 0
    fi
  fi
  return 1
}

echo "→ 下载 ${ASSET}（${CHANNEL}：$(spec_get tag)）…"
download_asset "$ASSET" || { echo "下载失败：检查网络或稍后重试"; exit 1; }

echo "→ 安装到 $APP_DIR …"
mkdir -p "$TMP/unpack" "$DEST_DIR"
ditto -xk "$TMP/$ASSET" "$TMP/unpack"
rm -rf "$APP_DIR"
mv "$TMP/unpack/${APP_NAME}.app" "$APP_DIR"
xattr -dr com.apple.quarantine "$APP_DIR" 2>/dev/null || true

# 建 CLI 命令 cw（别名 cwb）：复用 App 内同一实现（和双击打开 App 首次自动注册一致）
if ! "$APP_DIR/Contents/MacOS/${APP_NAME}" install-cli; then
  echo "提示：创建 cw 命令失败，可手动把 $APP_DIR/Contents/MacOS 加入 PATH 后使用 cw"
fi

echo "✅ 已安装 ${APP_NAME} → $APP_DIR"
echo "   用法：cw ｜ doctor ｜ version ｜ update"
echo "   数据目录：$HOME/ClientWorkbench（cw data 可查看 / 打开）"
