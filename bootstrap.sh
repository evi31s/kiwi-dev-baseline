#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
[[ $EUID -ne 0 ]] || { echo 'Run as the regular user, not root.' >&2; exit 1; }
. /etc/os-release
[[ $ID == debian && $VERSION_ID == 13 ]] || { echo 'Debian 13 required.' >&2; exit 1; }
sudo apt-get update
sudo apt-get install -y ansible-core python3 sudo
cd ansible
ansible-playbook bootstrap.yml -K
