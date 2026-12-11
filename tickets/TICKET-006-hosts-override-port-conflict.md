# [TICKET-006] Internal Intranet Portal Unreachable Due to Stale /etc/hosts Override and Port 8090 Conflict

## 1. Ticket Metadata
- **Ticket ID:** `TICKET-006`
- **Date / Time Opened:** `2026-12-04 18:30 CAT`
- **Date / Time Resolved:** `2026-12-04 18:55 CAT`
- **Requester (Invented User):** Diane Uwimana — Corporate Communications
- **Affected Asset:** `COMM-WEB-SRV03` (Linux Web Host — `127.0.0.1` / `192.168.150.128`)
- **Category:** Name Resolution & Service Port Conflict
- **Priority / SLA:** High (1-hour response / 4-hour resolution)
- **Status:** `Resolved`

---

## 2. Problem Statement & User Symptoms
- **User Report:** *"The internal portal at `http://intranet.corp.local:8090` times out in the browser, and when I tried starting the web service, it crashed with `Address already in use`."*
- **Observed Symptoms:**
  - `curl -I --connect-timeout 3 http://intranet.corp.local:8090` failed with `curl: (28) Connection timed out after 3016 milliseconds`.
  - Starting `python3 -m http.server 8090` failed immediately with `OSError: [Errno 98] Address already in use`.
- **Scope & Impact:** Single internal web server offline; staff unable to access `intranet.corp.local:8090`.

---

## 3. Troubleshooting Methodology & Diagnostic Steps
1. **Hypothesis 1 — Local Name Resolution Override (`/etc/hosts`):**
   - **Command Run:** `getent hosts intranet.corp.local` and `grep -n "intranet.corp.local" /etc/hosts`
   - **Finding:** Line `7` of `/etc/hosts` contained a stale static entry (`198.51.100.44 intranet.corp.local`), overriding local resolution and routing HTTP requests to an unreachable IP instead of `127.0.0.1`.
   - *Evidence:* 

![ticket-006-before-fault](../assets/screenshots/ticket-006-before-fault.png)
2. **Hypothesis 2 — Rogue Process Occupying TCP Port `8090`:**
   - **Command Run:** `ss -tlnp | grep 8090`
   - **Finding:** An orphaned `python3` listener (`pid=84179`) was bound to `0.0.0.0:8090`, blocking the legitimate HTTP server from binding to the port (`Errno 98`).
   - *Evidence:* 

![ticket-006-diagnosis](../assets/screenshots/ticket-006-diagnosis.png)

---

## 4. Root Cause
- **Confirmed Root Cause:** A compound local configuration and process conflict: (1) a stale static entry in `/etc/hosts` pointed `intranet.corp.local` to `198.51.100.44`, causing connection timeouts, and (2) a leftover `python3` socket process (`PID 84179`) remained bound to `0.0.0.0:8090`, preventing the intranet HTTP daemon from starting.

---

## 5. Resolution & Verification
- **Action Taken:**
  1. Restored `/etc/hosts` from backup and mapped `intranet.corp.local` to `127.0.0.1`:
     ```bash
     sudo mv /etc/hosts.bak /etc/hosts
     echo "127.0.0.1 intranet.corp.local" | sudo tee -a /etc/hosts
     ```
  2. Verified the stale listener (`PID 84179`) exited and TCP port `8090` was clear via `ss -tlnp | grep 8090`.
  3. Started the intranet HTTP server (`PID 97903`) on port `8090`:
     ```bash
     python3 -m http.server 8090 --directory ~/helpdesk_lab/intranet &
     ```
- **Verification Proof:**
  - `curl -i http://intranet.corp.local:8090` returned `HTTP/1.0 200 OK` (`Server: SimpleHTTP/0.6 Python/3.13.12`) and `<h1>Corporate Intranet v2 - Healthy</h1>`.
  - *Evidence:* 

![ticket-006-after-resolved](../assets/screenshots/ticket-006-after-resolved.png)
  - Cleaned up temporary lab files (`pkill -f "http.server 8090"`, removed `/etc/hosts` test line, and deleted `~/helpdesk_lab/intranet`).

---

## 6. User Communication Update (Plain English)
> **Message sent to user:**
> "Hi Diane, I resolved the outage affecting `intranet.corp.local:8090`. An outdated host entry was sending traffic to an unreachable IP address, and an orphaned background process was holding port 8090 open so the web service couldn't start. I corrected the host mapping, cleared the port conflict, restarted the intranet service, and confirmed the page loads normally."

---

## 7. Prevention & Lessons Learned
- **Preventive Measure:** Avoid hardcoding temporary test IPs in `/etc/hosts` without cleanup, and run web applications under a `systemd` unit so crashed or duplicate processes are cleanly managed.
- **Key Takeaway:** Always use `getent hosts <hostname>` rather than `nslookup` alone when troubleshooting name resolution—`nslookup` queries DNS directly and ignores `/etc/hosts` overrides, whereas `getent` reflects the OS's actual resolution order (`/etc/nsswitch.conf`).