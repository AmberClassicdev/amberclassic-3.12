#!/usr/bin/env python3
"""Server -> client packet formats of client 3.12.0.258, as walkers: each one reads a whole packet and must end on its last byte.

READERS[opcode] = (name, rule). A rule is a size, a set of sizes, or a function(bytes) that raises Bad when the packet does not
fit. Extended packets (0xFE, then the opcode as a u16 at 5) use their real opcode (0x100 and up). Channel 0, 5 and 6 packets are
not in this table.
"""
import struct


class Bad(ValueError):
    pass


class Cursor:
    def __init__(self, data, at=0):
        self.b, self.at = data, at

    def skip(self, n, what=''):
        if self.at + n > len(self.b):
            raise Bad(f'{what or "field"} at {self.at:#x} runs past the end ({len(self.b)} bytes)')
        self.at += n
        return self.at - n

    def get(self, code, what=''):
        size = struct.calcsize('<' + code)
        return struct.unpack_from('<' + code, self.b, self.skip(size, what))[0]

    def string(self, what=''):
        return bytes(self.b[(at := self.skip(n, what)):at + n]) if (n := self.get('I', what)) else b''

    def end(self):
        if self.at != len(self.b):
            raise Bad(f'walk ends at {self.at}, packet is {len(self.b)} bytes')


def c_string_tail(at):
    """The packet ends with the NUL of a string that starts at `at`."""
    def rule(b):
        if len(b) <= at or b.find(0, at) != len(b) - 1:
            raise Bad(f'the string at {at:#x} does not end on the last byte')
    return rule


def character_voice(b):
    """A u8 at 5: 1 resets the voice and one unused byte follows, 0 is followed by the voice name."""
    if b[5] != 1:
        c_string_tail(6)(b)
    elif len(b) != 7:
        raise Bad(f'{len(b)} bytes, expected 7')


def entries(count_at, count_code, head, size):
    """A count at `count_at`, then that many entries of `size` bytes from `head`."""
    def rule(b):
        n, = struct.unpack_from('<' + count_code, b, count_at)
        if len(b) != head + n * size:
            raise Bad(f'{n} entries need {head + n * size} bytes, packet is {len(b)}')
    return rule


def path(c, with_speed):
    """One unit's path: u8 (bit 0 teleport, bits 1-7 point count), u32 net id, u8 teleport id, speed block (33 bytes), points."""
    head = c.get('B', 'path header')
    count = head >> 1
    if not count:
        raise Bad('path without a point')
    c.skip(4 + (head & 1) + (33 if with_speed else 0), 'path head')
    flags = b''
    if count > 1:
        n = ((count - 2) >> 2) + 1
        flags = c.b[c.skip(n, 'path flags'):c.at]
    c.skip(4, 'first point')
    for i in range(2 * (count - 1)):
        c.skip(1 if flags[i >> 3] >> (i & 7) & 1 else 2, 'point')


def waypoint_group(with_speed):
    def rule(b):
        c = Cursor(b, 9)
        for _ in range(c.get('h', 'path count')):
            path(c, with_speed)
        c.end()
    return rule


def movement(c):
    """u8 kind, u32 sync id; 1 path with speed, 2 path, 3 stopped (position x z, facing x z)."""
    kind = c.get('B', 'movement kind')
    c.skip(4, 'movement sync id')
    if kind in (1, 2):
        path(c, kind == 1)
    elif kind == 3:
        c.skip(16, 'stop')


def cast_info(c):
    """SpellCastInfo: u16 length of the whole block, then the fields. 98 bytes + 17 per target."""
    start = c.at
    length = c.get('H', 'cast info length')
    c.skip(4 + 4 + 1 + 4 + 4 + 4 + 4, 'spell hash, cast id, level, attack speed, caster, package hash, missile id')
    c.skip(12 + 12, 'target position, target position end')
    c.skip(17 * c.get('B', 'target count'), 'targets')
    c.skip(4 * 5, 'times')
    c.skip(1 + 1 + 4 + 12, 'flags, slot, mana cost, launch position')
    c.skip(8, 'ammo used, ammo recharge time')
    if c.at - start != length:
        raise Bad(f'cast info is {c.at - start} bytes, its length says {length}')


