# ADR-002 — Documentation Factorio citée par liens

- **Statut :** Acceptée
- **Date :** 2026-11-23
- **Source de la décision :** utilisateur, Q-002
- **Remplace :** aucune

## Contexte

Six pages de wiki.factorio.com étaient copiées dans `docs/reference/`. Une copie se périme et relève de la licence du wiki, pas de celle du dépôt.

## Décision

La documentation officielle (wiki, API Lua) est citée par lien, jamais copiée. Les liens sont regroupés dans `docs/factorio-api.md`, section « Liens de référence ».

## Alternatives et conséquences

Publier les copies avec leur source : écarté, elles divergent du wiki. Conséquence : la lecture hors ligne n'est plus possible ; les copies ont été supprimées.

## Autorités concernées

`AGENTS.md` (Règles propres au projet), `docs/factorio-api.md`, `docs/PROJECT-MEMORY.md`.
