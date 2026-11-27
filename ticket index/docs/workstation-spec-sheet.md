# Workstation Hardware & Operating System Specification Sheet

- **Technician:** Gilbert Nsengimana (`@nsgilbert23`)
- **Date Recorded:** 2026-11-30
- **System Role:** Primary Host Workstation (Windows 11 + Virtualization Host)

## 1. Hardware Inventory
| Component | Specification | Diagnostic Source |
| :--- | :--- | :--- |
| **Manufacturer & Model** | `[e.g., Dell Latitude / HP EliteBook / Lenovo ThinkPad]` | `msinfo32` → System Summary |
| **Processor (CPU)** | `[Model, Base Clock, Physical Cores / Logical Threads]` | Task Manager → Performance → CPU |
| **Virtualization Support** | `[Enabled / Disabled (VT-x / AMD-V)]` | Task Manager → Performance → CPU |
| **Installed RAM** | `[Total GB, Speed in MHz, Slots Used e.g. 2 of 2]` | Task Manager → Performance → Memory |
| **Primary Storage** | `[Capacity GB, Type (NVMe SSD / SATA SSD / HDD), Free Space]` | `diskmgmt.msc` / Settings → Storage |
| **Graphics (GPU)** | `[Integrated / Dedicated Model & VRAM]` | `dxdiag` → Display Tab |
| **Network Adapters** | `[Wi-Fi Card Model & Ethernet Adapter Model]` | Device Manager → Network adapters |
| **Battery Health** | `[Design Capacity vs. Full Charge Capacity]` | `powercfg /batteryreport` |

## 2. Operating System & Software Baseline
| Attribute | Details |
| :--- | :--- |
| **OS Edition & Version** | `[e.g., Windows 11 Pro, Version 24H2]` |
| **OS Build** | `[e.g., 26100.xxxx]` |
| **BIOS/UEFI Mode** | `[UEFI + Secure Boot Enabled/Disabled]` |
| **Hypervisor / VM Tools** | `[Hyper-V / VirtualBox / VMware Workstation]` |
| **Core Diagnostic Tools Verified** | Task Manager, Device Manager, Event Viewer, Resource Monitor, PowerShell |

## 3. Baseline Health Observations
- **Idle CPU / RAM Usage:** `[e.g., CPU 4%, RAM 5.2 / 16.0 GB]`
- **Device Manager Warnings:** `[None / List any yellow exclamation marks]`
- **Critical/Error Events (Last 24h in Event Viewer):** `[Summary of any recurring System/Application errors]`
