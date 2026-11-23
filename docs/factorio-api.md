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
