-- Client rules: floating, tagging, placement, and application-specific behavior.

local awful = require("awful")
local ruled = require("ruled")

ruled.client.connect_signal("request::rules", function()
    -- All clients will match this rule.
    ruled.client.append_rule({
        id = "global",
        rule = {},
        properties = {
            focus = awful.client.focus.filter,
            raise = true,
            screen = awful.screen.preferred,
            placement = awful.placement.no_overlap + awful.placement.no_offscreen,
        },
    })

    -- Floating clients.
    ruled.client.append_rule({
        id = "floating",
        rule_any = {
            instance = { "copyq", "pinentry" },
            class = {
                "Arandr",
                "Blueman-manager",
                "Gpick",
                "Kruler",
                "Sxiv",
                "Tor Browser",
                "Wpa_gui",
                "veromix",
                "xtightvncviewer",
                "awakened-poe-trade",
                "exiled-exchange-2"
            },
            -- Note that the name property shown in xprop might be set slightly after creation of the client
            -- and the name shown there might not match defined rules here.
            name = {
                "Event Tester", -- xev.
                ".*is sharing your screen.",
            },
            role = {
                "AlarmWindow",   -- Thunderbird's calendar.
                "ConfigManager", -- Thunderbird's about:config.
                "pop-up",        -- e.g. Google Chrome's (detached) Developer Tools.
            },
        },
        except_any = {
            instance = {
                "crx__.*", -- Microsoft Edge PWA apps
            },
        },
        properties = { floating = true },
    })

    -- Path of exile
    ruled.client.append_rule({
        id = "poe-trade",
        rule_any = {
            class = {
                "awakened-poe-trade",
                "exiled-exchange-2",
            },
        },
        properties = {
            floating = true,
            -- -- ontop = true,
            -- focus = false,
            -- focusable = false,
            titlebars_enabled = false,
            requests_no_titlebar = true,
            -- -- above = true,
            -- honor_padding = false,
            -- honor_workarea = false,
            -- x = 0,
            -- y = 0,
            -- width = 2560,
            -- height = 1440,
            skip_taskbar = true,
            -- size_hints_honor = false,
            dockable = false,
            -- is_fixed = true,
            -- immobilized_vertical = true,
            -- immobilized_horizontal = true,
            -- modal = true,
            role = "overlay",
            -- fullscreen = true,
            border_width = 0,
        },
    })

    -- Add titlebars to normal clients and dialogs
    ruled.client.append_rule({
        id = "titlebars",
        rule_any = { type = { "normal", "dialog" } },
        properties = { titlebars_enabled = true },
    })

    ruled.client.append_rule({
        rule_any = { name = ".*is sharing your screen." },
        properties = {
            floating = true,
            border_width = 0,
        }
    })

    -- Steam floating windows
    ruled.client.append_rule({
        id = "steam-popup",
        rule_any = {
            name = {
                "Friends List",
                "Steam - News",
                "Steam - Screenshot Uploader",
                "Steam - Web Helper",
                "Steam - Update",
            },
        },
        properties = {
            floating = true,
            placement = awful.placement.centered,
            ontop = true,
            skip_taskbar = true,
        },
    })

    ruled.client.append_rule({
        id = "floating-ontop",
        rule_any = {
            class = {
                "TorGuard",
                "Protonvpn-app",
                "protonvpn-app",
                "Proton VPN",
                "Peek",
                "peek",
                "smile",
                "pritunl",
            },
        },
        properties = {
            floating = true,
            ontop = true,
            -- skip_taskbar = true,
            -- sticky = true,
        },
    })

    ruled.client.append_rule({
        rule_any = {
            class = {
                "Proton VPN",
                "protonvpn-app",
                "Protonvpn-app",
            },
        },
        properties = {
            screen = 1,
            tag = "9",
            floating = true,
            ontop = true,
            placement = awful.placement.top_right,
        },
    })

    ruled.client.append_rule({
        id = "inside-client",
        rule_any = {
            class = {
                "smile",
            },
        },
        properties = {
            floating = true,
            placement = awful.placement.under_mouse,
            -- placement = function(c)
            --
            -- end
        },
    })

    -- Set Floorp to always map on the tag named "2" on screen 1.
    ruled.client.append_rule({
        rule = { class = "floorp" },
        except = { name = "WhatsApp — Ablaze Floorp" },
        properties = { screen = 1, tag = "1" },
    })

    -- Set Thunderbird to always map on the tag named "8" on screen 1.
    ruled.client.append_rule({
        rule_any = {
            class = {
                "thunderbird",
                "Mail",
                "betterbird",
                "eu.betterbird.Betterbird",
            },
            name = {
                "*Betterbird*"
            }
        },
        properties = { screen = 1, tag = "8" },
    })

    -- Set Steam to always map on the tag named "9" on screen 1.
    ruled.client.append_rule({
        rule = { class = "steam" },
        properties = { screen = 1, tag = "9" },
    })

    -- Set Heroic to always map on the tag named "9" on screen 1.
    ruled.client.append_rule({
        rule = { class = "heroic" },
        properties = { screen = 1, tag = "9" },
    })

    -- Set Spotify to always map on the tag named "9" on screen 1.
    ruled.client.append_rule({
        rule = { class = "Spotify" },
        properties = { screen = 1, tag = "9" },
    })

    -- Set "chat" to always map on the tag named "7" on screen 1.
    ruled.client.append_rule({
        rule_any = {
            class = {
                "discord",
                "TelegramDesktop",
                "zapzap",
                "ZapZap",
                "whatsapp",
                "teams-for-linux",
            },
            name = {
                "WhatsApp Web"
            }
        },
        properties = { screen = 1, tag = "7", floating = false },
    })

    ruled.client.append_rule({
        id = "lumo-search",
        rule = {
            class = "^[Ll]umo%-desktop$",
            name = "Search",
        },
        properties = {
            floating = true,
            placement = awful.placement.top_center,
            ontop = true,
            skip_taskbar = true,
            titlebars_enabled = false,
            requests_no_titlebar = true,
            border_width = 0,
            focusable = true,
        },
    })

    -- Rules for xwinwrap "wallpaper"
    ruled.client.append_rule({
        rule_any   = {
            class = {
                "xwinwrap",
                "Xwinwrap"
            },
            name = {
                "xwinwrap",
                "Xwinwrap"
            },
            -- Sadly I couldn't get it to work with only class or name... just type works
            -- TODO: find a better way to identify xwinwrap windows
            type = {
                "desktop"
            }
        },
        properties = {
            floating                = true,
            below                   = true,
            ontop                   = false,
            focusable               = false,
            skip_taskbar            = true,
            sticky                  = true,
            titlebars_enabled       = false,
            requests_no_titlebar    = true,
            x                       = 0,
            y                       = 0,
            width                   = awful.screen.focused().geometry.width,
            height                  = awful.screen.focused().geometry.height,
            size_hints_honor        = false,
            dockable                = false,
            is_fixed                = true,
            immobilized_vertical    = true,
            immobilized_horizontal  = true,
            border_width            = 0,
            type                    = "desktop",
        }
    })
end)
