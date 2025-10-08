# Start WCF Service Replacement Windows Service
# Run as Administrator

param(
    [Parameter(Mandatory=$false)]
    [string]$ServiceName = "WcfServiceReplacement"
)

# Ensure running as administrator
if (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Error "This script must be run as Administrator. Right-click and 'Run as Administrator'"
    exit 1
}

Write-Host "Starting Windows Service: $ServiceName" -ForegroundColor Green

try {
    $service = Get-Service -Name $ServiceName -ErrorAction Stop
    
    if ($service.Status -eq 'Running') {
        Write-Host "Service is already running." -ForegroundColor Yellow
    } else {
        Write-Host "Starting service..." -ForegroundColor Yellow
        Start-Service -Name $ServiceName
        
        # Wait a moment and check status
        Start-Sleep -Seconds 2
        $service = Get-Service -Name $ServiceName
        
        if ($service.Status -eq 'Running') {
            Write-Host "Service started successfully!" -ForegroundColor Green
            Write-Host ""
            Write-Host "WCF Service Endpoints:" -ForegroundColor Cyan
            Write-Host "  wsHttpBinding: http://localhost:8080/PingService"
            Write-Host "  BasicHttpBinding: http://localhost:8080/PingService/basic"
        } else {
            Write-Warning "Service failed to start. Status: $($service.Status)"
            Write-Host "Check Event Log for details." -ForegroundColor Yellow
        }
    }
} catch {
    Write-Error "Service '$ServiceName' not found. Please install the service first using install-windows-service.ps1"
}