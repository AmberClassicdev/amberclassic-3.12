namespace Amberline.Simulation.Spells.Bb;

/// <summary>
/// The effects of the champions 3.12 adds, as Riot's server sent them in the replays of 3.12 (3.11 for the ones no 3.12 replay shows). They add to
/// the lists of 1.0.0.150 (<see cref="Fx150TargetPoint"/>, <see cref="Fx150FourthNetId"/>), whose rules hold in 3.12: of the 18 862 creates without
/// a target object, 15 823 leave their target point at the origin.
/// </summary>
internal static class Fx312
{
    // The target point is the script's: the end of Lucian's line (301 of 301), the front of Thresh's Flay (41 of 41), Nami herself while her
    // wave travels (109 of 109).
    private static readonly HashSet<string> ScriptPoint = new(StringComparer.OrdinalIgnoreCase)
    {
        "Lucian_Q_laser.troy", "Lucian_Q_laser_red.troy", "Nami_R_tar.troy", "Thresh_E_Warn_green.troy", "Thresh_E_Warn_red.troy",
        // The walls of The Box and what goes with them end at the next corner. Riot's server names a unit standing there; the point is the same.
        "Thresh_R_wall.troy", "Thresh_R_wall_barbs_green.troy", "Thresh_R_wall_barbs_red.troy", "Thresh_R_wall_break.troy",
        "Thresh_R_warning_green.troy", "Thresh_R_warning_red.troy", "Thresh_Skin02_R_Sparks.troy",
    };

    // The target point is the effect's own point, every time.
    private static readonly HashSet<string> OwnPoint = new(StringComparer.OrdinalIgnoreCase)
    {
        "Aatrox_EMissile_Hit.troy", "Jinx_E_Mine_Explosion.troy", "Lissandra_E_End.troy", "QuinnValor_R_end.troy", "Quinn_Respawn.troy",
        "Zac_W_cas.troy", "zed_ult_pop_kill.troy", "zed_ult_pop_nokill.troy",
    };

    // The fourth net id is the caster's in at least 90 % of the creates.
    private static readonly HashSet<string> Author = new(StringComparer.OrdinalIgnoreCase)
    {
        "Aatrox_E_Slow.troy", "Aatrox_EMissile_Hit.troy", "Aatrox_Passive_Death_Activate.troy", "Aatrox_R_active_hit_tar.troy",
        "AatroxQ_Hit.troy", "AatroxQ_Land.troy", "Jinx_E_Fire_Tar.troy", "Jinx_E_Mine_Explosion.troy", "Jinx_Q_Rocket_Tar_Unit.troy",
        "Jinx_R_Tar.troy", "Jinx_W_Beam.troy", "Jinx_W_Tar.troy", "Lissandra_E_Arrival.troy", "Lissandra_E_Departure.troy",
        "Lissandra_E_End.troy", "Lissandra_E_tar.troy", "Lissandra_Q_slow.troy", "Lissandra_Q_tar.troy", "Lissandra_Q_tar2.troy",
        "Lissandra_R_cast.troy", "Lissandra_R_expand.troy", "Lissandra_R_iceblock.troy", "Lissandra_R_Mark.troy",
        "Lissandra_R_ring_green.troy", "Lissandra_R_skin.troy", "Lissandra_R_slow.troy", "Lissandra_R_stun.troy",
        "Lissandra_R_stun_Shatter.troy", "Lissandra_R_tar.troy", "Lissandra_shards.troy", "Lissandra_W_nova.troy",
        "Lissandra_W_root_champion.troy", "Lissandra_W_root_minion.troy", "Lucian_AA_tar.troy", "Lucian_Q_laser.troy",
        "Lucian_Q_laser_red.troy", "Lucian_Q_tar.troy", "Lucian_R_tar.troy", "Lucian_W_Mark.troy", "Quinn_aoe_unit_tar.troy",
        "quinn_E_tar.troy", "Quinn_R_finale_cas.troy", "Quinn_W_Cas_nova.troy", "Quinn_W_cas_passive.troy", "Quinn_W_Enhanced.troy",
        "Quinn_W_Enhanced_minion.troy", "Quinn_W_tar.troy", "Quinn_W_tar_enemy_sound.troy", "Quinn_W_vulnerable.troy",
        "Quinn_W_vulnerable_enemy.troy", "QuinnValor_Q_tar.troy", "Thresh_Q_whip_pull_beam.troy", "Thresh_R_wall.troy",
        "Thresh_R_wall_barbs_green.troy", "Thresh_R_wall_barbs_red.troy", "Thresh_R_wall_teeth.troy", "Thresh_R_warning_green.troy",
        "Thresh_R_warning_red.troy", "Thresh_soul.troy", "Thresh_Soul_Eat_buf.troy", "Thresh_W_Shield.troy", "Vi_R_Dash_tar.troy",
        "Vi_R_DunkTarget_tar.troy", "Vi_R_Knockback_tar.troy", "Vi_R_Laser_Target.troy", "Vi_R_Pillar.troy", "Vi_R_target_Indicator.troy",
        "Vi_R_target_Indicator_02.troy", "Zac_ChunkCrushedByEnemySound.troy", "Zac_E_tar.troy", "Zac_Q_tar.troy", "Zac_R_tar.troy",
        "Zac_W_Chunk_Death.troy", "Zac_W_tar.troy", "ZacChunk.troy", "ZacChunk_OT.troy", "Zed_Base_R_buf_tell.troy",
        "Zed_Ult_DelayedDamage_tar.troy", "Lucian_R_refresh.troy",
        "Vi_Racer_R_Pillar.troy", "Thresh_Skin02_R_Sparks.troy", "Thresh_W_Shield_break.troy",
        "Thresh_Lantern_cas_red.troy",
    };

