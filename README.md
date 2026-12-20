# boxproxy-autostart

BoxProxy 开机自启修复（KernelSU / Magisk 模块）。

> 适用现象：手机重启后代理不生效（mihomo 进程不存在、TUN `meta` 网卡消失），需要手动打开 BoxProxy App 并点「更新」才能恢复。

## 问题原因

BoxProxy 的开机自启依赖它自己写入的脚本 `/data/adb/service.d/boxproxy-box.sh`（开机时执行 `boxctl --db box.db boot`）。该脚本可能丢失（App 更新、误删、清理脚本等），导致重启后没有任何东西去启动代理。

## 模块做了什么

- 开机等待 `sys.boot_completed=1` 与 `sys.user.0.ce_available=true`
- 检查 `/data/data/com.boxproxy.box/files/box/run/box.pid` 对应进程是否存活
- 未运行时调用 `/data/data/com.boxproxy.box/files/box/bin/boxctl --db box.db boot` 拉起 mihomo + TUN
- 失败重试最多 3 次，日志写入 `/data/adb/boxproxy_autostart.log`

## 安装

1. KernelSU / Magisk 管理器 → 模块 → 从本地安装 → 选择 `boxproxy_autostart_v1.0.0.zip`
2. 重启手机
3. 重启后约几秒代理会自动启动，无需打开 App

## 验证

```sh
adb shell su -c 'cat /data/adb/boxproxy_autostart.log'
adb shell su -c 'ps -A | grep mihomo'
adb shell su -c 'ip link | grep meta'
```

## 卸载

管理器移除模块并重启，或：

```sh
adb shell su -c '/data/adb/ksud module uninstall boxproxy_autostart'
```

## 说明

- 依赖 BoxProxy App 的数据目录和 `boxctl`，仅适用于该 App
- 如果以后 BoxProxy 自己恢复了开机脚本，本模块检测到已在运行会直接跳过，不冲突
- License: MIT
