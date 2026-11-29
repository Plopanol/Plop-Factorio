-- Routing is left to the game: the "recipe" of a stop lives in its name and the recipe
-- of a train lives in its schedule, so blueprints, copies and train splits keep them
-- without any storage to synchronise.

-- Station names are shared game data, not localisable at runtime (see docs/DETTE.md).
local LOAD = "Chargement"
local UNLOAD = "Déchargement"
local DEPOT = "Attente"
local FUEL = "Carburant"

local STOPS = {
  ["plop-gl-chargement"] = { label = LOAD, has_recipe = true },
  ["plop-gl-dechargement"] = { label = UNLOAD, has_recipe = true },
  ["plop-gl-attente"] = { label = DEPOT, has_recipe = false },
  ["plop-gl-carburant"] = { label = FUEL, has_recipe = false },
}

local ROLLING_STOCK = {
  ["locomotive"] = true,
  ["cargo-wagon"] = true,
  ["fluid-wagon"] = true,
  ["artillery-wagon"] = true,
}

local FRAME = "plop_gl_frame"
local BUTTON = "plop_gl_recipe"
local WAIT_AT_DEPOT_TICKS = 60

--- Returns `{ type = "item"|"fluid", name = ... }` when `text` starts with a valid recipe tag.
local function parse_recipe(text)
  if not text then return nil end
  local kind, name = text:match("^%[(%a+)=([^%]]+)%]")
  if kind == "item" and prototypes.item[name] then return { type = "item", name = name } end
  if kind == "fluid" and prototypes.fluid[name] then return { type = "fluid", name = name } end
  return nil
end

local function station_name(recipe, label)
  if not recipe then return label end
  return "[" .. recipe.type .. "=" .. recipe.name .. "] " .. label
end

local function expected_name(entity, recipe)
  local stop = STOPS[entity.name]
  if not stop.has_recipe then return stop.label end
  return station_name(recipe, stop.label)
end

local function normalize_stop(entity)
  if not (entity and entity.valid and STOPS[entity.name]) then return end
  local name = expected_name(entity, parse_recipe(entity.backer_name))
  if entity.backer_name ~= name then entity.backer_name = name end
end

local function on_built(event)
  local entity = event.entity or event.destination
  if not (entity and entity.valid and STOPS[entity.name]) then return end
  normalize_stop(entity)
  -- One train per stop by default, so that the game spreads trains over stops of the same name.
  if not event.tags and entity.trains_limit > 1000000 then entity.trains_limit = 1 end
end

local function train_recipe(train)
  local records = train.get_schedule().get_records()
  local first = records and records[1]
  if not (first and first.station) then return nil end
  if first.station ~= station_name(parse_recipe(first.station), LOAD) then return nil end
  return parse_recipe(first.station)
end

local function write_train_schedule(train, recipe)
  local schedule = train.get_schedule()
  schedule.clear_records()
  if not recipe then return end
  schedule.add_record({
    station = station_name(recipe, LOAD),
    wait_conditions = { { type = "full" } },
  })
  schedule.add_record({
    station = station_name(recipe, UNLOAD),
    wait_conditions = { { type = "empty" } },
  })
  schedule.add_record({
    station = DEPOT,
    wait_conditions = { { type = "time", ticks = WAIT_AT_DEPOT_TICKS } },
  })
  train.manual_mode = false
end

-- GUI ---------------------------------------------------------------------------------

local function destroy_frame(player)
  local frame = player.gui.relative[FRAME]
  if frame then frame.destroy() end
end

local function to_signal(recipe)
  if not recipe then return nil end
  return { type = recipe.type, name = recipe.name }
end

local function build_frame(player, gui_type, target, recipe)
  destroy_frame(player)
  local frame = player.gui.relative.add({
    type = "frame",
    name = FRAME,
    caption = { "plop-gl.frame-caption" },
    direction = "vertical",
    anchor = { gui = gui_type, position = defines.relative_gui_position.right },
  })
  local flow = frame.add({ type = "flow", direction = "horizontal" })
  flow.style.vertical_align = "center"
  flow.add({
    type = "label",
    caption = { target == "station" and "plop-gl.station-recipe" or "plop-gl.train-recipe" },
  })
  flow.add({
    type = "choose-elem-button",
    name = BUTTON,
    elem_type = "signal",
    signal = to_signal(recipe),
    tooltip = { "plop-gl.recipe-tooltip" },
    tags = { target = target },
  })
