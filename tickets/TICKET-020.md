# TICKET-020: Email Synchronization Failure (New Outlook for Windows)

## Ticket Metadata
| Field | Value |
| :--- | :--- |
| **Ticket ID** | `TICKET-020` |
| **Category** | Email & Collaboration (Outlook / IMAP / SMTP) |
| **Method** | `GUI + CLI` |
| **Priority** | Normal (`Normal - 8 Hour SLA`) |
| **Mail Client** | New Outlook for Windows |
| **Account** | Gmail (`IMAP 993` / `SMTP 587`) |
| **Status** | Resolved |

---

## 1. Incident Overview & Symptoms
A user reported that their email client (**New Outlook for Windows**) stopped syncing incoming messages even though general web browsing worked normally. Triage focused on forcing a manual sync, verifying account status, auditing cached Windows credentials, and confirming outbound network reachability to Gmail's IMAP/SMTP ports.

---

## 2. Diagnostic & Verification Workflow

### Step 1 — Manual Sync & Inbox Status Check (`GUI`)
Opened **New Outlook for Windows**, navigated to the **View** tab on the top ribbon, and clicked **Sync** to trigger an immediate mailbox refresh.

- **Result:** Outlook displayed **`Syncing...`** at the bottom left with no authentication or connection errors, and recent message timestamps (`5:39 PM`, `5:38 PM`) remained current.

![Outlook Sync Status GUI](../assets/screenshots/ticket-020-outlook-sync-status.jpeg)

---

### Step 2 — Account & Profile Verification (`GUI`)
Opened **Settings (`⚙`) → Accounts → Your accounts** and inspected the connected Gmail profile (`Account details`).

- **Result:** Account is connected and recognized as a Gmail profile with no `"Need password"` or `"Action required"` alerts. The **Remove** option is available if a clean re-add is required during persistent sync failures.

![Outlook Account Settings GUI](../assets/screenshots/ticket-020-mail-profile-gui.png)

---

### Step 3 — Cached Credentials Audit (`control keymgr.dll`)
Pressed `Win + R`, ran `control keymgr.dll`, and opened **Windows Credentials** to inspect cached authentication tokens.

- **Result:** Verified active `MicrosoftAccount` and `MicrosoftOffice16_Data:live:cid=...` entries under **Generic Credentials** (Modified: `Today`). In production sync failures, removing stale Office/Outlook credential entries forces a clean modern-auth/OAuth token refresh.

![Credential Manager GUI](../assets/screenshots/ticket-020-credential-manager-gui.jpeg)

---

### Step 4 — Mail Server Port Reachability Test (`PowerShell`)
Executed TCP connectivity tests against Gmail's IMAP (receive) and SMTP (send) endpoints:

```powershell
Test-NetConnection -ComputerName imap.gmail.com -Port 993
Test-NetConnection -ComputerName smtp.gmail.com -Port 587
```

**Verified Output:**
- **`imap.gmail.com` (`142.250.110.108`):** `RemotePort: 993` | `TcpTestSucceeded: True`
- **`smtp.gmail.com` (`64.233.167.109`):** `RemotePort: 587` | `TcpTestSucceeded: True`

![Mail Server Port Verification CLI](../assets/screenshots/ticket-020-mail-ports-cli.png)

---

## 3. Common Email Sync Remediation Reference
If a mailbox still refuses to sync after passing port checks:
1. **Remove stale credential:** In `control keymgr.dll` → **Generic Credentials**, remove outdated `MicrosoftOffice16_Data` entries and restart Outlook.
2. **Re-add account cleanly:** In **New Outlook → Settings → Accounts → Your accounts**, click **Remove**, then re-add the account to refresh OAuth permissions.
3. **Check Google Security Alerts:** Verify no blocked sign-in prompt or revoked Microsoft Apps & Services permission is pending.

---

## 4. Verification & End-User Closing Update
- **Technical Verification:** New Outlook successfully triggered manual sync (`Syncing...`), account status is healthy, Windows Credential Manager holds fresh tokens, and outbound TCP ports `993` (IMAP) and `587` (SMTP) returned `TcpTestSucceeded: True`.
- **Public Reply to User:**
  - **What happened:** Your email client needed a sync and credential health check after reports of delayed/stalled messages.
  - **What I did:** Forced a manual sync via the **View → Sync** ribbon in New Outlook, verified the Gmail account status in Settings, audited cached tokens in Credential Manager, and confirmed outbound connectivity to `imap.gmail.com:993` and `smtp.gmail.com:587`.
  - **What comes next:** Your mailbox is syncing normally again. Please confirm you can send and receive a test message, and reply here if any sync banner reappears.