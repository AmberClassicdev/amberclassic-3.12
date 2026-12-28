"""Tables de replication du client 3.12.0.258 et lecture du paquet OnReplication (0xC4).

Tables relevees dans l'executable, dans l'ordre des appels a CReplInfo32::AddVar (0x9433c0). Un nom
deja present dans la table garde son premier index. Prefixe « i: » = entier, sinon flottant : c'est le
dernier argument de AddVar.
"""
import struct

COMBAT = ('mBaseAttackDamage mArmor mSpellBlock mAttackSpeedMod mFlatPhysicalDamageMod '
          'mPercentPhysicalDamageMod mFlatMagicDamageMod mHPRegenRate')
STATE = 'i:ActionState i:MagicImmune i:IsInvulnerable i:IsPhysicalImmune'
TARGET = 'i:mIsTargetable i:mIsTargetableToTeamFlags'
MOVE = 'mFlatBubbleRadiusMod mPercentBubbleRadiusMod mMoveSpeed mCrit'

# classe -> {ensemble: noms} ; l'ensemble n est annonce par le bit n du masque de l'unite
_T = {
    'heros': {                                                                          # 0x8f1ba0
        0: 'mGold mGoldTotal i:mCanCastBits1 i:mCanCastBits2 i:mEvolvePoints i:mEvolveFlag '
           + ' '.join(f'ManaCost_{i}' for i in range(4)) + ' '
           + ' '.join(f'ManaCost_Ex{i}' for i in range(16)),
        1: STATE + ' mBaseAttackDamage mBaseAbilityDamage mDodge mCrit mArmor mSpellBlock mHPRegenRate '
           'mPARRegenRate mAttackRange mFlatPhysicalDamageMod mPercentPhysicalDamageMod mFlatMagicDamageMod '
           'mFlatMagicReduction mPercentMagicReduction mAttackSpeedMod mFlatCastRangeMod mPercentCooldownMod '
           'mPassiveCooldownEndTime mPassiveCooldownTotalTime mFlatArmorPenetration mPercentArmorPenetration '
           'mFlatMagicPenetration mPercentMagicPenetration mPercentLifeStealMod mPercentSpellVampMod '
           'mPercentCCReduction',
        3: 'mHP mMP mMaxHP mMaxMP mExp mLifetime mMaxLifetime mLifetimeTicks ' + MOVE
           + ' mPathfindingRadiusMod i:mLevelRef i:mNumNeutralMinionsKilled ' + TARGET,
    },
    'sbire': {                                                                          # 0x8f5410
        1: 'mHP mMaxHP mLifetime mMaxLifetime mLifetimeTicks mMaxMP mMP ' + STATE + ' ' + COMBAT
           + ' mPARRegenRate mFlatMagicReduction mPercentMagicReduction',
        3: MOVE + ' ' + TARGET,
    },
    'tourelle': {                                                                       # 0x8f7d90
        1: 'mMaxMP mMP ' + STATE + ' ' + COMBAT,
        3: 'mHP mMaxHP ' + MOVE,
        5: TARGET,
    },
    'batiment': {1: 'mHP i:IsInvulnerable', 5: TARGET},             # 0x8ae010, 0x8b0360, 0x8b5200
    'decor': {1: 'mHP mMaxHP i:IsInvulnerable', 3: MOVE + ' ' + TARGET},                # 0x8e7bb0
}
TABLES = {c: {s: tuple((n[2:], 'i') if n[:2] == 'i:' else (n, 'f') for n in t.split())
              for s, t in d.items()} for c, d in _T.items()}
# Un sbire dont le bit 3 de [objet+0x4608] est mis range mMaxMP et mMP dans l'ensemble 3 (0x8f5657).
_pet = {s: tuple(t) for s, t in TABLES['sbire'].items()}
_mp = (('mMaxMP', 'f'), ('mMP', 'f'))
# Ce bit vient de la cle Minion*AlwaysUpdatePAR, posee par les seuls autels de la carte 10. Une seule table sert a tous les
# sbires d'un client : quand un autel est cree le premier, les autres sbires suivent sa table (vu dans le vrai client) et
# y ajoutent leurs noms absents, donc mMaxMP et mMP a la fin de l'ensemble 1.
TABLES['sbire_pm'] = {1: tuple(x for x in _pet[1] if x not in _mp) + _mp, 3: _mp + _pet[3]}

SETS = (0, 1, 2, 3, 5, 4)           # ordre de lecture


def sets(b):
    """OnReplication -> [(netid, {ensemble: (bits, octets)})] ; ValueError si le paquet ne tombe pas juste."""
    o, out = 10, []
    for _ in range(b[9]):
        mask, unit = struct.unpack_from('<BI', b, o)
        o += 5
        d = {}
        for s in SETS:
            if mask >> s & 1:
                bits, n = struct.unpack_from('<IB', b, o)
                d[s] = bits, b[o + 5:o + 5 + n]
                o += 5 + n
                if o > len(b):
                    raise ValueError('ensemble plus long que le paquet')
        out.append((unit, d))
    if o != len(b):
        raise ValueError(f'{len(b) - o} octets en trop')
    return out


def values(table, bits, raw):
    """Valeurs d'un ensemble : flottant = FF pour 0, FE puis 4 octets, sinon 4 octets ; entier = 7 bits par octet."""
    o, out = 0, {}
    for i in range(32):
        if not bits >> i & 1:
            continue
        if i >= len(table):
            raise ValueError(f'bit {i} hors table')
        name, kind = table[i]
        if o >= len(raw):
            raise ValueError('valeurs trop courtes')
        if kind == 'f':
            if raw[o] == 0xFF:
                out[name], o = 0.0, o + 1
                continue
            o += raw[o] == 0xFE
            if o + 4 > len(raw):
                raise ValueError('flottant coupe')
            out[name], = struct.unpack_from('<f', raw, o)
            o += 4
        else:
            v = shift = 0
            while True:
                if o >= len(raw):
                    raise ValueError('entier coupe')
                c = raw[o]
                o += 1
                v |= (c & 127) << shift
                shift += 7
                if c < 128:
                    break
            out[name] = v
    if o != len(raw):
        raise ValueError(f'{len(raw) - o} octets de valeurs en trop')
    return out
