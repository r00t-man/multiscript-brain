#!/usr/bin/env bash
# Prepare a fresh Ubuntu server for MultiScript:
#  - full system upgrade
#  - standard network/diagnostic tools
#  - unattended security updates, enabled non-interactively
#
# Run as root:  sudo bash prepare-ubuntu.sh
set -euo pipefail

if [ "$(id -u)" != "0" ]; then
    echo "Запустите от root: sudo bash prepare-ubuntu.sh" >&2
    exit 1
fi
if ! command -v apt-get >/dev/null 2>&1; then
    echo "Скрипт рассчитан на Debian/Ubuntu (нужен apt-get)." >&2
    exit 1
fi

# No debconf/needrestart dialogs during apt/dpkg operations.
export DEBIAN_FRONTEND=noninteractive
export NEEDRESTART_MODE=a

# Answer "yes" to the unattended-upgrades security-updates question in advance.
debconf-set-selections <<'EOF'
unattended-upgrades unattended-upgrades/enable_auto_updates boolean true
EOF

APT_OPTS=(-y -o 'Dpkg::Options::=--force-confdef' -o 'Dpkg::Options::=--force-confold')

echo "▸ apt update"
apt-get update

echo "▸ apt full-upgrade"
apt-get "${APT_OPTS[@]}" full-upgrade

echo "▸ apt autoremove / autoclean"
apt-get -y autoremove
apt-get -y autoclean

echo "▸ стандартные сетевые и диагностические утилиты"
apt-get "${APT_OPTS[@]}" install \
    unattended-upgrades needrestart \
    curl wget ca-certificates gnupg lsb-release \
    git nano mc vim htop tmux screen jq unzip \
    lsof dos2unix \
    openssl rsync socat \
    dnsutils mtr-tiny ncdu whois \
    logrotate cron \
    nftables

echo "▸ включаю автообновления безопасности (без диалога)"
dpkg-reconfigure -plow unattended-upgrades

echo
echo "Готово: система обновлена, утилиты установлены, автообновления безопасности включены."
if [ -f /var/run/reboot-required ]; then
    echo "Требуется перезагрузка (обновилось ядро или системные библиотеки): reboot"
fi
