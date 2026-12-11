# [TICKET-005] SSH Key Authentication Rejected Due to Overly Permissive .ssh File Modes (StrictModes)

## 1. Ticket Metadata
- **Ticket ID:** `TICKET-005`
- **Date / Time Opened:** `2026-12-04 17:48 CAT`
- **Date / Time Resolved:** `2026-12-04 17:58 CAT`
- **Requester (Invented User):** Eric Habimana — DevOps & Release Engineering
- **Affected Asset:** `BUILD-LINUX-SRV02` (Linux Build Host — `127.0.0.1` / `192.168.150.128`)
- **Category:** Linux Access & Permissions
- **Priority / SLA:** High (1-hour response / 4-hour resolution)
- **Status:** `Resolved`

---

## 2. Problem Statement & User Symptoms
- **User Report:** *"Our automated deployment user (`dev_deploy`) suddenly fails with `Permission denied (publickey,password)` when connecting over SSH, even though the ED25519 private key file has not changed."*
- **Observed Symptoms:**
  - `ssh -o PasswordAuthentication=no -i ~/helpdesk_lab/ssh_test/deploy_key dev_deploy@127.0.0.1` was immediately rejected with `Permission denied (publickey,password)`.
  - Service listener check confirmed `sshd` (`PID 49689`) was running and listening on `0.0.0.0:22` and `::22`.
- **Scope & Impact:** Automated deployment pipeline and SSH login blocked for service account `dev_deploy`; other system users unaffected.

---

## 3. Troubleshooting Methodology & Diagnostic Steps
1. **Service Availability & Daemon Log Inspection:**
   - **Command Run:** `sudo journalctl -u ssh -n 15 --no-pager`
   - **Finding:** `ssh.service` was active on TCP port `22`, but `sshd-session[60071]` logged an explicit security rejection:
     `Authentication refused: bad ownership or modes for file /home/dev_deploy/.ssh/authorized_keys`
   - *Evidence:* 

![ticket-005-before-fault](../assets/screenshots/ticket-005-before-fault.png)
2. **File & Directory Permission Audit:**
   - **Command Run:** `sudo ls -ld /home/dev_deploy /home/dev_deploy/.ssh` and `sudo ls -la /home/dev_deploy/.ssh`
   - **Finding:** While `/home/dev_deploy` had `drwx------` (`0700`), both `/home/dev_deploy/.ssh` (`drwxrwxrwx`) and `/home/dev_deploy/.ssh/authorized_keys` (`-rwxrwxrwx`) had `0777` world-writable permissions, violating OpenSSH `StrictModes` security checks.
   - *Evidence:* 

![ticket-005-after-resolved](../assets/screenshots/ticket-005-after-resolved.png)

---

## 4. Root Cause
- **Confirmed Root Cause:** Overly permissive `0777` permissions were applied recursively to `/home/dev_deploy/.ssh` and `authorized_keys`. Because OpenSSH enforces `StrictModes yes` by default to prevent unauthorized users from injecting public keys into world-writable directories, `sshd` refused the `authorized_keys` file and rejected key-based authentication.

---

## 5. Resolution & Verification
- **Action Taken:**
  1. Restricted `.ssh` directory permissions to owner-only (`0700`), set `authorized_keys` to owner read/write only (`0600`), and verified ownership:
     ```bash
     sudo chmod 700 /home/dev_deploy/.ssh
     sudo chmod 600 /home/dev_deploy/.ssh/authorized_keys
     sudo chown -R dev_deploy:dev_deploy /home/dev_deploy/.ssh
     ```
- **Verification Proof:**
  - Executed `ssh -o PasswordAuthentication=no -i ~/helpdesk_lab/ssh_test/deploy_key dev_deploy@127.0.0.1 "whoami && hostname"` — authenticated cleanly without password fallback and returned `dev_deploy` and `kali`.
  - Removed temporary lab user (`sudo userdel -r dev_deploy`) and key files (`rm -rf ~/helpdesk_lab/ssh_test`) after verification.

---

## 6. User Communication Update (Plain English)
> **Message sent to user:**
> "Hi Eric, I resolved the SSH login failure for the `dev_deploy` account. The permissions on the account's `.ssh` folder and `authorized_keys` file had been opened to all users (`777`), which caused the SSH security policy to automatically block key-based logins. I tightened the folder and key file permissions back to owner-only access (`700` and `600`) and verified that automated key login now succeeds."

---

## 7. Prevention & Lessons Learned
- **Preventive Measure:** Never run recursive `chmod -R 777` commands to troubleshoot access errors; enforce standard SSH key permissions (`0700` for `~/.ssh` and `0600` for `authorized_keys`) in deployment provisioning scripts.
- **Key Takeaway:** When client-side SSH shows `Permission denied (publickey)` despite a valid keypair, always check server-side `journalctl -u ssh` or `/var/log/auth.log` first—`sshd` states the exact `StrictModes` violation immediately.