# [TICKET-007] Shared Finance Directory Inaccessible ("Access is denied") Due to Explicit NTFS Deny ACE

## 1. Ticket Metadata
- **Ticket ID:** `TICKET-007`
- **Date / Time Opened:** `2026-12-07 17:15 CAT`
- **Date / Time Resolved:** `2026-12-07 17:28 CAT`
- **Requester (Invented User):** Alice Mukamana — Finance & Accounting
- **Affected Asset:** `FIN-WIN11-WS07` (Windows 11 Workstation — `C:\HelpdeskLab\FinanceShare`)
- **Category:** Windows Permissions & File Access
- **Priority / SLA:** High (1-hour response / 4-hour resolution)
- **Status:** `Resolved`

---

## 2. Problem Statement & User Symptoms
- **User Report:** *"I am listed as a local administrator on my workstation, yet opening `C:\HelpdeskLab\FinanceShare\Q4_Budget.txt` fails immediately with `Access is denied`."*
- **Observed Symptoms:**
  - `Get-Content "C:\HelpdeskLab\FinanceShare\Q4_Budget.txt"` failed with `UnauthorizedAccessException` (`Access is denied`).
  - Downstream path enumeration on files inside `C:\HelpdeskLab\FinanceShare` was blocked despite inherited `BUILTIN\Administrators:(I)(OI)(CI)(F)` Full Control permissions.
- **Scope & Impact:** Affected user locked out of `Q4_Budget.txt` and all files under `C:\HelpdeskLab\FinanceShare`; financial reporting workflow blocked.

---

## 3. Troubleshooting Methodology & Diagnostic Steps
1. **Reproduce Access Failure & Inspect NTFS Access Control List (ACL):**
   - **Command Run:** `Get-Content "C:\HelpdeskLab\FinanceShare\Q4_Budget.txt"` and `C:\Windows\System32\icacls.exe "C:\HelpdeskLab\FinanceShare"`
   - **Finding:** Although `BUILTIN\Administrators` held inherited Full Control `(I)(OI)(CI)(F)`, the top-level explicit ACE on `C:\HelpdeskLab\FinanceShare` contained an explicit `(OI)(CI)(DENY)(RX)` entry for the user account.
   - *Evidence:* 

![ticket-007-before-fault](../assets/screenshots/ticket-007-before-fault.png)
2. **Verify Windows NTFS ACL Evaluation Order:**
   - **Finding:** In Windows NTFS security evaluation, **explicit `Deny` ACEs take absolute precedence over `Allow` ACEs** (whether explicit or inherited), immediately blocking read/execute access (`RX`) even for members of `BUILTIN\Administrators`.

---

## 4. Root Cause
- **Confirmed Root Cause:** An explicit NTFS `Deny` Access Control Entry `(OI)(CI)(DENY)(RX)` was applied directly to `C:\HelpdeskLab\FinanceShare`, overriding inherited `Administrators` Full Control permissions and denying read access to `Q4_Budget.txt`.

---

## 5. Resolution & Verification
- **Action Taken:**
  1. Removed the explicit `Deny` ACE from `C:\HelpdeskLab\FinanceShare` using `icacls.exe /remove:d`.
  2. Granted role-based read/execute (`RX`) permissions to the `Finance_ReadOnly` local security group with object and container inheritance `(OI)(CI)`:
     ```powershell
     C:\Windows\System32\icacls.exe "C:\HelpdeskLab\FinanceShare" /remove:d "${env:USERNAME}"
     C:\Windows\System32\icacls.exe "C:\HelpdeskLab\FinanceShare" /grant "Finance_ReadOnly:(OI)(CI)(RX)"
     ```
- **Verification Proof:**
  - `icacls.exe "C:\HelpdeskLab\FinanceShare"` confirmed the `(DENY)` entry was removed and `Finance_ReadOnly:(OI)(CI)(RX)` was active.
  - `Get-Content "C:\HelpdeskLab\FinanceShare\Q4_Budget.txt"` succeeded and printed `Q4_Budget_2026 = Approved`.
  - *Evidence:* 

![ticket-007-after-resolved](../assets/screenshots/ticket-007-after-resolved.png)
  - Removed temporary lab folder (`Remove-Item -Path "C:\HelpdeskLab" -Recurse -Force`) and test security group (`Remove-LocalGroup -Name "Finance_ReadOnly"`) after verification.

---

## 6. User Communication Update (Plain English)
> **Message sent to user:**
> "Hi Alice, I resolved the `Access is denied` error on `C:\HelpdeskLab\FinanceShare\Q4_Budget.txt`. An explicit `Deny` permission rule had been applied directly to the folder, which overrides administrator access in Windows. I removed that conflicting rule, applied clean read-only permissions via the `Finance_ReadOnly` security group, and verified that `Q4_Budget.txt` opens normally."

---

## 7. Prevention & Lessons Learned
- **Preventive Measure:** Avoid using explicit `Deny` ACEs in NTFS permissions unless enforcing an emergency security block; manage folder access using role-based security groups (such as `Finance_ReadOnly`) and least-privilege `Allow` rules.
- **Key Takeaway:** Whenever a user has `Administrators` membership but still receives `Access is denied`, check `icacls` immediately for explicit `(DENY)` entries or file ownership restrictions, as Windows evaluates explicit `Deny` rules before any `Allow` rules.