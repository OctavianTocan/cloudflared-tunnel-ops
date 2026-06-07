#!/usr/bin/env bash
set -euo pipefail

# Usage:
#   check-cloudflared-surface.sh <hostname> <origin-url> [tunnel-name]
#
# Prints a concise, non-secret status report for a Cloudflared tunnel setup.

if [[ $# -lt 2 || $# -gt 3 ]]; then
  echo "usage: $0 <hostname> <origin-url> [tunnel-name]" >&2
  exit 1
fi

hostname="$1"
origin_url="$2"
tunnel_name="${3:-}"

echo "cloudflared_version=$(cloudflared --version 2>/dev/null || echo missing)"
echo "cloudflared_active=$(systemctl is-active cloudflared 2>/dev/null || true)"
echo "cloudflared_enabled=$(systemctl is-enabled cloudflared 2>/dev/null || true)"

echo "origin_head_status=$(curl -k -sS -o /dev/null -w '%{http_code}' -I "$origin_url" || true)"
echo "hostname_head_status=$(curl -k -sS -o /dev/null -w '%{http_code}' -I "https://$hostname" || true)"

echo "listeners_begin"
ss -H -ltnp 2>/dev/null | grep -E 'cloudflared|127\.0\.0\.1|:80|:443' || true
echo "listeners_end"

if [[ -n "$tunnel_name" ]]; then
  echo "tunnel_info_begin"
  cloudflared tunnel info "$tunnel_name" 2>/dev/null || true
  echo "tunnel_info_end"
fi
