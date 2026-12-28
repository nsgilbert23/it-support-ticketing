# IT Support & Systems Administration Portfolio

A practical IT Support and Systems Administration portfolio documenting hands-on troubleshooting, help-desk operations, Windows and Linux administration, networking, incident management, and diagnostic automation.

The main project is a simulated IT department for **BrightPath Solutions Ltd.**, where I practise the complete IT support workflow: receiving incidents, investigating technical problems, collecting evidence, implementing solutions, verifying results, communicating with users, and documenting outcomes.

> **Important — Lab Disclosure:** BrightPath Solutions Ltd. is a simulated learning environment. Employee names, email addresses, departments, devices, and incidents are fictional test data. The work documented here represents practical lab exercises, not employment in a production IT department or administration of a real company's infrastructure.

---

## Project Overview

| Category | Details |
|---|---|
| Project | IT Support & Systems Administration |
| Simulated Organization | BrightPath Solutions Ltd. |
| Focus | Tier 1 / Tier 2 IT Support |
| Ticketing Platform | osTicket |
| Operating Systems | Windows 11 and Kali Linux |
| Virtualization | VMware Workstation and Hyper-V |
| Containerization | Docker and Docker Compose |
| Database | MariaDB |
| Automation | PowerShell and Bash |
| Practice Reports | 25 |
| BrightPath Incidents | 10 |

## Quick Navigation

