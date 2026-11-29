# Plans d'implémentation

| Fichier | Statut | Original |
| --- | --- | --- |
| [`flutter-app-plan.md`](flutter-app-plan.md) | **Actif.** Plan de l'app Flutter. Phase 1 sans caméra (étapes 0 à 4) ; caméra et détection à l'étape 5 | https://claude.ai/artifact/LGVhkjzQZYYGQmcd2463JB |
| [`backend-plan.md`](backend-plan.md) | **Historique.** Le backend est implémenté ; la vérité est `backend/README.md`, `backend/docs/api.md` et le code | https://claude.ai/artifact/8JvAsyNRKY4th11czH2rGP |

Le document « Compléments du backend » (https://claude.ai/artifact/NugoEguyHn2uD26DSqeNw6) n'est pas copié ici : il décrivait des écarts dont la plupart existaient déjà dans le code. Ce qui en reste est résumé dans `docs/context/DECISIONS.md` (#10 à #12) et dans le journal de `docs/context/STATUS.md`. En particulier, le statut `away` qu'il proposait **n'a pas été retenu** : le joueur garde simplement sa place 10 min.

**Règle** : les copies du dépôt font foi pour les agents. Si un plan change, modifie le fichier ici, note-le dans `docs/context/STATUS.md` et, si possible, reporte le changement sur claude.ai.
