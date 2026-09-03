import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var timer: Timer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        guard let button = statusItem.button else { return }
        button.target = self
        button.action = #selector(handleClick(_:))
        // Listen for both clicks so right-click can show a Quit menu.
        button.sendAction(on: [.leftMouseUp, .rightMouseUp])

        updateTitle()

        // Refresh every 60s + on wake from sleep.
        timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            self?.updateTitle()
        }
        NSWorkspace.shared.notificationCenter.addObserver(
            self,
            selector: #selector(updateTitle),
            name: NSWorkspace.didWakeNotification,
            object: nil
        )
    }

    // MARK: - Storage

    private func filesystemBytes() -> (free: UInt64, total: UInt64) {
        do {
            let attrs = try FileManager.default.attributesOfFileSystem(forPath: "/")
            let free = (attrs[.systemFreeSize] as? NSNumber)?.uint64Value ?? 0
            let total = (attrs[.systemSize] as? NSNumber)?.uint64Value ?? 0
            return (free, total)
        } catch {
            return (0, 0)
        }
    }

    @objc private func updateTitle() {
        let (free, total) = filesystemBytes()
        // Apple reports storage in decimal GB (1 GB = 1,000,000,000 bytes),
        // matching what System Settings > General > Storage shows.
        let gb = Int((Double(free) / 1_000_000_000.0).rounded(.down))
        let text = "\(gb)GB"
        let tip: String
        if total > 0 {
            tip = String(format: "%.1f GB free of %.0f GB — Click to open Storage settings", Double(free) / 1e9, Double(total) / 1e9)
        } else {
            tip = "Click to open Storage settings"
        }
        DispatchQueue.main.async { [weak self] in
            self?.statusItem.button?.title = text
            self?.statusItem.button?.toolTip = tip
        }
    }

    // MARK: - Click handling

    @objc private func handleClick(_ sender: Any?) {
        // Right / Ctrl-click → small menu (Refresh / Quit) instead of opening Settings.
        if let event = NSApp.currentEvent, event.type == .rightMouseUp {
            showContextMenu()
        } else {
            openStorageSettings()
        }
    }

    @objc private func openFromMenu(_ sender: Any?) {
        openStorageSettings()
    }

    private func openStorageSettings() {
        // Deep link straight to System Settings > General > Storage.
        // Verified identifier for Ventura+ Settings app.
        if let url = URL(string: "x-apple.systempreferences:com.apple.settings.Storage"),
           NSWorkspace.shared.open(url) {
            return
        }
        // Fallback: just open System Settings.
        NSWorkspace.shared.open(URL(fileURLWithPath: "/System/Applications/System Settings.app"))
    }

    private func showContextMenu() {
        guard let button = statusItem.button, let event = NSApp.currentEvent else { return }
        let menu = NSMenu()

        let openItem = NSMenuItem(title: "Open Storage Settings", action: #selector(openFromMenu(_:)), keyEquivalent: "")
        openItem.target = self
        menu.addItem(openItem)

        let refreshItem = NSMenuItem(title: "Refresh", action: #selector(updateTitle), keyEquivalent: "r")
        refreshItem.target = self
        menu.addItem(refreshItem)

        menu.addItem(.separator())

        let quitItem = NSMenuItem(title: "Quit StorageBar", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        quitItem.target = NSApp
        menu.addItem(quitItem)

        NSMenu.popUpContextMenu(menu, with: event, for: button)
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
