# Ticket 008 — Windows Print Spooler Dependency Corruption, Event Viewer Triage & Hosts Override Remediation

| Field | Details |
| :--- | :--- |
| **Ticket ID** | `INC-2026-008` |
| **Category** | Windows Services, Event Viewer Triage & Local Name Resolution (`Spooler / SCM / DNS`) |
| **Environment** | Hyper-V Generation 2 VM (`Win11-Install-Lab`) — Windows 11 Pro (`Build 10.0.26300`), Local Admin `ITAdmin` |
| **Affected Components** | `Spooler` (`spoolsv.exe`), `C:\Windows\System32\spool\PRINTERS`, `C:\Windows\System32\drivers\etc\hosts` |
| **Status** | Resolved & Verified |

---

## 1. Incident Summary & Symptoms

Following a failed third-party print driver package update, end users could not print or add network printers (`print-srv.corp.local`). Attempting to start the Windows **Print Spooler (`Spooler`)** service failed immediately, and local name resolution for the print server resolved to an invalid blackhole IP address (`10.255.255.99`).

---

## 2. Phase 1 — Event Viewer & Service Control Manager Triage

Queried the Windows `System` event log for `Service Control Manager` errors (`Level=2`) and inspected the `Spooler` service configuration using `sc.exe qc Spooler`:

```powershell
Get-WinEvent -FilterHashtable @{LogName='System'; ProviderName='Service Control Manager'; Level=2} -MaxEvents 5 |
  Format-List TimeCreated, Id, Message
sc.exe qc Spooler