# Contrail

A Mac menu bar app that writes a work update from your own git commits. Tagline: "Your work update, written from your git commits." Swift 6, SwiftUI and AppKit, macOS 14 or later, no outside packages.

- Load the `write-swift` skill before changing Swift code.
- Build with `./build.sh`. It lands in `build.noindex`, which Spotlight skips. Run `swift test` only when asked.
- `build.sh` uses `vtool` because SwiftPM stamps the oldest supported macOS as the SDK, which makes macOS draw the old control style.
- Don't add code comments. Put anything worth knowing here instead.
- Never write to a user's project. The only internet use is Gemini, and only when the user saves a key, opens the AI wording page with a key saved, clicks Test, or clicks "Make it clearer". `Git` only runs `config` and `log`, with lazy fetching and optional locks off.
- `/usr/bin/git` opens an install window when Apple's tools are missing, so `Git` asks `xcode-select -p` first.
- Emails are compared in Swift, not with `git log --author`, which matches patterns and parts of addresses.
- `--since` goes by commit date, which is never earlier than the written date in normal use, so rebased work is still read. The written date then decides the day.
- `Update` keeps the "Fixed: …" form when it can't tell if a word after "and" is a verb, so "add edit and delete buttons" is never turned into something false.
- Each project lists new work, then changes, then fixes. Package updates become "Updated packages". Tests, refactors, docs and chores become one "behind-the-scenes" line, unless that is all there is. The numbers still count every commit.
- The copied update is read by people who aren't developers. Keep it free of jargon, ticket numbers and code marks, and let people give each project a friendly name.
- A version bump says "Prepared release", because a commit doesn't prove it went out.
- Worktrees share one history, so `ProjectFinder` lists them once.
- The update window never appears by itself once a folder is chosen. It opens from the icon, the shortcut, or opening the app again. Before that, it opens at launch, because a crowded menu bar can hide the icon.
- The window does not activate the app, so closing it returns you to the app you were in. Copy and paste keys still need the Edit menu in `App`.
- To try it without saving folders: `open build.noindex/Contrail.app --args -folders '("/path")'`, then open it again to show the window.
- `Gemini` sends only the lines of the update, never code or project names. It keeps the original line if the numbers don't match.
- `gemini-3.1-flash-lite` is the recommended model. It won a trial on made-up commits, where 3.5 Flash-Lite changed the meaning of one. Test again before changing it or the instructions.
- Google's model list doesn't say which models are free or retired, and it includes ones a key can't use. The Test button in Settings is how people find out.
- The app isn't signed by Apple, so after each new version macOS asks once before Contrail can read its saved key. `GeminiKey.exists` doesn't read the key, so that only happens on "Make it clearer" or the AI wording page.
- Google's terms limit free use in the UK, EU and Switzerland, and don't say how that applies to people's own keys.
- Version 2 may add GitHub, pull requests and reviews. Nothing for it exists yet.
- The window is only as tall as its content, and stays pinned at the top as it grows. Don't give it a fixed height.
- The look is one plum night sky behind the whole update window, always dark. Settings uses the normal dark macOS greys instead. Amber is only for suns, bullets, warnings and the main button.
- The row is the last seven days, ending today, so Friday is one click away on Monday. A bigger sun means more updates that day.
- "This week" always starts on Monday, whatever the Mac is set to. Otherwise Sunday hides the whole work week.
- When today is empty, the main button jumps to the last working day, even if it is older than the row.
- `TrailTextView` draws the trails and counts over the text, matched by project name. They are never part of the text, so what gets copied stays plain.
- `TrailTextView` needs the older `NSLayoutManager` text system to find where each heading sits.
- The README demo uses made-up projects. Never show real project names in public pictures.
- To release, raise the version in `Info.plist`, build, zip with `ditto -c -k --keepParent build.noindex/Contrail.app Contrail.zip` and attach it to a GitHub release. Then update `version` and `sha256` in `Casks/contrail.rb` in the `smokey18/homebrew-tap` repo. Also change the version in both README release badge links. It is typed in because the badge service keeps showing the old release.
- Commits made on GitHub's website use a private `users.noreply.github.com` email. They count as yours when the author name matches `git config user.name`.
- The first launch waits a moment before opening the window. Any sooner, the menu bar icon has no position yet and the window hides itself.
