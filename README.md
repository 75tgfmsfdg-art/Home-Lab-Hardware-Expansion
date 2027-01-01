# Home Lab Hardware Expansion

Portable project notes and a read-only Linksys audit utility for documenting a small home lab. The working plan treats the Netgear R6080 as the known-good production gateway and the Linksys E2500 v3 as an isolated test device only until its exact stock firmware and recovery path are verified. No firmware images, driver packages, router backups, personal network reports, or vault data are included.

## Repository contents

- `tools/Linksys-E2500-Audit-Kit/`: read-only Windows host and OpenWrt shell inventory tools. The Windows tool reports the computer's network configuration, so inspect and redact its generated report before sharing it.
- `docs/ROUTER-QUALIFICATION.md`: E2500 v3 support limits and pre-flash gates.
- `docs/BLUETOOTH-ADAPTER.md`: safe driver validation and pairing workflow.
- `docs/PORTABLE-ENCRYPTED-STORAGE.md`: generic encrypted portable-disk setup and recovery-key handling.

## Start here

Use the Linksys audit kit only on hardware you own or administer. Connect through a LAN port, keep the WAN port disconnected during discovery, and do not bridge two routers that use the same LAN subnet. The utility does not authenticate or change device settings. Its output may contain local addresses and computer identifiers; keep the report private until reviewed.

## License

Original scripts and documentation in this repository are MIT licensed. Upstream firmware, operating-system tools, and driver packages retain their own licenses and are linked rather than redistributed.

## Project updates

Routine verified updates follow the [shared project publishing and improvement policy](https://github.com/75tgfmsfdg-art/Persona-Independent-AI/blob/main/docs/PROJECT-PUBLISHING-POLICY.md).


## Hardware upgrade assessment

- `docs/HARDWARE-UPGRADE-ASSESSMENT-2026-12-31.md`: live Armadillo inventory, Intel NUC platform limits, conditional upgrade options, procurement order, and pre-install verification gates. NUC memory and M.2 occupancy remain unverified until the NUC is online.
