# Linksys E2500 v3 Direct-Link Audit Kit

Portable, read-only **Windows host audit kit** for Windows host computer while it is directly connected to the E2500. It records physical adapter/link/IP/DHCP/routes, probes only configured default gateways, and saves timestamped JSON and text reports on this USB.

## Important limits

- The E2500 v3 has a USB storage port. Linksys documents it for disk sharing; it does not autorun Windows programs or provide a general-purpose script runtime. Run this kit on Windows host computer from USB.
- It does not log in, change PC/router settings, scan the LAN, guess passwords, upload firmware, or enable services. It does not require administrator rights.
- `router/Collect-OpenWrtReadOnly.sh` is optional and only for manual use in an authenticated shell after the router is confirmed to run OpenWrt. It is not autorun and is not for stock Linksys firmware.
- The E2500 v3 recovery path remains unverified. Its OpenWrt device page warns of TFTP recovery problems and unsupported/unverified Wi-Fi. This audit cannot make a firmware write safe.

## Run on Windows host computer

1. Keep the E2500 Internet/WAN port disconnected. Connect one blue LAN port to Windows host computer Ethernet. Do not connect E2500 LAN to the R6080 LAN during discovery; both may use `192.168.1.1`.
2. Open this folder on D: and double-click `RUN-LINKSYS-AUDIT.cmd`, or run the command from the folder:

   ```powershell
   pwsh -NoProfile -ExecutionPolicy Bypass -File .\Invoke-LinksysAudit.ps1
   ```

   The process-scoped bypass does not change Windows policy. The script is read-only and non-elevated. It selects physical Ethernet interfaces by default, not Wi-Fi. Optional adapter filter: `-InterfaceAlias 'Ethernet'`.
3. Review the newest `output\LinksysAudit-*\audit.json` and `summary.txt`.
4. If Ethernet has no DHCP lease, the report says so. The script will not assign a static address. Record the E2500's stock IP/mode from its label or owner-accessible Linksys status page before considering a temporary address.
5. Once the admin page is reachable, record exact model/revision, MAC, stock firmware version, LAN IP, DHCP mode, Internet/WAN status, and operating mode. Never put passwords, recovery keys, Wi-Fi secrets, or session cookies in the report.

## What it collects

- Time, Windows version, computer name, and PowerShell version.
- Physical adapters' status, speed, MAC, IPv4/prefix, DHCP state, gateway, DNS, default routes, and cached neighbors.
- One ping and TCP checks for ports 80, 443, 22, 23, 8080, and 8443 on each configured default gateway.
- If HTTP(S) is reachable, an unauthenticated root request; only status, server header, and title are saved. No body, cookies, or credentials are retained.

This does not scan the LAN or internet. If the E2500 has no reachable address under Windows host computer's current configuration, discovery will require a separately approved temporary host address or router-side access.

## References

- Linksys E-Series User Guide: https://downloads.linksys.com/downloads/userguide/E-seriesUserGuide.pdf
- OpenWrt E2500 v3 device page: https://openwrt.org/toh/linksys/e2500_v3

