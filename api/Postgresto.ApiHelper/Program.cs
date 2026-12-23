using System.Net;
using System.Net.NetworkInformation;
using System.Net.Sockets;

var builder = WebApplication.CreateBuilder(args);
var app = builder.Build();

app.MapGet("/ping", () => Results.Ok(new { message = "pong" }));

app.MapPost("/ping", async (IcmpPingRequest request, CancellationToken cancellationToken) =>
{
    var validationError = IcmpValidation.ValidatePing(request);
    if (validationError is not null)
    {
        return Results.BadRequest(new ApiError(validationError));
    }

    IPAddress targetAddress;
    try
    {
        targetAddress = await IcmpProbe.ResolveTargetAsync(request.Target, cancellationToken);
    }
    catch (SocketException exception)
    {
        return Results.BadRequest(new ApiError($"Could not resolve target: {exception.Message}"));
    }

    var samples = new List<IcmpPingSample>(request.Count);
    for (var sequence = 1; sequence <= request.Count; sequence++)
    {
        cancellationToken.ThrowIfCancellationRequested();
        samples.Add(await IcmpProbe.PingAsync(request, targetAddress, sequence, cancellationToken));
        if (sequence < request.Count && request.IntervalMs > 0)
        {
            await Task.Delay(request.IntervalMs, cancellationToken);
        }
    }

    return Results.Ok(IcmpPingSummary.From(request, samples));
});

app.MapPost("/traceroute", async (TracerouteRequest request, CancellationToken cancellationToken) =>
{
    var validationError = IcmpValidation.ValidateTraceroute(request);
    if (validationError is not null)
    {
        return Results.BadRequest(new ApiError(validationError));
    }

    IPAddress targetAddress;
    try
    {
        targetAddress = await IcmpProbe.ResolveTargetAsync(request.Target, cancellationToken);
    }
    catch (SocketException exception)
    {
        return Results.BadRequest(new ApiError($"Could not resolve target: {exception.Message}"));
    }

    var hops = new List<TracerouteHop>(request.MaxHops);
    for (var ttl = 1; ttl <= request.MaxHops; ttl++)
    {
        cancellationToken.ThrowIfCancellationRequested();
        var hop = await IcmpProbe.TraceHopAsync(request, targetAddress, ttl, cancellationToken);
        hops.Add(hop);
        if (hop.ReachedDestination)
        {
            break;
        }
    }

    return Results.Ok(new TracerouteResponse(request.Target.Trim(), hops));
});

app.Run();

internal sealed record ApiError(string Error);

internal sealed record IcmpPingRequest(
    string Target,
    int Count = 4,
    int IntervalMs = 250,
    int TimeoutMs = 2000,
    int Ttl = 64,
    int PacketSize = 32,
    bool DontFragment = false);

internal sealed record IcmpPingSample(
    int Sequence,
    DateTimeOffset Timestamp,
    string Status,
    bool Success,
    double? RoundtripMs,
    string? Address,
    string? Error);

internal sealed record IcmpPingSummary(
    string Target,
    int Sent,
    int Received,
    double PacketLossPercent,
    double? MinMs,
    double? AverageMs,
    double? MaxMs,
    int Ttl,
    int PacketSize,
    IReadOnlyList<IcmpPingSample> Samples)
{
    public static IcmpPingSummary From(IcmpPingRequest request, IReadOnlyList<IcmpPingSample> samples)
    {
        var times = samples
            .Where(sample => sample.Success && sample.RoundtripMs.HasValue)
            .Select(sample => sample.RoundtripMs!.Value)
            .ToArray();
        var received = times.Length;

        return new IcmpPingSummary(
            request.Target.Trim(),
            samples.Count,
            received,
            samples.Count == 0 ? 0 : (samples.Count - received) * 100d / samples.Count,
            times.Length == 0 ? null : times.Min(),
            times.Length == 0 ? null : times.Average(),
            times.Length == 0 ? null : times.Max(),
            request.Ttl,
            request.PacketSize,
            samples);
    }
}

internal sealed record TracerouteRequest(
    string Target,
    int MaxHops = 30,
    int TimeoutMs = 1500,
    int PacketSize = 32,
    bool DontFragment = false);

internal sealed record TracerouteHop(
    int Hop,
    string Status,
    string? Address,
    double? RoundtripMs,
    bool ReachedDestination,
    string? Error);

internal sealed record TracerouteResponse(string Target, IReadOnlyList<TracerouteHop> Hops);

