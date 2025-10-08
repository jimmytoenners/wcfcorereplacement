using CoreWCF;
using CoreWCF.Configuration;
using WcfService.Contracts;
using WcfService.Implementation;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Hosting;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;

// Determine if running as Windows Service or Linux daemon
var isWindowsService = OperatingSystem.IsWindows() && 
    args.Contains("--windows-service");

var isSystemd = OperatingSystem.IsLinux() && 
    args.Contains("--systemd");

// Create the web application builder
var builder = WebApplication.CreateBuilder(args);

// Configure Windows Service or Systemd hosting
if (isWindowsService)
{
    builder.Host.UseWindowsService();
}
else if (isSystemd)
{
    builder.Host.UseSystemd();
}

// Configure logging
builder.Logging.AddConsole();
if (isWindowsService)
{
    builder.Logging.AddEventLog();
}

// Configure the web server - use Aspire port if available, otherwise default to 9090
var port = Environment.GetEnvironmentVariable("PORT") ?? "9090";
var urls = Environment.GetEnvironmentVariable("ASPNETCORE_URLS") ?? $"http://localhost:{port}";
builder.WebHost.UseUrls(urls);

// Register our services
builder.Services.AddSingleton<PingService>();

// Configure CoreWCF
builder.Services.AddServiceModelServices();
builder.Services.AddServiceModelMetadata();

// Build the application
var app = builder.Build();

// Configure CoreWCF services
app.UseServiceModel(serviceBuilder =>
{
    // Add the PingService
    serviceBuilder.AddService<PingService>(serviceOptions =>
    {
        serviceOptions.DebugBehavior.IncludeExceptionDetailInFaults = true;
    });
    
    // Configure wsHttpBinding endpoint - wire compatible with legacy WCF
    serviceBuilder.AddServiceEndpoint<PingService, IPingService>(
        new WSHttpBinding(SecurityMode.None), 
        "/PingService");
        
    // Configure basic HTTP binding endpoint for broader compatibility
    var basicBinding = new BasicHttpBinding()
    {
        MessageEncoding = WSMessageEncoding.Text,
        TextEncoding = System.Text.Encoding.UTF8,
        MaxReceivedMessageSize = 65536,
        MaxBufferSize = 65536
    };
    // Disable security for broader compatibility  
    basicBinding.Security.Mode = CoreWCF.Channels.BasicHttpSecurityMode.None;
    
    serviceBuilder.AddServiceEndpoint<PingService, IPingService>(
        basicBinding, 
        "/PingService/basic");
});

app.Run();
