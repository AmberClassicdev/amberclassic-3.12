using System.Buffers.Binary;
using System.Security.Cryptography;
using System.Text;

namespace Amberline.Network.Sessions;

/// <summary>
/// NOT RETAIL: the key each player of a match gets, derived from the match's secret and the player id. Only the server and the platform hold the
/// secret, so a player's key opens that player's seat and no other. The client takes it as it took a match key: 16 ASCII letters or digits.
/// </summary>
public static class MatchKeys
{
    public const int Length = 16;
    private const string Alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";

    public static string ForPlayer(string matchSecret, ulong playerId)
    {
        ArgumentException.ThrowIfNullOrEmpty(matchSecret);
        Span<byte> message = stackalloc byte[sizeof(ulong)];
        BinaryPrimitives.WriteUInt64LittleEndian(message, playerId);
        Span<byte> digest = stackalloc byte[HMACSHA256.HashSizeInBytes];
        HMACSHA256.HashData(Encoding.ASCII.GetBytes(matchSecret), message, digest);
        // Two digest bytes a character: 65 536 is not a multiple of 62, but no character is more than 0.1 % likelier than another.
        Span<char> key = stackalloc char[Length];
        for (var i = 0; i < Length; i++)
            key[i] = Alphabet[BinaryPrimitives.ReadUInt16LittleEndian(digest[(2 * i)..]) % Alphabet.Length];
        return new string(key);
    }
}
