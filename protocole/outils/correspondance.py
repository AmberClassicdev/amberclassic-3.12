"""Numeros des paquets de jeu (canaux 1 a 4) entre les clients 1.0.0.150 et 3.12.0.258.

La regle vaut pour les deux sens de circulation : elle a ete relevee cote serveur -> client dans les noms RTTI et le
switch des paquets « monde », et cote client -> serveur dans chaque fonction d'envoi. Un numero traduit ne dit rien du
format : voir protocole/PROTOCOLE-312.md. Les canaux 0, 5 et 6 ont leurs propres numeros et ne passent pas par ici.
"""

NEW_312 = {0x42, 0x46, 0x8A}        # inseres au milieu ; 0xF1 et au-dela sont aussi nouveaux
LAST_150 = 0xED


def to_312(opcode):
    if not 0 <= opcode <= LAST_150:
        raise KeyError(f'{opcode:#x} hors de la table du 150')
    return opcode + (opcode > 0x41) + (opcode > 0x44) + (opcode > 0x87)


def to_150(opcode):
    if opcode in NEW_312 or not 0 <= opcode <= 0xF0:
        raise KeyError(f'{opcode:#x} n\'existe pas en 150')
    return opcode - (opcode > 0x42) - (opcode > 0x46) - (opcode > 0x8A)


if __name__ == '__main__':
    assert all(to_150(to_312(o)) == o for o in range(LAST_150 + 1))
    assert {to_312(o) for o in range(LAST_150 + 1)} | NEW_312 == set(range(0xF1))
    print('correspondance : aller-retour exact sur', LAST_150 + 1, 'numeros')
