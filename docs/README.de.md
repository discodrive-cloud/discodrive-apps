<p align="center">
  <img src="img/dd_logo.png" alt="DiscoDrive" width="160">
</p>

# DiscoDrive Apps

[English](../README.md) · [**Deutsch**](README.de.md) · [Українська](README.uk.md) · [Français](README.fr.md) · [Español](README.es.md) · [Русский](README.ru.md) · [Српски](README.sr.md)

**DiscoDrive-Client-Apps — für all deine Geräte.** Ein Hintergrund-Sync-Daemon, ein Desktop-Client und native Mobil-Apps in einem Repository.

Dies ist das Client-Repository für den [DiscoDrive-Server](https://github.com/discodrive-cloud/discodrive) — deine eigene private Cloud für Dateien, Fotos, Kalender, Kontakte, Aufgaben, Musik und Bücher.

Plattformübergreifend: macOS, Windows, Linux, Android und iOS. Ein einziges `Makefile` baut die passende Variante für das jeweilige OS.

---

## Funktionen

### 🔄 Sync-Daemon

Bidirektionale Ordnersynchronisation im Hintergrund, Dropbox-Stil: ein lokaler Ordner ↔ Server. Was synchronisiert wird — ein einzelner Ordner oder der gesamte Speicher-Root — wird **auf dem Server** konfiguriert. Veröffentlicht für **Linux** (Server und NAS); auf Desktops und Smartphones ist die Ordnersynchronisation in die Apps integriert.

- **Headless** — läuft ohne grafische Oberfläche, ideal für Server und NAS.
- **E2E-Tresor** — clientseitige Verschlüsselung in einem [Cryptomator](https://cryptomator.org)-kompatiblen Format: Dateien werden auf dem Gerät verschlüsselt, bevor sie gesendet werden.
- **Keine Datenverluste** — ändert sich dieselbe Datei an zwei Stellen gleichzeitig, wird eine Konfliktkopie erstellt, statt still zu überschreiben.
- **Autostart bei der Anmeldung.**

### 🖥️ Desktop-Client

Eine GUI-App mit **On-Demand**-Modell: auf macOS die native App (DiscoDrive im Finder), auf Windows und Linux die Wails-App.

- **Den gesamten Speicher durchsuchen** — der ganze Dateibaum ist sichtbar.
- **Hoch- und Herunterladen** von Dateien und Ordnern, Verwaltung von E2E-Tresoren direkt in der App.
- **Mit dem Server koppeln** in wenigen Klicks.
- **System-Tray** und Autostart.
- **7 Oberflächensprachen** — Englisch, Deutsch, Ukrainisch, Französisch, Spanisch, Russisch und Serbisch.

### 📱 Mobil-Apps

- **Vollständige Clients** — `android-discodrive` (Android) und `ios` (iOS): On-Demand-Zugriff auf den gesamten Speicher.
- **Folder-Sync** — unter Android in den vollständigen Client eingebaut (Einstellungen → Ordner-Synchronisation); `ios-fastsync` ist die minimale iOS-App für die vollständige Synchronisation eines ausgewählten Ordners.
- **Foto-Auto-Upload** — iOS und Android schicken neue Fotos und Videos selbstständig auf deinen Server, bereit für die Fotogalerie des Servers. Unter iOS kommen Live Photos mit ihrem Video und bearbeitete Fotos mit ihrem Original, und was schon auf dem Server liegt, wird nicht noch einmal gesendet.

---

## Fertige Builds

Fertige Desktop-Clients für macOS, Windows und Linux, der Linux-Daemon sowie eine `.apk` für Android werden auf der Releases-Seite veröffentlicht:

### 👉 [github.com/discodrive-cloud/discodrive-apps/releases](https://github.com/discodrive-cloud/discodrive-apps/releases)

- **macOS** (`.dmg`) ist mit Developer ID signiert und von Apple notarisiert, öffnet sich also ohne Warnung. **Windows** (`.exe` + Installer) ist **nicht signiert**: beim ersten Start zeigt SmartScreen eine Warnung.
- **iOS** — installierst du aus dem [App Store](https://apps.apple.com/us/app/discodrive-personal-cloud/id6821574934).
- **Android** — installierst du von [Google Play](https://play.google.com/store/apps/details?id=org.discodrive.android). Der Google-Play-Build hat keine Ordner-Synchronisierung (Play schränkt den Zugriff auf alle Dateien ein); dafür gibt es die `.apk` unten.
- **Android-`.apk`** mit Ordner-Synchronisierung aktualisiert sich mit [Obtainium](https://obtainium.imranr.dev) selbst: Öffne [diesen Link](https://apps.obtainium.imranr.dev/redirect?r=obtainium://app/%7B%22id%22%3A%22org.discodrive.android%22%2C%22url%22%3A%22https%3A%2F%2Fgithub.com%2Fdiscodrive-cloud%2Fdiscodrive-apps%22%2C%22author%22%3A%22discodrive-cloud%22%2C%22name%22%3A%22DiscoDrive%22%2C%22additionalSettings%22%3A%22%7B%5C%22apkFilterRegEx%5C%22%3A%5C%22-full-release%5C%5C%5C%5C.apk%24%5C%22%7D%22%7D) auf dem Handy, dann fügt Obtainium DiscoDrive hinzu, wählt die richtige `.apk` und bietet jedes neue Release an.

### 🍺 Homebrew

Die macOS-App und der Linux-Daemon lassen sich auch aus unserem Homebrew-Tap installieren:

```sh
brew tap discodrive-cloud/tap
brew trust discodrive-cloud/tap   # nur bei neueren Homebrew-Versionen nötig
brew install --cask discodrive      # macOS-App
brew install discodrive-daemon      # Sync-Daemon (Linux)
```

Danach den Daemon mit dem Server koppeln und den Autostart aktivieren:

```sh
discodrive pair --server https://dein-server.example
discodrive install    # oder `discodrive run` für den Vordergrund
```

---

## Aus dem Quellcode bauen

Wenn die fertigen Builds nicht ausreichen oder du eine andere Plattform brauchst — baue selbst. `make doctor` zeigt, welche Werkzeuge installiert sind und welche fehlen.

### Was du brauchst

Die Befehle und Werkzeuge unten gehen von **macOS als Host-System** aus: der Daemon cross-kompiliert auf jedem OS, während der Desktop-Client auf macOS gebaut wird — eine native `.dmg` plus Windows und Linux per Cross-Build (Windows direkt, Linux in einem Docker-Container). Auf Windows/Linux selbst sieht der Werkzeugsatz anders aus (siehe Hinweis unten).

**Allgemein (jede Plattform):**

- **Go 1.25+** — für alles erforderlich.
- **Node.js** — zum Bauen des Frontends des Desktop-Clients.
- **Desktop-Client-Toolchain** — `go install github.com/wailsapp/wails/v2/cmd/wails@latest`.

**Desktop-Client (Host — macOS):**

- **makensis** (`brew install makensis`) — Windows-Installer (NSIS), Ziel `desktop-windows`.
- **Docker** — Linux-Build in einem Debian-Container mit WebKitGTK, Ziel `desktop-linux`.

**Mobil-Apps:**

- **Xcode + XcodeGen** — Apple-Apps (nur auf macOS).
- **Android SDK + NDK + Gradle**, **gomobile** — Android.

> **Bauen außerhalb von macOS.** Der Daemon baut überall ohne Einschränkungen. Der Desktop-Client für Linux/Windows lässt sich auch nativ bauen — direkt über `wails build` mit den Systemabhängigkeiten der Plattform (unter Linux — GTK-3- und WebKit2GTK-Dev-Pakete; unter Windows — WebView2); dafür gibt es keine eigenen `make`-Ziele. Das Ziel `desktop-linux` (Docker) funktioniert von jedem Host aus.

### Daemon

```bash
make daemon                       # für das aktuelle OS → dist/<os>-<arch>/discodrive
make daemon OS=linux ARCH=arm64   # Cross-Kompilierung (reines Go, kein CGO)
make daemon-all                   # was Releases ausliefern: linux amd64 + arm64
```

### Desktop-Client

```bash
make dmg-macos VERSION=x.y.z  # native macOS-App, signiert + notarisiert → dist/DiscoDrive-<Version>-macos.dmg
make desktop-windows      # Windows .exe + NSIS         → dist/windows/   (Cross-Build von macOS)
make desktop-linux        # Linux (via Docker, jeder Host) → dist/linux/
```

### Mobil-Apps

```bash
make app-android            # Android, volle UI
make app-macos              # macOS-App (Xcode)
make app-ios                # iOS-App (Xcode)
make bind-ios               # nur gomobile-Binding für Apple
make bind-android           # nur gomobile-Binding für Android
```

Build-Artefakte landen in `dist/`. Vollständige Liste der Ziele — `make help`.

---

## Lizenz & kommerzielle Nutzung

DiscoDrive ist **source-available** unter der [PolyForm Noncommercial License 1.0.0](../LICENSE).

- ✅ **Kostenlos für jede nicht-kommerzielle Nutzung** — hoste es für dich selbst, deine Familie, als Hobby, zum Lernen oder für Experimente. Genau dafür ist es gemacht.
- ✅ **Ändern, wie du willst** — solange du den vorgeschriebenen Urheberrechtshinweis beibehältst.
- ❌ **Kommerzielle Nutzung ist nicht erlaubt.**

Du brauchst kommerzielle Nutzung? Eine separate kommerzielle Lizenz ist verfügbar — schreib an [info@discodrive.app](mailto:info@discodrive.app).

---

## ❤️ Das Projekt unterstützen

DiscoDrive wird aus eigener Kraft entwickelt, ohne Investitionen. Rückmeldungen und Vorschläge sind willkommen — schreib an [info@discodrive.app](mailto:info@discodrive.app).

Und wenn dir DiscoDrive gefällt und du möchtest, dass es weiter wächst — unterstütze das Projekt:

- **[Gib ihm einen Stern auf GitHub](https://github.com/discodrive-cloud/discodrive-apps)** ⭐
- **[Ko-fi](https://ko-fi.com/kosmosoid)**
- **[Boosty](https://boosty.to/kosmosoid/donate)**
- **[Kryptowährung](https://nowpayments.io/donation?api_key=7P893T0-48B4KZH-Q6PXBBT-D79X9TK)** — über NOWPayments

Danke! Jeder Beitrag bringt das Projekt voran.
