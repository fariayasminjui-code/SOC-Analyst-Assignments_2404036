# Threat Intelligence Analysis: SolarWinds Orion Supply Chain Compromise (SUNBURST)

**Analyst:** Faria Yasmin Jui (`fariayasminjui-code`)  
**Tracking Reference:** `SOC-W01-SOLARWINDS`  
**TLP:** `TLP:CLEAR`  
**Adversary Group:** APT29 (`NOBELIUM` / `Cozy Bear` / `UNC2452` / `Midnight Blizzard`)  
**Framework:** MITRE ATT&CK Enterprise v14 (`Campaign C0024`)

---

## Overview & Impact

The SolarWinds Orion compromise disclosed in December 2020 represents a landmark software supply chain intrusion. Adversaries infiltrated the internal build pipeline of SolarWinds and inserted a trojanized `.NET` library (`SolarWinds.Orion.Core.BusinessLayer.dll`) into signed Orion platform updates. Because the updates carried valid digital signatures from SolarWinds, roughly **18,000 customer environments**—spanning government agencies, defense contractors, and technology enterprises—installed the backdoor (**SUNBURST** / **Solorigate**) through routine patch management.

High-confidence attribution links the operation to **APT29**, assessed as operating under the Russian Foreign Intelligence Service (**SVR**). The primary mission was long-term intelligence collection rather than disruptive or financially motivated activity, enabling persistent access for roughly **6 to 9 months** prior to public exposure.

---

## Chronology of Events

1. **September 2019 — Build Environment Probe:** Operators gained initial access to SolarWinds' internal infrastructure and tested non-malicious code injection inside the Orion build process to validate stealth.
2. **February – March 2020 — Backdoor Insertion:** The **SUNBURST** implant was compiled into `SolarWinds.Orion.Core.BusinessLayer.dll`.
3. **March – June 2020 — Signed Distribution:** Compromised Orion updates (`2019.4 HF 5` through `2020.2.1`) were released via official update channels.
4. **May – November 2020 — Selective Exploitation:** Following a 12–14 day dormancy delay, SUNBURST profiled victim Active Directory domains and deployed secondary payloads (**TEARDROP**, **RAINDROP**, **Cobalt Strike**) into prioritized targets.
5. **December 8, 2020 — Initial Disclosure:** FireEye (Mandiant) reported a breach of its internal tools and identified the trojanized SolarWinds DLL.
6. **December 13, 2020 — Coordinated Advisories:** FireEye, Microsoft, and CISA (`AA20-352A` / Emergency Directive `21-01`) published indicators and emergency mitigation guidance.
7. **April 2021 — Formal Attribution:** U.S. and U.K. authorities formally attributed the campaign to the Russian SVR (**APT29**).

---

## Adversary Assessment: APT29

- **Aliases:** Cozy Bear, The Dukes, NOBELIUM, Midnight Blizzard, UNC2452, Dark Halo
- **Origin:** Russian Foreign Intelligence Service (SVR), active since at least 2008
- **Primary Targets:** Government ministries, diplomatic missions, defense industrial base, policy institutes, healthcare/vaccine research, and cloud/technology providers
- **Tradecraft Highlights:**
  - Supply chain compromises and cloud identity abuse (e.g., AD FS *Golden SAML* token forgery)
  - Custom implants across `.NET`, `C/C++`, `Go`, and `Python` (`SUNBURST`, `TEARDROP`, `WellMess`, `WellMail`)
  - Living-off-the-Land (LotL) execution and C2 traffic blended into legitimate cloud/API protocols
- **Historical Operations:** 2015–2016 DNC & Pentagon unclassified email intrusions; 2016–2017 European government targeting; 2020 COVID-19 research targeting.

---

## Malware & Technical Findings: SUNBURST

| Attribute | Observation |
| :--- | :--- |
| **Trojanized Binary** | `SolarWinds.Orion.Core.BusinessLayer.dll` (.NET Assembly) |
| **Delivery Vector** | Digitally signed SolarWinds Orion software update |
| **Primary SHA-256** | `32519b85c0b422e4656de6e6c41878e95fd95026267daab4215ee59c107d6c77` |
| **Primary C2 Domain** | `avsvmcloud[.]com` (plus `digitalcollege[.]org`, `freescanonline[.]com`) |
| **Protocols** | DNS (DGA subdomain encoding / CNAME steering) and HTTPS (OIP-mimicked traffic) |

