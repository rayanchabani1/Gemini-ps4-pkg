#!/usr/bin/env bash
set -euo pipefail

OUT_DIR="${1:-out}"
PKG_BUILD_DIR="${2:-pkg-build}"
DIST_DIR="${3:-dist}"

CONTENT_ID="${CONTENT_ID:-UP0000-GMNI00001_00-GEMINIPKG0000001}"
PKG_OUT="${DIST_DIR}/${CONTENT_ID}.pkg"

export GIT_TERMINAL_PROMPT=0
export GCM_INTERACTIVE=never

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

  REPOS=(
    "https://github.com/OSM-Made/PS4-PKG-Tool.git"
    "https://github.com/hippie68/pkg-tool.git"
  )

  CLONED=0
  for repo in "${REPOS[@]}"; do
    if git -c credential.helper= clone --depth 1 "$repo" "$TMP_DIR/pkg-tool" >/dev/null 2>&1; then
      CLONED=1
      break
    fi
  done

  if [ "$CLONED" -eq 1 ] && [ -f "$TMP_DIR/pkg-tool/Makefile" ]; then
    make -C "$TMP_DIR/pkg-tool" || true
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
  echo "ERROR: No reachable/buildable Linux PS4 PKG packager repo found."
  echo "Set a valid public repo URL or prebuilt Linux tool inside tools/build_pkg_linux.sh."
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
