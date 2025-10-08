# Windows Service Installation Script for WCF Service Replacement
# Run as Administrator

param(
    [Parameter(Mandatory=$false)]
    [string]$ServicePath = "",
    
    [Parameter(Mandatory=$false)]
    [string]$ServiceName = "WcfServiceReplacement",
    
    [Parameter(Mandatory=$false)]
    [string]$DisplayName = "WCF Service Replacement",
    
    [Parameter(Mandatory=$false)]
    [string]$Description = "Modern .NET 9 WCF service replacement with CoreWCF"
)

# Ensure running as administrator
if (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Error "This script must be run as Administrator. Right-click and 'Run as Administrator'"
    exit 1
}

# Determine service path if not provided
if ([string]::IsNullOrEmpty($ServicePath)) {
    $scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
    $ServicePath = Join-Path (Split-Path -Parent $scriptDir) "WcfService.Host\bin\Release\net9.0\WcfService.Host.exe"
    
    if (-not (Test-Path $ServicePath)) {
        $ServicePath = Join-Path (Split-Path -Parent $scriptDir) "WcfService.Host\bin\Debug\net9.0\WcfService.Host.exe"
    }
    
    if (-not (Test-Path $ServicePath)) {
        Write-Error "Service executable not found. Please build the project first or specify the -ServicePath parameter."
        Write-Host "Expected path: $ServicePath"
        exit 1
    }
}

Write-Host "Installing Windows Service: $DisplayName" -ForegroundColor Green
Write-Host "Service Path: $ServicePath" -ForegroundColor Yellow
Write-Host "Service Name: $ServiceName" -ForegroundColor Yellow

try {
    # Check if service already exists
    $existingService = Get-Service -Name $ServiceName -ErrorAction SilentlyContinue
    if ($existingService) {
        Write-Host "Service already exists. Stopping and removing..." -ForegroundColor Yellow
        
        if ($existingService.Status -eq 'Running') {
            Stop-Service -Name $ServiceName -Force
            Write-Host "Service stopped." -ForegroundColor Green
        }
        
        # Remove existing service
        sc.exe delete $ServiceName
        Write-Host "Existing service removed." -ForegroundColor Green
        Start-Sleep -Seconds 2
    }
    
    # Install the service using sc.exe
    $result = sc.exe create $ServiceName binPath= "$ServicePath --windows-service" start= auto DisplayName= "$DisplayName"
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Service installed successfully." -ForegroundColor Green
        
        # Set service description
        sc.exe description $ServiceName "$Description"
        
        # Configure service recovery options (restart on failure)
        sc.exe failure $ServiceName reset= 86400 actions= restart/5000/restart/10000/restart/30000
        
        Write-Host "Service configuration completed." -ForegroundColor Green
        
        # Start the service
        Write-Host "Starting the service..." -ForegroundColor Yellow
        Start-Service -Name $ServiceName
        
        $service = Get-Service -Name $ServiceName
        if ($service.Status -eq 'Running') {
            Write-Host "Service started successfully!" -ForegroundColor Green
            Write-Host ""
            Write-Host "Service Details:" -ForegroundColor Cyan
            Write-Host "  Name: $($service.Name)"
            Write-Host "  Status: $($service.Status)"
            Write-Host "  Startup Type: Automatic"
            Write-Host ""
            Write-Host "WCF Service Endpoints:" -ForegroundColor Cyan
            Write-Host "  wsHttpBinding: http://localhost:8080/PingService"
            Write-Host "  BasicHttpBinding: http://localhost:8080/PingService/basic"
            Write-Host ""
            Write-Host "To manage the service:" -ForegroundColor Yellow
            Write-Host "  Stop:      .\stop-windows-service.ps1"
            Write-Host "  Start:     .\start-windows-service.ps1"
            Write-Host "  Uninstall: .\uninstall-windows-service.ps1"
        } else {
            Write-Warning "Service installed but failed to start. Check Event Log for details."
        }
    } else {
        Write-Error "Failed to install service. Exit code: $LASTEXITCODE"
        Write-Host "Result: $result"
    }
} catch {
    Write-Error "An error occurred: $($_.Exception.Message)"
    exit 1
}