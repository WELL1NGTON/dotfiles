-- Menu configuration and launcher widget.

local awful = require("awful")
local wibox = require("wibox")
local beautiful = require("beautiful")

local H = require("lib.helpers")

-- Create a launcher widget and a main menu
local my_awesome_menu = {
    {
        "docs",
        function()
            awful.spawn("xdg-open https://awesomewm.org/apidoc/")
        end,
        H.get_icon_path("text-html"),
    },
    {
        "hotkeys",
        function()
            require("awful.hotkeys_popup").show_help(nil, awful.screen.focused())
        end,
        H.get_icon_path("input-keyboard"),
    },
    { "manual",      H.terminal .. " -e man awesome",         H.get_icon_path("help-contents") },
    { "edit config", H.editor_cmd .. " " .. awesome.conffile, H.get_icon_path("preferences-system") },
    { "restart",     awesome.restart,                         H.get_icon_path("view-refresh") },
    {
        "quit",
        function()
            awesome.quit()
        end,
        H.get_icon_path("application-exit"),
    },
}

-- icons specification: https://specifications.freedesktop.org/icon-naming-spec/latest/
-- can check icons installing package gtk3-demos and opening gtk3-icon-browser
local power_menu = {
    { "lock",      function() awful.spawn({ "betterlockscreen", "--lock", "dim" }) end, H.get_icon_path("system-lock-screen") },
    { "logout",    function() awesome.quit() end,                                         H.get_icon_path("system-log-out") },
    { "sleep",     function() awful.spawn({ "systemctl", "sleep" }) end,                  H.get_icon_path("preferences-desktop-screensaver-symbolic") },
    { "suspend",   function() awful.spawn({ "systemctl", "suspend" }) end,                H.get_icon_path("system-suspend") },
    { "hibernate", function() awful.spawn({ "systemctl", "hibernate" }) end,              H.get_icon_path("system-hibernate") },
    { "reboot",    function() awful.spawn({ "systemctl", "reboot" }) end,                 H.get_icon_path("system-reboot") },
    { "shutdown",  function() awful.spawn({ "systemctl", "poweroff" }) end,               H.get_icon_path("system-shutdown") },
}

local applications_menu = {
    { "app launcher",   function() awful.spawn("rofi -show drun -no-click-to-exit") end,                     H.get_icon_path("applications-other") },
    { "system monitor", function() awful.spawn({ H.terminal, "-e", "btop" }) end,                             H.get_icon_path("utilities-system-monitor") },
    { "editor",         H.editor_cmd,                                                                          H.get_icon_path("text-editor") },
    { "passwords",      function() awful.spawn("rofi-rbw") end,                                               H.get_icon_path("preferences-desktop-keyboard-shortcuts") },
    { "file manager",   function() awful.spawn("pcmanfm") end,                                                H.get_icon_path("file-manager") },
    { "screenshot",     function() awful.spawn({ "flameshot", "gui" }) end,                                   H.get_icon_path("flameshot") },
    { "screenshot ocr", function() awful.spawn({ os.getenv("HOME") .. "/.local/bin/flameshot-ocr" }) end,     H.get_icon_path("flameshot") },
    { "terminal",       H.terminal,                                                                            H.get_icon_path("kitty") },
    { "web browser",    function() awful.spawn({ "flatpak", "run", "one.ablaze.floorp" }) end,                H.get_icon_path("browser") },
}

local my_main_menu = awful.menu({
    items = {
        { "applications", applications_menu, H.get_icon_path("applications-system") },
        { "awesome",      my_awesome_menu,   beautiful.awesome_icon },
        { "power",        power_menu,        H.get_icon_path("system-shutdown") },
    },
    theme = {
        width = beautiful.xresources.apply_dpi(150),
        height = beautiful.xresources.apply_dpi(24),
        border_width = beautiful.border_width,
        border_color = beautiful.border_color_active,
        font = beautiful.menu_font,
    },
})

-- Make my_main_menu available globally for keybinding references.
_G.my_main_menu = my_main_menu

local my_launcher = awful.widget.launcher({ image = beautiful.awesome_icon, menu = my_main_menu })
my_launcher.forced_width = beautiful.xresources.apply_dpi(42)
my_launcher.valign = "center"
my_launcher.halign = "center"
my_launcher:connect_signal("mouse::enter", function()
    my_launcher.image = beautiful.awesome_icon_highlight
    my_launcher:emit_signal("widget::redraw_needed")
end)
my_launcher:connect_signal("mouse::leave", function()
    my_launcher.image = beautiful.awesome_icon
    my_launcher:emit_signal("widget::redraw_needed")
end)

return {
    my_main_menu = my_main_menu,
    my_launcher  = my_launcher,
}
