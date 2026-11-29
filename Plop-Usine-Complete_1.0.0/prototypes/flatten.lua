-- Generates one "flattened" recipe per item or fluid: raw materials in, the
-- product out, every intermediate step folded into a single craft for the
-- complete factory (items) or the complete chemical plant (fluids).
-- Runs in data-final-fixes so recipes and items from other mods are covered.

local NAME = "plop-usine-complete"
local CHEMICAL_NAME = "plop-usine-chimique-complete"
local PREFIX = "plop-uc-"
local MAX_FLUIDS = 4 -- must match the fluid boxes of prototypes/machine.lua
local MAX_BATCH = 100
local MAX_FLUID_BATCH = 1000 -- fluid units are small, a batch needs more of them
local MAX_AMOUNT = 65535 -- recipe ingredient and result amounts are uint16
local EPSILON = 1e-6
local EMPTY_BARREL = "barrel"
local BARREL_ICON = "__base__/graphics/icons/fluid/barreling/empty-barrel.png"

local ITEM_TYPES = {}
if defines and defines.prototypes and defines.prototypes.item then
  for item_type in pairs(defines.prototypes.item) do ITEM_TYPES[#ITEM_TYPES + 1] = item_type end
else
  ITEM_TYPES = {
    "item", "ammo", "capsule", "gun", "item-with-entity-data", "item-with-label", "item-with-inventory",
    "item-with-tags", "selection-tool", "tool", "armor", "repair-tool", "module", "rail-planner",
    "space-platform-starter-pack",
  }
end
table.sort(ITEM_TYPES)

local function key(kind, name) return kind .. "/" .. name end
local function split(k) return k:match("^([^/]+)/(.*)$") end

local function find_item(name)
  for _, item_type in ipairs(ITEM_TYPES) do
    local item = data.raw[item_type] and data.raw[item_type][name]
    if item then return item end
  end
end

local function sorted_keys(map)
  local keys = {}
  for k in pairs(map) do keys[#keys + 1] = k end
  table.sort(keys)
  return keys
end

-- Raw materials: resources mined or pumped, and fluids pumped from a tile.
-- Trees, rocks, ruins or asteroids may drop crafted items (steel from ruins),
-- so their drops count as raw only through the "no usable recipe" fallback.
local raw = {}
for _, resource in pairs(data.raw.resource or {}) do
  local minable = resource.minable
  if minable then
    if minable.result then raw[key("item", minable.result)] = true end
    for _, result in pairs(minable.results or {}) do
      if result.name then raw[key(result.type or "item", result.name)] = true end
    end
  end
end
local pumped = {}
for _, tile in pairs(data.raw.tile or {}) do
  if tile.fluid then
    raw[key("fluid", tile.fluid)] = true
    pumped[tile.fluid] = true
  end
end

-- Unlock depth: 0 when enabled from the start, else depth of the shallowest technology.
local tech_depth, tech_visiting = {}, {}
local function depth_of(name)
  if tech_depth[name] then return tech_depth[name] end
  if tech_visiting[name] then return math.huge end
  tech_visiting[name] = true
  local depth = 1
  local tech = data.raw.technology[name]
  for _, prerequisite in pairs(tech and tech.prerequisites or {}) do
    depth = math.max(depth, 1 + depth_of(prerequisite))
  end
  tech_visiting[name] = nil
  tech_depth[name] = depth
  return depth
end

local recipe_depth = {}
for _, tech_name in ipairs(sorted_keys(data.raw.technology)) do
  local tech = data.raw.technology[tech_name]
  if tech.enabled ~= false then
    for _, effect in pairs(tech.effects or {}) do
      if effect.type == "unlock-recipe" and effect.recipe then
        local depth = depth_of(tech_name)
        if not recipe_depth[effect.recipe] or depth < recipe_depth[effect.recipe] then
          recipe_depth[effect.recipe] = depth
        end
      end
    end
  end
end

local function unlock_depth(recipe)
  if recipe.enabled ~= false then return 0 end
  return recipe_depth[recipe.name]
end

local function has_category(recipe, category)
  if recipe.category == category then return true end
  for _, c in pairs(recipe.categories or {}) do
    if c == category then return true end
  end
  return false
end

-- Candidate producers per product, sorted by preference.
local producers = {}
local barrel_of = {}
for _, recipe_name in ipairs(sorted_keys(data.raw.recipe)) do
  local recipe = data.raw.recipe[recipe_name]
  if recipe.subgroup == "fill-barrel" then
    local fluid, barrel
    for _, ingredient in pairs(recipe.ingredients or {}) do
      if ingredient.type == "fluid" then fluid = ingredient end
    end
    for _, result in pairs(recipe.results or {}) do
      if result.type ~= "fluid" then barrel = result end
    end
    if fluid and barrel and fluid.amount and barrel.amount then
      barrel_of[fluid.name] = { item = barrel.name, per_barrel = fluid.amount / barrel.amount }
    end
  end
  local depth = unlock_depth(recipe)
  local usable = depth ~= nil and not recipe.hidden and not recipe.parameter and recipe.results
    and recipe.subgroup ~= "fill-barrel" and recipe.subgroup ~= "empty-barrel"
    and not has_category(recipe, "recycling")
  if usable then
    local consumed = {}
    for _, ingredient in pairs(recipe.ingredients or {}) do
      consumed[key(ingredient.type or "item", ingredient.name)] = true
    end
    local amounts, random = {}, {}
    for _, result in pairs(recipe.results) do
      local k = key(result.type or "item", result.name)
      if result.amount_min or result.amount_max or not result.amount
        or (result.probability and result.probability < 1) or (result.extra_count_fraction or 0) > 0 then
        random[k] = true
      else
        amounts[k] = (amounts[k] or 0) + result.amount
      end
    end
    for k, amount in pairs(amounts) do
      if not random[k] and not consumed[k] and amount > 0 then
        producers[k] = producers[k] or {}
        table.insert(producers[k], { recipe = recipe, amount = amount, depth = depth })
      end
    end
  end
end
for k, list in pairs(producers) do
  local _, product = split(k)
  table.sort(list, function(a, b)
    if a.depth ~= b.depth then return a.depth < b.depth end
    local a_named, b_named = a.recipe.name == product, b.recipe.name == product
    if a_named ~= b_named then return a_named end
    return a.recipe.name < b.recipe.name
  end)
end

-- Cost of one unit: raw amounts, source recipes,
-- surface conditions and temperature limits on raw fluids. Nil when unreachable.
local function new_cost()
  return { raw = {}, sources = {}, conditions = {}, temperatures = {} }
end

local function narrow(ranges, name, low, high)
  local range = ranges[name] or { min = -math.huge, max = math.huge }
  range = { min = math.max(range.min, low or -math.huge), max = math.min(range.max, high or math.huge) }
  ranges[name] = range
  return range.min <= range.max
end

local function merge(into, cost, factor)
  for k, amount in pairs(cost.raw) do into.raw[k] = (into.raw[k] or 0) + amount * factor end
  for source in pairs(cost.sources) do into.sources[source] = true end
  for property, range in pairs(cost.conditions) do
    if not narrow(into.conditions, property, range.min, range.max) then return false end
  end
  for fluid, range in pairs(cost.temperatures) do
    if not narrow(into.temperatures, fluid, range.min, range.max) then return false end
  end
  return true
end

local memo, in_progress = {}, {}
local resolve

local function try_producer(producer)
  local recipe = producer.recipe
  local per_unit = 1 / producer.amount
  local cost = new_cost()
  cost.sources[recipe.name] = true
  for _, condition in pairs(recipe.surface_conditions or {}) do
    if not narrow(cost.conditions, condition.property, condition.min, condition.max) then return nil end
  end
  for _, ingredient in pairs(recipe.ingredients or {}) do
    local k = key(ingredient.type or "item", ingredient.name)
    local quantity = ingredient.amount * per_unit
    if raw[k] or not producers[k] then
      cost.raw[k] = (cost.raw[k] or 0) + quantity
      if ingredient.type == "fluid" then
        local low = ingredient.minimum_temperature or ingredient.temperature
        local high = ingredient.maximum_temperature or ingredient.temperature
        if not narrow(cost.temperatures, ingredient.name, low, high) then return nil end
      end
    else
      local sub = resolve(k)
      if not sub or not merge(cost, sub, quantity) then return nil end
    end
  end
  return cost
end

resolve = function(k)
  if memo[k] then return memo[k], memo[k].producer end
  if in_progress[k] then return nil end
  in_progress[k] = true
  local cost
  for _, producer in ipairs(producers[k] or {}) do
    cost = try_producer(producer)
    if cost then
      cost.producer = producer
      break
    end
  end
  in_progress[k] = nil
  memo[k] = cost
  return cost
end

-- Smallest batch giving whole amounts; each entry is { amount, divisor }.
local function find_batch(entries, max_batch)
  local largest = 0
  for _, entry in ipairs(entries) do largest = math.max(largest, entry[1] / entry[2]) end
  local limit = math.min(max_batch, math.max(1, math.floor(MAX_AMOUNT / math.max(largest, EPSILON))))
  for batch = 1, limit do
    local whole = true
    for _, entry in ipairs(entries) do
      local value = entry[1] * batch / entry[2]
      if math.abs(value - math.floor(value + 0.5)) > EPSILON then
        whole = false
        break
      end
    end
    if whole then return batch end
  end
  return 1
end

local function round_up(value)
  local nearest = math.floor(value + 0.5)
  if math.abs(value - nearest) <= EPSILON then return nearest end
  return math.ceil(value)
end

local function item_name_of(item)
  if item.localised_name then return item.localised_name end
  return {
    "?", { "item-name." .. item.name },
    { "entity-name." .. (type(item.place_result) == "string" and item.place_result or item.name) },
    { "equipment-name." .. (type(item.place_as_equipment_result) == "string" and item.place_as_equipment_result or item.name) },
    item.name,
  }
end

local function icons_of(prototype)
  if prototype.icons then return table.deepcopy(prototype.icons) end
  return { { icon = prototype.icon, icon_size = prototype.icon_size } }
end

local function surface_conditions(cost)
  local list = {}
  for _, property in ipairs(sorted_keys(cost.conditions)) do
    local range = cost.conditions[property]
    local condition = { property = property }
    if range.min > -math.huge then condition.min = range.min end
    if range.max < math.huge then condition.max = range.max end
    list[#list + 1] = condition
  end
  if #list > 0 then return list end
end

-- Target of a flattened recipe: an item for the complete factory, a fluid
-- for the complete chemical plant.
local function item_target(item)
  return {
    kind = "item", name = item.name, category = NAME, recipe_name = PREFIX .. item.name,
    localised_name = item_name_of(item), icons = icons_of(item),
    subgroup = item.subgroup or "other", order = item.order,
    max_batch = math.min(MAX_BATCH, item.stack_size or 1),
  }
end

local function fluid_target(fluid)
  return {
    kind = "fluid", name = fluid.name, category = CHEMICAL_NAME, recipe_name = PREFIX .. "fluid-" .. fluid.name,
    localised_name = fluid.localised_name or { "fluid-name." .. fluid.name }, icons = icons_of(fluid),
    subgroup = fluid.subgroup or "fluid", order = fluid.order,
    max_batch = MAX_FLUID_BATCH,
  }
end

local function product_temperature(target, cost)
  for _, result in pairs(cost.producer.recipe.results) do
    if result.type == "fluid" and result.name == target.name then return result.temperature end
  end
end

-- Vanilla steps run in parallel machines, so the final recipe time, scaled
-- by a startup setting, stands for the whole chain instead of a sum.
local TIME_MULTIPLIER = settings.startup["plop-uc-time-multiplier"].value

local function base_recipe(target, cost, batch)
  local top = cost.producer.recipe
  local unit_time = (top.energy_required or 0.5) / cost.producer.amount
  local product = { type = target.kind, name = target.name, amount = batch }
  if target.kind == "fluid" then product.temperature = product_temperature(target, cost) end
  return {
    type = "recipe",
    name = target.recipe_name,
    categories = { target.category },
    enabled = false,
    energy_required = unit_time * batch * TIME_MULTIPLIER,
    localised_name = target.localised_name,
    ingredients = {},
    results = { product },
    main_product = target.name,
    subgroup = target.subgroup,
    order = target.order,
    allow_productivity = top.allow_productivity,
    maximum_productivity = top.maximum_productivity,
    allow_decomposition = false,
    allow_as_intermediate = false,
    hide_from_player_crafting = true,
    auto_recycle = false,
    surface_conditions = surface_conditions(cost),
  }
end

local function fluid_ingredient(cost, fluid, amount)
  local ingredient = { type = "fluid", name = fluid, amount = amount }
  local range = cost.temperatures[fluid]
  if range then
    if range.min > -math.huge then ingredient.minimum_temperature = range.min end
    if range.max < math.huge then ingredient.maximum_temperature = range.max end
  end
  return ingredient
end

local function fluid_variant(target, cost, raw_keys)
  local entries = {}
  for _, k in ipairs(raw_keys) do entries[#entries + 1] = { cost.raw[k], 1 } end
  local batch = find_batch(entries, target.max_batch)
  local recipe = base_recipe(target, cost, batch)
  for _, k in ipairs(raw_keys) do
    local kind, name = split(k)
    local amount = round_up(cost.raw[k] * batch)
    if kind == "fluid" then
      table.insert(recipe.ingredients, fluid_ingredient(cost, name, amount))
    else
      table.insert(recipe.ingredients, { type = "item", name = name, amount = amount })
    end
  end
  return recipe
end

local function usable_barrel(fluid)
  local barrel = barrel_of[fluid]
  if barrel and find_item(barrel.item) then return barrel end
end

-- Fluids in, and a fluid product out, travel in filled barrels; the empty
-- barrels freed by the inputs refill the output, the balance goes in or out.
local function barrel_variant(target, cost, raw_keys)
  local entries = {}
  local output_barrel
  if target.kind == "fluid" then
    output_barrel = usable_barrel(target.name)
    if not output_barrel then return nil end
    entries[#entries + 1] = { 1, output_barrel.per_barrel }
  end
  for _, k in ipairs(raw_keys) do
    local kind, name = split(k)
    if kind == "fluid" then
      local barrel = usable_barrel(name)
      if not barrel then return nil end
      entries[#entries + 1] = { cost.raw[k], barrel.per_barrel }
    else
      entries[#entries + 1] = { cost.raw[k], 1 }
    end
  end
  local batch = find_batch(entries, target.max_batch)
  if output_barrel and batch < output_barrel.per_barrel then
    batch = math.ceil(output_barrel.per_barrel)
  end
  local recipe = base_recipe(target, cost, batch)
  recipe.name = target.recipe_name .. "-barrel"
  recipe.localised_name = { "recipe-name.plop-uc-barrel", target.localised_name }
  recipe.icons = table.deepcopy(target.icons)
  table.insert(recipe.icons, { icon = BARREL_ICON, icon_size = 64, scale = 0.25, shift = { -8, 8 } })
  local freed = 0
  for _, k in ipairs(raw_keys) do
    local kind, name = split(k)
    if kind == "fluid" then
      local count = round_up(cost.raw[k] * batch / barrel_of[name].per_barrel)
      freed = freed + count
      table.insert(recipe.ingredients, { type = "item", name = barrel_of[name].item, amount = count })
    else
      table.insert(recipe.ingredients, { type = "item", name = name, amount = round_up(cost.raw[k] * batch) })
    end
  end
  if output_barrel then
    local filled = math.floor(batch / output_barrel.per_barrel + EPSILON)
    recipe.results = { { type = "item", name = output_barrel.item, amount = filled } }
    recipe.main_product = output_barrel.item
    freed = freed - filled
  end
  if freed > 0 then
    table.insert(recipe.results, { type = "item", name = EMPTY_BARREL, amount = freed })
  elseif freed < 0 then
    table.insert(recipe.ingredients, { type = "item", name = EMPTY_BARREL, amount = -freed })
  end
  return recipe
end

local function within_limits(recipe)
  for _, list in ipairs({ recipe.ingredients, recipe.results }) do
    for _, entry in ipairs(list) do
      if entry.amount > MAX_AMOUNT then return false end
    end
  end
  return true
end

local generated, skipped, sources = {}, {}, {}
local function skip(reason) skipped[reason] = (skipped[reason] or 0) + 1 end

-- Mined fluids still get a recipe when one makes them (sulfuric acid is a
-- geyser on Vulcanus); fluids pumped from tiles and raw items do not, water
-- or ores made the long way would clutter the list.
local function target_of(k)
  local kind, name = split(k)
  if kind == "item" then
    local item = find_item(name)
    if item and not raw[k] and not item.hidden and not item.parameter and item.subgroup ~= "barrel" then
      return item_target(item)
    end
  elseif kind == "fluid" then
    local fluid = data.raw.fluid[name]
    if fluid and not pumped[name] and not fluid.hidden and not fluid.parameter then return fluid_target(fluid) end
  end
end

for _, k in ipairs(sorted_keys(producers)) do
  local target = target_of(k)
  if target then
    local cost = resolve(k)
    if not cost then
      skip("unreachable")
    elseif next(cost.raw) == nil then
      skip("no-ingredient")
    else
      local raw_keys = sorted_keys(cost.raw)
      local fluids = 0
      for _, raw_key in ipairs(raw_keys) do
        if split(raw_key) == "fluid" then fluids = fluids + 1 end
      end
      local source_list = sorted_keys(cost.sources)
      local function add(recipe)
        if not within_limits(recipe) then
          skip("too-large")
          return
        end
        generated[#generated + 1] = recipe
        sources[recipe.name] = source_list
      end
      if fluids <= MAX_FLUIDS then
        add(fluid_variant(target, cost, raw_keys))
      else
        skip("too-many-fluids")
      end
      if fluids > 0 or target.kind == "fluid" then
        local recipe = barrel_variant(target, cost, raw_keys)
        if recipe then add(recipe) else skip("no-barrel") end
      end
    end
  end
end

-- A crafter only starts when a fluid box holds the whole ingredient amount.
local largest_fluid = 0
for _, recipe in ipairs(generated) do
  for _, list in ipairs({ recipe.ingredients, recipe.results }) do
    for _, entry in ipairs(list) do
      if entry.type == "fluid" then largest_fluid = math.max(largest_fluid, entry.amount) end
    end
  end
end
for _, machine_name in ipairs({ NAME, CHEMICAL_NAME }) do
  local machine = data.raw["assembling-machine"][machine_name]
  for _, box in ipairs(machine and machine.fluid_boxes or {}) do
    box.volume = math.max(box.volume or 1000, math.ceil(largest_fluid * 2 / 1000) * 1000)
  end
end

if #generated > 0 then data:extend(generated) end
data:extend({ { type = "mod-data", name = NAME, data = { sources = sources } } })

local summary = {}
for _, reason in ipairs(sorted_keys(skipped)) do summary[#summary + 1] = reason .. "=" .. skipped[reason] end
log(NAME .. ": " .. #generated .. " recipes generated; skipped: " .. (#summary > 0 and table.concat(summary, ", ") or "none"))
