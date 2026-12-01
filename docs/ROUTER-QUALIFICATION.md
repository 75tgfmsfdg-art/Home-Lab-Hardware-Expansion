# Router qualification and safe roles

## Netgear R6080 production gateway

Keep the R6080 as the production router while it provides the required network, VPN, firewall, and client-routing behavior. Create and inspect a protected backup before firmware or configuration changes. Use its existing project repository for current recovery and remote-management procedures: [OpenWRT-RouterR6080](https://github.com/75tgfmsfdg-art/OpenWRT-RouterR6080).

## Linksys E2500 v3

The E2500 v3 is a distinct hardware target. OpenWrt's device page is marked incomplete and warns that the Broadcom dual-band Wi-Fi is unsupported. Ethernet ports are 10/100, so this unit is not a speed upgrade for a faster gateway. Do not flash it until you have:

1. Read the hardware revision from the label and recorded the stock firmware version from the live status page.
2. Obtained a stock firmware package matching the exact revision/region and verified its source/hash/signature where available.
3. Confirmed a recovery method that works for that exact hardware. A page's generic TFTP instructions are not proof of a working recovery route.
4. Backed up configuration and planned a physically isolated test with a non-overlapping subnet.

No image in this repository is flashable firmware. Check the official live sources immediately before using the device:

- [OpenWrt E2500 v3 device page](https://openwrt.org/toh/linksys/e2500_v3)
- [OpenWrt Firmware Selector](https://firmware-selector.openwrt.org/)
- [Linksys E-Series user guide](https://downloads.linksys.com/downloads/userguide/E-seriesUserGuide.pdf)

## Topology

For initial tests, connect a computer to a LAN port only, leave the WAN port disconnected, and avoid connecting overlapping DHCP servers or same-subnet routers together. Record the physical port map and gateway before connecting the test unit to a production network.