def cast_spell_ans(b):
    c = Cursor(b, 10)
    cast_info(c)
    c.end()


def missile_replication(b):
    c = Cursor(b, 0x6E)
    cast_info(c)
    c.end()


def replication(b):
    """u32 sync id, u8 units; per unit u8 set mask, u32 net id; per set bit a u32 field mask, u8 length, that many bytes."""
    c = Cursor(b, 9)
    for _ in range(c.get('B', 'unit count')):
        sets = c.get('B', 'set mask')
        if not sets or sets & 0xC0:
            raise Bad(f'set mask {sets:02X}')
        c.skip(4, 'net id')
        for _ in range(bin(sets).count('1')):
            fields = c.get('I', 'field mask')
            n = c.get('B', 'set length')
            if n < bin(fields).count('1'):
                raise Bad('set shorter than one byte per field')
            c.skip(n, 'set values')
    c.end()


def is_building(b):
    return b[4] == 0xFF


def nested(c):
    """u16 (low bits: size of the nested packets), then [u16 size][packet] records."""
    size = c.get('H', 'nested size') & 0x1FFF
    stop = c.at + size
    while c.at < stop:
        n = c.get('H', 'nested packet size')
        yield bytes(c.b[c.skip(n, 'nested packet'):c.at])
    if c.at != stop:
        raise Bad('nested packets do not end on their size')


def enter_visibility(b):
    c = Cursor(b, 5)
    for packet in nested(c):
        check(packet)
    if c.at == len(b):
        return
    if is_building(b):
        c.skip(1, 'building byte')
        return c.end()
    c.skip(7 * c.get('B', 'item count'), 'items')
    if c.get('B', 'shield flag'):
        c.skip(12, 'shields')
    for _ in range(c.get('I', 'character stack count')):
        c.string('character name')
        c.skip(4 + 1 + 4, 'skin id, flags, stack id')
    c.skip(4 + 1 + 12, 'look-at: net id, type, position')
    if c.at < len(b):
        movement(c)
    c.end()


def enter_local_visibility(b):
    c = Cursor(b, 5)
    for packet in nested(c):
        check(packet)
    if len(b) - c.at not in (0, 8):
        raise Bad(f'{len(b) - c.at} bytes after the nested packets')


def fx_group(b):
    c = Cursor(b, 5)
    for _ in range(c.get('B', 'group count')):
        c.skip(18, 'group')
        c.skip(60 * c.get('B', 'effect count'), 'effects')
    c.end()


def anim_states(b):
    c = Cursor(b, 5)
    for _ in range(c.get('B', 'pair count')):
        c.string('from')
        c.string('to')
    c.end()


def slot_spell_data(b):
    kind = b[6]
    if kind == 1:
        return c_string_tail(7)(b)
    need = {0: 8, 2: 11, 3: 11, 4: 11, 5: 8}.get(kind)
    if kind == 6:
        need = 8 + 4 * b[7]
    if len(b) != need:
        raise Bad(f'type {kind} needs {need} bytes, packet is {len(b)}')


# taille des parametres par evenement (constatee dans les replays ; nom de classe : liste des evenements)
RECAP_PARAMS = {16: 31, 17: 31, 45: 23, 46: 19}
EVENT_PARAMS = {4: 60, 31: 60, 36: 60, 67: 32}             # les autres vus : 5 octets
WORLD_EVENT_PARAMS = {110: 8, 111: 8, 109: 4, 118: 4, 139: 72, 140: 72, 141: 72, 142: 72}
# Dominion, vus en 3.11 sous le numero 3.12 moins 4 ; 113 n'est vu nulle part, taille des messages voisins 110 a 112
EVENT_PARAMS.update({**dict.fromkeys(range(119, 129), 8), **dict.fromkeys(range(129, 134), 4)})
WORLD_EVENT_PARAMS.update({112: 8, 113: 8})


