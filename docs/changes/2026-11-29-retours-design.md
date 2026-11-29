# Changements à apporter : retours sur le design (2026-11-29)

**Statut : à faire.** Le canvas de design est déjà à jour (https://claude.ai/artifact/L3eTZNYLJRvE1KSTkNfG5m, page « Exploration »). Ce fichier liste ce qu'il reste à changer dans le code de `frontend/` et `backend/`.

Une fois le travail fini, coche les cases, ajoute une entrée au journal de `docs/context/STATUS.md` et note dans `docs/context/DECISIONS.md` les décisions #17 à #19 (en bas de ce fichier).

## Résumé

| # | Changement | Frontend | Backend |
| --- | --- | --- | --- |
| 1 | Accueil : retirer le titre « Où part-on explorer aujourd'hui ? », agrandir le logo et le nom | oui | — |
| 2 | Accueil : retirer le bandeau d'objets (`QsMarquee`) | oui | — |
| 3 | Accueil : « Comment jouer » plus détaillé ; un objectif peut être un objet **ou un mouvement** | oui | plus tard (voir 3b) |
| 4 | « Balise » devient « objectif » partout dans l'interface | oui | libellés du schéma |
| 5 | Traduction de l'interface (aujourd'hui en français seulement, même sur un téléphone en anglais) | oui | — |
| 6 | Toucher le code de l'expédition copie **seulement** le code | oui | — |
| 7 | Un seul mode de score : « Classement » (`ranked`) | oui | oui |
| 8 | Entracte de 5 s par défaut | oui | oui |

---

## 1 et 2. Accueil : logo et nom en grand, sans titre ni bandeau

Fichier : `frontend/lib/features/home/view/home_screen.dart`

- [ ] Remplacer la `Row` (QsLogo 40 px + « QUICKSEEK » en 28) **et** le titre « OÙ PART-ON / EXPLORER / AUJOURD'HUI ? » par un en-tête centré :
  - `QsLogo(size: 112)` ;
  - en dessous, le nom en `QsType.display(68, weight: 900)`, avec « QUICK » en `bark` et « SEEK » en `forest` (un `Text.rich`, comme dans le canvas) ;
  - `Semantics(header: true)` sur le nom.
- [ ] Supprimer `QsMarquee(...)`, la variable `labels`, la lecture de `catalogProvider` et `fallbackObjects` s'ils ne servent plus ailleurs.
- [ ] Supprimer `lib/core/widgets/qs_marquee.dart` et son export dans `widgets.dart` s'il n'a plus d'usage. Garder `catalogProvider` s'il sert ailleurs.
- [ ] Les deux tuiles restent. Dans le canvas, leur hauteur passe de 196 à 172 px pour laisser la place au « Comment jouer » plus long.

## 3. « Comment jouer » avec la notion d'objectif

Fichier : `home_screen.dart`, classe `_HowToPlay`.

- [ ] Remplacer les 3 étapes par les 4 étapes du canvas (titre + description) :

  | # | Titre | Description |
  | --- | --- | --- |
  | 1 | Forme ton équipe | Lance une expédition ou entre le code d'un ami. Le guide règle la partie puis donne le départ. |
  | 2 | Découvre l'objectif | À chaque manche, tout le monde reçoit le même objectif en même temps : |
  | 3 | Réussis-le | Montre l'objet à la caméra ou fais le mouvement devant elle, puis touche « Valider ». |
  | 4 | Grimpe au classement | Plus tu es rapide, plus tu gagnes de points. Le meilleur score atteint le sommet. |

- [ ] Sous l'étape 2, ajouter deux pastilles : « Un objet à trouver » (icône loupe) et « Un mouvement à faire » (icône personnage), sur fond `sand`, icônes en `beaconText`.

### 3b. Plus tard : objectifs de type mouvement (non bloquant)

L'accueil annonce déjà des mouvements, mais le backend ne génère aujourd'hui que des objets. Le module de mouvements existe dans `game_logic/apps/motion_recognition_lab`. Quand il sera prêt :

- **Backend.**
  - Ajouter `kind: "object" | "movement"` à `Mission` (valeur par défaut `"object"`, pour rester compatible), dans le catalogue et dans `docs/api.md`.
  - Ajouter des entrées de mouvement au catalogue, avec un `modelClass` qui correspond au nom de geste du module.
- **Frontend.**
  - Lire `kind` ; afficher « Objet à trouver » ou « Mouvement à faire » au-dessus du nom de l'objectif.
  - Choisir le détecteur (objets ou mouvements) selon `kind`.
- La validation côté serveur ne change pas : `detectedClass` + `confidence`.

## 4. « Balise » devient « objectif »

Seuls les **textes affichés** changent. Les identifiants de code (`round`, `mission`) et le contrat d'API restent tels quels. « Objectif » est masculin, donc il faut accorder : « réussi », « le plus rapide ». Dans les textes, on écrit « réussir un objectif » plutôt que « trouver une balise ».

