#!/usr/bin/env bash
# 构建 KernelSU / Magisk 模块 zip
set -euo pipefail

cd "$(dirname "$0")"

VERSION="$(grep '^version=' module.prop | cut -d= -f2 | tr -d '\r')"
OUT="dist/boxproxy_autostart_v${VERSION}.zip"

mkdir -p dist
rm -f "$OUT"

# 只打包模块必需文件（README 一并放入便于查看）
if command -v zip >/dev/null 2>&1; then
  zip -r -X "$OUT" module.prop service.sh customize.sh README.md META-INF >/dev/null
else
  python3 - "$OUT" <<'PY'
import sys, zipfile, os
out = sys.argv[1]
items = ["module.prop", "service.sh", "customize.sh", "README.md",
         "META-INF/com/google/android/update-binary",
         "META-INF/com/google/android/updater-script"]
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    for p in items:
        data = open(p, "rb").read().replace(b"\r\n", b"\n")
        mode = 0o100755 if (p.endswith(".sh") or p.endswith("update-binary")) else 0o100644
        zi = zipfile.ZipInfo(p)
        zi.external_attr = mode << 16
        z.writestr(zi, data)
PY
fi

echo "Built: $OUT"
