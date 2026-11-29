# Gare logistique

Logistique ferroviaire minimale, alternative simple à LTN : on donne une « recette » (un objet ou un fluide) aux gares et aux trains, et les trains circulent seuls entre les gares de la même recette.

## Gares

Quatre gares, débloquées avec la technologie Transport ferroviaire automatisé, même recette que la gare vanilla (5 circuits électroniques, 6 plaques de fer, 6 tiges de fer, 3 plaques d'acier) :

| Gare | Couleur | Nom donné par le mod | Rôle |
|---|---|---|---|
| Chargement | verte | `[objet] Chargement` | Les trains de la même recette s'y remplissent |
| Déchargement | bleue | `[objet] Déchargement` | Les trains de la même recette s'y vident |
| Attente | grise | `Attente` | Facultative : les trains y patientent entre deux tournées |
| Carburant | orange | `Carburant` | Les trains à court de carburant y font le plein |

- La recette d'une gare de chargement ou de déchargement se choisit dans le panneau « Gare logistique » à droite de la fenêtre de la gare ; elle est écrite dans le nom de la gare, donc conservée par les plans et les copier-coller.
- Le mod impose le nom : un renommage à la main est corrigé aussitôt.
- Une gare posée reçoit une limite de 1 train ; elle reste réglable dans la fenêtre vanilla.
- Le transfert se fait comme d'habitude : inseuses pour les objets, pompes pour les fluides.

## Trains

La recette d'un train se choisit dans le panneau « Gare logistique » de la fenêtre d'une locomotive ou d'un wagon. Le mod écrit alors l'horaire et passe le train en automatique :

1. `[objet] Chargement` — jusqu'à cargaison pleine (wagons et wagons-citernes) ;
2. `[objet] Déchargement` — jusqu'à cargaison vide.

Le jeu choisit lui-même une gare libre parmi celles qui portent le même nom, selon leur limite de trains ; sans gare libre, le train reste où il est. Vider le choix efface l'horaire.

## Attente

La gare d'attente est facultative. À la fin d'un déchargement, s'il existe une gare `Attente` sur la surface, le mod ajoute un arrêt temporaire `Attente` (1 seconde) : le train y patiente jusqu'à ce qu'une gare de chargement se libère. Sans gare d'attente, le train repart directement vers une gare de chargement ; si aucune n'est libre, il attend à la gare de déchargement et l'occupe.

Les trains réglés avec la version 1.0.0 perdent leur arrêt `Attente` fixe au chargement de la partie.

## Carburant

À chaque arrêt en gare, si une locomotive à combustion a moins de carburant que le seuil (réglage de carte « Seuil de carburant », 200 MJ par défaut, soit 50 charbons), le mod ajoute un arrêt temporaire `Carburant` juste après, jusqu'à carburant plein. Rien n'est ajouté s'il n'existe aucune gare de carburant sur la surface. Les locomotives électriques ne sont pas concernées.

## Limites

- Un train chargé sans gare de déchargement libre attend à la gare de chargement et l'occupe ; de même au déchargement sans gare d'attente ni gare de chargement libre.
- Aucun contrôle de cohérence entre wagons et recette : un train de wagons-citernes avec une recette d'objet ne se remplira jamais.
- Un train d'un groupe de trains : l'horaire écrit s'applique à tout le groupe.
- Les mots des noms de gares sont en français dans toutes les langues ([écart assumé](../docs/DETTE.md)).
