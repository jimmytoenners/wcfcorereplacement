var builder = DistributedApplication.CreateBuilder(args);

// Add the WCF Service Host - fix networking for Aspire
var wcfService = builder.AddProject<Projects.WcfService_Host>("wcf-service")
    .WithEnvironment("ASPNETCORE_URLS", "http://0.0.0.0:9090")
    .WithEnvironment("ASPNETCORE_HTTP_PORTS", "9090");

// Add the WCF Client Test that will run automatically
var wcfClient = builder.AddProject<Projects.WcfService_ClientTest>("wcf-client")
    .WithArgs("--no-interactive")
    .WaitFor(wcfService);

// Build and run the distributed application
var app = builder.Build();
app.Run();
