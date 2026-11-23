# ADR-001 — Mods tiers non publiés

- **Statut :** Acceptée
- **Date :** 2026-11-23
- **Source de la décision :** utilisateur, Q-001
- **Remplace :** aucune

## Contexte

`third-party/` contient des mods d'autres auteurs adaptés à Factorio 2.1. `ammo-loader` n'a aucun fichier de licence ; la licence MIT du dépôt ne peut pas couvrir le travail d'autrui.

## Décision

Les mods tiers restent en local dans `third-party/`, ignorés par Git (`.gitignore`), et ne sont jamais publiés. Le dépôt public ne contient que les mods `Plop-*`.

## Alternatives et conséquences

Publier les seuls mods sous licence connue (Better-Energy-production, MIT) : écarté, pour une règle unique. Conséquence : les adaptations locales ne sont pas sauvegardées par GitHub ; `tools/Test-Mods.ps1` les contrôle quand le dossier est présent.

## Autorités concernées

`AGENTS.md` (Projet, Règles propres au projet), `README.md` (Licence), `.gitignore`.
