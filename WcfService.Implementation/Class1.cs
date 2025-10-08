using WcfService.Contracts;
using Microsoft.Extensions.Logging;
using System.Reflection;

namespace WcfService.Implementation;

public class PingService : IPingService
{
    private readonly ILogger<PingService> _logger;
    private static readonly string ServerInfo = $"{Environment.MachineName} - {Assembly.GetExecutingAssembly().GetName().Version}";

    public PingService(ILogger<PingService> logger)
    {
        _logger = logger ?? throw new ArgumentNullException(nameof(logger));
    }

    public PingResponse Ping(PingRequest request)
    {
        _logger.LogInformation("Ping request received: {Message} at {Timestamp}", request.Message, request.Timestamp);

        var response = new PingResponse
        {
            Message = $"Pong: {request.Message}",
            RequestTimestamp = request.Timestamp,
            ResponseTimestamp = DateTime.UtcNow,
            ServerInfo = ServerInfo
        };

        _logger.LogInformation("Ping response sent: {Message} at {Timestamp}", response.Message, response.ResponseTimestamp);

        return response;
    }

    public async Task<PingResponse> PingAsyncOperation(PingRequest request)
    {
        _logger.LogInformation("Async ping request received: {Message} at {Timestamp}", request.Message, request.Timestamp);

        // Simulate some async work
        await Task.Delay(10);

        var response = new PingResponse
        {
            Message = $"Async Pong: {request.Message}",
            RequestTimestamp = request.Timestamp,
            ResponseTimestamp = DateTime.UtcNow,
            ServerInfo = ServerInfo
        };

        _logger.LogInformation("Async ping response sent: {Message} at {Timestamp}", response.Message, response.ResponseTimestamp);

        return response;
    }
}
