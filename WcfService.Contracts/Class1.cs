using CoreWCF;
using System.Runtime.Serialization;

namespace WcfService.Contracts;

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
