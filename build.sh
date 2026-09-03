#!/bin/bash
# Build StorageBar.app — no Xcode required, just Command Line Tools.
set -euo pipefail
cd "$(dirname "$0")"

echo "→ Compiling StorageBar…"
swiftc -O -o StorageBar StorageBar.swift -framework AppKit

echo "→ Bundling StorageBar.app…"
rm -rf StorageBar.app
mkdir -p StorageBar.app/Contents/MacOS
mv StorageBar StorageBar.app/Contents/MacOS/StorageBar
cp Info.plist StorageBar.app/Contents/Info.plist

echo "→ Ad-hoc signing…"
codesign --force --deep -s - StorageBar.app >/dev/null 2>&1 || true

echo "✓ Done: $(pwd)/StorageBar.app"
echo "  Run it: open StorageBar.app"
