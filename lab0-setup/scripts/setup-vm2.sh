#!/usr/bin/env bash
# Lab 0 — VM2 (ns2.teamXX.bct.lab) Post-Clone Setup Script
# Run inside VM2 immediately after full-cloning VM1 (with new MAC addresses).
set -euo pipefail

TEAM="${TEAM:-teamXX}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NETPLAN_SRC="${SCRIPT_DIR}/../configs/vm2-01-lab.yaml"

echo "=== [1/4] Setting hostname to ns2.${TEAM}.bct.lab ==="
sudo hostnamectl set-hostname "ns2.${TEAM}.bct.lab"

echo "=== [2/4] Updating Netplan configuration (/etc/netplan/01-lab.yaml) ==="
sed "s/teamXX/${TEAM}/g" "${NETPLAN_SRC}" | sudo tee /etc/netplan/01-lab.yaml >/dev/null
sudo chmod 600 /etc/netplan/01-lab.yaml
echo "Running 'sudo netplan try' — press Enter to confirm..."
sudo netplan try

echo "=== [3/4] Resetting machine-id so VM1 and VM2 have distinct identities ==="
sudo rm -f /etc/machine-id
sudo systemd-machine-id-setup

echo "=== [4/4] Regenerating SSH host keys ==="
sudo rm -f /etc/ssh/ssh_host_*
sudo dpkg-reconfigure -f noninteractive openssh-server
sudo systemctl restart ssh

echo ""
echo "VM2 post-clone setup complete! Verify with: ip -br a && hostnamectl --static"
