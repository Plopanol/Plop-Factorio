-- 5x5 crafters built from vanilla machines, graphics scaled up
-- (same technique as advanced-assembling-machine-improved, no asset reused).

local FACTOR = 5 / 3
local TINT = { r = 1, g = 0.75, b = 0.45, a = 1 }
local N, E, S, W = defines.direction.north, defines.direction.east, defines.direction.south, defines.direction.west

local function scale_position(position)
  return { (position.x or position[1]) * FACTOR, (position.y or position[2]) * FACTOR }
end

-- Sprites without an explicit scale render at 1, so they must get one too.
local function scale_graphics(value, seen)
  if type(value) ~= "table" or seen[value] then return end
  seen[value] = true
  if value.filename or value.filenames or value.stripes then
    value.scale = (value.scale or 1) * FACTOR
    if value.shift then value.shift = scale_position(value.shift) end
  end
  if value.intensity and value.size then value.size = value.size * FACTOR end
  for key, child in pairs(value) do
    if key ~= "shift" and type(child) == "table" then scale_graphics(child, seen) end
  end
end

local function template_box(machine, production_type)
  for _, box in ipairs(machine.fluid_boxes or {}) do
    if box.production_type == production_type then return box end
  end
  return machine.fluid_boxes[1]
end

local function fluid_box(template, production_type, direction, position)
  local box = table.deepcopy(template)
  box.production_type = production_type
  box.pipe_connections = { { flow_direction = production_type, direction = direction, position = position } }
  return box
end

-- spec: name, base, icon, category, ports = { {production_type, direction, position} },
-- order, ingredients, technology
local function make_machine(spec)
  local base = data.raw["assembling-machine"][spec.base]
  local machine = table.deepcopy(base)
  local templates = { input = template_box(base, "input"), output = template_box(base, "output") }

  machine.name = spec.name
  machine.icon = nil
  machine.icons = { { icon = spec.icon, tint = TINT } }
  machine.minable = { mining_time = 0.5, result = spec.name }
  machine.max_health = 800
  machine.corpse = "big-remnants"
  machine.fast_replaceable_group = nil
  machine.next_upgrade = nil
  machine.crafting_categories = { spec.category }
  machine.crafting_speed = 1.25
  machine.energy_usage = "600kW"
  machine.module_slots = 4
  machine.allowed_effects = { "consumption", "speed", "productivity", "pollution", "quality" }
  machine.effect_receiver = nil
  machine.collision_box = { { -2.4, -2.4 }, { 2.4, 2.4 } }
  machine.selection_box = { { -2.5, -2.5 }, { 2.5, 2.5 } }
  machine.fluid_boxes = {}
  for _, port in ipairs(spec.ports) do
    table.insert(machine.fluid_boxes, fluid_box(templates[port[1]], port[1], port[2], port[3]))
  end
  machine.fluid_boxes_off_when_no_fluid_recipe = spec.fluid_boxes_off_when_no_fluid_recipe
  scale_graphics(machine.graphics_set, {})
  scale_graphics(machine.graphics_set_flipped, {})
  if machine.icon_draw_specification then
    machine.icon_draw_specification.scale = (machine.icon_draw_specification.scale or 1) * FACTOR
    if machine.icon_draw_specification.shift then
      machine.icon_draw_specification.shift = scale_position(machine.icon_draw_specification.shift)
    end
  end
  machine.water_reflection = nil

  data:extend({
    { type = "recipe-category", name = spec.category },
    machine,
    {
      type = "item",
      name = spec.name,
      icons = { { icon = spec.icon, tint = TINT } },
      subgroup = "production-machine",
      order = spec.order,
      place_result = spec.name,
      stack_size = 10,
    },
    {
      type = "recipe",
      name = spec.name,
      enabled = false,
      energy_required = 2,
      ingredients = spec.ingredients,
      results = { { type = "item", name = spec.name, amount = 1 } },
    },
  })

  local technology = data.raw.technology[spec.technology]
  if technology then
    technology.effects = technology.effects or {}
    table.insert(technology.effects, { type = "unlock-recipe", recipe = spec.name })
  else
    data.raw.recipe[spec.name].enabled = true
  end
end

make_machine({
  name = "plop-usine-complete",
  base = "assembling-machine-2",
  icon = "__base__/graphics/icons/assembling-machine-2.png",
  category = "plop-usine-complete",
  order = "c[assembling-machine-3]-z[plop-usine-complete]",
  technology = "automation",
  fluid_boxes_off_when_no_fluid_recipe = true,
  ports = {
    { "input", N, { 0, -2 } }, { "input", E, { 2, 0 } }, { "input", S, { 0, 2 } }, { "input", W, { -2, 0 } },
  },
  ingredients = {
    { type = "item", name = "assembling-machine-1", amount = 2 },
    { type = "item", name = "electronic-circuit", amount = 10 },
    { type = "item", name = "iron-plate", amount = 20 },
  },
})

make_machine({
  name = "plop-usine-chimique-complete",
  base = "chemical-plant",
  icon = "__base__/graphics/icons/chemical-plant.png",
  category = "plop-usine-chimique-complete",
  order = "e[chemical-plant]-z[plop-usine-chimique-complete]",
  technology = "oil-processing",
  fluid_boxes_off_when_no_fluid_recipe = false,
  ports = {
    { "input", N, { -1, -2 } }, { "input", N, { 1, -2 } }, { "input", W, { -2, 0 } }, { "input", E, { 2, 0 } },
    { "output", S, { 0, 2 } },
  },
  ingredients = {
    { type = "item", name = "chemical-plant", amount = 2 },
    { type = "item", name = "electronic-circuit", amount = 10 },
    { type = "item", name = "steel-plate", amount = 20 },
  },
})
