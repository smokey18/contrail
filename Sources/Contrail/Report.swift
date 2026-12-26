import Foundation

nonisolated struct Project: Hashable, Identifiable, Sendable {
    let path: String
    var name: String
    var id: String { path }
}

nonisolated struct Commit: Equatable, Sendable {
    let written: Date
    let message: String
}

nonisolated struct History: Sendable {
    let project: Project
    let commits: [Commit]
}

nonisolated enum Selection: Hashable {
    case day(Date), week

    func dates(now: Date, calendar: Calendar) -> Range<Date> {
        switch self {
        case .day(let day):
            let start = calendar.startOfDay(for: day)
            return start..<calendar.date(byAdding: .day, value: 1, to: start)!
        case .week:
            var workCalendar = calendar
            workCalendar.firstWeekday = 2
            let start = workCalendar.dateInterval(of: .weekOfYear, for: now)!.start
            return start..<Selection.day(now).dates(now: now, calendar: calendar).upperBound
        }
    }
}

nonisolated struct Day: Equatable, Identifiable {
    let start: Date
    let updates: Int
    var id: Date { start }

    static func lastSeven(histories: [History], now: Date, calendar: Calendar = .current) -> [Day] {
        let today = calendar.startOfDay(for: now)
        return (-6...0).map { offset in
            let start = calendar.date(byAdding: .day, value: offset, to: today)!
            return Day(start: start, updates: Report(.day(start), histories: histories, now: now, calendar: calendar).updates)
        }
    }

    static func lastWorked(histories: [History], now: Date, calendar: Calendar = .current) -> Date? {
        let today = calendar.startOfDay(for: now)
        return histories.flatMap(\.commits).map(\.written).filter { $0 < today }.max().map(calendar.startOfDay)
    }
}

nonisolated struct Report {
    struct Entry: Identifiable {
        let project: Project
        let lines: [String]
        let updates: Int
        var id: String { project.id }
    }

    let dates: Range<Date>
    let entries: [Entry]

    init(_ selection: Selection, histories: [History], now: Date, calendar: Calendar = .current) {
        let dates = selection.dates(now: now, calendar: calendar)
        self.dates = dates
        entries = Dictionary(grouping: histories, by: \.project.name).values.compactMap { sameName in
            var seen = Set<String>()
            let updates = sameName.flatMap(\.commits)
                .filter { dates.contains($0.written) }
                .sorted { $0.written < $1.written }
                .map { Update($0.message) }
                .filter { seen.insert($0.text.lowercased()).inserted }
            return updates.isEmpty ? nil : Entry(project: sameName[0].project, lines: Self.lines(updates), updates: updates.count)
        }
        .sorted { ($1.updates, $0.project.name) < ($0.updates, $1.project.name) }
    }

    var updates: Int { entries.map(\.updates).reduce(0, +) }

    var text: String {
        entries
            .map { ([$0.project.name] + $0.lines.map { "• \($0)" }).joined(separator: "\n") }
            .joined(separator: "\n\n")
    }

    private static func lines(_ updates: [Update]) -> [String] {
        func texts(_ kinds: Update.Kind...) -> [String] {
            kinds.flatMap { kind in updates.filter { $0.kind == kind }.map(\.text) }
        }
        let main = texts(.new, .change, .fix)
        let packages = updates.contains { $0.kind == .packages } ? ["Updated packages"] : []
        let internalWork = texts(.internalWork)
        guard !main.isEmpty, !internalWork.isEmpty else { return main + packages + internalWork }
        let changes = internalWork.count == 1 ? "a small behind-the-scenes change" : "\(internalWork.count) small behind-the-scenes changes"
        return main + packages + ["Made \(changes)"]
    }
}
