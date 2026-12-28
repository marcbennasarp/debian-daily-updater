#!/bin/sh
set -eu

if [ "$(id -u)" -ne 0 ]; then
    echo 'Run change-time.sh as root.' >&2
    exit 1
fi
if [ "$#" -ne 1 ]; then
    echo "Usage: $0 HH:MM (24-hour system local time)" >&2
    exit 2
fi

schedule_time=$1
case "$schedule_time" in
    [0-2][0-9]:[0-5][0-9]) ;;
    *) echo 'Time must have the form HH:MM, from 00:00 to 23:59.' >&2; exit 2 ;;
esac
hour=${schedule_time%:*}
if [ "$hour" -gt 23 ]; then
    echo 'Hour must be between 00 and 23.' >&2
    exit 2
fi
if [ ! -f /etc/systemd/system/debian-daily-apt-upgrade.timer ]; then
    echo 'Install the daily APT upgrade timer first.' >&2
    exit 1
fi

systemd-analyze calendar "*-*-* $schedule_time:00" >/dev/null
unit_dir=/etc/systemd/system/debian-daily-apt-upgrade.timer.d
install -d -m 755 "$unit_dir"
temp_file=$(mktemp "$unit_dir/.override.XXXXXX")
trap 'rm -f -- "$temp_file"' EXIT HUP INT TERM
printf '[Timer]\nOnCalendar=\nOnCalendar=*-*-* %s:00\n' "$schedule_time" > "$temp_file"
chmod 644 "$temp_file"
mv -f -- "$temp_file" "$unit_dir/override.conf"
trap - EXIT HUP INT TERM
systemctl daemon-reload
systemctl restart debian-daily-apt-upgrade.timer
systemctl list-timers --all debian-daily-apt-upgrade.timer --no-pager
