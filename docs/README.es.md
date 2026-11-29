<p align="center">
  <img src="img/dd_logo.png" alt="DiscoDrive" width="160">
</p>

# DiscoDrive Apps

[English](../README.md) · [Deutsch](README.de.md) · [Українська](README.uk.md) · [Français](README.fr.md) · [**Español**](README.es.md) · [Русский](README.ru.md) · [Српски](README.sr.md)

**Las apps cliente de DiscoDrive — para todos tus dispositivos.** Un demonio de sincronización en segundo plano, un cliente de escritorio y apps móviles nativas en un solo repositorio.

Este es el repositorio de los clientes del [servidor DiscoDrive](https://github.com/discodrive-cloud/discodrive) — tu nube personal para archivos, fotos, calendarios, contactos, tareas, música y libros.

Multiplataforma: macOS, Windows, Linux, Android y iOS. Un único `Makefile` compila la variante adecuada para cada SO.

---

## Funciones

### 🔄 Demonio de sincronización

Sincronización bidireccional de carpetas en segundo plano, al estilo Dropbox: una carpeta local ↔ el servidor. Qué se sincroniza —una carpeta concreta o toda la raíz del almacenamiento— se configura **en el servidor**. Se publica para **Linux** (servidores y NAS); en escritorios y teléfonos la sincronización de carpetas está integrada en las apps.

- **Headless** — funciona sin interfaz gráfica, ideal para servidores y NAS.
- **Caja fuerte E2E** — cifrado del lado del cliente en un formato compatible con [Cryptomator](https://cryptomator.org): los archivos se cifran en el dispositivo antes de enviarse.
- **Nunca pierdas datos** — si el mismo archivo cambia en dos sitios a la vez, se crea una copia de conflicto en lugar de sobrescribir en silencio.
- **Inicio automático al iniciar sesión.**

### 🖥️ Cliente de escritorio

Una app gráfica con un modelo **bajo demanda**: la app nativa en macOS (DiscoDrive en Finder), la app Wails en Windows y Linux.

- **Explora todo el almacenamiento** — se ve todo el árbol de archivos.
- **Sube y descarga** archivos y carpetas, gestiona las cajas fuertes E2E desde la propia app.
- **Vincula con el servidor** en un par de clics.
- **Bandeja del sistema** e inicio automático.
- **7 idiomas de interfaz** — inglés, alemán, ucraniano, francés, español, ruso y serbio.

### 📱 Apps móviles

- **Clientes completos** — `android-discodrive` (Android) e `ios` (iOS): acceso bajo demanda a todo el almacenamiento.
- **Folder-sync** — en Android va integrado en el cliente completo (Ajustes → Sincronización de carpeta); `ios-fastsync` es la app mínima de iOS para la sincronización completa de una carpeta elegida.
- **Subida automática de fotos** — iOS y Android envían por sí solos las fotos y vídeos nuevos a tu servidor, listos para la galería de fotos del servidor. En iOS, las Live Photos llegan con su vídeo y las fotos editadas con su original, y lo que ya está en el servidor no se vuelve a enviar.

---

## Builds listos para usar

Los clientes de escritorio ya compilados para macOS, Windows y Linux, el demonio para Linux y un `.apk` para Android se publican en la página de releases:

### 👉 [github.com/discodrive-cloud/discodrive-apps/releases](https://github.com/discodrive-cloud/discodrive-apps/releases)

- **macOS** (`.dmg`) está firmado con Developer ID y notarizado por Apple, así que se abre sin advertencias. **Windows** (`.exe` + instalador) **no está firmado**: en el primer arranque SmartScreen mostrará una advertencia.
- **iOS** — se instala desde la [App Store](https://apps.apple.com/us/app/discodrive-personal-cloud/id6821574934).
- **Android** — se instala desde [Google Play](https://play.google.com/store/apps/details?id=org.discodrive.android). La versión de Google Play no tiene sincronización de carpetas (Play restringe el acceso a todos los archivos); para eso está el `.apk` de abajo.
- **Android `.apk`** con sincronización de carpetas se actualiza solo con [Obtainium](https://obtainium.imranr.dev): abre [este enlace](https://apps.obtainium.imranr.dev/redirect?r=obtainium://app/%7B%22id%22%3A%22org.discodrive.android%22%2C%22url%22%3A%22https%3A%2F%2Fgithub.com%2Fdiscodrive-cloud%2Fdiscodrive-apps%22%2C%22author%22%3A%22discodrive-cloud%22%2C%22name%22%3A%22DiscoDrive%22%2C%22additionalSettings%22%3A%22%7B%5C%22apkFilterRegEx%5C%22%3A%5C%22-full-release%5C%5C%5C%5C.apk%24%5C%22%7D%22%7D) en el teléfono y Obtainium añadirá DiscoDrive, elegirá el `.apk` correcto y ofrecerá cada nueva release.

### 🍺 Homebrew

La app de macOS y el demonio para Linux también pueden instalarse desde nuestro tap de Homebrew:

```sh
brew tap discodrive-cloud/tap
brew trust discodrive-cloud/tap   # solo en versiones recientes de Homebrew
brew install --cask discodrive      # app de macOS
brew install discodrive-daemon      # demonio de sincronización (Linux)
```

Después, empareja el demonio con tu servidor y activa el arranque automático:

```sh
discodrive pair --server https://tu-servidor.example
discodrive install    # o `discodrive run` para ejecutarlo en primer plano
```

---

## Compilar desde el código fuente

Si los builds listos no bastan o necesitas otra plataforma — compílalo tú mismo. `make doctor` muestra qué herramientas están instaladas y cuáles faltan.

### Qué necesitas

Los comandos y herramientas de abajo asumen **macOS como sistema anfitrión**: el demonio compila de forma cruzada en cualquier SO, mientras que el cliente de escritorio se compila en macOS — un `.dmg` nativo más Windows y Linux mediante compilación cruzada (Windows directamente, Linux en un contenedor Docker). En los propios Windows/Linux el conjunto de herramientas es distinto (ver la nota de abajo).

**Común (cualquier plataforma):**

- **Go 1.25+** — obligatorio para todo.
- **Node.js** — para compilar el frontend del cliente de escritorio.
- **Cadena de herramientas del cliente de escritorio** — `go install github.com/wailsapp/wails/v2/cmd/wails@latest`.

**Cliente de escritorio (anfitrión — macOS):**

- **makensis** (`brew install makensis`) — instaladores de Windows (NSIS), objetivo `desktop-windows`.
- **Docker** — compilación para Linux en un contenedor Debian con WebKitGTK, objetivo `desktop-linux`.

**Apps móviles:**

- **Xcode + XcodeGen** — apps de Apple (solo en macOS).
- **Android SDK + NDK + Gradle**, **gomobile** — Android.

> **Compilar fuera de macOS.** El demonio compila en todas partes, sin salvedades. El cliente de escritorio para Linux/Windows también puede compilarse de forma nativa — directamente con `wails build` y las dependencias de sistema de la plataforma (en Linux — paquetes de desarrollo de GTK 3 y WebKit2GTK; en Windows — WebView2); no hay objetivos `make` específicos para ello. El objetivo `desktop-linux` (Docker) funciona desde cualquier anfitrión.

### Demonio

```bash
make daemon                       # para el SO actual → dist/<os>-<arch>/discodrive
make daemon OS=linux ARCH=arm64   # compilación cruzada (Go puro, sin CGO)
make daemon-all                   # lo que incluyen las releases: linux amd64 + arm64
```

### Cliente de escritorio

```bash
make dmg-macos VERSION=x.y.z  # app nativa de macOS, firmada + notarizada → dist/DiscoDrive-<versión>-macos.dmg
make desktop-windows      # Windows .exe + NSIS         → dist/windows/   (compilación cruzada desde macOS)
make desktop-linux        # Linux (vía Docker, cualquier anfitrión) → dist/linux/
```

### Apps móviles

```bash
make app-android            # Android, UI completa
make app-macos              # app de macOS (Xcode)
make app-ios                # app de iOS (Xcode)
make bind-ios               # binding gomobile solo para Apple
make bind-android           # binding gomobile solo para Android
```

Los artefactos de compilación van a `dist/`. Lista completa de objetivos — `make help`.

---

## Licencia y uso comercial

DiscoDrive es **source-available** bajo la licencia [PolyForm Noncommercial License 1.0.0](../LICENSE).

- ✅ **Gratis para cualquier uso no comercial** — autoalójalo para ti, tu familia, aficiones, estudios o experimentos. Para eso está hecho.
- ✅ **Modifícalo como quieras** — siempre que conserves el aviso de atribución obligatorio.
- ❌ **El uso comercial no está permitido.**

¿Necesitas uso comercial? Hay disponible una licencia comercial aparte — escribe a [info@discodrive.app](mailto:info@discodrive.app).

---

## ❤️ Apoya el proyecto

DiscoDrive se desarrolla por sus propios medios, sin inversión externa. Los comentarios y sugerencias son bienvenidos — escribe a [info@discodrive.app](mailto:info@discodrive.app).

Y si te gusta DiscoDrive y quieres que siga creciendo — apoya el proyecto:

- **[Dale una estrella en GitHub](https://github.com/discodrive-cloud/discodrive-apps)** ⭐
- **[Ko-fi](https://ko-fi.com/kosmosoid)**
- **[Boosty](https://boosty.to/kosmosoid/donate)**
- **[Criptomonedas](https://nowpayments.io/donation?api_key=7P893T0-48B4KZH-Q6PXBBT-D79X9TK)** — a través de NOWPayments

¡Gracias! Cada aportación ayuda al proyecto a seguir adelante.
