<p align="center">
  <img src="img/dd_logo.png" alt="DiscoDrive" width="160">
</p>

# DiscoDrive Apps

[English](../README.md) · [Deutsch](README.de.md) · [Українська](README.uk.md) · [**Français**](README.fr.md) · [Español](README.es.md) · [Русский](README.ru.md) · [Српски](README.sr.md)

**Les applis clientes DiscoDrive — pour tous vos appareils.** Un démon de synchronisation en arrière-plan, un client de bureau et des applis mobiles natives dans un seul dépôt.

Ceci est le dépôt des clients pour le [serveur DiscoDrive](https://github.com/discodrive-cloud/discodrive) — votre cloud personnel pour fichiers, photos, calendriers, contacts, tâches, musique et livres.

Multiplateforme : macOS, Windows, Linux, Android et iOS. Un seul `Makefile` construit la bonne variante pour le bon OS.

---

## Fonctionnalités

### 🔄 Démon de synchronisation

Synchronisation bidirectionnelle de dossier en arrière-plan, façon Dropbox : un dossier local ↔ le serveur. Ce qui est synchronisé — un seul dossier ou toute la racine du stockage — se configure **sur le serveur**. Publié pour **Linux** (serveurs et NAS) ; sur ordinateurs et téléphones, la synchronisation de dossiers est intégrée aux applis.

- **Sans interface (headless)** — fonctionne sans interface graphique, idéal pour serveurs et NAS.
- **Coffre E2E** — chiffrement côté client dans un format compatible [Cryptomator](https://cryptomator.org) : les fichiers sont chiffrés sur l’appareil avant d’être envoyés.
- **Aucune perte de données** — si le même fichier change à deux endroits en même temps, une copie de conflit est créée au lieu d’un écrasement silencieux.
- **Démarrage automatique à l’ouverture de session.**

### 🖥️ Client de bureau

Une appli graphique avec un modèle **à la demande** : l’appli native sur macOS (DiscoDrive dans le Finder), l’appli Wails sur Windows et Linux.

- **Parcourir tout le stockage** — toute l’arborescence des fichiers est visible.
- **Téléverser et télécharger** fichiers et dossiers, gérer les coffres E2E directement dans l’appli.
- **Appairage au serveur** en quelques clics.
- **Zone de notification système** et démarrage automatique.
- **7 langues d’interface** — anglais, allemand, ukrainien, français, espagnol, russe et serbe.

### 📱 Applis mobiles

- **Clients complets** — `android-discodrive` (Android) et `ios` (iOS) : accès à la demande à tout le stockage.
- **Folder-sync** — sur Android, intégré au client complet (Réglages → Synchronisation du dossier) ; `ios-fastsync` est l’appli iOS minimale pour la synchronisation complète d’un dossier choisi.
- **Envoi automatique des photos** — iOS et Android envoient d'eux-mêmes les nouvelles photos et vidéos sur votre serveur, prêtes pour sa galerie photo. Sur iOS, les Live Photos arrivent avec leur vidéo et les photos retouchées avec leur original, et ce qui est déjà sur le serveur n'est pas renvoyé.

---

## Builds prêts à l’emploi

Des clients de bureau prêts à l’emploi pour macOS, Windows et Linux, le démon Linux ainsi qu’un `.apk` pour Android sont publiés sur la page des releases :

### 👉 [github.com/discodrive-cloud/discodrive-apps/releases](https://github.com/discodrive-cloud/discodrive-apps/releases)

- **macOS** (`.dmg`) est signé avec un Developer ID et notarisé par Apple : il s’ouvre sans avertissement. **Windows** (`.exe` + installateur) n’est **pas signé** : au premier lancement, SmartScreen affichera un avertissement.
- **iOS** — à installer depuis l’[App Store](https://apps.apple.com/us/app/discodrive-personal-cloud/id6821574934).
- **Android** — à installer depuis [Google Play](https://play.google.com/store/apps/details?id=org.discodrive.android). La version Google Play n’a pas de synchronisation de dossier (Play restreint l’accès à tous les fichiers) ; pour cela, utilisez l’`.apk` ci-dessous.
- **Android `.apk`** avec synchronisation de dossier se met à jour tout seul avec [Obtainium](https://obtainium.imranr.dev) : ouvrez [ce lien](https://apps.obtainium.imranr.dev/redirect?r=obtainium://app/%7B%22id%22%3A%22org.discodrive.android%22%2C%22url%22%3A%22https%3A%2F%2Fgithub.com%2Fdiscodrive-cloud%2Fdiscodrive-apps%22%2C%22author%22%3A%22discodrive-cloud%22%2C%22name%22%3A%22DiscoDrive%22%2C%22additionalSettings%22%3A%22%7B%5C%22apkFilterRegEx%5C%22%3A%5C%22-full-release%5C%5C%5C%5C.apk%24%5C%22%7D%22%7D) sur le téléphone, Obtainium ajoute DiscoDrive, choisit le bon `.apk` et propose chaque nouvelle release.

### 🍺 Homebrew

L’appli macOS et le démon Linux peuvent aussi être installés depuis notre tap Homebrew :

```sh
brew tap discodrive-cloud/tap
brew trust discodrive-cloud/tap   # uniquement pour les versions récentes de Homebrew
brew install --cask discodrive      # appli macOS
brew install discodrive-daemon      # démon de synchronisation (Linux)
```

Ensuite, appairez le démon avec votre serveur et activez le démarrage automatique :

```sh
discodrive pair --server https://votre-serveur.example
discodrive install    # ou `discodrive run` pour l’exécuter au premier plan
```

---

## Compilation depuis les sources

Si les builds prêts à l’emploi ne suffisent pas ou s’il vous faut une autre plateforme — compilez vous-même. `make doctor` indique quels outils sont installés et lesquels manquent.

### Ce qu’il faut

Les commandes et outils ci-dessous supposent **macOS comme système hôte** : le démon se compile de façon croisée sur n’importe quel OS, tandis que le client de bureau se construit sur macOS — un `.dmg` natif plus Windows et Linux en compilation croisée (Windows directement, Linux dans un conteneur Docker). Sur Windows/Linux eux-mêmes, l’ensemble d’outils diffère (voir la note ci-dessous).

**Commun (toute plateforme) :**

- **Go 1.25+** — requis pour tout.
- **Node.js** — pour construire le frontend du client de bureau.
- **Chaîne d’outils du client de bureau** — `go install github.com/wailsapp/wails/v2/cmd/wails@latest`.

**Client de bureau (hôte — macOS) :**

- **makensis** (`brew install makensis`) — installateurs Windows (NSIS), cible `desktop-windows`.
- **Docker** — build Linux dans un conteneur Debian avec WebKitGTK, cible `desktop-linux`.

**Applis mobiles :**

- **Xcode + XcodeGen** — applis Apple (macOS uniquement).
- **Android SDK + NDK + Gradle**, **gomobile** — Android.

> **Compiler hors macOS.** Le démon se compile partout, sans réserve. Le client de bureau pour Linux/Windows peut aussi se compiler nativement — directement via `wails build` avec les dépendances système de la plateforme (sous Linux — paquets de dev GTK 3 et WebKit2GTK ; sous Windows — WebView2) ; il n’y a pas de cibles `make` dédiées pour cela. La cible `desktop-linux` (Docker) fonctionne depuis n’importe quel hôte.

### Démon

```bash
make daemon                       # pour l’OS actuel → dist/<os>-<arch>/discodrive
make daemon OS=linux ARCH=arm64   # compilation croisée (Go pur, sans CGO)
make daemon-all                   # ce que livrent les releases : linux amd64 + arm64
```

### Client de bureau

```bash
make dmg-macos VERSION=x.y.z  # appli macOS native, signée + notarisée → dist/DiscoDrive-<version>-macos.dmg
make desktop-windows      # Windows .exe + NSIS         → dist/windows/   (compilation croisée depuis macOS)
make desktop-linux        # Linux (via Docker, tout hôte) → dist/linux/
```

### Applis mobiles

```bash
make app-android            # Android, UI complète
make app-macos              # appli macOS (Xcode)
make app-ios                # appli iOS (Xcode)
make bind-ios               # binding gomobile pour Apple uniquement
make bind-android           # binding gomobile pour Android uniquement
```

Les artefacts de build vont dans `dist/`. Liste complète des cibles — `make help`.

---

## Licence & usage commercial

DiscoDrive est **source-available** sous la licence [PolyForm Noncommercial License 1.0.0](../LICENSE).

- ✅ **Gratuit pour tout usage non commercial** — déployez-le pour vous-même, votre famille, vos loisirs, vos études ou vos expériences. C'est tout l'intérêt.
- ✅ **Modifiez-le comme bon vous semble** — à condition de conserver la mention d'attribution obligatoire.
- ❌ **L'usage commercial n'est pas autorisé.**

Besoin d'un usage commercial ? Une licence commerciale distincte est disponible — écrivez à [info@discodrive.app](mailto:info@discodrive.app).

---

## ❤️ Soutenir le projet

DiscoDrive est développé par ses propres moyens, sans investisseurs. Les retours et suggestions sont les bienvenus — écrivez à [info@discodrive.app](mailto:info@discodrive.app).

Et si DiscoDrive vous plaît et que vous souhaitez le voir grandir — soutenez le projet :

- **[Mettez une étoile sur GitHub](https://github.com/discodrive-cloud/discodrive-apps)** ⭐
- **[Ko-fi](https://ko-fi.com/kosmosoid)**
- **[Boosty](https://boosty.to/kosmosoid/donate)**
- **[Cryptomonnaie](https://nowpayments.io/donation?api_key=7P893T0-48B4KZH-Q6PXBBT-D79X9TK)** — via NOWPayments

Merci ! Chaque contribution fait avancer le projet.
