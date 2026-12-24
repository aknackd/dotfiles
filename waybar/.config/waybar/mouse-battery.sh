#!/usr/bin/env bash

device=$(upower -e 2>/dev/null | awk '/\/mouse_/ { print; exit }')

if [[ -n "$device" ]]; then
    info=$(upower -i "$device" 2>/dev/null) || info=""
    present=$(awk '/present:/ { print $2; exit }' <<<"$info")
    percentage=$(awk '/percentage:/ { print $2; exit }' <<<"$info")

    if [[ "$present" == "yes" && "$percentage" =~ ^[0-9]+%$ ]]; then
        printf '{"text":"%s","tooltip":"Mouse battery: %s"}\n' \
            "$percentage" "$percentage"
        exit 0
    fi
fi

printf '{"text":""}\n'