### Key Behavioral & Evasion Mechanisms
- **Dormancy Window:** Waits **12–14 days** after installation before initiating network beacons, defeating short-lived automated sandboxes.
- **Environment & Security Checks:** Verifies Active Directory domain membership and hashes running processes, services, and drivers with **FNV-1a** to avoid AV/EDR, forensic utilities, and analysis VMs.
- **DGA Victim Profiling:** Encodes victim domain strings into `avsvmcloud[.]com` DNS queries so operators can selectively activate high-value networks.
- **Traffic Masquerading:** Mimics Orion Improvement Program (OIP) XML/JSON HTTP requests and routes C2 through major cloud providers (AWS, Azure, GCP).
- **Post-Exploitation Capabilities:** File read/write/delete, arbitrary process execution, registry state tracking, host/network reconnaissance, and encrypted staging/exfiltration.

---

## Intrusion Lifecycle (Kill Chain)

1. **Initial Access (`T1195.002`):** Compromised the Orion build server to embed SUNBURST into signed vendor releases.
2. **Execution (`T1059.001`, `T1059.003`):** `SolarWinds.BusinessLayerHost.exe` loaded the trojanized DLL; after dormancy, `OrionImprovementBusinessLayer` executed commands via PowerShell and `cmd.exe`.
3. **Persistence (`T1543.003`, `T1574.002`):** Maintained execution inside the auto-starting `SolarWinds.BusinessLayerHost` Windows service and legitimate DLL load path.
4. **Defense Evasion (`T1027`, `T1036.005`, `T1070.004`, `T1497`, `T1562.001`):** Delayed execution, FNV-1a blocklist checks, string obfuscation, OIP traffic masquerading, and artifact deletion.
5. **Discovery (`T1007`, `T1016`, `T1033`, `T1057`, `T1082`):** Collected OS details, network configuration, logged-on users, running processes, and services.
6. **Lateral Movement (`T1021.001`, `T1021.002`):** Deployed **TEARDROP** / **Cobalt Strike** on prioritized targets, moving via RDP and SMB/Admin Shares and forging SAML tokens via compromised AD FS.
7. **Collection (`T1005`, `T1039`, `T1074.001`):** Gathered local files, network share documents, and M365 cloud data into encrypted local staging archives.
8. **Command & Control (`T1071.001`, `T1573.002`, `T1568.002`) & Exfiltration (`T1041`, `T1567.002`):** Communicated over encrypted HTTPS/DGA DNS and exfiltrated staged data via C2 and cloud web services.

---

## MITRE ATT&CK® Enterprise v14 Mapping

> Interactive layer file: [`attack-navigator-layer.json`](./attack-navigator-layer.json)

| Tactic | ID | Technique | Campaign Context |
| :--- | :--- | :--- | :--- |
| Initial Access | `T1195.002` | Compromise Software Supply Chain | Injected SUNBURST into SolarWinds Orion build pipeline. |
| Execution | `T1059.001` | PowerShell | Ran post-exploitation discovery and lateral movement scripts. |
| Execution | `T1059.003` | Windows Command Shell | Executed system commands and staged payloads via `cmd.exe`. |
| Persistence | `T1543.003` | Windows Service | Ran persistently under `SolarWinds.BusinessLayerHost`. |
| Persistence | `T1574.002` | DLL Side-Loading | Loaded trojanized `SolarWinds.Orion.Core.BusinessLayer.dll`. |
| Defense Evasion | `T1027` | Obfuscated Files or Information | Used compressed strings and FNV-1a hashed blocklists. |
| Defense Evasion | `T1036.005` | Match Legitimate Name or Location | Disguised C2 traffic as Orion Improvement Program telemetry. |
| Defense Evasion | `T1070.004` | File Deletion | Removed temporary payloads and forensic traces. |
| Defense Evasion | `T1497` | Virtualization/Sandbox Evasion | Enforced 12–14 day sleep and domain-join verification. |
| Defense Evasion | `T1562.001` | Disable or Modify Tools | Checked for and evaded/disabled AV, EDR, and monitoring tools. |
| Discovery | `T1007` | System Service Discovery | Enumerated services to spot security controls. |
| Discovery | `T1016` | System Network Configuration Discovery | Collected IP, DNS, and domain settings. |
| Discovery | `T1033` | System Owner/User Discovery | Enumerated active user and domain accounts. |
| Discovery | `T1057` | Process Discovery | Checked running processes against FNV-1a hash lists. |
| Discovery | `T1082` | System Information Discovery | Gathered OS version, hostname, and domain status. |
| Lateral Movement | `T1021.001` | Remote Desktop Protocol | Used stolen credentials for interactive RDP movement. |
| Lateral Movement | `T1021.002` | SMB/Windows Admin Shares | Moved laterally and transferred payloads over SMB. |
| Collection | `T1005` | Data from Local System | Harvested local configuration files and credentials. |
| Collection | `T1039` | Data from Network Shared Drive | Collected sensitive files from internal shares. |
| Collection | `T1074.001` | Local Data Staging | Staged encrypted archives locally before exfiltration. |
| Command & Control | `T1071.001` | Web Protocols | Used HTTP/HTTPS disguised as SolarWinds API calls. |
| Command & Control | `T1573.002` | Asymmetric Cryptography | Encrypted C2 tasking and second-stage payloads. |
| Command & Control | `T1568.002` | Domain Generation Algorithms | Generated victim-encoded subdomains under `avsvmcloud[.]com`. |
| Exfiltration | `T1041` | Exfiltration Over C2 Channel | Transferred staged data over HTTPS C2 channels. |
| Exfiltration | `T1567.002` | Exfiltration to Cloud Storage | Used legitimate cloud APIs/storage for exfiltration. |

