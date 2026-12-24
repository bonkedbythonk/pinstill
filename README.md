<div align="center">
  <img src="docs/icon.png" alt="" width="112">
  <h1>Pinstill</h1>
  <p><b>Small pin in, sharp wallpaper out.</b><br>
  Save pins to a Pinterest board. Pinstill crops them to your Mac's screen, sharpens the small ones and puts them on your desktop.</p>

  <p>
    <a href="https://github.com/bonkedbythonk/pinstill/releases/latest"><img src="https://img.shields.io/github/v/release/bonkedbythonk/pinstill?style=flat-square&label=latest&color=d9453b" alt="Latest release"></a>
    <img src="https://img.shields.io/badge/macOS-15%2B-lightgrey?style=flat-square" alt="macOS 15 or later">
    <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPLv3-lightgrey?style=flat-square" alt="GPLv3 license"></a>
  </p>

  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/hero-dark.png">
    <img src="docs/screenshots/hero-light.png" alt="A small pin becomes a wallpaper that fills a Mac's screen" width="560">
  </picture>
</div>

## Install

Paste this into Terminal. You need macOS 15 or later.

```bash
curl -fsSL https://raw.githubusercontent.com/bonkedbythonk/pinstill/main/Scripts/install.sh | bash
```

Setup opens by itself: log in to Pinterest, pick a board, done. Run the same line again to update.

<details>
<summary>Install without Terminal</summary>

1. Download `Pinstill.zip` from [Releases](https://github.com/bonkedbythonk/pinstill/releases/latest), unzip it and move Pinstill to Applications.
2. Open it. macOS blocks it the first time, because Pinstill isn't [notarized by Apple](#why-does-macos-warn-me-about-it).
3. Go to System Settings > Privacy & Security and click **Open Anyway**.

</details>

## What you get

<table>
  <tr>
    <td width="50%" valign="top">
      <h3>Your board, on your wall</h3>
      <p>Pinstill lives in the menu bar. Save pins from your phone or computer, click the icon, and the new ones appear. Secret boards and private profiles work.</p>
      <h3>Made for your screen</h3>
      <p>Every pin is cropped to your display's exact size with the subject kept in frame. Not happy with a crop? Drag it where you want it.</p>
      <h3>Sharp, even from small pins</h3>
      <p>Small images are enlarged with <a href="https://upscayl.org">Upscayl</a>, a free AI upscaler, using one model for illustrations and another for photos. Pinstill can install it for you.</p>
      <h3>Rotates by itself</h3>
      <p>From every 5 seconds to once a day. macOS does the rotating, so you can quit Pinstill when it's done.</p>
    </td>
    <td width="50%" align="center">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/menu-dark.png">
        <img src="docs/screenshots/menu-light.png" alt="Pinstill's menu with six wallpapers" width="340">
      </picture>
    </td>
  </tr>
</table>

<details>
<summary>Everything else it does</summary>

- Follows several boards, each with its own folder, and rotates through all of them.
- Sets a wallpaper right away, on every display or just one.
- Can do the rotating itself while it's open: any interval, newest first, a next button and keyboard shortcuts.
- Lists the pins it skipped for not fitting your screen, and crops them anyway if you ask.
- Can check your board when your Mac wakes up, at most once an hour, and tell you when it adds wallpapers. Off by default.
- Offers to redo your wallpapers when you connect a bigger display.
- Can fit images you put in the folder yourself.
- Tells you when a new version is out.

</details>

## Setup

<table>
  <tr>
    <td><picture><source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/setup-welcome-dark.png"><img src="docs/screenshots/setup-welcome-light.png" alt="Setup: what Pinstill does"></picture></td>
    <td><picture><source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/setup-board-dark.png"><img src="docs/screenshots/setup-board-light.png" alt="Setup: picking a board"></picture></td>
    <td><picture><source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/setup-done-dark.png"><img src="docs/screenshots/setup-done-light.png" alt="Setup: the first wallpapers"></picture></td>
  </tr>
</table>

## Questions

#### Does Pinstill see my Pinterest password?

No. You log in on pinterest.com itself, in a Pinstill window. The login stays on your Mac, and Pinstill has no server.

#### Is this allowed by Pinterest?

Pinstill isn't made by or affiliated with Pinterest. Their official API can't read a personal board without an approved developer app, so Pinstill asks the Pinterest website for your pins, like your browser does. Reading your own board is light use, but automated access may still go against Pinterest's terms. Use it at your own discretion.

#### It stopped syncing

Pinterest may have changed their website, which can break Pinstill until it's updated. Check for a new version, then [report it](https://github.com/bonkedbythonk/pinstill/issues/new/choose).

#### Why does macOS warn me about it?

Apple only skips the warning for apps from paid developer accounts, and Pinstill doesn't have one. The code is all here, and the Terminal command above installs it without the warning.

#### How do I uninstall it?

Quit Pinstill and move it from Applications to the Trash. Your wallpapers stay in their folder, `~/Pictures/Pinstill` unless you changed it. To remove its settings and Pinterest login too, delete `~/Library/Application Support/Pinstill` and `~/Library/WebKit/io.github.bonkedbythonk.pinstill`, and run `defaults delete io.github.bonkedbythonk.pinstill`.

#### I used Pinwall

That was Pinstill's name until 0.2.0. Installing Pinstill replaces it and keeps your settings.

## Contributing

Bug reports and ideas are welcome in [Issues](https://github.com/bonkedbythonk/pinstill/issues). It's a one-person project made in spare time, so answers can take a while.

```bash
swift test
Scripts/compile_and_run.sh
```

<details>
<summary>Useful while developing</summary>

- `Pinstill.app/Contents/MacOS/Pinstill --profile test` runs a separate copy with its own settings, login and folder, for trying first run. Add `--no-upscayl` to act as if Upscayl isn't installed.
- `Pinstill.app/Contents/MacOS/Pinstill --snapshot <folder>` renders every screen with made-up data. The pictures on this page come from there.
- `swift Scripts/make_icon.swift` redraws the icon.

</details>

Copyright (C) 2026 Thomas. Licensed under [GPLv3](LICENSE).
