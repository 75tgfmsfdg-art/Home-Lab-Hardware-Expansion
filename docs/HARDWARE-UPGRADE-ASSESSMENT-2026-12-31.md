# Armadillo and Intel NUC hardware upgrade assessment

**Assessment date:** 2026-12-31
**Status:** Preliminary procurement plan; NUC live inspection still required.
**Scope:** Hardware inventory, maximum supported upgrades, recommended parts, and purchase gates. No hardware was changed and nothing was purchased.

## Executive summary

- **Armadillo (Dell Latitude E6530):** already at its documented 16 GB RAM ceiling (2 Ã— 8 GB DDR3-1600). Its 320 GB 7200 RPM HGST hard drive is the clearest performance upgrade target. Procure a 1 TB or 2 TB 2.5-inch SATA SSD; no additional RAM is needed.
- **Intel NUC:** exact model is NUC8i7HNKQC with a soldered Core i7-8705G. The CPU is not upgradeable. Intel supports up to 32 GB DDR4-2400 across two SO-DIMM sockets and two M.2 storage connectors. The live 2026-12-31 audit confirms 24 GB RAM (16 GB + 8 GB Kingston DDR4-2400) and one 256 GB Intel NVMe SSD reporting Healthy. The second M.2 connector's physical occupancy remains unverified.
- **NUC RAM:** 24 GB is confirmed (one 16 GB and one 8 GB Kingston module, both DDR4-2400). A matched 2 x 16 GB kit reaches the 32 GB maximum; this is optional unless workloads show memory pressure.
- **NUC storage:** one 256 GB Intel NVMe is detected and reports Healthy. Confirm the second M.2 connector physically before ordering another SSD.

## 1. Armadillo â€” Dell Latitude E6530

### Verified live inventory (2026-12-31)

| Component | Verified state |
|---|---|
| Model | Dell Latitude E6530 |
| Motherboard | Dell 0Y9WKM |
| BIOS | A22 |
| CPU | Intel Core i5-3230M, 2 cores / 4 threads, 2.60 GHz |
| RAM | 16 GB: 2 Ã— 8 GB Hynix HMT41GS6BFR8A-PB |
| RAM speed/type | DDR3-1600, 204-pin SO-DIMM |
| Storage | HGST HTS725032A7E630, 320 GB, 7200 RPM HDD |
| Windows disk status | Status OK; Storage Spaces reports Healthy |
| SMART | Not verified; smartctl returned access denied under the current non-elevated session |
| Graphics | Intel HD Graphics 4000 |
| Wi-Fi | Intel Centrino Ultimate-N 6300 AGN, 2.4/5 GHz 802.11n |
| Battery | Status OK; 96% reported charge. Design/full-charge capacity unavailable, so battery health is not established. |

### Maximums and recommended upgrades

**Memory:** Dell documents two SO-DIMM slots and a 16 GB maximum (2 Ã— 8 GB DDR3-1600). The installed system already has 16 GB. **Procurement: none.**

**Storage:** Replace the 320 GB HDD with a 2.5-inch SATA III SSD. Dell support documentation confirms the E6530 bay accepts both 7 mm and 9.5 mm drive heights. Recommended capacity: **1 TB** for best value, or **2 TB** if local NAS/cache workloads justify the extra capacity. Keep the original HDD untouched until the SSD clone/restore and boot checks pass.

**CPU:** Dell's published E6530 configurations include 3rd-generation Core i7 options, including quad-core models. A higher-TDP 45 W quad-core may increase heat and fan load versus the installed 35 W i5-3230M. Treat CPU replacement as an experimental, low-return optionâ€”not a procurement recommendationâ€”until exact board/BIOS support, cooling capacity, and a tested compatible CPU are confirmed.

**Wireless:** The installed 802.11n adapter is older. Prefer wired Gigabit Ethernet for server/network duties. An 802.11ac adapter is optional and should not be purchased until half-mini-PCIe fit, antenna count, BIOS compatibility, and Windows 11 driver support are checked.

### Armadillo procurement

1. **Recommended:** 1 TB 2.5-inch SATA III SSD (7 mm or 9.5 mm height; reputable manufacturer; new, with warranty).
2. **Optional:** 2 TB SATA SSD instead of 1 TB if capacity is a priority.
3. **Do not buy:** RAM; the 16 GB maximum is already installed.
4. **Do not buy yet:** CPU or Wi-Fi card; expected benefit is lower and compatibility/thermal/driver risk is higher.

## 2. Intel NUC â€” NUC8i7HNKQC

### Verified inventory and unresolved fields

| Component | Current evidence |
|---|---|
| Model | Intel NUC8i7HNKQC (Hades Canyon / NUC8i7HNB board) |
| CPU | Intel Core i7-8705G, 4 cores / 8 threads; soldered-down |
| RAM installed | **24 GB confirmed live (2026-12-31):** Kingston 16 GB (ChannelA-DIMM0, part 9905663-030.A00G) + Kingston 8 GB (ChannelB-DIMM0, part 9905624-033.A00G), both DDR4-2400. |
| RAM maximum | 32 GB DDR4-2400, two 260-pin SO-DIMM slots, non-ECC |
| Memory voltage | Intel guide specifies 1.2 V low-voltage memory; use a matched JEDEC kit |
| Storage installed | INTEL SSDPEKKW256G8, 256 GB NVMe; Windows reports Healthy / Online. |
| Storage expansion | Two M.2 M-key connectors; supports M.2 2242/2280 SATA or PCIe Gen 3 x4 NVMe |
| Actual M.2 slot occupancy | One internal NVMe disk is detected. Physical occupancy of the second M.2 connector remains unverified; inspect before buying. |
| CPU upgrade | Not possible; processor is soldered down. |

