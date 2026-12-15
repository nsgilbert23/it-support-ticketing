# IT Support & Systems Administration Portfolio

A practical IT Support and Systems Administration portfolio built around a simulated help-desk environment for **BrightPath Solutions Ltd. (20 employees)**.

This repository documents hands-on troubleshooting exercises, incident reports, technical runbooks, diagnostic scripts, and a self-hosted ticketing and SLA management lab.

The objective is to demonstrate a structured IT support workflow: understanding user problems, investigating symptoms, identifying root causes, applying appropriate resolutions, verifying results, and documenting incidents professionally.

> **Lab scope:** The incidents and service-desk workflows are simulated learning exercises performed in controlled Windows and Linux environments. They are not claims of production IT employment or access to a live company's infrastructure.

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
| Documented Incidents | 15 tickets |

## 2. Lab Environment

### Host Workstation

The primary workstation specification is documented in `docs/workstation-spec-sheet.md`.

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

- **Windows 11 Pro VM:** Used for Windows installation, services, permissions, event-log investigations, and recovery exercises.
- **Kali Linux VM:** Used for Linux networking, service management, SSH, storage, and scheduled-task troubleshooting.
- **osTicket environment:** Locally deployed using Docker Compose and MariaDB for service-desk and SLA workflow practice.

Each technical exercise documents its relevant environment and tools.

---

## 3. Incident and Troubleshooting Ticket Index

The repository currently contains 15 documented incident tickets.

### Windows Workstation Support

| Ticket | Incident | Main Skills |
|---|---|---|
| TICKET-001 | Slow boot performance and application startup latency | Task Manager, startup applications, service investigation |
| TICKET-007 | Shared Finance directory inaccessible because of an explicit NTFS Deny permission | NTFS permissions, `icacls`, `Get-Acl`, group inheritance |
| TICKET-008 | Print Spooler service disabled with a stuck print queue | Windows services, `sc.exe`, Print Spooler |
| TICKET-009 | Workstation slowdown and high fan noise caused by a runaway startup process | Task Manager, PowerShell process investigation |
| TICKET-010 | Internal ERP portal unreachable because of stale DNS cache and a hosts override | DNS diagnostics, `Resolve-DnsName`, hosts file |
| TICKET-011 | Low system-drive space affecting Windows maintenance and updates | Disk cleanup, Storage Sense, PowerShell |

### Linux Networking, Security and Services

| Ticket | Incident | Main Skills |
|---|---|---|
| TICKET-002 | Loss of internet access and DNS resolution | Ping, routing, DNS troubleshooting |
| TICKET-003 | Internal web portal unreachable because of an iptables rule | Linux firewall, ports, connectivity |
| TICKET-004 | Workstation assigned an APIPA address after a DHCP problem | DHCP, IP addressing, NetworkManager |
| TICKET-005 | SSH key authentication rejected because of incorrect SSH file permissions | SSH, file permissions, authentication |
| TICKET-006 | Intranet portal unreachable because of a stale hosts entry and port conflict | Name resolution, ports, Linux networking |
| TICKET-012 | Linux background service fails because of file ownership and execution permissions | systemd, ownership, permissions |
| TICKET-013 | Custom systemd service fails with exit code 203/EXEC | systemd, executable paths, service diagnostics |
| TICKET-014 | Disk space remains occupied after deleting a log file held open by a process | Linux storage, file handles, `lsof` |
| TICKET-015 | Scheduled cron backup job fails because of a restricted PATH environment | Cron, environment variables, scheduled tasks |

*Individual ticket reports are maintained in the `tickets/` directory.*

---

## 4. Additional Technical Labs and Documentation

The following documents provide supporting practical work. They are not additional incident tickets.

| Document | Description |
|---|---|
| `docs/workstation-spec-sheet.md` | Hardware inventory, OS baseline, and workstation health observations. |
| `docs/windows-install-recovery.md` | Separate Windows 11 installation, UEFI/GPT provisioning, local account setup, and WinRE recovery verification lab. |
| `docs/windows-service-eventviewer-fault.md` | Supporting Print Spooler, Event Viewer, Service Control Manager, and local name-resolution investigation related to TICKET-008. |
| `docs/ticketing-sla-lab.md` | osTicket deployment, Docker configuration, SLA setup, ticket triage, and resolution evidence. |

**Important:** The Windows installation and recovery exercise is retained as a separate technical lab. It is not counted as TICKET-007, which covers NTFS permissions.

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

- `assets/screenshots/osticket-open-queue.png`
- `assets/screenshots/osticket-resolved-thread.png`

See `docs/ticketing-sla-lab.md` for the full deployment and testing documentation.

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
- Windows workstation troubleshooting.
- Windows services and Event Viewer.
- NTFS permissions and access control.
- Disk management and storage diagnostics.
- PowerShell system administration.

### Linux Administration
- Linux command-line troubleshooting.
- systemd service management.
- SSH authentication and permissions.
- Cron and scheduled tasks.
- Linux storage and process diagnostics.

### Networking
- TCP/IP troubleshooting.
- DHCP and DNS.
- Routing and connectivity.
- Firewall rules.
- Network service diagnostics.

### IT Support Operations
- Incident documentation.
- Root-cause analysis.
- User communication.
- Ticket prioritization.
- SLA workflow management.
- Technical evidence collection.

### Automation
- PowerShell diagnostic scripting.
- Bash diagnostic scripting.
- Repeatable troubleshooting procedures.

---

## 9. Repository Structure

\`\`\`text
it-support-ticketing/
│
├── README.md
│
├── docs/
│ ├── workstation-spec-sheet.md
│ ├── windows-install-recovery.md
│ ├── windows-service-eventviewer-fault.md
│ └── ticketing-sla-lab.md
│
├── tickets/
│ ├── TICKET-001-...
│ ├── TICKET-002-...
│ ├── ...
│ └── TICKET-015-...
│
├── templates/
│ └── ticket-template.md
│
├── scripts/
│ ├── Invoke-WinTriage.ps1
│ └── net_triage.sh
│
└── assets/
└── screenshots/
├── osticket-open-queue.png
└── osticket-resolved-thread.png
\`\`\`

---

## 10. Project Status

This is an evolving practical IT Support and Systems Administration portfolio.

The 15 existing incident tickets and the separate Windows installation and recovery lab are retained as documented work.

Additional incidents and practical exercises will be introduced when they demonstrate distinct competencies and can be supported by genuine lab evidence.

The focus is on developing practical troubleshooting ability, professional documentation, technical judgment, and service-desk readiness.

---

**Author:** Gilbert Nsengimana
**GitHub:** [@nsgilbert23](https://github.com/nsgilbert23)
**Repository:** [it-support-ticketing](https://github.com/nsgilbert23/it-support-ticketing)
:::