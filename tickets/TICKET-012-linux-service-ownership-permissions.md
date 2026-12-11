# [TICKET-012] Linux Background Service Startup Failure ("Permission denied") Due to Orphaned UID Ownership and Restrictive Directory Modes

## 1. Ticket Metadata
- **Ticket ID:** `TICKET-012`
- **Date / Time Opened:** `2026-12-08 18:32 CAT`
- **Date / Time Resolved:** `2026-12-08 19:01 CAT`
- **Requester (Invented User):** Patrick Habimana — Platform & Backend Engineering
- **Affected Asset:** `APP-LNX-SRV01` (Linux Application Server — `/opt/app_service`)
- **Category:** Linux Permissions & Service Accounts
- **Priority / SLA:** High (1-hour response / 4-hour resolution)
- **Status:** `Resolved`

---

## 2. Problem Statement & User Symptoms
- **User Report:** *"Our background service account (`svc_app`) fails immediately on startup with `Permission denied` when reading `/opt/app_service/config.env` or writing startup logs to `/opt/app_service/logs`."*
- **Observed Symptoms:**
  - `sudo -u svc_app cat /opt/app_service/config.env` failed with `cat: /opt/app_service/config.env: Permission denied`.
  - Non-root directory inspection (`ls -ld /opt/app_service /opt/app_service/config.env`) failed to stat child files (`cannot access '/opt/app_service/config.env': Permission denied`) and showed `/opt/app_service` locked with `drwx------` (`0700`) and numeric UID owner `700:root`.
- **Scope & Impact:** Single Linux application host unable to initialize `svc_app` or ingest runtime logs; internal application service offline.

---

## 3. Troubleshooting Methodology & Diagnostic Steps
1. **Reproduce Service Account Lockout:**
   - **Command Run:** `sudo -u svc_app cat /opt/app_service/config.env` and `ls -ld /opt/app_service /opt/app_service/config.env`
   - **Finding:** Executing as `svc_app` resulted in `Permission denied`. `/opt/app_service` had permissions `drwx------` (`0700`) and an unmapped numeric owner `700` instead of `svc_app`, preventing `svc_app` from traversing (`+x`) the parent directory.
   - *Evidence:* 

![ticket-012-before-fault](../assets/screenshots/ticket-012-before-fault.png)
2. **Trace Full Path Ownership & Modes (`namei -l`):**
   - **Command Run:** `sudo namei -l /opt/app_service/config.env`
   - **Finding:** `/` and `/opt` had standard `drwxr-xr-x root root` permissions, but both `/opt/app_service` (`drwx------ 700 root`) and `/opt/app_service/config.env` (`-rw------- 700 root`) were owned by numeric UID `700` with zero group or world read/execute bits.
   - *Evidence:* 

![ticket-012-after-resolved](../assets/screenshots/ticket-012-after-resolved.png)

---

## 4. Root Cause
- **Confirmed Root Cause:** During deployment, `/opt/app_service` and its contents were assigned an invalid numeric UID owner (`700:root`) instead of the dedicated `svc_app:svc_app` service account, combined with restrictive `0700` directory and `0600` file permissions that blocked `svc_app` from traversing `/opt/app_service`, reading `config.env`, and writing to `/opt/app_service/logs`.

---

## 5. Resolution & Verification
- **Action Taken:**
  1. Reassigned recursive ownership of `/opt/app_service` to `svc_app:svc_app` and applied least-privilege permissions (`0750` on directories, `0640` on `config.env`):
     ```bash
     sudo chown -R svc_app:svc_app /opt/app_service
     sudo chmod 750 /opt/app_service /opt/app_service/logs
     sudo chmod 640 /opt/app_service/config.env
     ```
- **Verification Proof:**
  - `sudo ls -ld /opt/app_service /opt/app_service/logs` confirmed `drwxr-x---` (`0750`) owned by `svc_app svc_app`.
  - `sudo -u svc_app cat /opt/app_service/config.env` returned `APP_ENV=production`.
  - `sudo -u svc_app touch /opt/app_service/logs/startup.log && sudo ls -l /opt/app_service/logs/startup.log` confirmed `svc_app` created `-rw-rw-r-- 1 svc_app svc_app ... startup.log`.
  - *Evidence:* 

![ticket-012-after-resolved](../assets/screenshots/ticket-012-after-resolved.png)
  - Cleaned up temporary lab directory and service account (`sudo rm -rf /opt/app_service && sudo userdel svc_app`) after verification.

---

## 6. User Communication Update (Plain English)
> **Message sent to user:**
> "Hi Patrick, I resolved the startup permission error affecting `svc_app` under `/opt/app_service`. The service directory and `config.env` file were owned by an unmapped numeric UID (`700`) with restrictive permissions that prevented `svc_app` from accessing the folder. I updated ownership to `svc_app:svc_app`, applied standard least-privilege permissions (`0750` on directories and `0640` on `config.env`), and confirmed that `svc_app` can read its configuration and write to `/opt/app_service/logs`."

---

## 7. Prevention & Lessons Learned
- **Preventive Measure:** Always verify numeric vs. named arguments when running `chown` and `chmod` in deployment scripts (e.g., `chown -R svc_app:svc_app` followed by `chmod 750`), and include post-deploy permission checks (`sudo -u svc_app test -r config.env`).
- **Key Takeaway:** Use `sudo namei -l <full-path>` whenever troubleshooting Linux `Permission denied` errors—it displays every directory component from `/` down to the target file in a single view, immediately exposing missing `+x` traversal bits or orphaned numeric UIDs.