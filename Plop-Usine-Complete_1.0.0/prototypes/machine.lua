-- 5x5 crafter built from the vanilla assembling machine 2, graphics scaled up
-- (same technique as advanced-assembling-machine-improved, no asset reused).

local NAME = "plop-usine-complete"
local FACTOR = 5 / 3
local ICON = "__base__/graphics/icons/assembling-machine-2.png"
local TINT = { r = 1, g = 0.75, b = 0.45, a = 1 }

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

local function input_box(template, direction, position)
  local box = table.deepcopy(template)
  box.production_type = "input"
  box.pipe_connections = { { flow_direction = "input", direction = direction, position = position } }
  return box
end

local machine = table.deepcopy(data.raw["assembling-machine"]["assembling-machine-2"])
local pipe_template = machine.fluid_boxes[1]

machine.name = NAME
machine.icon = nil
machine.icons = { { icon = ICON, tint = TINT } }
machine.minable = { mining_time = 0.5, result = NAME }
machine.max_health = 800
machine.corpse = "big-remnants"
machine.fast_replaceable_group = nil
machine.next_upgrade = nil
machine.crafting_categories = { NAME }
machine.crafting_speed = 1.25
machine.energy_usage = "600kW"
machine.module_slots = 4
machine.allowed_effects = { "consumption", "speed", "productivity", "pollution", "quality" }
machine.effect_receiver = nil
machine.collision_box = { { -2.4, -2.4 }, { 2.4, 2.4 } }
machine.selection_box = { { -2.5, -2.5 }, { 2.5, 2.5 } }
machine.fluid_boxes = {
  input_box(pipe_template, defines.direction.north, { 0, -2 }),
  input_box(pipe_template, defines.direction.east, { 2, 0 }),
  input_box(pipe_template, defines.direction.south, { 0, 2 }),
  input_box(pipe_template, defines.direction.west, { -2, 0 }),
}
machine.fluid_boxes_off_when_no_fluid_recipe = true
scale_graphics(machine.graphics_set, {})
if machine.icon_draw_specification then
  machine.icon_draw_specification.scale = (machine.icon_draw_specification.scale or 1) * FACTOR
  if machine.icon_draw_specification.shift then
    machine.icon_draw_specification.shift = scale_position(machine.icon_draw_specification.shift)
  end
end
machine.water_reflection = nil

data:extend({
  { type = "recipe-category", name = NAME },
  machine,
  {
    type = "item",
    name = NAME,
    icons = { { icon = ICON, tint = TINT } },
    subgroup = "production-machine",
    order = "c[assembling-machine-3]-z[" .. NAME .. "]",
    place_result = NAME,
    stack_size = 10,
  },
  {
    type = "recipe",
    name = NAME,
    enabled = false,
    energy_required = 2,
    ingredients = {
      { type = "item", name = "assembling-machine-1", amount = 2 },
      { type = "item", name = "electronic-circuit", amount = 10 },
      { type = "item", name = "iron-plate", amount = 20 },
    },
    results = { { type = "item", name = NAME, amount = 1 } },
  },
})

local automation = data.raw.technology["automation"]
if automation then
  automation.effects = automation.effects or {}
  table.insert(automation.effects, { type = "unlock-recipe", recipe = NAME })
else
  data.raw.recipe[NAME].enabled = true
end
