-- ============================================================================
-- FADING HOURS
-- Inspired by "Lost Papers", an animation by Kirokaze. Base colors extracted
-- using ColorKit (https://colorkit.co/color-palette-from-image/) and adjusted
-- for a readable, sunset-inspired desktop theme. Matches Xresources/terminals.
-- Original widgets, icons, layouts, fonts and wallpaper setup are preserved.
-- ============================================================================

local naughty = require("naughty")
local theme_assets = require("beautiful.theme_assets")
local xresources = require("beautiful.xresources")
local dpi = xresources.apply_dpi

local gfs = require("gears.filesystem")
local themes_path = gfs.get_themes_dir()
local global_themes_path = "/usr/share/awesome/themes/"

local theme = {}

local lgi = require("lgi")
local Gtk = lgi.require("Gtk", "3.0")

local function get_icon_path(icon_name)
    local icon_theme = Gtk.IconTheme.get_default()
    local info = icon_theme:lookup_icon(icon_name, 48, 0)
    if info then
        return info:get_filename()
    end
    return nil
end

-- ============================================================================
-- FADING HOURS PALETTE
-- Green is slightly brighter to keep ANSI green readable against #000204.
-- The focused tag/window border stays sunset orange, not green.
-- ============================================================================
local palette = {
    background    = "#000204", -- darker, almost-black evening shadows (was #000409)
    foreground    = "#D8CBB4", -- warm parchment
    cursor        = "#FF963F", -- brighter orange edge (was #FF9D4F)
    focus         = "#F08B43", -- focused tag/menu/button accent; sunset orange

    black         = "#101F2A", -- darker window / panel surfaces (was #152734)
    red           = "#B9634F", -- muted terracotta
    green         = "#8BC594", -- readable, muted evening foliage
    yellow        = "#F09A55", -- warmer sunset orange (was #E0A067)
    blue          = "#588B9B", -- blue-grey buildings
    magenta       = "#AC8281", -- dusty rose haze
    cyan          = "#6B9F9E", -- muted blue-green
    white         = "#C4B8A2", -- weathered paper

    bright_black  = "#506F74", -- dusk shadow
    bright_red    = "#DE795F", -- warm coral
    bright_green  = "#B3DBA9", -- foliage catching the last sunlight
    bright_yellow = "#FFB76B", -- more orange sunset glow (was #FFC07C)
    bright_blue   = "#80B4BF", -- pale sky
    bright_magenta= "#C39A95", -- rose highlight
    bright_cyan   = "#93C2BC", -- misty turquoise
    bright_white  = "#F1E6D1", -- cream paper
}

-- Fonts (unchanged)
-- theme.font = "Fira Sans 10"
theme.font = "Fira Sans 12"
theme.menu_font = "Fira Sans 12"

-- Original AwesomeWM colors (commented out for reference):
-- theme.bg_normal   = "#222222"
-- theme.bg_focus    = "#636ddc"
-- theme.bg_urgent   = "#ff0000"
-- theme.bg_minimize = "#444444"
-- theme.fg_normal   = "#aaaaaa"
-- theme.fg_focus    = "#ffffff"
-- theme.fg_urgent   = "#ffffff"
-- theme.fg_minimize = "#ffffff"
-- theme.border_normal = "#000000"
-- theme.border_focus  = "#636ddc"
-- theme.border_marked = "#91231c"

-- Global UI colors: near-black panels with orange sunset focus
-- The sunset-orange focus is used sparingly, not as a large panel background.
theme.bg_normal = palette.background
theme.bg_focus = palette.focus
theme.bg_urgent = palette.red
theme.bg_minimize = palette.black
theme.bg_systray = theme.bg_normal

theme.fg_normal = palette.foreground
theme.fg_focus = palette.background -- dark text on amber is more legible
theme.fg_urgent = palette.bright_white
theme.fg_minimize = palette.bright_black

theme.useless_gap = dpi(4)
theme.border_width = dpi(2)
theme.border_normal = palette.black
theme.border_focus = palette.cursor
theme.border_marked = palette.bright_red

-- Taglist: active tag gets a stronger, sunset-orange highlight.
theme.taglist_bg_normal = palette.background
theme.taglist_fg_normal = palette.white
theme.taglist_bg_focus = palette.focus
theme.taglist_fg_focus = palette.background
theme.taglist_bg_occupied = palette.black
theme.taglist_fg_occupied = palette.foreground
theme.taglist_bg_empty = palette.background
theme.taglist_fg_empty = palette.bright_black
theme.taglist_bg_urgent = palette.red
theme.taglist_fg_urgent = palette.bright_white

-- Tasklist: focused windows use blue-black shadow + orange text, not an orange slab.
theme.tasklist_bg_normal = palette.background
theme.tasklist_fg_normal = palette.foreground
theme.tasklist_bg_focus = palette.black
theme.tasklist_fg_focus = palette.focus
theme.tasklist_bg_urgent = palette.red
theme.tasklist_fg_urgent = palette.bright_white
theme.tasklist_bg_minimize = palette.background
theme.tasklist_fg_minimize = palette.bright_black

-- Titlebars / menus / tooltips / notifications
theme.titlebar_bg_normal = palette.background
theme.titlebar_fg_normal = palette.white
theme.titlebar_bg_focus = palette.black
theme.titlebar_fg_focus = palette.focus

theme.menu_bg_normal = palette.black
theme.menu_fg_normal = palette.foreground
theme.menu_bg_focus = palette.focus
theme.menu_fg_focus = palette.background
theme.menu_border_color = palette.bright_black
theme.menu_border_width = dpi(1)

theme.tooltip_bg_color = palette.black
theme.tooltip_fg_color = palette.foreground
theme.tooltip_border_color = palette.bright_black
theme.tooltip_border_width = dpi(1)

theme.notification_bg = palette.black
theme.notification_fg = palette.foreground
theme.notification_border_color = palette.bright_black
theme.notification_border_width = dpi(1)

theme.prompt_bg = palette.black
theme.prompt_fg = palette.foreground
theme.prompt_bg_cursor = palette.cursor
theme.prompt_fg_cursor = palette.background

theme.hotkeys_bg = palette.black
theme.hotkeys_fg = palette.foreground
theme.hotkeys_border_color = palette.bright_black
theme.hotkeys_label_fg = palette.focus
theme.hotkeys_modifiers_fg = palette.bright_cyan

-- Generate taglist squares:
local taglist_square_size = dpi(4)
theme.taglist_squares_sel = theme_assets.taglist_squares_sel(taglist_square_size, theme.fg_normal)
theme.taglist_squares_unsel = theme_assets.taglist_squares_unsel(taglist_square_size, theme.fg_normal)

-- Menu layout and icon (unchanged)
theme.menu_submenu_icon = get_icon_path("pan-end-symbolic")
theme.menu_height = dpi(20)
theme.menu_width = dpi(100)

-- Titlebar icons (unchanged)
theme.titlebar_close_button_normal = get_icon_path("window-close-symbolic")
theme.titlebar_close_button_focus = get_icon_path("window-close")

theme.titlebar_minimize_button_normal = get_icon_path("window-minimize-symbolic")
theme.titlebar_minimize_button_focus = get_icon_path("window-minimize")

theme.titlebar_ontop_button_normal_inactive = get_icon_path("go-top-symbolic")
theme.titlebar_ontop_button_focus_inactive = get_icon_path("go-top")
theme.titlebar_ontop_button_normal_active = get_icon_path("view-paged-symbolic")
theme.titlebar_ontop_button_focus_active = get_icon_path("view-paged")

theme.titlebar_sticky_button_normal_inactive = global_themes_path .. "default/titlebar/sticky_normal_inactive.png"
theme.titlebar_sticky_button_focus_inactive = global_themes_path .. "default/titlebar/sticky_focus_inactive.png"
theme.titlebar_sticky_button_normal_active = global_themes_path .. "default/titlebar/sticky_normal_active.png"
theme.titlebar_sticky_button_focus_active = global_themes_path .. "default/titlebar/sticky_focus_active.png"

theme.titlebar_floating_button_normal_inactive = get_icon_path("view-grid-symbolic")
theme.titlebar_floating_button_focus_inactive = get_icon_path("view-grid")
theme.titlebar_floating_button_normal_active = get_icon_path("airplane-mode-symbolic")
theme.titlebar_floating_button_focus_active = get_icon_path("airplane-mode-symbolic")

theme.titlebar_maximized_button_normal_inactive = get_icon_path("view-fullscreen-symbolic")
theme.titlebar_maximized_button_focus_inactive = get_icon_path("view-fullscreen")
theme.titlebar_maximized_button_normal_active = get_icon_path("view-restore-symbolic")
theme.titlebar_maximized_button_focus_active = get_icon_path("view-restore")

-- Wallpaper setup (unchanged). This does not replace your separately configured GIF wallpaper.
local background_path = "/usr/share/backgrounds/archlinux/landscape.jpg"

if not gfs.file_readable(background_path) then
    background_path = global_themes_path .. "default/background.png"
end
theme.wallpaper = background_path

-- Layout icons (unchanged)
theme.layout_fairh = global_themes_path .. "default/layouts/fairhw.png"
theme.layout_fairv = global_themes_path .. "default/layouts/fairvw.png"
theme.layout_floating = global_themes_path .. "default/layouts/floatingw.png"
theme.layout_magnifier = global_themes_path .. "default/layouts/magnifierw.png"
theme.layout_max = global_themes_path .. "default/layouts/maxw.png"
theme.layout_fullscreen = global_themes_path .. "default/layouts/fullscreenw.png"
theme.layout_tilebottom = global_themes_path .. "default/layouts/tilebottomw.png"
theme.layout_tileleft = global_themes_path .. "default/layouts/tileleftw.png"
theme.layout_tile = global_themes_path .. "default/layouts/tilew.png"
theme.layout_tiletop = global_themes_path .. "default/layouts/tiletopw.png"
theme.layout_spiral = global_themes_path .. "default/layouts/spiralw.png"
theme.layout_dwindle = global_themes_path .. "default/layouts/dwindlew.png"
theme.layout_cornernw = global_themes_path .. "default/layouts/cornernww.png"
theme.layout_cornerne = global_themes_path .. "default/layouts/cornernew.png"
theme.layout_cornersw = global_themes_path .. "default/layouts/cornersww.png"
theme.layout_cornerse = global_themes_path .. "default/layouts/cornersew.png"

-- Custom Arch icons (paths unchanged; their SVG fill colors are defined in the SVG files)
theme.awesome_icon = themes_path .. "mytheme/archlinux-wm-awesome.svg"
theme.awesome_icon_highlight = themes_path .. "mytheme/archlinux-wm-awesome-highlight.svg"

-- local awesome_icon_data_as_str = io.open(theme.awesome_icon, "r"):read("*all")
-- -- replace 5bb0ff for 80caff
-- awesome_icon_data_as_str = awesome_icon_data_as_str:gsub("5bb0ff", "80caff")
-- -- replace 1a4e89 for 4fa1ff
-- awesome_icon_data_as_str = awesome_icon_data_as_str:gsub("1a4e89", "4fa1ff")

-- theme.awesome_icon_highlighted = awesome_icon_data_as_str

-- Define the icon theme for application icons (unchanged)
theme.icon_theme = nil

-- Critical notifications: terracotta instead of pure red
naughty.config.presets.critical = {
    bg = palette.red,
    fg = palette.bright_white,
}

return theme

-- vim: set ft=lua fenc=utf-8 et sw=4 ts=8 sts=4:
-- vim: set tw=80 fdm=marker:
