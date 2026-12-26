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
        var id: String { project.id }
    }

    let dates: Range<Date>
    let entries: [Entry]

    init(_ selection: Selection, histories: [History], now: Date, calendar: Calendar = .current) {
        let dates = selection.dates(now: now, calendar: calendar)
        self.dates = dates
        entries = histories.compactMap { history in
            var seen = Set<String>()
            let lines = history.commits
                .filter { dates.contains($0.written) }
                .sorted { $0.written < $1.written }
                .map { Wording.plain($0.message) }
                .filter { seen.insert($0.lowercased()).inserted }
            return lines.isEmpty ? nil : Entry(project: history.project, lines: lines)
        }
        .sorted { ($1.lines.count, $0.project.name) < ($0.lines.count, $1.project.name) }
    }

    var updates: Int { entries.map(\.lines.count).reduce(0, +) }

    var text: String {
        entries
            .map { ([$0.project.name] + $0.lines.map { "• \($0)" }).joined(separator: "\n") }
            .joined(separator: "\n\n")
    }
}
