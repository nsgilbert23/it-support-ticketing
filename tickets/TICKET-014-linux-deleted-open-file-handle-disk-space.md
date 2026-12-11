# [TICKET-014] Root Partition Disk Usage Stays Elevated After Deleting 1 GB Log File (Unlinked Open File Descriptor)

## 1. Ticket Metadata
- **Ticket ID:** `TICKET-014`
- **Date / Time Opened:** `2026-12-08 19:25 CAT`
- **Date / Time Resolved:** `2026-12-08 19:34 CAT`
- **Requester (Invented User):** Diane Mukeshimana — DevOps & Platform Operations
- **Affected Asset:** `API-LNX-SRV03` (Linux API Host — `/` on `/dev/sda1` / `/var/log/helpdesk_sim`)
- **Category:** Linux Storage & File Descriptors
- **Priority / SLA:** High (1-hour response / 4-hour resolution)
- **Status:** `Resolved`

---

## 2. Problem Statement & User Symptoms
- **User Report:** *"Our root volume (`/dev/sda1`) triggered a disk usage spike to 30% (`22G` used). I deleted a 1 GB `api_access.log` file inside `/var/log/helpdesk_sim`, and `du -sh` shows the folder is empty (`4.0K`), yet `df -h /` still reports `22G` used and refuses to release the 1 GB of space."*
- **Observed Symptoms:**
  - `ls -la /var/log/helpdesk_sim` showed an empty directory and `du -sh /var/log/helpdesk_sim` reported `4.0K`.
  - `df -h /` continued reporting `/dev/sda1` at `22G` used / `53G` available (`30%`), showing a `1.0 GB` discrepancy between directory size (`du`) and filesystem block allocation (`df`).
- **Scope & Impact:** Single Linux API host unable to reclaim deleted log storage blocks; risk of root volume exhaustion if unlinked log descriptors accumulate.

---

## 3. Troubleshooting Methodology & Diagnostic Steps
1. **Compare Directory Footprint (`du`) vs. Filesystem Block Usage (`df`):**
   - **Command Run:** `ls -la /var/log/helpdesk_sim`, `du -sh /var/log/helpdesk_sim`, and `df -h /`
   - **Finding:** Although `rm -f /var/log/helpdesk_sim/api_access.log` unlinked the filename from `/var/log/helpdesk_sim` (`du -sh` dropped from `1.1G` to `4.0K`), `df -h /` remained unchanged at `22G` used (`30%`), indicating an active process still held an open file descriptor to the unlinked inode (`2111284`).
   - *Evidence:* 

![ticket-014-before-fault](../assets/screenshots/ticket-014-before-fault.png)
2. **Identify Open Unlinked File Handles (`lsof +L1`):**
   - **Command Run:** `sudo lsof +L1 2>/dev/null | grep helpdesk_sim`
   - **Finding:** `lsof +L1` (files with link count `< 1`) isolated **`python3` (`PID 52740`)** holding file descriptor `3u` (`REG`, `1073741824` bytes, link count `0`) on `/var/log/helpdesk_sim/api_access.log (deleted)`.
   - *Evidence:* 

![ticket-014-after-resolved](../assets/screenshots/ticket-014-after-resolved.png)

---

## 4. Root Cause
- **Confirmed Root Cause:** An active `python3` worker process (`PID 52740`) kept an open read/write file descriptor (`3u`) to `/var/log/helpdesk_sim/api_access.log` after the file was deleted via `rm -f`. Because Linux kernels only deallocate underlying data blocks once all open file descriptors referencing an inode are closed, the `1.0 GB` (`1073741824` bytes) of disk blocks remained allocated until the holding process exited.

---

## 5. Resolution & Verification
- **Action Taken:**
  1. Terminated the background process holding the unlinked file handle (`PID 52740`) so the kernel could release the inode's data blocks:
     ```bash
     sudo pkill -f "api_access.log"
     ```
- **Verification Proof:**
  - `sudo lsof +L1 2>/dev/null | grep helpdesk_sim` returned empty output, confirming zero remaining unlinked file descriptors.
  - `df -h /` confirmed `/dev/sda1` dropped from `22G` used (`53G` avail, `30%`) back to `21G` used (`54G` avail, `29%`), reclaiming the full `1.0 GB`.
  - *Evidence:* 

![ticket-014-after-resolved](../assets/screenshots/ticket-014-after-resolved.png)
  - Removed the empty temporary directory (`sudo rmdir /var/log/helpdesk_sim`) after verification.

---

## 6. User Communication Update (Plain English)
> **Message sent to user:**
> "Hi Diane, I resolved the disk usage discrepancy on `/dev/sda1`. Even though `api_access.log` was deleted from the directory, a running background process (`PID 52740`) was still holding the deleted file open in memory, which prevented Linux from freeing the 1 GB of disk space. I stopped that process, verified the file handle was released, and confirmed your free space is back to normal."

---

## 7. Prevention & Lessons Learned
- **Preventive Measure:** Configure `logrotate` with `copytruncate` or post-rotation service reload signals (`systemctl reload` / `kill -HUP`) instead of deleting active log files directly with `rm`.
- **Key Takeaway:** Whenever `df -h` reports significantly higher disk usage than `du -sh`, run `sudo lsof +L1` immediately to locate `(deleted)` open file descriptors held by long-running processes.