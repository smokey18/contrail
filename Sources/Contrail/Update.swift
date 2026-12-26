import Foundation

nonisolated struct Update: Equatable {
    enum Kind: Int { case new, change, fix, packages, internalWork }

    let text: String
    let kind: Kind

    init(_ message: String) {
        var text = message
            .replacing(/\s*\((?:[A-Za-z]+ )?#\d+\)/, with: "")
            .replacing("`", with: "")
            .trimmingCharacters(in: .whitespaces)
        if let ticket = text.prefixMatch(of: /\[[A-Z][A-Z0-9]+-\d+\]:?\s*|[A-Z][A-Z0-9]+-\d+:\s+/) { text.removeSubrange(ticket.range) }
        if let undone = text.wholeMatch(of: /(?:revert: +|Revert ")(.+?)"?/) {
            self.text = "Undid: \(Self(String(undone.1)).text)"
            kind = .change
            return
        }
        while let mark = text.prefixMatch(of: /(?:fixup|squash|amend)! */) { text.removeSubrange(mark.range) }

        var type: (label: String, kind: Kind)?
        var scope = ""
        if let match = text.prefixMatch(of: /([A-Za-z]+)(?:\(([^)]*)\))?!?: +/), let known = Self.types[match.1.lowercased()] {
            type = known
            scope = match.2?.lowercased() ?? ""
            text.removeSubrange(match.range)
        }

        let first = text.split(separator: " ").first?.lowercased() ?? ""
        if let release = text.wholeMatch(of: /(?i)(?:release|bump version to|version) (v?\d[\w.\-]*)/) {
            self.text = "Prepared release \(release.1)"
            kind = .change
            return
        }
        let isRoutine = type == nil || type?.kind == .internalWork
        if scope.hasPrefix("deps") || first == "bump" || isRoutine && text.contains(/(?i)\b(?:dependenc(?:y|ies)|(?:npm|composer) (?:packages?|updates?))\b/) {
            kind = .packages
        } else if text.allSatisfy(\.isASCII), !text.contains(" "), type == nil || Self.verbs[first] != nil {
            kind = .internalWork
        } else {
            kind = type?.kind ?? Self.kinds[first] ?? .change
        }
        text = Self.spelled(text)
        self.text = Self.reworded(text) ?? (Self.verbs[first] == nil ? type.map { "\($0.label): \(text)" } : nil) ?? Self.capitalized(text)
    }

    private static func reworded(_ text: String) -> String? {
        var words = text.split(separator: " ").map(String.init)
        guard words.count > 1, !joiners.contains(words[1].lowercased()) else { return nil }
        if words[0].lowercased() == "only", let verb = verbs[words[1].lowercased()], verb.hasPrefix("Now ") {
            words[0] = "Now only"
            words[1] = String(verb.dropFirst(4))
            return words.joined(separator: " ")
        }
        guard let opening = verbs[words[0].lowercased()] else { return nil }
        let isNow = opening.hasPrefix("Now ")
        words[0] = opening
        var clause = 0
        for index in words.indices.dropFirst() {
            if words[index - 1].lowercased() == "to", verbs[words[index].lowercased().trimmingCharacters(in: .punctuationCharacters)] != nil { break }
            let word = words[index].lowercased()
            guard joiners.contains(words[index - 1]) || words[index - 1].hasSuffix(","), let known = verbs[word] else { continue }
            let verb = isNow ? known : simplePast[word] ?? known
            let next = words.dropFirst(index + 1).prefix(2).map { $0.lowercased() }
            guard index - clause > 2, next.count == 2, verbs[next[0]] == nil, !joiners.contains(next[0]),
                  !oftenNouns.contains(word) || articles.contains(next[0]), verb.hasPrefix("Now ") == isNow
            else { return nil }
            words[index] = isNow ? String(verb.dropFirst(4)) : verb.lowercased()
            clause = index
        }
        return words.joined(separator: " ")
    }

    private static let spellings = [
        "2fa": "2FA", "android": "Android", "api": "API", "apple": "Apple", "csv": "CSV", "english": "English", "faq": "FAQ", "github": "GitHub",
        "google": "Google", "ios": "iOS", "ipad": "iPad", "iphone": "iPhone", "macos": "macOS", "pdf": "PDF", "pwa": "PWA",
        "qr": "QR", "sms": "SMS", "stripe": "Stripe", "url": "URL", "webp": "WebP",
    ]

    private static let simplePast = [
        "ask": "Asked", "hide": "Hid", "keep": "Kept", "let": "Let", "respect": "Respected", "send": "Sent",
        "show": "Showed", "skip": "Skipped", "tell": "Told", "use": "Used",
    ]

    private static let joiners: Set = ["and", "or", "then", "&"]
    private static let articles: Set = ["a", "an", "the", "its", "their"]
    private static let oftenNouns: Set = [
        "block", "change", "close", "count", "display", "fill", "import", "limit", "link", "move", "name", "open", "polish",
        "release", "set", "show", "split", "start", "support", "switch", "track", "update", "upgrade",
    ]

    private static func spelled(_ text: String) -> String {
        text.replacing(/[A-Za-z0-9]+/) { spellings[$0.output.lowercased()] ?? String($0.output) }
    }

    private static func capitalized(_ text: String) -> String {
        guard let first = text.split(separator: " ").first, first == first.lowercased() else { return text }
        return text.prefix(1).uppercased() + text.dropFirst()
    }

    private static let types: [String: (label: String, kind: Kind)] = [
        "feat": ("Added", .new), "feature": ("Added", .new),
        "fix": ("Fixed", .fix), "bugfix": ("Fixed", .fix), "hotfix": ("Fixed", .fix),
        "perf": ("Made faster", .change),
        "docs": ("Documentation", .internalWork), "doc": ("Documentation", .internalWork),
        "refactor": ("Tidied up", .internalWork), "style": ("Styling", .internalWork),
        "test": ("Tests", .internalWork), "tests": ("Tests", .internalWork),
        "chore": ("Upkeep", .internalWork), "build": ("Build", .internalWork), "ci": ("Build", .internalWork),
    ]

    private static let kinds: [String: Kind] = [
        "add": .new, "create": .new, "implement": .new, "introduce": .new,
        "fix": .fix, "correct": .fix, "resolve": .fix, "refactor": .internalWork,
    ]

    private static let verbs = [
        "accept": "Now accepts", "add": "Added", "adjust": "Adjusted", "allow": "Now allows", "apply": "Applied",
        "ask": "Now asks", "avoid": "Avoided", "block": "Now blocks", "bump": "Updated", "change": "Changed",
        "clarify": "Clarified", "clean": "Cleaned", "close": "Now closes", "convert": "Converted",
        "correct": "Corrected", "count": "Now counts", "create": "Created", "decide": "Decided", "delete": "Deleted",
        "disable": "Disabled", "display": "Now displays", "drop": "Dropped", "enable": "Enabled", "ensure": "Ensured",
        "expand": "Expanded", "extend": "Extended", "extract": "Extracted", "fill": "Now fills", "fix": "Fixed",
        "give": "Gave", "guard": "Protected", "handle": "Handled", "hide": "Now hides", "ignore": "Now ignores",
        "implement": "Implemented", "import": "Now imports", "improve": "Improved", "increase": "Increased",
        "install": "Installed", "integrate": "Integrated", "introduce": "Introduced", "invite": "Invited",
        "keep": "Now keeps", "let": "Now lets", "limit": "Limited", "link": "Linked", "make": "Made", "merge": "Merged",
        "migrate": "Migrated", "move": "Moved", "name": "Now names", "open": "Now opens", "optimise": "Optimised",
        "optimize": "Optimized", "polish": "Polished", "prevent": "Prevented", "redesign": "Redesigned",
        "reduce": "Reduced", "refactor": "Refactored", "refine": "Refined", "release": "Released", "remove": "Removed",
        "rename": "Renamed", "reorganise": "Reorganised", "reorganize": "Reorganized", "replace": "Replaced",
        "require": "Now requires", "resolve": "Resolved", "respect": "Now respects", "restore": "Restored",
        "revert": "Reverted", "reword": "Reworded", "rewrite": "Rewrote", "say": "Now says", "send": "Now sends",
        "serve": "Now serves", "set": "Set", "show": "Now shows", "simplify": "Simplified", "skip": "Now skips",
        "speed": "Sped", "split": "Split", "start": "Now starts", "stop": "Stopped", "suggest": "Now suggests",
        "support": "Now supports", "switch": "Switched", "tell": "Now tells", "tidy": "Tidied", "track": "Now tracks",
        "tweak": "Tweaked", "update": "Updated", "upgrade": "Upgraded", "use": "Now uses", "verify": "Verified",
        "warn": "Now warns", "write": "Wrote",
    ]
}
