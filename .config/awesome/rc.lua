-- awesome_mode: api-level=4:screen=on
-- If LuaRocks is installed, make sure that packages installed through it are
-- found (e.g. lgi). If LuaRocks is not installed, do nothing.
pcall(require, "luarocks.loader")

local awful = require("awful")
local gears = require("gears")
local gfs   = require("gears.filesystem")
local beautiful = require("beautiful")
local naughty = require("naughty")
require("awful.hotkeys_popup.keys")



awful.spawn.with_shell(
    os.getenv("HOME") .. "/.config/awesome/autostart.sh"
)



-- {{{ Error handling
naughty.connect_signal("request::display_error", function(message, startup)
    naughty.notification({
        urgency = "critical",
        title = "Oops, an error happened" .. (startup and " during startup!" or "!"),
        message = message,
    })
end)
-- }}}

-- {{{ Theme
local awesome_theme = gears.filesystem.get_themes_dir() .. "mytheme/theme.lua"
if not gfs.file_readable(awesome_theme) then
    awesome_theme = "/usr/share/awesome/themes/default/theme.lua"
end
beautiful.init(awesome_theme)
-- }}}

-- {{{ Menubar
_G.menubar = require("menubar")
if menubar then
    menubar.utils.terminal = "kitty"
end
-- }}}

-- {{{ Tag layout
tag.connect_signal("request::default_layouts", function()
    awful.layout.append_default_layouts({
        awful.layout.suit.tile,
        awful.layout.suit.spiral.dwindle,
        awful.layout.suit.tile.bottom,
        awful.layout.suit.magnifier,
        awful.layout.suit.floating,
    })
end)
-- }}}

-- {{{ Load modules (dependency order)
local menu     = require("widgets.menu")
require("widgets.wibar")(menu.my_launcher)
local titlebar = require("widgets.titlebar")
require("keys.global")
require("rules.client")
require("signals.wallpaper")
require("signals.notifications")
require("signals.client")
-- }}}

-- {{{ Final init
titlebar.hide_all()

for _, t in ipairs(root.tags()) do
    t.master_width_factor = 0.50
end

require("lib.autorun")
-- }}}

-- vim: set ft=lua fenc=utf-8 et sw=4 ts=8 sts=4:
-- vim: set tw=80 fdm=marker:
