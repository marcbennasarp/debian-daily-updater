#!/bin/sh
set -eu

export DEBIAN_FRONTEND=noninteractive
export APT_LISTCHANGES_FRONTEND=none
export NEEDRESTART_MODE=a

apt-get -o DPkg::Lock::Timeout=600 update
apt-get -o DPkg::Lock::Timeout=600 \
    -o Dpkg::Options::=--force-confold \
    --with-new-pkgs -y upgrade

if [ -e /run/reboot-required ]; then
    echo 'APT finished; a reboot is required to activate all updates.'
fi
