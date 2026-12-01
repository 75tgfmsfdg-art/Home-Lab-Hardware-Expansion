#!/bin/ash
# Optional read-only collector for a router confirmed to run OpenWrt.
# Run manually from an authenticated OpenWrt shell. Never autoruns or changes settings.
set -u

echo '=== OpenWrt board ==='
ubus call system board 2>/dev/null || cat /etc/openwrt_release 2>/dev/null || true

echo '\n=== Storage and memory ==='
df -h 2>/dev/null || true
free 2>/dev/null || head -n 8 /proc/meminfo 2>/dev/null || true

echo '\n=== Interfaces and addresses ==='
ip -br link 2>/dev/null || ip link show 2>/dev/null || true
ip -br address 2>/dev/null || ip address show 2>/dev/null || true

echo '\n=== IPv4 routes and rules ==='
ip -4 route show table all 2>/dev/null || true
ip -4 rule show 2>/dev/null || true

echo '\n=== Interface status (no keys/config files) ==='
for name in lan wan wan6; do
    ubus call "network.interface.$name" status 2>/dev/null || true
done

echo '\n=== Installed package count and USB devices ==='
if command -v apk >/dev/null 2>&1; then apk list --installed 2>/dev/null | wc -l; fi
if command -v opkg >/dev/null 2>&1; then opkg list-installed 2>/dev/null | wc -l; fi
if command -v lsusb >/dev/null 2>&1; then lsusb 2>/dev/null || true; else cat /sys/bus/usb/devices/*/product 2>/dev/null || true; fi

echo '\n=== Complete; no settings, configuration secrets, or logs were read or changed. ==='
