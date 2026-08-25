-- Runtime client signals: sloppy focus, fullscreen wibar hiding, and focus
-- visibility.

local awful = require("awful")
require("awful.autofocus")

-- Enable sloppy focus, so that focus follows mouse.
client.connect_signal("mouse::enter", function(c)
    c:activate({ context = "mouse_enter", raise = false })
end)

client.connect_signal("property::fullscreen", function(c)
    local s = c.screen
    if s.is_wibar_visible_locked then
        return
    end
    if not client.focus then -- if some window enter in fullscreen without focus, ignore...
        return
    end
    if c.fullscreen then
        s.mywibox.visible = false
        s.is_wibar_last_vis_manual = false
    else
        s.mywibox.visible = true
        s.is_wibar_last_vis_manual = false
    end
end)

client.connect_signal("focus", function(c)
    local s = c.screen
    if s.is_wibar_visible_locked or s.is_wibar_last_vis_manual then
        return
    end
    if c.fullscreen then
        s.mywibox.visible = false
    else
        s.mywibox.visible = true
    end
end)
