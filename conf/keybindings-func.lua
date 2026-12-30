-- ============================================================================
-- Variables
-- ============================================================================
local workspaceRules = require("conf.rules.workspace")

local M = {}

function M.toggleGameMode()
    local window = hl.get_active_window()
    hl.exec_cmd('python3 "$HOME/.config/hypr/scripts/game-mode.py" ' .. (window and window.stable_id or "none"))
end

local sessionWorkspaceRules = {}
local initialWindowGeometry = {}

-- ============================================================================
-- Workspace helpers
-- ============================================================================
local function keepSessionWorkspace(id, monitor)
    sessionWorkspaceRules[id] = hl.workspace_rule({
        workspace = tostring(id),
        monitor = monitor.name,
        persistent = true
    })
end

-- ============================================================================
-- Floating window placement
-- ============================================================================
local function rememberWindowGeometry()
    local window = hl.get_active_window()
    if window and window.floating and window.monitor and (window.fullscreen or 0) == 0 and
        not initialWindowGeometry[window.stable_id] then
        initialWindowGeometry[window.stable_id] = {
            x = window.at.x - window.monitor.x,
            y = window.at.y - window.monitor.y,
            width = window.size.x,
            height = window.size.y,
            monitor = window.monitor.name
        }
    end
    return window
end

hl.on("window.close", function(window)
    initialWindowGeometry[window.stable_id] = nil
end)

local function usableArea(monitor)
    local r, mode = monitor.reserved, monitor.mode
    return r.left, r.top, mode.width - r.left - r.right, mode.height - r.top - r.bottom
end

local function applyGeometry(window, x, y, width, height)
    local monitor = window.monitor
    local left, top = monitor.x + x, monitor.y + y
    if width ~= window.size.x or height ~= window.size.y then
        hl.dispatch(hl.dsp.window.resize({
            window = window,
            x = width,
            y = height,
            relative = false
        }))
    end
    hl.dispatch(hl.dsp.window.move({
        window = window,
        x = left,
        y = top,
        relative = false
    }))
end

-- Use keypad positions. A zero axis spans the whole available dimension.
local function tileAxis(origin, length, side, border)
    local split = math.floor(length / 2)
    local start = side > 0 and split or 0
    local finish = side < 0 and split or length
    return origin + start + border, finish - start - 2 * border
end

function M.placeFloatingWindow(key)
    return function()
        local window = rememberWindowGeometry()
        if not window or not window.floating or not window.monitor or (window.fullscreen or 0) ~= 0 then
            return
        end
        local x, y, width, height = usableArea(window.monitor)
        if key == 5 or key == 0 then
            local w = key == 5 and window.size.x or math.floor(width * 0.7)
            local h = key == 5 and window.size.y or math.floor(height * 0.7)
            applyGeometry(window, x + math.floor((width - w) / 2), y + math.floor((height - h) / 2), w, h)
            return
        end
        local border = hl.get_config("general:border_size")
        x, width = tileAxis(x, width, (key - 1) % 3 - 1, border)
        y, height = tileAxis(y, height, 1 - math.floor((key - 1) / 3), border)
        if width > 0 and height > 0 then
            applyGeometry(window, x, y, width, height)
        end
    end
end

local function restoreFloatingWindow(window)
    local saved = initialWindowGeometry[window.stable_id]
    if not saved or not window.monitor or (window.fullscreen or 0) ~= 0 then
        return
    end
    local x, y, w, h = saved.x, saved.y, saved.width, saved.height
    if saved.monitor ~= window.monitor.name then
        local left, top, width, height = usableArea(window.monitor)
        w, h = math.min(w, width), math.min(h, height)
        x = math.max(left, math.min(x, left + width - w))
        y = math.max(top, math.min(y, top + height - h))
    end
    applyGeometry(window, x, y, w, h)
    initialWindowGeometry[window.stable_id] = nil
end

