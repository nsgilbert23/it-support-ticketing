# TICKET-024: Network Drive Disconnection & SMB Share Verification

## Ticket Metadata
| Field | Value |
| :--- | :--- |
| **Ticket ID** | `TICKET-024` |
| **Category** | Networking & File Shares (SMB) |
| **Method** | `GUI + CLI` |
| **Priority** | Normal (`Normal - 8 Hour SLA`) |
| **Host / Workstation** | `NSG-LAPTOP-332V` |
| **Share Path** | `\\NSG-LAPTOP-332V\ShareData` (`C:\ShareData`) |
| **Status** | Resolved |

---

## 1. Incident Overview & Symptoms
A user reported losing access to the shared network folder (`ShareData`) used to access department reports (`report.txt`). Attempts to open the mapped drive or browse via UNC path failed with disconnection or path-not-found errors.

---

## 2. Diagnostic & Provisioning Workflow

### Step 1 — CLI Share Provisioning & Permission Audit (PowerShell)
Created the local directory, generated the test file (`report.txt`), published the SMB share, and audited both **Share-level** and **NTFS-level** permissions:

```powershell
New-Item -Path "C:\ShareData" -ItemType Directory -Force
"This is shared file over network" | Out-File "C:\ShareData\report.txt"
New-SmbShare -Name "ShareData" -Path "C:\ShareData" -FullAccess "Everyone"
Get-SmbShareAccess -Name "ShareData"
icacls "C:\ShareData"
```

**Verified Output:**
- **Directory:** `C:\ShareData` created (`18/12/2026 15:07`)
- **SMB Share:** `ShareData` | `ScopeName: *` | `Path: C:\ShareData`
- **Share Permissions (`Get-SmbShareAccess`):** `Everyone` -> `Allow` (`Full`)
- **NTFS ACLs (`icacls`):**
  - `BUILTIN\Administrators:(I)(OI)(CI)(F)` — Inherited, full control on folder, subfolders, and files
  - `NT AUTHORITY\SYSTEM:(I)(OI)(CI)(F)` — Inherited, full control
  - `BUILTIN\Users:(I)(OI)(CI)(RX)` — Inherited, Read & Execute only
  - `NT AUTHORITY\Authenticated Users:(I)(M)` — Inherited, Modify on folder
  - `NT AUTHORITY\Authenticated Users:(I)(OI)(CI)(IO)(M)` — Inherited, Modify for child objects

![SMB Share CLI Creation & ACL Audit](../../assets/screenshots/ticket-024-smb-create-cli.png)

> **Security Note (Most-Restrictive Rule):** Windows enforces the **most restrictive** permission between Share and NTFS levels. Even though the SMB share grants `Everyone: Full Control`, effective access is governed by the NTFS ACL (`Authenticated Users` limited to **Modify**, `BUILTIN\Users` limited to **Read & Execute**). In production, replace `Everyone` on the SMB share with a dedicated AD/local security group (e.g., `Finance_Share_RW`).

---

### Step 2 — Live UNC Connectivity Verification (PowerShell)
Tested both loopback (`localhost`) and the host's private LAN IP address (`172.3x.x.x`, masked for security) to confirm SMB reachability and rule out local firewall or port `445` blocks:

```powershell
Get-ChildItem "\\localhost\ShareData"
Get-ChildItem "\\172.3x.x.x\ShareData"
```

**Verified Output:**
```text
Mode                 LastWriteTime         Length Name
----                 -------------         ------ ----
-a----        18/12/2026     15:07             70 report.txt
```
Both UNC paths resolved cleanly and returned `report.txt` (`70 bytes`).

![UNC Path Connectivity Verification](../../assets/screenshots/ticket-024-unc-verify-cli.png)

---

### Step 3 — GUI Share Properties Verification (File Explorer)
Verified share state, network path, and permissions visually via **File Explorer -> `C:\ShareData` -> Properties -> Sharing -> Advanced Sharing -> Permissions**:

- **Network Path:** `\\NSG-LAPTOP-332V\ShareData`
- **Share Status:** `Shared` (`Share this folder` checked)
- **Password Protection:** Controlled via *Network and Sharing Center* (users without a valid local/domain account require credentials or password-protected sharing adjusted in lab environments)
- **Permissions for `Everyone`:** `Full Control`, `Change`, and `Read` checked (`Allow`)

![SMB Share Properties GUI](../../assets/screenshots/ticket-024-smb-permissions-gui.png)

---

## 3. Client Disconnect Remediation Commands
When troubleshooting disconnected mapped drives on a remote or office client endpoint:

1. **Check existing mapped drives and status:**
   ```powershell
   net use
   ```
   *Verification:* Confirms whether the drive letter shows `OK`, `Disconnected`, or `Unavailable`.

2. **Clear stale cached credentials:**
   ```powershell
   cmdkey /list
   cmdkey /delete:<target>
   ```
   *Verification:* Re-running `cmdkey /list` confirms the old server entry is removed.

3. **Verify SMB port 445 connectivity:**
   ```powershell
   Test-NetConnection -ComputerName NSG-LAPTOP-332V -Port 445
   ```
   *Verification:* Output shows `TcpTestSucceeded : True`.

4. **Remap the network drive persistently:**
   ```powershell
   net use Z: \\NSG-LAPTOP-332V\ShareData /persistent:yes
   ```
   *Verification:* `Z:` appears in File Explorer and opens `report.txt` cleanly.

---

## 4. Verification & End-User Closing Update
- **Technical Verification:** `\\NSG-LAPTOP-332V\ShareData` is active, reachable over loopback and LAN IP, and verified across both CLI (`Get-SmbShareAccess`, `icacls`, `Get-ChildItem`) and GUI (`Advanced Sharing`).
- **Public Reply to User:**
  - **What happened:** Your workstation could not reach the `ShareData` network share due to a disconnected SMB mapping/path issue.
  - **What I did:** Verified that the `ShareData` share and its permissions are healthy on `NSG-LAPTOP-332V`, tested live network access over both hostname and IP, and confirmed `report.txt` is accessible.
  - **What comes next:** Please open `\\NSG-LAPTOP-332V\ShareData` (or your mapped `Z:` drive) and confirm you can open `report.txt`. If you run into any prompt again, reply to this ticket.