    // The champion's too, from a buff whose caster is the unit he strikes.
    private static readonly HashSet<string> OwnerAuthor = new(StringComparer.OrdinalIgnoreCase) { "Zed_Ult_Impact.troy", "Zed_Stormblade_Ult_Impact.troy" };

    // Flag 0x100 (BindFlexToOwnerPAR) in every create of the 3.11 and 3.12 replays: 3 432 of 3 432 for Jinx's minigun, 252 of 252 for Nami, 259 of 259
    // for Aatrox, 149 of 149 for Thresh, 22 of 22 for Lissandra. The two Crit_Long names are in no replay and follow the eight others of the minigun.
    private static readonly HashSet<string> PowerFlex = new(StringComparer.OrdinalIgnoreCase)
    {
        "Aatrox_W_WeaponLife.troy", "Aatrox_W_WeaponLifeR.troy", "Aatrox_W_WeaponPower.troy", "Aatrox_W_WeaponPowerR.troy",
        "Jinx_Q_Minigun_Cas_PointBlank.troy", "Jinx_Q_Minigun_Cas_Short.troy", "Jinx_Q_Minigun_Cas_Medium.troy", "Jinx_Q_Minigun_Cas_Long.troy",
        "Jinx_Q_Minigun_Cas_Long2.troy", "Jinx_Q_Minigun_Crit_Cas_PointBlank.troy", "Jinx_Q_Minigun_Crit_Cas_Short.troy",
        "Jinx_Q_Minigun_Crit_Cas_Medium.troy", "Jinx_Q_Minigun_Cas_Crit_Long.troy", "Jinx_Q_Minigun_Cas_Crit_Long2.troy",
        "Lissandra_R_Mark.troy", "Nami_E_cas.troy", "Thresh_Lantern_cas_red.troy", "Thresh_Q_whip_pull_beam.troy", "Thresh_W_LightShaft.troy",
        // The champions 1.0.0.150 already had: Sejuani 2 340 of 2 340, Master Yi 167, Nautilus 125, Soraka 152, Rengar 55 of 55; Deathfire Grasp 34 of 34.
        "Sejuani_Passive.troy", "Sejuani_Passive_Self.troy", "MasterYi_Base_Q_Cas.troy", "MasterYi_Base_R_Buf.troy", "MasterYi_Base_R_Buf_Lvl2.troy",
        "MasterYi_Base_R_Buf_Lvl3.troy", "Nautilus_Passive_Root_02.troy", "Nautilus_Q_mis_tar_base.troy", "Nautilus_Q_mis_tar_self.troy",
        "Nautilus_Q_impact_enemy_sound.troy", "Nautilus_Q_impact_terrain_sound.troy", "Soraka_AstralBless_buf.troy", "Wish_tar.troy",
        "RengarWheal.troy", "obj_DeathfireGrasp_debuff.troy",
    };

    // Names Riot's 3.12 server sent whole and the client has no file for, so it draws nothing: Fizz's splash with its trailing space (11 of 11), the
    // storm's second ring (20 of 20), Pix's signal (4 of 4).
    private static readonly HashSet<string> Lost = new(StringComparer.OrdinalIgnoreCase)
    {
        "Fizz_SharkSplash_Ground.troy ", "Viktor_ChaosStorm_indicator_02.troy", "WaenaSignalNovaReverse.troy",
    };

    /// <summary>The name an effect create is hashed from: the asset's stem, or Riot's whole name for the ones the client cannot find.</summary>
    public static string WireName(string effect) => Lost.Contains(effect) ? effect : Amberline.Data.GameData.ParticleStem(effect);

    // Turned (flag 0x10) without flag 0x80 in every create of the replays, though the script written here names FacesTarget.
    private static readonly HashSet<string> Turned = new(StringComparer.OrdinalIgnoreCase)
    {
        "Jinx_W_Beam.troy", "Lissandra_E_End.troy", "Lucian_W_blowup.troy", "Quinn_E_end.troy", "Thresh_R_wall_teeth.troy",
        "Thresh_R_warning_green.troy", "Thresh_R_warning_red.troy",
    };

    internal static bool OnlyTurned(string effect) => Turned.Contains(effect);

    internal static bool HasPowerFlex(string effect) => PowerFlex.Contains(effect);

    internal static bool HasPoint(string effect) => ScriptPoint.Contains(effect) || OwnPoint.Contains(effect);

    internal static bool HasAuthor(string effect) => Author.Contains(effect) || OwnerAuthor.Contains(effect);

    internal static bool OwnerIsAuthor(string effect) => OwnerAuthor.Contains(effect);
}
