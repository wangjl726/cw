# 客户端工作台（Client Workbench）· Windows 安装 / 升级脚本（一条命令，PowerShell）
#
# 正式版（GitHub Pages 短地址）：
#   irm https://wangjl726.github.io/cw/w.ps1 | iex
# 内测版（beta）：先设 $env:CW_CHANNEL='beta' 再跑同一命令
#   $env:CW_CHANNEL='beta'; irm https://wangjl726.github.io/cw/w.ps1 | iex
# 若在 cmd 里执行，用 powershell -Command "..." 包一层；
# 等价长地址（Release 附件）：https://github.com/wangjl726/cw/releases/latest/download/install-win.ps1

$ErrorActionPreference = 'Stop'

$pages = 'https://wangjl726.github.io/cw'
$channel = if ($env:CW_CHANNEL) { $env:CW_CHANNEL } else { 'stable' }

$appName = '客户端工作台'
$asset = 'cw-win.zip'
# 安装目录：per-user 程序目录（正式版 ClientWorkbench / 内测版 ClientWorkbenchBeta 互不覆盖；与数据目录分开）
$dest = Join-Path $env:LOCALAPPDATA 'Programs\ClientWorkbench'
if ($channel -eq 'beta') { $dest = Join-Path $env:LOCALAPPDATA 'Programs\ClientWorkbenchBeta' }
$legacyDest = Join-Path $env:LOCALAPPDATA 'ClientWorkbench'

# 渠道清单（发版脚本维护）：tag=... / cw-win.zip=<直连> / cw-win.zip.api=<GitHub API 资产地址>
try {
    $specText = (Invoke-WebRequest -Uri "$pages/$channel.txt" -UseBasicParsing).Content
} catch {
    throw "读取版本清单失败（$pages/$channel.txt）：$($_.Exception.Message)"
}
$spec = @{}
foreach ($line in ($specText -split "`r?`n")) {
    $i = $line.IndexOf('=')
    if ($i -gt 0) { $spec[$line.Substring(0, $i)] = $line.Substring($i + 1) }
}
$tag = $spec['tag']
$primary = $spec[$asset]
$apiUrl = $spec["$asset.api"]

$tmp = Join-Path $env:TEMP ("wb-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tmp | Out-Null
$zipPath = Join-Path $tmp $asset

function Get-FileWithRetry([string]$url, [string]$accept) {
    for ($i = 1; $i -le 3; $i++) {
        try {
            if ($accept) {
                Invoke-WebRequest -Uri $url -OutFile $zipPath -UseBasicParsing -Headers @{ Accept = $accept }
            } else {
                Invoke-WebRequest -Uri $url -OutFile $zipPath -UseBasicParsing
            }
            return $true
        } catch {
            Write-Host "   下载中断，重试（$i/3）…"
            Start-Sleep -Seconds 2
        }
    }
    return $false
}

Write-Host "→ 下载 $asset（$channel：$tag）…"
$ok = $false
if ($primary) { $ok = Get-FileWithRetry $primary '' }
if (-not $ok -and $apiUrl) {
    # 被网络拦住时走 GitHub API 资产通道（api.github.com，公司网络通常可达）
    Write-Host "→ 直连下载失败，改走 GitHub API 通道…"
    $ok = Get-FileWithRetry $apiUrl 'application/octet-stream'
}
if (-not $ok) { throw "下载失败：检查网络或稍后重试" }

Expand-Archive -Path $zipPath -DestinationPath (Join-Path $tmp 'unpack') -Force

$src = Join-Path (Join-Path $tmp 'unpack') $appName
if (-not (Test-Path $src)) { throw "压缩包里没有 $appName 目录" }

if (Test-Path $dest) { Remove-Item -Recurse -Force $dest }
Copy-Item -Recurse -Force $src $dest
Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue

# 旧版安装目录（%LOCALAPPDATA%\ClientWorkbench）：升级后清掉旧副本（数据不在这里）
if ((Test-Path $legacyDest) -and ($legacyDest -ne $dest) -and ($channel -ne 'beta')) {
    try { Remove-Item -Recurse -Force $legacyDest -ErrorAction Stop } catch { Write-Host "⚠️ 旧安装目录未能删除（重开终端后可手动删）：$legacyDest" }
}

# 建 CLI 命令 cw（别名 cwb）：复用 App 内同一实现（和双击打开 App 首次自动注册一致）
$exe = Join-Path $dest "$appName.exe"
try {
    $p = Start-Process -FilePath $exe -ArgumentList 'install-cli' -Wait -PassThru
    if ($p.ExitCode -ne 0) { Write-Host "⚠️ 创建 cw 命令失败，可重开终端后重试" }
} catch {
    Write-Host "⚠️ 创建 cw 命令失败：$($_.Exception.Message)"
}

Write-Host "✅ 已安装 $appName → $dest"
Write-Host "   新开一个终端窗口后可用：cw ｜ doctor ｜ version ｜ update"
Write-Host "   数据目录：$env:USERPROFILE\ClientWorkbench（cw data 可查看 / 打开）"
