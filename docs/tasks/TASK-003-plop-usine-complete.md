# TASK-003 — Créer le mod Plop-Usine-Complete

- **Statut :** Terminée
- **Priorité :** Normale
- **Dépendances :** aucune
- **Dernière mise à jour :** 2026-11-29
- **Tag :** Legacy

## Résultat attendu

Nouveau mod `Plop-Usine-Complete_1.0.0/` : une usine complète 5×5 qui fabrique n'importe quel objet directement à partir des matières premières, en enchaînant elle-même les intermédiaires. Exemple : minerai de fer → barre d'acier ; minerai de fer + minerai de cuivre → circuit électronique. Les besoins en matières premières sont calculés au chargement du jeu (étape data), sous forme de recettes « aplaties » réservées à cette machine.

## Spécification arbitrée par l'utilisateur (2026-11-29)

- Machine 5×5, vitesse 1,25, graphismes vanilla mis à l'échelle (technique du mod [advanced-assembling-machine-improved](https://github.com/FactorioMods/advanced-assembling-machine-improved), sans reprise de ses images).
- Recette de la machine : 2 machines d'assemblage 1 + 10 circuits électroniques + 20 plaques de fer ; débloquée avec la technologie `automation`.
- Matières premières : résultats de minage (ressources, arbres, rochers…) et fluides pompés ou extraits (eau, pétrole brut, lave…). Fluides acceptés en entrée.
- Variante baril : pour une recette aplatie qui consomme des fluides, une seconde recette où tous ces fluides arrivent en barils pleins et les barils vides ressortent. Aucune variante baril si l'un des fluides n'a pas de baril.
- Une seule recette aplatie par objet : à chaque étape, la recette de l'intermédiaire débloquée le plus tôt dans l'arbre technologique.
- Exclues : recettes à résultat aléatoire, boucles, recyclage, remplissage et vidage de barils.
- Sous-produits perdus : seul le produit voulu sort (plus les barils vides).
- Temps de fabrication : temps de la recette d'origine de l'objet × un multiplicateur réglable (option de démarrage, 2 par défaut), arbitré le 2026-11-29 après le premier test en jeu (la somme des étapes donnait des temps excessifs).
- Recette aplatie débloquée quand l'objet final et tous ses intermédiaires le sont.
- Recettes rangées dans le groupe et le sous-groupe de l'objet d'origine.
- Génération en `data-final-fixes`, donc objets des autres mods couverts.
- Ajout du 2026-11-29 : Usine chimique complète pour les fluides produits (acide sulfurique depuis pétrole brut, eau et minerai de fer), 5×5, vitesse 1,25, 4 entrées et 1 sortie de fluide ; recette 2 usines chimiques + 10 circuits électroniques + 20 plaques d'acier, débloquée avec `oil-processing`. Variante baril : fluides en entrée et en sortie en barils pleins. Fluides pompés sur une tuile exclus comme produits.

## Critères d'acceptation

- [x] Mod conforme à `tools/Test-Mods.ps1` (`Plop-`, `factorio_version` 2.1, dossier `<name>_<version>`), avec `README.md`, `changelog.txt` et locales `fr` et `en`.
- [x] Machine 5×5 posable, alimentée, avec quatre entrées de fluide (les produits sont des objets).
- [x] Recettes aplaties exactes sur les exemples : barre d'acier depuis le minerai de fer, circuit électronique depuis les minerais de fer et de cuivre, plastique depuis pétrole brut et charbon (variante fluide et variante baril).
- [x] Étape data chargée sans erreur, avec et sans Space Age (`factorio.exe --create`).
- [x] Machine et recettes validées en jeu par l'utilisateur.

## Validation et preuves

2026-11-29, Windows 11, Factorio 2.1.25 (Steam), dossier d'écriture et dossier de mods isolés dans le dossier temporaire, mod de test temporaire non versionné :

