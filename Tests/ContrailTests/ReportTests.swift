import Foundation
import Testing
@testable import Contrail

struct ReportTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/London")!
        calendar.firstWeekday = 1
        return calendar
    }()

    private func date(_ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 11, day: day, hour: hour, minute: minute))!
    }

    private func report(_ selection: Selection, now: Date, _ commits: [Commit]) -> Report {
        let project = Project(path: "/shifts", name: "Shifts")
        return Report(selection, histories: [History(project: project, commits: commits)], now: now, calendar: calendar)
    }

    private func histories(_ commits: [Commit]) -> [History] {
        [History(project: Project(path: "/shifts", name: "Shifts"), commits: commits)]
    }

    @Test func `on Monday the last working day is Friday`() {
        let commits = [Commit(written: date(20, 23, 59), message: "add a"), Commit(written: date(23, 9), message: "add b")]
        #expect(Day.lastWorked(histories: histories(commits), now: date(23, 10), calendar: calendar) == date(20, 0))
        #expect(report(.day(date(20, 0)), now: date(23, 10), commits).text == "Shifts\n• Added a")
    }

    @Test func `the row ends today and counts each day`() {
        let commits = [Commit(written: date(16, 23, 59), message: "add a"), Commit(written: date(17, 0), message: "add b"), Commit(written: date(23, 9), message: "add c")]
        let days = Day.lastSeven(histories: histories(commits), now: date(23, 10), calendar: calendar)
        #expect(days.map(\.updates) == [1, 0, 0, 0, 0, 0, 1])
        #expect(days.last?.start == date(23, 0))
    }

    @Test func `today starts at midnight`() {
        let commits = [Commit(written: date(22, 23, 59), message: "add a"), Commit(written: date(23, 0), message: "add b")]
        #expect(report(.day(date(23, 0)), now: date(23, 10), commits).text == "Shifts\n• Added b")
    }

    @Test func `this week leaves out last week`() {
        let commits = [Commit(written: date(22, 23, 59), message: "add a"), Commit(written: date(23, 0), message: "add b")]
        #expect(report(.week, now: date(27, 10), commits).text == "Shifts\n• Added b")
    }

    @Test func `on Sunday this week still starts on Monday`() {
        let commits = [Commit(written: date(22, 23, 59), message: "add a"), Commit(written: date(28, 9), message: "add b")]
        #expect(report(.week, now: date(29, 10), commits).text == "Shifts\n• Added b")
    }

    @Test func `the same message shows once, in the order it was written`() {
        let commits = [
            Commit(written: date(23, 9), message: "add b"), Commit(written: date(23, 8), message: "add a"),
            Commit(written: date(23, 7), message: "add b"),
        ]
        #expect(report(.day(date(23, 0)), now: date(23, 10), commits).text == "Shifts\n• Added b\n• Added a")
    }

    @Test func `new work comes first and behind the scenes work is summed up`() {
        let messages = ["fix: correct the price", "test: cover the price", "chore(deps): update laravel", "refactor: tidy up the price", "feat: add gift cards"]
        let commits = messages.enumerated().map { Commit(written: date(23, 8, $0.offset), message: $0.element) }
        let report = report(.day(date(23, 0)), now: date(23, 10), commits)
        #expect(report.text == "Shifts\n• Added gift cards\n• Corrected the price\n• Updated packages\n• Made 2 small behind-the-scenes changes")
        #expect(report.updates == 5)
    }

    @Test func `projects with the same friendly name become one`() {
        let histories = ["/site", "/server"].map {
            History(project: Project(path: $0, name: "Web app"), commits: [Commit(written: date(23, 9), message: "add \($0.dropFirst()) page")])
        }
        let report = Report(.day(date(23, 0)), histories: histories, now: date(23, 10), calendar: calendar)
        #expect(report.entries.map(\.updates) == [2])
    }

    @Test func `there is no last working day without earlier commits`() {
        #expect(Day.lastWorked(histories: histories([Commit(written: date(23, 9), message: "add a")]), now: date(23, 10), calendar: calendar) == nil)
    }

    @Test func `only my own commits are read`() {
        let output = """
        Me@work.com\u{1f}Me\u{1f}1700000000\u{1f}add a\0notme@work.com\u{1f}Me\u{1f}1700000000\u{1f}add b\0\
        1+me@users.noreply.github.com\u{1f}Me\u{1f}1700000000\u{1f}add c\0\
        2+you@users.noreply.github.com\u{1f}You\u{1f}1700000000\u{1f}add d\0
        """
        #expect(Git.parse(output, email: "me@work.com", name: "Me").map(\.message) == ["add a", "add c"])
    }
}
