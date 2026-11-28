#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
PBX="$ROOT/ios/ParkSky.xcodeproj/project.pbxproj"
CORE="$ROOT/ParkSkyCore"
BAD_RESOLVED="$ROOT/ios/ParkSky.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved"
WORKSPACE="$ROOT/ParkSky.xcworkspace"

if [ ! -f "$CORE/Package.swift" ]; then
  echo "ERROR: ParkSkyCore missing at $CORE — clone/open the full idea8 repo."
  exit 1
fi

# Remove hand-written Package.resolved (breaks Xcode: invalid pin state).
if [ -f "$BAD_RESOLVED" ]; then
  rm -f "$BAD_RESOLVED"
  echo "Removed stale Package.resolved (use Xcode or resolve-packages.sh to refresh)."
fi

# XcodeGen omits `package =` on product dependencies; Xcode IDE needs it.
if ! grep -q 'package = C65290D4D7E0FFB152DD6CF7' "$PBX" 2>/dev/null; then
  perl -i -0pe 's/isa = XCSwiftPackageProductDependency;\n\t\t\tproductName = ParkSkyCore;/isa = XCSwiftPackageProductDependency;\n\t\t\tpackage = C65290D4D7E0FFB152DD6CF7 \/* XCLocalSwiftPackageReference "..\/ParkSkyCore" *\/;\n\t\t\tproductName = ParkSkyCore;/g' "$PBX"
  echo "Linked ParkSkyCore SPM product dependencies."
fi

echo "SPM OK — ParkSkyCore at $CORE"
echo "Resolve from Terminal: $ROOT/ios/Scripts/resolve-packages.sh"