-- ============================================================================
-- Layout and window state
-- ============================================================================
function M.cycleLayout()
    local layouts = {"dwindle", "master", "scrolling"}
    local current = hl.get_config("general:layout")
    local nextLayout = layouts[1]
    for i, layout in ipairs(layouts) do
        if layout == current then
            nextLayout = layouts[i % #layouts + 1]
            break
        end
    end
    hl.config({
        general = {
            layout = nextLayout
        }
    })
end

function M.toggleWindowOnMagicWorkspace()
    local window = hl.get_active_window()
    if not window or not window.workspace or not window.monitor then
        return
    end

    local target = "special:magic"
    if window.workspace.name == target then
        local workspace = window.monitor.active_workspace
        if not workspace then
            return
        end
        target = workspace.name
    end

    hl.dispatch(hl.dsp.window.move({
        window = window,
        workspace = target,
        follow = true
    }))
end

function M.toggleMinimizedWindow()
    if hl.get_workspace("special:minimized") then
        hl.dispatch(hl.dsp.window.move({
            workspace = hl.get_active_workspace(),
            window = "tag:minimized"
        }))
        hl.dispatch(hl.dsp.window.clear_tags({
            window = "tag:minimized"
        }))
    else
        hl.dispatch(hl.dsp.window.tag({
            tag = "minimized",
            window = hl.get_active_window()
        }))
        hl.dispatch(hl.dsp.window.move({
            workspace = "special:minimized",
            follow = false
        }))
    end
end

-- ============================================================================
-- Workspaces
-- ============================================================================
function M.addSessionWorkspace()
    local monitor = hl.get_active_monitor()
    if not monitor then
        return
    end

    local last = 0
    for id in pairs(sessionWorkspaceRules) do
        last = math.max(last, id)
    end
    for _, workspace in ipairs(hl.get_workspaces()) do
        if workspaceRules.is_session_id(workspace.id) then
            last = math.max(last, workspace.id)
        end
    end
    local nextWorkspace = workspaceRules.next_session_id(monitor, last)
    keepSessionWorkspace(nextWorkspace, monitor)
    hl.dispatch(hl.dsp.focus({
        workspace = tostring(nextWorkspace),
        on_current_monitor = true
    }))
end

local function getWorkspaceNeighbors(current)
    local currentId = current.id
    local monitor = current.monitor
    local remaining = 0
    local previous, nextWorkspace
    for _, workspace in ipairs(hl.get_workspaces()) do
        local id = workspace.id
        if type(id) == "number" and id > 0 and id ~= currentId and workspace.monitor and workspace.monitor.id ==
            monitor.id then
            remaining = remaining + 1
            if id < currentId then
                if not previous or id > previous.id then
                    previous = workspace
                end
            elseif not nextWorkspace or id < nextWorkspace.id then
                nextWorkspace = workspace
            end
        end
    end
    return previous, nextWorkspace, remaining
end

local function workspaceIdByIndex(monitor, index)
    if not monitor then
        return
    end
    local ids = {}
    for _, workspace in ipairs(hl.get_workspaces()) do
        local id = workspace.id
        if type(id) == "number" and id > 0 and workspace.monitor and workspace.monitor.id == monitor.id then
            ids[#ids + 1] = id
        end
    end
    table.sort(ids)
    return ids[index]
end

function M.focusWorkspaceByIndex(index)
    return function()
        local id = workspaceIdByIndex(hl.get_active_monitor(), index)
        if id then
            hl.dispatch(hl.dsp.focus({
                workspace = tostring(id)
            }))
        end
    end
end

local function moveWindowToWorkspace(window, id, follow)
    if not id or window.workspace.id == id then
        return
    end
    hl.dispatch(hl.dsp.window.move({
        window = window,
        workspace = tostring(id),
        follow = follow
    }))
end

function M.moveWindowToWorkspaceByIndex(index)
    return function()
        local window = hl.get_active_window()
        local current = window and window.workspace
        if current and type(current.id) == "number" and current.id > 0 then
            moveWindowToWorkspace(window, workspaceIdByIndex(current.monitor, index), true)
        end
    end
end

local function getAdjacentWorkspace(current, direction)
    if not current or not current.monitor or type(current.id) ~= "number" or current.id <= 0 then
        return
    end

    local previous, nextWorkspace = getWorkspaceNeighbors(current)
    if direction == "previous" then
        return previous
    end
    return nextWorkspace
end

function M.moveWindowToAdjacentWorkspace(direction, follow)
    return function()
        local window = hl.get_active_window()
        local target = window and getAdjacentWorkspace(window.workspace, direction)
        if target then
            moveWindowToWorkspace(window, target.id, follow ~= false)
        end
    end
end

local function focusAdjacentWorkspace(direction)
    local target = getAdjacentWorkspace(hl.get_active_workspace(), direction)
    if target then
        hl.dispatch(hl.dsp.focus({
            workspace = tostring(target.id)
        }))
    end
end

function M.focusPreviousWorkspace()
    focusAdjacentWorkspace("previous")
end

function M.focusNextWorkspace()
    focusAdjacentWorkspace("next")
end

function M.removeCurrentWorkspace()
    local current = hl.get_active_workspace()
    if hl.get_active_special_workspace() or not current or type(current.id) ~= "number" or current.id <= 0 or
        not current.monitor then
        return
    end

    local currentId = current.id
    local monitor = current.monitor
    local previous, nextWorkspace, remaining = getWorkspaceNeighbors(current)
    if remaining < workspaceRules.minimum then
        return
    end

    local destination = tostring((previous or nextWorkspace).id)
    local selector = tostring(currentId)
    for _, window in ipairs(hl.get_workspace_windows(selector)) do
        hl.dispatch(hl.dsp.window.move({
            window = window,
            workspace = destination,
            follow = false
        }))
    end
    if #hl.get_workspace_windows(selector) > 0 then
        return
    end

    hl.dispatch(hl.dsp.focus({
        workspace = destination
    }))
    local active = monitor.active_workspace
    if not active or active.id == currentId then
        return
    end

    local rule = sessionWorkspaceRules[currentId] or workspaceRules.get_default_rule(monitor, currentId)
    if rule then
        rule:set_enabled(false)
    end
    sessionWorkspaceRules[currentId] = nil
end

-- ============================================================================
-- Plugin overviews
-- ============================================================================
local function runOverview(pluginName, methodName, mode)
    local ok, message = pcall(function()
        local plugin = hl.plugin and hl.plugin[pluginName]
        if not plugin then
            return pluginName .. " is not loaded. Check hyprpm list."
        end
        local method = plugin[methodName]
        if type(method) ~= "function" then
            return pluginName .. "." .. methodName .. " is unavailable. Check the plugin version."
        end
        method(mode)
    end)

    if not ok then
        message = pluginName .. "." .. methodName .. " failed. Check the Hyprland log."
    end
    if message then
        hl.exec_cmd("noctalia msg notification-show 'Hyprland' '" .. message .. "'")
    end
end

function M.toggleWorkspaceOverview()
    runOverview("hyprexpo", "expo", "toggle")
end

function M.toggleCurrentWorkspaceWindowsOverview()
    runOverview("hymission", "toggle", "onlycurrentworkspace")
end

function M.toggleAllWorkspacesWindowsOverview()
    runOverview("hymission", "toggle", "forceall")
end

-- ============================================================================
-- Window actions and resizing
-- ============================================================================
function M.toggleWindowMaximized()
    local window = hl.get_active_window()
    if not window or window.class:lower():match("^waydroid") then
        return
    end
    hl.dispatch(hl.dsp.window.fullscreen({
        window = window,
        mode = "maximized",
        action = "toggle"
    }))
end

function M.toggleWindowFullscreen()
    local window = hl.get_active_window()
    if not window or window.class:lower():match("^waydroid") then
        return
    end
    hl.dispatch(hl.dsp.window.fullscreen({
        window = window,
        mode = "fullscreen",
        action = "toggle"
    }))
end

function M.increaseLayoutRatio()
    local window = rememberWindowGeometry()
    if not window then
        return
    end
    if not window.floating then
        local layout = window.layout and window.layout.name
        if layout == "dwindle" then
            hl.dispatch(hl.dsp.layout("splitratio +0.05"))
            return
        elseif layout == "scrolling" then
            hl.dispatch(hl.dsp.layout("colresize +0.05"))
            return
        elseif layout == "master" then
            hl.dispatch(hl.dsp.layout("mfact +0.05"))
            return
        end
    end
    hl.dispatch(hl.dsp.window.resize({
        window = window,
        x = 20,
        y = 20,
        relative = true
    }))
end

function M.decreaseLayoutRatio()
    local window = rememberWindowGeometry()
    if not window then
        return
    end
    if not window.floating then
        local layout = window.layout and window.layout.name
        if layout == "dwindle" then
            hl.dispatch(hl.dsp.layout("splitratio -0.05"))
            return
        elseif layout == "scrolling" then
            hl.dispatch(hl.dsp.layout("colresize -0.05"))
            return
        elseif layout == "master" then
            hl.dispatch(hl.dsp.layout("mfact -0.05"))
            return
        end
    end
    hl.dispatch(hl.dsp.window.resize({
        window = window,
        x = -20,
        y = -20,
        relative = true
    }))
end

function M.resetLayoutRatio()
    local window = hl.get_active_window()
    if not window then
        return
    end
    if window.floating then
        restoreFloatingWindow(window)
        return
    end
    local layout = window.layout and window.layout.name
    if layout == "dwindle" then
        hl.dispatch(hl.dsp.layout("splitratio 1 exact"))
    elseif layout == "scrolling" then
        hl.dispatch(hl.dsp.layout("colresize " .. hl.get_config("scrolling:column_width")))
    elseif layout == "master" then
        hl.dispatch(hl.dsp.layout("mfact exact " .. hl.get_config("master:mfact")))
    end
end

-- ============================================================================
-- States
-- ============================================================================
for _, workspace in ipairs(hl.get_workspaces()) do
    local id = workspace.id
    local monitor = workspace.monitor
    if workspaceRules.is_session_id(id) and monitor then
        keepSessionWorkspace(id, monitor)
    end
end

return M
