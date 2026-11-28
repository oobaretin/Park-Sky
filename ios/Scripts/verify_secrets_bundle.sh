#!/bin/bash
# Verifies Secrets.plist is in the Xcode project Copy Bundle Resources (no key content logged).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
PBX="$ROOT/ios/ParkSky.xcodeproj/project.pbxproj"
PLIST="$ROOT/ios/ParkSky/Secrets.plist"

in_pbx="no"
if grep -q 'Secrets.plist in Resources' "$PBX" 2>/dev/null; then
  in_pbx="yes"
fi

key_status="missing"
if [ -f "$PLIST" ]; then
  raw=$(plutil -extract NPS_API_KEY raw "$PLIST" 2>/dev/null || true)
  if [ -n "$raw" ] && [ "$raw" != "YOUR_NPS_API_KEY_HERE" ]; then
    key_status="configured"
  else
    key_status="placeholder"
  fi
fi

if [ "$in_pbx" != "yes" ]; then
  echo "WARN: Secrets.plist not in Copy Bundle Resources — run ./generate-xcode.sh"
fi
if [ "$key_status" = "placeholder" ]; then
  echo "WARN: NPS API key still placeholder — edit ios/ParkSky/Secrets.plist or NPS_API_KEY=... ./ios/setup-secrets.sh"
fi