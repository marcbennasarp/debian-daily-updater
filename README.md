# Daily APT updates for Debian

This folder installs a systemd timer that runs `apt-get update` and `apt-get upgrade --with-new-pkgs -y` every day at **04:00 in the system's local time zone**. It works independently of any application hosted on the machine.

## Requirements

- Debian with systemd and APT.
- Root access to install, reschedule, or uninstall the system service.

The scripts run noninteractively, keep existing package configuration files when dpkg asks, and allow newly required dependencies. They do not perform a distribution release upgrade or remove packages. Automatic reboot is enabled by default. Package upgrades may restart services even when automatic reboot is disabled.

## Install

Review the scripts, copy this folder to the Debian machine, then run as root:

```sh
/path/to/debian-daily-apt-updates/install.sh
```

The installer saves the enabled state of `apt-daily.timer` and `apt-daily-upgrade.timer`, installs the new timer, and disables those timers if they were enabled to prevent overlapping APT runs. The first automatic run is the next 04:00; installation does not start an upgrade.

## Configure automatic reboot

Edit `/etc/default/debian-daily-apt-upgrade` after installation:

```sh
REBOOT_AFTER_UPGRADE=true
```

`true` is the default. Use `false` to disable automatic reboot. With `true`, the machine reboots after **every successful daily APT run**, including days with no package changes. A failed update does not trigger a reboot. The service reads this file on each run, so no timer restart is needed. The installer preserves an existing configuration file, and the uninstaller leaves it in place for a future reinstall.

## Change the time

Run as root, using 24-hour local time:

```sh
/path/to/debian-daily-apt-updates/change-time.sh 05:30
```

The new schedule takes effect immediately. The script changes the timer, not the upgrade service, and does not start an upgrade. To inspect the time zone, run `timedatectl show -p Timezone`.

## Check status

```sh
systemctl list-timers --all debian-daily-apt-upgrade.timer
journalctl -u debian-daily-apt-upgrade.service -n 100 --no-pager
test -e /run/reboot-required && echo 'Reboot required'
```

## Uninstall

Run as root:

```sh
/path/to/debian-daily-apt-updates/uninstall.sh
```

The uninstaller refuses to interrupt an upgrade in progress. It removes the custom timer and service, then restores the previous enabled state of Debian's APT timers. It preserves `/etc/default/debian-daily-apt-upgrade`.
