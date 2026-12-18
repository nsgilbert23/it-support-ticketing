# TICKET-023: Windows Update Failure (`GUI + CLI` Diagnostic & Cache Audit)

## Ticket Metadata
| Field | Value |
| :--- | :--- |
| **Ticket ID** | `TICKET-023` |
| **Category** | Operating System Patching & Services (Windows Update) |
| **Method** | `GUI + CLI` |
| **Priority** | Normal (`Normal - 8 Hour SLA`) |
| **Target Host** | `NSG-LAPTOP-332V` (Windows 11, version 26H2) |
| **Status** | Resolved |

---

## 1. Incident Overview & Symptoms
A user reported concerns about stalled or failing Windows Updates. Triage inspected Windows Update history, core update services (`wuauserv`, `BITS`, `CryptSvc`, `msiserver`), the built-in Windows Update Troubleshooter, installed hotfixes, `SoftwareDistribution\Download` cache size, and free disk space on `C:`.

---

## 2. Diagnostic & Verification Workflow

### Step 1 — GUI Windows Update History (`Settings`)
Opened **Settings → Windows Update → Update history** and confirmed:
- **Feature Updates (2):** `Windows 11, version 26H2` (successfully installed `18/11/2026`), `Windows 11, version 25H2` (successfully installed `21/11/2025`).
- **Latest Quality Updates (24):** `2026-12 .NET Framework Security Update (KB5137299)` (installed `14/12/2026`), `2026-11 Security Update (KB5132061)` (installed `15/11/2026`). No failed update alerts displayed.

![Windows Update History GUI](../assets/screenshots/ticket-023-windows-update-gui.png)

---

### Step 2 — GUI Update Services Audit (`services.msc`)
Inspected core Windows Update dependencies in `services.msc`:
- **`Background Intelligent Transfer Service` (`BITS`):** `Running` | `Automatic (Delayed Start)`
- **`Cryptographic Services` (`CryptSvc`):** `Running` | `Automatic (Trigger Start)`
- **`Windows Update` (`wuauserv`):** `Running` | `Manual (Trigger Start)`

![Windows Update Services GUI](../assets/screenshots/ticket-023-wuauserv-gui.png)
![BITS Service GUI](../assets/screenshots/ticket-023-bits-gui.png)
![Cryptographic Services GUI](../assets/screenshots/ticket-023-cryptsvc-gui.png)

---

### Step 3 — GUI Built-in Troubleshooter (`Settings → Troubleshoot`)
Navigated to **Settings → System → Troubleshoot → Other troubleshooters → Windows Update** and launched the **Get Help** diagnostic flow (`"I can't download, install, or uninstall an update"`).

![Windows Update Troubleshooter GUI](../assets/screenshots/ticket-023-troubleshooter-gui.png)
![Windows Update Get Help GUI](../assets/screenshots/ticket-023-gethelp-gui.png)

---

### Step 4 — CLI Services, Hotfixes, Cache & Disk Audit (`Admin PowerShell`)
Executed a four-part read-only verification in elevated PowerShell:

```powershell
Get-Service -Name wuauserv, bits, cryptsvc, msiserver |
  Select-Object Name, Status, StartType

Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 5 HotFixID, Description, InstalledOn

(Get-ChildItem "C:\Windows\SoftwareDistribution\Download" -Recurse -ErrorAction SilentlyContinue |
  Measure-Object -Property Length -Sum).Sum / 1MB

Get-PSDrive C | Select-Object Name, @{N="FreeGB";E={[math]::Round($_.Free/1GB,2)}}
```

**Verified Output:**
- **Services:** `bits` (`Running` / `Automatic`), `cryptsvc` (`Running` / `Automatic`), `msiserver` (`Stopped` / `Manual` — normal when no MSI installer is active), `wuauserv` (`Running` / `Manual`).
- **Top 5 Hotfixes (`Get-HotFix`):** `KB5137299` (`14/12/2026`), `KB5121794` (`18/11/2026`), `KB5132688` (`15/11/2026`), `KB5132061` (`15/11/2026`), `KB5054156` (`21/11/2025`).
- **Update Cache Size (`SoftwareDistribution\Download`):** **`1334.61 MB`** (~1.33 GB).
- **Free Disk Space (`C:`):** **`39.77 GB`** (sufficient for Windows 11 cumulative updates).

![Windows Update PowerShell CLI Audit](../assets/screenshots/ticket-023-update-cli.png)

---

## 3. Remediation Reference — Resetting Windows Update Components
If a future update stalls downloading or throws an error (`0x80070002`, `0x800f081f`), reset the cache in this exact order:

```powershell
net stop wuauserv
net stop cryptSvc
net stop bits
net stop msiserver

ren C:\Windows\SoftwareDistribution SoftwareDistribution.old
ren C:\Windows\System32\catroot2 catroot2.old

net start wuauserv
net start cryptSvc
net start bits
net start msiserver
```
*If component store corruption is suspected, follow up with `DISM /Online /Cleanup-Image /RestoreHealth` and `sfc /scannow`.*

---

## 4. Verification & End-User Closing Update
- **Technical Verification:** `Windows 11 26H2` and `KB5137299` are installed, core update services (`wuauserv`, `bits`, `cryptsvc`) are running, and `C:` has `39.77 GB` free. The `1334.61 MB` download cache is noted for optional cleanup if disk space tightens.
- **Public Reply to User:**
  - **What happened:** Completed a health audit of Windows Update after concerns about stalled patches.
  - **What I did:** Verified update history in Settings, confirmed `wuauserv`, `BITS`, and `CryptSvc` are running, checked recent hotfixes (`KB5137299`), measured the `SoftwareDistribution\Download` cache (`1.33 GB`), and confirmed `39.77 GB` free space on `C:`.
  - **What comes next:** Your system is up to date and healthy. No reset is needed right now—reply here if a specific update error code appears in the future.