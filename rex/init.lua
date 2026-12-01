rex.action{
  name = "floating_lazygit",
  title = "Toggle Floating Lazygit",
  run = function(ctx)
    if not ctx.block_id then error("Select a terminal pane first", 0) end

    local source, source_err = rex.session.describe_block{ block_id = ctx.block_id }
    if not source then error(source_err, 0) end
    local view, view_err = rex.session.view{}
    if not view then error(view_err, 0) end
    local process, err = rex.block.call("com.superlogical.terminal", "process", {
      block_id = ctx.block_id,
    })
    if not process then error(err, 0) end
    local cwd = (process.foreground and process.foreground.cwd)
      or (process.child and process.child.cwd)
    if not cwd then error("Cannot determine the selected pane's directory", 0) end

    for _, window in ipairs(view.windows) do
      if window.window_id == source.block.window_id then
        for _, layer in ipairs(window.layers) do
          if layer.kind == "floating" then
            for _, block in ipairs(layer.blocks) do
              if block.label == "Lazygit" then
                local lazygit_process, process_err = rex.block.call(
                  "com.superlogical.terminal", "process", { block_id = block.block_id })
                if not lazygit_process then error(process_err, 0) end
                local lazygit_cwd = (lazygit_process.foreground and lazygit_process.foreground.cwd)
                  or (lazygit_process.child and lazygit_process.child.cwd)

                if block.block_id == ctx.block_id or lazygit_cwd == cwd then
                  local restore = layer.state == "minimized"
                  local result, toggle_err = rex.call("session.set_layer_state", {
                    session_id = ctx.session_id,
                    layer_id = layer.layer_id,
                    state = restore and "normal" or "minimized",
                    focus = restore,
                  })
                  if not result then error(toggle_err, 0) end
                  return result
                end

                local closed, close_err = rex.call("block.close", {
                  session_id = ctx.session_id,
                  block_id = block.block_id,
                })
                if not closed then error(close_err, 0) end
              end
            end
          end
        end
      end
    end

    local layer, layer_err = rex.session.new_layer{
      window_id = source.block.window_id,
      bounds = { 0.05, 0.05, 0.9, 0.9 },
      focus = true,
      layout = rex.layout.block{
        flavor = "com.superlogical.terminal.shell",
        label = "Lazygit",
        options = { cwd = cwd, command = { "lazygit" } },
      },
    }
    if not layer then error(layer_err, 0) end
    return layer
  end,
}

rex.bind("cmd+g", "floating_lazygit")
rex.bind("cmd+r", "com.superlogical.terminal.clear")
