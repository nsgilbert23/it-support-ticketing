# [TICKET-002] Complete Loss of Internet and DNS Resolution Due to Invalid Default Gateway and Broken Resolver

## 1. Ticket Metadata
- **Ticket ID:** `TICKET-002`
- **Date / Time Opened:** `2026-12-03 14:40 CAT`
- **Date / Time Resolved:** `2026-12-03 15:08 CAT`
- **Requester (Invented User):** Jean-Paul Mugisha — Operations Department
- **Affected Asset:** `OPS-LINUX-WS02` (Kali Linux Workstation on VMware NAT)
- **Category:** Network & Connectivity
- **Priority / SLA:** High (1-hour response / 4-hour resolution)
- **Status:** `Resolved`

---

## 2. Problem Statement & User Symptoms
- **User Report:** *"My network icon says I am connected, but every website fails with 'This site can't be reached' and terminal updates cannot connect."*
- **Observed Symptoms:**
  - `ping -c 3 8.8.8.8` failed with `Destination Host Unreachable` (`100% packet loss`).
  - `nslookup example.com` failed with `;; communications error to 100.100.100.100#53: timed out` and `no servers could be reached`.
  - `ping -c 3 google.com` returned `Temporary failure in name resolution`.
- **Scope & Impact:** Single Linux workstation isolated from external internet and internal/external name resolution; work completely blocked for web and cloud tools.

---

## 3. Troubleshooting Methodology & Diagnostic Steps
1. **Layer 1/2 Interface & IP Verification:**
   - **Command Run:** `ip -4 addr show eth0`
   - **Finding:** Interface `eth0` was `UP` with valid NAT IPv4 address `192.168.150.128/24`, confirming the virtual link and local subnet assignment were intact.
2. **Hypothesis 1 — Layer 3 Default Gateway Misconfiguration:**
   - **Command Run:** `ip route` and `ping -c 3 8.8.8.8`
   - **Finding:** The routing table pointed the default route to an invalid TEST-NET IP (`192.0.2.254`) instead of the subnet's NAT gateway (`192.168.150.2`), causing `Destination Host Unreachable`.
   - **Isolation Test:** Replaced the default route with `192.168.150.2` and re-ran `ping -c 3 8.8.8.8`. External IP ICMP replies succeeded (`64 bytes from 8.8.8.8: ttl=128`), confirming Layer 3 IP routing was restored.
   - *Evidence:* 

![ticket-002-before-fault](../assets/screenshots/ticket-002-before-fault.png)
3. **Hypothesis 2 — Layer 7 DNS Resolver / Upstream Forwarder Failure:**
   - **Command Run:** `nslookup example.com` and `cat /etc/resolv.conf`
   - **Finding:** Even after restoring IP routing to `8.8.8.8`, domain lookups still timed out against Tailscale MagicDNS (`100.100.100.100#53`) because `/etc/resolv.conf` lacked a valid upstream NAT DNS forwarder (`192.168.150.2`).
   - *Evidence:* 

![ticket-002-after-resolved](../assets/screenshots/ticket-002-after-resolved.png)

---

## 4. Root Cause
- **Confirmed Root Cause:** A compound two-layer network misconfiguration: (1) an invalid default gateway (`192.0.2.254`) blocked outbound Layer 3 routing to the `192.168.150.2` NAT gateway, and (2) `/etc/resolv.conf` lacked a valid upstream DNS nameserver (`192.168.150.2`), preventing DNS queries from resolving domain names even after IP connectivity was restored.

---

## 5. Resolution & Verification
- **Action Taken:**
  1. Removed the invalid default route and restored the valid NAT gateway:
     ```bash
     sudo ip route del default
     sudo ip route add default via 192.168.150.2 dev eth0
     ```
  2. Configured `/etc/resolv.conf` to use the local NAT DNS relay (`192.168.150.2`):
     ```bash
     echo "nameserver 192.168.150.2" | sudo tee /etc/resolv.conf
     ```
- **Verification Proof:**
  - `ping -c 3 google.com` resolved `google.com` (`192.178.202.139`) and received ICMP echo replies (`ttl=128`).
  - `nslookup example.com` returned valid A records (`172.66.147.243`, `104.20.23.154`) with zero timeouts.

---

## 6. User Communication Update (Plain English)
> **Message sent to user:**
> "Hi Jean-Paul, I resolved your internet connection issue. Although your workstation showed as connected to the local network, its gateway route to the internet and its domain-name lookup settings were pointing to invalid addresses. I restored the proper gateway and DNS server settings, and confirmed that websites and network tools now load normally."

---

## 7. Prevention & Lessons Learned
- **Preventive Measure:** Use DHCP lease renewal (`sudo dhclient -r eth0 && sudo dhclient eth0` or `sudo systemctl restart NetworkManager`) after manual network changes so both the default gateway and `/etc/resolv.conf` persist cleanly across reboots.
- **Key Takeaway:** Always test raw IP reachability (`ping 8.8.8.8`) before DNS (`nslookup`)—separating Layer 3 routing from Layer 7 name resolution prevents wasting time troubleshooting DNS when the default gateway is down.