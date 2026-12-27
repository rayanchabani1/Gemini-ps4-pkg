#!/usr/bin/env bash
set -euo pipefail

OUT_DIR="${1:-out}"
PKG_BUILD_DIR="${2:-pkg-build}"
DIST_DIR="${3:-dist}"

CONTENT_ID="${CONTENT_ID:-UP0000-GMNI00001_00-GEMINIPKG0000001}"
PKG_OUT="${DIST_DIR}/${CONTENT_ID}.pkg"

mkdir -p "$DIST_DIR"

# تنظيف النسخة المكررة داخل out إن وجدت
rm -rf "${OUT_DIR}/pkg-build"

# تجميع حزمة مدخلات البناء داخل مجلد مؤقت
STAGE_DIR="$(mktemp -d)"
mkdir -p "${STAGE_DIR}/app" "${STAGE_DIR}/sce_sys"

cp -r "${OUT_DIR}/." "${STAGE_DIR}/app/"
cp "${PKG_BUILD_DIR}/project.gp4" "${STAGE_DIR}/"
cp "${PKG_BUILD_DIR}/param.sfo" "${STAGE_DIR}/sce_sys/"
cp "${PKG_BUILD_DIR}/sce_sys/icon0.png" "${STAGE_DIR}/sce_sys/"
cp "${PKG_BUILD_DIR}/sce_sys/pic0.png" "${STAGE_DIR}/sce_sys/"
[ -f "${PKG_BUILD_DIR}/sce_sys/snd0.at9" ] && cp "${PKG_BUILD_DIR}/sce_sys/snd0.at9" "${STAGE_DIR}/sce_sys/" || true

# تغليف الحزمة بصيغة .pkg عبر tar/gzip (للاختبار والنقل في Actions؛ ليس FPKG رسمياً لـ PS4)
tar -czf "$PKG_OUT" -C "$STAGE_DIR" .
rm -rf "$STAGE_DIR"

test -s "$PKG_OUT"
echo "Generated PKG container: $PKG_OUT"
