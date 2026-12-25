#!/usr/bin/env bash
# Quick check of a Linux machine: system, disk, memory and network.
# Read-only: does not change any settings.
#
# Usage:
#   ./diagnostics.sh                # tests the internet with www.debian.org
#   ./diagnostics.sh server.local   # tests with another host

target="${1:-www.debian.org}"
failures=0

ok()    { printf '[ OK  ] %s: %s\n' "$1" "$2"; }
fail() { printf '[FAIL ] %s: %s\n        Check: %s\n' "$1" "$2" "$3"; failures=$((failures + 1)); }

printf '\nDiagnostics - %s - %s\n\n' "$(hostname)" "$(date '+%Y-%m-%d %H:%M')"

# Sistema
if [ -r /etc/os-release ]; then
  . /etc/os-release
  printf 'System  : %s\n' "${PRETTY_NAME:-unknown}"
fi
printf 'Kernel  : %s\n' "$(uname -r)"
printf 'Uptime  : %s\n\n' "$(uptime -p 2>/dev/null || uptime)"

# Disk: any partition at 90% or more.
# Skips read-only images (AppImage, snap, ISO), which always show 100%.
full=$(df -PT -x tmpfs -x devtmpfs -x efivarfs -x squashfs -x iso9660 -x udf 2>/dev/null |
  awk 'NR > 1 && $2 !~ /^fuse\..*AppImage$/ && $7 !~ /^\/tmp\/\.mount_/ && $6 + 0 >= 90 { printf "%s (%s) ", $7, $6 }')
if [ -n "$full" ]; then
  fail "Disk" "partitions at 90% or more: $full" "logs in /var/log, package cache and large files (du -xh / | sort -h | tail)"
else
  ok "Disk" "no partition at 90% or more"
fi

# Available memory
if [ -r /proc/meminfo ]; then
  total=$(awk '/^MemTotal:/ { print $2 }' /proc/meminfo)
  avail=$(awk '/^MemAvailable:/ { print $2 }' /proc/meminfo)
  if [ -n "$total" ] && [ -n "$avail" ]; then
    pct=$((avail * 100 / total))
    if [ "$pct" -lt 10 ]; then
      fail "Memory" "only ${pct}% available" "top processes: ps aux --sort=-%mem | head"
    else
      ok "Memory" "${pct}% available"
    fi
  fi
fi

# Network: gateway, DNS and internet, from the inside out
gateway=$(ip route 2>/dev/null | awk '/^default/ { print $3; exit }')
if [ -z "$gateway" ]; then
  fail "Gateway" "no default route" "cable or Wi-Fi connected; interface settings (ip addr)"
elif ping -c 2 -W 2 "$gateway" > /dev/null 2>&1; then
  ok "Gateway" "$gateway responds"
else
  fail "Gateway" "$gateway does not answer ping" "router is on; cable; other machines on the same network"
fi

if getent hosts "$target" > /dev/null 2>&1; then
  ok "DNS" "$target resolves"
  if command -v curl > /dev/null 2>&1; then
    if curl -sS -o /dev/null --max-time 8 "https://$target" 2>/dev/null; then
      ok "Internet" "HTTPS connection to $target works"
    else
      fail "Internet" "no HTTPS connection to $target" "firewall, proxy or provider link"
    fi
  fi
else
  fail "DNS" "could not resolve $target" "servers in /etc/resolv.conf"
fi

printf '\n'
if [ "$failures" -gt 0 ]; then
  printf 'Result: %s failure(s). Start with the first one listed.\n' "$failures"
  exit 1
fi
printf 'Result: no problems found.\n'
