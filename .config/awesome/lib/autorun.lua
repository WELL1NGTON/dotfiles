-- Startup applications launched on Awesome WM boot.
-- Required by rc.lua; this file does not depend on anything rc.lua defines.

local awful = require("awful")
local gears = require("gears")

-- enable autorun apps
local autorun = true

-- custom/temporary debug variable
local is_debug_enabled = false

local function notify_send(msg, title)
    if not title then
        awful.spawn.with_shell({ "notify-send", msg })
    else
        awful.spawn.with_shell({ "notify-send", title, msg })
    end
end

-- List of apps to start once on start-up
local autorun_apps = {
    -- ----------------------- flameshot: screenshot tool ----------------------- --
    "flameshot",
    -- ------------------ blueman-applet: applet for bluetooth ------------------ --
    "blueman-applet",
    -- ---------------------------- picom: compositor --------------------------- --
    { "picom",                "-b" },
    -- -------------- caffeine: prevent screen from going to sleep -------------- --
    -- "caffeine start",
    -- ------------------ nm-applet: applet for network manager ----------------- --
    "nm-applet",
    -- ------------ system-config-printer-applet: applet for printer ------------ --
    "system-config-printer-applet",
    -- ---------------------- polkit authentication agent ---------------------- --
    "/usr/bin/lxqt-policykit-agent",
    -- ------------------------- KWallet PAM helper ----------------------------- --
    "/usr/lib/pam_kwallet_init",
    -- ---------------- xbindkeys: daemon for keyboard shortcuts ---------------- --
    { "xbindkeys", "-f", (os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config") ) .. "/xbindkeys/config" },
    -- playerctld: daemon for controlling music players
    { "playerctld",           "daemon" },
    -- --------------------------- clip persist script -------------------------- --
    os.getenv("HOME") .. "/.local/bin/clip-persist",
    -- -------------------------- set wallpaper script -------------------------- --
    os.getenv("HOME") .. "/.local/bin/set-wallpaper",
    os.getenv("HOME") .. "/.local/bin/set-animated-wallpaper",
    ---------------------------- lock screen script --------------------------- --
    -- XSS-lock: lock screen when the screensaver is activated
    "xss-lock --transfer-sleep-lock --session " .. os.getenv("XDG_SESSION_ID") .. " -- betterlockscreen --lock dim -- --nofork",
}

-- List of apps to start once on start-up but startup notification protocol is
-- not supported, and therefore the startup_id required by spawn.once and
-- spawn.single_instance is not available.
-- https://awesomewm.org/doc/api/classes/client.html#client.startup_id
local autorun_apps_no_startup_id = {
    -- pasystray: applet for pulseaudio volume control
    { "pasystray", "--key-grabbing" },
    -- pcmanfm: file manager
    { "pcmanfm-qt", "--daemon-mode" },
    -- ------------------ cbatticon: applet for battery status ------------------ --
    -- "cbatticon",
}

local function get_only_app_name(app)
    local app_name = ""
    if type(app) == "table" then
        app_name = app[1]
    else
        app_name = app
    end
    -- remove parameters
    app_name = string.gmatch(app_name, "([^%s]+)")()
    -- remove path
    app_name = string.gsub(app_name, "(.*/)(.*)", "%2")
    -- remove extension
    app_name = string.gsub(app_name, "(.*)%..*", "%1")
    return app_name
end

local function isRunning(app)
    local app_name = get_only_app_name(app)
    local f = io.popen("pgrep -x " .. app_name)
    if f == nil then
        return false
    end
    local pid = f:read("*n")
    f:close()
    if pid then
        return true
    else
        return false
    end
end

awful.spawn.with_shell("killall -q picom")
awful.spawn.with_shell("killall -q nm-applet")
awful.spawn.with_shell("killall -q blueman-applet")
awful.spawn.with_shell("killall -q flameshot")

-- this somehow makes nwg-look apply changes "instantly" without having to restart awesomewm
awful.spawn.with_shell(
    'pgrep -x xsettingsd >/dev/null || xsettingsd -c "$HOME/.config/xsettingsd/xsettingsd.conf"'
)

awful.spawn.with_shell([[
    while inotifywait -q -e close_write "$HOME/.config/xsettingsd/xsettingsd.conf"; do
        pkill -HUP xsettingsd
    done
]])

-- {{{ .desktop autostart loader
-- When AWESOME_DESKTOP_AUTOSTART is set to "1" or "true", load all .desktop
-- files from ~/.config/autostart/ (XDG spec). Similar to what lxqt/XFCE do.
-- Skips entries with Hidden=true, NoDisplay=true, or OnlyShowIn that doesn't
-- include "Awesome". Uses dex to launch.
local function load_desktop_autostarts()
    local env_val = os.getenv("AWESOME_DESKTOP_AUTOSTART") or "true"
    if env_val ~= "1" and env_val ~= "true" then
        return
    end

    local autostart_dir = os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")
    autostart_dir = autostart_dir .. "/autostart"

    -- Check directory exists
    local f = io.open(autostart_dir)
    if not f then
        return
    end
    f:close()

    -- Simple INI-ish parser for .desktop files
    local function parse_desktop(filepath)
        local props = {}
        local current_section = nil
        for line in io.lines(filepath) do
            -- Section headers like [Desktop Entry]
            local section = line:match("^%[(.+)%]$")
            if section then
                current_section = section
            end
            -- Key=Value lines
            local key, value = line:match("^([A-Za-z_-]+)%s*=%s*(.+)$")
            if key and value then
                props[key] = value
            end
        end
        return props
    end

    -- Check if OnlyShowIn includes "Awesome"
    local function should_show(only_show_in)
        if not only_show_in then
            return true  -- no restriction means show everywhere
        end
        for name in only_show_in:gmatch("[^%s;]+") do
            if name == "Awesome" or name:lower() == "awesome" then
                return true
            end
        end
        return false
    end

    -- List .desktop files in the autostart directory using Gio
    local gfile = require("lgi").Gio.File.new_for_path(autostart_dir)
    local enumerator = gfile:enumerate_children("standard::*", 0)
    if not enumerator then
        return
    end

    local desktop_files = {}
    for file in function() return enumerator:next_file() end do
        if file:get_file_type() == "REGULAR" then
            local name = file:get_display_name()
            if name:match("^.*%.desktop$") then
                table.insert(desktop_files, autostart_dir .. "/" .. name)
            end
        end
    end

    if #desktop_files == 0 then
        return
    end

    -- Launch some apps before others (checked by .desktop filename).
    -- Proton VPN gets priority so it starts connecting as early as possible.
    local priority_files = {
        "proton.vpn.app.gtk.desktop",
    }
    local function priority_rank(filename)
        local basename = filename:match("([^/]+)$")
        for rank, name in ipairs(priority_files) do
            if basename == name then
                return rank
            end
        end
        return #priority_files + 1
    end

    table.sort(desktop_files, function(a, b)
        return priority_rank(a) < priority_rank(b)
    end)

    for _, filepath in ipairs(desktop_files) do
        local props = parse_desktop(filepath)

        -- Skip hidden or non-display entries
        if props.Hidden == "true" then
            goto continue
        end
        if props.NoDisplay == "true" then
            goto continue
        end

        -- Check OnlyShowIn
        if not should_show(props.OnlyShowIn) then
            goto continue
        end

        -- Skip if no Exec line
        if not props.Exec then
            goto continue
        end

        if is_debug_enabled then
            local name = props.Name or filepath
            notify_send("Autostart: " .. name, "Debug: .desktop autostart")
        end

        -- Use dex to launch the .desktop file
        awful.spawn.single_instance({ "dex", filepath })

        ::continue::
    end
end

if autorun then
    for app = 1, #autorun_apps do
        awful.spawn.single_instance(autorun_apps[app])

        if is_debug_enabled then
            notify_send(get_only_app_name(autorun_apps[app]), "Debug: autorun app started")
        end
    end

    for app = 1, #autorun_apps_no_startup_id do
        -- manually check if the app is already running (this is slower)
        if not isRunning(autorun_apps_no_startup_id[app]) then
            awful.spawn.single_instance(autorun_apps_no_startup_id[app])
        end

        if is_debug_enabled then
            notify_send(get_only_app_name(autorun_apps_no_startup_id[app]), "Debug: autorun app (custom start) started")
        end
    end

    -- Also load .desktop autostarts if the env var is set
    load_desktop_autostarts()
end

-- vim: set ft=lua fenc=utf-8 et sw=4 ts=8 sts=4:
-- vim: set tw=80 fdm=marker:
