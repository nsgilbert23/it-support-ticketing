# IT Support & Systems Administration Portfolio

A practical IT Support and Systems Administration portfolio built around a simulated help-desk environment for **BrightPath Solutions Ltd. (20 employees)**.

This repository documents hands-on troubleshooting exercises, incident reports, technical runbooks, diagnostic scripts, and a self-hosted ticketing and SLA management lab.

The objective is to demonstrate a structured IT support workflow: understanding user problems, investigating symptoms, identifying root causes, applying appropriate resolutions, verifying results, and documenting incidents professionally.

> **Lab scope:** The incidents and service-desk workflows are simulated learning exercises performed in controlled Windows and Linux environments. User names, departments, assets, and incident scenarios in the reports are fictionalized for practice. They are not claims of production IT employment or access to a live company's infrastructure.

---

## 1. Project Overview

| Category | Details |
|---|---|
| Project | IT Support & Systems Administration |
| Simulated Organization | BrightPath Solutions Ltd. |
| Organization Size | 20 employees |
| Focus | Tier 1 / Tier 2 IT Support |
| Operating Systems | Windows 11 and Kali Linux |
| Virtualization | VMware Workstation and Hyper-V |
| Ticketing System | osTicket |
| Containerization | Docker and Docker Compose |
| Automation | PowerShell and Bash |
| Documented Incidents | **25 tickets** |

## 2. Lab Environment

### Host Workstation

The primary workstation specification is documented in [Workstation Specification](docs/workstation-spec-sheet.md).

| Component | Specification |
|---|---|
| Manufacturer | Lenovo |
| Model | 83HD |
| Processor | Intel Core 7 240H |
| Memory | 16 GB DDR5 |
| Primary Storage | 512 GB NVMe SSD |
| Operating System | Windows 11 Home Single Language |
| Diagnostic Tools | PowerShell, Task Manager, Resource Monitor, Device Manager, Event Viewer |

### Virtual Lab Systems

- **Windows 11 Pro VM:** Used for Windows installation, services, permissions, event-log investigations, remote access, and recovery exercises.
- **Kali Linux VM:** Used for Linux networking, service management, SSH, storage, firewall, and scheduled-task troubleshooting.
- **osTicket environment:** Locally deployed using Docker Compose and MariaDB for service-desk and SLA workflow practice.

Each technical exercise documents its relevant environment and tools.

---

## 3. Incident and Troubleshooting Ticket Index

The repository contains **25 documented incident tickets** covering Windows workstation support, Linux administration, networking, remote access, collaboration tools, and endpoint provisioning.

**Troubleshooting method legend:**
- **GUI** — Troubleshooting performed through graphical interfaces such as Windows Settings, Control Panel, Device Manager, and management consoles.
- **CLI** — Troubleshooting performed through command-line tools such as PowerShell, Command Prompt, and Linux shell commands.
- **GUI + CLI** — The report documents both graphical and command-line investigation or verification.

### Windows Workstation, Hardware and Operating System Support

| Ticket | Incident | Type | Main Skills |
|---|---|---|---|
| [TICKET-001](tickets/TICKET-001-slow-computer.md) | Slow boot performance and application startup latency | GUI + CLI | Task Manager, startup applications, service investigation |
| [TICKET-007](tickets/TICKET-007-ntfs-access-denied-deny-ace.md) | Shared Finance directory inaccessible because of an explicit NTFS Deny permission | GUI + CLI | NTFS permissions, `icacls`, `Get-Acl`, group inheritance |
| [TICKET-008](tickets/TICKET-008-print-spooler-stuck-queue.md) | Print Spooler service disabled with corrupted spool queue files | GUI + CLI | Windows services, Service Control, print queue management |
| [TICKET-009](tickets/TICKET-009-high-cpu-runaway-process-startup.md) | Workstation slowdown and high fan noise caused by a runaway background process and unauthorized startup entry | GUI + CLI | Task Manager, PowerShell, process and startup investigation |
| [TICKET-010](tickets/TICKET-010-windows-dns-cache-hosts-override.md) | Internal ERP portal unreachable because of a stale Windows hosts override and DNS cache | GUI + CLI | DNS diagnostics, DNS Client cache, hosts file |
| [TICKET-011](tickets/TICKET-011-low-disk-space-temp-cleanup.md) | Low system-drive space affecting Windows maintenance and update extraction | GUI + CLI | Disk cleanup, storage diagnostics, PowerShell |
| [TICKET-016](tickets/TICKET-016.md) | Laptop battery drain and power management audit | GUI + CLI | Power Options, Device Manager, ACPI battery, `powercfg` |
| [TICKET-017](tickets/TICKET-017.md) | External monitor not detected | GUI | Display settings, projection modes, graphics adapter and driver checks |
| [TICKET-018](tickets/TICKET-018.md) | USB device not recognized due to descriptor request failure | GUI + CLI | Device Manager, USB controllers, PowerShell `Get-PnpDevice` |
| [TICKET-021](tickets/TICKET-021.md) | Temporary Windows profile and profile registry audit | GUI + CLI | User profiles, Registry Editor, Event Viewer, PowerShell SID checks |
| [TICKET-023](tickets/TICKET-023.md) | Windows Update failure investigation and cache audit | GUI + CLI | Windows Update, update services, troubleshooter, PowerShell |
| [TICKET-025](tickets/TICKET-025.md) | New employee workstation setup and baseline audit | GUI + CLI | Local user provisioning, group membership, BitLocker audit |

### Linux Administration, Networking and Services

| Ticket | Incident | Type | Main Skills |
|---|---|---|---|
| [TICKET-002](tickets/TICKET-002-no-internet-dns-failure.md) | Complete loss of internet and DNS resolution due to invalid gateway and resolver configuration | CLI | IP configuration, default gateway, DNS troubleshooting |
| [TICKET-003](tickets/TICKET-003-internal-web-portal-unreachable.md) | Internal web portal unreachable due to stopped service and firewall drop rule | CLI | Linux services, iptables, port and connectivity checks |
| [TICKET-004](tickets/TICKET-004-dhcp-apipa-lease-failure.md) | Workstation isolated on an APIPA address due to DHCP client configuration failure | CLI | DHCP, APIPA, IP addressing, NetworkManager |
| [TICKET-005](tickets/TICKET-005-ssh-key-auth-permissions-failure.md) | SSH key authentication rejected due to overly permissive file permissions | CLI | SSH, StrictModes, Linux file permissions |
| [TICKET-006](tickets/TICKET-006-hosts-override-port-conflict.md) | Internal intranet portal unreachable due to stale hosts override and port conflict | CLI | Name resolution, ports, Linux networking |
| [TICKET-012](tickets/TICKET-012-linux-service-ownership-permissions.md) | Linux background service startup failure caused by ownership and directory permissions | CLI | systemd, service accounts, ownership and permissions |
| [TICKET-013](tickets/TICKET-013-systemd-service-203-exec-failure.md) | Custom systemd daemon failing with status 203/EXEC | CLI | systemd, executable paths, service diagnostics |
| [TICKET-014](tickets/TICKET-014-linux-deleted-open-file-handle-disk-space.md) | Root partition disk usage remains elevated after deleting a log file held open by a process | CLI | Linux storage, file descriptors, `lsof` |
| [TICKET-015](tickets/TICKET-015-linux-cron-job-path-failure.md) | Scheduled cron database backup job fails due to restricted environment PATH | CLI | Cron, environment variables, scheduled tasks |

### Remote Access, Email and Collaboration

| Ticket | Incident | Type | Main Skills |
|---|---|---|---|
| [TICKET-019](tickets/TICKET-019.md) | Remote IT support and troubleshooting using RDP, VPN and Quick Assist | GUI + CLI | Remote Desktop, firewall rules, connectivity, attended support |
| [TICKET-020](tickets/TICKET-020.md) | Email synchronization failure in New Outlook for Windows | GUI + CLI | Outlook sync, account credentials, IMAP/SMTP connectivity |
| [TICKET-022](tickets/TICKET-022.md) | Video conferencing microphone failure in Teams/Zoom | GUI | Windows sound settings, recording devices, microphone privacy and permissions |

