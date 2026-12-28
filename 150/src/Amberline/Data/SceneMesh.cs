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
    /// A scene object's world position. Maps 10 and 12: the middle of its mesh's box plus the <c>Move</c> of its ObjectCFG section, since there the
    /// .SCB's CentralPoint is a corner of the mesh. In three 3.11 replays of the Howling Abyss every packet that names a building, a turret or a
    /// health relic by its position holds this value (15 objects of 15 to a tenth of a unit: the Chaos nexus 10935.8, 10719.6, where the CentralPoint
    /// is 10630.4, 10676.6). The .sco's CentralPoint is the mean of the vertices, the same point only for a symmetrical mesh without a <c>Move</c>:
    /// it is on none of those three buildings nor of the three moved turrets. Map 10, by the same rule: no 3.12 replay to check it.
    /// Maps 1 and 8 keep the .SCB point (<see cref="CentralPoint"/>), which already is that sum.
    /// </summary>
    public static Position3 PlacementPoint(string scbPath, int mapId, Position3 move = default)
    {
        if (mapId is not (10 or 12)) return CentralPoint(scbPath);
        var middle = BoxMiddle(scbPath);
        return new Position3(middle.X + move.X, middle.Y + move.Y, middle.Z + move.Z);
    }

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
