# SOC Home Lab – Week 02

A virtualized Security Operations Center (SOC) home lab built with Oracle VirtualBox, Ubuntu Server 24.04.5 LTS, pfSense, and Wazuh v4.14.11. The lab also integrates a Windows 11 host as a monitored endpoint and uses SSH/SFTP tools for remote administration.

**Overview**

The purpose of this lab is to build a small SOC environment where server, network, and endpoint activity can be monitored centrally. It provides hands-on practice with:

- Virtual machine deployment and network configuration
- Linux server installation and administration
- Firewall and gateway setup with pfSense
- SIEM/XDR deployment using Wazuh
- Remote administration through SSH
- Secure file transfer through SFTP
- Windows endpoint agent enrollment
- Vulnerability detection, security configuration assessment, MITRE ATT&CK visibility, and compliance monitoring
  
**Lab Environment**

Hypervisor: Oracle VirtualBox
Host OS: Windows 11 Pro
System	Role	Operating system / platform	IP address
ubuntuserver	Linux server / administration node	Ubuntu Server 24.04.5 LTS	172.17.142.25/24
pfsense	Firewall and gateway	pfSense / FreeBSD	WAN: NAT; LAN: Host-Only
Wazuh v4.14.11 OVA	SIEM and XDR server	Amazon Linux 2023	172.17.142.13 (eth1), 192.168.56.101 (eth0)
host_pc1	Monitored endpoint (Agent 001)	Windows 11 Pro	172.17.142.20

**Virtual machine resources**

VM	RAM	CPU	Storage
Ubuntu Server	6071 MB	4	24.44 GB (as shown in the lab)
pfSense	5612 MB	3	45.55 GB
Wazuh OVA	8192 MB	4	50 GB


Resource allocations are the values recorded in the lab manual. Adjust them according to the available host hardware.

**Tools Used**

- Oracle VirtualBox – Runs the virtual machines.
- Ubuntu Server 24.04.5 LTS – Linux administration server.
- pfSense – Network firewall and router.
- Wazuh v4.14.11 – Central SIEM/XDR platform, including Manager, Indexer, Dashboard, and Agents.
- PuTTY – Lightweight SSH client.
- MobaXterm – Multi-session SSH terminal with an integrated SFTP browser.
- FileZilla – Graphical FTP/SFTP file transfer client.
- Windows 11 Wazuh Agent – Sends endpoint telemetry to the Wazuh server.
  
**Lab Setup Summary**
  
**1. Ubuntu Server Installation**

1. Create an Ubuntu Server 24.04.5 LTS VM in VirtualBox.
2. Configure the unattended installation with hostname ubuntuserver and user vboxuser.
3. Set the display controller to VMSVGA and video memory to 128 MB.
4. Configure the network adapter as a Bridged Adapter.
5. Boot the VM and verify its network interface:
ip a
The lab server uses 172.17.142.25.

**2. pfSense VM Preparation**

1. Download the Netgate Installer AMD64 ISO for virtual machines.
2. Create a VirtualBox VM using the BSD / FreeBSD (64-bit) profile.
3. Allocate the RAM, CPU, and dynamically allocated VDI disk listed above.
4. Configure two network adapters:
   - Adapter 1: NAT for WAN
   - Adapter 2: Host-Only for LAN
5. Boot the VM from the installer ISO.
   
**3. Remote Administration and File Transfer**
   
Install and use PuTTY, MobaXterm, and FileZilla on the Windows host.

Enable SSH on Ubuntu:
sudo systemctl start ssh
sudo systemctl enable ssh
sudo systemctl status ssh
Connect to the Ubuntu server using SSH on port 22 and address 172.17.142.25. FileZilla can use SFTP on port 22 for encrypted file transfers.

**4. Wazuh SIEM Deployment**

1. Download the official Wazuh v4.14.11 OVA and its SHA-512 checksum.
2. Import the OVA into VirtualBox.
3. Allocate the lab's recorded resources and set display memory to 128 MB with VMSVGA.
4. Boot the appliance and identify its network addresses using:
ip a
The Wazuh server's lab-facing address is 172.17.142.13.

Enable SSH on the Amazon Linux 2023-based Wazuh appliance:

sudo dnf install openssh-server -y
sudo systemctl enable --now sshd
sudo systemctl status sshd
Verify the main Wazuh services:
sudo systemctl status wazuh-indexer
sudo systemctl status wazuh-manager
sudo systemctl status wazuh-dashboard

If a service is inactive, the lab manual uses the corresponding command:

sudo systemctl start wazuh-indexer
sudo systemctl start wazuh-manager
sudo systemctl start wazuh-dashboard

**5. Accessing the Wazuh Dashboard**

Open the following address from the Windows host browser:
https://172.17.142.13
The lab uses a self-signed certificate, so a browser certificate warning may appear. The dashboard is served over HTTPS on port **443**.

**6. Windows Endpoint Integration**

1. In the Wazuh Dashboard, choose **Deploy new agent**.
2. Select the Windows MSI package.
3. Set the Wazuh server address to **172.17.142.13**.
4. Set the agent name to **host_pc1**.
5. Run the generated installation command in **Administrator PowerShell**.
6. Start the agent service:
NET START Wazuh
Confirm that host_pc1 appears in the Wazuh Dashboard and that endpoint telemetry is being received.

**Verification and Observed Results**

The lab manual records successful remote SSH access to Ubuntu and Wazuh, active Wazuh core services, dashboard access over HTTPS, and Windows agent integration.

The **host_pc1** endpoint dashboard showed the following results during the lab:

- Vulnerability Detection: 3 Critical, 21 High, 13 Medium, and 2 Low findings.
- Security Configuration Assessment: CIS Microsoft Windows 11 Enterprise Benchmark v3.0.0; 124 Passed, 349 Failed, and 9 Not Applicable checks (26% compliance score).
- MITRE ATT&CK: 1 Defense Evasion tactic event recorded for investigation.
- PCI DSS mapping: Controls mapped to requirements 2.2, 10.6.1, and 10.2.6.
These are the observations recorded at the time the lab was performed; results can differ in another environment.

**Network and Access Reference**

Service / system	Address	Port / protocol
Ubuntu SSH	172.17.142.25	TCP 22 / SSH
Wazuh SSH	172.17.142.13	TCP 22 / SSH
Wazuh Dashboard	https://172.17.142.13	TCP 443 / HTTPS
File transfer to Linux/Wazuh	Target VM address	TCP 22 / SFTP

**Learning Outcomes**

After completing this lab, a learner should be able to:
- Build and configure a multi-VM SOC lab in VirtualBox.
- Identify and verify Linux network interfaces and IP addresses.
- Explain the role of a perimeter firewall in a SOC environment.
- Administer Linux servers remotely using SSH.
- Transfer files securely using SFTP.
- Deploy and verify Wazuh Manager, Indexer, and Dashboard services.
- Enroll a Windows endpoint and review its security telemetry.
- Interpret vulnerability, configuration assessment, MITRE ATT&CK, and compliance findings.
  
**Security Notes**

- Replace default passwords immediately and use strong, unique credentials.
- Do not publish passwords, private keys, tokens, or other secrets in this repository.
- Use the self-signed-certificate bypass only in this isolated lab environment; use properly trusted certificates in production.
- Keep the lab isolated from production systems and apply firewall rules deliberately.
- Verify downloaded installer checksums where available.
  
 **Analyst: Faria Yasmin Jui(ID: 2404036)**

**Course Title:** Threat Modelling and Security Monitoring Sessional (SEC 204), 

Department of Cyber Security Engineering,CySE 

University of Frontier Technology, Bangladesh