- `pwsh -File tools/Test-Mods.ps1` : 7 mods conformes ; `Test-Docs` réussi.
- `factorio.exe --create` réussi sans Space Age (263 recettes générées, 3 ignorées car trop grandes) et avec Space Age, Quality et Elevated Rails (368 générées ; ignorées : 17 sans baril, 11 à plus de 4 fluides, 3 inaccessibles, 1 sans ingrédient).
- Recettes relevées, identiques avec et sans Space Age : barre d'acier = 5 minerais de fer en 32 s ; circuit électronique = 2 minerais de fer + 3 minerais de cuivre → 2 circuits en 18,5 s ; plastique = 400 pétrole brut + 9 charbon → 18 en 29 s ; variante baril = 8 barils de pétrole brut + 9 charbon → 18 plastiques + 8 barils vides.
- `factorio.exe --benchmark` sur 2500 ticks, avec et sans Space Age : recettes aplaties verrouillées au départ puis débloquées après les recherches ; machine alimentée qui produit 1 barre d'acier et 18 plastiques + 8 barils vides (réussi) ; 80 minerais de fer acceptés en entrée (plus d'une pile), panneau solaire encore en cours au terme du banc (520 s de fabrication).

Corrections faites pendant les essais : les dépôts des ruines de Fulgora (acier, câble) ne comptent plus comme matières premières ; quantités plafonnées à 65535 ; réservoirs dimensionnés pour la plus grande quantité de fluide d'une recette.

Test manuel demandé à l'utilisateur, sur une nouvelle partie avec `Plop-Usine-Complete_1.0.0` :

1. Après la recherche Automatisation, fabriquer et poser l'usine complète : 5×5, graphismes nets, tuyaux visibles sur les quatre côtés quand une recette consomme un fluide.
2. Ouvrir la machine : seules les recettes aplaties débloquées sont proposées, rangées par onglets d'objets.
3. Recette barre d'acier, minerai de fer en entrée par un bras : barres produites.
4. Recette circuit électronique, minerais de fer et de cuivre : circuits produits.
5. Après la recherche du pétrole : recette plastique avec pétrole brut par tuyau, puis variante « (barils) » avec barils pleins, barils vides en sortie.
6. Une recette aplatie absente avant la recherche de toute sa chaîne apparaît ensuite.
7. Après Traitement du pétrole : fabriquer et poser l'Usine chimique complète ; recette acide sulfurique avec pétrole brut et eau par tuyau, minerai de fer par bras : l'acide sort au sud ; variante « (barils) » : barils d'acide et barils vides en sortie.

Premier retour utilisateur (2026-11-29) : noms de recettes affichés « Unknown key: recipe-name.plop-uc-… » ; temps trop longs (somme des étapes). Corrections : nom localisé de l'objet posé sur chaque recette (Factorio ne reprend pas celui du `main_product`, Patch-fr hors de cause) ; temps = recette d'origine × option `plop-uc-time-multiplier` (2 par défaut). Relancé avec et sans Space Age : `--create` réussi (263 et 368 recettes), barre d'acier 32 s, circuits ×2 en 2 s, plastique ×18 en 18 s ; banc `--benchmark` 3/3 réussi (acier, panneaux solaires avec 80 minerais de fer en entrée, plastique en barils). Mod réinstallé dans le dossier de mods de l'utilisateur.

Second retour (2026-11-29) : il manque une usine chimique complète pour les fluides. Ajoutée ; relancé avec et sans Space Age : `--create` réussi (274 et 385 recettes) ; acide sulfurique = 500 pétrole brut + 525 eau + 3 minerais de fer → 150 en 6 s ; variante baril = 20 barils de pétrole brut + 21 barils d'eau + 6 minerais de fer → 6 barils d'acide + 35 barils vides ; banc `--benchmark` 4/4 réussi (dont l'usine chimique complète en barils). Avec Space Age, l'huile lourde est pompée sur Fulgora : elle compte comme matière première et n'a pas de recette aplatie.

Clôture le 2026-11-29 : test en jeu des deux usines validé par l'utilisateur (« Test OK »). Contrôle complet sur l'état final : `Test-Mods` conforme (7 mods), `Test-Docs` réussi (roadmap non exécutée, profil léger), `factorio.exe --create` réussi sans Space Age (274 recettes) et avec Space Age, Quality et Elevated Rails (385 recettes). Version du mod : 1.0.0 (première version, `changelog.txt`).

## Obstacles et reprise

Hypothèse retenue, non contestée au test : « débloquée le plus tôt » se mesure par la profondeur de la technologie qui débloque la recette dans l'arbre (0 pour une recette disponible dès le départ) ; à égalité, la recette qui porte le nom de l'objet l'emporte.
