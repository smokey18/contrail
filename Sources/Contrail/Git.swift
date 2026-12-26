import Foundation

nonisolated struct Git {
    static let daysRead = 90
    let path: String

    init?() {
        let isAppleGitReady = Self.run("/usr/bin/xcode-select", ["-p"])?.status == 0
        let places = ["/opt/homebrew/bin/git", "/usr/local/bin/git", "/opt/local/bin/git"] + (isAppleGitReady ? ["/usr/bin/git"] : [])
        guard let working = places.first(where: {
            FileManager.default.isExecutableFile(atPath: $0) && Self.run($0, ["--version"])?.status == 0
        }) else { return nil }
        path = working
    }

    func commits(in project: Project, now: Date) -> [Commit]? {
        guard let config = Self.run(path, ["-C", project.path, "config", "user.email"]) else { return nil }
        let email = config.output.trimmingCharacters(in: .whitespacesAndNewlines)
        let name = Self.run(path, ["-C", project.path, "config", "user.name"])?.output.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard config.status == 0, !email.isEmpty else { return config.status == 1 ? [] : nil }

        let since = Int(now.timeIntervalSince1970) - Self.daysRead * 86400
        guard let history = Self.run(path, [
            "-C", project.path, "log", "--branches", "--no-merges", "--no-show-signature", "--encoding=UTF-8",
            "-z", "--since=@\(since)", "--format=%ae%x1f%an%x1f%at%x1f%s",
        ]), history.status == 0 else { return nil }
        return Self.parse(history.output, email: email, name: name)
    }

    static func parse(_ output: String, email: String, name: String) -> [Commit] {
        output.split(separator: "\0").compactMap { record in
            let parts = record.split(separator: "\u{1f}", maxSplits: 3, omittingEmptySubsequences: false)
            let isMadeOnGitHub = parts[0].hasSuffix("@users.noreply.github.com") && parts.count > 1 && !name.isEmpty && parts[1] == name
            guard parts.count == 4, parts[0].lowercased() == email.lowercased() || isMadeOnGitHub,
                  let seconds = TimeInterval(parts[2]), !parts[3].isEmpty
            else { return nil }
            return Commit(written: Date(timeIntervalSince1970: seconds), message: String(parts[3]))
        }
    }

    private static func run(_ tool: String, _ arguments: [String]) -> (status: Int32, output: String)? {
        let process = Process()
        let pipe = Pipe()
        process.executableURL = URL(filePath: tool)
        process.arguments = arguments
        process.environment = ProcessInfo.processInfo.environment
            .merging(["GIT_OPTIONAL_LOCKS": "0", "GIT_NO_LAZY_FETCH": "1"]) { $1 }
        process.standardInput = FileHandle.nullDevice
        process.standardError = FileHandle.nullDevice
        process.standardOutput = pipe
        do { try process.run() } catch {
            log.error("Could not start \(tool, privacy: .public): \(error)")
            return nil
        }
        let output = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        return (process.terminationStatus, String(decoding: output, as: UTF8.self))
    }
}
