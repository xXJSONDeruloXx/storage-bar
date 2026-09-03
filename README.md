# StorageBar

A tiny native menu-bar widget for macOS. Shows free disk space as `35GB`.

- **Left-click** → opens System Settings › General › Storage
- **Right-click** → menu with Refresh / Quit
- Refreshes every 60s + on wake. Hover for exact `X.X GB free of Y GB`.
- No dependencies, no Dock icon, ~100 KB binary. No Xcode needed to build.

## Run

```bash
./build.sh
open StorageBar.app
```

You should see e.g. `35GB` in the menu bar.

> First launch: macOS may warn it's from an unidentified developer (ad-hoc
> signed). Right-click `StorageBar.app` → **Open** → **Open** once to allow it.

## Start at login

Option A (GUI): System Settings › General › Login Items › `+` › add `StorageBar.app`.

Option B (CLI):
```bash
osascript -e 'tell application "System Events" to make login item at end with properties {path:"/Users/kurt/Developer/storage-bar/StorageBar.app", hidden:false}'
```

## Files

- `StorageBar.swift` — the whole app (~100 lines, AppKit `NSStatusItem`)
- `Info.plist` — bundle config (`LSUIElement` = no Dock icon)
- `build.sh` — compiles with `swiftc` + wraps into `.app` + ad-hoc signs

## How it works

- Free space via `FileManager.attributesOfFileSystem(forPath: "/")`, decimal
  GB (`/ 1e9`) to match what System Settings shows.
- Click opens `x-apple.systempreferences:com.apple.settings.Storage`
  (falls back to opening System Settings).
