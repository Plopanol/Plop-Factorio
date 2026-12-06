# Usine complète

Deux machines 5×5 qui fabriquent un produit directement à partir des matières premières, en enchaînant elles-mêmes toutes les étapes intermédiaires :

- **Usine complète** pour les objets : 5 minerais de fer donnent une barre d'acier ; 2 minerais de fer et 3 minerais de cuivre donnent 2 circuits électroniques.
- **Usine chimique complète** pour les liquides et gaz : 500 pétrole brut, 525 eau et 3 minerais de fer donnent 150 acide sulfurique.

## Usine complète

- 5×5, vitesse 1,25, 600 kW, 4 emplacements de modules, 4 entrées de fluide (une au milieu de chaque côté).
- Recette : 2 machines d'assemblage 1, 10 circuits électroniques, 20 plaques de fer.
- Débloquée avec la technologie Automatisation.
- Graphismes de la machine d'assemblage 2 mis à l'échelle et teintés.

## Usine chimique complète

- 5×5, vitesse 1,25, 600 kW, 4 emplacements de modules, 4 entrées de fluide (deux au nord, une à l'ouest, une à l'est) et 1 sortie de fluide (au sud).
- Recette : 2 usines chimiques, 10 circuits électroniques, 20 plaques d'acier.
- Débloquée avec la technologie Traitement du pétrole.
- Graphismes de l'usine chimique mis à l'échelle et teintés.

## Recettes aplaties

Au chargement du jeu (`data-final-fixes`, donc après les autres mods), le mod génère une recette par objet, `plop-uc-<objet>` pour l'Usine complète, et par fluide, `plop-uc-fluid-<fluide>` pour l'Usine chimique complète :

- **Matières premières** : produits des gisements (minerais, pierre, charbon, pétrole brut…) et fluides pompés sur une tuile (eau, lave…). Un objet qu'aucune recette utilisable ne produit (bois, poisson, fragments d'astéroïde…) est aussi traité comme brut.
- **Choix des intermédiaires** : à chaque étape, la recette débloquée le plus tôt dans l'arbre technologique (profondeur de la technologie, 0 si disponible dès le départ) ; à égalité, celle qui porte le nom de l'objet.
- **Exclues** : recettes cachées, à résultat aléatoire, en boucle (un produit aussi consommé), de recyclage, de remplissage et de vidage de barils.
- **Sous-produits** perdus : seul l'objet voulu sort.
- **Temps** : temps de la recette d'origine de l'objet × un multiplicateur (option de démarrage, 2 par défaut) ; les étapes intermédiaires ne s'ajoutent pas, puisqu'en jeu elles tournent en parallèle dans d'autres machines.
- **Nom** : celui de l'objet ; « (barils) » est ajouté pour la variante en barils.
- **Lot** : le plus petit nombre d'objets qui rend toutes les quantités entières (100 au plus, une pile au plus). Par exemple, plastique : 400 pétrole brut + 9 charbon → 18 plastiques.
- **Fluides produits** : tout fluide qu'une recette fabrique, y compris un fluide de gisement (acide sulfurique de Vulcanus), sauf ceux qu'on pompe sur une tuile (eau, lave, huile lourde de Fulgora…).
- **Lot d'un fluide** : jusqu'à 1000 unités, pour garder des quantités entières (acide sulfurique : 150 par lot).
- **Variante baril** `…-barrel` : si les fluides consommés, et le fluide produit, ont tous un baril, une seconde recette les fait entrer et sortir en barils pleins. Les barils vides libérés par les entrées servent à remplir la sortie. Tout surplus est consommé et tout manque est fourni en barils vides.
- **Conditions de surface** : intersection de celles des étapes.
- Productivité autorisée si la recette finale d'origine l'autorise.

Recettes ignorées, avec leur nombre écrit dans `factorio-current.log` : plus de 4 fluides distincts (la variante baril reste générée si elle existe), une quantité supérieure à 65535, ou un objet impossible à atteindre sans boucle.

## Option de démarrage

| Option | Défaut | Valeurs |
|---|---|---|
| Multiplicateur du temps de fabrication | 2 | 0,1 à 100 |

## Déblocage

Une recette aplatie devient disponible quand toutes les recettes de sa chaîne sont débloquées pour la force. `control.lua` le vérifie à chaque recherche terminée ou annulée, à la création ou réinitialisation d'une force et au chargement d'une partie.

## Limites connues

- Les objets complexes demandent de très grandes quantités de matières premières.
- Les réservoirs de la machine sont dimensionnés pour la plus grande quantité de fluide demandée par une recette, ce qui peut faire de gros volumes.
- Une recette débloquée par un autre moyen qu'une technologie (script d'un autre mod) n'est prise en compte qu'à la recherche suivante.

## Installation

Copier le dossier `Plop-Usine-Complete_1.0.0` dans `%APPDATA%\Factorio\mods\`, ou l'y déposer sous forme de zip du même nom.
