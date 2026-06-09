# ==================================
# ADVANCED Windows Services Disable
# Performance-Oriented (Advanced)
# ==================================

$services = @(
    "SysMain",                   
    "WSearch",                   
    "WerSvc",                    
    "PcaSvc",                    
    "PhoneSvc",                  
    "PrintSpooler",              
    "RemoteAccess",              
    "TrkWks",                    
    "DPS",                       
    "diagnosticshub.standardcollector.service",
    "diagsvc",
    "MapsBroker",
    "NetTcpPortSharing",
    "SharedAccess",              
    "lfsvc",                     
    "TabletInputService",        
    "WMPNetworkSvc",             
    "SEMgrSvc",                  
    "WpnService",                
    "WpnUserService"
)

foreach ($service in $services) {
    $svc = Get-Service -Name $service -ErrorAction SilentlyContinue
    if ($svc) {
        Write-Host "Disabling service: $service"
        Stop-Service $svc -Force -ErrorAction SilentlyContinue
        Set-Service $svc -StartupType Disabled
    } else {
        Write-Host "Service not found: $service"
    }
}

Write-Host "ADVANCED services disabled successfully! Reboot REQUIRED."
Pause
