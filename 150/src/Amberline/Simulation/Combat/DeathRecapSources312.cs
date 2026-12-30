using Amberline.Core;
using Amberline.Data;
using Amberline.Network.Protocol;

namespace Amberline.Simulation.Combat;

/// <summary>
/// What a hit of a script is named in the 3.12 death recap. The client reads two hashes in ParamsDamage, the script that dealt the damage
/// and its parent, and the kind of the parent (the low four bits of the last word). The row's name and icon are the parent's: a spell record
/// (kind 0, HudDeathRecap::GetAbilityInfo 0x981e44, by its AlternateName when it has one), one of the attacker's items (1, 0x981fee), a buff
/// script (2), the champion's passive (3, 0x981ea0) or the basic attack (4). The tables are the pairs of the recorded 3.11 and 3.12 games.
/// </summary>
public static class DeathRecapSources312
{
    // script>parent, or the script alone when it is its own parent; several parents are told apart by the spell of the chain.
    private const string Spells = """
        AatroxEConeMissile AatroxEConeMissile2 AatroxQDescent AatroxR AatroxWONHAttackLife AatroxWONHAttackPower AatroxWONHPower AbsoluteZero
        AhriFoxFireMissileTwo>AhriFoxFireMissile AhriOrbDamage>AhriOrbofDeception|AhriOrbMissile AhriOrbDamageSilence>AhriOrbMissile
        AhriSeduceMissile>AhriSeduce AhriTumbleMissile AkaliMota AkaliShadowDanceKick AkaliShadowSwipe AlistarTrample
        AlphaStrikeTarget>AlphaStrike|AlphaStrikeBounce AlZaharCalloftheVoidMissile>AlZaharCalloftheVoid AlZaharMaleficVisions AlZaharNetherGrasp
        AlZaharNullZone AuraofDespair BantamTrapTarget>BantamTrap BlindingDart BlindMonkEOne BlindMonkQOne BlindMonkQTwoDash BlindMonkRKick
        BlueCardAttack>PickACard BrandAblaze BrandBlazeMissile>BrandBlaze BrandConflagration BrandFissure BrandWildfire BrandWildfireMissile>BrandWildfire
        Burning>BlessingoftheLizardElder BurningAgony BushwhackDamage>Bushwhack BusterShot CaitlynAceintheHoleMissile>CaitlynAceintheHole
        CaitlynEntrapmentMissile>CaitlynEntrapment CaitlynHeadshotMissile CaitlynPiltoverPeacemaker CaitlynYordleTrapSight>CaitlynYordleTrap
        CannonBarrageBall>CannonBarrage CardmasterStack CassiopeiaMiasmaPoison>CassiopeiaMiasma CassiopeiaNoxiousBlastPoison>CassiopeiaNoxiousBlast
        CassiopeiaPetrifyingGazeSpell>CassiopeiaPetrifyingGaze CassiopeiaTwinFang CH1ConcussionGrenadeSpell>CH1ConcussionGrenade
        CH1ConcussionGrenadeUpgrade>CH1ConcussionGrenade Crowstorm CurseoftheSadMummy DangerZoneTarget>CarpetBomb DariusCleave DariusExecute
        DariusHemoInternal DariusNoxianTacticsONHAttack Dazzle DeadlyVenom_Internal DefensiveBallCurl Defile DianaArcThrow>DianaArc DianaOrbsMissile
        DianaTeleport Disintegrate DragonBurning DrainChannel DravenDoubleShotMissile>DravenDoubleShot DravenR>DravenRCast DravenSpinningAttack
        DravenSpinningAttack2 DravenSpinningAttackCrit EliseHumanQ EliseHumanWBoom>EliseHumanW EliseR EliseSpiderQCast EnchantedCrystalArrow EvelynnE EvelynnR
        EvelynnRavageDot>EvelynnE ExplosiveCartridges>H28GEvolutionTurret ExplosiveShotDebuff>DetonatingShot Expunge
        EzrealArcaneShiftMissile>EzrealArcaneShift EzrealEssenceFluxMissile>EzrealEssenceFlux EzrealMysticShotMissile>EzrealMysticShot
        EzrealMysticShotPulseMissile>EzrealMysticShot EzrealTrueshotBarrage FallenOne Feast FeralScream FiddlesticksDarkWind
        FiddleSticksDarkWindMissile>FiddlesticksDarkWind FioraBasicAttack>FioraQLunge FioraBasicAttack2>FioraQLunge FioraDanceStrike>FioraDance
        FioraQ>FioraQLunge FioraQLunge FioraRiposteMissile>FioraRiposte FizzJumpTwo FizzMarinerDoomBomb>FizzMarinerDoom|FizzMarinerDoomMissile
        FizzPiercingStrike FizzSeastonePassive FizzSeastoneTrident FizzTrickSlam>FizzJump FlashFrost FlashFrostSpell>FlashFrost Fling ForcePulse FrostArrow
        Frostbite GarenBladestorm GarenJustice GarenSlash2>GarenSlash3 Gemcraft GGSpray>GGun GlacialStorm GodofDeath goldcardattack>PickACard
        GragasBarrelRollBoom>GragasBarrelRoll GragasBodySlam GragasExplosiveCaskBoom>GragasExplosiveCask GravesChargeShotShot>GravesChargeShot
        GravesChargeShotXplode>GravesChargeShotShot GravesClusterShotAttack>GravesClusterShot GravesSmokeGrenadeBoom>GravesSmokeGrenade HallucinateFull
        HateSpikeLineMissile>EvelynnQ Headbutt HecarimRampAttack HecarimRapidSlash HecarimUltMissile
        HecarimUltMissileSkn4C>HecarimUltMissile HecarimUltMissileSkn4L1>HecarimUltMissile HecarimUltMissileSkn4L2>HecarimUltMissile
        HecarimUltMissileSkn4R1>HecarimUltMissile HecarimUltMissileSkn4R2>HecarimUltMissile HecarimW HextechMicroRocketsMissile>HextechMicroRockets
        HowlingGaleSpell>HowlingGale HungeringStrike IceBlast Incinerate InfectedCleaverMissile>InfectedCleaverMissileCast InfernalGuardian
        InfernalGuardianBurning>InfernalGuardian InfiniteDuressChannel>InfiniteDuress Infuse ItemHurricaneAttack>ItemHurricane
        ItemHurricaneJinxAttack>ItemHurricaneJinxAttack|ItemHurricane JarvanIVCataclysmAttack>JarvanIVCataclysm
        JarvanIVDemacianStandardDelay>JarvanIVDemacianStandard JarvanIVDragonStrike JarvanIVMartialCadenceAttack JavelinToss JaxCounterStrike JaxEmpowerTwo
        JaxLeapStrikeAttack>JaxLeapStrike JaxRelentlessAttack JayceHyperChargeRangedAttack JaycePassiveMeleeAttack JayceShockBlastMis JayceShockBlastWallMis
        JayceStaticField JayceThunderingBlow JayceToTheSkies JinxEFireBurn>JinxE JinxQAttack JinxQAttack2 JinxQCritAttack JinxR>JinxRWrapper
        JinxWMissile>JinxW JudicatorReckoning JudicatorRighteousFuryAttack KarmaQMissile>KarmaQ KarmaQMissileMantra KarmaSpiritBind KatarinaE KatarinaQ
        KatarinaQMark>KatarinaQ KatarinaQMis>KatarinaQ KatarinaRMis KatarinaW KennenBringTheLight KennenLightningRushDamage>KennenLightningRush KennenMegaProc
        KennenShurikenHurlMissile1 KennenShurikenStorm KhazixE KhazixPDamage KhazixQ KhazixQDR KhazixQLong KhazixWMissile>KhazixW|KhazixWLong
        KogMawBioArcaneBarrageAttack KogMawCausticSpittle KogMawIcathianSurprise KogMawLivingArtillery KogMawVoidOozeMissile>KogMawVoidOoze Landslide LayWaste
        LeblancChaosOrb LeblancChaosOrbM LeblancChaosOrbMProc LeblancChaosOrbProc LeblancSlideMove LeblancSlideMoveM LeblancSoulShackle LeblancSoulShackleM
        LeonaBasicAttack>LeonaZenithBladeMissile LeonaBasicAttack2>LeonaZenithBladeMissile LeonaBasicAttack3>LeonaZenithBladeMissile
        LeonaBasicAttack4>LeonaZenithBladeMissile LeonaShieldOfDaybreakAttack>LeonaShieldOfDaybreak LeonaSolarBarrier LeonaSolarFlare
        LeonaSunlight>LeonaShieldOfDaybreak|LeonaZenithBlade|LeonaSolarBarrier|LeonaSolarFlare LeonaZenithBladeMissile>LeonaZenithBlade
        LissandraEDamage>LissandraE|LissandraEMissile LissandraQShards LissandraRDamage>LissandraR LissandraW LucianQ LucianRMissile LucianRMissileOffhand
        LucianWDebuff>LucianWMissile LuluFaerieBurn>LuluE LuluPassiveMissile LuluQMissile>LuluQ LuluQMissileTwo>LuluQ LuxLightBindingMis>LuxLightBinding
        LuxLightstrikeKugel LuxMaliceCannonMis>LuxMaliceCannon MalphiteCleave MaokaiDrain3 MaokaiSapling2Boom>MaokaiSapling2 MaokaiSaplingMine>MaokaiSapling2
        MaokaiTrunkLine MaokaiTrunkLineMissile>MaokaiTrunkLine MaokaiUnstableGrowth MasterYiDoubleStrike MissFortuneBullets>MissFortuneBulletTime
        MissFortuneBulletsClone>MissFortuneBulletTime MissFortunePassive MissFortuneRicochetShot MissFortuneRShotExtra>MissFortuneRicochetShot
        MissFortuneScatterAoE>MissFortuneScattershot MissileBarrageMissile MissileBarrageMissile2 MoltenShield MonkeyKingDecoySwipe>MonkeyKingDecoy
        MonkeyKingNimbusKick MonkeyKingNimbusKickClone MonkeyKingQAttack MonkeyKingSpinToWin MordekaiserCOTGDot>MordekaiserChildrenOfTheGrave
        MordekaiserCreepingDeathDebuff>MordekaiserCreepingDeathCast MordekaiserMaceOfSpadesDmg>MordekaiserMaceOfSpades
        MordekaiserNukeOfTheBeastDmg>MordekaiserMaceOfSpades MordekaiserSyphonDmg>MordekaiserSyphonOfDestruction NamiE NamiQMissile>NamiQ NamiRMissile>NamiR
        NamiWEnemy NamiWMissileEnemy>NamiWAlly|NamiWEnemy NautilusAnchorDragMissile>NautilusAnchorDrag NautilusRavageStrikeAttack NautilusSplashZone
        NautilusSplashZoneSplash NautilusWDoT NetherBladeBuff>NetherBlade NidaleeTakedownAttack>NidaleeTakedownAttack|Takedown NocturneDuskbringer
        NocturneUmbraBladesAttack NocturneUnspeakableHorror NullLance NunuQBuffLizard>Consume ObduracyAttack OdinCenterRelicBuffDamage OdinGuardianSpellAttack
        OlafAxeThrowDamage>OlafAxeThrowCast OlafRecklessStrike OrianaDetonateCommand OrianaDissonanceCommand OrianaIzunaDamage>OrianaIzunaCommand|OrianaIzuna
        OrianaRedactDamage>OrianaRedactCommand OrianaSpellSword Overload Pantheon_GrandSkyfall_FallD>Pantheon_GrandSkyfall_Jump
        Pantheon_HeartseekerChannel>Pantheon_Heartseeker Pantheon_LeapBash Pantheon_Throw PantheonBasicAttack>AhriSeduce Parley PhosphorusBomb
        PoisonTrailTarget>PoisonTrail PoppyDevastatingBlow PoppyEPushEnemy>PoppyHeroicCharge PoppyHeroicCharge Pounce PowerBall PowerFistAttack Pulverize
        QuinnE QuinnQMissile>QuinnQ QuinnR QuinnValorQ QuinnWDamage RedCardAttack>PickACard RenektonCleave RenektonExecute>RenektonPreExecute
        RenektonReignOfTheTyrant RenektonSliceAndDice>RenektonSliceAndDice|RenektonDice RenektonSuperExecute>RenektonPreExecute RengarEFinal RengarEFinalMAX
        RengarNewPassiveBuffDash RengarW RicochetAttack RiftWalk RivenLightsaberMissile>RivenIzunaBlade RivenLightsaberMissileSide>RivenIzunaBlade RivenMartyr
        RivenTriCleaveDamage>RivenTriCleaveDamage|RivenTriCleave|RivenTriCleaveBuffer RocketGrabMissile>RocketGrab RocketJump
        RumbleCarpetBombBurnOrder>RumbleCarpetBombMissile RumbleFlameThrowerBurn>RumbleFlameThrower RumbleGrenadeMissile>RumbleGrenade RumbleOverheatAttack
        RunePrison RupturePopup>Rupture SadMummyBandageToss>BandageToss ScurvyStrike SealFateMissile>WildCards SeismicShard SejuaniArcticAssault
        SejuaniGlacialPrison>SejuaniGlacialPrisonStart SejuaniGlacialPrisonCast>SejuaniGlacialPrisonStart SejuaniNorthernWinds>SejuaniNorthernWindsEnrage
        SejuaniNorthernWindsEnrageDamage SejuaniWintersClaw ShacoBoxSpell>JackInTheBox Shatter ShenKiAttack ShenShadowDash ShenVorpalStar
        ShyvanaDoubleAttackDragon ShyvanaDoubleAttackHit ShyvanaDoubleAttackHitDragon ShyvanaFireballDragon2 ShyvanaFireballMissile>ShyvanaFireball
        ShyvanaFireballMissileMinion>ShyvanaFireballDragon2 ShyvanaIDDamage>ShyvanaImmolateDragon|ShyvanaTransformCast ShyvanaImmolationAura
        ShyvanaTransformLeap>ShyvanaTransformCast SiphoningStrikeAttack slash>slashCast|slash SonaAriaofPerseveranceAttack SonaAriaofPerseveranceUpgrade
        SonaCrescendo SonaHymnofValorAttack SonaHymnofValorAttackUpgrade SonaHymnofValorMissile>SonaHymnofValor SonaSongofDiscordAttack
        SonaSongofDiscordAttackUpgrade SowTheWind SpellFlux SpellFluxMissile>SpellFlux SpiralBladeMissile>SpiralBlade SpiritFire SprayAndPrayAttack
        StarcallDamage>Starcall StaticField SummonerDot SwainBeamDamage>SwainDecrepify SwainMetaNuke>SwainMetamorphism SwainShadowGrasp SwainTorment
        SweepingBlow>BlindMonkQOne Swipe SyndraEMarker>SyndraEMissile|SyndraE5Missile SyndraQSpell SyndraRSpell SyndraWDebuff TalonBleedDebuff
        TalonNoxianDiplomacyAttack>TalonNoxianDiplomacyAttack|TalonCutthroat TalonRakeMissileOne TalonRakeMissileTwo>TalonRakeMissileOne
        TalonShadowAssaultMisOne>TalonShadowAssault TalonShadowAssaultMisTwo>TalonShadowAssault Tantrum TaricHammerSmash ThreshBasicAttack1L
        ThreshBasicAttack1M ThreshBasicAttack1S ThreshEMissile1 ThreshQMissile>ThreshQ ThreshQPassive ThreshRTrigger1 ThreshRTrigger2 ThreshRTrigger3
        ThreshRTrigger4 TimeBomb ToxicShot ToxicShotAttack ToxicShotParticle Tremors2 TrundlePain TwoShivPoison UdyrBearAttack UdyrPhoenixActivation
        UdyrPhoenixBreath>UdyrPhoenixStance UdyrSpiritBearAttack UdyrTigerAttack UdyrTigerAttackUlt UdyrTigerPunchBleed UdyrTurtleAttack UdyrTurtleAttackUlt
        UFSlash UrgotCorrosiveDebuff UrgotHeatseekingHomeMissile>UrgotHeatseekingMissile UrgotHeatseekingLineMissile>UrgotHeatseekingMissile
        VarusEMissile>VarusE VarusQMissile>VarusQ|VarusQMissile VarusRMissile>VarusR VarusRSecondary>VarusR VarusW VarusWDetonate
        VayneCondemnMissile>VayneCondemn VayneSilveredBolts VayneTumbleAttack VayneTumbleUltAttack ViEArea>ViEAttack ViEAttack ViktorChaosStorm
        ViktorChaosStormAOE>ViktorChaosStorm ViktorDeathRay ViktorDeathRayDOT>ViktorDeathRay ViktorDeathRayFixMissile>ViktorDeathRay
        ViktorDeathRayFixMissileAugmented>ViktorDeathRay ViktorPowerTransfer ViQDash ViQMissile ViRHit ViRMissile ViW
        VladimirHemoplagueDebuff>VladimirHemoplague VladimirSanguinePool VladimirTidesofBloodNuke VladimirTransfusion VolibearE VolibearQAttack
        VolibearRChain>VolibearR VolibearW VolleyAttack>Volley VorpalSpikesMissle VorpalSpikesMissle2 VorpalSpikesMissle5 WujuStyleSuperCharged>WujuStyle
        XenZhaoParry XenZhaoSweep XenZhaoThrust>XenZhaoComboTarget XenZhaoThrust2>XenZhaoComboTarget XenZhaoThrust3>XenZhaoComboTarget
        XerathArcaneBarrageDIMinion>XerathArcaneBarrageWrapper|XerathArcaneBarrageWrapperExt XerathArcanopulseDarkIron>XerathArcanopulse
        XerathArcanopulseDIExtended>XerathArcanopulseExtended XerathMageChains XerathMageChainsExtended XinZhaoBasicAttack>XenZhaoSweep
        XinZhaoBasicAttack2>XenZhaoSweep YorickDecayedLogic>YorickDecayed YorickRAPetBuff2>YorickReviveAlly YorickRavenous YorickRavenousLogic>YorickRavenous
        YorickSpectral YorickSpectralLogic>YorickSpectral YorickSummonDecayed>YorickDecayed ZacEHit>ZacE ZacQHit>ZacQ ZacR ZacW ZedMarker
        ZedPBAOE>ZedPBAOEDummy ZedShurikenMisOne ZedShurikenMisThree ZedShurikenMisTwo ZedUltExecute>ZedUltDash ZephyrsLamentBurn ZiggsE3>ZiggsE
        ZiggsEMine>ZiggsE ZiggsPassiveAttack ZiggsQSpell>ZiggsQ ZiggsQSpell2>ZiggsQ ZiggsQSpell3>ZiggsQ ZiggsRBoom>ZiggsR ZiggsRBoomExtraLong>ZiggsR
        ZiggsRBoomMedium>ZiggsR ZiggsW ZyraBrambleZoneSplash ZyraGraspingPlantAttack ZyraGraspingPlantAttack2 ZyraGraspingPlantAttack2Fire
        ZyraGraspingPlantAttackFire ZyraGraspingRoots ZyraPassiveDeathManager ZyraPassiveDeathManagerFire ZyraQFissure ZyraThornPlantMissile
        ZyraThornPlantMissileFire ZyraThornPlantMissileOnSpawn ZyraThornPlantMissileSpawnF
        """;

