# TICKET-021: Temporary Windows Profile (`C:\Users\TEMP` / `.bak` SID Audit)

## Ticket Metadata
| Field | Value |
| :--- | :--- |
| **Ticket ID** | `TICKET-021` |
| **Category** | Windows OS & User Profile Management |
| **Method** | `GUI + CLI` |
| **Priority** | High (`Urgent - 2 Hour SLA`) |
| **Target Hosts** | `NSG-LAPTOP-332V` / `DESKTOP-KI9L1RU` (`Win11-Install-Lab`) |
| **Status** | Resolved |

---

## 1. Incident Overview & Symptoms
A user reported signing into Windows and seeing `"We can't sign in to your account"` with missing desktop files and default settings—the classic symptom of a temporary profile (`C:\Users\TEMP`). Triage audited Windows User Profiles, the `ProfileList` registry hive, Event Viewer Application logs, and PowerShell SID state to confirm profile health and document the safe `.bak` recovery procedure.

---

## 2. Diagnostic & Verification Workflow

### Step 1 — GUI User Profiles Check (`sysdm.cpl`)
Opened **System Properties (`sysdm.cpl`) → Advanced → User Profiles → Settings** on `NSG-LAPTOP-332V`.

- **Result:** All listed profiles report **Type: `Local`** and **Status: `Local`** (`Default Profile`, `Codex...`, `gilbe`, `NSG GILBERT` — 69.4 GB, `WsiAccount`). No `Temporary` or `Backup` profile status is present.

![System Properties User Profiles GUI](../assets/screenshots/ticket-021-user-profiles-gui.jpg)

---

### Step 2 — GUI Registry `ProfileList` Audit (`regedit.exe`)
Opened **Registry Editor (`regedit.exe`)** on `DESKTOP-KI9L1RU` and navigated to:
`HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\ProfileList`

- **Result:** Inspected SID `S-1-5-21-4098897078-2675768260-456817051-1002`. `ProfileImagePath` points to `C:\Users\Nsg` and `State` is `0x00000000 (0)`. No duplicate `.bak` SID subkey exists.

![Registry Editor ProfileList GUI](../assets/screenshots/ticket-021-regedit-profilelist-gui.png)

---

### Step 3 — Event Viewer Application Log Audit (`eventvwr.msc`)
Opened **Event Viewer (`eventvwr.msc`) → Windows Logs → Application** on `DESKTOP-KI9L1RU`.

- **Result:** Audited Application log (`504` events). No recent `User Profile Service` error events (IDs `1511`, `1515`, or `1533`) were logged; latest entries are informational `SecurityCenter` (Event ID `15`), `ESENT`, and `Defrag`.

![Event Viewer Profile Log GUI](../assets/screenshots/ticket-021-eventvwr-profile-gui.png)

---

### Step 4 — CLI Profile & SID State Audit (`Admin PowerShell`)
Executed profile path, directory, and registry verification checks in elevated PowerShell on `NSG-LAPTOP-332V`:

```powershell
$env:USERPROFILE
Get-ChildItem "C:\Users" -Directory | Select-Object Name, LastWriteTime
Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\ProfileList\S-1-5-21-*" |
  Select-Object PSChildName, ProfileImagePath, State, RefCount
```

**Verified Output:**
- **Active Profile (`$env:USERPROFILE`):** `C:\Users\user` (not `C:\Users\TEMP`)
- **Disk Directories (`C:\Users`):** `CodexSandboxOnline`, `gilbe`, `NSG GILBERT`, `Public`, `user`, `WsiAccount` (no `TEMP` directory)
- **Registry SIDs (`ProfileList`):**
  - `...-1001` → `C:\Users\user` | `State: 0`
  - `...-1002` → `C:\Users\gilbe` | `State: 0`
  - `...-1005` → `C:\Users\WsiAccount` | `State: 0`
  - `...-1009` → `C:\Users\CodexSandboxOffline` | `State: 0`
  - `...-1010` → `C:\Users\CodexSandboxOnline` | `State: 0`

![ProfileList PowerShell CLI Audit](../assets/screenshots/ticket-021-profilelist-cli.png)

---

## 3. Remediation Reference — Removing a Duplicate `.bak` SID Conflict
When Windows *does* fall back to a temporary profile (`C:\Users\TEMP`), follow this exact sequence to safely repair the registry:

1. **Back up `ProfileList` first (mandatory):**
   ```powershell
   reg export "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\ProfileList" C:\ProfileList-Backup.reg /y
   ```
   *Verification:* Confirm `C:\ProfileList-Backup.reg` is created and reports `The operation completed successfully.`
2. **Delete the temporary SID (without `.bak`):** In `regedit.exe`, locate the duplicate SID pair. Select the key **without `.bak`**, confirm its `ProfileImagePath` points to `C:\Users\TEMP`, right-click, and click **Delete**.
3. **Rename the `.bak` key:** Right-click the remaining key ending in `.bak`, choose **Rename**, remove `.bak`, and press **Enter**.
4. **Reset `RefCount` and `State`:** Set both `RefCount` (if present) and `State` DWORD values to `0` (Hexadecimal).
5. **Reboot and verify:** Restart Windows, sign back in as the affected user, and confirm `$env:USERPROFILE` returns `C:\Users\<username>`.  ---  ## 4. Verification & End-User Closing Update - **Technical Verification:** All user profiles on `NSG-LAPTOP-332V` and `DESKTOP-KI9L1RU` report `Local` status with `State: 0`, no `.bak` SID conflicts exist, `$env:USERPROFILE` resolves to the real user directory, and Event Viewer shows no recent `User Profile Service` errors.
- **Public Reply to User:**
  - **What happened:** Checked the workstation for a corrupted temporary Windows profile (`C:\Users\TEMP` / `.bak` SID conflict).
  - **What I did:** Audited User Profiles (`sysdm.cpl`), inspected `ProfileList` in Registry Editor, reviewed Event Viewer Application logs, and verified active SID mappings and profile paths via PowerShell.
  - **What comes next:** Your user profile is healthy and loading normally. If `"We can't sign in to your account"` ever reappears, sign out immediately without saving files to the desktop and notify IT so the `.bak` registry key can be restored safely.