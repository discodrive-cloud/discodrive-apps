<p align="center">
  <img src="img/dd_logo.png" alt="DiscoDrive" width="160">
</p>

# DiscoDrive Apps

[English](../README.md) · [Deutsch](README.de.md) · [**Українська**](README.uk.md) · [Français](README.fr.md) · [Español](README.es.md) · [Русский](README.ru.md) · [Српски](README.sr.md)

**Клієнтські застосунки DiscoDrive — для всіх Ваших пристроїв.** Фоновий демон-синхронізатор, десктоп-клієнт і нативні мобільні застосунки в одному репозиторії.

Це репозиторій клієнтів до [сервера DiscoDrive](https://github.com/discodrive-cloud/discodrive) — Вашої особистої хмари для файлів, фото, календарів, контактів, завдань, музики та книг.

Кросплатформність: macOS, Windows, Linux, Android та iOS. Один `Makefile` збирає потрібний варіант під потрібну ОС.

---

## Можливості

### 🔄 Демон-синхронізатор

Фонова двостороння синхронізація теки за моделлю «як Dropbox»: локальна тека ↔ сервер. Що саме синхронізувати — окрему теку чи весь корінь сховища — задається в налаштуваннях **на сервері**. Випускається для **Linux** (сервери та NAS); на десктопах і телефонах синхронізацію тек вбудовано в застосунки.

- **Headless** — працює без графічного інтерфейсу, ідеальний для серверів і NAS.
- **E2E-сейф** — клієнтське шифрування у [Cryptomator](https://cryptomator.org)-сумісному форматі: файли шифруються на пристрої перед надсиланням.
- **Захист від втрати даних** — якщо той самий файл змінюється у двох місцях одночасно, створюється конфліктна копія, а не мовчазний перезапис.
- **Автозапуск при вході в систему.**

### 🖥️ Десктоп-клієнт

Застосунок із графічним інтерфейсом з моделлю **на вимогу**: на macOS — нативний застосунок (DiscoDrive у Finder), на Windows і Linux — застосунок на Wails.

- **Перегляд усього сховища** — видно все дерево файлів.
- **Завантаження та вивантаження** файлів і тек, керування E2E-сейфами просто із застосунку.
- **Прив’язка до сервера** у пару кліків.
- **Системний трей** та автозапуск.
- **7 мов інтерфейсу** — англійська, німецька, українська, французька, іспанська, російська та сербська.

### 📱 Мобільні застосунки

- **Повні клієнти** — `android-discodrive` (Android) та `ios` (iOS): доступ на вимогу до всього сховища.
- **Folder-sync** — на Android вбудований у повний клієнт (Налаштування → Синхронізація теки); `ios-fastsync` — мінімальний застосунок для iOS для повної синхронізації обраної теки.
- **Автозавантаження фото** — iOS та Android самі надсилають нові фото й відео на Ваш сервер, одразу до його фотогалереї. На iOS Live Photos завантажуються разом із відео, а відредаговані фото — разом з оригіналом; те, що вже є на сервері, повторно не надсилається.

---

## Готові збірки

Готові десктоп-клієнти під macOS, Windows і Linux, демон під Linux та `.apk` для Android публікуються на сторінці релізів:

### 👉 [github.com/discodrive-cloud/discodrive-apps/releases](https://github.com/discodrive-cloud/discodrive-apps/releases)

- **macOS** (`.dmg`) підписаний Developer ID і нотаризований Apple — відкривається без попереджень. **Windows** (`.exe` + інсталятор) **не підписаний**: під час першого запуску SmartScreen покаже попередження.
- **iOS** — встановлюється з [App Store](https://apps.apple.com/us/app/discodrive-personal-cloud/id6821574934).
- **Android** — встановлюється з [Google Play](https://play.google.com/store/apps/details?id=org.discodrive.android). У версії з Google Play немає синхронізації папки (Play обмежує доступ до всіх файлів) — для неї є `.apk` нижче.
- **Android `.apk`** із синхронізацією папки оновлюється сам через [Obtainium](https://obtainium.imranr.dev): відкрийте [це посилання](https://apps.obtainium.imranr.dev/redirect?r=obtainium://app/%7B%22id%22%3A%22org.discodrive.android%22%2C%22url%22%3A%22https%3A%2F%2Fgithub.com%2Fdiscodrive-cloud%2Fdiscodrive-apps%22%2C%22author%22%3A%22discodrive-cloud%22%2C%22name%22%3A%22DiscoDrive%22%2C%22additionalSettings%22%3A%22%7B%5C%22apkFilterRegEx%5C%22%3A%5C%22-full-release%5C%5C%5C%5C.apk%24%5C%22%7D%22%7D) на телефоні — Obtainium додасть DiscoDrive, вибере потрібний `.apk` і пропонуватиме кожен новий реліз.

### 🍺 Homebrew

Застосунок для macOS і демон під Linux можна також установити з нашого Homebrew tap:

```sh
brew tap discodrive-cloud/tap
brew trust discodrive-cloud/tap   # лише для свіжих версій Homebrew
brew install --cask discodrive      # застосунок для macOS
brew install discodrive-daemon      # демон синхронізації (Linux)
```

Потім під’єднайте демон до сервера й увімкніть автозапуск:

```sh
discodrive pair --server https://your-server.example
discodrive install    # або `discodrive run` — запуск у консолі
```

---

## Збірка з джерел

Якщо готових збірок недостатньо або потрібна інша платформа — зберіть вручну. `make doctor` покаже, які інструменти встановлено, а яких бракує.

### Що потрібно

Команди та інструменти нижче розраховані на **macOS як хост-систему**: демон крос-компілюється на будь-якій ОС, а десктоп-клієнт збирається на macOS — нативний `.dmg` плюс Windows і Linux крос-збіркою (Windows — напряму, Linux — у Docker-контейнері). На самих Windows/Linux набір інструментів буде іншим (див. примітку нижче).

**Спільне (будь-яка платформа):**

- **Go 1.25+** — обов’язково для всього.
- **Node.js** — для збірки фронтенду десктоп-клієнта.
- **Тулчейн десктоп-клієнта** — `go install github.com/wailsapp/wails/v2/cmd/wails@latest`.

**Десктоп-клієнт (хост — macOS):**

- **makensis** (`brew install makensis`) — Windows-інсталятори (NSIS), ціль `desktop-windows`.
- **Docker** — збірка під Linux у Debian-контейнері з WebKitGTK, ціль `desktop-linux`.

**Мобільні застосунки:**

- **Xcode + XcodeGen** — застосунки Apple (лише на macOS).
- **Android SDK + NDK + Gradle**, **gomobile** — Android.

> **Збірка не на macOS.** Демон збирається на будь-якій ОС без застережень. Десктоп-клієнт під Linux/Windows можна зібрати й нативно — напряму через `wails build` із системними залежностями платформи (на Linux — dev-пакети GTK 3 і WebKit2GTK; на Windows — WebView2); окремих `make`-цілей під це немає. Ціль `desktop-linux` (Docker) при цьому працює з будь-якого хоста.

### Демон

```bash
make daemon                       # під поточну ОС → dist/<os>-<arch>/discodrive
make daemon OS=linux ARCH=arm64   # крос-компіляція (чистий Go, без CGO)
make daemon-all                   # те, що виходить у релізах: linux amd64 + arm64
```

### Десктоп-клієнт

```bash
make dmg-macos VERSION=x.y.z  # нативний застосунок macOS, підписаний + нотаризований → dist/DiscoDrive-<версія>-macos.dmg
make desktop-windows      # Windows .exe + NSIS         → dist/windows/   (крос-збірка з macOS)
make desktop-linux        # Linux (через Docker, будь-який хост) → dist/linux/
```

### Мобільні застосунки

```bash
make app-android            # Android, повний UI
make app-macos              # застосунок macOS (Xcode)
make app-ios                # застосунок iOS (Xcode)
make bind-ios               # лише gomobile-біндинг для Apple
make bind-android           # лише gomobile-біндинг для Android
```

Артефакти збірки складаються в `dist/`. Повний перелік цілей — `make help`.

---

## Ліцензія та комерційне використання

DiscoDrive поширюється як **source-available** за ліцензією [PolyForm Noncommercial License 1.0.0](../LICENSE).

- ✅ **Безкоштовно для будь-якого некомерційного використання** — розгортай для себе, родини, хобі, навчання чи експериментів. Заради цього все й зроблено.
- ✅ **Змінюй як завгодно** — за умови збереження обов'язкового зазначення авторства.
- ❌ **Комерційне використання заборонено.**

Потрібне комерційне використання? Окрема комерційна ліцензія доступна — напиши на [info@discodrive.app](mailto:info@discodrive.app).

---

## ❤️ Підтримати проєкт

DiscoDrive розвивається власними силами, без інвестицій. Відгуки та пропозиції вітаються — пиши на [info@discodrive.app](mailto:info@discodrive.app).

А якщо тобі подобається DiscoDrive і хочеться, щоб він ріс і далі — підтримай проєкт:

- **[Постав зірку на GitHub](https://github.com/discodrive-cloud/discodrive-apps)** ⭐
- **[Ko-fi](https://ko-fi.com/kosmosoid)**
- **[Boosty](https://boosty.to/kosmosoid/donate)**
- **[Криптовалюта](https://nowpayments.io/donation?api_key=7P893T0-48B4KZH-Q6PXBBT-D79X9TK)** — через NOWPayments

Дякую! Кожен внесок допомагає проєкту рухатися вперед.
