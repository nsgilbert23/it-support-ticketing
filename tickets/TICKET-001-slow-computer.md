# [TICKET-001] Slow Boot Performance and Application Lag After Login

## 1. Ticket Metadata
- **Ticket ID:** `TICKET-001`
- **Date / Time Opened:** `2026-12-04 09:15 CAT`
- **Date / Time Resolved:** `2026-12-04 09:50 CAT`
- **Requester (Invented User):** Aline Uwase — Finance Department
- **Affected Asset:** `FIN-LAPTOP-01` (Lenovo 83HD, Windows 11)
- **Category:** OS Performance
- **Priority / SLA:** Medium (4-hour response / 8-hour resolution)
- **Status:** `Resolved`

---

## 2. Problem Statement & User Symptoms
- **User Report:** *"My laptop becomes sluggish right after I sign in, and opening my browser or desktop apps takes much longer than usual."*
- **Observed Symptoms:**
  - High number of background applications launching automatically at user logon.
  - Physical memory utilization at `75%` during light browsing (`2,398.9 MB` consumed by Google Chrome across 24 sub-processes).
- **Scope & Impact:** Single user affected; work slowed down during morning startup, though core applications remain functional.

---

## 3. Troubleshooting Methodology & Diagnostic Steps
1. **Initial Triage & Baseline Hardware Check:**
   - Verified system specifications (`Intel Core 7 240H`, `16 GB RAM`, `512 GB NVMe SSD`) and confirmed `Last BIOS time` in Task Manager was `4.1 seconds`, ruling out firmware/POST delays.
2. **Hypothesis 1 — Excess Startup Load & Memory Contention:**
   - **Test / Tool Used:** Inspected **Task Manager → Startup apps** and **Processes** tabs, plus **Resource Monitor → Memory & Disk**.
   - **Finding:** Multiple non-essential consumer and utility applications (`BlueStacksServices`, `Power Automate Desktop`, `XBOX`, `IDMan`, `WhatsApp`, `Microsoft Teams`, `OneDrive`) were enabled at startup. Resource Monitor confirmed `75%` physical memory usage with `0 Hard Faults/sec` and healthy disk activity (`7 MB/sec` Disk I/O, `2%` Highest Active Time), ruling out SSD failure or severe RAM exhaustion.
   - *Evidence:* 

![ticket-001-startup-apps](../assets/screenshots/ticket-001-startup-apps.png) and 

![ticket-001-resource-monitor](../assets/screenshots/ticket-001-resource-monitor.png)
3. **Hypothesis 2 — Underlying OS or Driver Faults:**
   - **Test / Tool Used:** Filtered **Event Viewer → Windows Logs → System** for `Critical` and `Error` events and inspected **Device Manager**.
   - **Finding:** Physical network (`Intel Wi-Fi 6 AX203`) and display adapters reported no errors. System log showed `Event ID 7031` (`Service Control Manager` — `WpnUserService` auto-restarted after unexpected termination), which is a minor background notification service recovery rather than a system-wide crash.
   - *Evidence:* 

![ticket-001-event-viewer](../assets/screenshots/ticket-001-event-viewer.png)

---

## 4. Root Cause
- **Confirmed Root Cause:** Post-login slowdown was caused by excessive non-essential applications launching simultaneously at user sign-in (`BlueStacksServices`, `Power Automate Desktop`, `XBOX`, `IDMan`), creating unnecessary background CPU/RAM overhead right after login.

---

## 5. Resolution & Verification
- **Action Taken:**
  1. Opened **Task Manager → Startup apps** and disabled non-essential startup entries (`BlueStacksServices`, `Power Automate Desktop`, `XBOX`, `IDMan`), while keeping core security (`SecurityHealthSystray`) and required work sync tools intact.
  2. Closed unused background browser tabs and restarted the workstation to verify clean logon behavior.
- **Verification Proof:**
  - Confirmed startup entries reflect `Disabled` status and system responsiveness immediately after Windows sign-in returned to normal baseline with low idle CPU/Disk utilization.

---

## 6. User Communication Update (Plain English)
> **Message sent to user:**
> "Hi Aline, I checked your laptop and confirmed that the hardware and SSD are healthy, so there is no hardware fault. The slowdown after sign-in was caused by several unnecessary background apps launching automatically every time you log in. I disabled those non-essential startup programs while keeping your security and work tools active. Please restart your laptop once more and let me know if sign-in and app launch speeds feel noticeably faster."

---

## 7. Prevention & Lessons Learned
- **Preventive Measure:** Audit startup applications quarterly and advise users not to install unapproved consumer utilities (such as Android emulators or download managers) on work laptops.
- **Key Takeaway:** Checking `0 Hard Faults/sec` and `Highest Active Time` in Resource Monitor quickly distinguishes startup software bloat from true RAM exhaustion or failing storage.