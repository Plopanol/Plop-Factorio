# TASK-001 — Aligner le dépôt sur le modèle commun et le préparer à la publication MIT

- **Statut :** Terminée
- **Priorité :** Haute
- **Dépendances :** aucune
- **Dernière mise à jour :** 2026-11-23
- **Tag :** Legacy

## Résultat attendu

Le dépôt multi-mods suit `_modele-projet` (socle v6, profil léger) : `AGENTS.md` déclaré, `CLAUDE.md` commun, registres `docs/`, configuration, skills, outils et hooks communs recopiés par `Sync-Commun.ps1`. La licence MIT couvre tout le contenu publié : mods `Plop-*`, outils et documentation ; mods tiers non publiés (ADR-001), wiki cité par liens (ADR-002). Les hooks communs passent.

## Critères d'acceptation

- [x] `AGENTS.md` au format v6 ; l'ancienne référence API déplacée dans `docs/factorio-api.md`, copies du wiki (`Doc/`) remplacées par des liens.
- [x] `Sync-Commun.ps1 -Name Plop-Factorio` conforme ; `core.hooksPath` sur `.githooks`.
- [x] `tools/Test-Mods.ps1` vérifie les `info.json` (nom de dossier, `factorio_version`, préfixe).
- [x] README : section Licence ; `LICENSE` MIT présent.
- [x] Hook pre-commit exécuté sans écart.
- [x] Hook pre-push sans écart, après recréation du dépôt GitHub vide et d'un historique local neuf (ADR-028 du modèle).
- [x] Questions de licence Q-001 et Q-002 tranchées par l'utilisateur : [ADR-001](../adr/ADR-001-mods-tiers-non-publies.md), [ADR-002](../adr/ADR-002-documentation-factorio-par-liens.md).

## Validation et preuves

2026-11-23, Windows 11, Git for Windows, pwsh 7 :

- `pwsh -File tools/Test-Mods.ps1` : 5 mods conformes.
- `Sync-Commun.ps1 -Name Plop-Factorio -Apply` depuis `_modele-projet` : commun écrit, `core.hooksPath = .githooks`.
- `sh .githooks/pre-commit` (fichiers indexés) : réussi (avant le retrait des copies du wiki, après correction de trois ancres).
- `sh .githooks/pre-push` (`-History`) : d'abord échoué sur le committer du commit initial créé par GitHub (option « Add a license ») ; dépôt GitHub recréé vide par l'utilisateur, historique local repris en un commit initial unique sous l'adresse noreply de l'utilisateur ; réussi.
- `sh .githooks/pre-commit` sur le commit initial : réussi.
- Non exécuté : chargement des mods dans Factorio (aucun code de mod modifié).

## Obstacles et reprise

Aucun obstacle identifié.
