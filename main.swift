import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let light = Lighting()
    private let popover = NSPopover()
    private var outsideMonitor: Any?
    private lazy var item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

    func applicationDidFinishLaunching(_ notification: Notification) {
        guard let button = item.button else { NSApp.terminate(nil); return }
        button.image = NSImage(systemSymbolName: "sunset", accessibilityDescription: "Sunset")
        button.target = self
        button.action = #selector(toggle)
        popover.behavior = .applicationDefined
        popover.animates = false
        popover.contentViewController = NSHostingController(rootView: Panel(light: light) { [weak self] in
            self?.hide()
        })
        light.update()
        let center = NSWorkspace.shared.notificationCenter
        center.addObserver(self, selector: #selector(sleep), name: NSWorkspace.willSleepNotification, object: nil)
        center.addObserver(self, selector: #selector(wake), name: NSWorkspace.didWakeNotification, object: nil)
        if UserDefaults.standard.data(forKey: "lighting") == nil {
            DispatchQueue.main.async { self.toggle() }
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !popover.isShown { toggle() }
        return true
    }

    @objc private func toggle() {
        if popover.isShown { hide() }
        else if let button = item.button {
            NSApp.activate(ignoringOtherApps: true)
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            if let window = popover.contentViewController?.view.window,
               let screen = window.screen ?? NSScreen.main {
                let bounds = screen.visibleFrame
                if window.frame.maxY > screen.frame.maxY {
                    let x = min(max(window.frame.minX, bounds.minX), bounds.maxX - window.frame.width)
                    window.setFrameTopLeftPoint(NSPoint(x: x, y: bounds.maxY))
                }
                window.makeKey()
                window.makeFirstResponder(nil)
            }
            outsideMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown, .otherMouseDown]) { [weak self] _ in
                self?.hide()
            }
        }
    }

    private func hide() {
        light.endPreview()
        if let outsideMonitor { NSEvent.removeMonitor(outsideMonitor) }
        outsideMonitor = nil
        NSColorPanel.shared.orderOut(nil)
        popover.close()
    }

    func applicationDidResignActive(_ notification: Notification) {
        if popover.isShown { hide() }
    }

    @objc private func sleep() { light.stop() }
    @objc private func wake() { light.update() }
    func applicationWillTerminate(_ notification: Notification) { light.stop() }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
withExtendedLifetime(delegate) { app.run() }
