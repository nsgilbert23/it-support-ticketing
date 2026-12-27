# TICKET-025: New Employee Workstation Setup & Baseline Audit

- **Category:** Onboarding & Endpoint Provisioning
- **Method:** `GUI + CLI`
- **Priority:** Normal (`Normal - 8 Hour SLA`)
- **Status:** Resolved

## Objective
Provision a standardized Windows 11 workstation (`DESKTOP-KI9L1RU`) for a new employee (`Gilbert Nsengimana`, username `Nsg`), verify local group permissions, and run a baseline BitLocker encryption audit prior to handoff.

## Provisioning & Verification Steps

### 1. GUI Account Creation (`lusrmgr.msc`)
1. Audited the baseline local user list (`Administrator`, `DefaultAccount`, `Guest`, `ITAdmin`, `WDAGUtilityAccount`) and confirmed `ITAdmin` holds local `Administrators` membership.
   - ![Baseline Users](../assets/screenshots/ticket-025-baseline-users.png)
   - ![ITAdmin Group Membership](../assets/screenshots/ticket-025-itadmin-group.png)
2. Created local user **`Nsg`** (`Gilbert Nsengimana`) with **User must change password at next logon** enabled.
   - ![New User Form](../assets/screenshots/ticket-025-new-user-form.png)
3. Added `Nsg` to the local `Administrators` group via **Select Groups** and verified the updated user list. *(Production note: Under the Principle of Least Privilege, standard employees remain in `Users` only; local `Administrators` is reserved for IT staff.)*
   - ![Select Groups](../assets/screenshots/ticket-025-select-groups.png)
   - ![Nsg Admin Group](../assets/screenshots/ticket-025-nsg-admin-member.png)
   - ![Final User List](../assets/screenshots/ticket-025-final-users.png)

### 2. CLI Verification (`PowerShell`)
Executed a three-point provisioning and security baseline check:

```powershell
Get-LocalUser | Select-Object Name, Enabled, PasswordRequired
Get-LocalGroupMember -Group "Administrators"
manage-bde -status C:
```

**Expected / Observed Output:**
- `Get-LocalUser`: Confirmed `Nsg` and `ITAdmin` are **`Enabled: True`** with `PasswordRequired: True`, while built-in `Administrator`, `DefaultAccount`, `Guest`, and `WDAGUtilityAccount` remain disabled.
- `Get-LocalGroupMember -Group "Administrators"`: Confirmed expected administrative membership (`Administrator`, `ITAdmin`, and `Nsg` for this lab build).
- `manage-bde -status C:`: Recorded baseline BitLocker encryption status (`Protection Status` and `Percentage Encrypted`) for the OS volume prior to user handoff.

## Outcome & Verification
1. Confirmed the `Nsg` account is active, enforces password change on first logon, and appears properly in `lusrmgr.msc` and `Get-LocalUser`.
2. Verified local `Administrators` membership matches the lab provisioning specification (with Least Privilege noted for production environments).
3. Completed BitLocker baseline audit on `C:` and documented readiness for workstation handoff.