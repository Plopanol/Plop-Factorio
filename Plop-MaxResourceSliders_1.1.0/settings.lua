local scale_values = { "16", "33", "50", "100", "200", "300", "600" }
local size_values = { "0", "16", "33", "50", "100", "200", "300", "600" }

data:extend({
  {
    type = "string-setting",
    name = "mrs-frequency",
    setting_type = "startup",
    default_value = "200",
    allowed_values = scale_values,
    order = "a",
  },
  {
    type = "string-setting",
    name = "mrs-size",
    setting_type = "startup",
    default_value = "600",
    allowed_values = size_values,
    order = "b",
  },
  {
    type = "string-setting",
    name = "mrs-richness",
    setting_type = "startup",
    default_value = "600",
    allowed_values = scale_values,
    order = "c",
  },
})
