import Foundation

nonisolated enum Wording {
    static func plain(_ message: String) -> String {
        var text = message.trimmingCharacters(in: .whitespaces)
        while let mark = text.prefixMatch(of: /(?:fixup|squash|amend)! */) { text.removeSubrange(mark.range) }

        var label: String?
        if let match = text.prefixMatch(of: /([A-Za-z]+)(?:\([^)]*\))?!?: +/), let known = labels[match.1.lowercased()] {
            label = known
            text.removeSubrange(match.range)
        }
        if let past = pastTense(text) { return past }
        if let label { return "\(label): \(text)" }
        return capitalized(text)
    }

    private static func pastTense(_ text: String) -> String? {
        let words = text.split(separator: " ", maxSplits: 1)
        guard words.count == 2, let past = verbs[words[0].lowercased()], !hasSecondVerb(words[1]) else { return nil }
        return "\(past) \(words[1])"
    }

    private static func hasSecondVerb(_ text: Substring) -> Bool {
        let words = text.lowercased().split(separator: " ")
        return zip(words, words.dropFirst()).contains { ["and", "then", "&"].contains($0) && verbs[String($1)] != nil }
    }

    private static func capitalized(_ text: String) -> String {
        guard let first = text.split(separator: " ").first, first == first.lowercased() else { return text }
        return text.prefix(1).uppercased() + text.dropFirst()
    }

    private static let labels = [
        "feat": "Added", "feature": "Added", "fix": "Fixed", "bugfix": "Fixed", "hotfix": "Fixed",
        "docs": "Documentation", "doc": "Documentation", "refactor": "Tidied up", "perf": "Made faster",
        "test": "Tests", "tests": "Tests", "style": "Styling", "chore": "Upkeep", "build": "Build",
        "ci": "Build", "revert": "Undid",
    ]

    private static let verbs = [
        "add": "Added", "adjust": "Adjusted", "allow": "Allowed", "apply": "Applied", "avoid": "Avoided",
        "bump": "Updated", "change": "Changed", "clarify": "Clarified", "clean": "Cleaned", "convert": "Converted",
        "correct": "Corrected", "create": "Created", "decide": "Decided", "delete": "Deleted", "disable": "Disabled", "drop": "Dropped",
        "enable": "Enabled", "ensure": "Ensured", "expand": "Expanded", "extend": "Extended", "extract": "Extracted",
        "fix": "Fixed", "handle": "Handled", "hide": "Hid", "implement": "Implemented", "improve": "Improved",
        "increase": "Increased", "install": "Installed", "integrate": "Integrated", "introduce": "Introduced",
        "keep": "Kept", "make": "Made", "merge": "Merged", "migrate": "Migrated", "move": "Moved",
        "optimise": "Optimised", "optimize": "Optimized", "polish": "Polished", "prevent": "Prevented",
        "reduce": "Reduced", "refactor": "Refactored", "refine": "Refined", "release": "Released",
        "remove": "Removed", "rename": "Renamed", "reorganise": "Reorganised", "reorganize": "Reorganized",
        "replace": "Replaced", "resolve": "Resolved", "restore": "Restored", "revert": "Reverted",
        "rewrite": "Rewrote", "set": "Set", "simplify": "Simplified", "speed": "Sped", "split": "Split", "stop": "Stopped",
        "switch": "Switched", "tidy": "Tidied", "tweak": "Tweaked", "update": "Updated", "upgrade": "Upgraded",
        "use": "Used", "write": "Wrote",
    ]
}