| Fichier | Avant | Après |
| --- | --- | --- |
| `data/api/api_error.dart:73` | Pas assez d'objets pour ce nombre de balises | Pas assez d'objectifs pour ce nombre de manches |
| `data/api/api_error.dart:74` | Trop tard pour cette balise | Trop tard pour cet objectif |
| `features/found/view/results_screen.dart:114` | Balise suivante dans $secs s | Objectif suivant dans $secs s |
| `results_screen.dart:115` | Fin de la balise dans … | Fin de l'objectif dans … |
| `results_screen.dart:151` | BALISE n / N | OBJECTIF n / N |
| `results_screen.dart:164` | BALISE TROUVÉE ! | OBJECTIF RÉUSSI ! |
| `results_screen.dart:178` | BALISE PASSÉE | OBJECTIF PASSÉ |
| `results_screen.dart:199` | CLASSEMENT DE LA BALISE | CLASSEMENT DE L'OBJECTIF |
| `results_screen.dart:204` | Personne n'a trouvé cette balise. | Personne n'a réussi cet objectif. |
| `features/home/view/create_sheet.dart:52` | … tu choisis les balises … | … tu choisis les objectifs … |
| `create_sheet.dart:61` | Débogage : 3 balises d'intérieur de 45 s | Débogage : 3 objectifs d'intérieur de 45 s |
| `features/lobby/view/lobby_screen.dart:300` | Balises | Objectifs |
| `features/mission/view/mission_screen.dart:56` | Passer la balise | Passer l'objectif |
| `mission_screen.dart:62-63` | Passer la balise ? / Cette balise se terminera… | Passer l'objectif ? / Cet objectif se terminera immédiatement pour toute l'équipe. |
| `mission_screen.dart:161` | BALISE n / N | OBJECTIF n / N |
| `mission_screen.dart:260` | PROCHAINE BALISE | OBJECTIF EN COURS |
| `features/summit/view/summit_screen.dart:168` | BALISE LA PLUS RAPIDE | OBJECTIF LE PLUS RAPIDE |
| `logic/reduce.dart:124` (+ commentaire `game_state.dart:9`) | ${nickname} a trouvé la balise ! | ${nickname} a réussi l'objectif ! |
| Mission, sous les avatars | … l'ont trouvée | … l'ont réussi |

- [ ] Après le changement, `grep -rni "balise" frontend/lib frontend/test` ne doit plus rien trouver. Mettre à jour `frontend/test/widgets/screens_test.dart`, qui contient ces textes.
- [ ] Backend, `backend/internal/game/settings.go` (libellés du schéma, en français seulement) : remplacer « l'objet de la manche » par « l'objectif de la manche » (l. 370) et « ont trouvé l'objet » par « ont réussi l'objectif » (l. 466, `endRoundWhenAllFound`). Les libellés anglais peuvent garder « target ».
- [ ] Docs : `docs/context/DESIGN.md`, `AGENTS.md` (glossaire : **Objectif** ↔ mission / manche) et `docs/plans/flutter-app-plan.md` (« balise » → « objectif »).

## 5. Traduction de l'interface

**Cause.** `frontend/lib/app.dart` impose `locale: Locale('fr')` et `supportedLocales: [Locale('fr')]`, et tous les textes de l'interface sont écrits en dur en français. Seuls les textes envoyés par le serveur (`LocalizedText.of(languageProvider)`) suivent la langue du téléphone. Sur un téléphone en anglais, les objectifs s'affichent donc en anglais et le reste de l'interface en français.

**À faire** (Flutter gen-l10n, déjà possible : `flutter_localizations` et `intl` sont dans `pubspec.yaml`) :

- [ ] Ajouter `generate: true` sous `flutter:` dans `pubspec.yaml`, et un fichier `l10n.yaml` :
  ```yaml
  arb-dir: lib/l10n
  template-arb-file: app_fr.arb
  output-localization-file: app_localizations.dart
  nullable-getter: false
  ```
- [ ] Créer `lib/l10n/app_fr.arb` et `lib/l10n/app_en.arb`, puis y déplacer **tous** les textes de `lib/features/**`, `lib/core/widgets/**`, `api_error.dart` (les `userMessage`) et `reduce.dart` (les toasts). Utiliser des placeholders (`{nickname}`, `{n}`, `{total}`, `{seconds}`) et des pluriels ICU (« 1 explorateur / 4 explorateurs »).
- [ ] Dans `app.dart` :
  - `supportedLocales: AppLocalizations.supportedLocales` ;
  - `localizationsDelegates: AppLocalizations.localizationsDelegates` ;
  - `locale: Locale(ref.watch(languageProvider))`.

  Ainsi, `languageProvider` (déjà calculé dans `main.dart`) pilote **à la fois** l'interface et les textes du serveur : une seule source.
