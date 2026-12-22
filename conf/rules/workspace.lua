local workspaces_per_monitor = 4
local monitor_rules = {}

local range_size = 4 * workspaces_per_monitor

local function default_offset(monitor)
    local offset = monitor.id * workspaces_per_monitor
    return offset + math.floor(offset / range_size) * range_size
end

local function is_session_id(id)
    return type(id) == "number" and id > 0 and (id - 1) % (2 * range_size) >= range_size
end

local function next_session_id(monitor, after)
    local id = math.max(default_offset(monitor) + workspaces_per_monitor, after) + 1
    if is_session_id(id) then
        return id
    end
    return id + range_size - (id - 1) % range_size
end

local function add_monitor(monitor)
    if monitor.is_mirror then
        return
    end

    local rules = monitor_rules[monitor.name]
    if rules then
        for _, rule in ipairs(rules) do
            rule:set_enabled(true)
        end
        return
    end

    rules = {}
    for i = 1, workspaces_per_monitor do
        rules[i] = hl.workspace_rule({
            workspace = tostring(default_offset(monitor) + i),
            monitor = monitor.name,
            persistent = true,
            default = i == 1,
        })
    end
    monitor_rules[monitor.name] = rules
end

local function add_connected_monitors()
    for _, monitor in ipairs(hl.get_monitors()) do
        add_monitor(monitor)
    end
end

hl.on("workspace.created", function(workspace)
    if workspace.name == "special:magic" and workspace.is_empty then
        hl.exec_cmd("kitty", { workspace = "special:magic silent" })
    end
end)

hl.on("monitor.added", add_monitor)
hl.on("monitor.removed", function(monitor)
    for _, rule in ipairs(monitor_rules[monitor.name] or {}) do
        rule:set_enabled(false)
    end
    monitor_rules[monitor.name] = nil
end)
hl.on("hyprland.start", add_connected_monitors)
hl.on("config.reloaded", add_connected_monitors)
add_connected_monitors()

return {
    minimum = workspaces_per_monitor,
    is_session_id = is_session_id,
    next_session_id = next_session_id,
    get_default_rule = function(monitor, id)
        local rules = monitor_rules[monitor.name]
        local index = id - default_offset(monitor)
        return rules and rules[index]
    end
}
