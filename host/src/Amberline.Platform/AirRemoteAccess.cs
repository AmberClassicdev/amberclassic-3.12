using System.Net;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using Amberline.Host;

namespace Amberline.Platform;

/// <summary>
/// NOT RETAIL: per-account bearer tokens for the remote AIR tunnels (retail has no tunnel). A friend signs in once with the
/// login the host created (<see cref="AirRemoteTunnel.MapSignIn"/>) and the companion sends the 64-hex token as
/// <c>Authorization: Bearer</c> before any tunnel opens. Only SHA-256 digests are stored. A token expires after
/// <see cref="TokenLifetime"/>, a new sign-in replaces the account's token, and the host can revoke it. Failed attempts
/// are throttled per address.
/// </summary>
public sealed class AirRemoteAccess
{
    public static readonly TimeSpan TokenLifetime = TimeSpan.FromDays(30);
    private static readonly TimeSpan FailureWindow = TimeSpan.FromMinutes(15);
    private const int MaxFailures = 10;
    // Per login, over every address it was not signed in from: many addresses together get no more guesses at one password than this.
    private const int MaxAccountFailures = 50;
    private const int KnownAddressesPerAccount = 16;
    private const int PruneAbove = 1024;

    public sealed record Entry(long AccountId, string TokenHash, DateTimeOffset Expires);

    private readonly string _path;
    private readonly TimeProvider _clock;
    private readonly object _gate = new();
    private readonly List<Entry> _entries;
    private readonly Dictionary<IPAddress, (int Count, DateTimeOffset Since)> _failures = new();
    private readonly Dictionary<string, (int Count, DateTimeOffset Since)> _accountFailures = new(StringComparer.Ordinal);
    private readonly Dictionary<string, List<IPAddress>> _known = new(StringComparer.Ordinal);

    public AirRemoteAccess(string directory, TimeProvider? clock = null)
    {
        _path = Path.Combine(directory, "remote-access.json");
        _clock = clock ?? TimeProvider.System;
        _entries = File.Exists(_path)
            ? JsonSerializer.Deserialize<List<Entry>>(File.ReadAllText(_path), HostFiles.Json) ?? []
            : [];
    }

    /// <summary>Issues the account's token, replacing any earlier one. The raw token leaves the store only here.</summary>
    public (string Token, DateTimeOffset Expires) Issue(long accountId)
    {
        var token = Convert.ToHexString(RandomNumberGenerator.GetBytes(32));
        lock (_gate)
        {
            var now = _clock.GetUtcNow();
            var expires = now + TokenLifetime;
            _entries.RemoveAll(e => e.AccountId == accountId || e.Expires <= now);
            _entries.Add(new Entry(accountId, HostFiles.Hash(token), expires));
            Save();
            return (token, expires);
        }
    }

    /// <summary>
    /// NOT RETAIL (batch 748): whether a token's account may still sign in. The token alone is not trusted: a revoke whose file write failed, or
    /// a crash between the account's change and that write, would bring the token back at the next start, so the Platform passes the account
    /// store's rule here (the login exists and is not disabled). Every account by default.
    /// </summary>
    public Func<long, bool> Allowed { get; init; } = _ => true;

    /// <summary>True when the token is a live token of some account. Digests are compared in constant time.</summary>
    public bool Authorize(string token) => AccountFor(token) is not null;

    /// <summary>The account whose live token this is and which may still sign in (<see cref="Allowed"/>), or null. Digests are compared in constant time.</summary>
    public long? AccountFor(string token)
    {
        if (token.Length != 64 || token.Any(c => !char.IsAsciiHexDigit(c))) return null;
        var digest = Encoding.ASCII.GetBytes(HostFiles.Hash(token));
        long? account = null;
        lock (_gate)
        {
            var now = _clock.GetUtcNow();
            foreach (var entry in _entries)
                if (CryptographicOperations.FixedTimeEquals(digest, Encoding.ASCII.GetBytes(entry.TokenHash)) && entry.Expires > now)
                    account = entry.AccountId;
        }
        // Asked outside the lock: the rule reads the account store.
        return account is { } id && Allowed(id) ? id : null;
    }

    /// <summary>
    /// Ends the account's token. Tunnels already open stay up until their companion disconnects. Batch 751: after a save that failed (the token
    /// left memory but not the file), the next revoke writes the file again even with nothing left to remove, so a second New password, the
    /// pages' advice, really ends the token for the next start too.
    /// </summary>
    public void Revoke(long accountId)
    {
        lock (_gate)
        {
            if (_entries.RemoveAll(e => e.AccountId == accountId) > 0 || _unsaved) Save();
        }
    }

    /// <summary>True while the address has used up its failed attempts in the current window.</summary>
    public bool Throttled(IPAddress? address) => RetryAfter(address) > TimeSpan.Zero;

