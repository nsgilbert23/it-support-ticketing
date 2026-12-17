# TICKET-016: Laptop Battery Drain & Power Management Audit

- **Category:** Hardware & Power Management
- **Method:** `GUI + CLI`
- **Priority:** Normal (`Normal - 8 Hour SLA`)
- **Status:** Resolved

## Symptoms
User reported rapid battery drain while idle/asleep and inconsistent charge percentage readings after switching docking stations.

## Triage & Resolution Steps

### 1. GUI Inspection & ACPI Battery Reset
1. Opened **Power Options → Edit Plan Settings → Advanced settings** (`Balanced [Active]`) to review sleep and hard disk idle timeouts.
   - ![Power Options](../assets/screenshots/ticket-016-power-options.png)
2. Opened **Device Manager → Batteries**, right-clicked **Microsoft ACPI-Compliant Control Method Battery**, selected **Uninstall device**, and ran **Scan for hardware changes** to reset corrupted battery gauge reporting.
   - ![ACPI Battery Reset](../assets/screenshots/ticket-016-battery-acpi-reset.png)

### 2. CLI Verification (`powercfg`)
Generated a full battery health report and checked for drivers or processes blocking sleep:
```powershell
powercfg /batteryreport
powercfg /requests