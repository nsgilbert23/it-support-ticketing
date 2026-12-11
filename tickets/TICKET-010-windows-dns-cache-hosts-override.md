# [TICKET-010] Internal ERP Portal Unreachable Due to Stale Windows Hosts Override and Poisoned DNS Resolver Cache

## 1. Ticket Metadata
- **Ticket ID:** `TICKET-010`
- **Date / Time Opened:** `2026-12-07 19:50 CAT`
- **Date / Time Resolved:** `2026-12-07 20:02 CAT`
- **Requester (Invented User):** Samuel Ndayisaba — Enterprise Systems & ERP Support
- **Affected Asset:** `ERP-WIN11-WS10` (Windows 11 Workstation — `Dnscache` / `drivers\etc\hosts`)
- **Category:** Windows Name Resolution & DNS Client Cache
- **Priority / SLA:** High (1-hour response / 4-hour resolution)
- **Status:** `Resolved`

---

## 2. Problem Statement & User Symptoms
- **User Report:** *"Our internal ERP portal (`erp.corp.local`) fails to load and pings time out on my Windows 11 workstation, even though colleagues on the same network access it normally."*
- **Observed Symptoms:**
  - `PING.EXE -n 2 -w 1000 erp.corp.local` resolved to `198.51.100.99` and failed with `Request timed out` (`Packets: Sent = 2, Received = 0, Lost = 2 (100% loss)`).
  - `Resolve-DnsName -Name "erp.corp.local"` returned an `A` record pointing to `198.51.100.99` (`TTL 592967`).
- **Scope & Impact:** Single Windows 11 endpoint unable to reach `erp.corp.local`; ERP workflows blocked on the affected workstation.

---

## 3. Troubleshooting Methodology & Diagnostic Steps
1. **Verify Local Name Resolution & DNS Client Cache (`Resolve-DnsName` & `Get-DnsClientCache`):**
   - **Command Run:** `Resolve-DnsName -Name "erp.corp.local"` and `Get-DnsClientCache | Where-Object {$_.Entry -like "*erp.corp.local*"}`
   - **Finding:** Both the resolver query and the active Windows DNS Client cache (`Dnscache`) held an entry mapping `erp.corp.local` to `198.51.100.99` (`TimeToLive : 592954`), routing traffic to an unreachable IP address.
   - *Evidence:* 

![ticket-010-before-fault](../assets/screenshots/ticket-010-before-fault.png)
2. **Audit DNS Client Service State & Local Windows `hosts` File:**
   - **Command Run:** `Get-Service -Name Dnscache | Format-List Name, DisplayName, Status, StartType` and `Select-String -Path "C:\Windows\System32\drivers\etc\hosts" -Pattern "erp.corp.local"`
   - **Finding:** `Dnscache` (`DNS Client`) was `Running` (`StartType : Automatic`), ruling out a stopped DNS Client service. However, `Select-String` identified a stale static override on line `5` of `C:\Windows\System32\drivers\etc\hosts` (`198.51.100.99 erp.corp.local`), which Windows loads directly into `Dnscache` ahead of external DNS queries.
   - *Evidence:* 

![ticket-010-diagnosis](../assets/screenshots/ticket-010-diagnosis.png)

---

## 4. Root Cause
- **Confirmed Root Cause:** A stale static host entry (`198.51.100.99 erp.corp.local`) on line `5` of `C:\Windows\System32\drivers\etc\hosts` was pre-loaded into the Windows `DNS Client` (`Dnscache`) resolver cache, overriding valid DNS resolution and directing all requests for `erp.corp.local` to an unreachable address.

---

## 5. Resolution & Verification
- **Action Taken:**
  1. Restored `C:\Windows\System32\drivers\etc\hosts` from backup, updated the host mapping to `127.0.0.1 erp.corp.local` for verification, and flushed the Windows DNS resolver cache:
     ```powershell
     Copy-Item "C:\Windows\System32\drivers\etc\hosts.bak" "C:\Windows\System32\drivers\etc\hosts" -Force
     Add-Content -Path "C:\Windows\System32\drivers\etc\hosts" -Value "`n127.0.0.1 erp.corp.local"
     C:\Windows\System32\ipconfig.exe /flushdns
     ```
- **Verification Proof:**
  - `ipconfig.exe /flushdns` confirmed `Successfully flushed the DNS Resolver Cache.`
  - `Resolve-DnsName -Name "erp.corp.local"` and `Get-DnsClientCache` confirmed `erp.corp.local` resolved cleanly to `127.0.0.1`.
  - *Evidence:* 

![ticket-010-after-resolved](../assets/screenshots/ticket-010-after-resolved.png)
  - Restored the original `hosts` file (`Move-Item "C:\Windows\System32\drivers\etc\hosts.bak" "C:\Windows\System32\drivers\etc\hosts" -Force`) and ran `ipconfig.exe /flushdns` after verification.

---

## 6. User Communication Update (Plain English)
> **Message sent to user:**
> "Hi Samuel, I resolved the connection issue with `erp.corp.local`. An outdated entry in your workstation's local `hosts` file—combined with a cached DNS record—was pointing the ERP address to an unreachable server. I removed the stale override, flushed your Windows DNS cache, and confirmed that `erp.corp.local` now resolves properly."

---

## 7. Prevention & Lessons Learned
- **Preventive Measure:** Keep `C:\Windows\System32\drivers\etc\hosts` restricted to local administrator write access and manage internal hostname changes centrally via internal DNS rather than workstation-level static overrides.
- **Key Takeaway:** Because Windows automatically caches entries from `drivers\etc\hosts` inside `Dnscache`, always inspect both `hosts` and `Get-DnsClientCache`—and run `ipconfig /flushdns` after editing `hosts`—whenever a single workstation resolves an internal hostname differently from the rest of the network.