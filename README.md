# 客户端工作台（Client Workbench）· 发布仓库

本仓库只放 **安装脚本**、**构建产物** 与 **版本清单**（不含源码）。

## 安装 / 升级（一条命令，系统自带终端里粘贴回车）

两条命令结构一致：`<下载> | <执行>`。

| 系统 | 终端 | 正式版（stable） | 内测版（beta） |
|---|---|---|---|
| macOS | 终端（zsh / bash） | `curl -fsSL https://wangjl726.github.io/cw/m \| bash` | `curl -fsSL https://wangjl726.github.io/cw/m \| bash -s -- --beta` |
| Windows | PowerShell | `irm https://wangjl726.github.io/cw/w.ps1 \| iex` | `$env:CW_CHANNEL='beta'; irm https://wangjl726.github.io/cw/w.ps1 \| iex` |

> Windows 若在 cmd 里跑：`powershell -Command "irm https://wangjl726.github.io/cw/w.ps1 | iex"`。
> 等价长地址（Release 附件）：`https://github.com/wangjl726/cw/releases/latest/download/install-mac.sh`、`install-win.ps1`

安装脚本读的扁平清单在 [`stable.txt`](https://wangjl726.github.io/cw/stable.txt) /
[`beta.txt`](https://wangjl726.github.io/cw/beta.txt)（`tag=` + 每个包的直连 URL 与 GitHub API 兜底 URL，
直连被公司网络拦住时自动走 API 通道）；版本清单在
[`stable.json`](https://wangjl726.github.io/cw/stable.json) /
[`beta.json`](https://wangjl726.github.io/cw/beta.json)（`cw version` / `cw update` 读它）。

手动下载 `cw-mac.zip` / `cw-win.zip` 解压后**双击打开一次 App**，也会自动创建 `cw` / `cwb` 命令
（与安装脚本同一实现；`cw install-cli` 可手动修复）。

## 装完之后

```text
cw                启动正式版（自动打开浏览器）
cw --beta         启动内测版（正式版 / 内测版可同时装在本机）
cw doctor         环境自检
cw data [--open]  查看 / 打开数据目录
cw version        版本对比：当前 / 公开版 / 内测版
cw update         升级正式版
cw update --beta  升级内测版（= cw --beta update）
```

（命令别名 `cwb`。）升级也可以直接重跑上面的安装命令；运行数据在 `~/ClientWorkbench/data`（Windows：`%USERPROFILE%\ClientWorkbench\data`），升级不丢（安装目录与数据目录分开；`cw data` 可查看 / 打开）。

## 发布记录

版本由发版脚本 `packaging/release.py --channel stable|beta` 发布（源码仓 `wangjl726/client-workbench`），
本仓库只接收发布产物，不需要手动改文件。
