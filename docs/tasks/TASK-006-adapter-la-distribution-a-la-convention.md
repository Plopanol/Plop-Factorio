# TASK-006 - Adapter la distribution à la convention commune

- **Statut :** À faire
- **Priorité :** Normale
- **Dépendances :** stabilisation de l'outil et de la convention d'installation communs ; prérequis propres au projet à identifier.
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

## Exécution

| Lot | Contenu | Préconditions | Contrôles | État |
|---|---|---|---|---|
| 1 | Inventorier cibles, stockage et distribution ; définir compatibilité et restauration | Contrat commun disponible | Inventaire et plan vérifiés | À faire |
| 2 | Adapter les outils et tests de distribution concernés | Lot 1 | Tests du projet et installation isolée | À faire |
| 3 | Vérifier les installations concernées et documenter les preuves | Lot 2 ; sauvegarde vérifiée si migration | Simulation, restauration et lancement | À faire |

## Validation et preuves

Non exécutée.

## Obstacles et reprise

Préciser l'applicabilité et stabiliser le contrat commun avant toute migration réelle.