#!/usr/bin/env bash
set -euo pipefail

OUT_DIR="${1:-out}"
PKG_BUILD_DIR="${2:-pkg-build}"
DIST_DIR="${3:-dist}"

CONTENT_ID="${CONTENT_ID:-UP0000-GMNI00001_00-GEMINIPKG0000001}"
PKG_OUT="${DIST_DIR}/${CONTENT_ID}.pkg"

mkdir -p "$DIST_DIR"

test -f "$OUT_DIR/eboot.bin"
test -f "$PKG_BUILD_DIR/project.gp4"
test -f "$PKG_BUILD_DIR/param.sfo"
test -f "$PKG_BUILD_DIR/sce_sys/icon0.png"
test -f "$PKG_BUILD_DIR/sce_sys/pic0.png"

find_packager() {
  for cmd in pkg-build make_fself_pkg ps4-pkg-builder ps4-pkg; do
    if command -v "$cmd" >/dev/null 2>&1; then
      echo "$cmd"
      return 0
    fi
  done
  return 1
}

TOOL="$(find_packager || true)"

if [ -z "$TOOL" ]; then
  TMP_DIR="$(mktemp -d)"
  echo "Installing dependencies and building open-source PS4 PKG tool..."
  git clone --depth 1 https://github.com/OSM-Made/PS4-PKG-Tool.git "$TMP_DIR/pkg-tool"
  if [ -f "$TMP_DIR/pkg-tool/Makefile" ]; then
    make -C "$TMP_DIR/pkg-tool"
    BIN_FOUND="$(find "$TMP_DIR/pkg-tool" -maxdepth 3 -type f -executable \( -iname "*pkg*" -o -iname "*gp4*" \) | head -n 1 || true)"
    if [ -n "$BIN_FOUND" ]; then
      cp "$BIN_FOUND" /usr/local/bin/pkg-build
      chmod +x /usr/local/bin/pkg-build
      TOOL="pkg-build"
    fi
  fi
  rm -rf "$TMP_DIR"
fi

if [ -z "$TOOL" ]; then
  echo "ERROR: Failed to build a Linux PS4 PKG packager."
  exit 1
fi

case "$TOOL" in
  pkg-build)
    pkg-build "$PKG_BUILD_DIR/project.gp4" "$DIST_DIR/"
    ;;
  make_fself_pkg)
    make_fself_pkg "$PKG_BUILD_DIR/project.gp4" "$PKG_OUT"
    ;;
  ps4-pkg-builder|ps4-pkg)
    "$TOOL" --gp4 "$PKG_BUILD_DIR/project.gp4" --out "$PKG_OUT"
    ;;
esac

compgen -G "${DIST_DIR}/*.pkg" > /dev/null
echo "Packaged successfully into: $DIST_DIR"
