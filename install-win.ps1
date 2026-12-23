# TestPilot 端侧数据工作台 · Windows 安装 / 升级脚本（一条命令）
#
# 公开版：
#   powershell -Command "irm https://github.com/wangjl726/testpilot-workbench-releases/releases/latest/download/install-win.ps1 | iex"
# 内测版（beta）：先设 $env:TESTPILOT_CHANNEL='beta' 再跑同一命令

$ErrorActionPreference = 'Stop'

$repo = 'wangjl726/testpilot-workbench-releases'
$channel = if ($env:TESTPILOT_CHANNEL) { $env:TESTPILOT_CHANNEL } else { 'stable' }
$base = if ($channel -eq 'beta') { "https://github.com/$repo/releases/download/beta" } else { "https://github.com/$repo/releases/latest/download" }

$appName = 'TestPilot工作台'
$asset = 'testpilot-workbench-win.zip'
$dest = Join-Path $env:LOCALAPPDATA 'TestPilotWorkbench'

$tmp = Join-Path $env:TEMP ("tpwb-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tmp | Out-Null
Write-Host "→ 下载 $asset（$channel）…"
Invoke-WebRequest -Uri "$base/$asset" -OutFile (Join-Path $tmp $asset) -UseBasicParsing
Expand-Archive -Path (Join-Path $tmp $asset) -DestinationPath (Join-Path $tmp 'unpack') -Force

$src = Join-Path (Join-Path $tmp 'unpack') $appName
if (-not (Test-Path $src)) { throw "压缩包里没有 $appName 目录" }

if (Test-Path $dest) { Remove-Item -Recurse -Force $dest }
Copy-Item -Recurse -Force $src $dest
Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue

# 建 CLI 命令 testpilot-workbench（.cmd 入口），并把目录加入用户 PATH
$exe = Join-Path $dest "$appName.exe"
$cmd = Join-Path $dest 'testpilot-workbench.cmd'
"@echo off`r`n`"$exe`" %*" | Set-Content -Path $cmd -Encoding ASCII

$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
if (-not $userPath) { $userPath = '' }
if ($userPath -notlike "*$dest*") {
    $newPath = ($userPath.TrimEnd(';') + ';' + $dest).TrimStart(';')
    [Environment]::SetEnvironmentVariable('Path', $newPath, 'User')
}

Write-Host "✅ 已安装 $appName → $dest"
Write-Host "   新开一个终端窗口后可用：testpilot-workbench ｜ doctor ｜ version ｜ update"
