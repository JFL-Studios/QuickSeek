# Design « Exploration » — QuickSeek

Résumé utilisable par un agent sans accès à claude.ai.
Référence visuelle : canvas https://claude.ai/artifact/L3eTZNYLJRvE1KSTkNfG5m, page « Exploration ». Détails d'écrans : `docs/plans/flutter-app-plan.md`, sections « Design system » et « Navigation et écrans ».

## Principes

- **Beige dominant, un seul vert.** Le vert forêt sert uniquement aux actions ; l'orange balise désigne la cible (objet, points, chrono).
- Pas de mode sombre, pas d'emojis dans l'interface, icônes d'un seul jeu au trait.
- Les écrans n'utilisent jamais une couleur en dur : `context.qs.forest`, etc., via un `ThemeExtension<QsColors>`.

## Couleurs

| Jeton | Hex | Usage |
| --- | --- | --- |
| `sand` (Sable) | `#F1E8D6` | Fond des écrans |
| `linen` (Lin) | `#FBF6EC` | Cartes, listes, panneau de mission |
| `kraft` | `#D8C6A3` | Bordures, pointillés, courbes de niveau |
| `forest` (Forêt) | `#2E5E45` | **Seule** couleur d'action : boutons principaux, onglet actif |
| `beacon` (Balise) | `#E07A2E` | La cible : balise, badges de points, chrono |
| `beaconText` | `#B4561A` | Orange foncé pour du petit texte sur fond clair |
| `bark` (Écorce) | `#2A2419` | Texte principal |
| `muted` | `#6B6250` | Texte secondaire |

Paires de contraste (au moins 4,5:1) : texte `linen` sur `forest`, texte `bark` sur `beacon`.

## Typographie

- **Big Shoulders Display** 800 et 900, en majuscules : titres, noms de balise, chronos, scores, code de partie.
- **Inter** 400 à 700 : tout le reste.
- TextTheme : `displayLarge` 50 (accueil), `headlineMedium` 40 (nom de la balise), `titleLarge` 24, `bodyLarge` 15, `labelSmall` 12 avec un espacement de 0,14 em (surtitres).
- Les polices sont livrées dans `assets/fonts`, pour ne rien télécharger pendant la démo.

## Formes et espacements

- Rayons : 14 (petits boutons), 18 (boutons), 22 à 26 (tuiles et cartes).
- Grille de 4 pt, marge d'écran de 20.
- Cibles tactiles d'au moins 44 × 44.

## Composants (`core/widgets`)

QsLogo (Rose des vents, provisoire) · QsPrimaryButton (hauteur 60, forêt) · QsTile (tuile de l'accueil) · QsCodeInput (6 cases, curseur orange) · QsPlayerRow (avatar à initiales, badge GUIDE, point de connexion) · QsTimerRing (calculé à partir de `endsAt`) · QsTopoBackground (courbes de niveau kraft) · QsMarquee (bandeau d'objets) · QsToast · QsReconnectBanner.

## Écrans (phase 1)

1. **Accueil**
   - En-tête avec logo, titre « Où part-on explorer aujourd'hui ? » et bandeau d'objets.
   - Tuiles « Lancer une expédition » et « Rejoindre une équipe ».
   - « Comment jouer » : bouton avec chevron, **replié par défaut**, qui déplie les quatre étapes ; carte « Reprendre l'expédition » si une session est enregistrée.
2. **Camp de base (lobby)**
   - Code en grand, QR (affichage seulement) et partage.
   - Liste de l'équipe : badge GUIDE, joueurs déconnectés en gris.
   - Paramètres générés depuis `/v1/settings/schema` : trois modes en haut (Classique, Rapide, Démo), puis les réglages ; bouton « Partir en expédition » (hôte).
3. **Compte à rebours** : 3, 2, 1 en plein écran.
4. **Balise**
   - Phase 1 : sans caméra, fond sable et viseur kraft.
   - Pastille « Balise n / N », chrono, toasts, menu « Plus » (quitter, passer, terminer).
   - Panneau lin avec le nom et l'indice de l'objet, bouton « Valider la trouvaille ».
5. **Balise trouvée / résultats** : haut orange, « +75 pts », classement de la balise, décompte jusqu'à la suivante.
6. **Sommet final** : podium en montagnes, carte « balise la plus rapide », carte « Tes trouvailles / Meilleur rang », bouton « Nouvelle expédition ».
