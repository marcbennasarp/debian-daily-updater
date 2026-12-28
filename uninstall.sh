#!/bin/sh
set -eu

if [ "$(id -u)" -ne 0 ]; then
    echo 'Run uninstall.sh as root.' >&2
    exit 1
fi

state_dir=/var/lib/debian-daily-apt-upgrade
if systemctl is-active --quiet debian-daily-apt-upgrade.service; then
    echo 'An APT upgrade is running. Wait for it to finish before uninstalling.' >&2
    exit 1
fi

if [ ! -f /etc/systemd/system/debian-daily-apt-upgrade.timer ] &&
   [ ! -f /etc/systemd/system/debian-daily-apt-upgrade.service ]; then
    echo 'The daily APT upgrade timer is not installed.'
    exit 0
fi

systemctl disable --now debian-daily-apt-upgrade.timer || true
rm -f -- /etc/systemd/system/debian-daily-apt-upgrade.timer.d/override.conf
rmdir /etc/systemd/system/debian-daily-apt-upgrade.timer.d 2>/dev/null || true
rm -f -- /etc/systemd/system/debian-daily-apt-upgrade.timer \
    /etc/systemd/system/debian-daily-apt-upgrade.service \
    /usr/local/sbin/debian-daily-apt-upgrade
systemctl daemon-reload

for unit in apt-daily.timer apt-daily-upgrade.timer; do
    if [ -f "$state_dir/$unit.state" ] &&
       [ "$(cat "$state_dir/$unit.state")" = enabled ]; then
        systemctl enable --now "$unit"
    fi
done

rm -f -- "$state_dir/apt-daily.timer.state" "$state_dir/apt-daily-upgrade.timer.state"
rmdir "$state_dir" 2>/dev/null || true
echo 'Daily APT upgrade timer removed; previous APT timer states restored.'
