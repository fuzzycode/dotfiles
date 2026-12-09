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
rex.bind("cmd+o", "client.quick_terminal.toggle")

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

local rex_cli = home .. "/.local/bin/rex"
local list_agents_script = home .. "/.config/rex/list-agents.lua"

local function run_rex(argv)
  local command = { rex_cli }
  for _, arg in ipairs(argv) do table.insert(command, arg) end
  local r, err = rex.exec(command, { timeout = 10 })
  if r == nil then error("select_agent: " .. err, 0) end
  if not r.ok then error("select_agent: " .. r.stderr, 0) end
  return r.stdout
end

-- Config actions can only reach their own session, so a separate rex do
-- script, which can attach to every session, collects the agents.
local function list_agents()
  local result = rex.json.decode(run_rex({ "do", list_agents_script, "--json" }))
  return result.agents or {}
end

local function pick_agent(agents)
  local items = {}
  for _, agent in ipairs(agents) do
    local subtitle = agent.app .. " · tab " .. agent.tab
    if agent.cwd then subtitle = subtitle .. " · " .. abbreviate_home(agent.cwd) end
    if agent.msg and agent.msg ~= "" then subtitle = subtitle .. " · " .. agent.msg end
    table.insert(items, {
      id = agent.block_id,
      title = agent.session_label,
      subtitle = subtitle,
      icon = "terminal",
      detail = agent.state,
    })
  end
  local choice, why = rex.ui.pick{
    title = "Select agent",
    placeholder = "Filter agents",
    items = items,
  }
  if choice == nil then
    if why == "cancelled" then return nil end
    error("select_agent: " .. why, 0)
  end
  return choice
end

rex.action{
  name = "select_agent",
  title = "Select Agent…",
  category = "Session",
  keywords = "agent pi claude codex ai session switch status",
  args = { block_id = "string?" },
  run = function(ctx, args)
    local agents = list_agents()
    if #agents == 0 then error("select_agent: no running agents", 0) end

    local block_id = args.block_id or pick_agent(agents)
    if block_id == nil then return end

    local target
    for _, agent in ipairs(agents) do
      if agent.block_id == block_id then target = agent end
    end
    if target == nil then
      error("select_agent: not a running agent: " .. block_id, 0)
    end

    run_rex({ "focus", "-s", target.session_id, target.block_id })

    rex.client.queue("session.select", {
      session_id = target.session_id,
      window_id = target.window_id,
    })
    return {
      session_id = target.session_id,
      block_id = target.block_id,
      app = target.app,
      state = target.state,
    }
  end,
}

bind_prefixed("a", "select_agent")
