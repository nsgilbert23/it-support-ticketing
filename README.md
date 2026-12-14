# IT Support & Systems Engineering Ticketing Portfolio (`it-support-ticketing`)

A hands-on Tier-1 / Tier-2 IT Support and Systems Administration portfolio documenting end-to-end incident triage, root-cause analysis (RCA), remediation, and verification across **Windows 11 Pro** and **Linux (Kali / Debian)** environments. Each ticket and engineering runbook reproduces a real-world enterprise escalation with terminal evidence, diagnostic commands, and inline screenshots.

---

## Lab Infrastructure & Virtualization Stack

* **Host Workstation:** `NSG-LAPTOP-332V` — Windows 10 Home Single Language (16 Logical Processors, 16 GB RAM)
* **Hypervisors:**
  * **Microsoft Hyper-V (Gen 2):** Hosts `Win11-Install-Lab` (`Windows 11 Pro Build 10.0.26300`, UEFI/GPT, `Clean-Win11-Baseline` checkpoint, local admin `ITAdmin`)
  * **VMware Workstation:** Hosts `kali` (`Kali Linux`, Zsh, NetworkManager, `systemd`, `iptables`, `ss`, `journalctl`)
* **Standard Operating Template:** [`templates/ticket-template.md`](templates/ticket-template.md)

---

## Engineering Runbooks & Specifications (`docs/`)

| Document | Platform | Scope & Key Technical Outcomes | Link |
| :--- | :--- | :--- | :--- |
| **Workstation Specification Sheet** | Hardware / OS | Baseline workstation hardware audit, compatibility standards, and deployment readiness checklist | [`docs/workstation-spec-sheet.md`](docs/workstation-spec-sheet.md) |
| **Windows 11 UEFI Install & WinRE Recovery** | Windows 11 / UEFI | Clean UEFI/GPT deployment, Hyper-V DISM enablement, `LabConfig` overrides, offline OOBE (`ms-cxh:localonly`), and WinRE `bcdedit`/`sfc` verification | [`docs/windows-install-recovery.md`](docs/windows-install-recovery.md) |
| **Print Spooler Dependency & Event Viewer RCA** | Windows 11 / Services | Remediating corrupted `Spooler` dependencies (`FakePrintMonitorSvc`), disabled startup, stuck `.SPL` spool queue, and rogue `hosts` DNS overrides | [`docs/windows-service-eventviewer-fault.md`](docs/windows-service-eventviewer-fault.md) |

---

## Incident & Troubleshooting Ticket Index (`tickets/`)

### Linux Networking, Security & Service Triage

