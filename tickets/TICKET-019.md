# TICKET-019: Remote IT Support & Troubleshooting (RDP & VPN Verification)

## Ticket Metadata
| Field | Value |
| :--- | :--- |
| **Ticket ID** | `TICKET-019` |
| **Category** | Remote Access (RDP & VPN) |
| **Method** | `GUI + CLI` |
| **Priority** | High (`Urgent - 2 Hour SLA`) |
| **Target Host** | `DESKTOP-O0JBDNJ` / `DESKTOP-2V0ER6V` (`Win11-Install-Lab`) |
| **Status** | Resolved |

---

## 1. Incident Overview & Symptoms
A remote user (Sales Manager) reported needing urgent IT assistance while off-site, requiring Remote Desktop (`mstsc.exe`) access over TCP/UDP port `3389`. Initial connection attempts encountered network reachability (`DestinationHostUnreachable`) and credential prefix mismatches (`The logon attempt failed`) before authenticating successfully and reaching the remote host certificate verification prompt.

---

## 2. Diagnostic & Resolution Workflow

### Step 1 — GUI Remote Desktop Settings Check (`Settings`)
Opened **Settings → System → Remote Desktop** on `DESKTOP-O0JBDNJ` and confirmed:
- **Remote Desktop:** `On`
- **PC name:** `DESKTOP-O0JBDNJ`
- **Authorized Accounts:** Confirmed local administrator / `Remote Desktop Users` access.

![Remote Desktop Settings GUI](../assets/screenshots/ticket-019-rdp-settings-gui.png)

---

### Step 2 — GUI Firewall Inbound Rule Audit (`wf.msc`)
Opened **Windows Defender Firewall with Advanced Security (`wf.msc`) → Inbound Rules** and verified required Remote Desktop rules are active:
- `Remote Desktop - User Mode (TCP-In)` — Profile: `All` | Enabled: `Yes` | Action: `Allow`
- `Remote Desktop - User Mode (UDP-In)` — Profile: `All` | Enabled: `Yes` | Action: `Allow`
- `Remote Desktop - Shadow (TCP-In)` — Profile: `All` | Enabled: `Yes` | Action: `Allow`

![Windows Firewall RDP Rules GUI](../assets/screenshots/ticket-019-firewall-rdp-gui.png)

---

### Step 3 — CLI Service, Port 3389, VPN & Session Audit (`PowerShell`)
Executed a five-part verification check from an elevated PowerShell session:

```powershell
Get-Service -Name TermService
Get-NetTCPConnection -LocalPort 3389 -State Listen -ErrorAction SilentlyContinue
Test-NetConnection -ComputerName localhost -Port 3389
Get-VpnConnection
qwinsta
```

**Verified Output:**
- **Service (`TermService`):** `Running` (`Remote Desktop Services`)
- **Listening Socket:** Port `3389` listening on both `::` (IPv6) and `0.0.0.0` (IPv4)
- **TCP Reachability:** `ComputerName: localhost` | `RemotePort: 3389` | `TcpTestSucceeded: True`
- **VPN Profiles (`Get-VpnConnection`):** None configured locally (expected in LAN lab; verify corporate VPN or Tailscale routing for off-site access)
- **Session State (`qwinsta`):** `>console` (`User`, ID `1`, `Active`) and `rdp-tcp` (ID `65536`, `Listen`)

![RDP & VPN PowerShell Verification](../assets/screenshots/ticket-019-rdp-vpn-cli.png)

---

### Step 4 — Troubleshooting & Live RDP Connection (`mstsc.exe`)
Resolved three real-world blockers to achieve live remote control:
1. **Console Self-Connection Error:** Initial attempt to connect to the host's own IP (`172.31.x.x`) failed because Windows blocks RDP to an active local console session. Switched target to the remote guest VM's current IPv4 address.
2. **Network Reachability (`DestinationHostUnreachable`):** Confirmed the VM was powered on and reachable on the active subnet (`172.31.x.x`) after verifying its dynamic IPv4 assignment.
3. **Local Account Authentication Prefix (`The logon attempt failed`):** Specified **`.\user`** (explicit local account prefix) with the target machine's password in the Windows Security prompt, bypassing host-domain mismatch and blank-password restrictions.
4. **Certificate Verification Prompt:** Accepted the self-signed RDP certificate issued to **`DESKTOP-2V0ER6V`** (expected in standalone/lab environments when connecting by IP rather than a CA-signed hostname).

> **Tailscale / Remote VPN Note:** When connecting from outside the office over **Tailscale** (`100.x.x.x`), Tailscale provides the encrypted WireGuard network tunnel only—Windows still enforces the same RDP credential prompt (`.\<username>` + password) and certificate verification upon arrival.

![RDP Certificate Verification Prompt](../assets/screenshots/ticket-019-cert-warning.png)

---

## 3. Common Remote Connectivity Remediation Reference
- **Check target reachability:** `Test-NetConnection -ComputerName <target-ip> -Port 3389`
- **Reset a hung/disconnected session:** `qwinsta /server:<target-ip>` followed by `rwinsta <session-id> /server:<target-ip>`
- **Restart Remote Desktop Services:** `Restart-Service -Name TermService -Force`

---

## 4. Verification & End-User Closing Update
- **Technical Verification:** Successfully authenticated as `.\user` via `mstsc.exe` over port `3389`, accepted the `DESKTOP-2V0ER6V` self-signed certificate, and established live remote desktop control.
- **Public Reply to User:**
  - **What happened:** Remote Desktop access to the target workstation was blocked by a combination of dynamic IP addressing and a local account authentication prefix mismatch.
  - **What I did:** Verified `TermService` and inbound firewall rules for port `3389`, confirmed reachability to the target IPv4 address, authenticated using the explicit local account format (`.\user`), and verified the remote host certificate.
  - **What comes next:** Remote control is restored and active. For off-site sessions over Tailscale or corporate VPN, connect to the tunnel first and authenticate with the local account prefix.