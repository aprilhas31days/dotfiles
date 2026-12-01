#!/bin/sh
# Outputs Bluetooth adapter and device state for BluetoothPopup
# Line A: adapter state  "A powered:yes|no discovering:yes|no"
# Line D: device         "D mac|name|connected|paired|battery|-1|icon"

info=$(bluetoothctl show 2>/dev/null) || info=""
powered=$(printf '%s\n' "$info" | awk '/Powered:/{print $2; exit}')
disc=$(printf '%s\n' "$info"    | awk '/Discovering:/{print $2; exit}')
printf 'A %s %s\n' "${powered:-no}" "${disc:-no}"

[ "${powered:-no}" = "yes" ] || exit 0

bluetoothctl devices 2>/dev/null | while read -r _ mac name; do
    [ -z "$mac" ] && continue
    dinfo=$(bluetoothctl info "$mac" 2>/dev/null) || dinfo=""
    con=$(printf '%s\n' "$dinfo"  | awk '/Connected:/{print $2; exit}')
    pair=$(printf '%s\n' "$dinfo" | awk '/Paired:/{print $2; exit}')
    icon=$(printf '%s\n' "$dinfo" | awk '/Icon:/{print $2; exit}')
    bat=$(printf '%s\n' "$dinfo"  | awk 'match($0,/Battery Percentage: 0x[0-9a-f]+ \(([0-9]+)\)/,a){print a[1]; exit}')
    name=$(printf '%s' "$name" | tr '|' ' ')
    printf 'D %s|%s|%s|%s|%s|%s\n' \
        "$mac" "$name" \
        "${con:-no}" "${pair:-no}" \
        "${bat:--1}" "${icon:-}"
done
