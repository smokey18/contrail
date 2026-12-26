import AppKit
import Observation

@Observable final class Desk {
    struct Draft {
        let start: Date
        let original: String
        var text: String
    }

    enum Problem { case noFolders, noGit, noProjects, allLeftOut }

    var selection = Selection.day(Calendar.current.startOfDay(for: Date()))
    private(set) var days = Day.lastSeven(histories: [], now: Date())
    private(set) var lastWorked: Date?
    private(set) var folders = Settings.folders
    private(set) var leftOut = Settings.leftOut
    private(set) var names = Settings.names
    private(set) var projects: [Project] = []
    private(set) var unreadable: [String] = []
    private(set) var isLooking = false
    private var hasGit = true
    private var histories: [History] = []
    private var now = Date()
    private var drafts: [Selection: Draft] = [:]
    @ObservationIgnored private var search: Task<Void, Never>?

    var today: Selection { .day(Calendar.current.startOfDay(for: now)) }

    var report: Report { Report(selection, histories: histories.map(named), now: now) }

    var problem: Problem? {
        if folders.isEmpty { return .noFolders }
        if isLooking && projects.isEmpty { return nil }
        if !hasGit { return .noGit }
        if projects.isEmpty { return .noProjects }
        return projects.allSatisfy { leftOut.contains($0.path) } ? .allLeftOut : nil
    }

    func draft(for report: Report) -> Draft? {
        drafts[selection].flatMap { $0.start == report.dates.lowerBound ? $0 : nil }
    }

    func edit(_ text: String, of report: Report) {
        let original = draft(for: report)?.original ?? report.text
        drafts[selection] = text == report.text ? nil : Draft(start: report.dates.lowerBound, original: original, text: text)
    }

    func startOver() { drafts[selection] = nil }

    func look() {
        search?.cancel()
        let previous = now
        now = Date()
        if !Calendar.current.isDate(previous, inSameDayAs: now) {
            selection = today
            tally()
        }
        isLooking = true
        search = Task { [folders, leftOut, now] in
            let found = await Self.findings(folders: folders, leftOut: leftOut, now: now)
            guard !Task.isCancelled else { return }
            hasGit = found.hasGit
            projects = found.projects
            histories = found.histories
            unreadable = found.unreadable
            tally()
            isLooking = false
        }
    }

    func add(_ urls: [URL]) {
        for path in urls.map(\.path) where !folders.contains(path) { folders.append(path) }
        saveFolders()
    }

    func remove(_ folder: String) {
        folders.removeAll { $0 == folder }
        saveFolders()
    }

    func include(_ project: Project, _ included: Bool) {
        if included { leftOut.remove(project.path) } else { leftOut.insert(project.path) }
        Settings.leftOut = leftOut
        look()
    }

    func chooseFolders(then done: @escaping () -> Void = {}) {
        let picker = NSOpenPanel()
        picker.canChooseFiles = false
        picker.canChooseDirectories = true
        picker.allowsMultipleSelection = true
        picker.prompt = "Look here"
        picker.message = "Choose the folders where you keep your projects."
        NSApp.activate(ignoringOtherApps: true)
        picker.begin { [weak self] answer in
            if answer == .OK { self?.add(picker.urls) }
            done()
        }
    }

    private func tally() {
        days = Day.lastSeven(histories: histories.map(named), now: now)
        lastWorked = Day.lastWorked(histories: histories, now: now)
    }

    func rename(_ project: Project, to name: String) {
        names[project.path] = name.isEmpty ? nil : name
        Settings.names = names
        tally()
    }

    private func named(_ history: History) -> History {
        let name = names[history.project.path]?.trimmingCharacters(in: .whitespaces) ?? ""
        guard !name.isEmpty else { return history }
        return History(project: Project(path: history.project.path, name: name), commits: history.commits)
    }

    private func saveFolders() {
        Settings.folders = folders
        look()
    }

    private struct Findings: Sendable {
        var hasGit = true
        var projects: [Project] = []
        var histories: [History] = []
        var unreadable: [String] = []
    }

    @concurrent nonisolated private static func findings(folders: [String], leftOut: Set<String>, now: Date) async -> Findings {
        guard !folders.isEmpty else { return Findings() }
        guard let git = Git() else { return Findings(hasGit: false) }
        let projects = ProjectFinder.projects(in: folders)
        var waiting = projects.filter { !leftOut.contains($0.path) }.makeIterator()
        var findings = Findings(projects: projects)
        await withTaskGroup(of: (Project, [Commit]?).self) { group in
            func readNext() {
                guard !Task.isCancelled, let project = waiting.next() else { return }
                group.addTask { (project, git.commits(in: project, now: now)) }
            }
            for _ in 0..<4 { readNext() }
            for await (project, commits) in group {
                if let commits {
                    findings.histories.append(History(project: project, commits: commits))
                } else {
                    findings.unreadable.append(project.name)
                }
                readNext()
            }
        }
        findings.unreadable.sort()
        return findings
    }
}
