# Instructions pour GitHub Copilot

Le contexte commun à toutes les IA de ce dépôt est dans [`AGENTS.md`](../AGENTS.md) à la racine : projet, organisation, sources de vérité, commandes et règles. Lis-le en premier, puis `docs/context/STATUS.md` et `docs/context/DECISIONS.md`.

Rappels essentiels :

- `backend/docs/api.md` est le contrat d'API. Toute modification du contrat met à jour ce fichier, les tests Go et `docs/plans/flutter-app-plan.md`.
- Le backend garde tout l'état en mémoire sur une seule machine Fly.io : pas de base de données.
- L'app Flutter est en phase 1, sans caméra : validation simulée derrière `ObjectDetector`.
- Docs en français ; code et messages de commit en anglais.
- À la fin d'une tâche, mets à jour `docs/context/STATUS.md`.
