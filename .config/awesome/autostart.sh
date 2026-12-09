#!/bin/sh

# ----------------------------------------
# Keyboard layout (X11)
# ----------------------------------------
if command -v setxkbmap >/dev/null 2>&1; then
    setxkbmap us,br \
        -variant intl,abnt2 \
        -model pc104,pc104 \
        -option grp:alt_caps_toggle,shift:both_capslock_cancel
fi

# ----------------------------------------
# Display power off (DPMS) and idle management
# ----------------------------------------
# Turn screen off after 30 min of inactivity
if command -v xset >/dev/null 2>&1; then
    xset dpms 1800 1800 1800
fi

# ----------------------------------------
# Idle management
# ----------------------------------------
if command -v xidlehook >/dev/null 2>&1 &&
   ! pgrep -u "$(id -u)" -x xidlehook >/dev/null 2>&1; then

    xidlehook --detect-sleep \
        --timer 3600 'loginctl suspend' '' &
fi
