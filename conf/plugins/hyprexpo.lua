local M = {}

function M.hyprexpo()
    local colors = require("conf.appearance.colors")

    -- hl.plugin.load("/home/cc/.config/hypr/conf/plugins/hyprexpo-0.57.2")

    if hl.plugin.hyprexpo ~= nil then
        hl.config({
            plugin = {
                hyprexpo = {
                    overview_mode = "auto",
                    cancel_key = "escape, q",
                    number_key_mode = "passthrough",
                    scrolling_thumbnail_budget = 4,
                    scrolling_input_debug = 0,
                    -- dynamic_grid = 1,
                    columns = 2,
                    rows = 0,
                    skip_empty = 0,
                    fill_gaps = 0,
                    gaps_in = 5,
                    gaps_out = 5,
                    tile_rounding = 15,
                    border_width = 1,
                    label_enable = 0,
                    selection_label_enable = 0,
                    label_bg_enable = 1,
                    label_position = "bottom-right",
                    label_bg_shape = "circle",
                    label_show = "hover+focus",
                    window_icon_enable = 1,
                    window_icon_position = "bottom-right",
                    window_icon_size = 48,
                    window_icon_bg_enable = 0,
                    window_icon_bg_rounding = 20,
                    window_icon_offset_x = 20,
                    window_icon_offset_y = 20,
                    drag_drop_proxy_border_width = 0,

                    -- Themes
                    bg_col = "rgb(" .. colors.base .. ")",
                    border_color = "rgb(" .. colors.surface1 .. ")",
                    border_color_current = "none",
                    border_color_focus = "rgb(" .. colors.mauve .. ")",
                    border_color_hover = "rgba(" .. colors.mauve .. "8c)",
                    label_bg_color = "rgba(" .. colors.crust .. "e6)",
                    label_color_default = "rgb(" .. colors.lavender .. ")",
                    label_color_hover = "rgb(" .. colors.lavender .. ")",
                    label_color_focus = "rgb(" .. colors.lavender .. ")",
                    label_color_current = "rgb(" .. colors.mauve .. ")",
                    drag_drop_proxy_color = "rgba(" .. colors.mauve .. "24)",
                    drag_drop_proxy_active_color = "rgba(" .. colors.mauve .. "3d)"
                }
            }
        })
    end
end
return M
