-- Helper functions and shared variables used across modules.

local awful = require("awful")
local gears = require("gears")
local lgi = require("lgi")
local Gtk = lgi.require("Gtk", "3.0")

-- TODO: Find a better place for helper methods like fix_startup_id

local function get_icon_path(icon_name)
    local theme = Gtk.IconTheme.get_default()
    local info = theme:lookup_icon(icon_name, 48, 0)
    if info then
        return info:get_filename()
    end
    return nil
end

local function notify_send(msg, title)
    if not title then
        awful.spawn.with_shell({
            "notify-send",
            msg,
        })
    else
        awful.spawn.with_shell({
            "notify-send",
            title,
            msg,
        })
    end
end

-- custom/temporary debug variable
local is_debug_enabled = false

-- boolean to indicate if the titlebars should be visible or hidden
local is_titlebars_visible = false

-- This is used later as the default terminal and editor to run.
local terminal = "kitty"
local editor = os.getenv("EDITOR") or function()
    local editors = { "nvim", "vim", "emacs", "nano" }
    for _, e in ipairs(editors) do
        if awful.util.file_readable("/usr/bin/" .. e) then
            return e
        end
    end
    return "nvim" -- fallback to nvim if none of the others are found
end
local editor_cmd = terminal .. " -e " .. editor

-- Default modkey.
-- Usually, Mod4 is the key with a logo between Control and Alt.
-- If you do not like this or do not have such a key,
-- I suggest you to remap Mod4 to another key using xmodmap or other tools.
-- However, you can use another modifier like Mod1, but it may interact with others.
local modkey = "Mod4"

-- function helper to show/hide titlebars
local function update_titlebars_visible(visible)
    local current_clients = client.get()
    for _, c in ipairs(current_clients) do
        if visible then
            awful.titlebar.show(c)
        else
            awful.titlebar.hide(c)
        end
    end
end

return {
    get_icon_path              = get_icon_path,
    notify_send                = notify_send,
    is_debug_enabled           = is_debug_enabled,
    is_titlebars_visible       = is_titlebars_visible,
    terminal                   = terminal,
    editor                     = editor,
    editor_cmd                 = editor_cmd,
    modkey                     = modkey,
    update_titlebars_visible   = update_titlebars_visible,
}

-- vim: set ft=lua fenc=utf-8 et sw=4 ts=8 sts=4:
-- vim: set tw=80 fdm=marker:
