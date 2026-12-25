require("conf.keybindings-submap")
-- ============================================================================
-- Variables
-- ============================================================================
local actions = require("conf.keybindings-func")
local mainMod = "SUPER"
-- local mainMod = "SUPER_L"

-- ============================================================================
-- General
-- ============================================================================
hl.bind(mainMod .. " + U", hl.dsp.exec_cmd("noctalia msg panel-toggle kenn/keybind-cheatsheet:cheatsheet"), {
    dont_inhibit = true,
    description = 'Toggle the keybinding cheatsheet'
})

hl.bind(mainMod .. " + O", hl.dsp.exec_cmd("noctalia msg panel-toggle launcher"), {
    dont_inhibit = true,
    description = 'Toggle the launcher'
})

hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("noctalia msg panel-toggle control-center notifications"), {
    dont_inhibit = true,
    description = 'Toggle the notifications'
})

hl.bind(mainMod .. " + SLASH", hl.dsp.exec_cmd("noctalia msg panel-open launcher /tr"), {
    dont_inhibit = true,
    description = "Open the translator"
})

hl.bind(mainMod .. " + DELETE", hl.dsp.exec_cmd("noctalia msg session lock"), {
    dont_inhibit = true,
    description = 'Lock the session'
})

hl.bind(mainMod .. " + SHIFT + M", actions.cycleLayout, {
    description = "Cycle layout: dwindle / master / scrolling"
})

hl.bind(mainMod .. " + CTRL + G", actions.toggleGameMode, {
    dont_inhibit = true,
    allow_input_capture = true,
    description = "Toggle game mode for the active window"
})

hl.bind("F1", hl.dsp.exec_cmd("flameshot gui"), {
    -- dont_inhibit = true,
    description = 'Take a screenshot'
})

-- Alternative action: hl.plugin.hyprcapture.open_editor("region")

hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("noctalia msg brightness-up eDP-2 5%"), {
    repeating = true,
    dont_inhibit = true,
    description = "Increase internal display brightness"
})

hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("noctalia msg brightness-down eDP-2 5%"), {
    repeating = true,
    dont_inhibit = true,
    description = "Decrease internal display brightness"
})

hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("noctalia msg volume-down 5%"), {
    repeating = true,
    dont_inhibit = true,
    description = "Decrease output volume"
})

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("noctalia msg volume-up 5%"), {
    repeating = true,
    dont_inhibit = true,
    description = "Increase output volume"
})

-- ============================================================================
-- Programs
-- ============================================================================
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd("kitty"), {
    description = 'Open the terminal, default: kitty'
})

hl.bind(mainMod .. " + Y", hl.dsp.exec_cmd('exec kitty -e yazi || xdg-open "$HOME"'), {
    description = "Open the default file manager"
})

hl.bind(mainMod .. " + SHIFT + Y", hl.dsp.exec_cmd('xdg-open "$HOME"'), {
    description = "Open the default file manager GUI"
})

hl.bind(mainMod .. " + E", hl.dsp.exec_cmd("exec kitty -e nvim || code"), {
    description = 'Open the editor, default: nvim'
})

hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("exec kitty -e btop || resource"), {
    description = 'Open the monitor, default: btop'
})

hl.bind(mainMod .. " + W", hl.dsp.exec_cmd("zen-browser"), {
    description = 'Open the browser, default: zen-browser'
})

hl.bind(mainMod .. " + I", hl.dsp.exec_cmd("chatgpt --ozone-platform=wayland"), {
    description = 'Open ChatGPT'
})

-- ============================================================================
-- Monitors
-- ============================================================================
hl.bind(mainMod .. "+ SHIFT + page_up", hl.dsp.focus({
    monitor = "-1"
}), {
    dont_inhibit = true,
    description = 'Go to the previous monitor'
})

hl.bind(mainMod .. "+ SHIFT + page_down", hl.dsp.focus({
    monitor = "+1"
}), {
    dont_inhibit = true,
    description = 'Go to the next monitor'
})

hl.bind(mainMod .. "+ page_up", hl.dsp.window.move({
    monitor = "-1",
    follow = true
}), {
    dont_inhibit = true,
    description = "Move the window to the previous monitor"
})

