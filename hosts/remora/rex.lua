local remora = "REMORA"
rex.host{
  label = remora,
  id = "host:b5166fe3-0dc3-5409-95fb-899761ada44b",
  endpoint = "http://127.0.0.1:7297",
  icon = "server.rack",
}

-- Client half of "New Remora Project": prompts here, then has remora's create_project action
-- (homes/umbra/rex.lua) make the directory and session, since files can only be made server-side.
rex.action{
  name = "new_remora_project",
  title = "New Remora Project",
  run = function()
    local name = rex.ui.input{ title = "Project name", placeholder = "my-project" }
    if not name then return end
    local response, err = rex.server(remora).call("client.action", {
      action = "create_project", args = { name = name },
    })
    if not response then error(tostring(err), 0) end
    local session = response.result
    if not session or not session.session_id then error("remora returned no session ID", 0) end
    rex.client.queue("session.select", { session_id = session.session_id })
  end,
}

-- Replace Rex's Windows default shortcuts with Windows Terminal's. Copy mode keeps its defaults.
local defaults = {
  ["alt+"] = "enter",
  ["ctrl+"] = ", - . / 0 = [ ] c d end f g home insert k n p pagedown pageup tab v",
  ["ctrl+alt+"] = "down enter left m right t up",
  ["ctrl+alt+shift+"] = "[ ] down enter left right up",
  ["ctrl+shift+"] = ", [ ] a c d enter f g i insert k m n o p pagedown pageup s t tab v w",
  [""] = "f1 f11 f3 f6",
  ["shift+"] = "f3 insert pagedown pageup",
}
for prefix, keys in pairs(defaults) do
  for key in keys:gmatch("%S+") do rex.unbind(prefix .. key) end
end
for n = 1, 9 do rex.unbind("ctrl+shift+" .. n) end

-- Clipboard
rex.bind("ctrl+c", "pane.copy")
rex.bind("ctrl+shift+c", "pane.copy")
rex.bind("ctrl+insert", "pane.copy")
rex.bind("ctrl+v", "pane.paste")
rex.bind("ctrl+shift+v", "pane.paste")
rex.bind("shift+insert", "pane.paste")
rex.bind("ctrl+shift+a", "pane.select_all")
rex.bind("ctrl+shift+m", "pane.copy_mode.enter")
rex.bind("ctrl+shift+f", "client.find.open")

-- Tabs and windows
rex.bind("ctrl+shift+t", "client.tab.new")
rex.bind("ctrl+shift+space", "client.tab.new.shell")
rex.bind("ctrl+shift+n", "client.window.new")
rex.bind("ctrl+tab", "client.tab.next")
rex.bind("ctrl+shift+tab", "client.tab.previous")
for i = 1, 8 do
  rex.bind("ctrl+alt+" .. i, "client.tab.goto", { index = i })
end
rex.bind("ctrl+alt+9", "client.tab.goto", { index = -1 })

-- Panes
rex.bind("alt+shift+d", "pane.split.auto")
rex.bind("alt+shift+-", "pane.split.down")
rex.bind("alt+shift+=", "pane.split.right")
rex.bind("ctrl+shift+w", "pane.close")
for _, direction in ipairs({ "left", "right", "up", "down" }) do
  rex.bind("alt+" .. direction, "pane.focus", { direction = direction })
  rex.bind("alt+shift+" .. direction, "pane.resize", { direction = direction })
end
rex.bind("ctrl+alt+left", "pane.focus_previous")

-- Scrollback
rex.bind("ctrl+shift+up", "client.scroll.lines", { count = -1 })
rex.bind("ctrl+shift+down", "client.scroll.lines", { count = 1 })
rex.bind("ctrl+shift+pageup", "client.scroll.page_up")
rex.bind("ctrl+shift+pagedown", "client.scroll.page_down")
rex.bind("ctrl+shift+home", "client.scroll.top")
rex.bind("ctrl+shift+end", "client.scroll.bottom")

-- Font size
rex.bind("ctrl+=", "client.font.increase")
rex.bind("ctrl+-", "client.font.decrease")
rex.bind("ctrl+0", "client.font.reset")

-- App
rex.bind("ctrl+shift+p", "client.palette.toggle")
rex.bind("ctrl+,", "client.settings")
rex.bind("ctrl+shift+,", "client.config.edit")
rex.bind("alt+enter", "client.window.fullscreen.toggle")
rex.bind("f11", "client.window.fullscreen.toggle")
