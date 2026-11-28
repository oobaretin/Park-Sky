#!/bin/bash
# Creates ios/ParkSky/Secrets.plist (gitignored). Pass key via NPS_API_KEY env or edit the file after.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
EXAMPLE="$ROOT/ParkSky/Secrets.plist.example"
TARGET="$ROOT/ParkSky/Secrets.plist"

if [ ! -f "$TARGET" ]; then
  cp "$EXAMPLE" "$TARGET"
  echo "Created $TARGET"
fi

if [ -n "${NPS_API_KEY:-}" ]; then
  plutil -replace NPS_API_KEY -string "$NPS_API_KEY" "$TARGET"
  echo "Set NPS_API_KEY from environment (not printed)."
elif plutil -extract NPS_API_KEY raw "$TARGET" 2>/dev/null | grep -q 'YOUR_NPS_API_KEY_HERE'; then
  echo "Add your key: edit $TARGET or run: NPS_API_KEY=your_key $0"
fi