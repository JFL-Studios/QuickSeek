# CLAUDE.md

Le contexte du projet est partagé entre toutes les IA dans `AGENTS.md`. Claude Code l'importe ici :

@AGENTS.md

## Spécifique à Claude Code

- Au début d'une session, lis aussi `docs/context/STATUS.md` et `docs/context/DECISIONS.md`. Pour l'app Flutter, lis aussi `docs/plans/flutter-app-plan.md` et `backend/docs/api.md`.
- À la fin d'une tâche, mets à jour `docs/context/STATUS.md` : l'état par partie et une entrée datée dans le journal.
- Les docs claude.ai cités (plans, canvas) ne sont pas lisibles depuis Claude Code : utilise les copies dans `docs/`.
- Sous Windows (environnement de l'équipe), les commandes de `AGENTS.md` fonctionnent dans PowerShell. Remplace `&&` par `;` si ta version de PowerShell ne l'accepte pas.
