#!/usr/bin/env bash
# Lab 0 — Verification Script (Section 0.2)
# Prints `hostnamectl --static; date` first so terminal screenshots satisfy the Lab Rules.
set -euo pipefail

echo "============================================================"
echo " Proof of Work Header (keep visible in all screenshots)"
echo "============================================================"
hostnamectl --static
date

echo ""
echo "=== 1. Network Interfaces & Addresses (ip -br a) ==="
ip -br a

echo ""
echo "=== 2. Internet Connectivity via NAT (ping ubuntu.com) ==="
ping -c2 ubuntu.com || echo "[WARN] Could not reach ubuntu.com"

echo ""
echo "=== 3. Inter-VM Connectivity (ping peer VM) ==="
CURRENT_HOST="$(hostnamectl --static)"
if [[ "${CURRENT_HOST}" == ns1* ]]; then
  ping -c2 192.168.56.11 || echo "[WARN] Could not reach VM2 (192.168.56.11)"
else
  ping -c2 192.168.56.10 || echo "[WARN] Could not reach VM1 (192.168.56.10)"
fi

echo ""
echo "=== 4. Docker & Compose v2 ==="
if command -v docker >/dev/null 2>&1; then
  docker compose version
  docker run --rm hello-world | head -n 5
else
  echo "[INFO] Docker not installed on this VM (only required on VM1)."
fi

echo ""
echo "=== 5. UFW Firewall Status ==="
sudo ufw status verbose
