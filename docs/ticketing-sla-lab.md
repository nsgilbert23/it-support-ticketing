# Self-Hosted Ticketing & SLA Lab (osTicket + Docker)

## Objective
Deploy a containerized **osTicket** help desk instance on Kali Linux to practice tier-1/tier-2 incident intake, priority triage, Service Level Agreement (SLA) enforcement, and structured user communication.

---

## Architecture & Deployment
- **Host Environment:** Kali Linux VM (`127.0.0.1:8085`)
- **Stack:** `docker-compose` orchestrating `devinsolutions/osticket:latest` (Apache/PHP-FPM) and `mariadb:10.11` with persistent volume storage (`db_data`).
- **Access Endpoint:** `http://127.0.0.1:8085/scp` (Staff Control Panel)

---

## SLA Plans & Help Topic Mapping
To enforce measurable response and resolution targets, three SLA tiers were configured and bound to specific Help Topics:

| Help Topic | Default Priority | Assigned SLA Plan | Resolution Window | Target Incident Class |
| :--- | :--- | :--- | :--- | :--- |
| **Printing & Services** | High | `Urgent - 2 Hour SLA` | 2 Hours | Core department service outages (e.g., Print Spooler dependency failure) |
| **Access & Permissions** | Normal | `Normal - 8 Hour SLA` | 8 Hours | NTFS ACL conflicts, group permissions, and shared drive lockouts |
| **Workstation Performance** | Low | `Low - 24 Hour SLA` | 24 Hours | Non-blocking startup latency and routine system health checks |

---

## Simulated Ticket Lifecycle & Evidence

### 1. Multi-Priority Queue Triage
Three simulated incidents were logged across separate priority tiers, claimed by an active technician (`Gilbert NSG`), and queued against their respective SLA timers:
- **Ticket `#126958` (High):** *Payroll Printer Queue Frozen* — Grace Mukamana (`Printing & Services`)
- **Ticket `#651715` (Normal):** *Access Denied on `D:\Payroll`* — Jean-Paul Habimana (`Access & Permissions`)
- **Ticket `#237528` (Low):** *Laptop Boot Takes 6 Minutes* — Alice Uwase (`Workstation Performance`)

![osTicket Open Queue](../assets/screenshots/osticket-open-queue.png)

### 2. Ticket Resolution & Audit Trail (`#126958`)
- **Root Cause & Fix:** Restored the broken Print Spooler service dependency (`sc.exe config Spooler depend= RPCSS`) and cleared locked spooler queue files (`C:\Windows\System32\spool\PRINTERS\*`).
- **SLA & Closure Verification:** Resolved within the **Urgent - 2 Hour SLA** window (logged at `4:34 PM`, closed at `5:01 PM` — **27 minutes total resolution time**).

![osTicket Resolved Thread](../assets/screenshots/osticket-resolved-thread.png)
