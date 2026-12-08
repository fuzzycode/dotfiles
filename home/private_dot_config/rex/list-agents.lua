local terminal_creator = "com.superlogical.terminal"

local function block_method(session_id, block_id, method)
  return rex.call("block.method", {
    session_id = session_id,
    block_id = block_id,
    method = method,
  })
end

local function find_running_process(process, owner)
  local candidates = { process.foreground }
  for _, ancestor in ipairs(process.ancestors or {}) do
    table.insert(candidates, ancestor)
  end
  for _, candidate in ipairs(candidates) do
    if candidate.pid == owner.pid and candidate.name == owner.name then
      return candidate
    end
  end
end

-- done and error records outlive the program that reported them, so a record
-- only counts while its owner process still runs in the terminal.
local function running_agent(session_id, block_id)
  local status = block_method(session_id, block_id, "program_status")
  local record = status and status.records and status.records[1]
  if record == nil or record.owner == nil then return nil end
  local process = block_method(session_id, block_id, "process")
  if process == nil or process.foreground == nil then return nil end
  local owner = find_running_process(process, record.owner)
  if owner == nil then return nil end
  return record, owner
end

local function agent_state(record)
  if record.state == "blocked" and record.kind then
    return "blocked: " .. record.kind
  end
  return record.state
end

-- Without attach_all, this connection can only call methods on its own session.
local attached, err = rex.call("session.attach_all", { event_scope = "session" })
if attached == nil then error(err, 0) end

local agents = {}
for _, session in ipairs(attached.sessions or {}) do
  local view = rex.call("session.view", { session_id = session.session_id })
  for tab, window in ipairs(view and view.windows or {}) do
    for _, layer in ipairs(window.layers or {}) do
      for _, block in ipairs(layer.blocks or {}) do
        if block.creator_name == terminal_creator then
          local record, owner = running_agent(session.session_id, block.block_id)
          if record then
            table.insert(agents, {
              session_id = session.session_id,
              session_label = session.label,
              window_id = window.window_id,
              block_id = block.block_id,
              tab = tab,
              app = record.effective_app or owner.argv0 or owner.name,
              state = agent_state(record),
              msg = record.msg,
              cwd = owner.cwd,
            })
          end
        end
      end
    end
  end
end

return { agents = agents }
