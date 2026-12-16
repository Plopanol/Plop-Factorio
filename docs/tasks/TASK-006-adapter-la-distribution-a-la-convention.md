# TASK-006 - Adapter la distribution à la convention commune

- **Statut :** À faire
- **Priorité :** Normale
- **Dépendances :** synchronisation du socle commun et vérification de son applicabilité ; prérequis propres au projet à identifier.
- **Modèle :** Fort
- **XERJ :** oui
- **Dernière mise à jour :** 2026-12-16

## Résultat attendu

Examiner la distribution du projet et appliquer la convention d'installation commune là où elle convient ; documenter les adaptations nécessaires sans compromettre les formats, les données ou les contraintes propres aux plateformes. Mods Factorio, pas application autonome : examiner la compatibilité avec la distribution et l'installation propres à chaque mod ; ne pas imposer D:/Logiciels ni modifier les sauvegardes du jeu.

## Critères d'acceptation

- [ ] Inventaire des cibles, paquets, réglages, données, chemins configurés et mécanismes de mise à jour réalisé ; limites et écarts nécessaires à la convention consignés.
- [ ] Compatibilité avec l'outil commun vérifiée pour les cibles applicables, y compris empreinte et simulation ; les autres cibles conservent leur procédure adaptée.
- [ ] Installation neuve et mise à jour testées sur copie ou environnement isolé représentatif, données et réglages préservés ; restauration après échec vérifiée quand une migration est applicable.
- [ ] Si une installation existante est concernée et que les règles du projet le permettent, sauvegarde vérifiée avant migration, puis lancement et parcours essentiels contrôlés ; résultats consignés.
- [ ] Documentation et contrôles du projet mis à jour ; les particularités et contrôles non applicables sont justifiés.

## Travail prévu

Inventorier l'existant et les contraintes, définir une adaptation réversible, adapter les outils et tests si nécessaire, vérifier sur copie puis traiter une installation réelle seulement lorsque cela s'applique et respecte les règles du projet.

## Référence au socle commun

La [TASK-007 du socle](../../../_modele-projet/docs/tasks/TASK-007-stabiliser-l-installation-portable-commune.md) est terminée. Le contrat de référence est le [skill installer-application](../../../_modele-projet/skills/installer-application/SKILL.md), avec [Install-Application.ps1](../../../_modele-projet/outils/Install-Application.ps1). Depuis ../_modele-projet, contrôler la synchronisation avec `pwsh -File outils/Sync-Commun.ps1 -Name Plop-Factorio` ; appliquer avec -Apply après examen des écarts. Vérifier ensuite tools/commun/Install-Application.ps1 et .agents/skills/installer-application/SKILL.md dans ce projet. Une synchronisation peut concerner d’autres éléments communs : examiner ses effets et préserver les modifications existantes.

Pour une cible Windows compatible, utiliser le skill et l’outil synchronisés avec PowerShell 7, un ZIP portable ou EXE autonome et son empreinte SHA-256 ; examiner -WhatIf avant toute installation. Le script ne migre pas automatiquement les données ni les structures incompatibles : inventorier les chemins, prévoir sauvegarde et retour arrière, et tester sur copie. Conserver les procédures propres aux autres plateformes ou formats. La génération d’un livrable et une installation réelle nécessitent chacune une demande explicite ; ne pas les déduire de la présente fiche.

Retour d'expérience de la première migration (Plop-Flix, TASK-029, terminée le 2026-12-16) : lire avant le lot 1 la [recette du coffre](../../../_memoire/outillage-agent/migrer-vers-installation-portable-commune.md) (ordre des opérations, sauvegarde, essais sur copie, pièges rencontrés), et la compléter par le skill `capitaliser-lecon` si un projet rencontre un cas nouveau.

## Exécution

| Lot | Contenu | Fichiers | Préconditions | Contrôles | Modèle/effort | État |
|---|---|---|---|---|---|---|
| 1 | Inventorier installation et distribution ; définir applicabilité, migration et retour arrière | docs/tasks/TASK-006-adapter-la-distribution-a-la-convention.md, AGENTS.md, Plop-*/, tools/Test-Mods.ps1 | Socle synchronisé ; dépendances propres au projet | Présence du skill et de l’outil, inventaire et plan vérifiés | Fort / élevé | À faire |
| 2 | Adapter les éléments applicables et tester sur environnement isolé | Plop-*/, tools/Test-Mods.ps1, documentation de distribution | Lot 1 et plan validé | Contrôles du projet, empreinte et simulation, essais isolés adaptés | Fort / élevé | À faire |
| 3 | Vérifier la migration applicable et consigner les preuves | docs/tasks/TASK-006-adapter-la-distribution-a-la-convention.md, documentation de distribution ; installation si applicable et autorisée | Lot 2 ; sauvegarde vérifiée et demande explicite si nécessaire | Préservation, restauration, lancement et parcours adaptés | Fort / élevé | À faire |

Ces chemins délimitent le périmètre initial : préciser les fichiers et commandes exacts lors du cadrage et faire valider le plan avant le lancement des lots.

## Validation et preuves

Non exécutée.

## Obstacles et reprise

Synchroniser le socle, préciser l'applicabilité et valider le plan avant toute migration réelle.