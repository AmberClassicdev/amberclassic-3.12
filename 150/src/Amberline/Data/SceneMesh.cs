using System.Text;
using Amberline.Core;

namespace Amberline.Data;

/// <summary>Placements read from the shipped static scene meshes (<c>LEVELS/&lt;map&gt;/Scene/*.SCB</c>).</summary>
public static class SceneMesh
{
    /// <summary>
    /// The mesh's own name (the header's 128-byte field after the magic and version): the name the client gives the scene object and
    /// hashes into its network id (ObjectManager_RegisterNetworkWorld). It is not
    /// always the file's spelling: Map4's ChaosShop01.SCB holds <c>chaosShop01</c> (batch 704).
    /// </summary>
    public static string Name(string path)
    {
        var header = new byte[140];
        using (var file = File.OpenRead(path))
            file.ReadExactly(header);
        if (Encoding.ASCII.GetString(header, 0, 8) != "r3d2Mesh")
            throw new InvalidDataException($"{path} is not an r3d2Mesh file");
        var name = header.AsSpan(12);
        var end = name.IndexOf((byte)0);
        return Encoding.ASCII.GetString(end < 0 ? name : name[..end]);
    }

    /// <summary>
    /// The CentralPoint of a static mesh (r3d2Mesh .SCB, versions 2.2 and 3.2): after the 152-byte header (name, counts, flags), the
    /// 24-byte bounding box, the optional 4-byte vertex type of 3.2, the vertices (and per-vertex colours when the type is 1), three floats.
    /// </summary>
    public static Position3 CentralPoint(string path)
    {
        var data = File.ReadAllBytes(path);
        if (data.Length < 160 || Encoding.ASCII.GetString(data, 0, 8) != "r3d2Mesh")
            throw new InvalidDataException($"{path} is not an r3d2Mesh file");
        var major = BitConverter.ToUInt16(data, 8);
        var minor = BitConverter.ToUInt16(data, 10);
        var vertexCount = (int)BitConverter.ToUInt32(data, 140);
        var offset = 152 + 24;
        var vertexType = 0u;
        if (major == 3 && minor == 2) { vertexType = BitConverter.ToUInt32(data, offset); offset += 4; }
        offset += 12 * vertexCount;
        if (vertexType == 1) offset += 4 * vertexCount;
        return new Position3(BitConverter.ToSingle(data, offset), BitConverter.ToSingle(data, offset + 4),
            BitConverter.ToSingle(data, offset + 8));
    }

    /// <summary>
    /// A scene object's world position: the middle of its mesh's box plus the <c>Move</c> of its ObjectCFG section. The .SCB's CentralPoint is a
    /// corner of the mesh for the lane nodes of map 1 (50 units off both ways) and for the buildings of maps 10 and 12, and leaves out part of
    /// the <c>Move</c> of three turrets of map 1. In a 3.12 replay the packets that name the turrets of map 1 by their position hold this value
    /// (20 of the 24, the three moved ones among them), and the minions make for this middle of the lane nodes; so do three 3.11 replays of the
    /// Howling Abyss (15 objects of 15). Map 10, by the same rule: no replay to check it. Map 8 keeps the .SCB point (<see cref="CentralPoint"/>):
    /// its two crystals differ and no packet of the replays names them by position.
    /// </summary>
    public static Position3 PlacementPoint(string scbPath, int mapId, Position3 move = default)
    {
        if (mapId is not (1 or 2 or 10 or 12)) return CentralPoint(scbPath);
        var middle = BoxMiddle(scbPath);
        var placed = new Position3(middle.X + move.X, middle.Y + move.Y, middle.Z + move.Z);
        // A mesh whose CentralPoint is that middle keeps it to the last bit (the box is a corner and a size: the sum rounds).
        var central = CentralPoint(scbPath);
        return Math.Abs(placed.X - central.X) < 0.01 && Math.Abs(placed.Y - central.Y) < 0.01 && Math.Abs(placed.Z - central.Z) < 0.01 ? central : placed;
    }

    /// <summary>The height of <see cref="PlacementPoint"/>'s rule on any map: the middle of the mesh's box plus its <c>Move</c>.</summary>
    public static double PlacementHeight(string scbPath, Position3 move = default) => BoxMiddle(scbPath).Y + move.Y;

    /// <summary>The middle of the header's bounding box: its low corner, then its size.</summary>
    private static Position3 BoxMiddle(string path)
    {
        var header = new byte[176];
        using (var file = File.OpenRead(path))
            file.ReadExactly(header);
        if (Encoding.ASCII.GetString(header, 0, 8) != "r3d2Mesh")
            throw new InvalidDataException($"{path} is not an r3d2Mesh file");
        double Middle(int axis) => BitConverter.ToSingle(header, 152 + 4 * axis) + BitConverter.ToSingle(header, 164 + 4 * axis) / 2.0;
        return new Position3(Middle(0), Middle(1), Middle(2));
    }
}
