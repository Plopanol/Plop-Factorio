# TASK-004 — Créer le mod Plop-Gare-Logistique

- **Statut :** Terminée
- **Priorité :** Normale
- **Dépendances :** aucune
- **Dernière mise à jour :** 2026-11-29
- **Tag :** Legacy

## Résultat attendu

Nouveau mod `Plop-Gare-Logistique_1.0.0/`, alternative minimale à LogisticTrainNetwork : gares de chargement, de déchargement, d'attente et de carburant ; une recette (objet ou fluide) sur les gares de chargement et de déchargement et sur les trains ; passage automatique en gare de carburant sous un seuil.

## Spécification arbitrée par l'utilisateur (2026-11-29)

- Transfert par inseuses et pompes classiques ; la gare ne contient pas de coffre logistique.
- Répartition des trains par la limite de trains des gares (pas de lecture de stock).
- Wagons-citernes inclus (recette fluide).
- Une seule recette par train.
- Plan validé : recette d'une gare écrite dans son nom (`[item=X] Chargement`), recette d'un train écrite dans son horaire (Chargement plein → Déchargement vide → Attente 1 s), arrêt temporaire `Carburant` ajouté par script ; gares au coût de la gare vanilla, débloquées avec `automated-rail-transportation`.

## Critères d'acceptation

- [x] Mod conforme à `tools/Test-Mods.ps1`, avec `README.md`, `changelog.txt` et locales `fr` et `en`.
- [x] Chargement sans erreur avec et sans Space Age (`factorio.exe --create`).
- [x] Cycle chargement → carburant → déchargement → attente vérifié par script (banc headless).
- [x] Interfaces de recette (gare, train) et cycle complet validés en jeu par l'utilisateur.

## Validation et preuves

2026-11-29, Windows 11, Factorio 2.1.25 (Steam), dossiers d'écriture et de mods isolés dans le dossier temporaire, mod de test temporaire non versionné :

- `pwsh -File tools/Test-Mods.ps1` : 8 mods conformes ; `Test-Docs` réussi.
- `factorio.exe --create` réussi sans Space Age et avec Space Age, Quality et Elevated Rails.
- Banc `--benchmark` (5400 ticks), voie droite, train locomotive + wagon + wagon-citerne, 3 charbons, horaire au format du mod : gares posées par script nommées `Chargement`, `Déchargement`, `Carburant`, `Attente`, limite 1 ; une gare au nom quelconque renommée `Attente` ; au chargement, arrêt temporaire `Carburant` ajouté après l'arrêt courant ; « cargaison pleine » attend aussi le wagon-citerne (départ seulement après l'eau) ; plein fait, arrêt temporaire retiré ; déchargement jusqu'à vide (objets et fluide), puis Attente.

Non vérifié par script : interfaces (bouton de choix, refus des signaux virtuels), renommage manuel, répartition entre plusieurs gares de même nom.

Test manuel demandé à l'utilisateur, nouvelle partie avec `Plop-Gare-Logistique_1.0.0`, après la recherche Transport ferroviaire automatisé :

1. Fabriquer et poser les quatre gares : couleurs verte, bleue, grise, orange ; noms `Chargement`, `Déchargement`, `Attente`, `Carburant`.
2. Ouvrir une gare de chargement : panneau « Gare logistique » à droite ; choisir plaque de fer → nom `[plaque] Chargement`. Idem pour une gare de déchargement. Un signal virtuel est refusé avec un message.
3. Renommer une gare à la main : le nom est corrigé.
4. Ouvrir une locomotive : choisir plaque de fer → horaire Chargement / Déchargement / Attente écrit, train en automatique ; il charge, décharge, revient à l'Attente.
5. Deux trains, une seule gare de chargement : le second attend à l'Attente.
6. Train avec peu de charbon (moins de 50) : passe à la gare de carburant après un arrêt, puis reprend son cycle.
7. Train avec wagon-citerne et recette eau, gares eau avec pompes : même cycle.

Clôture le 2026-11-29 : test en jeu validé par l'utilisateur (« Test OK »). Contrôle complet sur l'état final : `Test-Mods` conforme (8 mods), `Test-Docs` réussi (roadmap non exécutée, profil léger), `factorio.exe --create` réussi avec et sans Space Age (code inchangé depuis). Version du mod : 1.0.0 (première version, `changelog.txt`).

## Obstacles et reprise

Aucun.
