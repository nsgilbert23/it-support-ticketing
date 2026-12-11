#!/usr/bin/env bash
# Automated Tier-1/Tier-2 Linux Network & Service Triage Utility

set -euo pipefail

echo "=== LINUX NETWORK & SERVICE TRIAGE ($(date -u '+%Y-%m-%d %H:%M:%S UTC')) ==="

echo -e "\n[1] Interface Addressing (Check for APIPA 169.254.x.x)"
ip -br addr

echo -e "\n[2] Default Route & Gateway"
ip route show default || echo "WARNING: No default route configured"

echo -e "\n[3] DNS Resolver Configuration (/etc/resolv.conf)"
grep -v '^\s*#' /etc/resolv.conf | sed '/^\s*$/d' || true

echo -e "\n[4] Static Overrides (/etc/hosts)"
grep -Ev '^\s*#|^\s*$|localhost|ip6-' /etc/hosts || echo "No custom static host overrides"

echo -e "\n[5] Listening TCP Ports"
ss -tlnp

echo -e "\n[6] Failed systemd Units"
systemctl --failed --no-pager
