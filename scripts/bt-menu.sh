#!/usr/bin/env bash
# Bluetooth menu for waybar's bt module (right-click), mouse-only via bemenu:
#   - top: stop/start bluetooth (whichever applies) and restart (for when the chip gets stuck)
#   - below: paired devices; pick one to connect it (● = connected; picking it disconnects)

STOP="⏻ stop bluetooth"
START="⏻ start bluetooth"
RESTART="↻ restart bluetooth"

restart_bluetooth() {
    # Restarting the service needs root: hyprpolkitagent asks for the password.
    # AutoEnable (bluetooth main.conf) powers the chip back on; `power on` is a fallback.
    local id
    id=$(notify-send -p "bluetooth: restarting…")
    timeout 5 bluetoothctl power off </dev/null
    if systemctl restart bluetooth; then
        sleep 2
        timeout 5 bluetoothctl power on </dev/null
        notify-send -r "$id" "bluetooth: restarted" "devices reconnect once woken"
    else
        timeout 5 bluetoothctl power on </dev/null
        notify-send -r "$id" -u critical "bluetooth: restart failed" \
            "chip was power-cycled, service not restarted (password cancelled?)"
    fi
}

set_power() { # on | off
    if timeout 5 bluetoothctl power "$1" </dev/null >/dev/null; then
        notify-send "bluetooth: $1"
    else
        notify-send -u critical "bluetooth: turning $1 failed" "try $RESTART"
    fi
}

# A stuck chip can hang bluetoothctl -> timeouts, so the menu (and restart) always shows up
if timeout 3 bluetoothctl show </dev/null | grep -q "Powered: yes"; then powered=1; else powered=0; fi
# Device lines look like "Device <MAC> <name>"; the name starts at column 26
paired=$(timeout 3 bluetoothctl devices Paired </dev/null)
connected=$(timeout 3 bluetoothctl devices Connected </dev/null)

choice=$({
    if [ $powered = 1 ]; then echo "$STOP"; else echo "$START"; fi
    echo "$RESTART"
    # devices only while on: connecting needs a powered chip
    [ $powered = 1 ] && [ -n "$paired" ] &&
        echo "$paired" | awk -v c="$connected" '{print (index(c, $2) ? "● " : "  ") substr($0, 26)}'
} | ~/.config/scripts/bemenu-color-run.sh --dmenu -b -i -l 8 -p bt) || exit 0

case $choice in
    "$STOP") set_power off; exit 0 ;;
    "$START") set_power on; exit 0 ;;
    "$RESTART") restart_bluetooth; exit 0 ;;
esac

name=${choice#● }
name=${name#  }
mac=$(echo "$paired" | awk -v n="$name" 'substr($0, 26) == n {print $2}')
[ -n "$mac" ] || exit 0

case $choice in
    ●*) action=disconnect ;;
    *) action=connect ;;
esac

# bluetoothctl hangs on a sleeping device -> timeout, then read the real state
id=$(notify-send -p "$name: ${action}ing…")
timeout 20 bluetoothctl "$action" "$mac" </dev/null
if bluetoothctl info "$mac" | grep -q "Connected: yes"; then state=connected; else state=disconnected; fi

if [ "$state" = "${action}ed" ]; then
    notify-send -r "$id" "$name: $state"
else
    notify-send -r "$id" -u critical "$name: $action failed" \
        "off or asleep? wake it: bluez keeps trying in the background"
fi
