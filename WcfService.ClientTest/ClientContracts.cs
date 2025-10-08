using System.Runtime.Serialization;
using System.ServiceModel;

namespace WcfService.ClientTest;

/// <summary>
/// Client-side service contract using System.ServiceModel (not CoreWCF)
/// This exactly mirrors the server-side IPingService contract
/// </summary>
[ServiceContract]
public interface IPingService
{
    [OperationContract]
    PingResponse Ping(PingRequest request);

    [OperationContract(Name = "PingAsync")]
    Task<PingResponse> PingAsyncOperation(PingRequest request);
}

[DataContract]
public class PingRequest
{
    [DataMember]
    public string Message { get; set; } = string.Empty;

    [DataMember]
    public DateTime Timestamp { get; set; }
}

[DataContract]
public class PingResponse
{
    [DataMember]
    public string Message { get; set; } = string.Empty;

    [DataMember]
    public DateTime RequestTimestamp { get; set; }

    [DataMember]
    public DateTime ResponseTimestamp { get; set; }

    [DataMember]
    public string ServerInfo { get; set; } = string.Empty;
}
