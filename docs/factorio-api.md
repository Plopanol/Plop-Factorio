# Référence API Factorio 2.x

Pièges et motifs de l'API Factorio 2.x rencontrés dans ces mods. La version cible et l'organisation du dépôt font foi dans [AGENTS.md](../AGENTS.md).

## Liens de référence

Documentation officielle, citée par lien pour rester à jour ([ADR-002](adr/ADR-002-documentation-factorio-par-liens.md)) :

- [API Lua de Factorio](https://lua-api.factorio.com/latest/)
- [Wiki : Modding](https://wiki.factorio.com/Modding)
- [Wiki : Tutorial:Modding tutorial/Gangsir](https://wiki.factorio.com/Tutorial:Modding_tutorial/Gangsir)
- [Wiki : Tutorial:Scripting](https://wiki.factorio.com/Tutorial:Scripting)
- [Wiki : Tutorial:Script interfaces](https://wiki.factorio.com/Tutorial:Script_interfaces)
- [Wiki : Tutorial:Mod settings](https://wiki.factorio.com/Tutorial:Mod_settings)
- [Wiki : Tutorial:Localisation](https://wiki.factorio.com/Tutorial:Localisation)

## Changements 2.1 à surveiller

`LuaGroup` remplacé par `LuaItemGroup` / `LuaItemSubGroup`, recettes avec un tableau `categories`, limites de température des générateurs modifiées.

Relevés en portant Auto Resource Redux (Factorio 2.1.25) :

| Avant | Factorio 2.1 |
|---|---|
| `entity.fluidbox[i]`, `fluidbox.get_capacity(i)` | `LuaFluidBox` supprimé : `entity.fluids_count`, `get_fluid(i)`, `set_fluid(i, fluid)`, `clear_fluid(i)`, `get_fluid_capacity(i)`, `get_fluid_filter(i)`, `get_fluid_box_prototype(i)` |
| `recipe.category` | `recipe.categories` (tableau) ou `recipe.has_category(name)` |
| `defines.inventory.assembling_machine_input` / `_output` | `defines.inventory.crafter_input` / `crafter_output` |
| `defines.relative_gui_type.storage_tank_gui` | Supprimé |
| `LuaItemPrototype.default_request_amount` | Supprimé |
| Sélection `blueprint` sans mode de tuiles | Erreur au chargement, sauf `ignore_cannot_select_tiles = true` dans `select` / `alt_select` |
| `logistic-container.animation` | `robot_door`, joué seulement au passage des robots ; `picture` pour une image fixe |

Lire un champ absent d'un objet Lua (`LuaItemPrototype`, `LuaFluidPrototype`…) lève une erreur au lieu de rendre `nil` : `(proto or {}).champ` ne protège que du prototype absent.

Une recette dont le nom diffère de celui de son produit n'hérite pas du nom localisé de son `main_product` : elle affiche « Unknown key: recipe-name.… ». Lui donner un `localised_name`, par exemple `{"?", {"item-name.X"}, {"entity-name.X"}, "X"}` (relevé en écrivant Plop-Usine-Complete).

La documentation JSON de l'API installée (`doc-html/runtime-api.json`, `prototype-api.json` du dossier du jeu) correspond exactement à la version locale : la consulter avant d'utiliser un membre.

## Changements 2.0 relevés dans Auto Resource Redux

| Factorio 1.x | Factorio 2.0 |
|---|---|
| `inventory.get_contents()` dictionnaire nom → nombre | Tableau de `{ name, quality, count }` |
| `entity.request_slot_count`, `get_request_slot(i)` | `entity.get_requester_point().filters` (sections logistiques fusionnées) |
| `control_behavior.parameters` du combinateur constant | Sections : `get_section(i).filters`, `add_section()`, 1000 filtres par section |
| `rendering.draw_sprite(...)` rend un identifiant, `rendering.destroy(id)` | Rend un `LuaRenderObject` (`obj.destroy()`) ; `target = { entity = e, offset = v }` remplace `target_offset` |
| `entity.previous_recipe` prototype | Paire `{ name, quality }` |
| `item.fuel_category`, `item.get_ammo_type().category` | `item.fuel_categories` (tableau), `item.ammo_category.name` (objets `ammo` seulement) |
| `entity_prototype.max_energy_usage` | `get_max_energy_usage()` |
| Sélection : `selection_mode`, `selection_color`… | `select = { mode, border_color, cursor_box_type, entity_filters }`, idem `alt_select` |
| `collision_mask = { "item-layer" }`, `flags = { "hidden" }`, `result =` | `collision_mask = { layers = { item = true } }`, `hidden = true`, `results = { { type, name, amount } }` |
| `fluid_box.base_area`, `height`, `base_level` | `fluid_box.volume` ; `pipe_connections` avec `direction` |
| Styles `inner_frame_in_outer_frame`, `logistics_slot_table`, `logistic_gui_tabbed_pane`… | Supprimés : `frame`, `slot_table`, `tabbed_pane`… (vérifier dans `data/core/prototypes/style.lua`) |
| `on_player_setup_blueprint` via `player.blueprint_to_setup` | `event.stack` ou `event.record` |

## Changements d'API Factorio 2.0

| Factorio 1.x | Factorio 2.0 |
|---|---|
| `global` | `storage` |
| `game.item_prototypes` | `prototypes.item` |
| `fusion-reactor-equipment` | `fission-reactor-equipment` (Space Age uniquement) |
| `enable_looted` param dans `spill_item_stack` | Supprimé |
| `LuaItemStack.blueprint_icons` | `LuaItemStack.preview_icons` (lecture seule : `default_icons`) |

## Pattern événements pour donner des items au démarrage

Les trois événements à enregistrer pour couvrir tous les cas :

```lua
script.on_event(defines.events.on_player_created,     handler)
script.on_event(defines.events.on_player_joined_game, handler)
script.on_event(defines.events.on_cutscene_cancelled, handler)
```

- `on_player_created` : nouvelle partie vanilla 2.0 (personnage immédiatement valide)
- `on_player_joined_game` : rechargement de sauvegarde
- `on_cutscene_cancelled` : **obligatoire pour Space Age** — les deux premiers événements se déclenchent AVANT que `player.character` existe (cutscene d'intro en cours)

Sans `on_cutscene_cancelled`, le kit n'est jamais donné en Space Age.

## Pattern de livraison avec retry

```lua
local function give_kit(player)
    if not player or not player.valid then return false end
    if not player.character then return false end  -- retry au prochain événement

    local inv = player.get_main_inventory()
    if not inv then return false end

    -- insérer les items...
    return true
end

local function on_player_event(event)
    storage.given = storage.given or {}
    local player = game.get_player(event.player_index)
    if player and player.valid and not storage.given[event.player_index] then
        if give_kit(player) then
            storage.given[event.player_index] = true
        end
    end
end
```

**Pourquoi `player.index` comme clé** : les objets `LuaPlayer` sont recréés à chaque chargement (userdata différent), mais `player.index` est un entier stable entre les sessions.

## Gestion overflow inventaire

```lua
local inserted = inv.insert({ name = item.name, count = item.count })
if inserted < item.count then
    player.surface.spill_item_stack(
        player.position,
        { name = item.name, count = item.count - inserted }
    )
end
```

Ne pas ignorer silencieusement — déposer au sol.

## Vérification prototype avant usage

```lua
if prototypes.item[item_name] then
    -- item existe dans cette configuration de mods
end

if prototypes.equipment["fission-reactor-equipment"] then
    -- Space Age DLC présent
end
```

## Equipment grid

```lua
local armor_stack = armor_inv[1]
if armor_stack and armor_stack.valid_for_read and armor_stack.grid then
    local grid = armor_stack.grid
    grid.put({ name = "fission-reactor-equipment" })  -- retourne nil si plein, erreur si prototype inexistant
end
```

`grid.put()` lève une erreur Lua si le prototype n'existe pas — toujours vérifier avec `prototypes.equipment` avant.

## Structure minimale d'un mod

```
mod-name_version/
  info.json       -- name, version, factorio_version, dependencies
  control.lua     -- logique runtime (événements)
  settings.lua    -- paramètres mod (optionnel)
  data.lua        -- prototypes (optionnel, si pas de nouveaux items)
```

## Piège : `iron-axe` supprimé en Factorio 2.0

L'item `iron-axe` n'existe plus. Utiliser `prototypes.item[name]` avant d'insérer pour éviter les erreurs silencieuses.
