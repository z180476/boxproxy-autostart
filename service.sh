#!/system/bin/sh
# ---------------------------------------------------------------------------
# BoxProxy 开机自启修复
# 等价于 App 自己写入的 /data/adb/service.d/boxproxy-box.sh：
# 开机后调用 boxctl boot 拉起 mihomo 与 TUN。等待 CE 存储解锁后再执行。
# 日志: /data/adb/boxproxy_autostart.log
# ---------------------------------------------------------------------------
export PATH="/data/adb/ksu/bin:/system/bin:/system/xbin:/vendor/bin:/product/bin:$PATH"
LOG=/data/adb/boxproxy_autostart.log
B=/data/data/com.boxproxy.box/files/box
BOXCTL="$B/bin/boxctl"
DB="$B/box.db"

log() { echo "$(date '+%m-%d %H:%M:%S') $*" >> "$LOG" 2>/dev/null; }

# 等待系统启动完成
while [ "$(getprop sys.boot_completed)" != "1" ]; do sleep 3; done

# 等待用户数据（CE 存储）解锁，否则读不到 App 的 box.db
while [ "$(getprop sys.user.0.ce_available)" != "true" ]; do sleep 3; done

# 等待文件可读
while [ ! -r "$DB" ]; do sleep 3; done

if [ ! -x "$BOXCTL" ]; then
  log "boxctl not found: $BOXCTL"
  exit 0
fi

# 已在运行则不重复启动
pid=$(cat "$B/run/box.pid" 2>/dev/null)
if [ -n "$pid" ] && [ -d "/proc/$pid" ]; then
  log "boxproxy already running pid=$pid"
  exit 0
fi

# 尝试启动（失败重试最多 3 次）
n=0
while [ $n -lt 3 ]; do
  log "starting boxproxy via boxctl boot (attempt $((n+1)))"
  "$BOXCTL" --db "$DB" boot >> "$LOG" 2>&1
  rc=$?
  pid=$(cat "$B/run/box.pid" 2>/dev/null)
  if [ -n "$pid" ] && [ -d "/proc/$pid" ]; then
    log "boxproxy started pid=$pid rc=$rc"
    exit 0
  fi
  n=$((n+1))
  sleep 5
done

log "boxproxy start failed after retries"
exit 0
