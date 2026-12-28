#!/bin/sh
set -eu

if [ "$(id -u)" -ne 0 ]; then
    echo 'Run install.sh as root.' >&2
    exit 1
fi

source_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
state_dir=/var/lib/debian-daily-apt-upgrade
install -d -m 755 "$state_dir"

for unit in apt-daily.timer apt-daily-upgrade.timer; do
    if [ ! -f "$state_dir/$unit.state" ]; then
        systemctl is-enabled "$unit" > "$state_dir/$unit.state" || true
    fi
done

install -m 755 "$source_dir/apt-upgrade.sh" /usr/local/sbin/debian-daily-apt-upgrade
if [ ! -e /etc/default/debian-daily-apt-upgrade ]; then
    install -m 644 "$source_dir/reboot.conf.example" /etc/default/debian-daily-apt-upgrade
fi
install -m 644 "$source_dir/debian-daily-apt-upgrade.service" /etc/systemd/system/debian-daily-apt-upgrade.service
install -m 644 "$source_dir/debian-daily-apt-upgrade.timer" /etc/systemd/system/debian-daily-apt-upgrade.timer
systemctl daemon-reload
systemctl enable --now debian-daily-apt-upgrade.timer

for unit in apt-daily.timer apt-daily-upgrade.timer; do
    if [ "$(cat "$state_dir/$unit.state")" = enabled ]; then
        systemctl disable --now "$unit"
    fi
done

systemctl list-timers --all debian-daily-apt-upgrade.timer --no-pager