### Maximums and recommended upgrades

**Memory:** Maximum is **32 GB (2 x 16 GB) DDR4-2400, 260-pin SO-DIMM, 1.2 V, non-ECC**. The installed 16 GB + 8 GB configuration is confirmed. A matched 2 x 16 GB kit would reach the platform maximum, but it is an optional capacity/dual-channel optimization, not an urgent purchase unless workloads show memory pressure.

**Storage:** The platform supports two M.2 connectors and PCIe Gen 3 x4 NVMe. The existing 256 GB Intel SSD was reported healthy. Prefer adding a **1 TB or 2 TB M.2 2280 PCIe Gen 3 x4 NVMe SSD** in the free connector, if confirmed free, rather than replacing the existing drive. A compatible SATA M.2 module is also supported, but NVMe is preferred for the expansion slot.

**CPU/GPU:** The i7-8705G and Radeon RX Vega M GL platform are not field-upgradeable as CPU/GPU modules. Do not procure a replacement CPU or GPU.

### NUC procurement

1. **Optional:** 32 GB (2 x 16 GB) DDR4-2400 1.2 V non-ECC SO-DIMM kit; 24 GB is installed now, so upgrade only if workload measurements justify the extra 8 GB and matched modules.
2. **Conditional:** 1 TB or 2 TB M.2 2280 NVMe PCIe Gen 3 x4 SSD, only after confirming an unused compatible M.2 connector.
3. **Do not buy:** CPU or GPU.
4. **Do not replace:** the healthy 256 GB Intel SSD unless a later health check or capacity requirement justifies it.

## 3. Procurement order

| Priority | Device | Part | Decision |
|---|---|---|---|
| 1 | Armadillo | 1 TB 2.5-inch SATA III SSD | Recommended; confirm SMART/backup and cloning plan first |
| 2 | NUC | 32 GB (2 x 16 GB) DDR4-2400 SO-DIMM kit | Optional; 24 GB installed, upgrade if workload warrants |
| 3 | NUC | 1â€“2 TB M.2 2280 NVMe PCIe 3.0 x4 SSD | Conditional on live slot inventory |
| Defer | Armadillo | CPU / Wi-Fi replacement | Low priority; compatibility and thermal/driver validation required |
| No purchase | Armadillo | RAM | Already at 16 GB maximum |
| No purchase | NUC | CPU / GPU | Soldered-down platform |

## 4. Required checks before ordering or installing

### Armadillo
- Obtain elevated, read-only SMART data for the HGST drive; Windows' generic Healthy/OK status is not a full SMART assessment.
- Verify a current, restorable backup of the 320 GB HDD.
- Check the exact SSD model, warranty, SATA interface, and physical height.
- Clone to the SSD, verify boot and data, then retain the original HDD as rollback until acceptance.

### NUC
- Live RAM audit completed: 24 GB across two Kingston SO-DIMMs, both 2400 MT/s.
- Live disk audit completed: 256 GB INTEL SSDPEKKW256G8 NVMe, Windows HealthStatus Healthy / OperationalStatus OK. Physical occupancy of the second M.2 connector still needs inspection.
- Confirm the 256 GB Intel SSD's current health and free space.
- Order only the missing capacity; preserve Windows 11 X-Lite and all existing data.
- No BIOS update, OS reinstall, repartition, or destructive operation is included in this hardware assessment.

## 5. References

- Dell Latitude E6530 Owner's Manual â€” technical specifications, memory slots and 16 GB maximum: https://dl.dell.com/manuals/all-products/esuprt_laptop/esuprt_latitude_laptop/latitude-e6530_owner%27s%20manual_en-us.pdf
- Dell Latitude E6530 specification sheet â€” processor and storage configurations: https://oemdrivers.com/sites/default/files/2020-07/dell_latitude_e6530_spec_sheet.pdf
- Dell support community â€” E6530 2.5-inch bay accepts 7 mm and 9.5 mm drives: https://www.dell.com/community/en/conversations/locked-topics-laptops-general/e6530-hard-drive-height/647f3657f4ccf8a8ded02152
- Intel NUC8i7HNKQC Product Brief â€” i7-8705G, 32 GB memory ceiling, M.2 support: https://www.intel.com/content/dam/www/public/us/en/documents/product-briefs/nuc8i7hnkqc-product-brief.pdf
- Intel NUC8i7HNK Technical Product Specification â€” soldered CPU, SO-DIMM and M.2 interfaces: https://www.intel.com/content/dam/support/us/en/documents/mini-pcs/nuc-kits/NUC8i7HNK_TechProdSpec.pdf
- Intel NUC8i7HNKQC User Guide â€” DDR4-2400, 1.2 V, non-ECC memory and installation procedure: https://www.intel.com/content/dam/support/us/en/documents/mini-pcs/mini-pcs/NUC8i7HNKQC-and-NUC8i7HVKVA-User-Guide.pdf

---
**Change record:** Read-only hardware assessment. No parts purchased, no firmware/BIOS/OS changes, no disk changes, and no configuration changes.
