# Stop WCF Service Replacement Windows Service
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

Write-Host "Stopping Windows Service: $ServiceName" -ForegroundColor Green

try {
    $service = Get-Service -Name $ServiceName -ErrorAction Stop
    
    if ($service.Status -eq 'Stopped') {
        Write-Host "Service is already stopped." -ForegroundColor Yellow
    } else {
        Write-Host "Stopping service..." -ForegroundColor Yellow
        Stop-Service -Name $ServiceName -Force
        
        # Wait a moment and check status
        Start-Sleep -Seconds 2
        $service = Get-Service -Name $ServiceName
        
        if ($service.Status -eq 'Stopped') {
            Write-Host "Service stopped successfully!" -ForegroundColor Green
        } else {
            Write-Warning "Service may not have stopped completely. Status: $($service.Status)"
        }
    }
} catch {
    Write-Error "Service '$ServiceName' not found. Please install the service first using install-windows-service.ps1"
}