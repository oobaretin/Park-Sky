#!/bin/bash
# Regenerate ParkSky.xcodeproj from any working directory.
ROOT="$(cd "$(dirname "$0")" && pwd)"
bash "$ROOT/ios/setup-secrets.sh" 2>/dev/null || true
cd "$ROOT/ios" || exit 1
if [ -x "$ROOT/.tools/xcodegen/bin/xcodegen" ]; then
  "$ROOT/.tools/xcodegen/bin/xcodegen" generate
elif command -v xcodegen >/dev/null; then
  xcodegen generate
else
  echo "Install XcodeGen: https://github.com/yonaskolb/XcodeGen"
  exit 1
fi
bash "$ROOT/ios/Scripts/fix_spm.sh"
bash "$ROOT/ios/Scripts/verify_secrets_bundle.sh" 2>/dev/null || true