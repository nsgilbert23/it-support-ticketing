# [TICKET-008] Windows Print Spooler Service Disabled With Corrupted Spool Queue Files

## 1. Ticket Metadata
- **Ticket ID:** `TICKET-008`
- **Date / Time Opened:** `2026-12-07 17:45 CAT`
- **Date / Time Resolved:** `2026-12-07 17:55 CAT`
- **Requester (Invented User):** Jean-Claude Mugabo — Operations & Logistics
- **Affected Asset:** `OPS-WIN11-WS08` (Windows 11 Workstation — `Print Spooler` / `Spooler`)
- **Category:** Windows Services & Printing
- **Priority / SLA:** Medium (4-hour response / 8-hour resolution)
- **Status:** `Resolved`

---

## 2. Problem Statement & User Symptoms
- **User Report:** *"All print jobs are stuck, PDF printing fails completely, and Windows reports that the Print Spooler service is not running."*
- **Observed Symptoms:**
  - `Get-Service -Name Spooler` showed `Status : Stopped` and `StartType : Disabled`.
  - Attempting to start the service directly via `Start-Service -Name Spooler` failed with `ServiceCommandException` (`CouldNotStartService`: `Cannot start service Spooler on computer '.'`).
  - Orphaned spool files (`00042.shd` and `00042.spl`) remained locked inside `C:\Windows\System32\spool\PRINTERS`.
- **Scope & Impact:** Single workstation unable to enumerate printers or process local/virtual print jobs (including `Microsoft Print to PDF`).

---

## 3. Troubleshooting Methodology & Diagnostic Steps
1. **Service Status & Startup Configuration Inspection:**
   - **Command Run:** `Get-Service -Name Spooler | Format-List Name, Status, StartType` and `Start-Service -Name Spooler`
   - **Finding:** The `Spooler` service was stopped and its `StartType` had been set to `Disabled`, preventing manual or automatic service startup (`CouldNotStartService`).
   - *Evidence:* 

![ticket-008-before-fault](../assets/screenshots/ticket-008-before-fault.png)
2. **Spooler Queue Directory Audit:**
   - **Command Run:** `Get-ChildItem "C:\Windows\System32\spool\PRINTERS"`
   - **Finding:** Two leftover spool job artifacts (`00042.shd` shadow header and `00042.spl` payload, 48 bytes each) were present in the system spool queue, which can cause immediate spooler crashes upon restart if corrupted.
   - *Evidence:* 

![ticket-008-before-fault](../assets/screenshots/ticket-008-before-fault.png)

---

## 4. Root Cause
- **Confirmed Root Cause:** Corrupted spool files (`00042.shd` and `00042.spl`) accumulated in `C:\Windows\System32\spool\PRINTERS` while the Windows `Print Spooler` (`Spooler`) service was left in a `Stopped` and `Disabled` startup state, preventing printer enumeration and print job processing.

---

## 5. Resolution & Verification
- **Action Taken:**
  1. Purged the stuck/corrupted `.spl` and `.shd` files from `C:\Windows\System32\spool\PRINTERS`:
     ```powershell
     Remove-Item -Path "C:\Windows\System32\spool\PRINTERS\00042.*" -Force
     ```
  2. Restored the `Spooler` service startup type to `Automatic` and started the service:
     ```powershell
     Set-Service -Name Spooler -StartupType Automatic
     Start-Service -Name Spooler
     ```
- **Verification Proof:**
  - `Get-Service -Name Spooler | Format-List Name, Status, StartType` confirmed `Status : Running` and `StartType : Automatic`.
  - `Get-Printer | Select-Object Name, PrinterStatus, DriverName` confirmed all installed printers (`OneNote (Desktop) - Protected`, `OneNote (Desktop)`, and `Microsoft Print to PDF`) returned `PrinterStatus : Normal`.
  - *Evidence:* 

![ticket-008-after-resolved](../assets/screenshots/ticket-008-after-resolved.png)

---

## 6. User Communication Update (Plain English)
> **Message sent to user:**
> "Hi Jean-Claude, I resolved your printing issue. Stale print queue files had become stuck in the Windows spool folder, and the Print Spooler background service was disabled. I cleared the stuck queue files, re-enabled automatic startup for the Print Spooler service, and verified that all your printers—including Microsoft Print to PDF—are back online and ready to use."

---

## 7. Prevention & Lessons Learned
- **Preventive Measure:** Configure Windows Service Recovery actions on `Spooler` (`Restart the Service` on first and second failures) and avoid disabling core OS print services during troubleshooting.
- **Key Takeaway:** Always clear stuck `.spl` and `.shd` files inside `C:\Windows\System32\spool\PRINTERS` while `Spooler` is stopped *before* restarting the service, otherwise a malformed spool file will immediately crash the daemon again.