using System.ServiceModel;

namespace WcfService.ClientTest;

class Program
{
    // Use Aspire service discovery if available, otherwise fall back to localhost
    private static readonly string ServiceHost = Environment.GetEnvironmentVariable("services__wcf-service__http__0") ?? "http://localhost:9090";
    private static readonly string WsHttpEndpoint = $"{ServiceHost}/PingService";
    private static readonly string BasicHttpEndpoint = $"{ServiceHost}/PingService/basic";

    static async Task Main(string[] args)
    {
        Console.WriteLine("=== WCF Service Client Test ===\n");
        
        // Debug: Show service discovery info
        Console.WriteLine($"Service Host: {ServiceHost}");
        Console.WriteLine($"WsHttp Endpoint: {WsHttpEndpoint}");
        Console.WriteLine($"BasicHttp Endpoint: {BasicHttpEndpoint}");
        Console.WriteLine();
        
        Console.WriteLine("This client tests both wsHttpBinding and BasicHttpBinding endpoints.");
        Console.WriteLine("Make sure the WcfService.Host is running before executing these tests.\n");

        // Test wsHttpBinding endpoint
        await TestWsHttpBinding();

        Console.WriteLine();

        // Test BasicHttpBinding endpoint
        await TestBasicHttpBinding();

        Console.WriteLine();
        
        // Check if running in non-interactive mode (from Aspire)
        if (args.Contains("--no-interactive"))
        {
            Console.WriteLine("Running in non-interactive mode. Test completed.");
            await Task.Delay(2000); // Brief delay to show results in dashboard
        }
        else
        {
            Console.WriteLine("Press any key to exit...");
            Console.ReadKey();
        }
    }

    private static async Task TestWsHttpBinding()
    {
        Console.WriteLine("🔧 Testing wsHttpBinding endpoint...");
        Console.WriteLine($"   Endpoint: {WsHttpEndpoint}");

        var binding = new WSHttpBinding(SecurityMode.None);
        var endpoint = new EndpointAddress(WsHttpEndpoint);

        using var factory = new ChannelFactory<IPingService>(binding, endpoint);
        
        try
        {
            var client = factory.CreateChannel();

            // Test synchronous call
            Console.WriteLine("   Testing synchronous Ping...");
            var syncRequest = new PingRequest
            {
                Message = "Hello from wsHttpBinding client!",
                Timestamp = DateTime.UtcNow
            };

            var syncResponse = client.Ping(syncRequest);
            PrintResponse("Sync", syncRequest, syncResponse);

            // Test asynchronous call
            Console.WriteLine("   Testing asynchronous Ping...");
            var asyncRequest = new PingRequest
            {
                Message = "Hello ASYNC from wsHttpBinding client!",
                Timestamp = DateTime.UtcNow
            };

            var asyncResponse = await client.PingAsyncOperation(asyncRequest);
            PrintResponse("Async", asyncRequest, asyncResponse);

            Console.WriteLine("   ✅ wsHttpBinding tests completed successfully!");
        }
        catch (Exception ex)
        {
            Console.WriteLine($"   ❌ wsHttpBinding test failed: {ex.Message}");
            Console.WriteLine($"   Details: {ex.GetType().Name}");
        }
    }

    private static async Task TestBasicHttpBinding()
    {
        Console.WriteLine("🔧 Testing BasicHttpBinding endpoint...");
        Console.WriteLine($"   Endpoint: {BasicHttpEndpoint}");

        var binding = new BasicHttpBinding();
        binding.Security.Mode = BasicHttpSecurityMode.None;
        var endpoint = new EndpointAddress(BasicHttpEndpoint);

        using var factory = new ChannelFactory<IPingService>(binding, endpoint);
        
        try
        {
            var client = factory.CreateChannel();

            // Test synchronous call
            Console.WriteLine("   Testing synchronous Ping...");
            var syncRequest = new PingRequest
            {
                Message = "Hello from BasicHttpBinding client!",
                Timestamp = DateTime.UtcNow
            };

            var syncResponse = client.Ping(syncRequest);
            PrintResponse("Sync", syncRequest, syncResponse);

            // Test asynchronous call
            Console.WriteLine("   Testing asynchronous Ping...");
            var asyncRequest = new PingRequest
            {
                Message = "Hello ASYNC from BasicHttpBinding client!",
                Timestamp = DateTime.UtcNow
            };

            var asyncResponse = await client.PingAsyncOperation(asyncRequest);
            PrintResponse("Async", asyncRequest, asyncResponse);

            Console.WriteLine("   ✅ BasicHttpBinding tests completed successfully!");
        }
        catch (Exception ex)
        {
            Console.WriteLine($"   ❌ BasicHttpBinding test failed: {ex.Message}");
            Console.WriteLine($"   Details: {ex.GetType().Name}");
        }
    }

    private static void PrintResponse(string callType, PingRequest request, PingResponse response)
    {
        Console.WriteLine($"      {callType} Request:  '{request.Message}' at {request.Timestamp:HH:mm:ss.fff}");
        Console.WriteLine($"      {callType} Response: '{response.Message}' at {response.ResponseTimestamp:HH:mm:ss.fff}");
        Console.WriteLine($"      Server Info: {response.ServerInfo}");
        
        var roundTrip = response.ResponseTimestamp - request.Timestamp;
        Console.WriteLine($"      Round-trip time: {roundTrip.TotalMilliseconds:F2}ms\n");
    }
}
