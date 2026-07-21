#!/bin/bash

# Ensure we have access to the user's notification daemon
export DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$(id -u)/bus"

BATTERY_STATUS=$(cat /sys/class/power_supply/BAT0/status)
BATTERY_CAPACITY=$(cat /sys/class/power_supply/BAT0/capacity)
STATE_FILE="/tmp/battery_notified"

if [ "$BATTERY_STATUS" = "Discharging" ]; then
    if [ "$BATTERY_CAPACITY" -le 20 ]; then
        if [ ! -f "$STATE_FILE" ]; then
            # Send the notification
            notify-send -u critical -a "Power Management" -i battery-empty "Battery Low!" "Your battery has dropped to ${BATTERY_CAPACITY}%.\nPlease plug in your charger."
            # Create the state file so we don't spam the user every minute
            touch "$STATE_FILE"
        fi
    else
        # Battery is above 20%, remove state file
        rm -f "$STATE_FILE"
    fi
else
    # Charger is plugged in, remove state file
    rm -f "$STATE_FILE"
fi
