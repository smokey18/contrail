import Foundation

nonisolated enum ProjectFinder {
    private static let deepest = 5
    private static let skipped: Set = [
        "node_modules", "vendor", "Pods", "Carthage", "Library", "DerivedData", "build", "dist", "target", "venv", "storage",
    ]

    static func projects(in folders: [String]) -> [Project] {
        var found: [String: Project] = [:]
        for folder in folders {
            let root = URL(filePath: folder, directoryHint: .isDirectory).resolvingSymlinksInPath()
            note(root, in: &found)
            let everything = FileManager.default.enumerator(
                at: root, includingPropertiesForKeys: [.isDirectoryKey], options: [.skipsHiddenFiles, .skipsPackageDescendants]
            )
            while let item = everything?.nextObject() as? URL, !Task.isCancelled {
                guard (try? item.resourceValues(forKeys: [.isDirectoryKey]))?.isDirectory == true else { continue }
                if skipped.contains(item.lastPathComponent) {
                    everything?.skipDescendants()
                    continue
                }
                note(item, in: &found)
                if everything!.level >= deepest { everything?.skipDescendants() }
            }
        }
        return named(Array(found.values))
    }

    private static func note(_ folder: URL, in found: inout [String: Project]) {
        let git = folder.appending(path: ".git")
        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: git.path, isDirectory: &isDirectory) else { return }
        let project = Project(path: folder.path, name: folder.lastPathComponent)
        if isDirectory.boolValue {
            found[git.path] = project
        } else if let shared = sharedHistory(git, folder: folder), found[shared] == nil {
            found[shared] = project
        }
    }

    private static func sharedHistory(_ file: URL, folder: URL) -> String? {
        guard let line = try? String(contentsOf: file, encoding: .utf8), line.hasPrefix("gitdir:") else { return nil }
        let target = line.dropFirst("gitdir:".count).trimmingCharacters(in: .whitespacesAndNewlines)
        let path = URL(filePath: target, relativeTo: URL(filePath: folder.path, directoryHint: .isDirectory))
            .standardizedFileURL.resolvingSymlinksInPath().path
        return path.range(of: "/worktrees/", options: .backwards).map { String(path[..<$0.lowerBound]) } ?? path
    }

    private static func named(_ projects: [Project]) -> [Project] {
        let uses = Dictionary(grouping: projects, by: \.name)
        return projects.map { project in
            guard uses[project.name]!.count > 1 else { return project }
            let parent = URL(filePath: project.path).deletingLastPathComponent().lastPathComponent
            return Project(path: project.path, name: "\(parent)/\(project.name)")
        }
        .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }
}
