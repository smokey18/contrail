<h1 align="center">
  <img src="docs/readme/icon.png" alt="Contrail icon, a white trail crossing an orange sun" width="128" height="128"><br>
  Contrail
</h1>

<p align="center">
  A Mac menu bar app that writes your work update from your git commits.
</p>

<p align="center">
  <a href="https://github.com/smokey18/contrail/releases/latest"><picture><source media="(prefers-color-scheme: dark)" srcset="https://shieldcn.dev/badge/RELEASE-v0.2.0.svg?variant=ghost&amp;font=geist-mono&amp;mode=dark&amp;logo=lu:Tag&amp;valueColor=FFA84D" /><img alt="Latest release" src="https://shieldcn.dev/badge/RELEASE-v0.2.0.svg?variant=ghost&amp;font=geist-mono&amp;mode=light&amp;logo=lu:Tag&amp;valueColor=C2560A" /></picture></a>
  <picture><source media="(prefers-color-scheme: dark)" srcset="https://shieldcn.dev/badge/MACOS-14%2B.svg?variant=ghost&amp;font=geist-mono&amp;mode=dark&amp;logo=apple" /><img alt="macOS 14 or later" src="https://shieldcn.dev/badge/MACOS-14%2B.svg?variant=ghost&amp;font=geist-mono&amp;mode=light&amp;logo=apple" /></picture>
  <a href="LICENSE"><picture><source media="(prefers-color-scheme: dark)" srcset="https://shieldcn.dev/badge/LICENCE-MIT.svg?variant=ghost&amp;font=geist-mono&amp;mode=dark&amp;logo=lu:Scale" /><img alt="MIT licence" src="https://shieldcn.dev/badge/LICENCE-MIT.svg?variant=ghost&amp;font=geist-mono&amp;mode=light&amp;logo=lu:Scale" /></picture></a>
</p>

<p align="center">
  <img src="docs/readme/week.gif" alt="A small window with a row of seven suns, one for each day. Clicking Friday shows that day's work, This week shows the whole week, and Copy copies it" width="600">
</p>

What did you do yesterday? Contrail already knows. Press a shortcut, and your work from every project is there in plain words, ready to paste into Slack, a timesheet or an email.

## Install

You need a Mac with Apple silicon (M1 or newer), macOS 14 or newer, git, and [Homebrew](https://brew.sh). Paste this into Terminal:

```sh
brew install --cask smokey18/tap/contrail
```

Then open Contrail from Spotlight. A small sun appears in your menu bar. Click it and choose the folders where you keep your projects.

Contrail isn't signed by Apple yet, so the install also clears the warning macOS would normally show.

To update later, run `brew upgrade contrail`

## Use

Click the sun in your menu bar, or press **⌃⇧C** (Control, Shift and C).

- **Pick a day.** Each sun is one of the last seven days. The bigger the sun, the more you did.
- **See the whole week** with one click. It starts on Monday.
- **Change anything** by typing in the text.
- **Copy it** with the button, or press ⌘ and Return.

## Made for the people who read it

Your commits are written for developers. Your update might not be, so Contrail tidies it up:

| Your commit | Your update |
| --- | --- |
| `fix(cart): correct the delivery price` | Corrected the delivery price |
| `feat: add google sign in (#142)` | Added Google sign in |
| `chore(deps): bump laravel` | Updated packages |

New work comes first, then fixes. Tests and tidying up become one short line. It's only as clear as your commit messages.

In Settings, you can give a project a friendlier name, such as "Web app", or leave it out. You can also change the shortcut and open Contrail at login.

## Clearer wording with AI, if you want it

Add your own [Google Gemini key](https://aistudio.google.com/apikey) in Settings and a **Make it clearer** button appears. It rewrites your update in plainer words. You can pick which Gemini model to use and test your key there too. AI can get things wrong, so read it before you send it. **Start over** brings back the original.

When you click the button, the words in that update go to Google, but never your code. With a free key, Google may use them to improve its products and people may read them, so don't send anything confidential. See [Google's terms](https://ai.google.dev/gemini-api/terms).

Your key is kept in your Mac's Keychain. After you update Contrail, your Mac may ask for your login password before Contrail can read the key again. That's your Mac checking with you. Click **Always Allow** and it won't ask again until the next update.

## Private

Without a Gemini key, everything stays on your Mac and Contrail never uses the internet. There's no account. It only reads your projects and never changes them. It shows commits from the last 90 days made with your own git email, and ones you made on GitHub's website under the same name.
