# [TICKET-004] Workstation Isolated on APIPA (169.254.x.x) Address Due to Disabled DHCP Client Configuration

## 1. Ticket Metadata
- **Ticket ID:** `TICKET-004`
- **Date / Time Opened:** `2026-12-04 17:05 CAT`
- **Date / Time Resolved:** `2026-12-04 17:24 CAT`
- **Requester (Invented User):** Patrick Niyonzima — Procurement Department
- **Affected Asset:** `PROC-LINUX-WS04` (Linux Workstation on VMware NAT)
- **Category:** Network & DHCP Addressing
- **Priority / SLA:** High (1-hour response / 4-hour resolution)
- **Status:** `Resolved`

---

## 2. Problem Statement & User Symptoms
- **User Report:** *"My workstation lost both internal network and internet access after a network change—the wired connection icon shows connected, but nothing loads."*
- **Observed Symptoms:**
  - `ping -c 2 192.168.150.2` returned `ping: connect: Network is unreachable`.
  - Interface `eth0` displayed an automatic private IPv4 address (`169.254.197.29/16`) instead of a valid `192.168.150.0/24` subnet lease.
  - `ip route` contained no `default via` gateway entry.
- **Scope & Impact:** Single workstation unable to communicate with the local gateway (`192.168.150.2`) or external networks; all cloud and internal network tasks blocked.

---

## 3. Troubleshooting Methodology & Diagnostic Steps
1. **Layer 1/2 Physical Link & Interface Addressing Check:**
   - **Command Run:** `ip addr show` and `ip route`
   - **Finding:** Interface `eth0` reported `state UP`, ruling out a disconnected virtual cable or disabled NIC. However, `eth0` held a link-local APIPA address (`169.254.197.29/16`) with only local link routes (`169.254.0.0/16` and `224.0.0.0/4`) and zero default gateway, indicating the host was not obtaining a DHCP lease.
   - *Evidence:* 

![ticket-004-before-fault](../assets/screenshots/ticket-004-before-fault.png)
2. **Hypothesis — NetworkManager Profile Misconfigured Away From DHCP:**
   - **Command Run:** `nmcli -t -f NAME,DEVICE connection show --active` and `nmcli -f ipv4.method connection show "Wired connection 1"`
   - **Finding:** The active NetworkManager profile `"Wired connection 1"` bound to `eth0` had `ipv4.method` set to `link-local` instead of `auto`, forcing the OS to self-assign an APIPA address rather than requesting a DHCP lease from the local DHCP server.
   - *Evidence:* 

![ticket-004-after-resolved](../assets/screenshots/ticket-004-after-resolved.png)

---

## 4. Root Cause
- **Confirmed Root Cause:** The NetworkManager connection profile `"Wired connection 1"` for `eth0` was configured with `ipv4.method: link-local` instead of `auto` (DHCP). Because the workstation never sent DHCP discovery requests, it fell back to a non-routable APIPA address (`169.254.197.29/16`) with no default gateway.

---

## 5. Resolution & Verification
- **Action Taken:**
  1. Switched the IPv4 configuration method back to automatic DHCP (`auto`) and re-activated the connection profile:
     ```bash
     sudo nmcli connection modify "Wired connection 1" ipv4.method auto
     sudo nmcli connection up "Wired connection 1"
     ```
- **Verification Proof:**
  - `ip -4 addr show` confirmed `eth0` dynamically leased `192.168.150.128/24` (`scope global dynamic`, `valid_lft 1746sec`).
  - `ip route` confirmed `default via 192.168.150.2 dev eth0 proto dhcp` was automatically restored.
  - `ping -c 3 8.8.8.8` succeeded with `3 packets transmitted, 3 received, 0% packet loss` (`avg 31.45 ms`).

---

## 6. User Communication Update (Plain English)
> **Message sent to user:**
> "Hi Patrick, I resolved your network outage. Even though your wired adapter was physically connected, your workstation's network profile was set to a local-only fallback mode instead of automatically requesting a network address from our server. I switched your network settings back to automatic DHCP, verified that your workstation received a valid IP address and gateway route, and confirmed internet access is working normally."

---

## 7. Prevention & Lessons Learned
- **Preventive Measure:** Restrict standard user permissions from modifying NetworkManager connection profiles (`org.freedesktop.NetworkManager.settings.modify.system`) so IPv4 settings cannot accidentally be switched from `auto` to `link-local`.
- **Key Takeaway:** Seeing any `169.254.x.x` (APIPA) address alongside a missing `default` route immediately isolates the fault to DHCP acquisition failure rather than physical link or upstream router issues.