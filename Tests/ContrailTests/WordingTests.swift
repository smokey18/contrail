import Testing
@testable import Contrail

struct WordingTests {
    @Test(arguments: [
        ("fix(shifts): correct reminder emails", "Corrected reminder emails"),
        ("feat!: add the export button", "Added the export button"),
        ("fix(tracker): only count apps with a dock icon", "Fixed: only count apps with a dock icon"),
        ("fix: correct agent states and stop overwriting hooks", "Fixed: correct agent states and stop overwriting hooks"),
        ("Add edit and delete buttons", "Add edit and delete buttons"),
        ("fixup! feat: add the export button", "Added the export button"),
        ("signup page copy", "Signup page copy"),
        ("iOS build works again", "iOS build works again"),
        ("note: this is not a known type", "Note: this is not a known type"),
    ])
    func `commit messages read as plain words`(message: String, expected: String) {
        #expect(Wording.plain(message) == expected)
    }
}