| Ticket | Incident Summary | Primary Diagnostic & Remediation Tools | Runbook |
| :--- | :--- | :--- | :--- |
| **`TICKET-002`** | Complete Loss of Internet and DNS Resolution (missing default gateway & unreachable resolver) | `ping`, `ip route`, `nslookup`, `/etc/resolv.conf` | [`tickets/TICKET-002-no-internet-dns-failure.md`](tickets/TICKET-002-no-internet-dns-failure.md) |
| **`TICKET-003`** | Internal Web Portal Unreachable on TCP Port `8080` (`iptables` `INPUT` `DROP` rule) | `curl`, `ss -tlnp`, `iptables -L -n --line-numbers`, `iptables -D` | [`tickets/TICKET-003-internal-web-portal-unreachable.md`](tickets/TICKET-003-internal-web-portal-unreachable.md) |
| **`TICKET-004`** | Workstation Isolated on APIPA (`169.254.x.x`) Due to DHCP Lease / `link-local` Misconfiguration | `ip addr`, `nmcli connection show/modify`, `dhclient` | [`tickets/TICKET-004-dhcp-apipa-lease-failure.md`](tickets/TICKET-004-dhcp-apipa-lease-failure.md) |
| **`TICKET-005`** | SSH Key Authentication Rejected Due to Loose `.ssh` / `authorized_keys` File Permissions | `ssh -vvv`, `journalctl -u ssh`, `chmod 700`, `chmod 600` | [`tickets/TICKET-005-ssh-key-auth-permissions-failure.md`](tickets/TICKET-005-ssh-key-auth-permissions-failure.md) |
| **`TICKET-006`** | Internal Intranet Portal Unreachable Due to Stale `/etc/hosts` Override & TCP Port Conflict | `getent hosts`, `/etc/hosts`, `ss -tlnp`, `kill` | [`tickets/TICKET-006-hosts-override-port-conflict.md`](tickets/TICKET-006-hosts-override-port-conflict.md) |
| **`TICKET-012`** | Linux Background Service Startup Failure Due to File Ownership & Execution Permissions | `systemctl status`, `journalctl -xeu`, `chown`, `chmod` | [`tickets/TICKET-012-linux-service-ownership-permissions.md`](tickets/TICKET-012-linux-service-ownership-permissions.md) |
| **`TICKET-013`** | Custom `systemd` Background Daemon Failing with Exit Code `203/EXEC` | `systemctl status`, `systemd-analyze verify`, executable path & shebang audit | [`tickets/TICKET-013-systemd-service-203-exec-failure.md`](tickets/TICKET-013-systemd-service-203-exec-failure.md) |
| **`TICKET-014`** | Root Partition Disk Usage Stays Elevated After Deleting Large Log Files (Deleted Open File Handles) | `df -h`, `du -sh`, `lsof +L1`, service reload/restart | [`tickets/TICKET-014-linux-deleted-open-file-handle-disk-space.md`](tickets/TICKET-014-linux-deleted-open-file-handle-disk-space.md) |
| **`TICKET-015`** | Scheduled `cron` Database Backup Job Failing Silently Due to Restricted `$PATH` Environment | `crontab -l`, `/var/log/syslog` / `journalctl -u cron`, explicit binary paths | [`tickets/TICKET-015-linux-cron-job-path-failure.md`](tickets/TICKET-015-linux-cron-job-path-failure.md) |

### Windows Workstation Performance, Permissions & Storage Triage

| Ticket | Incident Summary | Primary Diagnostic & Remediation Tools | Runbook |
| :--- | :--- | :--- | :--- |
| **`TICKET-001`** | Slow Boot Performance and Application Startup Latency | Task Manager Startup impact, `msconfig`, background service audit | [`tickets/TICKET-001-slow-computer.md`](tickets/TICKET-001-slow-computer.md) |
| **`TICKET-007`** | Shared Finance Directory Inaccessible (`Access is denied` due to Explicit NTFS `Deny` ACE) | `icacls`, `Get-Acl`, NTFS Security permissions & group inheritance | [`tickets/TICKET-007-ntfs-access-denied-deny-ace.md`](tickets/TICKET-007-ntfs-access-denied-deny-ace.md) |
| **`TICKET-008`** | Windows Print Spooler Service Disabled with Stuck Print Queue | `services.msc`, `sc.exe`, `C:\Windows\System32\spool\PRINTERS` | [`tickets/TICKET-008-print-spooler-stuck-queue.md`](tickets/TICKET-008-print-spooler-stuck-queue.md) |
| **`TICKET-009`** | Workstation Slowdown & High Fan Noise from Runaway Startup Process | `Get-Process`, Task Manager, startup task/service remediation | [`tickets/TICKET-009-high-cpu-runaway-process-startup.md`](tickets/TICKET-009-high-cpu-runaway-process-startup.md) |
| **`TICKET-010`** | Internal ERP Portal Unreachable Due to Stale Windows DNS Cache & `hosts` Override | `Resolve-DnsName`, `C:\Windows\System32\drivers\etc\hosts`, `ipconfig /flushdns` | [`tickets/TICKET-010-windows-dns-cache-hosts-override.md`](tickets/TICKET-010-windows-dns-cache-hosts-override.md) |
| **`TICKET-011`** | Drive `C:` Storage Depletion & Windows Update Failure (`Temp` & Update Cache Cleanup) | `Get-PSDrive`, Storage Sense, `cleanmgr` / `SoftwareDistribution` cleanup | [`tickets/TICKET-011-low-disk-space-temp-cleanup.md`](tickets/TICKET-011-low-disk-space-temp-cleanup.md) |

---

## Ticketing & SLA Management Lab (`osTicket` + Docker)

