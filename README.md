# Plop-Factorio

Dépôt de développement de mods Factorio 2.1 de Plopanol (`Plop-*`).

## Projet

- Finalité : Dépôt de développement des mods Factorio 2.1 de Plopanol (`Plop-*`) : moniteur de circuit, curseurs de ressources, icônes de blueprint, gares logistiques et usines complètes.

## Contenu

| Dossier | Description |
|---|---|
| `Plop-LinkedChestSurveillance_1.1.0/` | Mod — moniteur de contenu de réseau de circuit (voir son README) |
| `Plop-MaxResourceSliders_1.1.0/` | Mod — force les curseurs de ressources sur toutes les planètes (voir son README) |
| `Plop-BlueprintAutoIcons_1.1.0/` | Mod — icônes de blueprint calculées depuis les recettes (voir son README) |
| `Plop-Gare-Logistique_1.0.1/` | Mod — gares de chargement, déchargement, attente et carburant pilotées par une recette (voir son README) |
| `Plop-Usine-Complete_1.0.0/` | Mod — usines 5×5 qui fabriquent tout objet ou fluide depuis les matières premières (voir son README) |
| `docs/` | Documentation du projet : [référence API Factorio 2.x](docs/factorio-api.md), liens vers le wiki officiel, registres |
| `tools/` | `Test-Mods.ps1` (contrôle des `info.json`) et outils communs (`tools/commun/`) |
| `AGENTS.md` | Règles de travail du dépôt (`CLAUDE.md` l'importe) |

## Plop-LinkedChestSurveillance

Moniteur en forme de lampe qui surveille l'évolution d'un contenu lu sur le réseau de circuit.

- Contenu qui **augmente** → émet `signal-green = 1`
- Contenu qui **diminue** → émet `signal-red = 1`
- Contenu **stable** → aucune sortie
- Seuil haut / seuil bas configurables par entité (force vert/rouge au-delà des seuils)

Réglage global `lcs-check-interval` : intervalle de comparaison en ticks (défaut 600, min 12, max 3600).

Détails et câblage : [`Plop-LinkedChestSurveillance_1.1.0/README.md`](Plop-LinkedChestSurveillance_1.1.0/README.md).

## Plop-BlueprintAutoIcons

À la création d'un blueprint, les icônes par défaut (basées sur les entités) sont remplacées par les produits des recettes des machines sélectionnées.

- **Produits finaux d'abord** : un produit consommé par une autre recette du blueprint est déclassé
- Départage par nombre de machines, puis ordre alphabétique
- 4 icônes maximum, produits fluides inclus
- N'agit qu'à la création : un blueprint nommé ou déjà configuré garde ses icônes

Détails : [`Plop-BlueprintAutoIcons_1.1.0/README.md`](Plop-BlueprintAutoIcons_1.1.0/README.md).

## Plop-Usine-Complete

Usines 5×5 qui fabriquent n'importe quel objet (Usine complète) ou fluide (Usine chimique complète) directement à partir des matières premières, en enchaînant elles-mêmes les intermédiaires (minerai de fer → barre d'acier ; pétrole brut, eau et minerai de fer → acide sulfurique).

- Une recette « aplatie » par objet, générée au chargement, plus une variante en barils quand des fluides entrent
- Vitesse 1,25, débloquée avec l'automatisation
- Recette aplatie disponible quand toute sa chaîne est recherchée

Détails : [`Plop-Usine-Complete_1.0.0/README.md`](Plop-Usine-Complete_1.0.0/README.md).

## Plop-Gare-Logistique

Logistique ferroviaire simple, alternative à LTN : gares de chargement, de déchargement, d'attente (facultative) et de carburant.

- Une recette (objet ou fluide) sur les gares de chargement et de déchargement et sur les trains
- Horaire écrit par le mod ; répartition par la limite de trains des gares
- Passage automatique en gare de carburant sous un seuil réglable

Détails : [`Plop-Gare-Logistique_1.0.1/README.md`](Plop-Gare-Logistique_1.0.1/README.md).

## Installation d'un mod

Copier le dossier `<nom>_<version>/` dans le répertoire `mods` de Factorio :

- Windows : `%APPDATA%\Factorio\mods\`
- Linux : `~/.factorio/mods/`
- macOS : `~/Library/Application Support/factorio/mods/`

Ou zipper le dossier : le zip `<nom>_<version>.zip` doit contenir le seul dossier `<nom>_<version>/`, `info.json` directement dedans.

## Licence

Licence MIT, voir [`LICENSE`](LICENSE). Les mods tiers adaptés localement ne sont pas publiés ([ADR-001](docs/adr/ADR-001-mods-tiers-non-publies.md)).

Factorio est une marque de Wube Software ; ce dépôt n'est pas affilié à Wube Software.