### File Sharing and Network Resources

| Ticket | Incident | Type | Main Skills |
|---|---|---|---|
| [TICKET-024](tickets/TICKET-024.md) | Network drive disconnection and SMB share verification | GUI + CLI | SMB shares, UNC paths, share permissions, NTFS permissions, PowerShell |

Each ticket report records the incident context, symptoms, investigation, findings, root cause, resolution, verification, and relevant supporting evidence. The method label reflects the tools documented in that ticket.

---

## 4. Additional Technical Labs and Documentation

The following documents provide supporting practical work. They are not additional incident tickets.

| Document | Description |
|---|---|
| [Workstation Specification](docs/workstation-spec-sheet.md) | Hardware inventory, OS baseline, and workstation health observations. |
| [Windows Installation and Recovery](docs/windows-install-recovery.md) | Separate Windows 11 installation, UEFI/GPT provisioning, local account setup, and WinRE recovery verification lab. |
| [Windows Service and Event Viewer Investigation](docs/windows-service-eventviewer-fault.md) | Additional investigation involving Print Spooler, Event Viewer, Service Control Manager, and local name resolution. |
| [Ticketing and SLA Lab](docs/ticketing-sla-lab.md) | osTicket deployment, Docker configuration, SLA setup, ticket triage, and resolution evidence. |

**Important:** The Windows installation and recovery exercise is retained as a separate technical lab, not counted as one of the 25 incident tickets. The Windows Service and Event Viewer investigation is supplementary documentation and should be considered separately from the incident narrative in TICKET-008.

---

## 5. Ticketing and SLA Management Lab

A self-hosted osTicket environment was deployed locally using Docker Compose and MariaDB.

The purpose is to practice:

- Incident intake and categorization.
- Ticket assignment and prioritization.
- Service-level agreement management.
- User communication.
- Ticket resolution and audit trails.

### Configured SLA Plans

| Priority | SLA Plan | Resolution Target |
|---|---|---|
| High | Urgent - 2 Hour SLA | 2 hours |
| Normal | Normal - 8 Hour SLA | 8 hours |
| Low | Low - 24 Hour SLA | 24 hours |

These are the targets configured in the simulated environment, not a claim that every documented incident was resolved within those windows.

### Supporting Evidence

![osTicket open queue](assets/screenshots/osticket-open-queue.png)

![osTicket resolved ticket](assets/screenshots/osticket-resolved-thread.png)

See [Ticketing and SLA Lab](docs/ticketing-sla-lab.md) for the full deployment and testing documentation.

---

## 6. Diagnostic Automation Scripts

The repository includes two diagnostic scripts.

| Script | Platform | Purpose |
|---|---|---|
| `scripts/Invoke-WinTriage.ps1` | Windows PowerShell | Collects workstation information, disk space, service states, System log events, and hosts-file entries. |
| `scripts/net_triage.sh` | Linux Bash / Zsh | Checks network interfaces, APIPA addressing, default routes, DNS configuration, listening ports, and failed systemd services. |

These scripts support repeatable troubleshooting and demonstrate basic IT support automation.

Only run scripts on systems you own or are authorized to administer. Review their contents before execution.

---

## 7. Standard Troubleshooting Methodology

The exercises follow a structured incident-handling process.

1. **Incident reporting:** Record the user's symptoms, affected system, and business impact.
2. **Initial triage:** Identify the affected technical area and establish the scope.
3. **Investigation:** Collect diagnostic evidence using appropriate system tools and commands.
4. **Root-cause analysis:** Distinguish confirmed causes from assumptions.
5. **Resolution:** Apply a controlled and appropriate fix.
6. **Verification:** Retest the original problem and confirm normal functionality.
7. **Documentation:** Record the resolution, user communication, evidence, and prevention recommendations.

---

## 8. Skills Demonstrated

### Windows Administration

- Windows workstation and peripheral troubleshooting.
- Windows services and Event Viewer.
- NTFS permissions and access control.
- User and group management.
- Windows installation, recovery, and profile troubleshooting.
- Disk management, power management, and update diagnostics.
- PowerShell system administration.

