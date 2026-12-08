local prefix = "ctrl+s"

local function bind_prefixed(key, action, args)
  rex.bind(prefix .. ">" .. key, action, args)
end

bind_prefixed(prefix, "pane.send_key", { key = prefix })

bind_prefixed("t", "client.tab.new")

bind_prefixed("v", "pane.split.right")
bind_prefixed("-", "pane.split.down")
bind_prefixed("b", "pane.split.down")
bind_prefixed("z", "pane.zoom")

bind_prefixed("tab", "pane.focus_next")
bind_prefixed("shift+tab", "pane.focus_previous")
rex.bind("ctrl+h", "pane.focus.left")
rex.bind("ctrl+j", "pane.focus.down")
rex.bind("ctrl+k", "pane.focus.up")
rex.bind("ctrl+l", "pane.focus.right")
rex.bind("ctrl+shift+h", "client.tab.previous")
rex.bind("ctrl+shift+l", "client.tab.next")

local function window_block_count(view, block_id)
  for _, window in ipairs(view.windows or {}) do
    local count, contains_block = 0, false
    for _, layer in ipairs(window.layers or {}) do
      for _, block in ipairs(layer.blocks or {}) do
        count = count + 1
        if block.block_id == block_id then contains_block = true end
      end
    end
    if contains_block then return count end
  end
end

rex.action{
  name = "close_pane_or_tab",
  title = "Close Pane or Tab",
  category = "Pane",
  keywords = "close pane tab last kill",
  run = function(ctx)
    local view, err = rex.session.view{}
    if view == nil then error(err, 0) end
    if window_block_count(view, ctx.block_id) == 1 then
      rex.client.queue("client.tab.close")
    else
      rex.client.queue("pane.close")
    end
  end,
}

bind_prefixed("x", "close_pane_or_tab")

local home = os.getenv("HOME")
local projects_root = home .. "/workspace"

local function basename(path)
  return path:match("([^/]+)/*$")
end

local function abbreviate_home(path)
  if path:sub(1, #home + 1) == home .. "/" then
    return "~" .. path:sub(#home + 1)
  end
  return path
end

local function normalize_dir(path)
  path = path:match("^%s*(.-)%s*$")
  if path:sub(1, 1) == "~" then
    path = home .. path:sub(2)
  end
  return (path:gsub("/+$", ""))
end

local function list_projects()
  local r, err = rex.exec({
    "find", projects_root, "-mindepth", "1", "-maxdepth", "1",
    "-type", "d", "-not", "-name", ".*",
  })
  if r == nil then error(err, 0) end
  if not r.ok then error(r.stderr, 0) end
  local dirs = {}
  for line in r.stdout:gmatch("[^\n]+") do
    table.insert(dirs, line)
  end
  table.sort(dirs, function(a, b) return a:lower() < b:lower() end)
  return dirs
end

local function sessions_by_label()
  local result, err = rex.call("session.list")
  if result == nil then error(err, 0) end
  local by_label = {}
  for _, s in ipairs(result.sessions or {}) do
    by_label[s.label] = by_label[s.label] or s.session_id
  end
  return by_label
end

local function pick_project(sessions)
  local items = {}
  for _, dir in ipairs(list_projects()) do
    local name = basename(dir)
    table.insert(items, {
      id = dir,
      title = name,
      subtitle = abbreviate_home(dir),
      icon = "folder",
      detail = sessions[name] and "open" or nil,
    })
  end
  local choice, why = rex.ui.pick{
    title = "Open project",
    placeholder = "Filter projects, or type a path",
    items = items,
    allow_other = true,
  }
  if choice == nil then
    if why == "cancelled" then return nil end
    error("open_project: " .. why, 0)
  end
  if type(choice) == "table" then return choice.text end
  return choice
end

rex.action{
  name = "open_project",
  title = "Open Project…",
  category = "Session",
  keywords = "project folder directory workspace session switch",
  args = { dir = "string?" },
  run = function(ctx, args)
    local sessions = sessions_by_label()
    local dir = args.dir or pick_project(sessions)
    if dir == nil then return end
    dir = normalize_dir(dir)

    local check = rex.exec({ "test", "-d", dir })
    if check == nil or not check.ok then
      error("open_project: not a directory: " .. dir, 0)
    end

    local name = basename(dir)
    local session_id = sessions[name]
    if session_id == nil then
      local created, err = rex.call("session.create", {
        label = name,
        initial_windows = {
          {
            layout = rex.layout.block{
              flavor = "com.superlogical.terminal.shell",
              options = { cwd = dir },
            },
          },
        },
      })
      if created == nil then error(err, 0) end
      session_id = created.session_id
    end

    rex.client.queue("session.select", { session_id = session_id })
    return { session_id = session_id, label = name, dir = dir }
  end,
}

bind_prefixed("p", "open_project")
