#!/bin/bash

DIR="$(cd "$(dirname "$0")" && pwd)"
ALARM="$DIR/alarm.mp3"

if [ ! -f "$ALARM" ]; then
    echo "ERROR: alarm.mp3 missing from $DIR"
    exit 1
fi

if [ "$(uname -s)" != "Darwin" ]; then
    echo "macOS only."
    exit 1
fi
echo ""
echo "███╗   ███╗ █████╗ ██╗  ██╗██╗███╗   ██╗"
echo "████╗ ████║██╔══██╗██║  ██║██║████╗  ██║"
echo "██╔████╔██║███████║███████║██║██╔██╗ ██║"
echo "██║╚██╔╝██║██╔══██║██╔══██║██║██║╚██╗██║"
echo "██║ ╚═╝ ██║██║  ██║██║  ██║██║██║ ╚████║"
echo "╚═╝     ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝╚═╝╚═╝  ╚═══╝"
echo ""
echo " ██████╗ █████╗ ██╗      ██████╗"
echo "██╔════╝██╔══██╗██║     ██╔════╝"
echo "██║     ███████║██║     ██║"
echo "██║     ██╔══██║██║     ██║"
echo "╚██████╗██║  ██║███████╗╚██████╗"
echo " ╚═════╝╚═╝  ╚═╝╚══════╝ ╚═════╝"
echo ""
echo "          DESMOS EXAM MONITOR"
echo ""
echo "Mahin's Calculator"
open -a Safari "https://www.desmos.com/scientific"

ALARM_PID=""

start_alarm() {
    if [ -z "$ALARM_PID" ] || ! kill -0 "$ALARM_PID" 2>/dev/null; then
        (
            while true; do
                /usr/bin/afplay "$ALARM"
            done
        ) >/dev/null 2>&1 &
        ALARM_PID=$!
    fi
}

stop_alarm() {
    if [ -n "$ALARM_PID" ]; then
        pkill -TERM -P "$ALARM_PID" 2>/dev/null || true
        kill "$ALARM_PID" 2>/dev/null || true
        wait "$ALARM_PID" 2>/dev/null || true
        ALARM_PID=""
    fi
}

cleanup() {
    stop_alarm
    kill "$VOLUME_PID" 2>/dev/null || true
    exit 0
}

trap cleanup INT TERM EXIT

sleep 3
LAST=""

(
    while true; do
        osascript -e 'set volume output volume 100' 2>/dev/null
        sleep 10
    done
) &
VOLUME_PID=$!

while true; do

    APP=$(/usr/bin/osascript -e \
    'tell application "System Events" to get name of first application process whose frontmost is true' \
    2>/dev/null || true)

    URL=""

    if [ "$APP" = "Safari" ]; then
        URL=$(/usr/bin/osascript -e \
        'tell application "Safari" to get URL of current tab of front window' \
        2>/dev/null || true)
    fi

    case "$URL" in
        https://www.desmos.com/scientific*|https://desmos.com/scientific*)
            STATE="IN_EXAM"
            ;;
        *)
            STATE="AWAY"
            ;;
    esac

    if [ "$STATE" = "AWAY" ]; then
        start_alarm
        if [ "$LAST" != "AWAY" ]; then
            echo "$(date '+%H:%M:%S') ALERT: LEFT CALCULATOR"
            LAST="AWAY"
        fi
    else
        stop_alarm
        if [ "$LAST" != "IN_EXAM" ]; then
            echo "$(date '+%H:%M:%S') Desmos active."
            LAST="IN_EXAM"
        fi
    fi

    sleep 0.5
done
