# Laboratoire de reconnaissance de mouvements

`apps/motion_recognition_lab` sert à valider `packages/motion_recognition` sur un vrai téléphone :
- aperçu caméra avant par défaut (avec bouton avant/arrière) et squelette superposé ;
- sélection des défis du catalogue (**Jumping jacks**, **Sauts**, **Push-ups**, **Mouvement 6-7**) ou mode **Squelette libre** pour la calibration ;
- réglage du nombre de répétitions, compteur en direct, état interne du détecteur et bannière de réussite (répétitions, points de base, temps mis) ;
- **calibration en direct** : rotation appliquée au dessin (`auto` / 0° / 90° / 180° / 270°), miroir (`auto` / activé / désactivé) et rotation envoyée à MediaPipe (`auto` / 0° / 90° / 180° / 270°), avec affichage de la transformation effective.

## Lancer sur un téléphone Android

1. Depuis la racine `game_logic` :
   ```bash
   flutter pub get
   ```
2. Depuis ce dossier (`apps/motion_recognition_lab`) :
   ```bash
   dart run mediapipe_core:bundle_models
   ```
3. Lancer en mode release sur l'appareil branché (`flutter devices` pour voir son identifiant) :
   ```bash
   flutter run --release -d <android>
   ```

> **Astuce Windows** : si `flutter` et `dart` ne sont pas dans le `PATH`, appelez-les par leur chemin complet (ex. `C:\Users\loick\flutterTest\flutter\bin\flutter.bat`).

## Calibration sur un nouvel appareil

Lancez le mode **Squelette libre (calibration)** puis ajustez les boutons de calibration en bas de l'écran jusqu'à ce que le squelette suive exactement votre corps (bras gauche à gauche sur l'aperçu, tête en haut). Notez les valeurs affichées (`dessin`, `miroir`, `envoyée`) pour les reporter dans la règle par défaut de `PoseTransform`.
