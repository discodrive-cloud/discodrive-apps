<p align="center">
  <img src="img/dd_logo.png" alt="DiscoDrive" width="160">
</p>

# DiscoDrive Apps

[English](../README.md) · [Deutsch](README.de.md) · [Українська](README.uk.md) · [Français](README.fr.md) · [Español](README.es.md) · [**Русский**](README.ru.md) · [Српски](README.sr.md)

**Клиентские приложения DiscoDrive — для всех Ваших устройств.** Фоновый демон-синхронизатор, десктоп-клиент и нативные мобильные приложения в одном репозитории.

Это репозиторий клиентов к [серверу DiscoDrive](https://github.com/discodrive-cloud/discodrive) — Вашему личному облаку для файлов, фото, календарей, контактов, задач, музыки и книг.

Кросс-платформенность: macOS, Windows, Linux, Android и iOS. Один `Makefile` собирает нужный вариант под нужную ОС.

---

## Возможности

### 🔄 Демон-синхронизатор

Фоновая двусторонняя синхронизация папки по модели "как Dropbox": локальная папка ↔ сервер. Что именно синхронизировать — отдельную папку или весь корень хранилища — задаётся в настройках **на сервере**. Выпускается для **Linux** (серверы и NAS); на десктопах и телефонах синхронизация папок встроена в приложения.

- **Headless** — работает без графического интерфейса, идеален для серверов и NAS.
- **E2E-сейф** — клиентское шифрование на [Cryptomator](https://cryptomator.org)-совместимом формате: файлы шифруются на устройстве до отправки.
- **Защита от потери данных** — при одновременном изменении файла в двух местах создаётся конфликтная копия, а не молчаливая перезапись.
- **Автозапуск при входе в систему.**

### 🖥️ Десктоп-клиент

GUI-приложение с моделью **по-требованию**: на macOS — нативное приложение (DiscoDrive в Finder), на Windows и Linux — приложение на Wails.

- **Просмотр всего хранилища** — видно всё дерево файлов.
- **Загрузка и выгрузка** файлов и папок, управление E2E-сейфами прямо из приложения.
- **Привязка к серверу** в пару кликов.
- **Системный трей** и автозапуск.
- **7 языков интерфейса** — английский, немецкий, украинский, французский, испанский, русский и сербский.

### 📱 Мобильные приложения

- **Полные клиенты** — `android-discodrive` (Android) и `ios` (iOS): on-demand-доступ ко всему хранилищу.
- **Folder-sync** — на Android встроен в полный клиент (Настройки → Синхронизация папки); `ios-fastsync` — минимальное приложение для iOS для полной синхронизации выбранной папки.
- **Автозагрузка фото** — iOS и Android сами отправляют новые фото и видео на Ваш сервер, прямо в его фотогалерею. На iOS Live Photos загружаются вместе с видео, а отредактированные фото — вместе с оригиналом; то, что уже есть на сервере, повторно не отправляется.

---

## Готовые сборки

Собранные десктоп-клиенты под macOS, Windows и Linux, демон под Linux и `.apk` для Android публикуются на странице релизов:

### 👉 [github.com/discodrive-cloud/discodrive-apps/releases](https://github.com/discodrive-cloud/discodrive-apps/releases)

- **macOS** (`.dmg`) подписан Developer ID и нотаризован Apple — открывается без предупреждений. **Windows** (`.exe` + установщик) **не подписан**: при первом запуске SmartScreen покажет предупреждение.
- **iOS** — устанавливается из [App Store](https://apps.apple.com/us/app/discodrive-personal-cloud/id6821574934).
- **Android** — устанавливается из [Google Play](https://play.google.com/store/apps/details?id=org.discodrive.android). В версии из Google Play нет синхронизации папки (Play ограничивает доступ ко всем файлам) — для неё есть `.apk` ниже.
- **Android `.apk`** с синхронизацией папки обновляется сам через [Obtainium](https://obtainium.imranr.dev): откройте [эту ссылку](https://apps.obtainium.imranr.dev/redirect?r=obtainium://app/%7B%22id%22%3A%22org.discodrive.android%22%2C%22url%22%3A%22https%3A%2F%2Fgithub.com%2Fdiscodrive-cloud%2Fdiscodrive-apps%22%2C%22author%22%3A%22discodrive-cloud%22%2C%22name%22%3A%22DiscoDrive%22%2C%22additionalSettings%22%3A%22%7B%5C%22apkFilterRegEx%5C%22%3A%5C%22-full-release%5C%5C%5C%5C.apk%24%5C%22%7D%22%7D) на телефоне — Obtainium добавит DiscoDrive, выберет нужный `.apk` и будет предлагать каждый новый релиз.

### 🍺 Homebrew

Приложение для macOS и демон под Linux можно также установить из нашего Homebrew tap:

```sh
brew tap discodrive-cloud/tap
brew trust discodrive-cloud/tap   # только для свежих версий Homebrew
brew install --cask discodrive      # приложение для macOS
brew install discodrive-daemon      # демон синхронизации (Linux)
```

Затем подключите демон к серверу и включите автозапуск:

```sh
discodrive pair --server https://your-server.example
discodrive install    # либо `discodrive run` — запуск в консоли
```

---

## Сборка из исходников

Если готовых сборок недостаточно или нужна другая платформа — соберите вручную. `make doctor` покажет, какие инструменты установлены, а каких не хватает.

### Что нужно

Команды и инструменты ниже рассчитаны на **macOS как хост-систему**: демон кросс-компилируется на любой ОС, а десктоп-клиент собирается на macOS — нативный `.dmg` плюс Windows и Linux кросс-сборкой (Windows — напрямую, Linux — в Docker-контейнере). На самих Windows/Linux набор инструментов будет другим (см. примечание ниже).

**Общее (любая платформа):**

- **Go 1.25+** — обязательно для всего.
- **Node.js** — для сборки фронтенда десктоп-клиента.
- **Тулчейн десктоп-клиента** — `go install github.com/wailsapp/wails/v2/cmd/wails@latest`.

**Десктоп-клиент (хост — macOS):**

- **makensis** (`brew install makensis`) — Windows-установщики (NSIS), цель `desktop-windows`.
- **Docker** — сборка под Linux в Debian-контейнере с WebKitGTK, цель `desktop-linux`.

**Мобильные приложения:**

- **Xcode + XcodeGen** — приложения Apple (только на macOS).
- **Android SDK + NDK + Gradle**, **gomobile** — Android.

> **Сборка не на macOS.** Демон собирается на любой ОС без оговорок. Десктоп-клиент под Linux/Windows можно собрать и нативно — напрямую через `wails build` с системными зависимостями платформы (на Linux — dev-пакеты GTK 3 и WebKit2GTK; на Windows — WebView2); отдельных `make`-целей под это нет. Цель `desktop-linux` (Docker) при этом работает с любого хоста.

### Демон

```bash
make daemon                       # под текущую ОС → dist/<os>-<arch>/discodrive
make daemon OS=linux ARCH=arm64   # кросс-компиляция (чистый Go, без CGO)
make daemon-all                   # то, что выходит в релизах: linux amd64 + arm64
```

### Десктоп-клиент

```bash
make dmg-macos VERSION=x.y.z  # нативное macOS-приложение, подписано + нотаризовано → dist/DiscoDrive-<версия>-macos.dmg
make desktop-windows      # Windows .exe + NSIS         → dist/windows/   (кросс-сборка с macOS)
make desktop-linux        # Linux (через Docker, любой хост) → dist/linux/
```

### Мобильные приложения

```bash
make app-android            # Android, полный UI
make app-macos              # macOS app (Xcode)
make app-ios                # iOS app (Xcode)
make bind-ios               # только gomobile-биндинг для Apple
make bind-android           # только gomobile-биндинг для Android
```

Артефакты сборки складываются в `dist/`. Полный список целей — `make help`.

---

## Лицензия и коммерческое использование

DiscoDrive распространяется как **source-available** под лицензией [PolyForm Noncommercial License 1.0.0](../LICENSE).

- ✅ **Бесплатно для любого некоммерческого использования** — разворачивайте для себя, семьи, для хобби, учёбы или экспериментов. Ради этого всё и сделано.
- ✅ **Изменяйте как угодно** — при условии сохранения обязательного указания авторства.
- ❌ **Коммерческое использование запрещено.**

Нужно коммерческое использование? Доступна отдельная коммерческая лицензия — напишите на [info@discodrive.app](mailto:info@discodrive.app).

---

## ❤️ Поддержать проект

DiscoDrive развивается своими силами, без инвестиций. Отзывы и предложения приветствуются — пишите на [info@discodrive.app](mailto:info@discodrive.app).

А если Вам нравится DiscoDrive и хочется, чтобы он рос и дальше — поддержите проект:

- **[Поставьте звезду на GitHub](https://github.com/discodrive-cloud/discodrive-apps)** ⭐
- **[Boosty](https://boosty.to/kosmosoid/donate)**
- **[Ko-fi](https://ko-fi.com/kosmosoid)**
- **[Криптовалюта](https://nowpayments.io/donation?api_key=7P893T0-48B4KZH-Q6PXBBT-D79X9TK)** — через NOWPayments

Спасибо! Каждый вклад помогает проекту двигаться вперёд.
