# 客户端工作台（Client Workbench）· 发布仓库

本仓库只放 **安装脚本**、**构建产物** 与 **版本清单**（不含源码）。

## 安装（公开版 stable）

macOS：

```bash
curl -fsSL https://wangjl726.github.io/cw/m | bash
```

Windows：

```powershell
powershell -Command "irm https://wangjl726.github.io/cw/w.ps1 | iex"
```

> 等价长地址（Release 附件）：`https://github.com/wangjl726/cw/releases/latest/download/install-mac.sh`、`install-win.ps1`

## 内测版（beta）

macOS：

```bash
curl -fsSL https://wangjl726.github.io/cw/m | bash -s -- --beta
```

Windows：

```powershell
$env:CW_CHANNEL='beta'; powershell -Command "irm https://wangjl726.github.io/cw/w.ps1 | iex"
```

内测版号写在 [`beta.txt`](https://wangjl726.github.io/cw/beta.txt)，版本清单在
[`beta.json`](https://wangjl726.github.io/cw/beta.json)；公开版清单位于
[`stable.json`](https://wangjl726.github.io/cw/stable.json)。

## 装完之后

```text
cw                启动（自动打开浏览器）
cw doctor         环境自检
cw version        版本对比：当前 / 公开版 / 内测版
cw update         升级到最新公开版
cw update --beta  升级到最新内测版
```

（命令别名 `cwb`。）升级也可以直接重跑上面的安装命令；运行数据在 `~/.cw/data`（Windows：`%USERPROFILE%\.cw\data`），升级不丢。

## 发布记录

版本由发版脚本 `packaging/release.py --channel stable|beta` 发布（源码仓 `wangjl726/client-workbench`），
本仓库只接收发布产物，不需要手动改文件。