---

## Indicators of Compromise (IOCs)

> Machine-readable STIX 2.1 IOCs: [`ioc-bundle-stix2.json`](./ioc-bundle-stix2.json)

- **SHA-256 Hashes:**
  - `32519b85c0b422e4656de6e6c41878e95fd95026267daab4215ee59c107d6c77` — `SolarWinds.Orion.Core.BusinessLayer.dll` (SUNBURST)
  - `ce77d116a074dab7a22a0fd4f2c1ab475f16eec42e1ded3c0b0aa8211fe858d6` — SUNBURST / Trojanized Orion DLL variant
  - `188a5d8e5f143115f092c27636c77586673d31243a407a52748155783a9c8789` — TEARDROP dropper
- **Defanged C2 Domains:** `avsvmcloud[.]com`, `digitalcollege[.]org`, `freescanonline[.]com`, `deftsecurity[.]com`, `thedoccloud[.]com`
- **C2 IPv4 Addresses:** `13.59.205[.]66`, `54.193.127[.]66`, `54.215.192[.]52`
- **Registry Key:** `HKEY_LOCAL_MACHINE\SOFTWARE\SolarWinds\Orion\ReportWatcher`
- **File Paths:**
  - `C:\Program Files (x86)\SolarWinds\Orion\SolarWinds.Orion.Core.BusinessLayer.dll`
  - `C:\Windows\SysWOW64\netsetupsvc.dll`

---

## Detection & Defensive Recommendations

### Detection Engineering
- **DNS & Network:** Alert on DNS queries/CNAME responses to `*.avsvmcloud[.]com`, high-entropy DGA subdomains, and unexpected outbound HTTPS traffic from `SolarWinds.BusinessLayerHost.exe`.
- **Endpoint / EDR:** Flag child processes (`cmd.exe`, `powershell.exe`, `rundll32.exe`) spawned by `SolarWinds.BusinessLayerHost.exe` or `w3wp.exe`; monitor `C:\Program Files (x86)\SolarWinds\Orion\` with File Integrity Monitoring (FIM) and watch `HKLM\SOFTWARE\SolarWinds\Orion\`.
- **SIEM / Identity Logs:** Hunt Windows Event ID `7045` (new services), Event ID `4688` / Sysmon `1` (suspicious parent-child process trees), Event ID `4624`/`4625` (Logon Type 3/10 from monitoring servers), and AD FS / Azure AD SAML token anomalies.

### Containment & Remediation
1. **Isolate & Patch:** Disconnect affected SolarWinds Orion hosts immediately and upgrade to verified builds (`2020.2.1 HF 2` or newer).
2. **Credential & Certificate Reset:** Rotate service accounts, domain admin credentials, and **revoke/re-issue AD FS token-signing certificates**.
3. **Hardening:** Enforce phishing-resistant MFA, isolate IT monitoring infrastructure in dedicated management VLANs with strict egress allow-listing, and adopt SBOM/hash verification for vendor updates.

---

## References

- MITRE ATT&CK® Campaign C0024: [SolarWinds Compromise](https://attack.mitre.org/campaigns/C0024/)
- Mandiant / FireEye: [Highly Evasive Attacker Leverages SolarWinds Supply Chain](https://www.fireeye.com/blog/threat-research/2020/12/evasive-attacker-leverages-solarwinds-supply-chain-compromises-with-sunburst-backdoor.html)
- Microsoft Security: [Analyzing Solorigate, the compromised DLL file](https://www.microsoft.com/security/blog/2020/12/18/analyzing-solorigate-the-compromised-dll-file-that-started-a-sophisticated-cyberattack-and-how-microsoft-defender-helps-protect/)
- CISA Advisory AA20-352A: [Advanced Persistent Threat Compromise of Government Agencies](https://www.cisa.gov/news-events/cybersecurity-advisories/aa20-352a)
