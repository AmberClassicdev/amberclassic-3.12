namespace Amberline.Data;

/// <summary>
/// 3.12: a spell or character record may hold a value of one map beside the general one, <c>SpellData*Map8_Cooldown1</c> beside
/// <c>SpellData*Cooldown1</c> (8 The Crystal Scar, 10 the Twisted Treeline). On that map the value stands for the general one. The rule is
/// read from the data and the patch notes, which give the same numbers for the same map (Kayle, Lulu, Tryndamere, Cassiopeia); it was not read in
/// the executable.
/// </summary>
public static class MapValues312
{
    private static readonly (string Section, string[] Names) Spell = ("SpellData", SpellNames());
    private static readonly (string Section, string[] Names) Character = ("Data",
    [
        "BaseHP", "HPPerLevel", "BaseMP", "MPPerLevel", "BaseDamage", "DamagePerLevel", "Armor", "ArmorPerLevel", "SpellBlock", "SpellBlockPerLevel",
        "MoveSpeed", "AttackRange", "BaseStaticHPRegen", "HPRegenPerLevel", "BaseStaticMPRegen", "MPRegenPerLevel", "AttackSpeedPerLevel",
    ]);

    /// <summary>The spell record as <paramref name="mapName"/> (Map8, Map10…) plays it.</summary>
    public static InibinData SpellOn(InibinData record, string mapName) => On(record, mapName, Spell);

    /// <summary>The character record as <paramref name="mapName"/> plays it.</summary>
    public static InibinData CharacterOn(InibinData record, string mapName) => On(record, mapName, Character);

    private static InibinData On(InibinData record, string mapName, (string Section, string[] Names) fields)
    {
        if (mapName is not ("Map8" or "Map10")) return record;
        Dictionary<uint, InibinValue>? values = null;
        foreach (var name in fields.Names)
        {
            if (!record.TryGetValue(InibinReader.KeyHash($"{fields.Section}*{mapName}_{name}"), out var value)) continue;
            values ??= record.Keys.ToDictionary(key => key, key => record[key]);
            values[InibinReader.KeyHash($"{fields.Section}*{name}")] = value;
        }
        return values is null ? record : new InibinData(values);
    }

    private static string[] SpellNames()
    {
        var names = new List<string> { "Cooldown", "CastRange", "CastRangeDisplayOverride", "ManaCost", "CastRadius", "Coefficient", "Coefficient2" };
        for (var level = 1; level <= 6; level++) names.AddRange([$"Cooldown{level}", $"CastRange{level}", $"ManaCost{level}"]);
        for (var effect = 1; effect <= 10; effect++)
            for (var level = 0; level <= 6; level++) names.Add($"Effect{effect}Level{level}Amount");
        return [.. names];
    }
}
