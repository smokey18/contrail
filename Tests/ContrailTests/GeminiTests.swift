import Testing
@testable import Contrail

struct GeminiTests {
    @Test(arguments: [
        ("• Added gift cards", true), ("Web app", false), ("", false), ("• ", false), ("• Updated packages", false),
        ("• Prepared release 2.4.0", false), ("• Made a small behind-the-scenes change", false),
        ("• Made 9 small behind-the-scenes changes", false),
    ])
    func `only real work is sent`(line: String, expected: Bool) {
        #expect(Gemini.needsRewriting(line) == expected)
    }

    @Test(arguments: [
        ("gemini-3.1-flash-lite", true), ("gemini-3.8-flash", true), ("gemini-3.1-flash-image", false), ("gemini-3.8-flash-tts", false),
        ("gemini-flash-latest", false), ("gemma-4-31b-it", false), ("lyria-4", false),
    ])
    func `only models that write text are offered`(id: String, expected: Bool) {
        #expect(Gemini.Model(name: "models/\(id)", displayName: nil, supportedGenerationMethods: ["generateContent"]).writesText == expected)
    }

    @Test(arguments: [
        ("You can now search within 10 km", "Added: search within 10 km", true),
        ("You can now search within 20 km", "Added: search within 10 km", false),
        ("You can now search nearby", "Added: search within 10 km", false),
        ("Passwords are now stored more securely", "Added: hash passwords with argon2", true),
        ("", "Added gift cards", false),
        ("Added gift cards\nAnd more", "Added gift cards", false),
        ("Added gift cards\r\nAnd more", "Added gift cards", false),
    ])
    func `a rewrite that changes the facts is refused`(new: String, original: String, expected: Bool) {
        #expect(Gemini.isFaithful(new, to: original) == expected)
    }

    @Test func `each rewrite lands on its own line and the rest stays`() throws {
        let update = "Web app\n• Added: search\n• Updated packages\n• Fixed 2 prices\n\nWebsite\n• Tidied menus"
        let clearer = try Gemini.apply(["You can now search", "Fixed 3 prices", "Menus are tidier"], to: update)
        #expect(clearer == "Web app\n• You can now search\n• Updated packages\n• Fixed 2 prices\n\nWebsite\n• Menus are tidier")
    }

    @Test func `an answer with a missing line is refused`() {
        #expect(throws: Gemini.Problem.self) { try Gemini.apply(["One"], to: "• Added search\n• Added gift cards") }
    }
}