internal static class IcmpValidation
{
    public static string? ValidatePing(IcmpPingRequest request)
    {
        var targetError = ValidateTarget(request.Target);
        if (targetError is not null) return targetError;
        if (request.Count is < 1 or > 100) return "Count must be between 1 and 100.";
        if (request.IntervalMs is < 0 or > 10000) return "IntervalMs must be between 0 and 10000.";
        if (request.TimeoutMs is < 100 or > 10000) return "TimeoutMs must be between 100 and 10000.";
        if (request.Ttl is < 1 or > 255) return "Ttl must be between 1 and 255.";
        if (request.PacketSize is < 0 or > 65000) return "PacketSize must be between 0 and 65000 bytes.";
        return null;
    }

    public static string? ValidateTraceroute(TracerouteRequest request)
    {
        var targetError = ValidateTarget(request.Target);
        if (targetError is not null) return targetError;
        if (request.MaxHops is < 1 or > 64) return "MaxHops must be between 1 and 64.";
        if (request.TimeoutMs is < 100 or > 10000) return "TimeoutMs must be between 100 and 10000.";
        if (request.PacketSize is < 0 or > 65000) return "PacketSize must be between 0 and 65000 bytes.";
        return null;
    }

    private static string? ValidateTarget(string target)
    {
        var value = target?.Trim() ?? string.Empty;
        if (value.Length is 0 or > 253) return "Target must be a host name or IP address.";
        if (Uri.CheckHostName(value) == UriHostNameType.Unknown)
        {
            return "Target must be a host name or IP address, without a URL scheme or path.";
        }
        return null;
    }
}

internal static class IcmpProbe
{
    public static async Task<IcmpPingSample> PingAsync(
        IcmpPingRequest request,
        IPAddress address,
        int sequence,
        CancellationToken cancellationToken)
    {
        var payload = new byte[request.PacketSize];
        try
        {
            using var ping = new Ping();
            var started = System.Diagnostics.Stopwatch.GetTimestamp();
            var reply = await ping.SendPingAsync(
                address,
                TimeSpan.FromMilliseconds(request.TimeoutMs),
                payload,
                new PingOptions(request.Ttl, request.DontFragment),
                cancellationToken);
            var elapsedMs = System.Diagnostics.Stopwatch.GetElapsedTime(started).TotalMilliseconds;
            return new IcmpPingSample(
                sequence,
                DateTimeOffset.UtcNow,
                reply.Status.ToString(),
                reply.Status == IPStatus.Success,
                reply.Status == IPStatus.Success ? elapsedMs : null,
                reply.Address?.ToString(),
                null);
        }
        catch (OperationCanceledException) when (cancellationToken.IsCancellationRequested)
        {
            throw;
        }
        catch (Exception exception) when (exception is PingException or SocketException or ArgumentException)
        {
            return new IcmpPingSample(sequence, DateTimeOffset.UtcNow, "Error", false, null, null, exception.Message);
        }
    }

    public static async Task<TracerouteHop> TraceHopAsync(
        TracerouteRequest request,
        IPAddress address,
        int ttl,
        CancellationToken cancellationToken)
    {
        var payload = new byte[request.PacketSize];
        try
        {
            using var ping = new Ping();
            var started = System.Diagnostics.Stopwatch.GetTimestamp();
            var reply = await ping.SendPingAsync(
                address,
                TimeSpan.FromMilliseconds(request.TimeoutMs),
                payload,
                new PingOptions(ttl, request.DontFragment),
                cancellationToken);
            var reachedDestination = reply.Status == IPStatus.Success;
            var ttlExpired = reply.Status == IPStatus.TtlExpired;
            return new TracerouteHop(
                ttl,
                reachedDestination ? "Destination" : ttlExpired ? "Router" : reply.Status.ToString(),
                reply.Address?.ToString(),
                reachedDestination || ttlExpired
                    ? System.Diagnostics.Stopwatch.GetElapsedTime(started).TotalMilliseconds
                    : null,
                reachedDestination,
                null);
        }
        catch (OperationCanceledException) when (cancellationToken.IsCancellationRequested)
        {
            throw;
        }
        catch (Exception exception) when (exception is PingException or SocketException or ArgumentException)
        {
            return new TracerouteHop(ttl, "Error", null, null, false, exception.Message);
        }
    }

    public static async Task<IPAddress> ResolveTargetAsync(string target, CancellationToken cancellationToken)
    {
        if (IPAddress.TryParse(target.Trim(), out var literal)) return literal;
        var addresses = await Dns.GetHostAddressesAsync(target.Trim(), cancellationToken);
        return addresses.FirstOrDefault(address => address.AddressFamily == AddressFamily.InterNetwork)
            ?? addresses.FirstOrDefault()
            ?? throw new PingException("The host name did not resolve to an IP address.");
    }
}
