# ===============================
# SAFE Windows Services Disable
# Universal & Low Risk
# ===============================

$services = @(
    "DiagTrack",                 
    "dmwappushservice",          
    "MapsBroker",                
    "lfsvc",                     
    "Fax",                       
    "RetailDemo",                
    "RemoteRegistry",            
    "WbioSrvc",                  
    "Wecsvc",                    
    "XblAuthManager",            
    "XblGameSave",               
    "XboxNetApiSvc",             
    "XboxGipSvc",                
    "SharedAccess",              
    "WalletService",             
    "SEMgrSvc",                  
    "wisvc"                      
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

Write-Host "SAFE services disabled successfully! Reboot recommended."
Pause
