#!/usr/bin/env bash

OUTPUT="eDP-1"
STEP=0.05
STATE="$HOME/.config/hypr/brightness_state"

# load current brightness
if [ -f "$STATE" ]; then
    CUR=$(cat "$STATE")
else
    CUR=1.0
fi

if [ "$1" = "down" ]; then
    CUR=$(echo "$CUR - $STEP" | bc)
elif [ "$1" = "up" ]; then
    CUR=$(echo "$CUR + $STEP" | bc)
fi

# clamp
if (( $(echo "$CUR < 0.05" | bc -l) )); then CUR=0.05; fi
if (( $(echo "$CUR > 1.0" | bc -l) )); then CUR=1.0; fi

# apply
hyprctl gamma "$OUTPUT" "$CUR"

# save
echo "$CUR" > "$STATE"

