import SwiftUI

struct UpdateView: View {
    @Bindable var desk: Desk
    let chooseFolders: () -> Void
    let openSettings: () -> Void
    let resize: (Double) -> Void
    @State private var copied: String?

    var body: some View {
        let report = desk.report
        let draft = desk.draft(for: report)
        VStack(alignment: .leading, spacing: 0) {
            if let problem = desk.problem {
                message(problem.title, problem.detail)
                    .padding(.top, 24)
            } else {
                WeekRow(days: desk.days, lit: report.dates) { desk.selection = .day($0.start) }
                    .padding(.horizontal, 12)
                    .padding(.top, 16)
                heading(report)
                    .padding(.horizontal, 22)
                    .padding(.top, 18)
                if report.entries.isEmpty && draft == nil {
                    Text(nothing)
                        .foregroundStyle(.white.opacity(0.66))
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 22)
                        .padding(.top, 6)
                } else {
                    UpdateEditor(text: Binding { draft?.text ?? report.text } set: { desk.edit($0, of: report) }, entries: report.entries)
                        .id(desk.selection)
                        .mask {
                            VStack(spacing: 0) {
                                Color.black
                                LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom).frame(height: 18)
                            }
                        }
                }
            }
            footer(report, draft)
                .padding(.leading, 16)
                .padding(.trailing, 22)
                .padding(.top, 14)
                .padding(.bottom, 16)
        }
        .font(.system(size: 13))
        .foregroundStyle(.white)
        .frame(width: UpdatePanel.width, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
        .onGeometryChange(for: Double.self) { $0.size.height } action: { resize($0) }
        .frame(maxHeight: .infinity, alignment: .top)
        .background(LinearGradient(
            colors: [.night, Color(red: 0.12, green: 0.035, blue: 0.095), Color(red: 0.22, green: 0.05, blue: 0.10)],
            startPoint: .top, endPoint: .bottom
        ))
    }

    private func heading(_ report: Report) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(title).font(.system(size: 20, weight: .bold))
            Text(dateLabel(report)).foregroundStyle(.white.opacity(0.62)).lineLimit(1)
            Spacer(minLength: 8)
            Button(desk.selection == .week ? "Today" : "This week") {
                desk.selection = desk.selection == .week ? desk.today : .week
            }
            .buttonStyle(PillButton(isMain: false))
        }
        .accessibilityElement(children: .contain)
    }

    private func footer(_ report: Report, _ draft: Desk.Draft?) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            if desk.problem == nil, !desk.unreadable.isEmpty {
                Text("Could not read \(desk.unreadable.formatted()).").foregroundStyle(Color.amber).padding(.leading, 6)
            }
            if let draft, draft.original != report.text {
                Text("Your update changed since you edited this. Start over to see the latest.")
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.leading, 6)
            }
            if desk.problem == nil, desk.hasGeminiKey, !report.entries.isEmpty || draft != nil {
                rewriter(report, draft).padding(.leading, 6)
            }
            HStack(spacing: 6) {
                Button("Settings", systemImage: "gearshape", action: openSettings)
                    .labelStyle(.iconOnly)
                    .buttonStyle(.plain)
                    .frame(width: 28, height: 28)
                    .contentShape(.rect)
                    .help("Settings")
                if desk.problem == nil, report.updates > 0 {
                    ViewThatFits(in: .horizontal) {
                        Text(summary(report)).lineLimit(1)
                        Text(count(report)).lineLimit(1)
                    }
                    .font(.system(size: 12))
                    .help(summary(report))
                    .accessibilityElement()
                    .accessibilityLabel(summary(report))
                }
                Spacer(minLength: 0)
                action(report, draft)
            }
            .foregroundStyle(.white.opacity(0.66))
        }
    }

    @ViewBuilder private func rewriter(_ report: Report, _ draft: Desk.Draft?) -> some View {
        if desk.isRewriting {
            HStack(spacing: 8) {
                ProgressView().controlSize(.small)
                Text("Making it clearer…")
                Spacer()
                Button("Stop") { desk.stopRewriting() }.buttonStyle(PillButton(isMain: false))
            }
        } else if draft?.isClearer == true {
            Text("Rewritten by AI. Check it before you copy it.").foregroundStyle(.white.opacity(0.66))
        } else {
            VStack(alignment: .leading, spacing: 8) {
                if !desk.rewriteProblem.isEmpty {
                    Text(desk.rewriteProblem).foregroundStyle(Color.amber).fixedSize(horizontal: false, vertical: true)
                }
                Button("Make it clearer") { desk.makeClearer(report) }
                    .buttonStyle(PillButton(isMain: false))
                    .help("Sends the text of this update to Google Gemini")
            }
        }
    }

    @ViewBuilder private func action(_ report: Report, _ draft: Desk.Draft?) -> some View {
        if let problem = desk.problem {
            Button(problem.button) { solve(problem) }.buttonStyle(PillButton(isMain: true))
        } else if !report.entries.isEmpty || draft != nil {
            let text = draft?.text ?? report.text
            if draft != nil {
                Button("Start over") { desk.startOver() }.buttonStyle(PillButton(isMain: false, isLarge: true))
            }
            Button { copy(text) } label: {
                Text("Copied").hidden().overlay { Text(copied == text ? "Copied" : "Copy") }
            }
                .buttonStyle(PillButton(isMain: true))
                .keyboardShortcut(.return, modifiers: .command)
                .help("Command and Return")
                .disabled(text.isEmpty)
        } else if let day = desk.lastWorked, desk.selection == desk.today {
            Button("See \(name(day, midSentence: true))") { desk.selection = .day(day) }.buttonStyle(PillButton(isMain: true))
        }
    }

    private func message(_ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.system(size: 17, weight: .bold))
            Text(detail).foregroundStyle(.white.opacity(0.66)).fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 22)
    }

    private func solve(_ problem: Desk.Problem) {
        switch problem {
        case .noFolders, .noProjects: chooseFolders()
        case .noGit: desk.look()
        case .allLeftOut:
            desk.settingsTab = .projects
            openSettings()
        }
    }

    private var title: String {
        switch desk.selection {
        case .week: "This week"
        case .day(let day): name(day, midSentence: false)
        }
    }

    private func name(_ day: Date, midSentence: Bool) -> String {
        if Calendar.current.isDateInToday(day) { return midSentence ? "today" : "Today" }
        if Calendar.current.isDateInYesterday(day) { return midSentence ? "yesterday" : "Yesterday" }
        if desk.days.contains(where: { $0.start == day }) { return day.formatted(.dateTime.weekday(.wide)) }
        return midSentence ? day.formatted(.dateTime.day().month(.wide)) : day.formatted(.dateTime.weekday(.wide))
    }

    private func dateLabel(_ report: Report) -> String {
        let start = report.dates.lowerBound.formatted(.dateTime.day().month(.wide))
        guard desk.selection == .week, !Calendar.current.isDateInToday(report.dates.lowerBound) else { return start }
        return "since \(start)"
    }

    private var nothing: String {
        if desk.isLooking && desk.projects.isEmpty { return "Looking through your projects…" }
        if desk.selection == desk.today, desk.lastWorked == nil {
            return "No commits in the last \(Git.daysRead) days. \(appName) only shows commits made with the email in each project's git settings."
        }
        if desk.selection == desk.today { return "Nothing yet. Your first commit brings the sun up." }
        return desk.selection == .week ? "No commits yet this week." : "No commits on this day."
    }

    private func summary(_ report: Report) -> String {
        let projects = report.entries.count
        return "\(count(report)) from \(projects) \(projects == 1 ? "project" : "projects")"
    }

    private func count(_ report: Report) -> String { "\(report.updates) \(report.updates == 1 ? "update" : "updates")" }

    private func copy(_ text: String) {
        NSPasteboard.general.clearContents()
        guard NSPasteboard.general.setString(text, forType: .string) else { return }
        copied = text
        Task {
            try? await Task.sleep(for: .seconds(2))
            copied = nil
        }
    }
}

