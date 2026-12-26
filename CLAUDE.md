# Contrail

A Mac menu bar app that writes a work update from your own git commits. Tagline: "Your work update, written from your git commits." Swift 6, SwiftUI and AppKit, macOS 14 or later, no outside packages.

- Load the `write-swift` skill before changing Swift code.
- Build with `./build.sh`. It lands in `build.noindex`, which Spotlight skips. Run `swift test` only when asked.
- `build.sh` uses `vtool` because SwiftPM stamps the oldest supported macOS as the SDK, which makes macOS draw the old control style.
- Don't add code comments. Put anything worth knowing here instead.
- Never write to a user's project and never use the internet. `Git` only runs `config` and `log`, with lazy fetching and optional locks off.
- `/usr/bin/git` opens an install window when Apple's tools are missing, so `Git` asks `xcode-select -p` first.
- Emails are compared in Swift, not with `git log --author`, which matches patterns and parts of addresses.
- `--since` goes by commit date, which is never earlier than the written date in normal use, so rebased work is still read. The written date then decides the day.
- `Wording` keeps the "Fixed: …" form when a message has a second verb after "and", so "add edit and delete buttons" is never turned into something false.
- Worktrees share one history, so `ProjectFinder` lists them once.
- The update window never appears by itself. It opens from the icon, the shortcut, or opening the app again.
- The window does not activate the app, so closing it returns you to the app you were in. Copy and paste keys still need the Edit menu in `App`.
- To try it without saving folders: `open build.noindex/Contrail.app --args -folders '("/path")'`, then open it again to show the window.
- Version 2 may add GitHub, pull requests and reviews. Nothing for it exists yet.
- The window is only as tall as its content, and stays pinned at the top as it grows. Don't give it a fixed height.
- The look is one plum night sky behind the whole window, always dark. Amber is only for suns, bullets, warnings and the main button.
- The row is the last seven days, ending today, so Friday is one click away on Monday. A bigger sun means more updates that day.
- "This week" always starts on Monday, whatever the Mac is set to. Otherwise Sunday hides the whole work week.
- When today is empty, the main button jumps to the last working day, even if it is older than the row.
- `TrailTextView` draws the trails and counts over the text, matched by project name. They are never part of the text, so what gets copied stays plain.
- `TrailTextView` needs the older `NSLayoutManager` text system to find where each heading sits.
