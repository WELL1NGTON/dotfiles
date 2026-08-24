-- Notification rules and display handler.

local awful = require("awful")
local naughty = require("naughty")
local ruled = require("ruled")
local beautiful = require("beautiful")

beautiful.notification_icon_size = 100

ruled.notification.connect_signal("request::rules", function()
    -- All notifications will match this rule.
    ruled.notification.append_rule({
        rule = {},
        properties = {
            screen = awful.screen.preferred,
            implicit_timeout = 3,
            position = "bottom_right",
            border_width = beautiful.border_width,
            border_color = beautiful.border_color_active,
        },
    })
end)

naughty.connect_signal("request::display", function(n)
    naughty.layout.box({ notification = n })
end)