    // The items' scripts: the parent is the item's number, or the item's active spell.
    private const string Items = """
        3077>3077|3074 3115 3153 BilgewaterCutlass DeathfireGraspSpell>DeathfireGrasp EntropyBurning>OdinEntropicClaymore ItemFrozenFist>3025
        ItemLizardDoT>3209 ItemStatikShankChain>3087 ItemSwordOfFeastAndFamine ItemTiamatCleave LichBane>3100 Muramana SunfireCloakParticle>3068
        Thornmail>3075
        """;

    // The scripts a champion's own character script applies.
    private const string Passives = """
        AkaliTwinDisciplines>CharScriptAkali Defile>CharScriptKarthus DetonatingShot>CharScriptTristana DianaPassive>CharScriptDiana
        EternalThirstIcon>CharScriptWarwick LuxIlluminationPassive>CharScriptLux RapidReload>CharScriptCorki StaticField>CharScriptBlitzcrank
        ToxicShot>CharScriptTeemo VayneSilveredBolts>CharScriptVayne ZacRebirthActive>CharScriptZac
        """;

    // The scripts of this project that deal a hit the games name otherwise: ours, then the recorded one.
    private static readonly Dictionary<string, string> Names = new(StringComparer.OrdinalIgnoreCase)
    {
        ["AkaliTwinAP"] = "AkaliTwinDisciplines", ["CharScriptDiana"] = "DianaPassive", ["CharScriptKarma"] = "KarmaQMissileMantra",
        ["CharScriptThresh"] = "ThreshQPassive", ["CharScriptWarwick"] = "EternalThirstIcon", ["CharScriptZed"] = "ZedMarker",
        ["KhazixPassive"] = "KhazixPDamage", ["ViWMarker"] = "ViW", ["3025"] = "ItemFrozenFist", ["3087"] = "ItemStatikShankChain", ["3100"] = "LichBane",
        // Spellsword (mastery 544) strikes from a buff every champion carries; its row is the mastery's.
        ["APBonusDamageToTowers"] = "544",
    };