To simulate real-world help desk intake, priority triage, and SLA enforcement, I deployed a containerized **osTicket** instance (`devinsolutions/osticket:latest` + `mariadb:10.11`) on Kali Linux and processed live incident workflows from end to end.

- **Full Lab Write-Up & SLA Matrix:** [`docs/ticketing-sla-lab.md`](docs/ticketing-sla-lab.md)
- **Configured SLA Tiers:**
  - **High (`Urgent - 2 Hour SLA`):** Core service outages (`Printing & Services`)
  - **Normal (`Normal - 8 Hour SLA`):** NTFS ACL and shared drive lockouts (`Access & Permissions`)
  - **Low (`Low - 24 Hour SLA`):** Non-blocking startup and system health checks (`Workstation Performance`)
- **Verification Evidence:**
  - [Multi-Priority Open Queue (`assets/screenshots/osticket-open-queue.png`)](assets/screenshots/osticket-open-queue.png)
  - [Resolved Ticket & Audit Trail (`assets/screenshots/osticket-resolved-thread.png`)](assets/screenshots/osticket-resolved-thread.png)



## Repository Structure

```text
it-support-ticketing/
├── README.md                                      # Master portfolio index & lab architecture
├── docs/
│   ├── workstation-spec-sheet.md                  # Workstation hardware & baseline specification sheet
│   ├── windows-install-recovery.md                # Windows 11 UEFI install & WinRE recovery lab
│   └── windows-service-eventviewer-fault.md       # Print Spooler dependency, Event Viewer & hosts RCA
├── tickets/
│   ├── TICKET-001-slow-computer.md                # Windows slow boot & startup optimization
│   ├── TICKET-002-no-internet-dns-failure.md      # Linux gateway & DNS outage triage
│   ├── ...                                        # Tickets 003–014 (Linux & Windows escalations)
│   └── TICKET-015-linux-cron-job-path-failure.md  # Linux cron $PATH environment failure
├── templates/
│   └── ticket-template.md                         # Standardized ITIL-aligned RCA ticket template
└── assets/
    └── screenshots/                               # Cropped terminal & GUI verification evidence

---

## Diagnostic Automation Scripts (`scripts/`)

| Script | Platform | Purpose |
| :--- | :--- | :--- |
| [`scripts/Invoke-WinTriage.ps1`](scripts/Invoke-WinTriage.ps1) | Windows (PowerShell) | Audits OS build, drive free space, stopped `Automatic` services, SCM Event Viewer errors, and `hosts` overrides |
| [`scripts/net_triage.sh`](scripts/net_triage.sh) | Linux (Bash / Zsh) | Checks interface IP/APIPA status, default gateway, `/etc/resolv.conf`, `/etc/hosts`, listening sockets (`ss`), and failed `systemd` units |

---

## Tier-1 / Tier-2 Diagnostic Triage Methodology

```mermaid
flowchart TD
    A[Incident Reported] --> B{Scope & Layer?}
    B -->|Network / Connectivity| C[Check Link & IP: ip addr / Get-NetIPAddress]
    C -->|169.254.x.x APIPA| D[Fix DHCP Profile / Lease: nmcli / ipconfig]
    C -->|Valid IP| E[Ping Default Gateway & Public IP 8.8.8.8]
    E -->|Gateway Fails| F[Restore Default Route: ip route]
    E -->|IP Works, Name Fails| G[Audit hosts File vs DNS Resolver]
    B -->|Application / Port| H[Verify Listening Socket: ss -tlnp / Get-NetTCPConnection]
    H -->|Port Blocked| I[Audit Firewall Rules: iptables / Windows Defender Firewall]
    H -->|Address in Use| J[Identify & Stop Orphaned PID]
    B -->|OS / Service / Permissions| K[Inspect Service & Logs: systemctl / journalctl / Get-WinEvent]
    K -->|Service Config / Exec| L[Fix Dependencies, Ownership & Permissions: sc.exe / chmod / icacls]
    D & F & G & I & J & L --> M[Verify Fix, Capture Evidence & Document RCA]


├── assets/
│   └── screenshots/
│       ├── osticket-open-queue.png
│       └── osticket-resolved-thread.png
├── docs/
│   ├── windows-install-recovery.md
│   └── ticketing-sla-lab.md