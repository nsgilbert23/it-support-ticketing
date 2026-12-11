# IT Support & Systems Engineering Ticketing Portfolio (`it-support-ticketing`)

A hands-on Tier-1 / Tier-2 IT Support and Systems Administration portfolio documenting end-to-end incident triage, root-cause analysis (RCA), remediation, and verification across **Windows 11 Pro** and **Linux (Kali / Debian)** environments. Each runbook reproduces a real-world enterprise support escalation with terminal evidence, diagnostic commands, and inline screenshots.

---

## Lab Infrastructure & Virtualization Stack

* **Host Workstation:** `NSG-LAPTOP-332V` — Windows 10 Home Single Language (16 Logical Processors, 16 GB RAM)
* **Hypervisors:**
  * **Microsoft Hyper-V (Gen 2):** Hosts `Win11-Install-Lab` (`Windows 11 Pro Build 10.0.26300`, UEFI/GPT, `Clean-Win11-Baseline` checkpoint, local admin `ITAdmin`)
  * **VMware Workstation:** Hosts `kali` (`Kali Linux`, Zsh, NetworkManager, `systemd`, `iptables`, `ss`, `journalctl`)
* **Documentation Standard:** Structured incident runbooks (`docs/*.md`) paired with cropped diagnostic screenshots (`assets/screenshots/*.png`)

---

## Documentation & Incident Runbook Index

| Document / Ticket | Domain | Summary & Root Cause Covered | Key Tools & Commands | Link |
| :--- | :--- | :--- | :--- | :--- |
| **Workstation Spec Sheet** | Hardware & Provisioning | Baseline workstation hardware audit, compatibility standards, and deployment readiness checklist | `Get-ComputerInfo`, `Get-Partition`, UEFI/GPT | [`docs/workstation-spec-sheet.md`](docs/workstation-spec-sheet.md) |
| **`INC-2026-007` — Windows 11 Deployment & WinRE** | Windows 11 / UEFI | Clean UEFI/GPT installation, Hyper-V DISM enablement, `LabConfig` bypasses, offline OOBE (`ms-cxh:localonly`), and WinRE BCD/SFC recovery audit | `dism.exe`, `New-VM`, `reagentc`, `bcdedit /enum`, `sfc /scannow` | [`docs/windows-install-recovery.md`](docs/windows-install-recovery.md) |
| **`INC-2026-008` — Print Spooler & Hosts Triage** | Windows 11 / Services | Corrupted `Spooler` dependency (`FakePrintMonitorSvc`), disabled startup, stuck `.SPL` queue job, and rogue `print-srv.corp.local` `hosts` entry | `Get-WinEvent` (`System` / SCM), `sc.exe qc/config`, `Get-Service`, `ipconfig /flushdns` | [`docs/windows-service-eventviewer-fault.md`](docs/windows-service-eventviewer-fault.md) |

---

## Repository Structure

```text
it-support-ticketing/
├── README.md                                      # Master portfolio index & lab architecture
├── docs/
│   ├── workstation-spec-sheet.md                  # Workstation hardware & baseline specification sheet
│   ├── windows-install-recovery.md                # Ticket 007: Windows 11 UEFI install & WinRE recovery
│   └── windows-service-eventviewer-fault.md       # Ticket 008: Spooler dependency, Event Viewer & hosts RCA
└── assets/
    └── screenshots/
        ├── win11-01-setup-partitioning.png        # UEFI Disk 0 unallocated provisioning
        ├── win11-02-oobe-local-setup.png          # Post-OOBE build & 4-partition GPT table
        ├── win11-03-winre-troubleshoot-menu.png   # WinRE Advanced Options menu
        ├── win11-04-winre-cmd-bootrec-sfc.png     # WinRE bcdedit & offline SFC verification
        ├── win11-08-01-eventviewer-diagnosis.png  # SCM Event Viewer & sc.exe qc Spooler diagnosis
        ├── win11-08-02-service-remediated.png     # Spooler dependency & startup remediation
        └── win11-08-03-hosts-dns-verified.png     # Hosts override cleanup & DNS cache flush