    private static readonly Lazy<Dictionary<string, (DeathRecapEventSource Kind, string[] Parents)>> Sources = new(() =>
    {
        var all = new Dictionary<string, (DeathRecapEventSource, string[])>(StringComparer.OrdinalIgnoreCase);
        void Read(string table, DeathRecapEventSource kind)
        {
            foreach (var entry in table.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries))
            {
                var at = entry.IndexOf('>');
                all.TryAdd(at < 0 ? entry : entry[..at], (kind, at < 0 ? [entry] : entry[(at + 1)..].Split('|')));
            }
        }
        Read(Spells, DeathRecapEventSource.Spell);
        Read(Items, DeathRecapEventSource.Item);
        Read(Passives, DeathRecapEventSource.Character);
        return all;
    });

    internal static void Prepare() => _ = Sources.Value;

    /// <summary>
    /// The origin of a script's hit: <paramref name="known"/> is what the chain answers (the spell of its slot, its item), null when it
    /// answers nothing. A script none of the games shows keeps that answer; with none, it is named by its own spell record, else by the
    /// passive of the champion it belongs to.
    /// </summary>
    public static DeathRecapOrigin? Of(Entity attacker, string script, DeathRecapOrigin? known)
    {
        if (attacker.NetId == 0 || string.IsNullOrEmpty(script)) return known;
        // A pet's or a monster's hit keeps the origin of its owner's spell or of the world script.
        if (attacker.UnitType != UnitType.Hero || attacker.Team is not (Team.Order or Team.Chaos)) return known;
        // An origin the catalogs refused (a spell whose rank the frame does not carry) names nothing: the row would be missing.
        if (known == DeathRecapOrigin.Unclassified) known = null;
        if (Names.TryGetValue(script, out var recorded)) script = recorded;
        if (Sources.Value.TryGetValue(script, out var source))
        {
            var parent = source.Parents[0];
            if (source.Parents.Length > 1 && known is { } chain)
                parent = source.Parents.FirstOrDefault(name => ProtocolEncoding.HashString(name) == chain.SourceScriptNameHash) ?? parent;
            return Make(source.Kind, parent);
        }
        if (known is not null) return known;
        // A mastery's damage (544, Arcane Blade) is its own row, with the kind of a character script.
        if (script.Length == 3 && script.All(char.IsAsciiDigit)) return Make(DeathRecapEventSource.Character, script);
        // A swing a pet's script deals itself (MalzaharVoidlingBasicAttack) stays a basic attack.
        if (script.Contains("BasicAttack", StringComparison.OrdinalIgnoreCase) || script.Contains("CritAttack", StringComparison.OrdinalIgnoreCase))
            return Make(DeathRecapEventSource.BasicAttack, script);
        // An item's script is named by its number.
        if (script.Length == 4 && script.All(char.IsAsciiDigit)) return Make(DeathRecapEventSource.Item, script);
        return GameData.Default.HasSpell(script) ? Make(DeathRecapEventSource.Spell, script)
            : Make(DeathRecapEventSource.Character, "CharScript" + attacker.ChampionName);

        DeathRecapOrigin Make(DeathRecapEventSource kind, string parent)
        {
            var origin = known ?? new DeathRecapOrigin(DeathRecapEventSource.Spell, DeathRecapEventSource.Character, 0, 0, attacker.NetId,
                (byte)attacker.Team, DeathRecapSourceType.Hero);
            return origin with
            {
                Row = new DeathRecapRow(kind == DeathRecapEventSource.BasicAttack ? kind : !script.All(char.IsAsciiDigit) ? DeathRecapEventSource.Spell
                        : script.Length == 3 ? DeathRecapEventSource.Character : DeathRecapEventSource.Item,
                    kind, ProtocolEncoding.HashString(script), ProtocolEncoding.HashString(parent)),
            };
        }
    }

    /// <summary>The origin of a swing made with an attack override (VayneTumbleAttack): its own row in the games recorded, else <paramref name="known"/>.</summary>
    public static DeathRecapOrigin? OfAttack(Entity attacker, string script, DeathRecapOrigin? known) =>
        Sources.Value.ContainsKey(script) ? Of(attacker, script, known) : known;
}
