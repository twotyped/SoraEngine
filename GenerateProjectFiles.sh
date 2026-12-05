#!/usr/bin/env bash
# SoraEngine project generation (CMake replacement for Premake).
#
# Usage:
#   ./GenerateProjectFiles.sh [preset] [Debug|Release] [--build] [--clean]
#
#   preset : ninja-multi (default) | vs2022 | vs2026
#   config : Debug (default) or Release
#   --build: build the selected configuration after generating
#   --clean: delete the preset build directory first
#
# Requires VCPKG_ROOT to point at a vcpkg clone (or the VS-bundled copy).
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

PRESET="ninja-multi"
CONFIG="Debug"
DO_BUILD=0
DO_CLEAN=0

for arg in "$@"; do
  case "$arg" in
    --build) DO_BUILD=1 ;;
    --clean) DO_CLEAN=1 ;;
    Debug|Release) CONFIG="$arg" ;;
    *) PRESET="$arg" ;;
  esac
done

if [[ -z "${VCPKG_ROOT:-}" ]]; then
  echo "[error] VCPKG_ROOT is not set. Point it at a vcpkg clone and re-run." >&2
  exit 1
fi

if [[ "$DO_CLEAN" == "1" ]]; then
  echo "[info] removing build/$PRESET"
  rm -rf "build/$PRESET"
fi

echo "[info] preset=$PRESET config=$CONFIG"
cmake --preset "$PRESET"

if [[ "$DO_BUILD" == "1" ]]; then
  cmake --build --preset "$PRESET-$CONFIG"
fi
