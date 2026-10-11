#!/usr/bin/env bash
# render-png.sh <in.excalidraw> <out.png> [--scale N] [--theme light|dark]
# Renders an .excalidraw file to PNG via the official Excalidraw CLI (npx).
# Exit 2 = prerequisites missing (caller should skip this step).
# Exit 1 = the render itself failed.
set -u

EXCALIDRAW_CLI_VERSION="${EXCALIDRAW_CLI_VERSION:-0.2.0}"
TIMEOUT="${CUTAWAY_PNG_TIMEOUT:-180000}"

usage() {
  echo "usage: render-png.sh <in.excalidraw> <out.png> [--scale N] [--theme light|dark]" >&2
  exit 2
}

IN=""
OUT=""
SCALE=2
THEME=""
while [ $# -gt 0 ]; do
  case "$1" in
    --scale) SCALE="${2:?--scale needs a value}"; shift 2 ;;
    --theme) THEME="${2:?--theme needs a value}"; shift 2 ;;
    -*) usage ;;
    *) if [ -z "$IN" ]; then IN="$1"; elif [ -z "$OUT" ]; then OUT="$1"; else usage; fi; shift ;;
  esac
done
[ -n "$IN" ] && [ -n "$OUT" ] || usage

if ! command -v node >/dev/null 2>&1; then
  echo "render-png: node not found (PNG rendering needs Node 22+)" >&2
  exit 2
fi
NODE_MAJOR="$(node -p 'process.versions.node.split(".")[0]' 2>/dev/null)" || NODE_MAJOR=0
if [ "$NODE_MAJOR" -lt 22 ]; then
  echo "render-png: node $(node -p process.versions.node) is too old (PNG rendering needs Node 22+)" >&2
  exit 2
fi

ARGS=(render "$IN" --out "$OUT" --scale "$SCALE" --max-width 8192 --max-height 8192 --timeout "$TIMEOUT")
[ -n "$THEME" ] && ARGS+=(--theme "$THEME")

# The repo's .npmrc (min-release-age=7) applies; a CLI release younger than 7 days fails here with ETARGET until it ages.
exec npx --yes "@excalidraw/cli@${EXCALIDRAW_CLI_VERSION}" "${ARGS[@]}"