    /// <summary>How long the address stays throttled; zero when it is not.</summary>
    public TimeSpan RetryAfter(IPAddress? address)
    {
        lock (_gate) return Left(_failures, KeyOf(address), MaxFailures);
    }

    /// <summary>
    /// How long a sign-in to this login from this address must wait: the address's own limit, then the login's. An address the login has signed
    /// in from since the start is not held to the login's limit, so someone else's guesses do not keep the player out. A login that does not
    /// exist answers as one that does.
    /// </summary>
    public TimeSpan RetryAfter(IPAddress? address, string? username)
    {
        lock (_gate)
        {
            var own = RetryAfter(address);
            return own > TimeSpan.Zero || NameOf(username) is not { } name || Knows(name, address) ? own : Left(_accountFailures, name, MaxAccountFailures);
        }
    }

    private TimeSpan Left<TKey>(Dictionary<TKey, (int Count, DateTimeOffset Since)> all, TKey key, int most) where TKey : notnull
    {
        if (!all.TryGetValue(key, out var failures) || failures.Count < most) return TimeSpan.Zero;
        var left = FailureWindow - (_clock.GetUtcNow() - failures.Since);
        return left > TimeSpan.Zero ? left : TimeSpan.Zero;
    }

    // As PlatformAccounts.Authenticate reads a username; a longer one is no login's.
    private static string? NameOf(string? username) => username is { Length: > 0 and <= 24 } ? username.Trim().ToLowerInvariant() : null;

    private bool Knows(string name, IPAddress? address) =>
        address is not null && IPAddress.IsLoopback(KeyOf(address)) || _known.TryGetValue(name, out var known) && known.Contains(KeyOf(address));

    /// <summary>
    /// Counts one password check as failed before it runs, so attempts sent together cannot pass the limit while the first ones are still being
    /// checked; <see cref="Succeeded"/> takes a good one back. False, and nothing counted, while the address or the login is throttled.
    /// </summary>
    /// <param name="username">The login the password is for; null for a sign-in without one (a stay-signed-in token).</param>
    public bool TryBegin(IPAddress? address, string? username = null)
    {
        lock (_gate)
        {
            if (RetryAfter(address, username) > TimeSpan.Zero) return false;
            Failed(address);
            if (NameOf(username) is { } name && !Knows(name, address)) Count(_accountFailures, name);
            return true;
        }
    }

    /// <summary>The attempt <see cref="TryBegin"/> counted was a good one.</summary>
    public void Succeeded(IPAddress? address, string? username = null)
    {
        lock (_gate)
        {
            TakeBack(_failures, KeyOf(address));
            if (NameOf(username) is not { } name || Knows(name, address)) return;
            TakeBack(_accountFailures, name);
            if (!_known.TryGetValue(name, out var known)) _known[name] = known = [];
            if (known.Count == KnownAddressesPerAccount) known.RemoveAt(0);
            known.Add(KeyOf(address));
        }
    }

    private static void TakeBack<TKey>(Dictionary<TKey, (int Count, DateTimeOffset Since)> all, TKey key) where TKey : notnull
    {
        if (!all.TryGetValue(key, out var current)) return;
        if (current.Count <= 1) all.Remove(key);
        else all[key] = (current.Count - 1, current.Since);
    }

    /// <summary>Counts one failed sign-in or tunnel attempt from the address.</summary>
    public void Failed(IPAddress? address)
    {
        lock (_gate) Count(_failures, KeyOf(address));
    }

    private void Count<TKey>(Dictionary<TKey, (int Count, DateTimeOffset Since)> all, TKey key) where TKey : notnull
    {
        var now = _clock.GetUtcNow();
        var current = all.GetValueOrDefault(key);
        all[key] = now - current.Since >= FailureWindow ? (1, now) : (current.Count + 1, current.Since);
        if (all.Count <= PruneAbove) return;
        foreach (var stale in all.Where(pair => now - pair.Value.Since >= FailureWindow).Select(pair => pair.Key).ToArray())
            all.Remove(stale);
    }

    /// <summary>What counts as one address: an IPv4 address, or an IPv6 /64, which one subscriber holds whole.</summary>
    internal static IPAddress KeyOf(IPAddress? address)
    {
        if (address is null) return IPAddress.None;
        if (address.IsIPv4MappedToIPv6) return address.MapToIPv4();
        if (address.AddressFamily != System.Net.Sockets.AddressFamily.InterNetworkV6 || IPAddress.IsLoopback(address)) return address;
        var bytes = address.GetAddressBytes();
        bytes.AsSpan(8).Clear();
        return new IPAddress(bytes);
    }

    // Under _gate: true from a write's start until it succeeds, so a write that threw is retried by the next Revoke.
    private bool _unsaved;

    private void Save()
    {
        _unsaved = true;
        HostFiles.Write(_path, _entries);
        _unsaved = false;
    }
}
