# TASK-005 — Rendre facultative la gare d'attente de Plop-Gare-Logistique

- **Statut :** Terminée
- **Priorité :** Normale
- **Dépendances :** [TASK-004](TASK-004-plop-gare-logistique.md)
- **Dernière mise à jour :** 2026-11-29
- **Tag :** Legacy

## Résultat attendu

Dans Plop-Gare-Logistique, la gare d'Attente devient facultative : un train y va si une gare `Attente` existe, sinon il ne reste pas bloqué sans chemin vers une Attente absente.

## Spécification acceptée par l'utilisateur (2026-11-29)

- Horaire écrit par le mod réduit à `[X] Chargement` (plein) → `[X] Déchargement` (vide).
- À l'arrivée en déchargement, arrêt temporaire `Attente` (1 s) ajouté après l'arrêt courant seulement si une gare `Attente` existe sur la surface ; sinon le train repart vers le chargement.
- Arrêt `Attente` fixe des trains réglés en 1.0.0 retiré au chargement de la partie (`on_configuration_changed`).
- Version 1.0.1.

## Critères d'acceptation

- [x] Avec une gare d'Attente : arrêt temporaire ajouté après le déchargement, train à l'Attente.
- [x] Sans gare d'Attente : aucun arrêt Attente, train reparti vers le chargement.
- [x] Sauvegarde créée en 1.0.0 puis chargée en 1.0.1 : arrêt Attente fixe retiré.
- [x] Chargement sans erreur avec et sans Space Age ; `Test-Mods` et `Test-Docs` réussis.
- [x] Comportement validé en jeu par l'utilisateur.

## Validation et preuves

2026-11-29, Factorio 2.1.25, dossiers isolés dans le dossier temporaire, mod de test temporaire non versionné (scénario de TASK-004 : voie droite, locomotive + wagon + wagon-citerne, 3 charbons) :

- Banc A : partie créée avec la 1.0.0 (horaire à 3 arrêts dont `Attente`), chargée avec la 1.0.1 : horaire réduit à Chargement / Déchargement dès le premier tick ; chargement, Carburant temporaire, déchargement, puis `Attente(tmp)` ajouté et atteint.
- Banc B : même scénario sans gare d'Attente, avec la 1.0.1 : après le déchargement, aucun arrêt ajouté, prochain arrêt Chargement.
- Dans les deux bancs, l'état final « pas de chemin » vers le Chargement vient de la voie droite du banc (pas de boucle), pas du mod.

Test manuel demandé à l'utilisateur, avec `Plop-Gare-Logistique_1.0.1` :

1. Partie sans gare d'Attente : un train avec recette fait chargement → déchargement → chargement sans s'arrêter sur « pas de chemin ».
2. Poser une gare d'Attente : après son prochain déchargement, le train passe par l'Attente (arrêt temporaire dans l'horaire), puis repart.
3. Charger une sauvegarde où des trains ont été réglés avec la 1.0.0 : leur arrêt `Attente` fixe a disparu.

Clôture le 2026-11-29 : test en jeu validé par l'utilisateur (« Test OK »). Contrôle complet sur l'état final : `Test-Mods` conforme, `Test-Docs` réussi (roadmap non exécutée, profil léger), `factorio.exe --create` réussi avec et sans Space Age. Version du mod : 1.0.1 (`changelog.txt`).

## Obstacles et reprise

Aucun.