end

local function on_gui_opened(event)
  local player = game.get_player(event.player_index)
  if not player then return end
  destroy_frame(player)
  local entity = event.entity
  if not (entity and entity.valid) then return end
  local stop = STOPS[entity.name]
  if stop and stop.has_recipe then
    build_frame(player, defines.relative_gui_type.train_stop_gui, "station", parse_recipe(entity.backer_name))
  elseif ROLLING_STOCK[entity.type] and entity.train then
    build_frame(player, defines.relative_gui_type.train_gui, "train", train_recipe(entity.train))
  end
end

local function on_gui_closed(event)
  local player = game.get_player(event.player_index)
  if player then destroy_frame(player) end
end

local function on_gui_elem_changed(event)
  local element = event.element
  if not (element and element.valid and element.name == BUTTON) then return end
  local player = game.get_player(event.player_index)
  local entity = player and player.opened
  if not (entity and entity.object_name == "LuaEntity" and entity.valid) then return end

  local value = element.elem_value
  local recipe = nil
  if value then
    local kind = value.type or "item"
    if kind ~= "item" and kind ~= "fluid" then
      player.print({ "plop-gl.virtual-signal-refused" })
      element.elem_value = nil
      return
    end
    recipe = parse_recipe("[" .. kind .. "=" .. value.name .. "]")
  end

  if element.tags.target == "station" and STOPS[entity.name] then
    entity.backer_name = expected_name(entity, recipe)
  elseif element.tags.target == "train" and entity.train then
    write_train_schedule(entity.train, recipe)
  end
end

-- Refuelling ----------------------------------------------------------------------------

local function fuel_energy(locomotive)
  local burner = locomotive.burner
  if not burner then return nil end
  local energy = burner.remaining_burning_fuel
  local inventory = burner.inventory
  if inventory then
    for _, stack in pairs(inventory.get_contents()) do
      local proto = prototypes.item[stack.name]
      if proto then energy = energy + proto.fuel_value * stack.count end
    end
  end
  return energy
end

local function needs_fuel(train)
  local threshold = settings.global["plop-gl-fuel-threshold"].value * 1000000
  for _, movers in pairs(train.locomotives) do
    for _, locomotive in pairs(movers) do
      local energy = fuel_energy(locomotive)
      if energy and energy < threshold then return true end
    end
  end
  return false
end

local function has_fuel_stop(train)
  local stops = game.train_manager.get_train_stops({
    station_name = FUEL,
    surface = train.carriages[1].surface,
    force = train.carriages[1].force,
  })
  return #stops > 0
end

local function on_train_changed_state(event)
  local train = event.train
  if not (train and train.valid) or train.state ~= defines.train_state.wait_station then return end
  if not train_recipe(train) then return end
  local station = train.station
  if station and station.backer_name == FUEL then return end
  if not needs_fuel(train) then return end

  local schedule = train.get_schedule()
  for _, record in pairs(schedule.get_records() or {}) do
    if record.station == FUEL then return end
  end
  if not has_fuel_stop(train) then return end
  schedule.add_record({
    station = FUEL,
    temporary = true,
    wait_conditions = { { type = "fuel_full" } },
    index = { schedule_index = schedule.current + 1 },
  })
end

-- Registration --------------------------------------------------------------------------

local build_filter = {}
for name in pairs(STOPS) do table.insert(build_filter, { filter = "name", name = name }) end

script.on_event(defines.events.on_built_entity, on_built, build_filter)
script.on_event(defines.events.on_robot_built_entity, on_built, build_filter)
script.on_event(defines.events.script_raised_built, on_built, build_filter)
script.on_event(defines.events.script_raised_revive, on_built, build_filter)
script.on_event(defines.events.on_entity_cloned, on_built, build_filter)

script.on_event(defines.events.on_entity_renamed, function(event)
  if event.by_script then return end
  normalize_stop(event.entity)
end)

script.on_event(defines.events.on_gui_opened, on_gui_opened)
script.on_event(defines.events.on_gui_closed, on_gui_closed)
script.on_event(defines.events.on_gui_elem_changed, on_gui_elem_changed)
script.on_event(defines.events.on_train_changed_state, on_train_changed_state)