def death_recap(b):
    size, count = struct.unpack_from('<II', b, 0xE)
    o = 0x16
    for _ in range(count):
        if o + 7 > len(b):
            raise Bad('entree coupee')
        event = b[o + 6]
        if event not in RECAP_PARAMS:
            raise Bad(f'evenement {event} non releve')
        o += 11 + RECAP_PARAMS[event]
    if o != len(b) or size != len(b) - 0x16:
        raise Bad(f'fin a {o}, taille annoncee {size}, paquet {len(b)}')


def event_params(at, sizes, other):
    def rule(b):
        need = at + sizes.get(b[5], other)
        if len(b) != need:
            raise Bad(f'evenement {b[5]} : {need} octets attendus, {len(b)} recus')
    return rule


def hero_stats(b):
    """u32 longueur (elle comprise), puis une valeur par statistique ; la liste vient des donnees du client."""
    size, = struct.unpack_from('<I', b, 5)
    if size != len(b) - 5:
        raise Bad(f'longueur annoncee {size}, {len(b) - 5} octets')


def health_bar(b):
    need = 11 if b[5] & 2 else 7
    if len(b) != need:
        raise Bad(f'flags {b[5]:02X} need {need} bytes')


READERS = {
    0x00: ('Dummy', 5),
    0x03: ('Barrack_SpawnUnit', 20),
    0x04: ('S2C_SwitchNexusesToOnIdleParticles', 5),
    0x07: ('UpdateGoldRedirectTarget', 9),
    0x0B: ('RemoveItemAns', 7),
    0x0C: ('Basic_Attack', 15),
    0x0E: ('S2C_CloseShop', 5),
    0x0F: ('S2C_Reconnect', 9),
    0x10: ('UnitAddEXP', 13),
    0x11: ('S2C_EndSpawn', 5),
    0x15: ('NPC_UpgradeSpellAns', 8),
    0x17: ('ChangeSlotSpellData', slot_spell_data),
    0x18: ('NPC_MessageToClient', c_string_tail(0x17)),
    0x1A: ('Basic_Attack_Pos', 23),
    0x1B: ('NPC_ForceDead', 9),
    0x1C: ('NPC_BuffUpdateCount', 19),
    0x1E: ('NPC_BuffReplaceGroup', entries(13, 'B', 14, 9)),
    0x1F: ('NPC_SetAutocast', 7),
    0x22: ('UnitAddGold', 17),
    0x23: ('AddUnitPerceptionBubble', 45),
    0x24: ('S2C_MoveCameraToPoint', 34),
    0x25: ('S2C_LineMissileHitList', entries(5, 'H', 7, 4)),
    0x28: ('S2C_StopAnimation', c_string_tail(6)),
    0x29: ('AvatarInfo_Server', 535),
    0x2A: ('DampenerSwitchStates', 7),
    0x2B: ('World_SendCamera_Server_Acknologment', 6),
    0x2E: ('HeroReincarnateAlive', 17),
    0x2F: ('NPC_BuffReplace', 18),
    0x31: ('SetFadeOut_Pop', 7),
    0x32: ('RemovePerceptionBubble', 9),
    0x33: ('NPC_InstantStop_Attack', 10),
    0x34: ('OnLeaveLocalVisiblityClient', 5),
    0x36: ('CHAR_SpawnPet', 307),
    0x37: ('FX_Kill', 9),
    0x3A: ('MissileReplication', missile_replication),
    0x3D: ('SwapItemAns', 7),
    0x3E: ('NPC_LevelUp', 7),
    0x3F: ('S2C_MapPing', 22),
    0x41: ('S2C_PlayEmote', 6),
    0x43: ('S2C_PlayVOCommand', 20),
    0x45: ('S2C_HeroStats', hero_stats),
    0x4B: ('S2C_CreateHero', 200),
    0x4F: ('S2C_FaceDirection', 22),
    0x50: ('OnLeaveVisiblityClient', 5),
    0x53: ('SynchVersionS2C', 4360),
    0x59: ('S2C_DestroyClientMissile', 5),
    0x5A: ('S2C_SetSpellLevel', 9),
    0x5B: ('S2C_StartGame', 6),
    0x5D: ('NPC_Hero_Die', 23),
    0x5E: ('S2C_FadeOutMainSFX', 9),
    0x60: ('WaypointGroup', waypoint_group(False)),
    0x61: ('S2C_StartSpawn', 7),
    0x62: ('S2C_CreateNeutral', 335),
    0x63: ('WaypointGroupWithSpeed', waypoint_group(True)),
    0x64: ('UnitApplyDamage', 18),
    0x65: ('ModifyShield', 10),
    0x66: ('S2C_PopCharacterData', 9),
    0x67: ('NPC_BuffAddGroup', entries(22, 'B', 23, 11)),
    0x69: ('AI_TargetS2C', 9),
    0x6A: ('S2C_SetAnimStates', anim_states),
    0x6D: ('S2C_ForceCreateMissile', 9),
    0x6E: ('BuyItemAns', 13),
    0x6F: ('S2C_SetSpellData', 14),
    0x70: ('S2C_PauseAnimation', 6),
    0x72: ('S2C_CameraBehavior', 17),
    0x73: ('S2C_AnimatedBuildingSetCurrentSkin', 10),
    0x75: ('SyncSimTimeFinalS2C', 17),
    0x77: ('AddPosPerceptionBubble', 41),
    0x7B: ('NPC_BuffRemove2', 14),
    0x7C: ('SpawnMinionS2C', 174),
    0x7F: ('S2C_ToolTipVars', entries(5, 'H', 7, 25)),
    0x84: ('S2C_SetInputLockFlag', 10),
    0x85: ('CHAR_SetCooldown', 10),
    0x86: ('CHAR_CancelTargetingReticle', 6),
    0x87: ('FX_Create_Group', fx_group),
    0x88: ('S2C_QueryStatusAns', 6),
    0x89: ('Building_Die', 13),
    0x92: ('World_SendGameNumber', 173),
    0x93: ('SetPARState', 13),
    0x94: ('NPC_BuffRemoveGroup', entries(9, 'B', 10, 9)),
    0x95: ('S2C_Ping_Load_Info', 29),
    0x96: ('S2C_ChangeCharacterVoice', character_voice),
    0x97: ('S2C_ChangeCharacterData', c_string_tail(14)),
    0x98: ('S2C_Exit', 10),
    0x9D: ('S2C_CreateTurret', 79),
    0x9E: ('NPC_Die', 23),
    0x9F: ('UseItemAns', 8),
    0xA5: ('S2C_TeamSurrenderStatus', 12),
    0xA9: ('S2C_SetGreyscaleEnabledWhenDead', 6),
    0xAE: ('OnEnterLocalVisiblityClient', enter_local_visibility),
    0xB0: ('S2C_PlayAnimation', c_string_tail(17)),
    0xB2: ('SetFadeOut_Push', 15),
    0xB5: ('NPC_CastSpellAns', cast_spell_ans),
    0xB7: ('NPC_BuffAdd2', 29),
    0xBA: ('OnEnterVisiblityClient', enter_visibility),
    0xBC: ('S2C_DisableHUDForEndOfGame', 5),
    0xBF: ('NPC_BuffUpdateCountGroup', entries(13, 'B', 14, 10)),
    0xC0: ('AI_TargetHeroS2C', 9),
    0xC1: ('SynchSimTimeS2C', 9),
    0xC2: ('SyncMissionStartTimeS2C', 9),
    0xC3: ('S2C_Neutral_Camp_Empty', 14),
    0x21: ('DeathRecap', death_recap),
    0x44: ('OnEventWorld', event_params(10, WORLD_EVENT_PARAMS, -1)),
    0xA3: ('OnEvent', event_params(6, EVENT_PARAMS, 5)),
    0xC4: ('OnReplication', replication),
    0xC6: ('S2C_EndGame', 6),
    0xC8: ('S2C_PopAllCharacterData', 5),
    0xC9: ('S2C_TeamSurrenderVote', 21),
    0xCB: ('S2C_FadeMinions', 14),
    0xCE: ('S2C_ShowHealthBar', health_bar),
    0xD0: ('SpawnLevelPropS2C', 183),
    0xD8: ('S2C_UnitSetMinimapIcon', 139),
    0xD9: ('S2C_IncrementPlayerScore', 20),
    0xDB: ('S2C_ColorRemapFX', {14, 22}),
    0xE0: ('S2C_OnEnterTeamVisiblity', 6),
    0xE1: ('S2C_OnLeaveTeamVisiblity', 6),
    0xE2: ('S2C_FX_OnEnterTeamVisiblity', 10),
    0xE3: ('S2C_FX_OnLeaveTeamVisiblity', 10),
    0xE4: ('ReplayOnly_GoldEarned', 13),
    0xE9: ('S2C_ActivateMinionCamp', 84),
    0xEE: ('S2C_ChangeMissileTarget', 21),
    0xF0: ('S2C_SetShopEnabled', 6),
    0xF5: ('S2C_SetHoverIndicatorTarget', 9),
    0xF6: ('S2C_SetHoverIndicatorEnabled', 6),
    0xFD: ('S2C_SetItemCharges', 7),
    # Vus en 3.11 seulement (0x52 : dans l'executable seulement) 
    0x19: ('DisplayFloatingText', 142),
    0x52: ('SetItem', 12),
    0x54: ('S2C_HandleTipUpdate', 394),
    0x6B: ('S2C_ChainMissileSync', entries(5, 'I', 13, 4)),
    0x79: ('S2C_PlayVOAudioEvent', 139),
    0x8C: ('S2C_HandleQuestUpdate', 396),
    0xD1: ('UpdateLevelPropS2C', 89),
    0xD2: ('AttachFlexParticleS2C', 12),
    0xD3: ('S2C_HandleCapturePointUpdate', 16),
    0xD4: ('S2C_HandleGameScore', 13),
    0xD7: ('S2C_UnitChangeTeam', 13),
    0xDA: ('S2C_IncrementPlayerStat', 10),
    0xDC: ('S2C_InteractiveMusicCommand', 14),
    0xF8: ('S2C_ChangeEmitterGroup', 266),
    0x104: ('S2C_UnitSetSpellPARCost', 16),
    0x107: ('S2C_AmmoUpdate', 28),
    0x109: ('NPC_BuffUpdateNumCounter', 12),
    0x10B: ('S2C_SetUndoEnabled', 8),
    0x10C: ('S2C_SetInventory', 95),
    0x10D: ('S2C_ChangeMissileSpeed', 15),
    0x10E: ('S2C_SetCanSurrender', 8),
    0x10F: ('S2C_UnitSetLookAt', 24),
    0x115: ('ReplayOnly_MultiKillCountUpdate', 12),
    0x116: ('S2C_NeutralMinionTimerUpdate', 15),
    0x117: ('S2C_UpdateDeathTimer', 11),
}


def opcode(b):
    return struct.unpack_from('<H', b, 5)[0] if b[0] == 0xFE else b[0]


def check(b):
    """Raises Bad when the packet does not follow its format, KeyError when its opcode has none here."""
    rule = READERS[opcode(b)][1]
    if callable(rule):
        try:
            rule(b)
        except (struct.error, IndexError) as error:
            raise Bad(str(error)) from error
    elif len(b) not in (rule if isinstance(rule, set) else {rule}):
        raise Bad(f'{len(b)} bytes, expected {rule}')
