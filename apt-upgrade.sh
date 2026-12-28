#!/bin/sh
set -eu

export DEBIAN_FRONTEND=noninteractive
export APT_LISTCHANGES_FRONTEND=none
export NEEDRESTART_MODE=a

case "${REBOOT_AFTER_UPGRADE:-false}" in
    true|false) ;;
    *) echo 'REBOOT_AFTER_UPGRADE must be true or false.' >&2; exit 2 ;;
esac

apt-get -o DPkg::Lock::Timeout=600 update
apt-get -o DPkg::Lock::Timeout=600 \
    -o Dpkg::Options::=--force-confold \
    --with-new-pkgs -y upgrade

if [ -e /run/reboot-required ]; then
    echo 'APT finished; a reboot is required to activate all updates.'
fi

if [ "${REBOOT_AFTER_UPGRADE:-false}" = true ]; then
    echo 'APT finished; rebooting the system as configured.'
    systemctl reboot
fi
