local decider = data.raw["decider-combinator"]["decider-combinator"]

local monitor = table.deepcopy(data.raw["constant-combinator"]["constant-combinator"])
monitor.name = "lcs-monitor"
monitor.minable = { mining_time = 0.1, result = "lcs-monitor" }
monitor.icon = "__base__/graphics/icons/decider-combinator.png"
monitor.icon_size = 64

monitor.sprites = table.deepcopy(decider.sprites)
monitor.collision_box = table.deepcopy(decider.collision_box)
monitor.selection_box = table.deepcopy(decider.selection_box)
monitor.tile_width = decider.tile_width
monitor.tile_height = decider.tile_height

data:extend({
  monitor,
  {
    type = "item",
    name = "lcs-monitor",
    icon = "__base__/graphics/icons/decider-combinator.png",
    icon_size = 64,
    subgroup = "circuit-network",
    order = "b[lcs-monitor]",
    place_result = "lcs-monitor",
    stack_size = 50
  },
  {
    type = "recipe",
    name = "lcs-monitor",
    enabled = true,
    ingredients = {
      { type = "item", name = "small-lamp", amount = 1 },
      { type = "item", name = "electronic-circuit", amount = 2 },
      { type = "item", name = "copper-cable", amount = 5 }
    },
    results = { { type = "item", name = "lcs-monitor", amount = 1 } }
  }
})
