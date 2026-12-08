local prefix = "ctrl+s"

local function bind_prefixed(key, action, args)
  rex.bind(prefix .. ">" .. key, action, args)
end

bind_prefixed(prefix, "pane.send_key", { key = prefix })

bind_prefixed("t", "client.tab.new")

bind_prefixed("v", "pane.split.right")
bind_prefixed("-", "pane.split.down")
bind_prefixed("b", "pane.split.down")
bind_prefixed("x", "pane.close")
bind_prefixed("z", "pane.zoom")

bind_prefixed("tab", "pane.focus_next")
bind_prefixed("shift+tab", "pane.focus_previous")
rex.bind("ctrl+h", "pane.focus.left")
rex.bind("ctrl+j", "pane.focus.down")
rex.bind("ctrl+k", "pane.focus.up")
rex.bind("ctrl+l", "pane.focus.right")
