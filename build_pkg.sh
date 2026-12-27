#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PKG_DIR="$ROOT_DIR/pkg-build"
OUT_DIR="$ROOT_DIR/out"
TITLE_ID="${TITLE_ID:-GMNI00001}"
CONTENT_ID="${CONTENT_ID:-UP0000-${TITLE_ID}_00-GEMINIPKG0000001}"
GP4_FILE="$PKG_DIR/project.gp4"
PKG_TOOL="${PKG_TOOL:-orbis-pub-cmd}"

# 1) بناء وتجهيز الملفات عبر Makefile
make -C "$ROOT_DIR" all

# 2) توليد project.gp4 تلقائياً إذا لم يكن موجوداً
if [[ ! -f "$GP4_FILE" ]]; then
  cat > "$GP4_FILE" <<EOF
<?xml version="1.0" encoding="utf-8" standalone="yes"?>
<psproject fmt="gp4" version="1000">
  <volume>
    <volume_type>pkg_ps4_app</volume_type>
    <volume_id>$CONTENT_ID</volume_id>
    <package content_id="$CONTENT_ID" passcode="00000000000000000000000000000000" storage_type="digital50" app_type="full"/>
  </volume>
  <files img_no="0">
    <file targ_path="eboot.bin" orig_path="out/eboot.bin"/>
    <file targ_path="assets/app.css" orig_path="out/assets/app.css"/>
    <file targ_path="sce_sys/param.sfo" orig_path="pkg-build/param.sfo"/>
    <file targ_path="sce_sys/icon0.png" orig_path="pkg-build/sce_sys/icon0.png"/>
    <file targ_path="sce_sys/pic0.png" orig_path="pkg-build/sce_sys/pic0.png"/>
  </files>
</psproject>
EOF
fi

# 3) استدعاء أداة بناء PKG (تُوفَّر محلياً أو من GitHub Actions)
mkdir -p "$OUT_DIR/pkg"
if command -v "$PKG_TOOL" >/dev/null 2>&1; then
  "$PKG_TOOL" img_create --oformat pkg "$GP4_FILE" "$OUT_DIR/pkg/${TITLE_ID}.pkg"
  echo "[build_pkg.sh] Generated: $OUT_DIR/pkg/${TITLE_ID}.pkg"
else
  echo "[build_pkg.sh] Warning: '$PKG_TOOL' not found. Staged files are ready in $OUT_DIR."
fi
