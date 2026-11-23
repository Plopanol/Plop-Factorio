local MONITOR_NAME = "lcs-monitor"
local DEBUG_PANEL = false

local function sig_type(signal)
  return signal.type or "item"
end

local function read_total(entity)
  local total = 0
  local connectors = { defines.wire_connector_id.circuit_red, defines.wire_connector_id.circuit_green }
  for _, wc in ipairs(connectors) do
    local net = entity.get_circuit_network(wc)
    if net and net.signals then
      for _, s in ipairs(net.signals) do
        local t = sig_type(s.signal)
        if t == "item" or t == "fluid" then
          total = total + s.count
        end
      end
    end
  end
  return total
end

local function set_output(entity, signal_name)
  local cb = entity.get_or_create_control_behavior()
  cb.enabled = true
  local section = cb.get_section(1) or cb.add_section()
  if signal_name then
    section.filters = {
      { value = { type = "virtual", name = signal_name, quality = "normal", comparator = "=" }, min = 1 }
    }
  else
    section.filters = {}
  end
end

local function build_debug(entity)
  local L = {}
  local function add(s) L[#L + 1] = s end
  add("=== LinkedChestSurveillance debug ===")
  add("mod version: 1.0.0")
  add("entity: " .. entity.name .. "  unit_number: " .. tostring(entity.unit_number))
  add("surface: " .. entity.surface.name ..
    ("  pos: %.1f, %.1f"):format(entity.position.x, entity.position.y))
  local rec = storage.monitors[entity.unit_number]
  add("registered in storage: " .. tostring(rec ~= nil) ..
    "  prev_total: " .. tostring(rec and rec.prev))
  local threshold = (rec and rec.threshold) or 0
  add("threshold_high: " .. tostring(threshold) ..
    (threshold > 0 and "  (>seuil => vert force)" or "  (desactive)"))
  local threshold_min = (rec and rec.threshold_min) or 0
  add("threshold_low: " .. tostring(threshold_min) ..
    (threshold_min > 0 and "  (<seuil => rouge force)" or "  (desactive)"))
  add("check interval (ticks): " .. tostring(settings.global["lcs-check-interval"].value))
  add("game tick: " .. tostring(game.tick))
  add("")

  local wires = {
    { "red", defines.wire_connector_id.circuit_red },
    { "green", defines.wire_connector_id.circuit_green },
  }
  for _, w in ipairs(wires) do
    local connector = entity.get_wire_connector(w[2], false)
    local conn = connector and connector.connection_count or 0
    local net = entity.get_circuit_network(w[2])
    if net then
      local n = net.signals and #net.signals or 0
      add(("[%s] connections=%d  network_id=%s  signals=%d")
        :format(w[1], conn, tostring(net.network_id), n))
      if net.signals then
        for _, s in ipairs(net.signals) do
          add(("    %s / %s%s = %d"):format(
            sig_type(s.signal),
            s.signal.name,
            (s.signal.quality and s.signal.quality ~= "normal") and (" (" .. s.signal.quality .. ")") or "",
            s.count))
        end
      end
    else
      add(("[%s] connections=%d  no network"):format(w[1], conn))
    end
  end
  add("")
  add("computed total (item+fluid): " .. tostring(read_total(entity)))

  local cb = entity.get_or_create_control_behavior()
  add("output enabled: " .. tostring(cb.enabled) ..
    "  sections: " .. tostring(cb.sections_count))
  local sec = cb.get_section(1)
  if sec then
    add("output filters: " .. tostring(sec.filters_count))
    for _, f in ipairs(sec.filters) do
      if f.value then
        add(("    OUT %s / %s = %s"):format(
          tostring(f.value.type), tostring(f.value.name), tostring(f.min)))
      end
    end
  else
    add("output section: none")
  end
  return table.concat(L, "\n")
end

local function update_gui(player, entity)
  if not DEBUG_PANEL then return end
  local frame = player.gui.relative["lcs-info"]
  if not frame then return end
  local tb = frame["lcs-dump"]
  if not tb then return end
  if not (entity and entity.valid) then return end
  tb.text = build_debug(entity)
end

local SLIDER_MAX = 12000

local function rec_for_player(pidx)
  local ent = storage.gui[pidx]
  if ent and ent.valid then
    return storage.monitors[ent.unit_number], ent
  end
end

local function set_threshold(pidx, id, value)
  local rec = rec_for_player(pidx)
  if not rec then return end
  if id == "max" then
    rec.threshold = value
  else
    rec.threshold_min = value
  end
end

local function row_widgets(player, id)
  local frame = player and player.gui.relative["lcs-info"]
  local row = frame and frame["lcs-row-" .. id]
  if not row then return end
  return row["lcs-slider-" .. id], row["lcs-tf-" .. id]
end

local function refresh_row(player, id, value)
  local slider, tf = row_widgets(player, id)
  if slider then slider.slider_value = math.min(value, SLIDER_MAX) end
  if tf then tf.text = tostring(value) end
end

local function add_threshold_row(frame, id, label_key, value)
  value = value or 0
  local row = frame.add({ type = "flow", name = "lcs-row-" .. id, direction = "horizontal" })
  row.style.vertical_align = "center"
  row.add({ type = "label", caption = { label_key } })
  local slider = row.add({
    type = "slider", name = "lcs-slider-" .. id,
    minimum_value = 0, maximum_value = SLIDER_MAX, value_step = 1,
    value = math.min(value, SLIDER_MAX),
  })
  slider.style.width = 130
  local tf = row.add({
    type = "textfield", name = "lcs-tf-" .. id,
    numeric = true, allow_decimal = false, allow_negative = false,
    text = tostring(value),
  })
  tf.style.width = 70
end

local function open_gui(player, entity)
  if player.gui.relative["lcs-info"] then
    player.gui.relative["lcs-info"].destroy()
  end
  local frame = player.gui.relative.add({
    type = "frame",
    name = "lcs-info",
    caption = { "lcs.title" },
    anchor = {
      gui = defines.relative_gui_type.constant_combinator_gui,
      position = defines.relative_gui_position.right,
    },
    direction = "vertical",
  })
  local rec = storage.monitors[entity.unit_number]
  add_threshold_row(frame, "max", "lcs.threshold-high", rec and rec.threshold)
  add_threshold_row(frame, "min", "lcs.threshold-low", rec and rec.threshold_min)
  if DEBUG_PANEL then
    frame.add({ type = "label", caption = { "lcs.debug-hint" } })
    local tb = frame.add({ type = "text-box", name = "lcs-dump" })
    tb.read_only = true
    tb.word_wrap = true
    tb.style.width = 420
    tb.style.height = 360
    update_gui(player, entity)
  end
end

local function close_gui(player)
  local frame = player.gui.relative["lcs-info"]
  if frame then frame.destroy() end
end

local function draw_label(entity)
  local old = storage.labels[entity.unit_number]
  if old and old.valid then old.destroy() end
  storage.labels[entity.unit_number] = rendering.draw_text({
    text = "?",
    surface = entity.surface,
    target = { entity = entity, offset = { 0, -0.42 } },
    color = { 1, 1, 1 },
    scale = 0.9,
    alignment = "center",
    vertical_alignment = "middle",
  })
end

local function register(entity)
  if entity and entity.valid and entity.name == MONITOR_NAME then
    storage.monitors[entity.unit_number] = { entity = entity, prev = nil }
    set_output(entity, nil)
    draw_label(entity)
  end
end

local function on_check()
  for unit_number, rec in pairs(storage.monitors) do
    if rec.entity and rec.entity.valid then
      local cur = read_total(rec.entity)
      local threshold = rec.threshold or 0
      local threshold_min = rec.threshold_min or 0
      if threshold > 0 and cur > threshold then
        set_output(rec.entity, "signal-green")
      elseif threshold_min > 0 and cur < threshold_min then
        set_output(rec.entity, "signal-red")
      elseif rec.prev == nil then
        set_output(rec.entity, nil)
      elseif cur > rec.prev then
        set_output(rec.entity, "signal-green")
      elseif cur < rec.prev then
        set_output(rec.entity, "signal-red")
      else
        set_output(rec.entity, nil)
      end
      rec.prev = cur
    else
      local old = storage.labels[unit_number]
      if old and old.valid then old.destroy() end
      storage.labels[unit_number] = nil
      storage.monitors[unit_number] = nil
    end
  end
  for pidx, ent in pairs(storage.gui) do
    local player = game.get_player(pidx)
    if player and player.valid and ent and ent.valid then
      update_gui(player, ent)
    else
      storage.gui[pidx] = nil
    end
  end
end

local function schedule()
  local interval = settings.global["lcs-check-interval"].value
  script.on_nth_tick(nil)
  script.on_nth_tick(interval, on_check)
end

local function rescan()
  local old = storage.monitors or {}
  storage.monitors = {}
  for _, surface in pairs(game.surfaces) do
    for _, entity in pairs(surface.find_entities_filtered({ name = MONITOR_NAME })) do
      register(entity)
    end
  end
  for unit_number, rec in pairs(storage.monitors) do
    if old[unit_number] then
      rec.threshold = old[unit_number].threshold
      rec.threshold_min = old[unit_number].threshold_min
      rec.prev = old[unit_number].prev
    end
  end
end

local function on_built(event)
  register(event.entity or event.destination)
end

script.on_init(function()
  storage.monitors = {}
  storage.gui = {}
  storage.labels = {}
  rescan()
  schedule()
end)

script.on_configuration_changed(function()
  storage.gui = storage.gui or {}
  storage.labels = storage.labels or {}
  rescan()
  schedule()
end)

script.on_load(function()
  schedule()
end)

script.on_event(defines.events.on_runtime_mod_setting_changed, function(event)
  if event.setting == "lcs-check-interval" then
    schedule()
  end
end)

script.on_event(defines.events.on_gui_opened, function(event)
  if event.gui_type == defines.gui_type.entity and event.entity
      and event.entity.valid and event.entity.name == MONITOR_NAME then
    local player = game.get_player(event.player_index)
    storage.gui[event.player_index] = event.entity
    open_gui(player, event.entity)
  end
end)

script.on_event(defines.events.on_entity_settings_pasted, function(event)
  local src, dst = event.source, event.destination
  if src and src.valid and dst and dst.valid
      and src.name == MONITOR_NAME and dst.name == MONITOR_NAME then
    local s = storage.monitors[src.unit_number]
    local d = storage.monitors[dst.unit_number]
    if s and d then
      d.threshold = s.threshold
      d.threshold_min = s.threshold_min
      for pidx, ent in pairs(storage.gui) do
        if ent == dst then
          local player = game.get_player(pidx)
          refresh_row(player, "max", d.threshold or 0)
          refresh_row(player, "min", d.threshold_min or 0)
        end
      end
    end
  end
end)

script.on_event(defines.events.on_gui_value_changed, function(event)
  local el = event.element
  if not (el and el.valid) then return end
  local id = el.name:match("^lcs%-slider%-(%a+)$")
  if not id then return end
  local value = math.floor(el.slider_value + 0.5)
  set_threshold(event.player_index, id, value)
  local player = game.get_player(event.player_index)
  local _, tf = row_widgets(player, id)
  if tf then tf.text = tostring(value) end
end)

script.on_event(defines.events.on_gui_text_changed, function(event)
  local el = event.element
  if not (el and el.valid) then return end
  local id = el.name:match("^lcs%-tf%-(%a+)$")
  if not id then return end
  local value = tonumber(el.text) or 0
  set_threshold(event.player_index, id, value)
  local player = game.get_player(event.player_index)
  local slider = row_widgets(player, id)
  if slider then slider.slider_value = math.min(value, SLIDER_MAX) end
end)

script.on_event(defines.events.on_gui_closed, function(event)
  local player = game.get_player(event.player_index)
  if player then close_gui(player) end
  storage.gui[event.player_index] = nil
end)

local build_filter = { { filter = "name", name = MONITOR_NAME } }
script.on_event(defines.events.on_built_entity, on_built, build_filter)
script.on_event(defines.events.on_robot_built_entity, on_built, build_filter)
script.on_event(defines.events.on_space_platform_built_entity, on_built, build_filter)
script.on_event(defines.events.script_raised_built, on_built, build_filter)
script.on_event(defines.events.script_raised_revive, on_built, build_filter)
script.on_event(defines.events.on_entity_cloned, function(event)
  register(event.destination)
end)
