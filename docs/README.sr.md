<p align="center">
  <img src="img/dd_logo.png" alt="DiscoDrive" width="160">
</p>

# DiscoDrive Apps

[English](../README.md) · [Deutsch](README.de.md) · [Українська](README.uk.md) · [Français](README.fr.md) · [Español](README.es.md) · [Русский](README.ru.md) · [**Српски**](README.sr.md)

**DiscoDrive клијентске апликације — за све твоје уређаје.** Позадински демон за синхронизацију, десктоп клијент и нативне мобилне апликације у једном репозиторијуму.

Ово је репозиторијум клијената за [DiscoDrive сервер](https://github.com/discodrive-cloud/discodrive) — твој лични облак за фајлове, фотографије, календаре, контакте, задатке, музику и књиге.

Вишеплатформски: macOS, Windows, Linux, Android и iOS. Један `Makefile` гради одговарајућу варијанту за одговарајући ОС.

---

## Могућности

### 🔄 Демон за синхронизацију

Позадинска двосмерна синхронизација фасцикле, у Dropbox стилу: локална фасцикла ↔ сервер. Шта се синхронизује — једна фасцикла или цео корен складишта — подешава се **на серверу**. Објављује се за **Linux** (сервери и NAS); на десктоп рачунарима и телефонима синхронизација фасцикли је уграђена у апликације.

- **Headless** — ради без графичког интерфејса, идеалан за сервере и NAS.
- **E2E сеф** — шифровање на страни клијента у формату компатибилном са [Cryptomator](https://cryptomator.org)-ом: фајлови се шифрују на уређају пре слања.
- **Без губитка података** — ако се исти фајл промени на два места истовремено, прави се конфликтна копија уместо тихог преписивања.
- **Аутоматско покретање при пријави.**

### 🖥️ Десктоп клијент

Апликација са графичким интерфејсом са моделом **на захтев**: на macOS-у нативна апликација (DiscoDrive у Finder-у), на Windows-у и Linux-у Wails апликација.

- **Преглед целог складишта** — види се цело стабло фајлова.
- **Отпремање и преузимање** фајлова и фасцикли, управљање E2E сефовима директно из апликације.
- **Упаривање са сервером** у пар кликова.
- **Системски треј** и аутоматско покретање.
- **7 језика интерфејса** — енглески, немачки, украјински, француски, шпански, руски и српски.

### 📱 Мобилне апликације

- **Потпуни клијенти** — `android-discodrive` (Android) и `ios` (iOS): приступ на захтев целом складишту.
- **Folder-sync** — на Android-у уграђен у пуни клијент (Подешавања → Синхронизација фасцикле); `ios-fastsync` је минимална iOS апликација за потпуну синхронизацију изабране фасцикле.
- **Аутоматско отпремање фотографија** — iOS и Android сами шаљу нове фотографије и видео на твој сервер, спремне за његову галерију. На iOS-у Live Photos стижу са својим видеом, а измењене фотографије са оригиналом; оно што је већ на серверу не шаље се поново.

---

## Готови билдови

Готови десктоп клијенти за macOS, Windows и Linux, Linux демон и `.apk` за Android објављују се на страници издања:

### 👉 [github.com/discodrive-cloud/discodrive-apps/releases](https://github.com/discodrive-cloud/discodrive-apps/releases)

- **macOS** (`.dmg`) је потписан Developer ID-ом и нотаризован код Apple-а, па се отвара без упозорења. **Windows** (`.exe` + инсталер) **није потписан**: при првом покретању SmartScreen ће приказати упозорење.
- **iOS** — инсталира се из продавнице [App Store](https://apps.apple.com/us/app/discodrive-personal-cloud/id6821574934).
- **Android** — инсталира се са [Google Play](https://play.google.com/store/apps/details?id=org.discodrive.android). Верзија са Google Play-а нема синхронизацију фасцикле (Play ограничава приступ свим фајловима); за то постоји `.apk` испод.
- **Android `.apk`** са синхронизацијом фасцикле се сам ажурира преко [Obtainium](https://obtainium.imranr.dev)-а: отворите [овај линк](https://apps.obtainium.imranr.dev/redirect?r=obtainium://app/%7B%22id%22%3A%22org.discodrive.android%22%2C%22url%22%3A%22https%3A%2F%2Fgithub.com%2Fdiscodrive-cloud%2Fdiscodrive-apps%22%2C%22author%22%3A%22discodrive-cloud%22%2C%22name%22%3A%22DiscoDrive%22%2C%22additionalSettings%22%3A%22%7B%5C%22apkFilterRegEx%5C%22%3A%5C%22-full-release%5C%5C%5C%5C.apk%24%5C%22%7D%22%7D) на телефону и Obtainium ће додати DiscoDrive, изабрати прави `.apk` и нудити свако ново издање.

### 🍺 Homebrew

macOS апликација и Linux демон могу се инсталирати и из нашег Homebrew tap-а:

```sh
brew tap discodrive-cloud/tap
brew trust discodrive-cloud/tap   # само за новије верзије Homebrew-а
brew install --cask discodrive      # macOS апликација
brew install discodrive-daemon      # демон за синхронизацију (Linux)
```

Затим упарите демон са сервером и укључите аутоматско покретање:

```sh
discodrive pair --server https://vas-server.example
discodrive install    # или `discodrive run` за рад у првом плану
```

---

## Изградња из изворног кода

Ако готови билдови нису довољни или ти треба друга платформа — изгради сам. `make doctor` показује који су алати инсталирани, а којих нема.

### Шта је потребно

Команде и алати испод подразумевају **macOS као хост систем**: демон се крос-компајлира на било ком ОС-у, док се десктоп клијент гради на macOS-у — нативни `.dmg` плус Windows и Linux крос-билдом (Windows директно, Linux у Docker контејнеру). На самим Windows/Linux системима скуп алата је другачији (види напомену испод).

**Заједничко (свака платформа):**

- **Go 1.25+** — обавезно за све.
- **Node.js** — за изградњу фронтенда десктоп клијента.
- **Алати десктоп клијента** — `go install github.com/wailsapp/wails/v2/cmd/wails@latest`.

**Десктоп клијент (хост — macOS):**

- **makensis** (`brew install makensis`) — Windows инсталери (NSIS), циљ `desktop-windows`.
- **Docker** — изградња за Linux у Debian контејнеру са WebKitGTK, циљ `desktop-linux`.

**Мобилне апликације:**

- **Xcode + XcodeGen** — Apple апликације (само на macOS-у).
- **Android SDK + NDK + Gradle**, **gomobile** — Android.

> **Изградња ван macOS-а.** Демон се гради свуда, без ограничења. Десктоп клијент за Linux/Windows може се изградити и нативно — директно преко `wails build` са системским зависностима платформе (на Linux-у — dev пакети GTK 3 и WebKit2GTK; на Windows-у — WebView2); за то не постоје посебни `make` циљеви. Циљ `desktop-linux` (Docker) при том ради са било ког хоста.

### Демон

```bash
make daemon                       # за тренутни ОС → dist/<os>-<arch>/discodrive
make daemon OS=linux ARCH=arm64   # крос-компилација (чист Go, без CGO)
make daemon-all                   # оно што излази у издањима: linux amd64 + arm64
```

### Десктоп клијент

```bash
make dmg-macos VERSION=x.y.z  # нативна macOS апликација, потписана + нотаризована → dist/DiscoDrive-<верзија>-macos.dmg
make desktop-windows      # Windows .exe + NSIS         → dist/windows/   (крос-билд са macOS-а)
make desktop-linux        # Linux (преко Docker-а, било који хост) → dist/linux/
```

### Мобилне апликације

```bash
make app-android            # Android, пун UI
make app-macos              # macOS апликација (Xcode)
make app-ios                # iOS апликација (Xcode)
make bind-ios               # само gomobile биндинг за Apple
make bind-android           # само gomobile биндинг за Android
```

Артефакти билда смештају се у `dist/`. Потпуна листа циљева — `make help`.

---

## Лиценца и комерцијална употреба

DiscoDrive се дистрибуира као **source-available** под лиценцом [PolyForm Noncommercial License 1.0.0](../LICENSE).

- ✅ **Бесплатно за сваку некомерцијалну употребу** — постави га за себе, породицу, хоби, учење или експерименте. Управо због тога је и направљен.
- ✅ **Мењај како год хоћеш** — уз услов да задржиш обавезно навођење ауторства.
- ❌ **Комерцијална употреба није дозвољена.**

Треба ти комерцијална употреба? Доступна је засебна комерцијална лиценца — пиши на [info@discodrive.app](mailto:info@discodrive.app).

---

## ❤️ Подржи пројекат

DiscoDrive се развија сопственим снагама, без инвестиција. Повратне информације и предлози су добродошли — пиши на [info@discodrive.app](mailto:info@discodrive.app).

А ако ти се DiscoDrive свиђа и желиш да расте и даље — подржи пројекат:

- **[Дај звездицу на GitHub-у](https://github.com/discodrive-cloud/discodrive-apps)** ⭐
- **[Ko-fi](https://ko-fi.com/kosmosoid)**
- **[Boosty](https://boosty.to/kosmosoid/donate)**
- **[Криптовалуте](https://nowpayments.io/donation?api_key=7P893T0-48B4KZH-Q6PXBBT-D79X9TK)** — преко NOWPayments

Хвала! Сваки допринос помаже пројекту да иде напред.
