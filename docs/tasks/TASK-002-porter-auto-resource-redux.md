# TASK-002 — Porter le mod tiers Auto Resource Redux vers Factorio 2.1

- **Statut :** Terminée
- **Priorité :** Normale
- **Dépendances :** aucune
- **Dernière mise à jour :** 2026-11-29
- **Tag :** Legacy

## Résultat attendu

Le mod tiers [Auto Resource Redux](https://github.com/udf/factorio-auto-resource-redux) (Samarara, MIT, 0.0.9 pour Factorio 1.1) est rangé dans `third-party/auto-resource-redux_0.1.0/`, hors Git ([ADR-001](../adr/ADR-001-mods-tiers-non-publies.md)), et fonctionne sous Factorio 2.1, avec ou sans Space Age. Les modifications sont consignées dans son `changelog.txt`.

## Critères d'acceptation

- [x] Mod cloné depuis GitHub, nom, auteur et licence d'origine conservés ; dossier `<name>_<version>` et `factorio_version` 2.1 (`tools/Test-Mods.ps1`).
- [x] Dépendances optionnelles vérifiées : `space-exploration` et `SchallRecipeScaling` ne sont pas utilisées dans le code ; `gvv` et `nullius` sont gardés.
- [x] Étape data chargée sans erreur, avec et sans Space Age.
- [x] Étape control : machines gérées alimentées et vidées par le stockage sur une partie de test automatisée.
- [x] Interface et outils validés en jeu par l'utilisateur (liste ci-dessous).

## Validation et preuves

2026-11-29, Windows 11, Factorio 2.1.25 (Steam), flib 0.17.2 :

- `pwsh -File tools/Test-Mods.ps1` : 6 mods conformes.
- `factorio.exe --create` (dossier d'écriture et dossier de mods isolés dans le dossier temporaire) : réussi sans Space Age, et avec Space Age, Quality et Elevated Rails.
- `factorio.exe --benchmark` sur 1000 ticks avec un mod de test temporaire (non versionné) qui pose les entités et vérifie les transferts : 16/16 réussis sans Space Age, 17/17 avec Space Age. Couvert : coffre de stockage, réservoirs d'entrée et de sortie, assembleur, usine chimique (fluide en entrée), four (marquage de recette par rendu), tourelle, voiture, labo, foreuse et son coffre caché, retrait d'entité, combinateur (sections), coffre demandeur (sections logistiques), objets de qualité laissés en place.
- Non exécuté (aucun joueur en mode benchmark) : interface, outils de copie, plans, logistique du personnage, alertes de construction, araignée.

Test manuel demandé à l'utilisateur, sur une nouvelle partie Factorio 2.1 avec `auto-resource-redux_0.1.0` et `flib` :

1. Logo en haut à gauche : la liste des ressources s'affiche ; un clic droit sur le logo la masque.
2. Clic sur une ressource de la liste : la fenêtre de limite s'ouvre et la limite se modifie.
3. Ouvrir un assembleur, un four, une tourelle, une chaudière : le panneau Auto Resource s'affiche à droite (condition, priorisation, recette du four).
4. Ouvrir un réservoir de sortie (`arr-sink-tank`) : panneau présent ; ouvrir un réservoir d'entrée (`arr-requester-tank`) : fenêtre de choix du fluide et du pourcentage.
5. Fenêtre des priorités (munitions, carburant) : onglets et curseurs utilisables.
6. Maj + clic molette sur une machine, puis sélection d'autres machines : conditions copiées ; copie des réglages d'un four puis sélection d'autres fours : recette copiée, icône au-dessus des fours en vue détaillée.
7. Plan d'un groupe de machines configurées, posé ailleurs : réglages conservés.
8. Requêtes logistiques du personnage servies depuis le stockage ; corbeille vidée vers le stockage.
9. Combinateur Auto Resource : signaux du stockage sur un fil.

Retour utilisateur du 2026-11-29 : interface affichée dans une partie existante ; plantage « Unknown style logistic_slot_button » au clic sur le bouton qui ouvre la fenêtre des priorités. Correction : styles `slot_button` / `red_slot_button`, choisis par expression conditionnelle et donc absents du premier contrôle statique. Contrôle élargi (styles, sprites `utility/`, types d'éléments) : aucun autre nom inconnu. Banc `--benchmark` relancé après fermeture du jeu (verrou d'instance unique) : 16/16 sans Space Age, 17/17 avec. Mod réinstallé dans le dossier de mods de l'utilisateur.

Second retour : fenêtre des priorités ouverte mais vide. Cause : le style 2.x `scroll_pane`, qui remplace `logistic_gui_scroll_pane`, ne fixe pas de hauteur et la zone se réduit à zéro. Correction : hauteur bornée de 300 à 600 px. Banc relancé : 16/16 et 17/17 ; mod réinstallé. Confirmé par l'utilisateur le 2026-11-29 : les lignes s'affichent (étapes 1, 2 et 5 validées).

Clôture le 2026-11-29 sur décision de l'utilisateur, après validation en jeu de l'interface et de la fenêtre des priorités. Les étapes 3, 4 et 6 à 9 n'ont pas fait l'objet d'un retour détaillé. Contrôle complet sur l'état final : `Test-Mods` conforme (6 mods), `Test-Docs` réussi, `factorio.exe --create` réussi avec et sans Space Age.

## Obstacles et reprise

Hypothèses à confirmer par le test manuel : le panneau du réservoir s'ancre sur `pipe_gui` (2.1 n'a plus de type `storage_tank_gui`), les tourelles sur `turret_gui`, les chaudières sur `boiler_gui`. Limite assumée : les objets d'une qualité autre que normale ne sont ni stockés ni distribués.
