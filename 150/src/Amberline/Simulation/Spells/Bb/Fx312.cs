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
        // The champions 1.0.0.150 already had, not in Fx150FourthNetId: every create of each name in the replays of 3.11 and 3.12 (at least 2) names the
        // champion. The client reads the unit's skin from it: Ice Drake Shyvana's Flame Breath burst is drawn with its base emitters without it. The names
        // of the caster's team, not seen in a spectator's record, follow the enemy ones; Shyvana_frostshyvana follows the burst it stands for.
        "Annie_Q_tar.troy", "Annie_Q_tar_02.troy", "Annie_W_buf.troy", "blindMonk_Q_resonatingStrike_tar.troy", "blindMonk_Q_tar_indicator.troy",
        "CassMiasma_tar_green.troy", "CassNoxiousSnakePlane_green.troy", "corki_MissleBarrage_DD_tar.troy", "corki_MissleBarrage_std_tar.troy",
        "corki_phosphorous_bomb_tar.troy", "cryo_Crystalize.troy", "cryo_FlashFrost_tar.troy", "cryo_FrostBite_chilled_tar.troy",
        "cryo_storm_green_team.troy", "cryo_storm_red_team.troy", "CurseBandages_cas1.troy", "darius_E_tar.troy", "darius_E_tar_02.troy",
        "darius_E_tar_unit_trail.troy", "darius_R_tar.troy", "darius_R_tar_02.troy", "darius_R_tar_03.troy", "darius_W_tar.troy", "DarkWind_tar.troy",
        "eyeforaneye_cas.troy", "EyeoftheStorm_buf.troy", "GateMarker_green_Underworld.troy", "Global_Heal.troy", "Graves_Base_BA_tar.troy",
        "Graves_Base_BA_tar_crit.troy", "Graves_ClusterShot_Tar.troy", "Graves_SmokeGrenade_Boom.troy", "Graves_SmokeGrenade_Cloud_Team_Green.troy",
        "Graves_SmokeGrenade_Cloud_Team_Red.troy", "Hallucinate_nova.troy", "HallucinatePoof.troy", "Hecarim_Q_tar.troy", "Hecarim_R_impact.troy",
        "Hecarim_R_tar.troy", "Hecarim_W_debuff.troy", "HowlingGale_cas.troy", "JackintheboxPoof2.troy", "katarina_shadowStep_cas.troy",
        "katarina_shadowStep_return.troy", "katarina_shadowStep_Sand_return.troy", "katarina_shadowStep_tar.troy",
        "leBlanc_chaosOrb_impact_small_ult_tar.troy", "LOC_fear.troy", "LuxBlitz_nova.troy", "LuxLightstrike_mis.troy", "LuxLightstrike_tar_green.troy",
        "LuxLightstrike_tar_red.troy", "LuxMaliceCannon_beam.troy", "LuxMaliceCannon_beammiddle.troy", "LuxMaliceCannon_cas.troy", "LuxMaliceCannon_tar.troy",
        "maoki_trunkSmash_cas.troy", "MasterYi_Base_Q_Tar.troy", "nidalee_bushwhack_set_02.troy", "nidalee_bushwhack_trigger_01.troy",
        "nidalee_javelinToss_tar.troy", "nidalee_primalSurge_tar.troy", "pantheon_aoz_tar.troy", "pantheon_spearShot_tar.troy",
        "pantheon_spearShot_tar_02.troy", "permission_dark_matter_cas.troy", "permission_dark_matter_tar.troy", "permission_desecrate_green_cas.troy",
        "powerFist_Blitzcrank_skin08.troy", "powerFist_Blitzcrank_skin08_02.troy", "Powerfist_buf.troy", "shyvana_doubleAttack_tar.troy",
        "shyvana_flameBreath_dragon_burn.troy", "shyvana_flameBreath_indicator.troy", "shyvana_flameBreath_reignite.troy", "shyvana_flameBreath_tar_02.troy",
        "shyvana_frostshyvana_flameBreath_tar_02.troy", "shyvana_scorchedEarth_dragon_01_trail.troy", "shyvana_ult_tar.troy", "Shyvana_W_tar.troy",
        "soraka_infuse_ally_tar.troy", "soraka_infuse_enemy_tar.troy", "SowTheWind_tar.troy", "Summoner_Boost.troy", "Syndra_Orbs_Death_JusticarAlly.troy",
        "Syndra_R3_Spheres_Q5.troy", "talon_ult_cas.troy", "TEMP_AkaliPoof2.troy", "Trundle_E_PlagueBlock.troy", "Trundle_W_Green_Ring.troy",
        "Trundle_W_ground.troy", "Trundle_W_Red_Ring.troy", "udyr_bear_slam.troy", "Varus_R_secondary_beam.troy", "Varus_R_TendrilTarget.troy",
        "VarusEAOEMini.troy", "VarusECircleGreen.troy", "VarusECircleRed.troy", "VarusIdle.troy", "VarusQHit.troy", "VarusQHitMinion.troy", "VarusRHit.troy",
        "VarusRHitFlash.troy", "VarusW_counter_01.troy", "VarusW_counter_02.troy", "VarusW_counter_03.troy", "Viktor_Catalyst_buf.troy",
        "Viktor_Catalyst_green.troy", "Viktor_Catalyst_red.troy", "Viktor_ChaosStorm_beam.troy", "Viktor_ChaosStorm_green.troy", "Viktor_ChaosStorm_hit.troy",
        "Viktor_ChaosStorm_red.troy", "Viktor_Reverb_ShieldTar.troy", "Viktor_Reverb_tar.troy", "ViktorBasicAttack_tar.troy", "ViktorEntropicBeam_hit.troy",
        "xenZiou_AudaciousCharge_tar_unit_instant.troy", "xenZiou_utl_tar.troy", "xenZiou_utl_tar_02.troy", "xenZiou_utl_tar_03.troy",
        "Xerath_E_cas_green.troy", "Xerath_E_cas_red.troy", "ZiggsE_green.troy", "ZiggsE_mis_groundhit.troy", "ZiggsE_mis_mineopen.troy",
        "ZiggsE_Mis_Small.troy", "ZiggsE_red.troy", "ZiggsE_tar.troy", "ZiggsEMine.troy", "ZiggsQ_tar.troy", "ZiggsQBounce.troy", "ZiggsQExplosion.troy",
        "ZiggsR_flames_green_team.troy", "ZiggsR_flames_red_team.troy", "ZiggsR_green_preindicator.troy", "ZiggsR_Nova.troy", "ZiggsR_tar.troy",
        "ZiggsW_mis_ground.troy", "ZiggsW_tar.troy",
    };

    // The champion's too, from a buff whose caster is the unit he strikes.
    private static readonly HashSet<string> OwnerAuthor = new(StringComparer.OrdinalIgnoreCase) { "Zed_Ult_Impact.troy", "Zed_Stormblade_Ult_Impact.troy", "maokai_elementalAdvance_mis.troy" };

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
