import Foundation
import os

let appName = Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as? String ?? "Contrail"
nonisolated let log = Logger(subsystem: "io.kmbo.contrail", category: "app")

enum Settings {
    static var folders: [String] {
        get { UserDefaults.standard.stringArray(forKey: "folders") ?? [] }
        set { UserDefaults.standard.set(newValue, forKey: "folders") }
    }

    static var leftOut: Set<String> {
        get { Set(UserDefaults.standard.stringArray(forKey: "leftOut") ?? []) }
        set { UserDefaults.standard.set(newValue.sorted(), forKey: "leftOut") }
    }

    static var names: [String: String] {
        get { UserDefaults.standard.dictionary(forKey: "names") as? [String: String] ?? [:] }
        set { UserDefaults.standard.set(newValue, forKey: "names") }
    }

    static var geminiModel: String {
        get { UserDefaults.standard.string(forKey: "geminiModel") ?? Gemini.recommended }
        set { UserDefaults.standard.set(newValue, forKey: "geminiModel") }
    }

    static var shortcut: Shortcut {
        get {
            UserDefaults.standard.data(forKey: "shortcut").flatMap { try? JSONDecoder().decode(Shortcut.self, from: $0) } ?? Shortcut()
        }
        set { UserDefaults.standard.set(try? JSONEncoder().encode(newValue), forKey: "shortcut") }
    }
}
