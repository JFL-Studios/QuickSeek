# QuickSeek — Application mobile Flutter (`frontend/`)

Application mobile multijoueur **QuickSeek** (thème **Exploration**, Riverpod + `go_router`), alignée sur le contrat backend [`../backend/docs/api.md`](../backend/docs/api.md).

> **Phase 1 actuelle** : toute la boucle de jeu fonctionne **sans caméra** (validation simulée au toucher derrière l'interface `ObjectDetector`, qui accueillera la détection caméra en phase 2).

---

## 1. Prérequis et commandes de développement

- **Flutter** 3.38+ (Dart 3.10+)

```powershell
cd frontend

# Installer les dépendances
flutter pub get

# Analyse statique (doit retourner 0 problème)
flutter analyze

# Lancer tous les tests unitaires et widgets
flutter test

# Régénérer les fichiers Freezed / JSON (seulement si tu modifies lib/data/models/ ou game_state.dart)
dart run build_runner build --delete-conflicting-outputs
```

---

## 2. Comment utiliser l'application

1. **Accueil**
   - **Lancer une expédition** : choisis un pseudonyme (1 à 24 caractères) pour créer une partie et obtenir un code à 6 caractères. Tu deviens le **Guide** (hôte).
   - **Rejoindre une équipe** : entre le code à 6 caractères (ou ouvre un lien profond `quickseek://join/K7QF3X`), vérifie l'aperçu de la partie puis entre ton pseudonyme.
   - **Reprendre l'expédition** : si tu fermes l'app en cours de partie, une carte de reprise s'affiche au prochain lancement tant que la session existe encore sur le serveur.
2. **Camp de base (lobby)**
   - Affiche le code en grand, un **QR code** à montrer aux joueurs et un bouton **Partager**.
   - **Guide uniquement** : touche les tuiles de résumé pour modifier les paramètres (générés dynamiquement depuis le serveur), fais un **appui long** sur un joueur pour l'exclure, puis appuie sur **Partir en expédition**.
3. **Compte à rebours → Balise**
   - Le nom de l'objet à trouver et son indice s'affichent dans la langue du téléphone (`fr` / `en`).
   - En Phase 1, le bouton **Valider la trouvaille** s'active 1 seconde après le début de la manche (délai anti-triche `TOO_FAST` du serveur) et envoie une validation simulée.
   - Le bouton **Plus (`⋮`)** permet de quitter la partie (tous) ou de **Passer la balise** / **Terminer l'expédition** (Guide).
4. **Balise trouvée / Résultats → Sommet final**
   - Affiche tes points, ton rang, le temps mis et le classement en direct jusqu'à la balise suivante.
   - Au **Sommet**, retrouve le podium en montagnes, la balise la plus rapide, tes statistiques personnelles, le bouton **Partager** et **Nouvelle expédition** (Guide).

### Jouer seul en local avec des bots

Tu peux tester toute une partie multijoueur avec ton téléphone seul en lançant des bots côté backend :

```powershell
cd backend
go run ./cmd/fakeplayer -url http://localhost:8080 -code K7QF3X -bots 3
# ou contre Fly.io :
go run ./cmd/fakeplayer -url https://quickseek.fly.dev -code K7QF3X -bots 3
```

---

## 3. Tester l'application sur ton téléphone Android

### Méthode 1 — En USB avec `flutter run` (recommandée pour tester et déboguer)

1. **Activer le débogage USB sur ton téléphone Android** :
   - Va dans **Paramètres → À propos du téléphone**.
   - Appuie **7 fois** sur **Numéro de build** jusqu'au message *« Vous êtes maintenant développeur »*.
   - Va dans **Paramètres → Système → Options pour les développeurs** et active **Débogage USB**.
2. **Brancher le téléphone au PC** :
   - Branche le câble USB et accepte la fenêtre *« Autoriser le débogage USB ? »* sur le téléphone.
   - Vérifie que Flutter voit ton téléphone :
     ```powershell
     cd frontend
     flutter devices
     ```
3. **Lancer l'application selon le backend visé** :

   - **Option A — Contre le backend déployé sur Fly.io (le plus simple)** :
     ```powershell
     flutter run --dart-define=API_URL=https://quickseek.fly.dev
     ```

   - **Option B — Contre le backend local via câble USB sans souci de Wi-Fi (`adb reverse`, très fiable)** :
     ```powershell
     # Terminal 1 : lancer le backend Go local
     cd backend
     go run ./cmd/server

     # Terminal 2 : rediriger le port 8080 du téléphone vers ton PC via USB
     adb reverse tcp:8080 tcp:8080
     cd frontend
     flutter run --dart-define=API_URL=http://127.0.0.1:8080
     ```

   - **Option C — Contre le backend local sur le même Wi-Fi** :
     - Lance le backend (`cd backend && go run ./cmd/server`).
     - Trouve l'adresse IP locale de ton PC avec `ipconfig` (ligne *Adresse IPv4*, ex. `192.168.1.42`) et autorise le port `8080` dans le pare-feu Windows si demandé.
     - Lance :
       ```powershell
       cd frontend
       flutter run --dart-define=API_URL=http://192.168.1.42:8080
       ```
     - *(Le trafic HTTP en clair est déjà autorisé en mode **debug** uniquement dans `android/app/src/debug/AndroidManifest.xml`.)*

---

### Méthode 2 — Télécharger ou construire un APK (pratique pour partager aux coéquipiers / jury)

**Option automatique (GitHub Releases)** — à chaque push sur `prod`, tag `v*`, ou lancement manuel du workflow **Release Android APK** (`.github/workflows/app-release.yml`), l'APK est compilé et publié automatiquement sur GitHub Releases à une URL fixe :

- `https://github.com/jayson-poirier/QuickSeek/releases/latest/download/quickseek.apk`

**Option manuelle en local** :

```powershell
cd frontend
flutter build apk --release --dart-define=API_URL=https://quickseek.fly.dev
```

- L'APK généré se trouve dans : `frontend/build/app/outputs/flutter-apk/app-release.apk` (il est aussi produit en artefact `quickseek-apk` sur chaque PR par `.github/workflows/app-ci.yml`).
- Ouvre le fichier `.apk` sur ton téléphone Android et autorise l'installation depuis des sources inconnues.
- **Important** : en mode `--release`, Android bloque le HTTP non chiffré — utilise toujours une URL `https://...` (ex. `https://quickseek.fly.dev`).
