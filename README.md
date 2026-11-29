<p align="center">
  <img src="docs/img/dd_logo.png" alt="DiscoDrive" width="160">
</p>

# DiscoDrive Apps

[**English**](README.md) · [Deutsch](docs/README.de.md) · [Українська](docs/README.uk.md) · [Français](docs/README.fr.md) · [Español](docs/README.es.md) · [Русский](docs/README.ru.md) · [Српски](docs/README.sr.md)

**DiscoDrive client apps — for all your devices.** A background sync daemon, a desktop client and native mobile apps in one repository.

This is the client repository for the [DiscoDrive server](https://github.com/discodrive-cloud/discodrive) — your own private cloud for files, photos, calendars, contacts, tasks, music and books.

Cross-platform: macOS, Windows, Linux, Android and iOS. A single `Makefile` builds the right variant for the right OS.

---

## Features

### 🔄 Sync daemon

Background two-way folder sync, Dropbox-style: a local folder ↔ the server. What to sync — a single folder or the whole storage root — is configured **on the server**. Released for **Linux** (servers and NAS); on desktops and phones folder sync is built into the apps.

- **Headless** — runs without a GUI, ideal for servers and NAS.
- **E2E vault** — client-side encryption in a [Cryptomator](https://cryptomator.org)-compatible format: files are encrypted on the device before they are sent.
- **Never lose data** — if the same file changes in two places at once, a conflict copy is created instead of a silent overwrite.
- **Auto-start on login.**

### 🖥️ Desktop client

A GUI app with an **on-demand** model: the native app on macOS (DiscoDrive in Finder), the Wails app on Windows and Linux.

- **Browse the whole storage** — the entire file tree is visible.
- **Upload and download** files and folders, manage E2E vaults right from the app.
- **Pair with the server** in a couple of clicks.
- **System tray** and auto-start.
- **7 interface languages** — English, German, Ukrainian, French, Spanish, Russian and Serbian.

The native macOS and Wails clients include folder synchronization without a separate
background daemon. Both offer server Trash, version restoration, read-only sharing with
expiry/revocation, and a sync activity/error view. Native macOS also integrates with Finder.

### 📱 Mobile apps

- **iOS recovery and sharing** — server Trash, version history/restoration, read-only links and email sharing, and sync activity in Settings. Ordinary files are available in Files; vaults stay inside the app.
- **Full clients** — `android-discodrive` (Android) and `ios` (iOS): on-demand access to the whole storage.
- **Folder sync** — built into the Android and iOS clients. iOS keeps its mirror in Documents/Sync and preserves existing contents separately after each new pairing. Background work follows iOS scheduling limits; `ios-fastsync` remains the minimal dedicated variant.
- **Photo auto-upload** — iOS and Android send new photos and videos to your server by themselves, ready for the server's photo gallery. On iOS, Live Photos come with their video and edited photos with their original, and what is already on the server is not sent again.

---

## Prebuilt releases

Prebuilt desktop clients for macOS, Windows and Linux, the Linux daemon and an `.apk` for Android are published on the releases page:

### 👉 [github.com/discodrive-cloud/discodrive-apps/releases](https://github.com/discodrive-cloud/discodrive-apps/releases)

- **macOS** (`.dmg`) is signed with Developer ID and notarized by Apple, so it opens without warnings. **Windows** (`.exe` + installer) is **unsigned**: on first launch SmartScreen will show a warning.
- **iOS** — install it from the [App Store](https://apps.apple.com/us/app/discodrive-personal-cloud/id6821574934).
- **Android** — install it from [Google Play](https://play.google.com/store/apps/details?id=org.discodrive.android). The Google Play build has no folder sync (Play restricts All Files Access); for that, use the `.apk` below.
- **Android `.apk`** with folder sync updates itself with [Obtainium](https://obtainium.imranr.dev): open [this link](https://apps.obtainium.imranr.dev/redirect?r=obtainium://app/%7B%22id%22%3A%22org.discodrive.android%22%2C%22url%22%3A%22https%3A%2F%2Fgithub.com%2Fdiscodrive-cloud%2Fdiscodrive-apps%22%2C%22author%22%3A%22discodrive-cloud%22%2C%22name%22%3A%22DiscoDrive%22%2C%22additionalSettings%22%3A%22%7B%5C%22apkFilterRegEx%5C%22%3A%5C%22-full-release%5C%5C%5C%5C.apk%24%5C%22%7D%22%7D) on the phone and Obtainium adds DiscoDrive, picks the right `.apk` and offers every new release.

### 🍺 Homebrew

The macOS app and the Linux daemon can also be installed from our Homebrew tap:

```sh
brew tap discodrive-cloud/tap
brew trust discodrive-cloud/tap   # newer Homebrew versions only
brew install --cask discodrive      # macOS app
brew install discodrive-daemon      # sync daemon (Linux)
```

Then pair the daemon with your server and enable autostart:

```sh
discodrive pair --server https://your-server.example
discodrive install    # or `discodrive run` to run in the foreground
```

---

## Building from source

If the prebuilt binaries aren't enough or you need a different platform — build it yourself. `make doctor` shows which tools are installed and which are missing.

### What you need

The commands and tools below assume **macOS as the host system**: the daemon cross-compiles on any OS, while the desktop client is built on macOS — a native `.dmg` plus Windows and Linux via cross-build (Windows directly, Linux in a Docker container). On Windows/Linux themselves the toolset differs (see the note below).

**Common (any platform):**

- **Go 1.25+** — required for everything.
- **Node.js** — to build the desktop client's frontend.
- **Desktop client toolchain** — `go install github.com/wailsapp/wails/v2/cmd/wails@latest`.

**Desktop client (host — macOS):**

- **makensis** (`brew install makensis`) — Windows installers (NSIS), target `desktop-windows`.
- **Docker** — Linux build in a Debian container with WebKitGTK, target `desktop-linux`.

**Mobile apps:**

- **Xcode + XcodeGen** — Apple apps (macOS only).
- **Android SDK + NDK + Gradle**, **gomobile** — Android.

> **Building off macOS.** The daemon builds anywhere, no caveats. The desktop client for Linux/Windows can also be built natively — directly via `wails build` with the platform's system dependencies (on Linux — GTK 3 and WebKit2GTK dev packages; on Windows — WebView2); there are no dedicated `make` targets for that. The `desktop-linux` target (Docker) works from any host.

### Daemon

```bash
make daemon                       # for the current OS → dist/<os>-<arch>/discodrive
make daemon OS=linux ARCH=arm64   # cross-compile (pure Go, no CGO)
make daemon-all                   # what releases ship: linux amd64 + arm64
```

### Desktop client

```bash
make dmg-macos VERSION=x.y.z  # native macOS app, signed + notarized → dist/DiscoDrive-<version>-macos.dmg
make desktop-windows      # Windows .exe + NSIS         → dist/windows/   (cross-built from macOS)
make desktop-linux        # Linux (via Docker, any host) → dist/linux/
```

### Mobile apps

```bash
make app-android            # Android, full UI
make app-macos              # macOS app (Xcode)
make app-ios                # iOS app (Xcode)
make bind-ios               # gomobile binding for Apple only
make bind-android           # gomobile binding for Android only
```

Build artifacts go to `dist/`. Full list of targets — `make help`.

---

## License & commercial use

DiscoDrive is **source-available** under the [PolyForm Noncommercial License 1.0.0](LICENSE).

- ✅ **Free for any non-commercial use** — self-host it for yourself, your family, hobby, study or experiments. That's the whole point.
- ✅ **Modify it however you like** — as long as you keep the required attribution notice.
- ❌ **Commercial use is not allowed.**

Need commercial use? A separate commercial license is available — write to [info@discodrive.app](mailto:info@discodrive.app).

---

## ❤️ Support the project

DiscoDrive is developed independently, with no outside investment. Feedback and suggestions are welcome — write to [info@discodrive.app](mailto:info@discodrive.app).

And if you enjoy DiscoDrive and want to see it keep growing — support the project:

- **[Star it on GitHub](https://github.com/discodrive-cloud/discodrive-apps)** ⭐
- **[Ko-fi](https://ko-fi.com/kosmosoid)**
- **[Boosty](https://boosty.to/kosmosoid/donate)**
- **[Cryptocurrency](https://nowpayments.io/donation?api_key=7P893T0-48B4KZH-Q6PXBBT-D79X9TK)** — via NOWPayments

Thank you! Every contribution helps the project move forward.
