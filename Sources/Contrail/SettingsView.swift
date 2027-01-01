import ServiceManagement
import SwiftUI

struct SettingsView: View {
    @Bindable var desk: Desk

    enum Tab { case general, projects, wording }

    var body: some View {
        HStack(spacing: 0) {
            VStack(spacing: 2) {
                row(.general, "General", "gearshape")
                row(.projects, "Projects", "folder")
                row(.wording, "AI wording", "sparkles", isOff: !desk.hasGeminiKey)
                Spacer()
            }
            .padding(10)
            .frame(width: 170)
            .background(.black.opacity(0.2))
            Form {
                switch desk.settingsTab {
                case .general: GeneralPage()
                case .projects: ProjectsPage(desk: desk)
                case .wording: WordingPage(desk: desk)
                }
            }
            .formStyle(.grouped)
            .scrollContentBackground(.hidden)
        }
        .background(Color(nsColor: .windowBackgroundColor))
        .frame(width: 620, height: 460)
    }

    private func row(_ tab: Tab, _ title: String, _ symbol: String, isOff: Bool = false) -> some View {
        let isOpen = desk.settingsTab == tab
        return Button { desk.settingsTab = tab } label: {
            HStack(spacing: 8) {
                Image(systemName: symbol).frame(width: 18).accessibilityHidden(true)
                Text(title)
                Spacer(minLength: 0)
                if isOff { Text("Off").font(.system(size: 12)).foregroundStyle(.white.opacity(isOpen ? 1 : 0.62)) }
            }
            .font(.system(size: 13, weight: isOpen ? .semibold : .regular))
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .frame(height: 32)
            .background(.white.opacity(isOpen ? 0.14 : 0), in: .rect(cornerRadius: 7))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOpen ? .isSelected : [])
    }
}

private struct GeneralPage: View {
    @State private var opensAtLogin = SMAppService.mainApp.status == .enabled
    @State private var loginProblem = ""

    var body: some View {
        Section {
            Toggle("Open at login", isOn: Binding(get: { opensAtLogin }, set: setLogin))
            if !loginProblem.isEmpty { Text(loginProblem).foregroundStyle(.red) }
            ShortcutRecorder()
        }
    }

    private func setLogin(_ on: Bool) {
        loginProblem = ""
        do {
            if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
        } catch {
            log.error("Could not change the login item: \(error)")
            loginProblem = "Move \(appName) to your Applications folder, then try again."
        }
        let status = SMAppService.mainApp.status
        opensAtLogin = status == .enabled
        if on && status == .requiresApproval {
            loginProblem = "Turn on \(appName) in System Settings, under Login Items."
        }
    }
}

private struct ProjectsPage: View {
    let desk: Desk

