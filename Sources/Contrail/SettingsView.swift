import ServiceManagement
import SwiftUI

struct SettingsView: View {
    let desk: Desk
    @State private var opensAtLogin = SMAppService.mainApp.status == .enabled
    @State private var loginProblem = ""

    var body: some View {
        Form {
            Section {
                Toggle("Open at login", isOn: Binding(get: { opensAtLogin }, set: setLogin))
                if !loginProblem.isEmpty { Text(loginProblem).foregroundStyle(.red) }
                ShortcutRecorder()
            }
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
                    ForEach(desk.projects) { project in
                        Toggle(isOn: Binding { !desk.leftOut.contains(project.path) } set: { desk.include(project, $0) }) {
                            Text(project.name)
                            Text(short(project.path))
                        }
                    }
                } header: {
                    Text("Projects in your update")
                } footer: {
                    Text("Switch off anything you don't want to show.").frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .formStyle(.grouped)
        .frame(width: 440, height: 520)
    }

    private func short(_ path: String) -> String { (path as NSString).abbreviatingWithTildeInPath }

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
