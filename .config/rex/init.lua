-- opt+l opens lazygit in a floating layer over the focused window.
rex.action{
  name = "lazygit_float",
  title = "Lazygit (Float)",
  run = function(ctx)
    -- Open in the focused pane's directory, so lazygit lands on that repo.
    local cwd
    if ctx.block_id ~= nil then
      local p = rex.block.call("com.superlogical.terminal", "process", { block_id = ctx.block_id })
      if p ~= nil then
        cwd = (p.foreground or {}).cwd or (p.child or {}).cwd
      end
    end
    local _, err = rex.session.new_layer{
      bounds = { 0.06, 0.06, 0.88, 0.82 },
      focus = true,
      layout = rex.layout.block{
        flavor = "com.superlogical.terminal.shell",
        label = "lazygit",
        options = { command = { "lazygit" }, cwd = cwd },
      },
    }
    if err ~= nil then error(err, 0) end
  end,
}

rex.bind("alt+l", "lazygit_float")
