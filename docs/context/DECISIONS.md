# Journal des décisions — QuickSeek

Décisions déjà prises : ne pas les rediscuter sans nouvelle information.
Pour en ajouter une, ajoute une ligne avec sa date ; si elle en remplace une autre, marque l'ancienne « remplacée par #N ».

| # | Date | Décision | Pourquoi |
| --- | --- | --- | --- |
| 1 | 2026-11-29 | Backend en **Go** (`net/http`, `coder/websocket`, `x/time/rate`, `slog`), un seul binaire | Simple, rapide, peu de dépendances, idéal pour du temps réel |
| 2 | 2026-11-29 | **Tout l'état en mémoire, une seule instance**, aucune base de données ni Redis | Suffisant pour un hackathon. Un redémarrage perd les parties en cours, ce qui est accepté. Plusieurs instances exigeraient un état partagé |
| 3 | 2026-11-29 | Hébergement **Fly.io**, 1 machine (`--ha=false`, `auto_stop_machines = "off"`), déploiement GitHub Actions sur la branche `prod` | WebSockets bien supportés, déploiement simple. Plutôt que Firebase ou Google Cloud : pas besoin de BaaS, et l'état reste dans le serveur Go |
| 4 | 2026-11-29 | Branches : `main` = développement, `prod` = déployé | Un push sur `prod` déploie ; `main` reste libre |
| 5 | 2026-11-29 | Un **acteur par session** (goroutine unique qui modifie l'état) ; `clock.Fake` dans les tests | Pas de course entre minuteurs, REST et WebSocket ; tests déterministes |
| 6 | 2026-11-29 | Actions en **REST**, diffusion en **WebSocket**. `session_snapshot` complet à chaque connexion, et le client remplace tout son état local | Reconnexion simple et robuste ; validations idempotentes et rejouables |
| 7 | 2026-11-29 | **Pas de comptes ni d'historique** : pseudonyme sur le moment (1 à 24 caractères), `playerToken` secret par session | Moins de friction pour la démo ; rien à stocker |
| 8 | 2026-11-29 | Reconnaissance **sur le téléphone** ; le serveur ne reçoit que la classe et la confiance, jamais d'image | Vie privée, bande passante, latence |
| 9 | 2026-11-29 | **Validation au toucher** : c'est le joueur qui appuie, jamais l'app seule (après verrouillage de l'objet quand la caméra sera là) | Contrôle par le joueur, moins de faux positifs |
| 10 | 2026-11-29 | Délais du lobby : place gardée **10 min** (`LOBBY_DISCONNECT_GRACE`), rôle d'hôte gardé **3 min** (`LOBBY_HOST_GRACE`), **30 s** pendant la partie (`HOST_GRACE`) | Dans un lobby, les téléphones sont souvent verrouillés ; en partie, il faut quelqu'un pour passer ou terminer une manche |
| 11 | 2026-11-29 | `GameStats.players[]` (missionsFound, bestRank, averageFindMs) pour la carte « Tes trouvailles / Meilleur rang » | Statistiques de la partie seulement, pas d'historique |
| 12 | 2026-11-29 | **Pas de `/v1/meta`** : l'app code en dur les règles de `backend/docs/api.md` | Moins de surface d'API ; règles stables |
| 13 | 2026-11-29 | App Flutter : Riverpod, go_router, dio, web_socket_channel, freezed ; GameState reconstruit par une fonction pure `reduce` | Logique testable sans widgets ; l'écran découle de l'état du serveur |
| 14 | 2026-11-29 | **Phase 1 de l'app sans caméra ni détection** : validation simulée (`detectedClass = mission.modelClass`, `confidence = 1.0`) derrière l'interface `ObjectDetector` ; scan QR reporté | Livrer toute la boucle de jeu d'abord ; la caméra se branchera sans toucher aux écrans |
| 15 | 2026-11-29 | Design **« Exploration »** : sable/lin/beige dominants, **un seul vert** (forêt) pour les actions, orange balise pour la cible ; accueil inspiré de la variante B, sans historique ni barre d'onglets ; pas de mode sombre | Choix de l'équipe sur le canvas de design |
| 16 | 2026-11-29 | Reconnaissance (équipe `game_logic`) : **MediaPipe**, ImageNet (EfficientNet-Lite0) en principal, COCO (EfficientDet-Lite0) pour quelques objets, règle de stabilité 3 sur 5 | Vocabulaire ImageNet plus riche pour les objets du quotidien (voir `game_logic/README.md`) |
