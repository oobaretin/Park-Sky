#!/bin/bash
# Resolves Swift packages without the Xcode menu (same as File → Packages → Resolve).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
WORKSPACE="$ROOT/ParkSky.xcworkspace"
bash "$ROOT/ios/Scripts/fix_spm.sh"
echo "Resolving packages…"
xcodebuild -resolvePackageDependencies \
  -workspace "$WORKSPACE" \
  -scheme ParkSky
echo "Done."