- [ ] Ajouter une extension `context.l10n` dans `core/` ; les écrans appellent `context.l10n.xxx`.
- [ ] Les messages créés hors d'un widget (`ApiException.userMessage`, toasts créés dans `reduce`) ne doivent plus contenir de texte final. Ils transportent un code et des paramètres, et l'interface les traduit à l'affichage. Exemple : `GameToast(kind: completed, nickname: 'Léo', points: 100)`.
- [ ] Le texte de partage (`lobby_screen.dart:149`) et le libellé « Afficher le code QR » passent aussi par l'ARB.
- [ ] Test : un widget test avec `locale: Locale('en')` qui vérifie un texte anglais sur l'accueil (par exemple « How to play »).
- [ ] Facultatif : un réglage de langue dans l'app, enregistré dans `shared_preferences`, qui remplace la valeur de `languageProvider`.

## 6. Toucher le code copie seulement le code

Fichier : `frontend/lib/features/lobby/view/lobby_screen.dart`, `_CodeCard` (l. 240 et suivantes).

- [ ] Rendre le bloc « CODE DE L'EXPÉDITION » + code touchable (`InkWell` ou `Semantics(button: true)` dans le `QsCard`) :
  ```dart
  onTap: () async {
    await Clipboard.setData(ClipboardData(text: code)); // seulement « K7QF3X »
    Haptics.light();
    if (context.mounted) showQsMessage(context, context.l10n.codeCopied); // « Code copié »
  }
  ```
- [ ] Sous le code, ajouter la mention « Touche pour copier le code » (icône copie, 12 px, couleur `muted`), comme dans le canvas.
- [ ] Le bouton « Partager » garde son texte complet (message + lien) ; seul le toucher sur le code copie le code brut.
- [ ] Widget test : un toucher sur le code met exactement `code` dans le presse-papiers (via `SystemChannels.platform` simulé).

## 7. Un seul mode de score : « Classement »

**Backend** (`backend/internal/game/settings.go`, `scoring.go`) :

- [ ] Retirer `scoringMode` du schéma (`GET /v1/settings/schema`) ainsi que le réglage `maxPoints`, qui ne servait qu'aux modes retirés (l. 419-461).
- [ ] Retirer `VisibleWhen` de `pointsByRank` et `findPoints` : ils sont maintenant toujours visibles.
- [ ] Compatibilité : `Settings.scoringMode` reste dans le JSON, toujours `"ranked"`. Un `PATCH` avec `scoringMode: "ranked"` est accepté ; toute autre valeur répond `VALIDATION_ERROR` avec `field: "scoringMode"`.
- [ ] Supprimer `ScoringFirstOnly` et `ScoringTimeBased`, leur calcul de points et la fin de manche `first_found` (`EndReason`), ou les laisser inaccessibles. Préférer la suppression, avec les tests associés.
- [ ] Mettre à jour `docs/api.md` : tableau des paramètres, formule des points, `endReason` possibles.
- [ ] Mettre à jour `cmd/fakeplayer` s'il envoie un autre mode.

**Frontend** :

- [ ] `data/models/settings.dart` : garder `scoringMode` (valeur par défaut `'ranked'`) pour décoder, mais ne plus l'afficher.
- [ ] La feuille de paramètres (`settings_sheet.dart`, `setting_fields.dart`) est générée depuis le schéma : rien à faire, sauf si un écran mentionne le mode en dur.

## 8. Entracte de 5 s par défaut

- [ ] Backend : `DefaultSettings()` passe de `IntermissionSec: 10` à `IntermissionSec: 5` (`settings.go:75`). Les bornes 3-60 ne changent pas. Le preset `quick` met déjà 5 s : retirer cette ligne devenue redondante, ou la garder.
- [ ] Backend : mettre à jour les tests qui supposent 10 s et `docs/api.md` (tableau : `intermissionSec` = 5).
- [ ] Frontend : `data/models/settings.dart:13` passe à `@Default(5) int intermissionSec`, et mettre à jour les tests.

---

## Décisions à ajouter dans `docs/context/DECISIONS.md`

| # | Décision |
| --- | --- |
| 17 | L'interface dit **« objectif »** (plus « balise ») pour ce que le code appelle mission / manche. Un objectif peut être un objet à trouver ou, plus tard, un mouvement à faire |
| 18 | Un seul mode de score : **Classement** (`ranked`). Les modes `first_only` et `time_based` sont retirés |
| 19 | Entracte par défaut : **5 s** |

## Vérification

```sh
cd backend && go vet ./... && go test ./...
cd frontend && flutter gen-l10n && dart run build_runner build -d && flutter analyze && flutter test
grep -rni "balise" frontend/lib frontend/test backend/internal   # doit être vide
```
