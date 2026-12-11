# [TICKET-013] Custom systemd Background Daemon Failing in Restart Loop (status=203/EXEC)

## 1. Ticket Metadata
- **Ticket ID:** `TICKET-013`
- **Date / Time Opened:** `2026-12-08 19:10 CAT`
- **Date / Time Resolved:** `2026-12-08 19:17 CAT`
- **Requester (Invented User):** Emmanuel Gasana — Linux Infrastructure & Automation
- **Affected Asset:** `INF-LNX-SRV02` (Linux Application Host — `helpdesk-worker.service`)
- **Category:** Linux Services & `systemd` Management
- **Priority / SLA:** High (1-hour response / 4-hour resolution)
- **Status:** `Resolved`

---

## 2. Problem Statement & User Symptoms
- **User Report:** *"Our custom `helpdesk-worker.service` background daemon refuses to stay running after deployment, cycling in an `auto-restart` crash loop with `status=203/EXEC` and writing no entries to `/var/log/helpdesk-worker.log`."*
- **Observed Symptoms:**
  - `systemctl status helpdesk-worker.service --no-pager` showed `Active: activating (auto-restart) (Result: exit-code)` and `Main PID: 40143 (code=exited, status=203/EXEC)`.
  - Service restart counter incremented continuously (`restart counter is at 21`) with zero heartbeat log output.
- **Scope & Impact:** Single Linux host background worker offline; automated health-check heartbeat logging halted.

---

## 3. Troubleshooting Methodology & Diagnostic Steps
1. **Service Unit State & Exit Code Check (`systemctl status`):**
   - **Command Run:** `systemctl status helpdesk-worker.service --no-pager`
   - **Finding:** `systemd` reported `ExecStart=/usr/local/bin/helpdesk-workr.sh (code=exited, status=203/EXEC)`, indicating the service manager failed at the `execve()` step before the script could execute.
   - *Evidence:* 

![ticket-013-before-fault](../assets/screenshots/ticket-013-before-fault.png)
2. **Journal Log Triage & Target Binary Audit (`journalctl` & `ls -l`):**
   - **Command Run:** `sudo journalctl -u helpdesk-worker.service -n 10 --no-pager` and `ls -l /usr/local/bin/helpdesk-worker*`
   - **Finding:** Two compounding faults prevented execution:
     1. `journalctl` logged `Unable to locate executable '/usr/local/bin/helpdesk-workr.sh': No such file or directory` due to a typo in `ExecStart` (`helpdesk-workr.sh` instead of `helpdesk-worker.sh`).
     2. `ls -l` showed `/usr/local/bin/helpdesk-worker.sh` had mode `-rw-r--r--` (`0644`), missing the executable (`+x`) permission bit required by `systemd`.
   - *Evidence:* 

![ticket-013-after-resolved](../assets/screenshots/ticket-013-after-resolved.png)

---

## 4. Root Cause
- **Confirmed Root Cause:** The `helpdesk-worker.service` unit file contained a misspelled `ExecStart` path (`/usr/local/bin/helpdesk-workr.sh`), and the target script `/usr/local/bin/helpdesk-worker.sh` lacked executable permissions (`0644` instead of `0755`), causing `systemd` to abort immediately with `status=203/EXEC`.

---

## 5. Resolution & Verification
- **Action Taken:**
  1. Corrected the `ExecStart` path in `/etc/systemd/system/helpdesk-worker.service`, added executable permissions (`+x`) to the script, reloaded the `systemd` manager configuration, and restarted the service:
     ```bash
     sudo sed -i 's/helpdesk-workr.sh/helpdesk-worker.sh/' /etc/systemd/system/helpdesk-worker.service
     sudo chmod +x /usr/local/bin/helpdesk-worker.sh
     sudo systemctl daemon-reload
     sudo systemctl restart helpdesk-worker.service
     ```
- **Verification Proof:**
  - `systemctl status helpdesk-worker.service --no-pager` confirmed `Active: active (running)` (`Main PID: 41852 (helpdesk-worker)`).
  - `cat /var/log/helpdesk-worker.log` confirmed active heartbeat logging (`[2026-12-08T19:15:57+02:00] Helpdesk worker heartbeat OK`).
  - *Evidence:* 

![ticket-013-after-resolved](../assets/screenshots/ticket-013-after-resolved.png)
  - Cleaned up temporary lab artifacts (`sudo systemctl stop helpdesk-worker.service`, removed the test unit, script, and log file, and ran `sudo systemctl daemon-reload`) after verification.

---

## 6. User Communication Update (Plain English)
> **Message sent to user:**
> "Hi Emmanuel, I resolved the startup failure on `helpdesk-worker.service`. The service configuration file contained a typo in the script filename (`helpdesk-workr.sh`), and the script itself was missing execute permissions. I corrected the `ExecStart` path, applied executable permissions (`+x`), reloaded `systemd`, and verified that the service is now running and writing heartbeat entries to `/var/log/helpdesk-worker.log`."

---

## 7. Prevention & Lessons Learned
- **Preventive Measure:** Validate new or edited `systemd` unit files with `systemd-analyze verify <unit>.service` and verify script permissions (`chmod 0755`) as part of deployment checklists before enabling services.
- **Key Takeaway:** In Linux `systemd` troubleshooting, `status=203/EXEC` almost always points to one of three issues on the `ExecStart` target: a wrong file path, missing `+x` executable permissions, or a missing/invalid `#!/bin/bash` shebang line.