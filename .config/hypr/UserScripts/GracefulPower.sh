#!/usr/bin/env bash
# Close apps that need a clean exit (OBS) before poweroff/reboot/logout.
# Usage: GracefulPower.sh poweroff|reboot|logout
if pgrep -x obs >/dev/null; then
    pkill -TERM -x obs
    for _ in $(seq 50); do pgrep -x obs >/dev/null || break; sleep 0.2; done
fi
case "$1" in
    poweroff) systemctl poweroff ;;
    reboot)   systemctl reboot ;;
    logout)   loginctl kill-session "$XDG_SESSION_ID" ;;
esac
