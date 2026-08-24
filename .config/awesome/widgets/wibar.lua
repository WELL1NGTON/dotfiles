-- Wibar (status bar) construction and all sub-widgets.

local awful = require("awful")
local wibox = require("wibox")
local beautiful = require("beautiful")

local H = require("lib.helpers")

return function(my_launcher)
    local xresources = require("beautiful.xresources")
    local dpi = xresources.apply_dpi

    -- Keyboard map indicator and switcher
    local mykeyboardlayout = awful.widget.keyboardlayout()

    -- Create a textclock widget
    local mytextclock = wibox.widget.textclock()

    screen.connect_signal("request::desktop_decoration", function(s)
        -- Each screen has its own tag table.
        awful.tag({ "1", "2", "3", "4", "5", "6", "7", "8", "9" }, s, awful.layout.layouts[1])

        -- Create a promptbox for each screen
        s.mypromptbox = awful.widget.prompt()

        -- Create an imagebox widget which will contain an icon indicating which layout we're using.
        -- We need one layoutbox per screen.
        s.mylayoutbox = awful.widget.layoutbox({
            screen = s,
            buttons = {
                awful.button({}, 1, function()
                    awful.layout.inc(1)
                end),
                awful.button({}, 3, function()
                    awful.layout.inc(-1)
                end),
                -- awful.button({}, 4, function()
                --     awful.layout.inc(-1)
                -- end),
                -- awful.button({}, 5, function()
                --     awful.layout.inc(1)
                -- end),
            },
        })

        -- Create a taglist widget
        s.mytaglist = awful.widget.taglist({
            screen = s,
            filter = awful.widget.taglist.filter.all,
            buttons = {
                awful.button({}, 1, function(t)
                    t:view_only()
                end),
                awful.button({ H.modkey }, 1, function(t)
                    if client.focus then
                        client.focus:move_to_tag(t)
                    end
                end),
                awful.button({}, 3, awful.tag.viewtoggle),
                awful.button({ H.modkey }, 3, function(t)
                    if client.focus then
                        client.focus:toggle_tag(t)
                    end
                end),
                -- awful.button({}, 4, function(t)
                --     awful.tag.viewprev(t.screen)
                -- end),
                -- awful.button({}, 5, function(t)
                --     awful.tag.viewnext(t.screen)
                -- end),
            },
        })

        -- Create a tasklist widget
        s.mytasklist = awful.widget.tasklist({
            screen = s,
            filter = awful.widget.tasklist.filter.currenttags,
            buttons = {
                awful.button({}, 1, function(c)
                    c:activate({ context = "tasklist", action = "toggle_minimization" })
                end),
                awful.button({}, 3, function()
                    awful.menu.client_list({ theme = { width = 250 } })
                end),
                -- awful.button({}, 4, function()
                --     awful.client.focus.byidx(-1)
                -- end),
                -- awful.button({}, 5, function()
                --     awful.client.focus.byidx(1)
                -- end),
            },
        })

        s.is_wibar_visible_locked = false
        s.is_wibar_last_vis_manual = false
        s.mywibox_lock_state = wibox.widget {
            -- "widget" that hides wibar when something fullscreen is open
            -- workaround for some problems that I created for myself...
            text = "",
            widget = wibox.widget.textbox,
            get_lock_state_text = function()
                -- when "locked" it won't change visibility automatically
                if s.is_wibar_visible_locked then
                    return "🔒"
                end
                return ""
            end,
            update_text = function()
                s.mywibox_lock_state.text = s.mywibox_lock_state.get_lock_state_text()
            end
        }

        -- Create the wibox
        s.mywibox = awful.wibar({
            position = "top",
            margins = {
                left = dpi(5),
                top = dpi(5),
                right = dpi(5),
                bottom = dpi(0),
            },
            border_width = dpi(2), -- TODO: need to be ontop because of animated wallpaper (mpv), but this is not optimal because fullscreen
            -- applications will be behind the wibox. Need to find a fix for this so that ontop isn't needed anymore
            ontop = true,
            border_color = "#232d5c",
            shape = function(cr, width, height)
                return require("gears").shape.rounded_rect(cr, width, height, 5)
            end,
            screen = s,
            type = "dock",
            widget = {
                layout = wibox.layout.align.horizontal,
                { -- Left widgets
                    layout = wibox.layout.fixed.horizontal,
                    my_launcher,
                    s.mytaglist,
                    s.mypromptbox,
                },
                s.mytasklist, -- Middle widget
                {             -- Right widgets
                    layout = wibox.layout.fixed.horizontal,
                    mykeyboardlayout,
                    wibox.widget.systray(),
                    mytextclock,
                    s.mywibox_lock_state,
                    s.mylayoutbox,
                },
            },
        })
    end)
end
