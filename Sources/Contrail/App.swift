import AppKit
import SwiftUI

@main final class App: NSObject, NSApplicationDelegate {
    private let desk = Desk()
    private var statusItem: NSStatusItem!
    private var settingsWindow: NSWindow?
    private lazy var panel: UpdatePanel = UpdatePanel(UpdateView(
        desk: desk,
        chooseFolders: { [weak self] in self?.desk.chooseFolders { self?.showUpdate() } },
        openSettings: { [weak self] in self?.openSettings() },
        resize: { [weak self] in self?.panel.resize(to: $0) }
    ))

    static func main() {
        let delegate = App()
        NSApplication.shared.delegate = delegate
        withExtendedLifetime(delegate) { NSApplication.shared.run() }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.mainMenu = mainMenu()
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.button?.image = .ember
        statusItem.button?.target = self
        statusItem.button?.action = #selector(iconClicked)
        statusItem.button?.sendAction(on: [.leftMouseDown, .rightMouseDown])
        Hotkey.start { [weak self] in self?.toggleUpdate() }
        if Settings.folders.isEmpty {
            Task {
                try? await Task.sleep(for: .seconds(0.6))
                showUpdate()
            }
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        showUpdate()
        return false
    }

    @objc private func iconClicked() {
        let event = NSApp.currentEvent
        if event?.type == .rightMouseDown || event?.modifierFlags.contains(.control) == true {
            showMenu()
        } else {
            toggleUpdate()
        }
    }

    private func toggleUpdate() {
        if panel.isVisible { panel.orderOut(nil) } else { showUpdate() }
    }

    private func showUpdate() {
        desk.look()
        panel.show(under: statusItem.button?.window?.frame)
    }

    private func showMenu() {
        panel.orderOut(nil)
        let menu = NSMenu()
        add("Settings…", #selector(openSettings), to: menu)
        add("Quit \(appName)", #selector(quit), to: menu)
        statusItem.menu = menu
        statusItem.button?.performClick(nil)
        statusItem.menu = nil
    }

    private func mainMenu() -> NSMenu {
        let appMenu = NSMenu()
        add("Settings…", #selector(openSettings), to: appMenu).keyEquivalent = ","
        appMenu.addItem(withTitle: "Close Window", action: #selector(NSWindow.performClose), keyEquivalent: "w")
        add("Quit \(appName)", #selector(quit), to: appMenu).keyEquivalent = "q"
        let editMenu = NSMenu(title: "Edit")
        editMenu.addItem(withTitle: "Undo", action: Selector(("undo:")), keyEquivalent: "z")
        editMenu.addItem(withTitle: "Redo", action: Selector(("redo:")), keyEquivalent: "Z")
        editMenu.addItem(withTitle: "Cut", action: #selector(NSText.cut), keyEquivalent: "x")
        editMenu.addItem(withTitle: "Copy", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        editMenu.addItem(withTitle: "Paste", action: #selector(NSText.paste), keyEquivalent: "v")
        editMenu.addItem(withTitle: "Select All", action: #selector(NSText.selectAll), keyEquivalent: "a")
        let main = NSMenu()
        for menu in [appMenu, editMenu] {
            let item = NSMenuItem()
            item.submenu = menu
            main.addItem(item)
        }
        return main
    }

    @discardableResult
    private func add(_ title: String, _ action: Selector, to menu: NSMenu) -> NSMenuItem {
        let item = menu.addItem(withTitle: title, action: action, keyEquivalent: "")
        item.target = self
        return item
    }

    @objc private func openSettings() {
        let window = settingsWindow ?? makeSettingsWindow()
        settingsWindow = window
        let isOpening = !window.isVisible
        if isOpening { window.center() }
        desk.look()
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
        window.orderFrontRegardless()
        if isOpening { window.makeFirstResponder(nil) }
    }

    private func makeSettingsWindow() -> NSWindow {
        let window = SettingsWindow(contentViewController: NSHostingController(rootView: SettingsView(desk: desk)))
        window.title = "\(appName) Settings"
        window.styleMask = [.titled, .closable]
        window.appearance = NSAppearance(named: .darkAqua)
        window.isReleasedWhenClosed = false
        return window
    }

    @objc private func quit() { NSApp.terminate(nil) }
}
