import Foundation
import Security

enum GeminiKey {
    nonisolated private static var item: [CFString: Any] {
        [kSecClass: kSecClassGenericPassword, kSecAttrService: "io.kmbo.contrail", kSecAttrAccount: "Gemini key"]
    }

    static var exists: Bool { SecItemCopyMatching(item as CFDictionary, nil) == errSecSuccess }

    @concurrent nonisolated static func read() async -> String? {
        var found: CFTypeRef?
        let status = SecItemCopyMatching(item.merging([kSecReturnData: true]) { $1 } as CFDictionary, &found)
        if status != errSecSuccess { log.error("Could not read the Gemini key: \(status)") }
        return (found as? Data).map { String(decoding: $0, as: UTF8.self) }
    }

    static func save(_ key: String) -> Bool {
        _ = delete()
        let status = SecItemAdd(item.merging([kSecValueData: Data(key.utf8)]) { $1 } as CFDictionary, nil)
        if status != errSecSuccess { log.error("Could not save the Gemini key: \(status)") }
        return status == errSecSuccess
    }

    static func delete() -> Bool {
        let status = SecItemDelete(item as CFDictionary)
        return status == errSecSuccess || status == errSecItemNotFound
    }
}