hl.bind(mainMod .. "+ page_down", hl.dsp.window.move({
    monitor = "+1",
    follow = true
}), {
    dont_inhibit = true,
    description = "Move the window to the next monitor"
})

-- ============================================================================
-- Workspaces
-- ============================================================================
for index = 1, 9 do
    hl.bind(mainMod .. " + " .. index, actions.focusWorkspaceByIndex(index), {
        dont_inhibit = true,
        description = "Go to workspace " .. index .. " on the current monitor"
    })
    hl.bind(mainMod .. " + SHIFT + " .. index, actions.moveWindowToWorkspaceByIndex(index), {
        dont_inhibit = true,
        description = "Move window to workspace " .. index .. " on the current monitor and follow"
    })
end

hl.bind(mainMod .. " + Tab", hl.dsp.focus({
    workspace = "previous_per_monitor"
}), {
    dont_inhibit = true,
    description = "Toggle between recent workspaces on the current monitor"
})

-- hl.bind(mainMod .. " + Tab", hl.dsp.exec_cmd("noctalia msg window-switcher hold"), {
--     description = "Noctalia window switcher"
-- })

hl.bind(mainMod .. " + up", actions.focusPreviousWorkspace, {
    dont_inhibit = true,
    description = 'Go to the previous workspace'
})

hl.bind(mainMod .. " + down", actions.focusNextWorkspace, {
    dont_inhibit = true,
    description = 'Go to the next workspace'
})

hl.bind("XF86Tools", actions.focusPreviousWorkspace, {
    dont_inhibit = true,
    description = "Go to the previous workspace (mouse)"
})

hl.bind("XF86Launch5", actions.focusNextWorkspace, {
    dont_inhibit = true,
    description = "Go to the next workspace (mouse)"
})

hl.bind(mainMod .. " + left", actions.moveWindowToAdjacentWorkspace("previous"), {
    dont_inhibit = true,
    description = "Move the window to the previous workspace"
})

hl.bind(mainMod .. " + right", actions.moveWindowToAdjacentWorkspace("next"), {
    dont_inhibit = true,
    description = "Move the window to the next workspace"
})

hl.bind(mainMod .. " + SHIFT + left", actions.moveWindowToAdjacentWorkspace("previous", false), {
    dont_inhibit = true,
    description = "Move window to the previous workspace without following"
})

hl.bind(mainMod .. " + SHIFT + right", actions.moveWindowToAdjacentWorkspace("next", false), {
    dont_inhibit = true,
    description = "Move window to the next workspace without following"
})

hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"), {
    dont_inhibit = true,
    description = "Toggle the magic workspace"
})

hl.bind(mainMod .. " + SHIFT + S", actions.toggleWindowOnMagicWorkspace, {
    dont_inhibit = true,
    description = "Toggle the window to the magic workspace"
})

hl.bind(mainMod .. " + M", actions.toggleMinimizedWindow, {
    description = "Toggle the window to minimized workspace"
})

hl.bind(mainMod .. " + D", actions.addSessionWorkspace, {
    -- dont_inhibit = true,
    description = "Add a workspace"
})

hl.bind(mainMod .. " + SHIFT + D", actions.removeCurrentWorkspace, {
    description = "Remove the current workspace"
})

hl.bind(mainMod .. " + G", actions.toggleWorkspaceOverview, {
    dont_inhibit = true,
    allow_input_capture = true,
    description = "Toggle workspace overview"
})

hl.bind("XF86Launch6", actions.toggleWorkspaceOverview, {
    dont_inhibit = true,
    allow_input_capture = true,
    description = "Toggle workspace overview (mouse)"
})

hl.bind(mainMod .. " + C", actions.toggleCurrentWorkspaceWindowsOverview, {
    dont_inhibit = true,
    description = "Toggle the current workspace's windows overview"
})

hl.bind(mainMod .. " + A", actions.toggleAllWorkspacesWindowsOverview, {
    dont_inhibit = true,
    description = "Toggle all workspaces' windows overview"
})

hl.bind("XF86Launch7", actions.toggleAllWorkspacesWindowsOverview, {
    dont_inhibit = true,
    description = "Toggle all workspaces' windows overview (mouse)"
})

-- Alternative action: hl.plugin.scrolloverview.overview("toggle all")

