namespace Amberline.Core;

/// <summary>
/// The timer on a hero's passive icon. The 1.0.0.150 and 3.12 clients replicate two hero fields, <c>mPassiveCooldownEndTime</c> (the game time the
/// passive is ready again) and <c>mPassiveCooldownTotalTime</c> (the length of the wait), LOCAL1 bits 21 and 22. The 1.0.0.132 client has neither.
/// In the 3.12 replays, Riot's server sets both when the passive is used: Blast Shield, 84 of 84 shields in one game, the end 18, 13 or 8 s after the
/// shield (CharScriptVi). Who sets them is left to the champion's scripts (<c>BBSetPassiveCooldown312</c>).
/// </summary>
public sealed partial class Entity
{
    /// <summary>The match clock (combat clock) at which the passive is ready again; 0 when no timer was ever set.</summary>
    public double PassiveCooldownEndTime { get; set; }

    /// <summary>The length of the passive's wait, in seconds (<c>mPassiveCooldownTotalTime</c>); 0 when no timer was ever set.</summary>
    public double PassiveCooldownTotalTime { get; set; }
}
