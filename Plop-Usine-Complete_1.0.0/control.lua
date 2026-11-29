-- A technology cannot require several unlocks at once: a flattened recipe is
-- enabled here once every recipe of its chain is enabled for the force.

local NAME = "plop-usine-complete"

local function chain_sources()
  local mod_data = prototypes.mod_data[NAME]
  return mod_data and mod_data.data.sources or {}
end

local function refresh(force)
  if not (force and force.valid) then return end
  local recipes = force.recipes
  for flat_name, source_names in pairs(chain_sources()) do
    local flat = recipes[flat_name]
    if flat then
      local unlocked = true
      for _, source_name in ipairs(source_names) do
        local source = recipes[source_name]
        if not (source and source.enabled) then
          unlocked = false
          break
        end
      end
      flat.enabled = unlocked
    end
  end
end

local function refresh_all()
  for _, force in pairs(game.forces) do refresh(force) end
end

local function on_research(event) refresh(event.research.force) end
local function on_force(event) refresh(event.force) end

script.on_init(refresh_all)
script.on_configuration_changed(refresh_all)
script.on_event(defines.events.on_research_finished, on_research)
script.on_event(defines.events.on_research_reversed, on_research)
script.on_event(defines.events.on_force_created, on_force)
script.on_event(defines.events.on_force_reset, on_force)
script.on_event(defines.events.on_technology_effects_reset, on_force)
