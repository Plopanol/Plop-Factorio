-- Four train stops copied from the vanilla one; only the name, colour and icon tint change.
local kinds = {
  { name = "plop-gl-chargement", color = { r = 0.20, g = 0.75, b = 0.25 }, order = "a" },
  { name = "plop-gl-dechargement", color = { r = 0.25, g = 0.45, b = 0.95 }, order = "b" },
  { name = "plop-gl-attente", color = { r = 0.70, g = 0.70, b = 0.70 }, order = "c" },
  { name = "plop-gl-carburant", color = { r = 0.95, g = 0.55, b = 0.10 }, order = "d" },
}

local base_entity = data.raw["train-stop"]["train-stop"]
local base_item = data.raw["item"]["train-stop"]
local base_recipe = data.raw["recipe"]["train-stop"]

local prototypes_to_add = {}
for _, kind in ipairs(kinds) do
  local icons = {
    { icon = base_item.icon, icon_size = base_item.icon_size or 64, tint = kind.color },
  }

  local entity = table.deepcopy(base_entity)
  entity.name = kind.name
  entity.color = kind.color
  entity.icon = nil
  entity.icons = icons
  entity.minable = { mining_time = base_entity.minable.mining_time, result = kind.name }
  entity.placeable_by = nil

  local item = table.deepcopy(base_item)
  item.name = kind.name
  item.icon = nil
  item.icons = icons
  item.place_result = kind.name
  item.order = "b[train-automation]-b[plop-gl]-" .. kind.order

  local recipe = table.deepcopy(base_recipe)
  recipe.name = kind.name
  recipe.enabled = false
  recipe.results = { { type = "item", name = kind.name, amount = 1 } }

  table.insert(prototypes_to_add, entity)
  table.insert(prototypes_to_add, item)
  table.insert(prototypes_to_add, recipe)
end
data:extend(prototypes_to_add)

local tech = data.raw["technology"]["automated-rail-transportation"]
if tech then
  tech.effects = tech.effects or {}
  for _, kind in ipairs(kinds) do
    table.insert(tech.effects, { type = "unlock-recipe", recipe = kind.name })
  end
end
