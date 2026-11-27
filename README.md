# IT Support & Help Desk Lab (`it-support-ticketing`)

**Technician:** Gilbert Nsengimana (`@nsgilbert23`)  
**Track:** Remote-Ready IT Roadmap — Phase 1 (IT Support & Help Desk)  
**Environment:** Windows 11 Host, Windows Virtual Machines, GLPI / osTicket

---

## 1. Problem & Goal
Remote IT Support and Help Desk roles require verifiable proof that a technician can triage user issues systematically, diagnose unfamiliar operating system and network faults, document root causes clearly, and communicate solutions in plain English[cite: 1, 7].

This repository serves as a hands-on support lab and ticketing portfolio featuring:
- Standardized incident/service-request ticketing templates and SLA tracking
- Workstation hardware/OS baselining and Windows installation/recovery documentation
- **15 resolved end-to-end support tickets** covering performance bottlenecks, DNS/DHCP/IP connectivity failures, user accounts, printers, software errors, and malware remediation
- Plain-English end-user troubleshooting guides

---

## 2. Lab Architecture & Support Workflow
*(Add your exported workflow/VM topology diagram from `app.diagrams.net` here once created)*

```text
[End User Report] 
       │
       ▼
[1. Triage & Categorize] ──► Priority / SLA Assignment
       │
       ▼
[2. Reproduce & Diagnose] ──► Task Manager | Event Viewer | Device Manager | ipconfig/nslookup
       │
       ▼
[3. Root Cause & Fix] ──► Apply Resolution in Windows VM / Lab Environment
       │
       ▼
[4. Verify & Document] ──► Evidence Screenshots + Plain-English User Update[cite: 3, 7, 8]