- [BrightPath Help Desk Incidents](#brightpath-help-desk-incidents)
- [Technical Practice Tickets](#technical-practice-tickets)
- [Lab Environment](#lab-environment)
- [Ticketing and SLA Management](#ticketing-and-sla-management)
- [Diagnostic Scripts](#diagnostic-scripts)
- [Supporting Documentation](#supporting-documentation)
- [osTicket Configuration](#supporting-documentation)
- [Skills Practised](#skills-practised)
- [Repository Structure](#repository-structure)

---

## BrightPath Help Desk Incidents

These ten incident reports document practical service-desk exercises performed using the locally hosted osTicket environment.

| Incident | Issue | Outcome |
|---|---|---|
| [BP-026](tickets/BP-026.md) | Finance shared-folder access failure (`0x80070035`) | Resolved |
| [BP-027](tickets/BP-027.md) | Printer not responding and print-spooler troubleshooting | Lab troubleshooting completed; closure pending |
| [BP-028](tickets/BP-028.md) | Company email sign-in failure | Resolved |
| [BP-029](tickets/BP-029.md) | Network connectivity and Finance share access (`0x800704cf`) | Resolved |
| [BP-030](tickets/BP-30.md) | File-server hostname resolution and SMB authentication | Resolved |
| [BP-031](tickets/BP-031.md) | Disabled Windows workstation account | Resolved in ticket; user sign-in confirmation not documented |
| [BP-032](tickets/BP-032.md) | Headset microphone not working | Resolved in ticket; meeting-app test not documented |
| [BP-033](tickets/BP-033.md) | Payroll application crash and Tier 2 escalation | Escalated |
| [BP-034](tickets/BP-034.md) | Slow workstation and temporary-file cleanup | Marked resolved; disk-space evidence requires reconciliation |
| [BP-035](tickets/BP-035.md) | Laptop battery degradation and replacement escalation | Open / awaiting follow-up |

### Main Areas Covered

- Incident intake and categorization.
- Ticket assignment and priority management.
- Windows account and workstation troubleshooting.
- Hardware and peripheral support.
- DNS, network connectivity and SMB file sharing.
- Email authentication troubleshooting.
- SLA management and escalation.
- Internal technical notes and end-user communication.
- Evidence collection and incident documentation.

**Documentation note:** BP-030 is currently stored as `BP-30.md`, although its incident identifier is BP-030. Some tickets also have outstanding verification or follow-up items, which are explicitly identified rather than presented as confirmed fixes.

---

## Technical Practice Tickets

The repository also contains 25 additional troubleshooting reports covering common IT support and systems administration scenarios.

### Windows Workstation and Hardware Support

| Ticket | Scenario | Skills and Tools |
|---|---|---|
| [TICKET-001](tickets/TICKET-001-slow-computer.md) | Slow computer startup | Task Manager, startup applications |
| [TICKET-007](tickets/TICKET-007-ntfs-access-denied-deny-ace.md) | NTFS access denied | `icacls`, `Get-Acl`, permissions |
| [TICKET-008](tickets/TICKET-008-print-spooler-stuck-queue.md) | Print Spooler failure | Windows services, print queue |
| [TICKET-009](tickets/TICKET-009-high-cpu-runaway-process-startup.md) | High CPU and runaway process | Task Manager, PowerShell |
| [TICKET-010](tickets/TICKET-010-windows-dns-cache-hosts-override.md) | Windows DNS and hosts-file issue | DNS diagnostics, hosts file |
| [TICKET-011](tickets/TICKET-011-low-disk-space-temp-cleanup.md) | Low disk space | Storage diagnostics, PowerShell |
| [TICKET-016](tickets/TICKET-016.md) | Battery and power-management investigation | `powercfg`, Device Manager |
| [TICKET-017](tickets/TICKET-017.md) | External monitor not detected | Display settings, graphics drivers |
| [TICKET-018](tickets/TICKET-018.md) | USB device recognition failure | Device Manager, `Get-PnpDevice` |
| [TICKET-021](tickets/TICKET-021.md) | Temporary Windows profile audit | Registry, Event Viewer, PowerShell |
| [TICKET-023](tickets/TICKET-023.md) | Windows Update troubleshooting | Windows services, update diagnostics |
| [TICKET-025](tickets/TICKET-025.md) | Workstation setup and baseline audit | Local users, groups, BitLocker audit |

### Linux Administration and Networking

| Ticket | Scenario | Skills and Tools |
|---|---|---|
| [TICKET-002](tickets/TICKET-002-no-internet-dns-failure.md) | Internet and DNS failure | IP configuration, gateway, DNS |
| [TICKET-003](tickets/TICKET-003-internal-web-portal-unreachable.md) | Internal web portal unreachable | Linux services, firewall, ports |
| [TICKET-004](tickets/TICKET-004-dhcp-apipa-lease-failure.md) | DHCP and APIPA addressing failure | DHCP, NetworkManager |
| [TICKET-005](tickets/TICKET-005-ssh-key-auth-permissions-failure.md) | SSH key authentication failure | SSH, file permissions |
| [TICKET-006](tickets/TICKET-006-hosts-override-port-conflict.md) | Hosts-file override and port conflict | Name resolution, networking |
| [TICKET-012](tickets/TICKET-012-linux-service-ownership-permissions.md) | Linux service ownership issue | systemd, permissions |
| [TICKET-013](tickets/TICKET-013-systemd-service-203-exec-failure.md) | systemd 203/EXEC failure | Service diagnostics, executable paths |
| [TICKET-014](tickets/TICKET-014-linux-deleted-open-file-handle-disk-space.md) | Disk space held by deleted open file | `lsof`, file descriptors |
| [TICKET-015](tickets/TICKET-015-linux-cron-job-path-failure.md) | Cron job PATH failure | Cron, environment variables |

### Remote Support and Collaboration

| Ticket | Scenario | Skills and Tools |
|---|---|---|
| [TICKET-019](tickets/TICKET-019.md) | Remote IT support | RDP, VPN, Quick Assist |
| [TICKET-020](tickets/TICKET-020.md) | Outlook email synchronization | Email account and IMAP/SMTP troubleshooting |
| [TICKET-022](tickets/TICKET-022.md) | Meeting application microphone issue | Windows audio settings and permissions |

### File Sharing

| Ticket | Scenario | Skills and Tools |
|---|---|---|
| [TICKET-024](tickets/TICKET-024.md) | Network drive and SMB share verification | SMB, UNC paths, NTFS and share permissions |

---

## Lab Environment

The project uses a combination of a Windows host workstation and virtual machines to simulate a small organization's IT environment.

### Host Workstation

The full specification is available in [Workstation Specification](docs/workstation-spec-sheet.md).

| Component | Specification |
|---|---|
| Manufacturer | Lenovo |
| Model | 83HD |
| Processor | Intel Core 7 240H |
| Memory | 16 GB DDR5 |
| Storage | 512 GB NVMe SSD |
| Operating System | Windows 11 Home Single Language |

### Virtual Lab Systems

**Windows 11 Pro VM**
- Windows installation and recovery.
- User and group management.
- Windows services and Event Viewer.
- Hardware and peripheral troubleshooting.
- File sharing and permissions.
- PowerShell administration.

**Kali Linux VM**
- Linux command-line administration.
- Networking and DNS troubleshooting.
- SSH configuration.
- systemd service management.
- Storage and filesystem diagnostics.
- Firewall and scheduled-task investigation.

**osTicket Environment**
- Self-hosted help-desk platform.
- Docker Compose deployment.
- MariaDB database.
- Ticket categorization and assignment.
- SLA configuration and incident tracking.

---

## Ticketing and SLA Management

A local osTicket environment was deployed using Docker Compose and MariaDB to simulate an organization's IT service desk.

The lab supports practice in:

1. Incident reporting and ticket creation.
2. Help-topic selection and categorization.
3. Ticket assignment and ownership.
4. Priority and SLA management.
5. Technical investigation and evidence collection.
6. Internal notes and employee communication.
7. Resolution, escalation and follow-up.

### Configured SLA Targets

| SLA Plan | Resolution Target |
|---|---:|
| Urgent | 2 hours |
| Normal | 8 hours |
| Low | 24 hours |

These are configured targets within the simulated environment, not claims that every incident was resolved within its SLA.

See [Ticketing and SLA Lab](docs/ticketing-sla-lab.md) for deployment details and supporting evidence.

---

## Diagnostic Scripts

The repository includes two diagnostic scripts designed to support repeatable troubleshooting.

| Script | Platform | Purpose |
|---|---|---|
| [Invoke-WinTriage.ps1](scripts/Invoke-WinTriage.ps1) | Windows PowerShell | Collects workstation information, disk space, service states, System log events and hosts-file entries. |
| [net_triage.sh](scripts/net_triage.sh) | Linux Bash | Checks network interfaces, IP addressing, default routes, DNS configuration, listening ports and failed systemd services. |

These scripts are diagnostic aids rather than automatic repair tools. Review scripts before execution and only run them on systems you own or are authorized to administer.

---

## Supporting Documentation

The following documents provide additional practical work beyond the incident reports.

| Document | Description |
|---|---|
| [osTicket Configuration](docs/osticket-configuration.md) | BrightPath helpdesk setup, departments, agents, help topics, custom forms, business hours and email testing. |
| [Workstation Specification](docs/workstation-spec-sheet.md) | Host hardware and operating-system baseline. |
| [Windows Installation and Recovery](docs/windows-install-recovery.md) | Windows 11 installation, UEFI/GPT setup and recovery exercises. |
| [Windows Service and Event Viewer Investigation](docs/windows-service-eventviewer-fault.md) | Windows services, Print Spooler and Event Viewer investigation. |
| [Ticketing and SLA Lab](docs/ticketing-sla-lab.md) | osTicket deployment and service-desk configuration. |
| [Ticket Template](templates/ticket-template.md) | Reusable incident documentation template. |

Additional diagrams and screenshots are stored under `assets/diagrams/` and `assets/screenshots/`.

---

## Standard Troubleshooting Methodology

The exercises follow an evidence-based incident-handling process.

1. **Understand the issue:** Record the user's symptoms, affected device or service, and business impact.
2. **Perform initial triage:** Determine the scope, urgency and appropriate support category.
3. **Investigate:** Use suitable graphical tools and command-line diagnostics.
4. **Identify the cause:** Separate confirmed findings from assumptions.
5. **Resolve or escalate:** Apply an appropriate fix within the support scope or escalate when necessary.
6. **Verify:** Test the original problem to confirm whether functionality has been restored.
7. **Document:** Record findings, actions, evidence, user communication and follow-up recommendations.

A configuration change alone is not sufficient proof that an incident is resolved. Reports should include an appropriate verification test or clearly identify any remaining uncertainty.

---

## Skills Practised

### Windows Support and Administration
- Windows 11 workstation troubleshooting.
- User accounts and group management.
- Windows services and Event Viewer.
- NTFS permissions and access control.
- Hardware and peripheral troubleshooting.
- Disk and power management.
- Windows installation and recovery.
- PowerShell system diagnostics.

### Linux Administration
- Linux command-line troubleshooting.
- systemd service management.
- SSH authentication and permissions.
- Cron and scheduled tasks.
- Linux storage and filesystem investigation.
- Process and service diagnostics.
- Linux networking and firewall checks.

### Networking
- TCP/IP fundamentals.
- DHCP and DNS troubleshooting.
- IP addressing and default gateways.
- Connectivity and port testing.
- SMB shares and UNC paths.
- Network access and permissions.
- Remote access fundamentals.

### IT Support Operations
- Incident intake and categorization.
- Ticket assignment and prioritization.
- SLA management.
- User communication.
- Incident escalation and handoff.
- Root-cause investigation.
- Technical documentation.
- Evidence-based verification.

### Automation and Tools
- PowerShell.
- Bash.
- Docker and Docker Compose.
- osTicket.
- VMware Workstation.
- Hyper-V.

These are skills practised through the documented learning environment and exercises; they are not presented as production enterprise experience.

---

## Repository Structure

```text
it-support-ticketing/
│
├── README.md
│
├── assets/
│   ├── diagrams/
│   └── screenshots/
│
├── docs/
│   ├── ticketing-sla-lab.md
│   ├── windows-install-recovery.md
│   ├── windows-service-eventviewer-fault.md
│   └── workstation-spec-sheet.md
│
├── scripts/
│   ├── Invoke-WinTriage.ps1
│   └── net_triage.sh
│
├── templates/
│   └── ticket-template.md
│
└── tickets/
    ├── BP-026.md
    ├── BP-027.md
    ├── BP-028.md
    ├── BP-029.md
    ├── BP-30.md
    ├── BP-031.md
    ├── BP-032.md
    ├── BP-033.md
    ├── BP-034.md
    ├── BP-035.md
    ├── TICKET-001 to TICKET-025
    └── ...
```

---

## Project Status

This is an ongoing practical IT support and systems administration learning project.

Current documented work includes:

- 25 technical practice reports.
- 10 BrightPath simulated help-desk incidents.
- A self-hosted osTicket environment.
- Configured SLA workflows.
- Windows and Linux troubleshooting exercises.
- PowerShell and Bash diagnostic scripts.
- Supporting technical documentation and screenshots.

The repository continues to evolve as additional support scenarios are investigated, tested, documented and reviewed.

---

## Author

**Gilbert Nsengimana**

Computer Engineering Student | IT Support | Help Desk | Systems Administration

- GitHub: [@nsgilbert23](https://github.com/nsgilbert23)
- Portfolio: [gilbert-nsengimana.netlify.app](https://gilbert-nsengimana.netlify.app)
- Repository: [it-support-ticketing](https://github.com/nsgilbert23/it-support-ticketing)

