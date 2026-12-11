# [TICKET-011] Drive C: Storage Depletion & Update Extraction Failure Caused by Orphaned Temp Cache Dumps

## 1. Ticket Metadata
- **Ticket ID:** `TICKET-011`
- **Date / Time Opened:** `2026-12-07 20:10 CAT`
- **Date / Time Resolved:** `2026-12-07 20:20 CAT`
- **Requester (Invented User):** Grace Ishimwe — Product Design & Media
- **Affected Asset:** `DES-WIN11-WS11` (Windows 11 Workstation — Local Disk `C:`)
- **Category:** Windows Storage & Disk Management
- **Priority / SLA:** Medium (4-hour response / 8-hour resolution)
- **Status:** `Resolved`

---

## 2. Problem Statement & User Symptoms
- **User Report:** *"Windows is warning that Drive C: is running low on storage, and my software update installer fails during package extraction due to insufficient disk space."*
- **Observed Symptoms:**
  - `Get-PSDrive -Name C` reported `UsedGB : 236.34` and `FreeGB : 43.34` after an unexpected ~1.50 GB drop in available volume space.
  - Application temporary extraction directories accumulated oversized unpurged `.tmp` and `.log` dump files.
- **Scope & Impact:** Single Windows 11 workstation experiencing degraded free disk headroom and blocked application update extraction.

---

## 3. Troubleshooting Methodology & Diagnostic Steps
1. **Volume Capacity Baseline & Large File Enumeration (`Get-PSDrive` & `Get-ChildItem`):**
   - **Command Run:**
     ```powershell
     Get-PSDrive -Name C | Select-Object Name, @{Name="UsedGB";Expression={[math]::Round($_.Used / 1GB, 2)}}, @{Name="FreeGB";Expression={[math]::Round($_.Free / 1GB, 2)}}
     Get-ChildItem -Path "C:\HelpdeskLab" -Recurse -File | Sort-Object Length -Descending | Select-Object FullName, @{Name="SizeMB";Expression={[math]::Round($_.Length / 1MB, 1)}}, LastWriteTime
     ```
   - **Finding:** Drive `C:` showed `236.34 GB` used and `43.34 GB` free. Recursive size sorting isolated two oversized temporary cache files inside `C:\HelpdeskLab\TempCache`: `update_pkg_cache_01.tmp` (`1024 MB`) and `app_crash_dump_02.log` (`500 MB`).
   - *Evidence:* 

![ticket-011-before-fault](../assets/screenshots/ticket-011-before-fault.png)
2. **Reclaimable Storage Calculation (`Measure-Object`):**
   - **Command Run:**
     ```powershell
     Get-ChildItem -Path "C:\HelpdeskLab\TempCache" -File | Measure-Object -Property Length -Sum | Select-Object Count, @{Name="ReclaimableGB";Expression={[math]::Round($_.Sum / 1GB, 2)}}
     ```
   - **Finding:** Verified `Count : 2` non-essential cache files totaling `1.49 GB` (`ReclaimableGB : 1.49`) safe to purge without affecting user documents or system binaries.
   - *Evidence:* 

![ticket-011-after-resolved](../assets/screenshots/ticket-011-after-resolved.png)

---

## 4. Root Cause
- **Confirmed Root Cause:** Unpurged temporary update package cache (`update_pkg_cache_01.tmp`, `1024 MB`) and diagnostic crash log artifacts (`app_crash_dump_02.log`, `500 MB`) accumulated inside `C:\HelpdeskLab\TempCache`, consuming `1.49 GB` of Drive `C:` capacity and preventing installer extraction.

---

## 5. Resolution & Verification
- **Action Taken:**
  1. Purged the orphaned temporary cache and log files from `C:\HelpdeskLab\TempCache`:
     ```powershell
     Remove-Item -Path "C:\HelpdeskLab\TempCache\*" -Force
     ```
- **Verification Proof:**
  - `Get-PSDrive -Name C` confirmed `UsedGB` dropped from `236.34 GB` to `234.84 GB` and `FreeGB` increased from `43.34 GB` to `44.84 GB` (`+1.50 GB` reclaimed).
  - *Evidence:* 

![ticket-011-after-resolved](../assets/screenshots/ticket-011-after-resolved.png)
  - Removed the temporary lab directory (`Remove-Item -Path "C:\HelpdeskLab" -Recurse -Force`) after verification.

---

## 6. User Communication Update (Plain English)
> **Message sent to user:**
> "Hi Grace, I resolved the low storage issue on Drive C:. Leftover temporary installer cache and crash log files were taking up 1.5 GB of space on your workstation. I cleared those temporary cache files, verified that 1.5 GB of free space was restored, and confirmed your update installer can now extract normally."

---

## 7. Prevention & Lessons Learned
- **Preventive Measure:** Enable Windows **Storage Sense** (via Settings or Group Policy) to automatically purge temporary files, Recycle Bin items, and stale update caches on a scheduled basis.
- **Key Takeaway:** Always measure file sizes (`Get-ChildItem` + `Measure-Object`) and verify paths before running recursive `Remove-Item` cleanup commands so only verified cache/log artifacts are deleted.