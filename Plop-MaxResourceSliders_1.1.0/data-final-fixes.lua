local PRESET_NAME = "max-resources"

local multipliers = {
  ["0"] = 0,
  ["16"] = 1 / 6,
  ["33"] = 1 / 3,
  ["50"] = 0.5,
  ["100"] = 1,
  ["200"] = 2,
  ["300"] = 3,
  ["600"] = 6,
}

local function multiplier(setting_name, fallback)
  local setting = settings.startup[setting_name]
  return setting and multipliers[setting.value] or fallback
end

local FREQUENCY = multiplier("mrs-frequency", 2)
local SIZE = multiplier("mrs-size", 6)
local RICHNESS = multiplier("mrs-richness", 6)

local resource_controls = {}
for name, control in pairs(data.raw["autoplace-control"] or {}) do
  if control.category == "resource" then
    resource_controls[name] = control.richness and true or false
  end
end

local function build_controls()
  local controls = {}
  for name, has_richness in pairs(resource_controls) do
    local entry = { frequency = FREQUENCY, size = SIZE }
    if has_richness then
      entry.richness = RICHNESS
    end
    controls[name] = entry
  end
  return controls
end

local presets = data.raw["map-gen-presets"] and data.raw["map-gen-presets"]["default"]
if presets then
  presets[PRESET_NAME] = {
    order = "a[max-resources]",
    basic_settings = {
      autoplace_controls = build_controls(),
    },
  }
end

for _, planet in pairs(data.raw.planet or {}) do
  local map_gen_settings = planet.map_gen_settings
  if map_gen_settings then
    if map_gen_settings.autoplace_controls then
      for name, entry in pairs(build_controls()) do
        map_gen_settings.autoplace_controls[name] = entry
      end
    else
      map_gen_settings.autoplace_controls = build_controls()
    end
  end
end
