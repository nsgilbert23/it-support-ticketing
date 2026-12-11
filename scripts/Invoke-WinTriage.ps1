<#
.SYNOPSIS
    Automated Tier-1/Tier-2 Windows Workstation Triage & Health Check Script.
.DESCRIPTION
    Collects OS build info, C: drive free space, stopped Automatic services,
    recent Service Control Manager errors, and non-default hosts entries.
#>

$ReportPath = "$env:TEMP\WinTriage_$(Get-Date -Format 'yyyyMMdd_HHmmss').txt"

"=== WINDOWS WORKSTATION TRIAGE REPORT ($(Get-Date)) ===" | Tee-Object -FilePath $ReportPath

"`n[1] OS & System Architecture" | Tee-Object -FilePath $ReportPath -Append
Get-ComputerInfo | Select-Object CsName, WindowsProductName, OsVersion, CsSystemType |
    Format-List | Out-String | Tee-Object -FilePath $ReportPath -Append

"[2] Logical Disk Capacity" | Tee-Object -FilePath $ReportPath -Append
Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" |
    Select-Object DeviceID, @{N="SizeGB";E={[math]::Round($_.Size/1GB,2)}}, @{N="FreeGB";E={[math]::Round($_.FreeSpace/1GB,2)}} |
    Format-Table -AutoSize | Out-String | Tee-Object -FilePath $ReportPath -Append

"[3] Stopped Services Set to Automatic Startup" | Tee-Object -FilePath $ReportPath -Append
Get-Service | Where-Object { $_.StartType -eq 'Automatic' -and $_.Status -ne 'Running' } |
    Select-Object Name, DisplayName, Status |
    Format-Table -AutoSize | Out-String | Tee-Object -FilePath $ReportPath -Append

"[4] Recent Service Control Manager Errors (Last 5)" | Tee-Object -FilePath $ReportPath -Append
Get-WinEvent -FilterHashtable @{LogName='System'; ProviderName='Service Control Manager'; Level=2} -MaxEvents 5 -ErrorAction SilentlyContinue |
    Select-Object TimeCreated, Id, Message |
    Format-List | Out-String | Tee-Object -FilePath $ReportPath -Append

"[5] Non-Comment Entries in Hosts File" | Tee-Object -FilePath $ReportPath -Append
Get-Content "$env:SystemRoot\System32\drivers\etc\hosts" | Where-Object { $_ -notmatch '^\s*#' -and $_ -match '\S' } |
    Out-String | Tee-Object -FilePath $ReportPath -Append

Write-Host "Triage report saved to: $ReportPath" -ForegroundColor Green
