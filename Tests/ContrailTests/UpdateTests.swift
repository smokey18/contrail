import Testing
@testable import Contrail

struct UpdateTests {
    @Test(arguments: [
        ("fix(shifts): correct reminder emails", "Corrected reminder emails"),
        ("feat!: add the export button", "Added the export button"),
        ("fix(tracker): only count apps with a dock icon", "Now only counts apps with a dock icon"),
        ("fix: correct agent states and stop overwriting hooks", "Corrected agent states and stopped overwriting hooks"),
        ("Add edit and delete buttons", "Add edit and delete buttons"),
        ("fixup! feat: add the export button", "Added the export button"),
        ("chore: release 2.4.0", "Prepared release 2.4.0"),
        ("fix: ask claudebot to crawl more slowly", "Now asks claudebot to crawl more slowly"),
        ("feat: add a page to add, edit and switch off roles", "Added a page to add, edit and switch off roles"),
        ("feat: show and filter by owner", "Show and filter by owner"),
        ("feat: drop duplicate titles and tidy delete account", "Drop duplicate titles and tidy delete account"),
        ("fix: plain rota end date", "Fixed: plain rota end date"),
        ("fix: open the app store on ios (#142)", "Now opens the app store on iOS"),
        ("feat: add `google` sign in", "Added Google sign in"),
        ("fix: verify changed emails, hide old accounts and use english names", "Verified changed emails, hid old accounts and used English names"),
        ("[ABC-12] add the thing", "Added the thing"),
        ("revert: feat: add gift cards", "Undid: Added gift cards"),
        ("Revert \"feat: add gift cards\"", "Undid: Added gift cards"),
        ("signup page copy", "Signup page copy"),
        ("iOS build works again", "iOS build works again"),
        ("note: this is not a known type", "Note: this is not a known type"),
    ])
    func `commit messages read as plain words`(message: String, expected: String) {
        #expect(Update(message).text == expected)
    }

    @Test(arguments: [
        ("feat: add gift cards", Update.Kind.new), ("fix: correct the price", .fix), ("Add gift cards", .new),
        ("chore(deps): update laravel", .packages), ("chore: npm dependency updates", .packages),
        ("test: cover manual gaps", .internalWork), ("chore: release 2.4.0", .change), ("feat: add dependency graph", .new),
        ("wip", .internalWork), (".", .internalWork), ("fix:", .internalWork), ("feat: notifications", .new), ("feat: 添加登录", .new),
    ])
    func `each message is sorted by what it means to a reader`(message: String, expected: Update.Kind) {
        #expect(Update(message).kind == expected)
    }
}
