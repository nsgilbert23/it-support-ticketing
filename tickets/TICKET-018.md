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
Get-PnpDevice -Class USB | Where-Object { $_.Status -ne "OK" } | Select-Object Status, FriendlyName, InstanceId
```

**Observed Output:**
- Identified the failing USB device entry (`Unknown USB Device (Device Descriptor Request Failed)`) with a non-OK status (`Error` / `Code 43`) and recorded its `InstanceId`.

### 3. Targeted Device Reset & Power Setting Fix
1. Restarted the affected USB device instance directly via `pnputil` without rebooting the workstation:
   ```powershell
   pnputil /restart-device "<InstanceId>"
   ```
2. Opened **Control Panel → Power Options → Change plan settings → Change advanced power settings → USB settings → USB selective suspend setting** and set it to **Disabled** to prevent Windows from powering down idle USB hubs.

## Root Cause
Stale/corrupted USB device enumeration state (`Device Descriptor Request Failed`, `Code 43`) aggravated by Windows **USB selective suspend** turning off idle USB hubs.

## Resolution & Verification
1. Restarted the failing USB device via `pnputil /restart-device` and re-ran `Get-PnpDevice -Class USB` to confirm all connected controllers and peripherals report `Status: OK`.
2. Disabled **USB selective suspend** in Power Options to prevent future disconnects.
3. Reconnected the USB peripheral and verified stable detection in Device Manager with no warning icons.