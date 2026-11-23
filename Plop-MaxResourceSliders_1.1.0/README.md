# Max Resource Sliders

Force les curseurs de ressources (frequence, taille, richesse) sur toutes les planetes, avec les pourcentages choisis dans les options de demarrage du mod.

## Options (Parametres > Mods > Demarrage)

| Option | Defaut | Valeurs |
|---|---|---|
| Frequence des ressources | 200 % | 16,7 / 33,3 / 50 / 100 / 200 / 300 / 600 % |
| Taille des gisements | 600 % | 0 / 16,7 / 33,3 / 50 / 100 / 200 / 300 / 600 % |
| Richesse des gisements | 600 % | 16,7 / 33,3 / 50 / 100 / 200 / 300 / 600 % |

Ce sont les crans exacts du curseur de l'ecran de generation de carte. Options de demarrage : elles ne peuvent etre changees que depuis le menu principal, et n'affectent que les chunks generes apres coup.

## Fonctionnement

`data-final-fixes.lua` parcourt `data.raw["autoplace-control"]` et retient les controles de categorie `resource` — le passage en `data-final-fixes` garantit que les ressources ajoutees par d'autres mods sont incluses. `richness` n'est ecrit que pour les controles qui le supportent.

Ces valeurs sont ecrites a deux endroits :

- `data.raw.planet[*].map_gen_settings.autoplace_controls`, pour toutes les planetes qui declarent des `map_gen_settings` (Nauvis, planetes de Space Age, planetes modees). L'ecran de nouvelle partie etant initialise depuis Nauvis, les curseurs y sont deja regles sans rien selectionner.
- un preset `max-resources` ajoute a `data.raw["map-gen-presets"]["default"]`, pour revenir a ces valeurs apres avoir essaye un autre preset.

Le preset n'est pas marque `default = true` : le jeu refuse de charger un preset par defaut qui definit des reglages (`The default preset can't have any settings defined`).

Une entree de controle n'a d'effet que si la planete place effectivement la ressource correspondante ; les entrees inutilisees sont inertes.

## Installation

Copier le dossier `Plop-MaxResourceSliders_1.1.0` dans `%APPDATA%\Factorio\mods\`, ou l'y deposer sous forme de zip du meme nom.