    var body: some View {
        Section("Folders to look in") {
            ForEach(desk.folders, id: \.self) { folder in
                LabeledContent(short(folder)) {
                    Button("Remove") { desk.remove(folder) }.accessibilityLabel("Remove \(short(folder))")
                }
            }
            Button("Add folders…") { desk.chooseFolders() }
        }
        if !desk.projects.isEmpty {
            Section {
                ForEach(desk.projects, content: row)
            } header: {
                HStack {
                    Text("Projects in your update")
                    Spacer()
                    Text("Name in your update").font(.callout).foregroundStyle(.secondary).frame(width: nameWidth, alignment: .leading)
                }
            } footer: {
                Text("Untick anything you don't want to show. Add a name if your readers won't know the project by its folder name.").frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private let nameWidth: CGFloat = 170

    private func row(_ project: Project) -> some View {
        let isIncluded = !desk.leftOut.contains(project.path)
        return HStack {
            Toggle(isOn: Binding { isIncluded } set: { desk.include(project, $0) }) {
                Text(project.name).lineLimit(1).truncationMode(.middle).foregroundStyle(isIncluded ? .primary : .secondary)
            }
            .toggleStyle(.checkbox)
            .help(short(project.path))
            Spacer()
            if isIncluded {
                TextField("Name for \(project.name) in your update", text: Binding { desk.names[project.path] ?? "" } set: { desk.rename(project, to: $0) }, prompt: Text("e.g., Web app"))
                    .labelsHidden()
                    .textFieldStyle(.roundedBorder)
                    .multilineTextAlignment(.leading)
                    .frame(width: nameWidth)
            }
        }
        .frame(minHeight: 24)
    }

    private func short(_ path: String) -> String { (path as NSString).abbreviatingWithTildeInPath }
}

private struct WordingPage: View {
    @Bindable var desk: Desk
    @State private var key = ""
    @State private var keyProblem = ""
    @State private var isCheckingKey = false
    @State private var isTesting = false
    @State private var result: (worked: Bool, message: String)?

    var body: some View {
        Section {
            if desk.hasGeminiKey {
                LabeledContent("Gemini key saved") {
                    Button("Remove") { keyProblem = desk.removeGeminiKey() }.accessibilityLabel("Remove Gemini key")
                }
                Picker(selection: $desk.geminiModel) {
                    if !desk.geminiModels.contains(where: { $0.id == desk.geminiModel }) { Text(desk.geminiModel).tag(desk.geminiModel) }
                    ForEach(desk.geminiModels, id: \.id) { Text($0.title).tag($0.id) }
                } label: {
                    Text("Model")
                    Text("We recommend 3.1 Flash Lite. Others can be slower, or not free.")
                }
                .disabled(isTesting)
                LabeledContent {
                    Button(isTesting ? "Testing…" : "Test", action: test).disabled(isTesting)
                } label: {
                    Text("Check that it works")
                    Text("Sends one made-up line, not your work.")
                }
                if let result { Text(result.message).foregroundStyle(result.worked ? .white : .red).fixedSize(horizontal: false, vertical: true) }
            } else {
                SecureField("Gemini key", text: $key, prompt: Text("e.g., AIzaSyB3x9…")).onSubmit(saveKey)
                HStack {
                    Link("Get a free key", destination: URL(string: "https://aistudio.google.com/apikey")!)
                    Spacer()
                    Button(isCheckingKey ? "Checking…" : "Save", action: saveKey).disabled(trimmedKey.isEmpty || isCheckingKey)
                }
            }
            if !keyProblem.isEmpty { Text(keyProblem).foregroundStyle(.red) }
        } header: {
            Text("Clearer wording")
        } footer: {
            Text("Adds a \u{201C}Make it clearer\u{201D} button. When you click it, the words in that update go to Google, but never your code. With a free key, Google may use them to improve its products and people may read them, so don't send anything confidential. [Google's terms](https://ai.google.dev/gemini-api/terms)")
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .onChange(of: desk.geminiModel) { result = nil }
        .onChange(of: desk.hasGeminiKey) { result = nil }
        .task { keyProblem = await desk.findGeminiModels() }
    }

    private func test() {
        isTesting = true
        result = nil
        Task {
            result = await desk.testGemini()
            isTesting = false
        }
    }

    private var trimmedKey: String { key.trimmingCharacters(in: .whitespacesAndNewlines) }

    private func saveKey() {
        guard !trimmedKey.isEmpty, !isCheckingKey else { return }
        isCheckingKey = true
        keyProblem = ""
        Task {
            keyProblem = await desk.saveGeminiKey(trimmedKey)
            if keyProblem.isEmpty { key = "" }
            isCheckingKey = false
        }
    }
}

final class SettingsWindow: NSWindow {
    override func sendEvent(_ event: NSEvent) {
        if event.type == .leftMouseDown, firstResponder is NSText {
            let clicked = contentView?.superview?.hitTest(event.locationInWindow)
            if !(clicked is NSText || clicked is NSTextField) { makeFirstResponder(nil) }
        }
        super.sendEvent(event)
    }
}
