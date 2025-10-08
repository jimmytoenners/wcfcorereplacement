# Uninstall WCF Service Replacement Windows Service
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

Write-Host "Uninstalling Windows Service: $ServiceName" -ForegroundColor Green

try {
    $service = Get-Service -Name $ServiceName -ErrorAction Stop
    
    Write-Host "Service found. Proceeding with uninstallation..." -ForegroundColor Yellow
    
    # Stop the service if it's running
    if ($service.Status -eq 'Running') {
        Write-Host "Stopping service..." -ForegroundColor Yellow
        Stop-Service -Name $ServiceName -Force
        
        # Wait for the service to stop
        $timeout = 30
        $elapsed = 0
        do {
            Start-Sleep -Seconds 1
            $elapsed++
            $service = Get-Service -Name $ServiceName
        } while ($service.Status -ne 'Stopped' -and $elapsed -lt $timeout)
        
        if ($service.Status -eq 'Stopped') {
            Write-Host "Service stopped." -ForegroundColor Green
        } else {
            Write-Warning "Service did not stop within $timeout seconds. Proceeding with removal anyway."
        }
    }
    
    # Remove the service
    Write-Host "Removing service..." -ForegroundColor Yellow
    $result = sc.exe delete $ServiceName
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Service uninstalled successfully!" -ForegroundColor Green
        Write-Host ""
        Write-Host "The WCF Service Replacement Windows Service has been completely removed from this system." -ForegroundColor Cyan
    } else {
        Write-Error "Failed to remove service. Exit code: $LASTEXITCODE"
        Write-Host "Result: $result"
    }
    
} catch {
    Write-Error "Service '$ServiceName' not found or could not be accessed."
    Write-Host "The service may have already been uninstalled." -ForegroundColor Yellow
}