import AppKit
import SwiftUI

final class UpdatePanel: NSPanel {
    static let width = 380.0

    init(_ view: some View) {
        super.init(
            contentRect: NSRect(x: 0, y: 0, width: Self.width, height: 200),
            styleMask: [.titled, .fullSizeContentView, .nonactivatingPanel], backing: .buffered, defer: true
        )
        title = appName
        titleVisibility = .hidden
        titlebarAppearsTransparent = true
        isMovable = false
        isReleasedWhenClosed = false
        hidesOnDeactivate = false
        level = .popUpMenu
        appearance = NSAppearance(named: .darkAqua)
        collectionBehavior = [.moveToActiveSpace, .fullScreenAuxiliary]
        let host = NSHostingView(rootView: view.ignoresSafeArea())
        host.sizingOptions = []
        contentView = host
    }

    func resize(to height: Double) {
        guard height > 0, height != frame.height else { return }
        setFrame(NSRect(x: frame.minX, y: frame.maxY - height, width: frame.width, height: height), display: true)
    }

    override func resignKey() {
        super.resignKey()
        orderOut(nil)
    }

    override func performClose(_ sender: Any?) { orderOut(nil) }

    override func sendEvent(_ event: NSEvent) {
        let isComposing = (firstResponder as? NSTextView)?.hasMarkedText() == true
        if event.type == .keyDown, event.keyCode == 53, !isComposing {
            orderOut(nil)
        } else {
            super.sendEvent(event)
        }
    }

    func show(under icon: NSRect?) {
        let screen = NSScreen.screens.first { screen in icon.map { screen.frame.intersects($0) } ?? false } ?? .main
        guard let area = screen?.visibleFrame else { return }
        let middle = icon?.midX ?? area.maxX
        let x = min(max(middle - frame.width / 2, area.minX + 8), area.maxX - frame.width - 8)
        setFrameOrigin(NSPoint(x: x, y: area.maxY - frame.height - 6))
        makeKeyAndOrderFront(nil)
    }
}
