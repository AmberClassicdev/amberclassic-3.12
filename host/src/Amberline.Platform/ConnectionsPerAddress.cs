using System.Net;
using Microsoft.AspNetCore.Connections;

namespace Amberline.Platform;

/// <summary>
/// NOT RETAIL: how many connections one address may hold open on the players' port, so one address cannot take them all. Loopback is exempt: the
/// host's own client and its reverse proxy, which carries many players, connect from there.
/// </summary>
internal sealed class ConnectionsPerAddress(int most = ConnectionsPerAddress.Most)
{
    /// <summary>Several players behind one address, each with their two tunnels, pages, images and file transfers.</summary>
    public const int Most = 64;

    private readonly Dictionary<IPAddress, int> _open = [];

    public ConnectionDelegate Limit(ConnectionDelegate next) => async connection =>
    {
        var address = (connection.RemoteEndPoint as IPEndPoint)?.Address;
        if (address is null || IPAddress.IsLoopback(address.IsIPv4MappedToIPv6 ? address.MapToIPv4() : address))
        {
            await next(connection);
            return;
        }
        var key = AirRemoteAccess.KeyOf(address);
        if (!TryOpen(key))
        {
            connection.Abort();
            return;
        }
        try { await next(connection); }
        finally { Close(key); }
    };

    internal bool TryOpen(IPAddress key)
    {
        lock (_open)
        {
            var held = _open.GetValueOrDefault(key);
            if (held >= most) return false;
            _open[key] = held + 1;
            return true;
        }
    }

    internal void Close(IPAddress key)
    {
        lock (_open)
        {
            if (_open[key] <= 1) _open.Remove(key);
            else _open[key]--;
        }
    }
}
