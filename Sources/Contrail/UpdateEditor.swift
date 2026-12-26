import AppKit
import SwiftUI

struct UpdateEditor: NSViewRepresentable {
    @Binding var text: String
    let entries: [Report.Entry]
    private static let tallest = 264.0

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeNSView(context: Context) -> NSScrollView {
        let editor = TrailTextView(usingTextLayoutManager: false)
        editor.delegate = context.coordinator
        editor.isRichText = false
        editor.allowsUndo = true
        editor.drawsBackground = false
        editor.isVerticallyResizable = true
        editor.autoresizingMask = .width
        editor.textContainer?.widthTracksTextView = true
        editor.textContainer?.lineFragmentPadding = 0
        editor.textContainerInset = NSSize(width: 22, height: 14)
        editor.insertionPointColor = NSColor(Color.amber)
        editor.isAutomaticDashSubstitutionEnabled = false
        editor.isAutomaticQuoteSubstitutionEnabled = false
        editor.setAccessibilityLabel("Your update")
        let scroll = NSScrollView()
        scroll.drawsBackground = false
        scroll.hasVerticalScroller = true
        scroll.autohidesScrollers = true
        scroll.scrollerStyle = .overlay
        scroll.documentView = editor
        return scroll
    }

    func updateNSView(_ scroll: NSScrollView, context: Context) {
        context.coordinator.parent = self
        let editor = scroll.documentView as! TrailTextView
        editor.updates = Dictionary(entries.map { ($0.project.name, $0.lines.count) }) { first, _ in first }
        guard editor.string != text else { return }
        editor.string = text
        editor.undoManager?.removeAllActions(withTarget: editor.textStorage!)
        editor.style()
    }

    func sizeThatFits(_ proposal: ProposedViewSize, nsView scroll: NSScrollView, context: Context) -> CGSize? {
        guard let width = proposal.width, width.isFinite, let editor = scroll.documentView as? NSTextView,
              let storage = editor.textStorage
        else { return nil }
        let needed = storage.boundingRect(
            with: NSSize(width: max(width - 2 * editor.textContainerInset.width, 1), height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading]
        ).height + 2 * editor.textContainerInset.height
        return CGSize(width: width, height: min(needed.rounded(.up), Self.tallest))
    }

    final class Coordinator: NSObject, NSTextViewDelegate {
        var parent: UpdateEditor

        init(_ parent: UpdateEditor) { self.parent = parent }

        func textDidChange(_ notification: Notification) {
            guard let editor = notification.object as? TrailTextView else { return }
            editor.style()
            parent.text = editor.string
        }
    }
}

private final class TrailTextView: NSTextView {
    var updates: [String: Int] = [:] {
        didSet { if updates != oldValue { needsDisplay = true } }
    }

    func style() {
        guard !hasMarkedText(), let storage = textStorage else { return }
        storage.beginEditing()
        for (line, range, isHeading) in lines() {
            storage.setAttributes(isHeading ? Self.heading : Self.body, range: range)
            if line.hasPrefix("•") {
                storage.addAttribute(.foregroundColor, value: NSColor(Color.amber), range: NSRange(location: range.location, length: 1))
            }
        }
        storage.endEditing()
        typingAttributes = Self.body
        needsDisplay = true
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        guard let layoutManager, let most = updates.values.max(), most > 0 else { return }
        for (line, range, isHeading) in lines() where isHeading {
            guard let count = updates[line] else { continue }
            let last = layoutManager.glyphIndexForCharacter(at: range.location + (line as NSString).length - 1)
            let row = layoutManager.lineFragmentRect(forGlyphAt: last, effectiveRange: nil)
            let end = layoutManager.boundingRect(forGlyphRange: NSRange(location: last, length: 1), in: textContainer!).maxX
            let start = NSPoint(
                x: textContainerOrigin.x + end + 10,
                y: textContainerOrigin.y + row.minY + layoutManager.location(forGlyphAt: last).y - 5
            )
            let number = NSAttributedString(string: "\(count)", attributes: Self.number)
            let room = bounds.maxX - textContainerInset.width - start.x - number.size().width - 7
            let length = min(16 + 120 * Double(count) / Double(most), room)
            guard length > 10 else { continue }
            drawTrail(from: start, length: length)
            number.draw(at: NSPoint(x: start.x + length + 7, y: start.y - number.size().height / 2))
        }
    }

    private func drawTrail(from start: NSPoint, length: Double) {
        let trail = NSBezierPath()
        trail.move(to: NSPoint(x: start.x, y: start.y - 2.2))
        trail.line(to: NSPoint(x: start.x + length, y: start.y - 0.5))
        trail.line(to: NSPoint(x: start.x + length, y: start.y + 0.5))
        trail.line(to: NSPoint(x: start.x, y: start.y + 2.2))
        trail.close()
        NSGradient(starting: .white.withAlphaComponent(0), ending: .white)?.draw(in: trail, angle: 0)
    }

    private func lines() -> [(line: String, range: NSRange, isHeading: Bool)] {
        let text = string as NSString
        var found: [(String, NSRange, Bool)] = []
        var followsBlank = true
        text.enumerateSubstrings(in: NSRange(location: 0, length: text.length), options: .byParagraphs) { line, _, whole, _ in
            let line = line ?? ""
            found.append((line, whole, followsBlank && !line.isEmpty && !line.hasPrefix("•")))
            followsBlank = line.isEmpty
        }
        return found
    }

    private static let heading: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: 14, weight: .semibold),
        .foregroundColor: NSColor.white,
        .paragraphStyle: paragraph(indent: 0, after: 6),
    ]

    private static let body: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: 13),
        .foregroundColor: NSColor.white.withAlphaComponent(0.84),
        .paragraphStyle: paragraph(indent: ("• " as NSString).size(withAttributes: [.font: NSFont.systemFont(ofSize: 13)]).width, after: 5),
    ]

    private static let number: [NSAttributedString.Key: Any] = [
        .font: NSFont.monospacedDigitSystemFont(ofSize: 12, weight: .medium),
        .foregroundColor: NSColor.white.withAlphaComponent(0.62),
    ]

    private static func paragraph(indent: Double, after: Double) -> NSParagraphStyle {
        let style = NSMutableParagraphStyle()
        style.headIndent = indent
        style.paragraphSpacing = after
        style.lineSpacing = 1
        return style
    }
}
