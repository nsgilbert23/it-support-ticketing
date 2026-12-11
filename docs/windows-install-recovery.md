# Ticket 007 — Windows 11 Clean UEFI Installation, Local Provisioning & WinRE Recovery Verification

| Field | Details |
| :--- | :--- |
| **Ticket ID** | `INC-2026-007` |
| **Category** | Operating System Deployment, Hypervisor Provisioning & Recovery (`Windows 11 / UEFI / WinRE`) |
| **Host Environment** | `NSG-LAPTOP-332V` — Windows 10 Home Single Language (16 Logical Processors, 16 GB RAM, Hyper-V enabled via DISM) |
| **Guest VM** | `Win11-Install-Lab` (Hyper-V Generation 2, 2 vCPUs, 2048 MB Startup / 1024–3072 MB Dynamic RAM, 65.0 GB VHDX) |
| **Target OS** | Windows 11 Pro (`OS Build 10.0.26300`, `x64-based PC`, `en-GB`) |
| **Local Admin** | `ITAdmin` (Offline OOBE provisioning via `ms-cxh:localonly`) |
| **Status** | Resolved & Verified |

---

## 1. Incident & Lab Objective

Standardize a repeatable Tier-2 support runbook for deploying a clean UEFI/GPT Windows 11 workstation image, provisioning a local administrative account without cloud dependencies, and validating Windows Recovery Environment (WinRE) boot configuration data (BCD) and offline system file integrity.

---

## 2. Host Hypervisor Enablement & Troubleshooting Log

Before deploying the guest OS, several platform, resource, and OOBE constraints were diagnosed and resolved:

| Stage | Issue / Error Encountered | Root Cause | Resolution Applied |
| :--- | :--- | :--- | :--- |
| **1. Hyper-V Feature** | `Enable-WindowsOptionalFeature : Feature name Microsoft-Hyper-V is unknown` & `dism.exe` not recognized | Host runs **Windows 10 Home Single Language** (Hyper-V packages hidden from standard optional features) and `C:\Windows\System32` was absent from `$env:PATH`. | Installed local servicing `.mum` packages via `.\dism.exe /online /norestart /add-package` and enabled `Microsoft-Hyper-V-All /LimitAccess /ALL`. |
| **2. VM Worker Timeout** | `Start-VM` failed with `0x800705B4` (*failed to start worker process: timeout period expired*) | Virtual TPM (`vTPM`) initialization hung on the Windows Home DISM Hyper-V stack, compounded by Control Flow Guard (CFG) blocking `vmcompute.exe`. | Disabled vTPM (`Disable-VMTPM`), added CFG mitigation override (`Set-ProcessMitigation -Name vmcompute.exe -Disable CFG`), and restarted `vmcompute` and `vmms`. |
| **3. RAM Allocation** | `Start-VM` failed with `0x800705AA` (*Unable to allocate 4096 MB of RAM*) | Host lacked a contiguous 4 GB free RAM block while background workloads were active. | Tuned VM memory to `2048 MB` startup (`1024 MB` min / `3072 MB` max Dynamic Memory). |
| **4. Media Attachment** | UEFI Boot Summary looped (`The boot loader did not load an operating system`) | VM DVD drive path was empty because the `8.44 GB` ISO resided in `C:\Users\user\Desktop\Downloads\` rather than `$env:USERPROFILE\Downloads`. | Enumerated fixed drives via `Get-PSDrive`, removed duplicate DVD drives, attached the `8.44 GB` ISO, and set it as `FirstBootDevice`. |
| **5. Hardware Checks** | Setup flagged 2 GB startup RAM and missing vTPM | Windows 11 Setup enforces 4 GB RAM and TPM 2.0 checks by default. | Opened Windows PE terminal (`Shift + F10`) and set `BypassRAMCheck=1` and `BypassTPMCheck=1` under `HKLM\SYSTEM\Setup\LabConfig`. |
| **6. Offline OOBE** | Network screen failed (`0xe0000100`) and `oobe\bypassnro` was missing | VM had no virtual switch attached, and build `26100.9457` deprecates the legacy `bypassnro` script. | Launched `start ms-cxh:localonly` via `Shift + F10` to create the local `ITAdmin` user directly. |

---

## 3. Phase 1 — Clean Disk Provisioning & Partitioning

Booted the Windows 11 installation media in UEFI mode and verified a clean **65.0 GB** unallocated target disk (`Disk 0 Unallocated Space`) prior to installation so Windows Setup automatically creates the standard four-partition UEFI/GPT layout.

![Windows 11 Setup Disk 0 Unallocated Space 65.0 GB](../assets/screenshots/win11-01-setup-partitioning.png)

* **Verification:** `Disk 0` displays `65.0 GB` total and free unallocated space with zero storage, RAM, or TPM warnings before initiating installation.

---

## 4. Phase 2 — Local OOBE Setup & Post-Install Verification

After completing OOBE with the local **`ITAdmin`** account, verified the installed OS build (`10.0.26300`, `x64-based PC`) and confirmed all four GPT partitions using elevated PowerShell:

```powershell
Get-ComputerInfo | Select-Object WindowsProductName, OsVersion, CsSystemType
Get-Partition -DiskNumber 0 | Format-Table PartitionNumber, DriveLetter, Type, @{Name="SizeGB";Expression={[math]::Round($_.Size / 1GB, 2)}}
