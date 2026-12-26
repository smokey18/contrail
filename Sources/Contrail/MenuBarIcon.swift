import AppKit

extension NSImage {
    static let ember: NSImage = {
        let image = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { _ in
            NSColor.black.set()
            NSBezierPath(ovalIn: NSRect(x: 3, y: 3, width: 12, height: 12)).fill()
            let trail = NSBezierPath()
            trail.move(to: NSPoint(x: 17.4, y: 16.4))
            trail.line(to: NSPoint(x: 0.4, y: 3.4))
            trail.line(to: NSPoint(x: 2.6, y: 0.6))
            trail.close()
            trail.lineWidth = 2.6
            NSGraphicsContext.current?.compositingOperation = .clear
            trail.stroke()
            NSGraphicsContext.current?.compositingOperation = .sourceOver
            trail.fill()
            return true
        }
        image.isTemplate = true
        image.accessibilityDescription = appName
        return image
    }()
}
