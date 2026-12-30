namespace Amberline.Simulation;

/// <summary>
/// The buffs of the two stasis items: Zhonya's Hourglass, and in 3.12 Wooglet's Witchcap, whose stasis has its own name and icon (3.11 to 3.13
/// replays: 41 of 41 uses of the Witchcap in 12 games). Everything the server does by name for the one holds for the other.
/// </summary>
public static class StasisBuffs
{
    public const string Hourglass = "ZhonyasRingShield";
    public const string Witchcap = "WoogletsWitchcap";

    public static bool Is(string name) => name is Hourglass or Witchcap;
}
