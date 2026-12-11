# [TICKET-009] Workstation Slowdown & High Fan Noise Caused by Runaway Background Script and Unauthorized Startup Entry

## 1. Ticket Metadata
- **Ticket ID:** `TICKET-009`
- **Date / Time Opened:** `2026-12-07 19:32 CAT`
- **Date / Time Resolved:** `2026-12-07 19:43 CAT`
- **Requester (Invented User):** Clarisse Uwase — Customer Experience Team
- **Affected Asset:** `CX-WIN11-WS09` (Windows 11 Workstation — `PID 44080` / `HKCU\...\Run`)
- **Category:** Windows Performance & Startup Management
- **Priority / SLA:** Medium (4-hour response / 8-hour resolution)
- **Status:** `Resolved`

---

## 2. Problem Statement & User Symptoms
- **User Report:** *"My laptop fan is running loudly, apps lag right after sign-in, and the workstation feels sluggish even when I close my browser tabs."*
- **Observed Symptoms:**
  - Elevated background CPU utilization and thermal fan ramp-up during idle periods.
  - A hidden `powershell.exe` instance (`PID 44080`) was allocating ~80–150 MB of working-set memory and executing a continuous mathematical loop.
  - An unauthorized startup command (`HelpdeskTelemetrySim`) was configured to launch automatically at user logon.
- **Scope & Impact:** Single user workstation experiencing degraded responsiveness and elevated CPU/thermal load; productivity slowed across desktop applications.

---

## 3. Troubleshooting Methodology & Diagnostic Steps
1. **Startup Persistence Audit (`Win32_StartupCommand`):**
   - **Command Run:** `Get-CimInstance Win32_StartupCommand | Where-Object {$_.Name -like "*Helpdesk*"} | Select-Object Name, Command, Location`
   - **Finding:** Identified an unauthorized startup entry named `HelpdeskTelemetrySim` executing `powershell.exe -WindowStyle Hidden -Command Start-Sleep 1` from the Current User `Run` registry hive (`HKU\...\Software\Microsoft\Windows\CurrentVersion\Run`).
   - *Evidence:* 

![ticket-009-before-fault](../assets/screenshots/ticket-009-before-fault.png)
2. **Active Process & Command-Line Isolation (`Win32_Process`):**
   - **Command Run:** `Get-CimInstance Win32_Process -Filter "Name = 'powershell.exe'" | Select-Object ProcessId, WorkingSetSize, CommandLine | Format-List`
   - **Finding:** Four `powershell.exe` processes were active. Inspecting `CommandLine` distinguished the legitimate interactive console (`PID 31460`) and VS Code integrated terminals (`PID 19584`, `PID 35784`) from the rogue hidden loop **`PID 44080`** (`-NoProfile -Command "$buf = New-Object Byte[] (150MB); while($true){ [Math]::Sqrt(987654321) | Out-Null }"`).
   - *Evidence:* 

![ticket-009-diagnosis](../assets/screenshots/ticket-009-diagnosis.png)

---

## 4. Root Cause
- **Confirmed Root Cause:** A hidden background PowerShell worker process (`PID 44080`) was running an infinite CPU-intensive loop with a 150 MB byte buffer allocation, paired with a user-level registry `Run` entry (`HelpdeskTelemetrySim`) configured to trigger hidden script execution upon user sign-in.

---

## 5. Resolution & Verification
- **Action Taken:**
  1. Terminated only the verified runaway worker process (`PID 44080`) without disrupting active user shells:
     ```powershell
     Stop-Process -Id 44080 -Force
     ```
  2. Removed the unauthorized `HelpdeskTelemetrySim` startup entry from `HKCU:\Software\Microsoft\Windows\CurrentVersion\Run`:
     ```powershell
     Remove-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run" -Name "HelpdeskTelemetrySim"
     ```
- **Verification Proof:**
  - `Get-CimInstance Win32_StartupCommand | Where-Object {$_.Name -like "*Helpdesk*"}` returned empty output, confirming startup persistence was removed.
  - `Get-Process | Sort-Object CPU -Descending | Select-Object -First 5` confirmed `PID 44080` was terminated and system CPU/memory utilization returned to normal idle levels.
  - *Evidence:* 

![ticket-009-after-resolved](../assets/screenshots/ticket-009-after-resolved.png)

---

## 6. User Communication Update (Plain English)
> **Message sent to user:**
> "Hi Clarisse, I resolved the slowdown and fan noise on your laptop. A hidden background script process was continuously consuming CPU and memory, and an unnecessary startup entry was launching automatically when you signed in. I terminated the runaway background process, removed the startup entry, and verified that your system performance is back to normal."

---

## 7. Prevention & Lessons Learned
- **Preventive Measure:** Enforce PowerShell Execution Policy (`AllSigned` or `RemoteSigned` via Group Policy) and restrict unauthorized scripts from writing persistence keys to `HKCU\...\Run`.
- **Key Takeaway:** Always inspect `Win32_Process.CommandLine` before running `Stop-Process` on generic host executables like `powershell.exe` or `svchost.exe` so legitimate user shells and IDE terminals remain intact.