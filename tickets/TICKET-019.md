# TICKET-019: Remote IT Support & Troubleshooting (RDP, VPN & Quick Assist)

## Ticket Metadata
| Field | Value |
| :--- | :--- |
| **Ticket ID** | `TICKET-019` |
| **Category** | Remote Access (RDP, VPN & Quick Assist) |
| **Method** | `GUI + CLI` |
| **Priority** | High (`Urgent - 2 Hour SLA`) |
| **Target Host** | `DESKTOP-O0JBDNJ` / `DESKTOP-2V0ER6V` (`Win11-Install-Lab`) |
| **Status** | Resolved |

---

## 1. Incident Overview & Symptoms
A remote user (Sales Manager) reported needing urgent IT assistance while off-site, requiring Remote Desktop (`mstsc.exe`) access over TCP/UDP port `3389` as well as attended screen sharing for live collaboration. Initial RDP attempts encountered network reachability (`DestinationHostUnreachable`) and credential prefix mismatches (`The logon attempt failed`) before authenticating successfully and reaching the remote host certificate verification prompt. For user-requested live support without locking the user's screen, **Windows Quick Assist** (`Win + Ctrl + Q`) was also verified after restoring VM internet access via Hyper-V's `Default Switch`.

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

### Step 5 — Attended Remote Support via Quick Assist (`Win + Ctrl + Q`)
When an end user needs urgent live assistance without locking their screen (e.g., collaborating on a sales report), **Windows Quick Assist** provides consent-based screen sharing without requiring port `3389` or a VPN.

- **Hyper-V VM Networking Prerequisite:** `Win11-Install-Lab` does not expose a virtual Wi-Fi adapter; it virtualizes the host's network as wired Ethernet. Switched the VM's network adapter to **`Default Switch`** to restore NAT internet access so Quick Assist could reach Microsoft's relay servers.
- **Security Code Handshake:** Launched Quick Assist (`Win + Ctrl + Q`) → **Help someone** on the technician PC (`NSG-LAPTOP-332V`) and generated a temporary 6-digit security code (`25P0CG`).

![Quick Assist 6-Digit Security Code](../assets/screenshots/ticket-019-quick-assist-code.png)

- **User Consent & Live Control:** Entered the code on the remote machine under **Get help**, approved sharing, and accepted the **Request control** prompt. Verified active full control (`nsengimana g. has control` / `Stop control` active on the toolbar) and opened **`services.msc`** remotely on the target desktop to inspect services live.

![Quick Assist Active Control Session](../assets/screenshots/ticket-019-quick-assist-control.png)

---

## 3. Common Remote Connectivity Remediation Reference
- **Check target reachability:** `Test-NetConnection -ComputerName <target-ip> -Port 3389`
- **Reset a hung/disconnected session:** `qwinsta /server:<target-ip>` followed by `rwinsta <session-id> /server:<target-ip>`
- **Restart Remote Desktop Services:** `Restart-Service -Name TermService -Force`

### Attended vs. Unattended Remote Support Reference
| Method | User Consent Required? | Locks User Screen? | Best Use Case |
| :--- | :--- | :--- | :--- |
| **RDP (`mstsc.exe` / Port `3389`)** | No (uses `.\user` credentials) | Yes | Unattended admin tasks or when user is away |
| **Quick Assist (`Win + Ctrl + Q`)** | Yes (6-digit code + **Allow**) | No (shared view) | Urgent live troubleshooting with the user watching |
| **RDP Shadowing (`mstsc /shadow`)** | Optional (configurable via GPO) | No (shared view) | Internal corporate LAN/domain support |

---

## 4. Verification & End-User Closing Update
- **Technical Verification:** Verified both **unattended RDP** (authenticated as `.\user` via `mstsc.exe` over port `3389`, accepted the `DESKTOP-2V0ER6V` certificate) and **attended Quick Assist** (code `25P0CG`, live control confirmed inside `services.msc`).
- **Public Reply to User:**
  - **What happened:** Remote access required resolving a dynamic IP mismatch and local account prefix for RDP, and configuring internet access via Hyper-V `Default Switch` for Quick Assist.
  - **What I did:** Verified `TermService` and firewall rules for port `3389`, authenticated to RDP using `.\user`, and established a consent-based Quick Assist session to inspect services live on the target desktop.
  - **What comes next:** Both remote support methods are verified and ready. Use Quick Assist whenever you need to collaborate live on your screen, or RDP (with VPN/Tailscale off-site) for unattended maintenance.
