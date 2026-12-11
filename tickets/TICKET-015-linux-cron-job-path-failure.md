# [TICKET-015] Scheduled Cron Database Backup Job Failing Silently Due to Restricted Environment PATH

## 1. Ticket Metadata
- **Ticket ID:** `TICKET-015`
- **Date / Time Opened:** `2026-12-08 19:40 CAT`
- **Date / Time Resolved:** `2026-12-08 19:49 CAT`
- **Requester (Invented User):** Aline Uwimana — Database & Backup Administration
- **Affected Asset:** `DB-LNX-SRV04` (Linux Database Server — `/etc/cron.d/helpdesk-backup`)
- **Category:** Linux Task Scheduling & `cron` Environment
- **Priority / SLA:** High (1-hour response / 4-hour resolution)
- **Status:** `Resolved`

---

## 2. Problem Statement & User Symptoms
- **User Report:** *"Our scheduled `helpdesk-backup` cron job triggers every minute in `journalctl`, yet `/var/log/db_backup_sim.log` is never created and no automated database backups are running."*
- **Observed Symptoms:**
  - `ls -l /var/log/db_backup_sim.log` returned `ls: cannot access '/var/log/db_backup_sim.log': No such file or directory`.
  - `sudo journalctl -u cron -n 10 --no-pager` logged `CRON[62120]: (root) CMD (db_backup_sim.sh)` immediately followed by `(CRON) info (No MTA installed, discarding output)`.
- **Scope & Impact:** Single Linux database host missing scheduled automated backups; silent job failure masked by the lack of a local Mail Transfer Agent (MTA).

---

## 3. Troubleshooting Methodology & Diagnostic Steps
1. **Verify Job Execution Logs & Missing Output Artifact (`journalctl` & `ls`):**
   - **Command Run:** `ls -l /var/log/db_backup_sim.log` and `sudo journalctl -u cron -n 10 --no-pager`
   - **Finding:** The `cron` daemon was active and dispatching `CMD (db_backup_sim.sh)` on schedule, but stderr output was discarded (`No MTA installed, discarding output`) and `/var/log/db_backup_sim.log` was never created.
   - *Evidence:* 

![ticket-015-before-fault](../assets/screenshots/ticket-015-before-fault.png)
2. **Audit Cron Job Definition & Script Path (`cat` & `which`):**
   - **Command Run:** `cat /etc/cron.d/helpdesk-backup` and `sudo which db_backup_sim.sh`
   - **Finding:** `/etc/cron.d/helpdesk-backup` invoked `db_backup_sim.sh` using a bare filename without defining `PATH`, whereas `sudo which db_backup_sim.sh` showed the executable resided at `/usr/local/sbin/db_backup_sim.sh`. Because `cron` defaults to a minimal `PATH=/usr/bin:/bin`, `/bin/sh` failed with `db_backup_sim.sh: not found`.
   - *Evidence:* 

![ticket-015-after-resolved](../assets/screenshots/ticket-015-after-resolved.png)

---

## 4. Root Cause
- **Confirmed Root Cause:** `/etc/cron.d/helpdesk-backup` referenced `db_backup_sim.sh` via a relative command name without declaring `PATH` or using an absolute path. Because the script was installed in `/usr/local/sbin/db_backup_sim.sh`—outside `cron`'s default `/usr/bin:/bin` search path—each scheduled execution exited immediately with `command not found`, and stderr was discarded due to no local MTA being configured.

---

## 5. Resolution & Verification
- **Action Taken:**
  1. Updated `/etc/cron.d/helpdesk-backup` to explicitly define `SHELL=/bin/bash`, a full system `PATH`, and the absolute path `/usr/local/sbin/db_backup_sim.sh`:
     ```bash
     sudo tee /etc/cron.d/helpdesk-backup > /dev/null << 'EOF'
     SHELL=/bin/bash
     PATH=/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin
     * * * * * root /usr/local/sbin/db_backup_sim.sh
     EOF
     ```
- **Verification Proof:**
  - `sudo journalctl -u cron -n 6 --no-pager` confirmed `cron[897]: (*system*helpdesk-backup) RELOAD (/etc/cron.d/helpdesk-backup)` and clean execution of `CMD (/usr/local/sbin/db_backup_sim.sh)` at `19:48:03` with no discarded error output.
  - `ls -l /var/log/db_backup_sim.log` and `cat /var/log/db_backup_sim.log` confirmed the log file was created and recorded `[2026-12-08T19:48:03+02:00] Automated DB backup completed successfully`.
  - *Evidence:* 

![ticket-015-after-resolved](../assets/screenshots/ticket-015-after-resolved.png)
  - Removed temporary lab files (`sudo rm -f /etc/cron.d/helpdesk-backup /usr/local/sbin/db_backup_sim.sh /var/log/db_backup_sim.log`) after verification.

---

## 6. User Communication Update (Plain English)
> **Message sent to user:**
> "Hi Aline, I resolved the issue preventing your scheduled database backup job from running. The cron entry was calling `db_backup_sim.sh` without its full directory path, and `cron`'s restricted background environment does not search `/usr/local/sbin` by default. I updated `/etc/cron.d/helpdesk-backup` with an explicit `PATH` and the full script path (`/usr/local/sbin/db_backup_sim.sh`), and verified that the job now executes cleanly on schedule and writes to `/var/log/db_backup_sim.log`."

---

## 7. Prevention & Lessons Learned
- **Preventive Measure:** Always declare `SHELL`, `PATH`, and full absolute paths for both executables and output redirects in `/etc/cron.d/` and `crontab` entries, and redirect job output (`>> /var/log/<job>.log 2>&1`) when no local MTA is installed.
- **Key Takeaway:** Never assume `cron` inherits an interactive root user's `PATH`; verify script locations with `which` and test cron jobs using explicit full paths.