### Linux Administration

- Linux command-line troubleshooting.
- systemd service management.
- SSH authentication and permissions.
- Cron and scheduled tasks.
- Linux storage, file descriptors, and process diagnostics.
- Linux networking and firewall investigation.

### Networking and Remote Support

- TCP/IP troubleshooting.
- DHCP and DNS.
- Routing and connectivity.
- Firewall rules and remote access.
- SMB file sharing and UNC paths.
- RDP, VPN, and Quick Assist support workflows.

### IT Support Operations

- Incident documentation.
- Root-cause analysis.
- User communication.
- Ticket prioritization.
- SLA workflow management.
- Workstation onboarding and baseline checks.
- Technical evidence collection.

### Automation

- PowerShell diagnostic scripting.
- Bash diagnostic scripting.
- Repeatable troubleshooting procedures.

---

## 9. Repository Structure

```text
it-support-ticketing/
│
├── README.md
│
├── docs/
│   ├── ticketing-sla-lab.md
│   ├── windows-install-recovery.md
│   ├── windows-service-eventviewer-fault.md
│   └── workstation-spec-sheet.md
│
├── tickets/
│   ├── TICKET-001-slow-computer.md
│   ├── TICKET-002-no-internet-dns-failure.md
│   ├── TICKET-003-internal-web-portal-unreachable.md
│   ├── TICKET-004-dhcp-apipa-lease-failure.md
│   ├── TICKET-005-ssh-key-auth-permissions-failure.md
│   ├── TICKET-006-hosts-override-port-conflict.md
│   ├── TICKET-007-ntfs-access-denied-deny-ace.md
│   ├── TICKET-008-print-spooler-stuck-queue.md
│   ├── TICKET-009-high-cpu-runaway-process-startup.md
│   ├── TICKET-010-windows-dns-cache-hosts-override.md
│   ├── TICKET-011-low-disk-space-temp-cleanup.md
│   ├── TICKET-012-linux-service-ownership-permissions.md
│   ├── TICKET-013-systemd-service-203-exec-failure.md
│   ├── TICKET-014-linux-deleted-open-file-handle-disk-space.md
│   ├── TICKET-015-linux-cron-job-path-failure.md
│   ├── TICKET-016.md
│   ├── TICKET-017.md
│   ├── TICKET-018.md
│   ├── TICKET-019.md
│   ├── TICKET-020.md
│   ├── TICKET-021.md
│   ├── TICKET-022.md
│   ├── TICKET-023.md
│   ├── TICKET-024.md
│   └── TICKET-025.md
│
├── templates/
│   └── ticket-template.md
│
├── scripts/
│   ├── Invoke-WinTriage.ps1
│   └── net_triage.sh
│
├── assets/
│   ├── diagrams/
│   │   ├── triage-workflow.drawio
│   │   ├── triage-workflow.png
│   │   └── triage-workflow.svg
│   │
│   └── screenshots/
│       ├── osTicket evidence
│       ├── TICKET-001 to TICKET-025 evidence
│       └── Windows installation and recovery evidence
│
└── recovery guide/
    └── user-guides/
```

The screenshot entries above summarize the contents of the evidence directory; individual image filenames are maintained there.

---

## 10. Project Status

The repository now contains **25 documented incident tickets**, covering a broad range of Tier 1 and Tier 2 support scenarios across Windows, Linux, networking, remote access, collaboration, and workstation provisioning.

Supporting work includes:

- A separate Windows installation and recovery lab.
- A self-hosted osTicket ticketing and SLA environment.
- PowerShell and Bash diagnostic scripts.
- A documented troubleshooting workflow.
- Screenshots and other evidence from practical exercises.

The project is intended to demonstrate practical troubleshooting ability, professional technical documentation, root-cause analysis, evidence-based verification, and service-desk readiness.

---

**Author:** Gilbert Nsengimana  
**GitHub:** [@nsgilbert23](https://github.com/nsgilbert23)  
**Repository:** [it-support-ticketing](https://github.com/nsgilbert23/it-support-ticketing)