local previous = {}

local function directory(session_id, block_id)
  local process, err = rex.block.call("com.superlogical.terminal", "process", {
    session_id = session_id,
    block_id = block_id,
  })
  if not process then error(err, 0) end
  return (process.foreground and process.foreground.cwd)
    or (process.child and process.child.cwd)
end

local function update(session_id, view)
  if not view then
    local err
    view, err = rex.call("session.view", { session_id = session_id })
    if not view then
      if tostring(err):find("session_not_found", 1, true) then
        previous[session_id] = nil
        return
      end
      error(err, 0)
    end
  end

  local prior = previous[session_id] or {}
  local current = {}
  local restored = {}

  for _, window in ipairs(view.windows) do
    local old = prior[window.window_id] or {}
    local layer, block_id
    for _, candidate in ipairs(window.layers) do
      if candidate.kind == "floating" then
        for _, block in ipairs(candidate.blocks) do
          if block.label == "Lazygit" then
            layer, block_id = candidate, block.block_id
            break
          end
        end
      end
      if layer then break end
    end

    local selected = old.selected
    if window.focused_block_id and window.focused_block_id ~= block_id then
      selected = window.focused_block_id
    end

    current[window.window_id] = {
      selected = selected,
      layer_id = layer and layer.layer_id,
      minimized = layer and layer.state == "minimized",
    }

    if layer and old.layer_id == layer.layer_id and old.minimized
      and layer.state ~= "minimized" and selected and selected ~= block_id then
      restored[#restored + 1] = {
        window_id = window.window_id,
        layer_id = layer.layer_id,
        block_id = block_id,
        selected = selected,
        bounds = layer.bounds,
      }
    end
  end

  previous[session_id] = current

  for _, item in ipairs(restored) do
    local cwd = directory(session_id, item.selected)
    if cwd and cwd ~= directory(session_id, item.block_id) then
      local closed, close_err = rex.call("session.close_layer", {
        session_id = session_id,
        layer_id = item.layer_id,
      })
      if not closed then error(close_err, 0) end

      local created, create_err = rex.call("session.new_layer", {
        session_id = session_id,
        window_id = item.window_id,
        bounds = item.bounds,
        focus = true,
        layout = {
          block = {
            flavor = "com.superlogical.terminal.shell",
            label = "Lazygit",
            options = { cwd = cwd, command = { "lazygit" } },
          },
        },
      })
      if not created then error(create_err, 0) end
    end
  end
end

rex.on("session_view_changed", function(ctx)
  update(ctx.session_id)
end)

rex.on("session_destroyed", function(_, ev)
  previous[ev.session_id] = nil
end)

local sessions, err = rex.call("session.list", {})
if not sessions then error(err, 0) end
for _, session in ipairs(sessions.sessions) do
  local result = rex.exec({ rex.args.rex_cli or "rex", "session", "inspect",
    session.session_id, "--json" })
  if result and result.ok then
    local view, decode_err = rex.json.decode(result.stdout)
    if not view then error(decode_err, 0) end
    update(session.session_id, view)
  end
end