private extension Desk.Problem {
    var title: String {
        switch self {
        case .noFolders: "Where do you keep your projects?"
        case .noGit: "Git isn't installed"
        case .noProjects: "No projects found"
        case .allLeftOut: "Every project is switched off"
        }
    }

    var detail: String {
        switch self {
        case .noFolders: "Choose a folder, such as Sites or Code. \(appName) finds the projects inside and only ever reads them."
        case .noGit: "Open Terminal, type xcode-select --install and press Return. Then try again."
        case .noProjects: "None of your chosen folders has a project that uses git. Try another folder."
        case .allLeftOut: "Switch on at least one in Settings to see your work here."
        }
    }

    var button: String {
        switch self {
        case .noFolders, .noProjects: "Choose folders"
        case .noGit: "Try again"
        case .allLeftOut: "Open Settings"
        }
    }
}

private struct PillButton: ButtonStyle {
    let isMain: Bool
    var isLarge = false
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        let isLarge = isMain || isLarge
        configuration.label
            .font(.system(size: isLarge ? 13 : 12, weight: .semibold))
            .lineLimit(1)
            .fixedSize()
            .foregroundStyle(isMain ? Color.night : .white.opacity(0.9))
            .padding(.horizontal, isLarge ? 16 : 11)
            .frame(height: isLarge ? 30 : 24)
            .background(isMain ? Color.amber : .white.opacity(0.12), in: .capsule)
            .contentShape(.capsule)
            .opacity(isEnabled ? configuration.isPressed ? 0.85 : 1 : 0.4)
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.96 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}
