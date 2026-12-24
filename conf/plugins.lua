require("conf.plugins.hyprexpo").hyprexpo()
require("conf.plugins.hymission").hymission()
require("conf.plugins.scrolloverview").scrolloverview()
require("conf.plugins.hyprcapture").hyprcapture()

-- Let a visible Steam game cursor cross a shared monitor edge.
if hl.version() == "0.57.2" then
    hl.plugin.load("/home/cc/.config/hypr/conf/plugins/game-pointer/game-pointer.so")
end
