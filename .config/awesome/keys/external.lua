-- Keybindings that launch external programs (rofi, flameshot, btop, the screen
-- lock, password store, ...). Nothing here touches awesome/X11 state directly.
--
-- rc.lua calls this function with the values it already defines and appends
-- the returned table to its own global keybindings, so this file needs no
-- access to anything global.

local awful = require("awful")

return function(modkey, terminal)
    return {
        -- Rofi: window switchers
        awful.key({ modkey }, "Tab", function()
            awful.spawn("rofi -show window -modi windowcd,window")
        end, { description = "rofi window switcher (all windows)", group = "launcher" }),
        awful.key({ modkey, "Shift" }, "Tab", function()
            awful.spawn("rofi -show windowcd -modi windowcd,window")
        end, { description = "rofi window switcher (all windows)", group = "launcher" }),
        awful.key({ "Mod1" }, "Tab", function()
            awful.spawn("rofi -show windowcd -modi windowcd,window")
        end, { description = "rofi window switcher (current workspace)", group = "launcher" }),
        awful.key({ "Mod1", "Shift" }, "Tab", function()
            awful.spawn("rofi -show window -modi windowcd,window")
        end, { description = "rofi window switcher (current workspace)", group = "launcher" }),

        -- Rofi: launchers and prompts
        awful.key({ modkey }, "r", function()
            awful.spawn("rofi -show run")
        end, { description = "run prompt in rofi", group = "launcher" }),
        awful.key({ modkey }, "p", function()
            awful.spawn("rofi -show drun")
        end, { description = "show rofi as launcher", group = "launcher" }),
        awful.key({ modkey }, ".", function()
            awful.spawn({ "rofi", "-show", "emoji", "-modi", "emoji" })
        end, { description = "show emoji picker", group = "launcher" }),
        awful.key({ modkey, "Shift" }, "Escape", function()
            awful.spawn("rofi -show p -modi p:rofi-power-menu")
        end, { description = "show power menu", group = "launcher" }),

        -- Passwords and TOTP
        awful.key({ modkey, "Control" }, "p", function()
            awful.spawn("rofi-rbw")
        end, { description = "rofi-rbw password store", group = "launcher" }),
        awful.key({ modkey, "Control" }, "o", function()
            awful.spawn({ terminal, "-e", "cotp" })
        end, { description = "cotp TOTP codes", group = "launcher" }),

        -- Screenshots
        awful.key({ modkey, "Shift" }, "s", function()
            awful.spawn({ "flameshot", "gui" })
        end, { description = "take a screenshot with flameshot", group = "launcher" }),
        awful.key({ modkey, "Control" }, "s", function()
            awful.spawn(os.getenv("HOME") .. "/.local/bin/" .. "flameshot-ocr")
        end, { description = "screenshot ocr to clip", group = "launcher" }),

        -- Screen lock and system monitor
        awful.key({ modkey }, "Escape", function()
            awful.spawn({ "loginctl", "lock-session", os.getenv("XDG_SESSION_ID") })
        end, { description = "lock the screen with loginctl lock-session", group = "launcher" }),
        awful.key({ "Control", "Shift" }, "Escape", function()
            awful.spawn({ terminal, "-e", "btop" })
        end, { description = "open btop system monitor", group = "launcher" }),
    }
end

-- vim: set ft=lua fenc=utf-8 et sw=4 ts=8 sts=4:
-- vim: set tw=80 fdm=marker:
