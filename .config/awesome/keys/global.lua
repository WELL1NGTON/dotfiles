-- Global keybindings: general, tags, focus, layout, and client bindings.

local awful = require("awful")
local hotkeys_popup = require("awful.hotkeys_popup")

local H = require("lib.helpers")
local modkey = H.modkey

-- General Awesome keys
awful.keyboard.append_global_keybindings({
    awful.key({ modkey }, "s", hotkeys_popup.show_help, { description = "show help", group = "awesome" }),
    awful.key({ modkey }, "w", function()
        if my_main_menu then
           my_main_menu:show()
        end
    end, { description = "show main menu", group = "awesome" }),
    awful.key({ modkey, "Control" }, "r", awesome.restart, { description = "reload awesome", group = "awesome" }),
    awful.key({ modkey, "Shift" }, "q", awesome.quit, { description = "quit awesome", group = "awesome" }),
    awful.key({ modkey }, "x", function()
        awful.prompt.run({
            prompt = "Run Lua code: ",
            textbox = awful.screen.focused().mypromptbox.widget,
            exe_callback = awful.util.eval,
            history_path = awful.util.get_cache_dir() .. "/history_eval",
        })
    end, { description = "lua execute prompt", group = "awesome" }),
    awful.key({ modkey }, "Tab", function()
        awful.spawn("rofi -show window -modi windowcd,window")
    end, { description = "rofi window switcher (all windows)", group = "awesome" }),
    awful.key({ modkey, "Shift" }, "Tab", function()
        awful.spawn("rofi -show windowcd -modi windowcd,window")
    end, { description = "rofi window switcher (all windows)", group = "awesome" }),
    awful.key({ "Mod1" }, "Tab", function()
        awful.spawn("rofi -show windowcd -modi windowcd,window")
    end, { description = "rofi window switcher (current workspace)", group = "awesome" }),
    awful.key({ "Mod1", "Shift" }, "Tab", function()
        awful.spawn("rofi -show window -modi windowcd,window")
    end, { description = "rofi window switcher (current workspace)", group = "awesome" }),
    awful.key({ modkey }, "Return", function()
        awful.spawn(H.terminal)
    end, { description = "open a terminal", group = "launcher" }),
    awful.key({ modkey }, "r", function()
        awful.spawn("rofi -show run")
    end, { description = "run prompt in rofi", group = "launcher" }),
    awful.key({ modkey, "Shift" }, "r", function()
        awful.screen.focused().mypromptbox:run()
    end, { description = "run prompt", group = "launcher" }),
    awful.key({ modkey, "Shift" }, "p", function()
        if menubar then
            menubar.show()
        end
    end, { description = "show the menubar", group = "launcher" }),
    awful.key({ modkey, "Control" }, "p", function()
        awful.spawn("rofi-rbw")
    end, { description = "show the menubar", group = "launcher" }),
    awful.key({ modkey, "Control" }, "o", function()
        awful.spawn({ H.terminal, "-e", "cotp" })
    end, { description = "show the menubar", group = "launcher" }),
    awful.key({ modkey }, "p", function()
        awful.spawn("rofi -show drun")
    end, { description = "show rofi as launcher", group = "launcher" }),
    awful.key({ modkey }, "b", function()
        local myscreen = awful.screen.focused()
        myscreen.mywibox.visible = not myscreen.mywibox.visible
        myscreen.is_wibar_last_vis_manual = true
    end, { description = "toggle statusbar", group = "awesome" }),
    awful.key({ modkey, "Shift" }, "b", function()
        local myscreen = awful.screen.focused()
        myscreen.is_wibar_visible_locked = not myscreen.is_wibar_visible_locked
        myscreen.mywibox_lock_state.update_text()
    end, { description = "toggle statusbar locked", group = "awesome" }),

    -- my custom keybindings
    awful.key({ modkey, "Shift" }, "t", function()
        H.is_titlebars_visible = not H.is_titlebars_visible
        H.update_titlebars_visible(H.is_titlebars_visible)
    end, {
        description = "temporary tests enable/disable titlebars",
        group = "awesome",
    }),
    awful.key({ modkey, "Shift" }, "s", function()
        awful.spawn({ "flameshot", "gui" })
    end, { description = "take a screenshot with flameshot", group = "awesome" }),
    awful.key({ modkey, "Control" }, "s", function()
        awful.spawn(os.getenv("HOME") .. "/.local/bin/" .. "flameshot-ocr")
    end, { description = "screenshot ocr to clip", group = "awesome" }),
    awful.key({ modkey }, "Escape", function()
        awful.spawn({"loginctl", "lock-session", os.getenv("XDG_SESSION_ID")})
    end, { description = "lock the screen with loginctl lock-session", group = "awesome" }),
    awful.key({ modkey, "Shift" }, "Escape", function()
        awful.spawn("rofi -show p -modi p:rofi-power-menu")
    end, { description = "show power menu", group = "awesome" }),
    awful.key({ "Control", "Shift" }, "Escape", function()
        awful.spawn({ H.terminal, "-e", "btop" })
    end, { description = "show power menu", group = "awesome" }),
    awful.key({ modkey }, ".", function()
        awful.spawn({ "rofi", "-show", "emoji", "-modi", "emoji" })
    end, { description = "show emoji picker", group = "awesome" }),
})

-- Tags related keybindings
awful.keyboard.append_global_keybindings({
    awful.key({ modkey }, "Left", awful.tag.viewprev, { description = "view previous", group = "tag" }),
    awful.key({ modkey }, "Right", awful.tag.viewnext, { description = "view next", group = "tag" }),
    --awful.key({ modkey }, "Escape", awful.tag.history.restore, { description = "go back", group = "tag" }),
})

-- Focus related keybindings
awful.keyboard.append_global_keybindings({
    awful.key({ modkey }, "j", function()
        awful.client.focus.byidx(1)
    end, { description = "focus next by index", group = "client" }),
    awful.key({ modkey }, "k", function()
        awful.client.focus.byidx(-1)
    end, { description = "focus previous by index", group = "client" }),
    awful.key({ modkey }, "Tab", function()
        awful.client.focus.history.previous()
        if client.focus then
            client.focus:raise()
        end
    end, { description = "go back", group = "client" }),
    awful.key({ modkey, "Control" }, "j", function()
        awful.screen.focus_relative(1)
    end, { description = "focus the next screen", group = "screen" }),
    awful.key({ modkey, "Control" }, "k", function()
        awful.screen.focus_relative(-1)
    end, { description = "focus the previous screen", group = "screen" }),
    awful.key({ modkey, "Control" }, "n", function()
        local c = awful.client.restore()
        -- Focus restored client
        if c then
            c:activate({ raise = true, context = "key.unminimize" })
        end
    end, { description = "restore minimized", group = "client" }),
})

-- Layout related keybindings
awful.keyboard.append_global_keybindings({
    awful.key({ modkey, "Shift" }, "j", function()
        awful.client.swap.byidx(1)
    end, { description = "swap with next client by index", group = "client" }),
    awful.key({ modkey, "Shift" }, "k", function()
        awful.client.swap.byidx(-1)
    end, { description = "swap with previous client by index", group = "client" }),
    awful.key({ modkey }, "u", awful.client.urgent.jumpto, { description = "jump to urgent client", group = "client" }),
    awful.key({ modkey }, "l", function()
        awful.tag.incmwfact(0.05)
    end, { description = "increase master width factor", group = "layout" }),
    awful.key({ modkey }, "h", function()
        awful.tag.incmwfact(-0.05)
    end, { description = "decrease master width factor", group = "layout" }),
    awful.key({ modkey, "Shift" }, "h", function()
        awful.tag.incnmaster(1, nil, true)
    end, { description = "increase the number of master clients", group = "layout" }),
    awful.key({ modkey, "Shift" }, "l", function()
        awful.tag.incnmaster(-1, nil, true)
    end, { description = "decrease the number of master clients", group = "layout" }),
    awful.key({ modkey, "Control" }, "h", function()
        awful.tag.incncol(1, nil, true)
    end, { description = "increase the number of columns", group = "layout" }),
    awful.key({ modkey, "Control" }, "l", function()
        awful.tag.incncol(-1, nil, true)
    end, { description = "decrease the number of columns", group = "layout" }),
    awful.key({ modkey }, "space", function()
        awful.layout.inc(1)
    end, { description = "select next", group = "layout" }),
    awful.key({ modkey, "Shift" }, "space", function()
        awful.layout.inc(-1)
    end, { description = "select previous", group = "layout" }),
})