-- ============================================================================
-- Windows
-- ============================================================================
for k, v in pairs({
    K = "up",
    J = "down",
    L = "right",
    H = "left"
}) do
    hl.bind(mainMod .. " + SHIFT + " .. k, hl.dsp.focus({
        direction = v
    }), {
        dont_inhibit = true,
        description = "Go to the " .. v .. " window"
    })
    hl.bind(mainMod .. " + " .. k, hl.dsp.window.move({
        direction = v
    }), {
        dont_inhibit = true,
        description = "Move the window to the" .. v
    })
end

hl.bind("ALT + Tab", hl.dsp.window.cycle_next({
    next = true
}), {
    description = 'Cycle to the next window'
})

hl.bind("ALT + SHIFT + Tab", hl.dsp.window.cycle_next({
    next = false
}), {
    description = 'Cycle to the previous window'
})

hl.bind(mainMod .. " + Q", hl.dsp.window.close(), {
    -- dont_inhibit = true,
    description = "Close the window"
})

hl.bind(mainMod .. " + F", hl.dsp.window.float({
    action = "toggle"
}), {
    dont_inhibit = true,
    description = "Toggle the floating of the window"
})

hl.bind(mainMod .. " + P", hl.dsp.window.pin(), {
    dont_inhibit = true,
    description = "Toggle the pinning of the window"
})

hl.bind(mainMod .. " + V", hl.dsp.layout("togglesplit"), {
    dont_inhibit = true,
    description = "Toggle split"
})

hl.bind(mainMod .. " + Z", actions.toggleWindowMaximized, {
    dont_inhibit = true,
    description = "Toggle the window to maximized"
})

hl.bind(mainMod .. " + SHIFT + Z", actions.toggleWindowFullscreen, {
    dont_inhibit = true,
    description = "Toggle the window to fullscreen"
})

hl.bind(mainMod .. " + EQUAL", actions.increaseLayoutRatio, {
    repeating = true,
    dont_inhibit = true,
    description = "Increase layout ratio"
})

hl.bind(mainMod .. " + MINUS", actions.decreaseLayoutRatio, {
    repeating = true,
    dont_inhibit = true,
    description = "Decrease layout ratio"
})

hl.bind(mainMod .. " + 0", actions.resetLayoutRatio, {
    dont_inhibit = true,
    description = "Restore floating window position and size or reset layout ratio"
})

for key, placement in pairs({
    [7] = "in the top-left quarter",
    [8] = "in the top half",
    [9] = "in the top-right quarter",
    [4] = "in the left half",
    [5] = "in the center",
    [6] = "in the right half",
    [1] = "in the bottom-left quarter",
    [2] = "in the bottom half",
    [3] = "in the bottom-right quarter",
    [0] = "in the center at 70% size"
}) do
    hl.bind(mainMod .. " + ALT + " .. key, actions.placeFloatingWindow(key), {
        dont_inhibit = true,
        description = "Place floating window " .. placement
    })
end

-- ============================================================================
-- Mouse
-- ============================================================================
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), {
    mouse = true,
    description = "Drag the window with the mouse"
})

hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), {
    description = "Resize the window with the mouse"
})

hl.bind(mainMod .. " + ALT + mouse_up", actions.increaseLayoutRatio, {
    dont_inhibit = true,
    description = "Increase window size with the scroll wheel"
})

hl.bind(mainMod .. " + ALT + mouse_down", actions.decreaseLayoutRatio, {
    dont_inhibit = true,
    description = "Decrease window size with the scroll wheel"
})

-- hl.bind(mainMod .. " + mouse_up", actions.focusPreviousWorkspace, {
--     dont_inhibit = true,
--     description = 'Go to the previous workspace'
-- })

hl.bind(mainMod .. " + mouse_up", hl.dsp.workspace.toggle_special("magic"), {
    dont_inhibit = true,
    description = "Toggle the magic workspace"
})

-- hl.bind(mainMod .. " + mouse_down", actions.focusNextWorkspace, {
--     dont_inhibit = true,
--     description = 'Go to the next workspace'
-- })

hl.bind(mainMod .. " + mouse_down", hl.dsp.workspace.toggle_special("magic"), {
    dont_inhibit = true,
    description = "Toggle the magic workspace"
})


