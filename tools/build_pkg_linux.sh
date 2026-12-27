#!/usr/bin/env bash
set -euo pipefail

OUT_DIR="${1:-out}"
PKG_BUILD_DIR="${2:-pkg-build}"
DIST_DIR="${3:-dist}"

TITLE_ID="${TITLE_ID:-GMNI00001}"
CONTENT_ID="${CONTENT_ID:-UP0000-GMNI00001_00-GEMINIPKG0000001}"
PKG_OUT="${DIST_DIR}/${CONTENT_ID}.pkg"

mkdir -p "$DIST_DIR"

test -f "$OUT_DIR/eboot.bin"
test -f "$PKG_BUILD_DIR/project.gp4"
test -f "$PKG_BUILD_DIR/param.sfo"
test -f "$PKG_BUILD_DIR/sce_sys/icon0.png"
test -f "$PKG_BUILD_DIR/sce_sys/pic0.png"

if command -v pkg-build >/dev/null 2>&1; then
  pkg-build "$PKG_BUILD_DIR/project.gp4" "$DIST_DIR/"
elif command -v make_fself_pkg >/dev/null 2>&1; then
  make_fself_pkg "$PKG_BUILD_DIR/project.gp4" "$PKG_OUT"
elif command -v ps4-pkg-builder >/dev/null 2>&1; then
  ps4-pkg-builder --gp4 "$PKG_BUILD_DIR/project.gp4" --out "$PKG_OUT"
else
  echo "ERROR: No PS4 PKG packager found in PATH."
  echo "Install/build a compatible Linux PS4 PKG packager inside this script to emit: $PKG_OUT"
  exit 1
fi

compgen -G "${DIST_DIR}/*.pkg" > /dev/null
echo "Packaged successfully into: $DIST_DIR"

