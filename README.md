# 客户端工作台（Client Workbench）· 发布仓库

本仓库只放 **安装脚本** 和 **构建产物**（不含源码）。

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

## 装完之后

```text
cw                启动（自动打开浏览器）
cw doctor         环境自检
cw version        版本对比：当前 / 公开版 / 内测版
cw update         升级到最新公开版
cw update --beta  升级到最新内测版
```

（命令别名 `cwb`。）升级也可以直接重跑上面的安装命令；运行数据在 `~/.cw/data`（Windows：`%USERPROFILE%\.cw\data`），升级不丢。
