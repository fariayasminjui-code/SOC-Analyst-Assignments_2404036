# Week 01: Threat Intelligence — SolarWinds Orion (SUNBURST)

**Submitted By:** Faria Yasmin Jui (`fariayasminjui-code`)  
**Subject:** Software Supply Chain Threat Intelligence & ATT&CK Mapping  
**Case Study:** SolarWinds Orion / SUNBURST (`APT29` / `NOBELIUM`)

---

## Summary

This module investigates the 2020 SolarWinds Orion supply chain compromise attributed to **APT29 (NOBELIUM / Midnight Blizzard)**. It documents the incident timeline, adversary profile, technical behavior of the **SUNBURST** backdoor, **MITRE ATT&CK Enterprise v14** technique mapping, **STIX 2.1** Indicators of Compromise (IOCs), and defensive detection/remediation controls.

---

## Deliverables

- **[`Threat-Intelligence-Report-SolarWinds.md`](./Threat-Intelligence-Report-SolarWinds.md)** — Full analytical report covering executive brief, adversary profile, malware behavior, kill-chain breakdown, ATT&CK table, IOCs, and detection rules.
- **[`attack-navigator-layer.json`](./attack-navigator-layer.json)** — MITRE ATT&CK Navigator layer (v14) mapping the campaign's TTPs.
- **[`ioc-bundle-stix2.json`](./ioc-bundle-stix2.json)** — Structured STIX 2.1 bundle of file hashes, C2 domains, and IPv4 indicators.
- **[`evidence/`](./evidence/)** — Visual exports of the ATT&CK Navigator heatmap.

---

## ATT&CK Navigator Visuals

To inspect the interactive layer, load [`attack-navigator-layer.json`](./attack-navigator-layer.json) into the [MITRE ATT&CK Navigator](https://mitre-attack.github.io/attack-navigator/).

### Layer Overview (SVG)
![ATT&CK Navigator Layer SVG](./evidence/SolarWinds_SUNBURST_Attack.svg)

### Navigator Screenshot
![ATT&CK Navigator Screenshot](./evidence/mitre-attack-navigator.png)
