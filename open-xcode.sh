#!/bin/bash
ROOT="$(cd "$(dirname "$0")" && pwd)"
"$ROOT/generate-xcode.sh"
bash "$ROOT/ios/Scripts/resolve-packages.sh"
open "$ROOT/ParkSky.xcworkspace"