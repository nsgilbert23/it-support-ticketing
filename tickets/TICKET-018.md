# TICKET-018: USB Device Not Recognized (Descriptor Request Failed)

- **Category:** Hardware & Peripherals
- **Method:** `GUI + CLI`
- **Priority:** Normal (`Normal - 8 Hour SLA`)
- **Status:** Resolved

## Symptoms
Connecting USB peripherals triggered intermittent **USB device not recognized** failures and dropped connections.

## Triage & Resolution Steps

### 1. GUI Triage (Device Manager)
Inspected **Device Manager → Universal Serial Bus controllers** and verified `Intel(R) USB 3.10/3.20 eXtensible Host Controller - 1.20` and both `USB Root Hub (USB 3.0)` instances.
- ![USB Controllers](../assets/screenshots/ticket-018-usb-controllers.png)

### 2. CLI Audit (`Get-PnpDevice`)
Queried all USB class devices in PowerShell to surface historical and active non-OK statuses:
```powershell
Get-PnpDevice -Class USB | Format-Table Status, FriendlyName -AutoSize