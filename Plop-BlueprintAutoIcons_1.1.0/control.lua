local MAX_ICONS = 4
local MAX_TRACKED = 4000
local PENDING_TICKS = 10

local function init_storage()
  storage.configured = storage.configured or {}
  storage.configured_count = storage.configured_count or 0
  storage.pending = storage.pending or {}
end

local function add_recipe(counts, name)
  if type(name) == "table" then name = name.name end
  if name and prototypes.recipe[name] then
    counts[name] = (counts[name] or 0) + 1
  end
end

local function collect_from_blueprint(stack, counts)
  local entities = stack.get_blueprint_entities()
  if not entities then return end
  for _, entity in pairs(entities) do
    add_recipe(counts, entity.recipe)
  end
end

local function collect_from_mapping(mapping, counts)
  if not mapping then return end
  local entities = mapping.get()
  if not entities then return end
  for _, entity in pairs(entities) do
    if entity and entity.valid and entity.type == "assembling-machine" then
      local recipe = entity.get_recipe()
      if recipe then add_recipe(counts, recipe.name) end
    end
  end
end

local function main_product(recipe_proto)
  local product = recipe_proto.main_product
  if not product then
    for _, candidate in pairs(recipe_proto.products) do
      if candidate.type == "item" then
        product = candidate
        break
      end
    end
  end
  return product or recipe_proto.products[1]
end

local function signal_exists(product)
  if product.type == "item" then return prototypes.item[product.name] ~= nil end
  if product.type == "fluid" then return prototypes.fluid[product.name] ~= nil end
  return false
end

local function key_of(entry)
  return entry.type .. "/" .. entry.name
end

local function build_icons(counts)
  local consumed = {}
  for recipe_name in pairs(counts) do
    for _, ingredient in pairs(prototypes.recipe[recipe_name].ingredients) do
      consumed[key_of(ingredient)] = true
    end
  end

  local candidates = {}
  local by_key = {}
  for recipe_name, count in pairs(counts) do
    local product = main_product(prototypes.recipe[recipe_name])
    if product and signal_exists(product) then
      local key = key_of(product)
      local existing = by_key[key]
      if existing then
        existing.count = existing.count + count
      else
        local candidate = {
          type = product.type,
          name = product.name,
          count = count,
          final = not consumed[key],
        }
        by_key[key] = candidate
        candidates[#candidates + 1] = candidate
      end
    end
  end

  table.sort(candidates, function(a, b)
    if a.final ~= b.final then return a.final end
    if a.count ~= b.count then return a.count > b.count end
    return a.name < b.name
  end)

  local icons = {}
  for i = 1, math.min(#candidates, MAX_ICONS) do
    icons[i] = {
      signal = { type = candidates[i].type, name = candidates[i].name },
      index = i,
    }
  end
  return icons
end

local function player_blueprint_stack(player)
  if not player or not player.valid then return nil end
  local cursor = player.cursor_stack
  if cursor and cursor.valid_for_read and cursor.is_blueprint then return cursor end
  local opened = player.opened
  if player.opened_gui_type == defines.gui_type.item
    and opened and opened.object_name == "LuaItemStack"
    and opened.valid_for_read and opened.is_blueprint
  then
    return opened
  end
  return nil
end

local function blueprint_stack(event)
  local stack = event.stack
  if stack and stack.valid_for_read and stack.is_blueprint then return stack end
  return player_blueprint_stack(game.get_player(event.player_index))
end

local function apply_icons(stack, icons)
  if not stack.is_blueprint_setup() then return false end
  stack.preview_icons = icons
  return true
end

local function is_fresh(stack)
  if stack.label and stack.label ~= "" then return false end
  local id = stack.item_number
  return not (id and storage.configured[id])
end

local function mark_configured(stack)
  local id = stack.item_number
  if not id or storage.configured[id] then return end
  if storage.configured_count >= MAX_TRACKED then
    storage.configured = {}
    storage.configured_count = 0
  end
  storage.configured[id] = true
  storage.configured_count = storage.configured_count + 1
end

script.on_init(init_storage)
script.on_configuration_changed(init_storage)

script.on_event(defines.events.on_player_setup_blueprint, function(event)
  init_storage()
  local stack = blueprint_stack(event)
  if not stack or not is_fresh(stack) then return end

  local counts = {}
  collect_from_blueprint(stack, counts)
  if not next(counts) then
    collect_from_mapping(event.mapping, counts)
  end
  if not next(counts) then return end

  local icons = build_icons(counts)
  if #icons == 0 then return end

  if not apply_icons(stack, icons) then
    storage.pending[event.player_index] = {
      icons = icons,
      item_number = stack.item_number,
      expires = event.tick + PENDING_TICKS,
    }
  end
end)

script.on_event(defines.events.on_tick, function(event)
  if not storage.pending or not next(storage.pending) then return end

  for player_index, entry in pairs(storage.pending) do
    local done = event.tick > entry.expires
    if not done then
      local stack = player_blueprint_stack(game.get_player(player_index))
      if stack and (not entry.item_number or stack.item_number == entry.item_number) then
        done = apply_icons(stack, entry.icons)
      end
    end
    if done then storage.pending[player_index] = nil end
  end
end)

script.on_event(defines.events.on_player_configured_blueprint, function(event)
  init_storage()
  storage.pending[event.player_index] = nil
  local stack = blueprint_stack(event)
  if stack then mark_configured(stack) end
end)
