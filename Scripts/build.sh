#!/bin/bash
# Filtered build for Neon Drift: Kiyomachi.
# Prints only errors, warnings and the result line — a raw xcodebuild log runs
# 5,000-30,000 tokens, this runs about 400.
#
#   ./Scripts/build.sh            build for the simulator (default)
#   ./Scripts/build.sh device     build for a physical iPhone
#   ./Scripts/build.sh clean      clean first, then build for the simulator

set -uo pipefail
cd "$(dirname "$0")/.." || exit 1

SCHEME="NeonDrift"
DEST="platform=iOS Simulator,name=iPhone 17"
ACTION="build"

case "${1:-}" in
  device) DEST="generic/platform=iOS" ;;
  clean)  ACTION="clean build" ;;
esac

# shellcheck disable=SC2086
xcodebuild -scheme "$SCHEME" -destination "$DEST" $ACTION 2>&1 \
  | grep -E "error:|warning:|BUILD (SUCCEEDED|FAILED)|Testing failed|\*\* .* \*\*" \
  | grep -v "unable to find included file" \
  | head -40

exit "${PIPESTATUS[0]}"
