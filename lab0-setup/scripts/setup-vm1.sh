#!/usr/bin/env bash
# Lab 0 — VM1 (ns1.team10.bct.lab) Automated Setup Script
# Run inside VM1 (Ubuntu Server 26.04 LTS / 24.04 LTS) as a sudo-enabled user.
set -euo pipefail

TEAM="${TEAM:-team10}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NETPLAN_SRC="${SCRIPT_DIR}/../configs/vm1-01-lab.yaml"

echo "=== [1/5] Setting hostname to ns1.${TEAM}.bct.lab ==="
sudo hostnamectl set-hostname "ns1.${TEAM}.bct.lab"

echo "=== [2/5] Installing Netplan configuration (/etc/netplan/01-lab.yaml) ==="
sed "s/team10/${TEAM}/g" "${NETPLAN_SRC}" | sudo tee /etc/netplan/01-lab.yaml >/dev/null
sudo chmod 600 /etc/netplan/01-lab.yaml
echo "Running 'sudo netplan try' — press Enter to confirm if connectivity remains intact..."
sudo netplan try

echo "=== [3/5] Updating system and installing base packages ==="
sudo apt update && sudo apt full-upgrade -y
sudo apt install -y git curl bind9-dnsutils net-tools ufw tree ca-certificates

echo "=== [4/5] Installing Docker Engine and Docker Compose v2 plugin ==="
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "${VERSION_CODENAME}") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list >/dev/null
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo usermod -aG docker "${USER}"

echo "=== [5/5] Enabling UFW firewall (allowing OpenSSH first) ==="
sudo ufw allow OpenSSH
sudo ufw --force enable
sudo ufw status verbose

echo ""
echo "VM1 setup complete! Log out and log back in (or run 'newgrp docker') before running 'docker run --rm hello-world'."
