# 客户端工作台（Client Workbench）· Windows 安装 / 升级脚本（一条命令）
#
# 公开版（GitHub Pages 短地址）：
#   powershell -Command "irm https://wangjl726.github.io/cw/w.ps1 | iex"
# 内测版（beta）：先设 $env:CW_CHANNEL='beta' 再跑同一命令
# 等价长地址（Release 附件）：
#   powershell -Command "irm https://github.com/wangjl726/cw/releases/latest/download/install-win.ps1 | iex"

$ErrorActionPreference = 'Stop'

$repo = 'wangjl726/cw'
$pages = 'https://wangjl726.github.io/cw'
$channel = if ($env:CW_CHANNEL) { $env:CW_CHANNEL } elseif ($env:TESTPILOT_CHANNEL) { $env:TESTPILOT_CHANNEL } else { 'stable' }
if ($channel -eq 'beta') {
    # 内测版：Pages 上的指针文件（发版脚本维护），内容是当前 beta 的 tag
    $betaTag = (Invoke-WebRequest -Uri "$pages/beta.txt" -UseBasicParsing).Content.Trim()
    if (-not $betaTag) { throw "读取内测版号失败（$pages/beta.txt 为空），请稍后重试" }
    $base = "https://github.com/$repo/releases/download/$betaTag"
} else {
    $base = "https://github.com/$repo/releases/latest/download"
}

$appName = '客户端工作台'
$asset = 'cw-win.zip'
$dest = Join-Path $env:LOCALAPPDATA 'ClientWorkbench'

$tmp = Join-Path $env:TEMP ("wb-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tmp | Out-Null
Write-Host "→ 下载 $asset（$channel）…"
Invoke-WebRequest -Uri "$base/$asset" -OutFile (Join-Path $tmp $asset) -UseBasicParsing
Expand-Archive -Path (Join-Path $tmp $asset) -DestinationPath (Join-Path $tmp 'unpack') -Force

$src = Join-Path (Join-Path $tmp 'unpack') $appName
if (-not (Test-Path $src)) { throw "压缩包里没有 $appName 目录" }

if (Test-Path $dest) { Remove-Item -Recurse -Force $dest }
Copy-Item -Recurse -Force $src $dest
Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue

# 建 CLI 命令 cw（别名 cwb）（.cmd 入口），并把目录加入用户 PATH
$exe = Join-Path $dest "$appName.exe"
$cmd = Join-Path $dest 'cw.cmd'
$cmdAlias = Join-Path $dest 'cwb.cmd'
"@echo off`r`n`"$exe`" %*" | Set-Content -Path $cmd -Encoding ASCII
Copy-Item -Force $cmd $cmdAlias

$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
if (-not $userPath) { $userPath = '' }
if ($userPath -notlike "*$dest*") {
    $newPath = ($userPath.TrimEnd(';') + ';' + $dest).TrimStart(';')
    [Environment]::SetEnvironmentVariable('Path', $newPath, 'User')
}

Write-Host "✅ 已安装 $appName → $dest"
Write-Host "   新开一个终端窗口后可用：cw ｜ doctor ｜ version ｜ update"
