<h1 align="center">
  <img src="docs/readme/icon.png" alt="Contrail icon, a white trail crossing an orange sun" width="128" height="128"><br>
  Contrail
</h1>

<p align="center">
  A Mac menu bar app that writes your work update from your git commits.
</p>

<p align="center">
  <a href="https://github.com/smokey18/contrail/releases/latest"><picture><source media="(prefers-color-scheme: dark)" srcset="https://shieldcn.dev/github/release/smokey18/contrail.svg?variant=ghost&amp;font=geist-mono&amp;mode=dark&amp;v=0.1.0&amp;label=RELEASE&amp;logo=lu:Tag&amp;valueColor=FFA84D" /><img alt="Latest release" src="https://shieldcn.dev/github/release/smokey18/contrail.svg?variant=ghost&amp;font=geist-mono&amp;mode=light&amp;v=0.1.0&amp;label=RELEASE&amp;logo=lu:Tag&amp;valueColor=C2560A" /></picture></a>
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

New work comes first, then fixes. Tests and tidying up become one short line. There's no AI, so it's only as clear as your commit messages.

In Settings, you can give a project a friendlier name, such as "Web app", or leave it out. You can also change the shortcut and open Contrail at login.

## Private

Everything stays on your Mac. There's no account, and Contrail never uses the internet. It only reads your projects and never changes them. It shows commits from the last 90 days made with your own git email, and ones you made on GitHub's website under the same name.
