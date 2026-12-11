# [TICKET-003] Internal Web Portal Unreachable on Port 8080 Due to Stopped Service and Firewall Drop Rule

## 1. Ticket Metadata
- **Ticket ID:** `TICKET-003`
- **Date / Time Opened:** `2026-12-03 15:25 CAT`
- **Date / Time Resolved:** `2026-12-03 15:43 CAT`
- **Requester (Invented User):** Clarisse Mukamana — Human Resources Department
- **Affected Asset:** `HR-APP-SRV01` (Linux Application Host — `192.168.150.128`)
- **Category:** Application & Host Firewall
- **Priority / SLA:** High (1-hour response / 4-hour resolution)
- **Status:** `Resolved`

---

## 2. Problem Statement & User Symptoms
- **User Report:** *"The internal HR portal at `http://192.168.150.128:8080` stopped loading and times out in the browser, even though regular internet websites work normally."*
- **Observed Symptoms:**
  - `curl -I --connect-timeout 3 http://127.0.0.1:8080` failed with `curl: (28) Connection timed out after 3000 milliseconds`.
  - No active listener was bound to TCP port `8080`.
- **Scope & Impact:** Department-wide internal portal inaccessible; external internet connectivity unaffected.

---

## 3. Troubleshooting Methodology & Diagnostic Steps
1. **Hypothesis 1 — Layer 7 Web Service Stopped:**
   - **Command Run:** `ss -tlnp | grep 8080`
   - **Finding:** Returned empty output, confirming no HTTP daemon was listening on TCP port `8080`.
   - **Isolation Action:** Launched the Python HTTP service (`python3 -m http.server 8080 --directory ~/helpdesk_lab/portal &`, PID `53864`) and verified `0.0.0.0:8080` was `LISTEN`ing via `ss -tlnp | grep 8080`.
   - **Re-Test Result:** Running `curl -I --connect-timeout 3 http://192.168.150.128:8080` still timed out (`Connection timed out after 3010 milliseconds`), proving a secondary network/firewall block.
   - *Evidence:* 

![ticket-003-before-fault](../assets/screenshots/ticket-003-before-fault.png)
2. **Hypothesis 2 — Layer 3/4 Host Firewall Blocking Port 8080:**
   - **Command Run:** `sudo iptables -L INPUT -n --line-numbers`
   - **Finding:** Rule `1` in the `INPUT` chain explicitly dropped all incoming TCP traffic destined for port `8080` (`DROP tcp -- 0.0.0.0/0 0.0.0.0/0 tcp dpt:8080`).
   - *Evidence:* 

![ticket-003-after-resolved](../assets/screenshots/ticket-003-after-resolved.png)

---

## 4. Root Cause
- **Confirmed Root Cause:** A compound two-layer failure prevented access to the internal portal: (1) the web service process bound to TCP port `8080` was not running, and (2) an explicit `iptables` `INPUT` rule (`DROP tcp dpt:8080`) silently discarded incoming connection attempts, causing client requests to time out even after the service was restarted.

---

## 5. Resolution & Verification
- **Action Taken:**
  1. Started the web service listening on `0.0.0.0:8080` (`PID 53864`).
  2. Removed the blocking firewall rule from the `INPUT` chain:
     ```bash
     sudo iptables -D INPUT -p tcp --dport 8080 -j DROP
     ```
- **Verification Proof:**
  - `curl -I http://192.168.150.128:8080` returned `HTTP/1.0 200 OK` (`Server: SimpleHTTP/0.6 Python/3.13.12`) immediately.
  - Cleaned up the temporary lab listener (`pkill -f "http.server 8080"`) after capturing verification screenshots.

---

## 6. User Communication Update (Plain English)
> **Message sent to user:**
> "Hi Clarisse, I resolved the issue preventing access to the internal HR portal. The portal's background web service had stopped running, and a local firewall rule was blocking incoming connections on port 8080. I restarted the portal service, removed the blocking firewall rule, and verified that the page loads normally again."

---

## 7. Prevention & Lessons Learned
- **Preventive Measure:** Configure the web application as a managed `systemd` service with `Restart=on-failure` so it recovers automatically after crashes, and require change-control review before modifying `iptables` `INPUT` rules.
- **Key Takeaway:** When `curl` hangs with a timeout rather than an immediate `Connection refused`, suspect a silent packet drop (`DROP` firewall rule) rather than just a stopped daemon.