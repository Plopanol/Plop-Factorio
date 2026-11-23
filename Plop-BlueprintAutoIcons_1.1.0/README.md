# Blueprint Auto Icons

A la creation d'un blueprint, les icones par defaut (basees sur les entites : assembleuse, inserteur, convoyeur) sont remplacees par les **produits des recettes** des machines contenues dans la selection.

## Regles

- **Produits finaux d'abord** : un produit consomme comme ingredient par une autre recette du blueprint est declasse. Un blueprint `circuit vert -> circuit rouge` affiche `circuit rouge` en icone 1, `circuit vert` en icone 2.
- Departage : nombre de machines produisant la recette, puis ordre alphabetique (deterministe en multijoueur).
- 4 icones au maximum.
- Sources prises en compte : machines de type `assembling-machine` (assembleuse, usine chimique, raffinerie, centrifugeuse, fonderie, biochambre, usine electromagnetique). Les fours, foreuses et silos sont ignores.
- Produits fluides supportes (signal de type `fluid`).
- Aucune machine a recette dans la selection : les icones du jeu sont laissees intactes.

## Creation seulement

Le mod n'agit que sur un blueprint neuf. Il ne touche pas aux icones quand :

- le blueprint porte deja un nom (`label`) ;
- le blueprint est deja passe par la fenetre de configuration (`on_player_configured_blueprint`), suivi par `item_number` dans `storage.configured`.

« Selectionner un nouveau contenu » sur un blueprint existant preserve donc les icones choisies a la main.

## Fonctionnement

`on_player_setup_blueprint` lit les recettes via `stack.get_blueprint_entities()`. Si le blueprint n'est pas encore rempli au moment de l'evenement, le repli passe par `event.mapping.get()` et `entity.get_recipe()` sur les entites reelles.

Le produit retenu pour une recette est `main_product`, sinon le premier produit de type `item`, sinon le premier produit. Son existence est verifiee dans `prototypes.item` / `prototypes.fluid` avant ecriture.

Les icones sont ecrites dans `LuaItemStack.preview_icons` (`blueprint_icons` de Factorio 1.x n'existe plus en 2.0).

Aucun prototype, aucun reglage : le mod est purement runtime.

## Installation

Copier le dossier `Plop-BlueprintAutoIcons_1.1.0` dans `%APPDATA%\Factorio\mods\`, ou l'y deposer sous forme de zip du meme nom.
