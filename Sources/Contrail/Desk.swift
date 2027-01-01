import AppKit
import Observation

@Observable final class Desk {
    struct Draft {
        let start: Date
        let original: String
        var text: String
        var isClearer = false
        var typed: String?
    }

    enum Problem { case noFolders, noGit, noProjects, allLeftOut }

    var selection = Selection.day(Calendar.current.startOfDay(for: Date()))
    var settingsTab = SettingsView.Tab.general
    private(set) var days = Day.lastSeven(histories: [], now: Date())
    private(set) var lastWorked: Date?
    private(set) var folders = Settings.folders
    private(set) var leftOut = Settings.leftOut
    private(set) var names = Settings.names
    private(set) var projects: [Project] = []
    private(set) var unreadable: [String] = []
    private(set) var isLooking = false
    private(set) var hasGeminiKey = GeminiKey.exists
    private(set) var geminiModels: [Gemini.Model] = []
    var geminiModel = Settings.geminiModel {
        didSet { Settings.geminiModel = geminiModel }
    }
    private(set) var isRewriting = false
    private(set) var rewriteProblem = ""
    private var hasGit = true
    private var histories: [History] = []
    private var now = Date()
    private var drafts: [Selection: Draft] = [:]
    @ObservationIgnored private var search: Task<Void, Never>?
    @ObservationIgnored private var rewriting: Task<Void, Never>?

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
        let before = draft(for: report)
        drafts[selection] = text == report.text ? nil : Draft(
            start: report.dates.lowerBound, original: before?.original ?? report.text, text: text, typed: before?.typed
        )
    }

    func startOver() {
        drafts[selection] = drafts[selection].flatMap { draft in
            draft.typed.map { Draft(start: draft.start, original: draft.original, text: $0) }
        }
    }

    func makeClearer(_ report: Report) {
        let selection = selection
        let before = draft(for: report)
        let text = before?.text ?? report.text
        let current = drafts[selection]?.text
        isRewriting = true
        rewriteProblem = ""
        rewriting = Task {
            defer { isRewriting = false }
            guard let key = await GeminiKey.read() else {
                rewriteProblem = Self.unreadableKey
                return
            }
            do {
                let clearer = try await Gemini.rewrite(text, key: key, model: geminiModel)
                guard !Task.isCancelled, drafts[selection]?.text == current else { return }
                guard clearer != text else {
                    rewriteProblem = "This update is already clear. Nothing was changed."
                    return
                }
                drafts[selection] = Draft(
                    start: report.dates.lowerBound, original: before?.original ?? report.text, text: clearer, isClearer: true, typed: before?.text
                )
            } catch {
                guard !Task.isCancelled else { return }
                rewriteProblem = Self.explain(error)
            }
        }
    }

    func stopRewriting() { rewriting?.cancel() }

    func saveGeminiKey(_ key: String) async -> String {
        do {
            geminiModels = try await Gemini.models(key: key)
        } catch {
            return Self.explain(error)
        }
        hasGeminiKey = GeminiKey.save(key)
        return hasGeminiKey ? "" : "Your Mac couldn't save the key. Try again."
    }

    func removeGeminiKey() -> String {
        guard GeminiKey.delete() else { return "Your Mac couldn't remove the key. Try again." }
        hasGeminiKey = false
        geminiModels = []
        return ""
    }

    func findGeminiModels() async -> String {
        guard hasGeminiKey, geminiModels.isEmpty else { return "" }
        guard let key = await GeminiKey.read() else { return Self.unreadableKey }
        do {
            geminiModels = try await Gemini.models(key: key)
            return ""
        } catch {
            return Self.explain(error)
        }
    }

    func testGemini() async -> (worked: Bool, message: String) {
        guard let key = await GeminiKey.read() else { return (false, Self.unreadableKey) }
        do {
            let answer = try await Gemini.rewrite("• Added: search cakes by allergen", key: key, model: geminiModel)
            return (true, "It works. \u{201C}Added: search cakes by allergen\u{201D} became \u{201C}\(answer.dropFirst(2))\u{201D}.")
        } catch {
            return (false, Self.explain(error))
        }
    }

    private static let unreadableKey = "Your Gemini key couldn't be read. Remove it in Settings, then add it again."

    private static func explain(_ error: any Error) -> String {
        log.error("Gemini did not answer: \(error)")
        return switch error {
        case Gemini.Problem.key: "Google didn't accept this Gemini key. Make sure you copied all of it."
        case Gemini.Problem.limit: "You've reached Google's limit for now. Try again later."
        case Gemini.Problem.notFree: "This model isn't free with your key. Pick another one in Settings."
        case Gemini.Problem.unavailable: "Your key can't use this model. Pick another one in Settings."
        case URLError.timedOut: "This model took too long. Try again, or pick another one in Settings."
        case Gemini.Problem.busy: "Google is busy right now. Try again in a minute."
        case is URLError: "Couldn't reach Google. Check your internet."
        default: "That didn't work. Try again."
        }
    }

    func look() {
        search?.cancel()
        let previous = now
        now = Date()
        if !Calendar.current.isDate(previous, inSameDayAs: now) {
            selection = today
            tally()
        }
        isLooking = true
        rewriteProblem = ""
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
