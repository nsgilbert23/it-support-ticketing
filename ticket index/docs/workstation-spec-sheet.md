# Workstation Hardware & Operating System Specification Sheet

- **Technician:** Gilbert Nsengimana (`@nsgilbert23`)
- **Date Recorded:** 2026-11-30
- **System Role:** Primary Host Workstation (Windows 11 + VMware Virtualization Host)

## 1. Hardware Inventory
| Component | Specification | Diagnostic Source |
| :--- | :--- | :--- |
| **Manufacturer & Model** | Lenovo (Model `83HD`) | `Get-CimInstance Win32_ComputerSystem` |
| **Processor (CPU)** | Intel(R) Core(TM) 7 240H (10 Cores / 16 Logical Threads) | `Get-CimInstance Win32_Processor` |
| **Virtualization Support** | Intel VT-x Supported (`VirtualizationFirmwareEnabled: False` — VBS/Hyper-V active or check UEFI) | `Get-CimInstance Win32_Processor` / Task Manager |
| **Installed RAM** | 16 GB DDR5 (15.73 GB Usable) | `Get-CimInstance Win32_ComputerSystem` |
| **Primary Storage** | 512 GB NVMe SSD (`WD PC SN5000S SDEPMSJ-512G-1101`, 477 GiB formatted) | `Get-PhysicalDisk` |
| **Graphics (GPU)** | Intel(R) Graphics (Integrated) | `Get-CimInstance Win32_VideoController` |
| **Network Adapters** | Intel(R) Wi-Fi 6 AX203, Realtek PCIe GbE Family Controller, VMware VMnet1 & VMnet8 | `Get-NetAdapter` & Device Manager |

## 2. Operating System & Software Baseline
| Attribute | Details |
| :--- | :--- |
| **OS Edition & Version** | Microsoft Windows 11 Home Single Language (Version `10.0.26300`) |
| **OS Build** | `26300` |
| **Hypervisor / VM Tools** | VMware Workstation (Hosting Kali Linux VM) |
| **Core Diagnostic Tools Verified** | Task Manager, Resource Monitor, Device Manager, Event Viewer, PowerShell |

## 3. Baseline Health Observations
- **Boot & Memory Health:** Last BIOS time `4.1 seconds`; light browsing memory utilization at `75%` (`0 Hard Faults/sec`), Disk I/O at `7 MB/sec` (`2%` Highest Active Time).
- **Device Manager Status:** Physical network (`Intel(R) Wi-Fi 6 AX203`) and display adapters healthy; 3 non-present (faded) USB descriptor entries observed under *Show hidden devices*.
- **Event Viewer (Last 7 Days):** 8 Critical, 528 Error, 1,099 Warning events across logs; recurring `Event ID 7031` (`Service Control Manager` — `WpnUserService` auto-restart) observed with no system instability.