awful.keyboard.append_global_keybindings({
    awful.key({
        modifiers = { modkey },
        keygroup = "numrow",
        description = "only view tag",
        group = "tag",
        on_press = function(index)
            local screen = awful.screen.focused()
            local tag = screen.tags[index]
            if tag then
                tag:view_only()
            end
        end,
    }),
    awful.key({
        modifiers = { modkey, "Control" },
        keygroup = "numrow",
        description = "toggle tag",
        group = "tag",
        on_press = function(index)
            local screen = awful.screen.focused()
            local tag = screen.tags[index]
            if tag then
                awful.tag.viewtoggle(tag)
            end
        end,
    }),
    awful.key({
        modifiers = { modkey, "Shift" },
        keygroup = "numrow",
        description = "move focused client to tag",
        group = "tag",
        on_press = function(index)
            if client.focus then
                local tag = client.focus.screen.tags[index]
                if tag then
                    client.focus:move_to_tag(tag)
                end
            end
        end,
    }),
    awful.key({
        modifiers = { modkey, "Control", "Shift" },
        keygroup = "numrow",
        description = "toggle focused client on tag",
        group = "tag",
        on_press = function(index)
            if client.focus then
                local tag = client.focus.screen.tags[index]
                if tag then
                    client.focus:toggle_tag(tag)
                end
            end
        end,
    }),
    awful.key({
        modifiers = { modkey },
        keygroup = "numpad",
        description = "select layout directly",
        group = "layout",
        on_press = function(index)
            local t = awful.screen.focused().selected_tag
            if t then
                t.layout = t.layouts[index] or t.layout
            end
        end,
    }),
})

-- Mouse bindings
awful.mouse.append_global_mousebindings({
    awful.button({}, 3, function()
        if my_main_menu then
           my_main_menu:toggle()
        end
    end),
    -- awful.button({}, 4, awful.tag.viewprev),
    -- awful.button({}, 5, awful.tag.viewnext),
})

-- Client mouse bindings
client.connect_signal("request::default_mousebindings", function()
    awful.mouse.append_client_mousebindings({
        awful.button({}, 1, function(c)
            c:activate({ context = "mouse_click" })
        end),
        awful.button({ modkey }, 1, function(c)
            c:activate({ context = "mouse_click", action = "mouse_move" })
        end),
        awful.button({ modkey }, 3, function(c)
            c:activate({ context = "mouse_click", action = "mouse_resize" })
        end),
    })
end)

-- Client keybindings
client.connect_signal("request::default_keybindings", function()
    awful.keyboard.append_client_keybindings({
        awful.key({ modkey }, "f", function(c)
            c.fullscreen = not c.fullscreen
            c:raise()
        end, { description = "toggle fullscreen", group = "client" }),
        awful.key({ modkey, "Shift" }, "c", function(c)
            c:kill()
        end, { description = "close", group = "client" }),
        awful.key(
            { modkey, "Control" },
            "space",
            awful.client.floating.toggle,
            { description = "toggle floating", group = "client" }
        ),
        awful.key({ modkey, "Control" }, "Return", function(c)
            c:swap(awful.client.getmaster())
        end, { description = "move to master", group = "client" }),
        awful.key({ modkey }, "o", function(c)
            c:move_to_screen()
        end, { description = "move to screen", group = "client" }),
        awful.key({ modkey }, "t", function(c)
            c.ontop = not c.ontop
        end, { description = "toggle keep on top", group = "client" }),
        awful.key({ modkey }, "n", function(c)
            -- The client currently has the input focus, so it cannot be
            -- minimized, since minimized clients can't have the focus.
            c.minimized = true
        end, { description = "minimize", group = "client" }),
        awful.key({ modkey }, "m", function(c)
            c.maximized = not c.maximized
            c:raise()
        end, { description = "(un)maximize", group = "client" }),
        awful.key({ modkey, "Control" }, "m", function(c)
            c.maximized_vertical = not c.maximized_vertical
            c:raise()
        end, { description = "(un)maximize vertically", group = "client" }),
        awful.key({ modkey, "Shift" }, "m", function(c)
            c.maximized_horizontal = not c.maximized_horizontal
            c:raise()
        end, { description = "(un)maximize horizontally", group = "client" }),
    })
end)
