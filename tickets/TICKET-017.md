# TICKET-017: External Monitor Not Detected

- **Category:** Display & Peripherals
- **Method:** `GUI`
- **Priority:** Normal (`Normal - 8 Hour SLA`)
- **Status:** Resolved

## Symptoms
External monitor connected over HDMI/DisplayPort showed **No Signal** while the laptop built-in screen worked normally.

## Triage & Resolution Steps
1. Pressed **`Win + P`** to verify projection mode was set to **Duplicate** or **Extend** instead of **PC screen only**.
   - ![Project Menu](../assets/screenshots/ticket-017-project-menu.png)
2. Opened **Device Manager → Display adapters** and confirmed `Intel(R) Graphics` was active with no error badge (`Code 22`/`43`).
   - ![Display Adapter](../assets/screenshots/ticket-017-display-adapter.png)
3. Inspected **Intel(R) Graphics Properties → Driver** tab (`Driver Version: 32.0.101.7076`, `Driver Date: 24/09/2025`) to confirm **Roll Back Driver** availability in case of driver regression.
   - ![GPU Driver Tab](../assets/screenshots/ticket-017-gpu-driver-tab.png)

## Verification
External display detected properly at native resolution in **Settings → System → Display**.