# TestPilot 端侧数据工作台 · 发布仓库

本仓库只放 **安装脚本** 和 **构建产物**（不含源码）。

## 安装（公开版 stable）

macOS：

```bash
curl -fsSL https://github.com/wangjl726/testpilot-workbench-releases/releases/latest/download/install-mac.sh | bash
```

Windows：

```powershell
powershell -Command "irm https://github.com/wangjl726/testpilot-workbench-releases/releases/latest/download/install-win.ps1 | iex"
```

## 内测版（beta）

macOS：

```bash
curl -fsSL https://github.com/wangjl726/testpilot-workbench-releases/releases/latest/download/install-mac.sh | bash -s -- --beta
```

Windows：

```powershell
$env:TESTPILOT_CHANNEL='beta'; powershell -Command "irm https://github.com/wangjl726/testpilot-workbench-releases/releases/latest/download/install-win.ps1 | iex"
```

## 装完之后

```text
testpilot-workbench                启动（自动打开浏览器）
testpilot-workbench doctor         环境自检
testpilot-workbench version        版本对比：当前 / 公开版 / 内测版
testpilot-workbench update         升级到最新公开版
testpilot-workbench update --beta  升级到最新内测版
```

升级也可以直接重跑上面的安装命令；运行数据在 `~/.testpilot/data`（Windows：`%USERPROFILE%\.testpilot\data`），升级不丢。
