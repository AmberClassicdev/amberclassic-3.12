# Protocole de jeu 1.0.0.150 → 3.12.0.258

Comparaison des deux `League of Legends.exe` (150 : md5 36cc42353916738937185998666ca3ac ; 3.12 : md5
dfd1caed6c9ff757f759d2e8a50f756c), contrôlée sur 20 replays Riot 3.12. Depuis, un vrai client 3.12.0.258 a chargé et
joué des parties sur le serveur : voir « Essais avec le vrai client ».

Les mêmes tables existent sous forme lisible par un programme dans `table/`. La conversion des numéros, dans les deux
sens, est dans `outils/correspondance.py`.

## Sources et niveaux de preuve

- **A** (135 paquets) : vu dans les replays 3.12, chaque paquet lu jusqu'à son dernier octet.
- **B** (17 paquets) : absent des replays 3.12. Vu dans des replays 3.11 avec le même numéro, et lectures du gestionnaire 3.12
  compatibles. SetItem fait exception : jamais vu, taille du 150 et du 4.17, mêmes lectures dans les deux exécutables.
- **C** (61 paquets) : exécutable seulement. « ? » : taille non établie ; « ≥ n » : dernier octet lu par le gestionnaire.
  Une taille suivie de « ? » vient du 4.17 seul.

« identique ? » : les deux gestionnaires lisent les mêmes champs, sans trafic des deux côtés pour comparer les tailles.
« à comparer » : les lectures diffèrent ou l'un des deux côtés manque ; le format 3.12 donné reste valable à son niveau de preuve.

Les noms viennent des symboles RTTI de l'exécutable 3.12 quand ils y sont (97 paquets), sinon du 4.17 (dépôt RiotZed, MIT), rapprochés
par numéro et par format. Les noms de champs viennent du 4.17 ; leur position est retenue seulement si la taille 3.12 est la même.

Replays : 12 en 3.12.0.258 et 8 en 3.12.0.251, soit 18 parties distinctes (deux parties ont été enregistrées deux fois). Toutes en
CLASSIC sur la carte 1, 79 champions sur 116. Les formats ont été établis sur 7 replays, puis essayés sur les 13 autres. Aucun
paquet déjà lu n'a changé de format, à deux compléments près : l'événement 142 (72 octets) et ChangeCharacterVoice, où un octet
sans usage suit quand @5 vaut 1. Six paquets jamais vus jusque-là sont passés au niveau A avec la taille annoncée.
28 replays 3.11 (dont un très court) et un 3.13 ont servi de comparaison. Le 3.13 change déjà MissileReplication, CastSpellAns, SpawnLevelProp,
SynchVersion et les numéros d'événement : il ne peut pas servir de source directe pour ces paquets. Le 3.11 a les mêmes numéros
de paquet que le 3.12 mais des formats plus courts pour SpawnMinion (170) et SpawnPet (303),
et des numéros d'événement décalés (voir Événements).

## Numéros

| 150 | 3.12 |
|---|---|
| 00 à 41 | inchangé |
| 42 à 44 | + 1 |
| 45 à 87 | + 2 |
| 88 à ED | + 3 |

Insérés : 42 (S2C_PlaySound), 46 (C2S_UpdateGameOptions), 8A (PreloadCharacterData en 4.17, aucun gestionnaire trouvé en 3.12), F1
et au-delà. La règle a été vérifiée dans les deux sens de circulation.

**Paquets étendus** : octet FE, net id u32 @1, numéro u16 @5 (0x100 à 0x117), données @7. Le 150 n'en a pas.

**Lots FF** : même format qu'en 150.

**Emplacements de sort** : 0 à 50 inchangés. Le dernier, celui de l'usage (point de capture), passe de 51 (33) à 59 (3B) d'après
l'exécutable.

## Connexion et canaux hors énumération

- **En-tête ENet** : 2 octets en 3.12 (session u8, pair u8 dont le bit 7 annonce l'heure d'envoi u16), 6 en 150 (4 octets puis pair u16).
  La commande VERIFY_CONNECT passe de 40 à 36 octets. Le serveur doit être adapté sur ce point. Relevé dans les replays
  enregistrés côté joueur, donc du serveur vers le client ; l'en-tête envoyé par le client n'a pas été vu.
- **Chiffrement** : Blowfish par blocs, comme en 150.
- **Canal 0, échange de clé** : 32 octets, comme en 150. L'entier @10 (hexadécimal), inutilisé en 150, porte la version :
  31200258 pour le 3.12.0.258, 31200251 pour le .251. Un des replays a 0 dans 8 des 10 paquets.
- **Canal 5, chat** : nouveau format. `[68][client u32 @1][net id u32 @5][traduit u8 @9][portée u32 @A][taille des paramètres
  u32 @E][taille du texte u32 @12][paramètres 32 octets @16][texte][0]`, soit 55 octets plus le texte. Le client envoie le même format.
  Le 150 envoyait `[client u32][portée u32][taille u32][texte][0]`, sans numéro.
- **Canal 6, chargement** : numéros et tailles du 150. 64 RequestJoinTeam (9 octets, du client), 65 et 66 : `[id du joueur u64
  @1][valeur u32 @9][taille u32 @D][texte @11]`, 67 TeamRosterUpdate (401 octets).

## Réplication (C4)

Tables complètes dans `outils/replication312.py`. Ce qui change depuis le 150 : une longueur u8 après les bits de chaque ensemble ;
les flottants sont codés (FF pour 0, FE devant une valeur brute quand il le faut, sinon 4 octets) et les entiers sont écrits par
groupes de 7 bits ; mGoldTotal, ManaCost_Ex8 à 15 et mPercentCCReduction sont ajoutés aux héros ; chez les tourelles, mHP et mMaxHP
passent dans l'ensemble 3 et mMaxMP, mMP ouvrent l'ensemble 1. Toutes les unités des 20 replays se lisent avec une de ces tables.

## Ce qui reste à établir

- Tous les paquets de niveau C, et les paquets client vers serveur que les essais n'ont pas produits.
- PlayAnimation : le flottant @D vaut toujours 0 dans le trafic, son nom n'est pas établi. Drapeaux du 150 retrouvés en 3.12 :
  0x20 devient 1, 0x200 devient 2, 0x80 devient 4. Les autres ne sont pas établis.
- FX_Create_Group : le dernier flottant ajouté par effet vaut 1 dans le trafic, son nom n'est pas établi.
- Type de dégâts et source de NPC_Die : le serveur n'envoie pas encore ces deux valeurs (0).
- Énumérations non relevées : catégories de ping, commandes d'interface, types de bulle de vision.
- Champions, cartes et modes absents des replays 3.12 : des paquets de Dominion et d'ARAM ont été vus en 3.11 seulement ; Twisted Treeline n'a pas été identifié.
- Sens des bits dans les octets de drapeaux, sauf mention.

## Essais avec le vrai client

Client 3.12.0.258 sous Wine, Faille de l'invocateur, seul puis à dix avec des bots. Confirmés par ces essais :

- l'en-tête ENet à 2 octets et VERIFY_CONNECT à 36 octets, dans les deux sens ;
- l'échange de clé, le chargement, SynchVersion et l'entrée en jeu ;
- du client vers le serveur : déplacement, lancement de sort, montée de sort, achat, chat, objets actifs. C2S_UpdateGameOptions (46)
  arrive au chargement : 6 octets, sans réponse ;
- du serveur vers le client : ce que ces parties affichent. Un paquet reçu sans effet visible n'est pas confirmé par l'essai.

L'événement OnMinionsSpawn (109) fait 14 octets, OnEvent (A3) au moins 11, et la mort du dragon ou du baron (139 à 142) 82, avec le hash du
nom du monstre @46 (sdbm, multiplicateur 0x1003F).

## Refaire le contrôle

```
python3 protocole/replay/lrf.py replay.lrf replay.jsonl.gz        # demande pycryptodome
python3 protocole/outils/verifier.py replay.jsonl.gz
```
213 paquets serveur vers client et 44 client vers serveur sont listés ci-dessous. Les replays et l'exécutable ne sont pas dans le dépôt.


## Serveur vers client

| 150 | 3.12 | Paquet | Taille 150 | Taille 3.12 | État | Preuve | Format 3.12 |
|---|---|---|---|---|---|---|---|
| 02 | 02 | S2C_DisplayLocalizedTutorialChatText |  | ? | identique ? | C |  |
| 03 | 03 | Barrack_SpawnUnit | 20 | 20 | identique | A |  |
| 04 | 04 | S2C_SwitchNexusesToOnIdleParticles | 5 | 5 | identique | A |  |
| 06 | 06 | S2C_SetCircularMovementRestriction |  | 22 | identique ? | B | x f32 @5, y f32 @9, z f32 @D, radius f32 @11, bitfield u8 @15 |
| 07 | 07 | UpdateGoldRedirectTarget | 9 | 9 | identique | A | goldRedirectTargetNetID @5 |
| 0A | 0A | ResumePacket |  | 10 | identique ? | C | val @5, bitfield u8 @9 |
| 0B | 0B | RemoveItemAns | 7 | 7 | identique | A | bitfield u8 @5, itemsInSlot u8 @6 |
| 0C | 0C | Basic_Attack | 15 | 15 | identique | A |  |
| 0D | 0D | S2C_ReplaceObjectiveText |  | ? | identique ? | C |  |
| 0E | 0E | S2C_CloseShop | 5 | 5 | identique | A |  |
| 0F | 0F | S2C_Reconnect |  | 9 | à comparer | A | val @5 |
| 10 | 10 | UnitAddEXP | 13 | 13 | identique | A | targetNetID @5, exp f32 @9 |
| 11 | 11 | S2C_EndSpawn | 5 | 5 | identique | A |  |
| 12 | 12 | SetFrequency |  | 9 | identique ? | C | newFrequency f32 @5 |
| 13 | 13 | S2C_BotAI |  | ? | identique ? | C |  |
| 15 | 15 | NPC_UpgradeSpellAns | 8 | 8 | identique | A | slot u8 @5, spellLevel u8 @6, spellTrainingPoints u8 @7 |
| 17 | 17 | ChangeSlotSpellData | 8 à 33 | 8 à 42 | changé | A | [emplacement u8 @5][type u8 @6] ; type 0 ciblage u8, 1 nom de sort (chaîne C), 2 portée f32, 3 croissance max de la portée f32, 4 portée affichée f32, 5 icône u8, 6 décalage de cible (u8 n + n net id). Le type 3 du 150 devient 5, le type 4 devient 6. Types 2 à 4 : noms 4.17, distingués dans l'exe, non vus en trafic |
| 18 | 18 | NPC_MessageToClient | 41 à 51 | 26 à 54 | identique | A |  |
| 19 | 19 | DisplayFloatingText |  | 142 | à comparer | B | targetNetID @5, floatingTextType u8 @9 (150 vers 3.12 : 0 à 6 inchangés, 7 à 20 + 1, 21 devient 22, 22 devient 25, 23 devient 26, au-delà 27), param1 i32 @A, message @E |
| 1A | 1A | Basic_Attack_Pos | 23 | 23 | identique | A |  |
| 1B | 1B | NPC_ForceDead | 9 | 9 | identique | A | DeathDuration f32 @5 |
| 1C | 1C | NPC_BuffUpdateCount | 19 | 19 | identique | A | buffSlot u8 @5, count u8 @6, duration f32 @7, runningTime f32 @B, casterNetID @F |
| 1E | 1E | NPC_BuffReplaceGroup | 32 à 59 | 32 à 113 | identique | A |  |
| 1F | 1F | NPC_SetAutocast | 7 | 7 | identique | A | slot @5, critSlot @6 |
| 21 | 21 | DeathRecap | 514 à 1442 | 166 à 2074 | changé | A | numéros d'événement changés ; tueur @5, u32 taille @E, u32 n @12, entrées @16 : f32 temps, u16, événement u8, source u32, paramètres. Voir formats312.py |
| 22 | 22 | UnitAddGold | 17 | 17 | identique | A | targetNetID @5, sourceNetID @9, gold f32 @D |
| 23 | 23 | AddUnitPerceptionBubble | 33 | 45 | changé | A | type u32 @5, client u32 @9, rayon f32 @D, unité @11, position vec3 @15, durée f32 @21, identifiant @25, drapeaux u32 @29 |
| 24 | 24 | S2C_MoveCameraToPoint | 34 | 34 | identique | A | bitfield u8 @5, x f32 @6, y f32 @A, z f32 @E, x f32 @12, y f32 @16, z f32 @1A, travelTime f32 @1E |
| 25 | 25 | S2C_LineMissileHitList | 11 à 27 | 11 à 27 | identique | A |  |
| 26 | 26 | S2C_MuteVolumeCategory |  | ≥ 8 ? | à comparer | C |  |
| 27 | 27 | ServerTick |  | 9 | identique ? | C | delta f32 @5 |
| 28 | 28 | S2C_StopAnimation | 7 à 13 | 7 à 24 | identique | A |  |
| 29 | 29 | AvatarInfo_Server | 535 | 535 | identique | A |  |
| 2A | 2A | DampenerSwitchStates | 7 | 7 | identique | A | bitfield @5 |
| 2B | 2B | World_SendCamera_Server_Acknologment | 6 | 6 | identique | A | syncID u8 @5 |
| 2C | 2C | S2C_ModifyDebugCircleRadius |  | ? | identique ? | C |  |
| 2E | 2E | HeroReincarnateAlive | 21 | 17 | changé | A | position x, z f32 @5, @9 ; valeur f32 @D (150 : position en 3 flottants) |
| 2F | 2F | NPC_BuffReplace | 18 | 18 | identique | A | buffSlot u8 @5, runningTime f32 @6, duration f32 @A, casterNetID @E |
| 30 | 30 | Pause |  | ? | identique ? | C |  |
| 31 | 31 | SetFadeOut_Pop | 7 | 7 | identique | A | id @5 |
| 32 | 32 | RemovePerceptionBubble | 9 | 9 | identique | A |  |
| 33 | 33 | NPC_InstantStop_Attack | 6 | 10 | changé | A | net id du missile @5 (nouveau), drapeaux u8 @9 (150 : @5) |
| 34 | 34 | OnLeaveLocalVisiblityClient | 5 | 5 | identique | A |  |
| 35 | 35 | S2C_ShowObjectiveText |  | ? | identique ? | C |  |
| 36 | 36 | CHAR_SpawnPet | 303 | 307 | changé | A | comme 4.17 : équipe u32 @1E (nouveau), clone @10E, drapeaux @112, script d'IA char[32] @113 (150 : 303 octets) |
| 37 | 37 | FX_Kill | 9 | 9 | identique | A | netID @5 |
| 3A | 3A | MissileReplication | 188 à 205 | 208 à 225 | changé | A | comme 150 jusqu'à @65, puis écart de vitesse f32 @65, sa durée f32 @69, drapeaux u8 @6D, SpellCastInfo @6E |
| 3B | 3B | MovementDriverReplication |  | ? | identique ? | C |  |
| 3C | 3C | S2C_HighlightHUDElement |  | 9 ? | identique ? | C |  |
| 3D | 3D | SwapItemAns | 7 | 7 | identique | A | source u8 @5, dest u8 @6 |
| 3E | 3E | NPC_LevelUp | 7 | 7 | identique | A | mLevel u8 @5, mAPoints u8 @6 |
| 3F | 3F | S2C_MapPing | 22 | 22 | identique | A | mData @5, target @D, src @11, bitfield u8 @15 |
| 40 | 40 | S2C_WriteNavFlags |  | ? | identique ? | C |  |
| 41 | 41 | S2C_PlayEmote | 6 | 6 | identique | A | mEmotId u8 @5 |
|  | 42 | S2C_PlaySound |  | 1033 | nouveau | C |  |
| 42 | 43 | S2C_PlayVOCommand | 20 | 20 | identique | A | mCommandID u32 @8, mTargetID @C, mHighlightPlayerIcon @10, mFromPing @10 |
| 43 | 44 | S2C_OnEventWorld | 14 à 22 | 14 à 82 | changé | A | numéros d'événement changés ; événement u8 @5, source u32 @6, paramètres @A : voir la liste des événements |
| 44 | 45 | S2C_HeroStats | 265 | 297 | changé | A | longueur u32 @5 (elle comprise), puis une valeur par statistique dans l'ordre alphabétique de HeroStatList.txt, type donné par <mode>_Stats.inibin (INT, LONGLONG 4 octets, FLOAT 4, BOOL 1, STRING u16 + texte). CLASSIC 73 valeurs, 297 octets avec chaînes vides ; ARAM 289 et ODIN 293 (vus en 3.11, calculés avec les fichiers du 3.12) |
| 47 | 49 | HeroReincarnate |  | 17 | changé | C | position x, z f32 @5, @9 ; valeur f32 @D (150 : position en 3 flottants) |
| 49 | 4B | S2C_CreateHero | 200 | 200 | identique | A | netObjID @5, val @9, netNodeID u8 @D, skillLevel u8 @E, teamIsOrder u8 @F, isBot u8 @10, botRank u8 @11, spawnPosIndex u8 @12, skinID i32 @13, Name @17, Skin @97, deathDurationRemaining f32 @BF, timeSinceDeath f32 @C3, bitfield u8 @C7 |
| 4C | 4E | S2C_ToggleUIHighlight |  | 10 | identique ? | C | elementID u8 @5, elementType u8 @6, elementNumber u8 @7, elementSubCategory u8 @8, bitfield u8 @9 |
| 4D | 4F | S2C_FaceDirection | 22 | 22 | identique | A | x f32 @5, y f32 @9, z f32 @D, flags u8 @11, lerpTime f32 @12 |
| 4E | 50 | OnLeaveVisiblityClient | 5 | 5 | identique | A |  |
| 50 | 52 | SetItem | 12 | 12 | identique ? | B |  |
| 51 | 53 | SynchVersionS2C | 4492 | 4360 | changé | A | drapeaux u8 @5, carte i32 @6, 12 joueurs de 181 octets @A (150 : 165), version char[256] @886, mode char[128] @986, noms et sigles d'équipe @A06 [97] @A67 [25] @A80 [97] @AE1 [25], adresse et chemin des statistiques @AFA [256] @BFA [256], port u16 @CFA, 2 autres blocs adresse, chemin, port @CFC et @EFE, 4 octets @1100 (conseils, d'après 4.17), u32 @1104 (options de jeu, d'après 4.17 ; 404 dans les 8 replays). Joueur : id u64 @0, niveau u16 @8, sorts u32 @A et @E, drapeaux u8 @12, équipe i32 @13, nom du bot [64] @17, skin du bot [64] @57, rang char[16] @97 (nouveau), skin i32 @A7, difficulté i32 @AB, icône i32 @AF (-1 si vide), insignes u8 @B3 @B4 |
| 52 | 54 | S2C_HandleTipUpdate |  | 394 | identique ? | B |  |
| 55 | 57 | S2C_RemoveDebugObject |  | ? | identique ? | C |  |
| 56 | 58 | S2C_CreateUnitHighlight |  | 9 | identique ? | C | unitNetworkID @5 |
| 57 | 59 | S2C_DestroyClientMissile | 5 | 5 | identique | A |  |
| 58 | 5A | S2C_SetSpellLevel | 9 | 9 | identique ? | A |  |
| 59 | 5B | S2C_StartGame | 6 | 6 | identique | A | bitfield u8 @5 |
| 5B | 5D | NPC_Hero_Die | 17 | 23 | changé | A | tueur @5, type de dégâts u8 @9, source @D (@A à @C non lus), durée de mort f32 @11, drapeaux u8 @15, type de mort u8 @16 |
| 5C | 5E | S2C_FadeOutMainSFX | 9 | 9 | identique | A | fadeTime f32 @5 |
| 5E | 60 | WaypointGroup | 20 à 614 | 20 à 1021 | identique | A | comme 150 |
| 5F | 61 | S2C_StartSpawn | 7 | 7 | identique | A | numbBotsOrder u8 @5, numbBotsChaos u8 @6 |
| 60 | 62 | S2C_CreateNeutral | 331 | 335 | changé | A | comme 150, plus niveau initial i32 @14A ; animation de découverte absente : 4A |
| 61 | 63 | WaypointGroupWithSpeed | 53 à 327 | 53 à 506 | identique | A | comme 150 |
| 62 | 64 | UnitApplyDamage | 18 | 18 | identique | A | bitfield u8 @5, targetNetID @6, sourceNetID @A, damage f32 @E |
| 63 | 65 | ModifyShield | 10 | 10 | identique | A | bitfield u8 @5, amount f32 @6 |
| 64 | 66 | S2C_PopCharacterData | 9 | 9 | identique | A | id u32 @5 |
| 65 | 67 | NPC_BuffAddGroup | 45 à 144 | 45 à 243 | identique | A |  |
| 66 | 68 | S2C_AI_TargetSelection |  | ? | identique ? | C |  |
| 67 | 69 | AI_TargetS2C | 9 | 9 | identique | A | mTargetID @5 |
| 68 | 6A | S2C_SetAnimStates | 6 à 258 | 6 à 748 | identique | A | |
| 69 | 6B | S2C_ChainMissileSync | 29 à 37 | 37 | identique ? | B | missileNetID @1, nombre u32 @5, propriétaire @9, cibles @D : 13 + 4 par cible (6 cibles en 3.11, 1 en 3.13) |
| 6B | 6D | S2C_ForceCreateMissile |  | 9 | à comparer | A | missileNetID @5 |
| 6C | 6E | BuyItemAns | 12 | 13 | changé | A | objet u32 @5, emplacement u8 @9, nombre u8 @A, charges u8 @B (nouveau), drapeaux u8 @C |
| 6D | 6F | S2C_SetSpellData |  | 14 | identique ? | A | mNetObjID @5, mHashedSpellName @9, mSpellSlot u8 @D |
| 6E | 70 | S2C_PauseAnimation |  | 6 | identique ? | A | bitfield u8 @5 |
| 70 | 72 | S2C_CameraBehavior | 17 | 17 | identique | A | x f32 @5, y f32 @9, z f32 @D |
| 71 | 73 | S2C_AnimatedBuildingSetCurrentSkin | 10 | 10 | identique | A | team u8 @5, skinID u32 @6 |
| 73 | 75 | SyncSimTimeFinalS2C | 17 | 17 | identique | A | time_LastClient f32 @5, time_RTTlastoverhead f32 @9, time_convergence f32 @D |
| 75 | 77 | AddPosPerceptionBubble | 41 | 41 | identique | A |  |
| 76 | 78 | S2C_LockCamera |  | 6 | identique ? | C | bitfield u8 @5 |
| 77 | 79 | S2C_PlayVOAudioEvent |  | 139 | identique ? | B | folderName @5, eventID @45, callbackType u8 @85, audioEventType u8 @86, audioEventNetworkID @87 |
| 79 | 7B | NPC_BuffRemove2 | 14 | 14 | identique | A | buffSlot u8 @5, buffNameHash u32 @6, runTimeRemove f32 @A |
| 7A | 7C | SpawnMinionS2C | 168 | 174 | changé | A | net id @5, propriétaire @9 (nouveau), node @D, position vec3 @E, skin i32 @1A, clone @1E, drapeaux u16 @22, ciblable u32 @24, taille de vision f32 @28, nom char[64] @2C, skin char[64] @6C, niveau u16 @AC |
| 7C | 7E | S2C_ToggleFoW |  | ? | identique ? | C |  |
| 7D | 7F | S2C_ToolTipVars | 24 à 313 | 32 à 2257 | changé | A | u16 n @5, puis n x 25 octets : propriétaire u32, emplacement u8, 5 f32 (150 : 3 f32, 17 octets) |
| 81 | 83 | WaypointListHeroWithSpeed |  | ≥ 9 ? | identique ? | C |  |
| 82 | 84 | S2C_SetInputLockFlag | 10 | 10 | identique | A | inputLockFlags u32 @5, bitfield u8 @9 |
| 83 | 85 | CHAR_SetCooldown | 10 | 10 | identique | A |  |
| 84 | 86 | CHAR_CancelTargetingReticle |  | 6 | identique ? | A | bitfield u8 @5 |
| 85 | 87 | FX_Create_Group | 81 à 2025 | 85 à 9964 | changé | A | u8 n groupes @5 ; en-tête de groupe inchangé ; effet de 60 octets : les 56 du 150 puis un f32 (1.0 en trafic, sens non établi) |
| 86 | 88 | S2C_QueryStatusAns | 6 | 6 | identique | A | res u8 @5 |
| 87 | 89 | Building_Die | 9 | 13 | changé | A | attaquant @5, dernier héros @9 (nouveau) |
| 89 | 8C | S2C_HandleQuestUpdate |  | 396 | identique ? | B |  |
| 8D | 90 | S2C_ModifyDebugObjectColor |  | ? | identique ? | C |  |
| 8F | 92 | World_SendGameNumber | 173 | 173 | identique | A |  |
| 90 | 93 | SetPARState |  | 13 | changé | A | remplace ChangePARColorOverride du 150 : unité dans l'en-tête, u32 @5 constant sur une partie, état u32 @9 (Renekton, Shyvana, Rengar, Aatrox 0 ou 1, Rumble 0 à 2) |
| 91 | 94 | NPC_BuffRemoveGroup | 28 à 109 | 28 à 190 | identique | A |  |
| 92 | 95 | S2C_Ping_Load_Info | 29 | 29 | identique | A | val @5, mPlayerID @9, mPercentage f32 @11, mETA f32 @15, bitfield @19 |
| 93 | 96 | S2C_ChangeCharacterVoice |  | 7 à 14 | identique ? | A |  |
| 94 | 97 | S2C_ChangeCharacterData | 21 à 25 | 19 à 28 | changé | A | pile u32 @5, drapeaux u8 @9, skin i32 @A (nouveau), nom (chaîne C) @E |
| 95 | 98 | S2C_Exit |  | 10 | à comparer | A | netID @5, bitfield u8 @9 |
| 98 | 9B | S2C_ToggleInputLockFlag |  | 9 | identique ? | C | inputLockingFlags u32 @5 |
| 9A | 9D | S2C_CreateTurret | 79 | 79 | identique | A | netObjID @5, netNodeID u8 @9, Name @A, bitfield u8 @4A, isTargetableToTeam @4B |
| 9B | 9E | NPC_Die | 17 | 23 | changé | A | tueur @5, type de dégâts u8 @9, source @D (@A à @C non lus), durée de mort f32 @11, drapeaux u8 @15, type de mort u8 @16 |
| 9C | 9F | UseItemAns | 8 | 8 | identique | A | slot u8 @5, itemsInSlot u8 @6, spellCharges u8 @7 |
| 9D | A0 | S2C_ShowAuxiliaryText |  | ? | identique ? | C |  |
| 9E | A1 | PausePacket |  | 14 | identique ? | C | val @5, pauseTimeRemaining i32 @9, bitfield u8 @D |
| 9F | A2 | S2C_HideObjectiveText |  | ? | identique ? | C |  |
| A0 | A3 | OnEvent | 11 à 66 | 11 à 66 | changé | A | numéros d'événement changés ; événement u8 @5, paramètres @6 : voir la liste des événements |
| A2 | A5 | S2C_TeamSurrenderStatus | 12 | 12 | identique | A | reason u8 @5, forVote u8 @6, againstVote u8 @7, team i32 @8 |
| A4 | A7 | S2C_HideAuxiliaryText |  | ? | identique ? | C |  |
| A6 | A9 | S2C_SetGreyscaleEnabledWhenDead | 6 | 6 | identique | A | bitfield u8 @5 |
| A7 | AA | S2C_AI_State |  | ? | identique ? | C |  |
| A8 | AB | S2C_SetFoWStatus |  | 6 | identique ? | C | bitfield u8 @5 |
| AB | AE | OnEnterLocalVisiblityClient | 7 à 15 | 7 à 15 | identique | A |  |
| AD | B0 | S2C_PlayAnimation | 17 à 25 | 20 à 38 | changé | A | drapeaux u32 @5 (bits renumérotés, voir plus haut), f32 @9, f32 @D (nouveau, toujours 0 en trafic, sens non établi), nom (chaîne C) @11 ; bits des drapeaux renumérotés |
| AE | B1 | S2C_RefreshAuxiliaryText |  | ? | identique ? | C |  |
| AF | B2 | SetFadeOut_Push | 15 | 15 | identique | A | id @5, fadeTime f32 @7, fadeTargetValue f32 @B |
| B0 | B3 | S2C_OpenTutorialPopup |  | 133 ? | à comparer | C |  |
| B1 | B4 | S2C_RemoveUnitHighlight |  | 9 | identique ? | C | unitNetworkID @5 |
| B2 | B5 | NPC_CastSpellAns | 96 à 317 | 108 à 465 | changé | A | début inchangé jusqu'à @9, SpellCastInfo @A : u16 longueur, hash du sort, id de lancement, niveau u8, vitesse d'attaque f32, lanceur, hash du paquet, id du missile, cible vec3, fin de cible vec3, u8 n x 17 octets (net id, vec3, résultat), 5 f32, drapeaux u8, emplacement u8, mana f32, départ vec3, munitions i32, recharge f32 : 98 + 17n octets. Les 12 octets nouveaux sont le hash du paquet, les munitions et la recharge |
| B4 | B7 | NPC_BuffAdd2 | 29 | 29 | identique | A | buffSlot u8 @5, buffType u8 @6, count u8 @7, isHidden u8 @8, buffNameHash u32 @9, packageHash u32 @D, runningTime f32 @11, duration f32 @15, casterNetID @19 |
| B5 | B8 | S2C_OpenAFKWarningMessage |  | ? | identique ? | C |  |
| B6 | B9 | WaypointList |  | ≥ 9 ? | à comparer | C |  |
| B7 | BA | OnEnterVisiblityClient | 8 à 730 | 8 à 2100 | changé | A | u16 taille puis paquets imbriqués (u16 taille + paquet) ; bâtiment : 1 octet ; sinon u8 n x 7 octets d'objets, u8 bouclier (+ 3 f32), u32 n personnages (u32 longueur + nom, skin i32, drapeaux u8, id u32), regard (net id, type u8, vec3), mouvement (type u8, sync u32, chemin) |
| B8 | BB | S2C_AddDebugObject |  | 187 ? | à comparer | C |  |
| B9 | BC | S2C_DisableHUDForEndOfGame | 5 | 5 | identique | A |  |
| BC | BF | NPC_BuffUpdateCountGroup | 34 à 144 | 34 à 144 | identique | A |  |
| BD | C0 | AI_TargetHeroS2C | 9 | 9 | identique | A | mTargetID @5 |
| BE | C1 | SynchSimTimeS2C | 9 | 9 | identique | A | synchtime f32 @5 |
| BF | C2 | SyncMissionStartTimeS2C | 9 | 9 | identique | A | startTime f32 @5 |
| C0 | C3 | S2C_Neutral_Camp_Empty | 14 | 14 | identique | A |  |
| C1 | C4 | OnReplication | 23 à 10124 | 21 à 10068 | changé | A | sync u32 @5, u8 unités @9 ; par unité : masque u8, net id ; par ensemble : bits u32, longueur u8 (nouveau), valeurs codées selon le type du champ. Ordre des ensembles 0, 1, 2, 3, 5, 4. Voir replication312.py |
| C2 | C5 | S2C_EndOfGameEvent |  | 6 | identique ? | C | teamIsOrder u8 @5 |
| C3 | C6 | S2C_EndGame | 6 | 6 | identique | A | bitfield u8 @5 |
| C5 | C8 | S2C_PopAllCharacterData |  | 5 | identique ? | A |  |
| C6 | C9 | S2C_TeamSurrenderVote | 21 | 21 | identique | A | bitfield u8 @5, playerNetworkID @6, forVote u8 @A, againstVote u8 @B, numPlayers u8 @C, team i32 @D, timeOut f32 @11 |
| C7 | CA | S2C_HandleUIHighlight |  | 7 | identique ? | C | uiHighlightCommand u8 @5, uiElement u8 @6 |
| C8 | CB | S2C_FadeMinions | 14 | 14 | identique | A | team u8 @5, fadeAmount f32 @6, fadeTime f32 @A |
| CB | CE | S2C_ShowHealthBar | 7 | 7 | identique | A |  |
| CC | CF | SpawnBotS2C |  | 157 ? | à comparer | C |  |
| CD | D0 | SpawnLevelPropS2C | 179 | 183 | changé | A | net id @5, node @9, skin i32 @A (nouveau), position vec3 @E, direction vec3 @1A, décalage vec3 @26, drapeaux u16 @32, niveau u8 @34, rang u8 @35, type u8 @36, nom char[64] @37, objet char[64] @77 |
| CE | D1 | UpdateLevelPropS2C |  | 89 | identique ? | B | stringParam1 @5, floatParam1 f32 @45, floatParam2 f32 @49, netObjID @4D, flags1 u32 @51, command u8 @55, byteParam1 u8 @56, byteParam2 u8 @57, byteParam3 u8 @58 |
| CF | D2 | AttachFlexParticleS2C |  | 12 | à comparer | B | netObjID @5, flexID u8 @9, cpIndex u8 @A, attachType u8 @B |
| D0 | D3 | S2C_HandleCapturePointUpdate |  | 16 | identique ? | B | mCPIndex u8 @5, mOtherNetworkId @6, mParType u8 @A, mAttackTeam i32 @B, mCommand u8 @F |
| D1 | D4 | S2C_HandleGameScore |  | 13 | identique ? | B | team i32 @5, score i32 @9 |
| D2 | D5 | S2C_HandleRespawnPointUpdate |  | 27 | à comparer | C | commande u8 @5 ; 0 : point u8 @6, unité @7, position vec3 @F ; 1 : état u8 @6, unité @B ; jamais vu dans six parties de Dominion 3.11 |
| D4 | D7 | S2C_UnitChangeTeam |  | 13 | identique ? | B |  |
| D5 | D8 | S2C_UnitSetMinimapIcon |  | 139 | à comparer | A | unité @5, change l'icône u8 @9, icône char[64] @A, change le contour u8 @4A, contour char[64] @4B ; vus : « Recall », « Teleport », « Shen », puis vide |
| D6 | D9 | S2C_IncrementPlayerScore | 20 | 20 | identique | A | playerNetworkID @5, scoreCategory u8 @9, scoreEvent u8 @A, bitfield u8 @B, pointValue f32 @C, totalPointValue f32 @10 |
| D7 | DA | S2C_IncrementPlayerStat |  | 10 | à comparer | B | playerNetworkID @5, statEvent u8 @9 |
| D8 | DB | S2C_ColorRemapFX |  | 14 à 22 | identique ? | A |  |
| D9 | DC | S2C_InteractiveMusicCommand |  | 14 | changé | B | remplace MusicCueCommand du 150 : commande u8 @5, événement u32 @6, paramètre u32 @A |
| DB | DE | S2C_AntiBotAction |  | 6 | identique ? | C | mActionType @5 |
| DD | E0 | S2C_OnEnterTeamVisiblity | 6 | 6 | identique | A | team u8 @5 |
| DE | E1 | S2C_OnLeaveTeamVisiblity | 6 | 6 | identique | A | team u8 @5 |
| DF | E2 | S2C_FX_OnEnterTeamVisiblity | 10 | 10 | identique | A |  |
| E0 | E3 | S2C_FX_OnLeaveTeamVisiblity | 10 | 10 | identique | A | netID @5, team @9 |
| E1 | E4 | ReplayOnly_GoldEarned | 13 | 13 | identique | A | ownerID @5, amount f32 @9 |
| E2 | E5 | S2C_CloseClient |  | ≥ 8 ? | à comparer | C |  |
| E4 | E7 | S2C_ModifyDebugText |  | ≥ 138 ? | à comparer | C |  |
| E5 | E8 | S2C_SetDebugHidden |  | ? | identique ? | C |  |
| E6 | E9 | S2C_ActivateMinionCamp | 84 | 84 | identique | A |  |
| EB | EE | S2C_ChangeMissileTarget |  | 21 | identique ? | A | targetUnitNetID @5, x f32 @9, y f32 @D, z f32 @11 |
| EC | EF | S2C_MarkOrSweepForSoftReconnect |  | 6 | identique ? | C | bitfield u8 @5 |
| ED | F0 | S2C_SetShopEnabled | 6 | 6 | identique | A | bitfield u8 @5 |
|  | F1 | S2C_CreateFollowerObject |  | 142 | nouveau | B | netObjID @5, netNodeID u8 @9, skinID i32 @A, internalName @E, charName @4E |
|  | F2 | S2C_ReattachFollowerObject |  | 9 | nouveau | B | newMasterID @5 |
|  | F3 | S2C_PlayContextualEmote |  | ? | nouveau | C |  |
|  | F5 | S2C_SetHoverIndicatorTarget |  | 9 | nouveau | A | mTargetID @5 |
|  | F6 | S2C_SetHoverIndicatorEnabled |  | 6 | nouveau | A | mEnabled u8 @5 |
|  | F7 | S2C_SystemMessage |  | ≥ 10 ? | nouveau | C |  |
|  | F8 | S2C_ChangeEmitterGroup |  | 266 | nouveau | B |  |
|  | F9 | S2C_UpdateRestrictedChatCount |  | 9 | nouveau | C | chatMsgCount i32 @5 |
|  | FA | S2C_TeamBalanceVote |  | 33 | nouveau | C | bitfield u8 @5, playerNetworkID @6, forVote u8 @A, againstVote u8 @B, numPlayers u8 @C, team i32 @D, timeOut f32 @11, goldGranted f32 @15, experienceGranted i32 @19, towersGranted i32 @1D |
|  | FC | S2C_TeamBalanceStatus |  | 24 | nouveau | C | reason u8 @5, forVote u8 @6, againstVote u8 @7, team i32 @8, goldGranted f32 @C, experienceGranted i32 @10, towersGranted i32 @14 |
|  | FD | S2C_SetItemCharges |  | 7 | nouveau | A | slot u8 @5, spellCharges u8 @6 |
|  | 100 | SpawnMarkerS2C |  | 28 ? | nouveau | C |  |
|  | 101 | S2C_UnitSetAutoAttackGroundAllowed |  | ≥ 12 ? | nouveau | C |  |
|  | 102 | S2C_UnitSetShowAutoAttackIndicator |  | ≥ 13 ? | nouveau | C |  |
|  | 103 | S2C_AnimationUpdateTimeStep |  | 75 ? | nouveau | C |  |
|  | 104 | S2C_UnitSetSpellPARCost |  | 16 | nouveau | A | costType u8 @7, spellSlot i32 @8, amount f32 @C |
|  | 105 | S2C_UnitSetDrawPathMode |  | 16 | nouveau | C | targetNetID @7, drawPathState u8 @B, updateRate f32 @C |
|  | 107 | S2C_AmmoUpdate |  | 28 | nouveau | A | isSummonerSpell u8 @7, spellSlot i32 @8, currentAmmo i32 @C, maxAmmo i32 @10, ammoRecharge f32 @14, ammoRechargeTotalTime f32 @18 |
|  | 108 | S2C_UnitSetCursorReticle |  | 15 | nouveau | C | radius f32 @7, secondaryRadius f32 @B |
|  | 109 | NPC_BuffUpdateNumCounter |  | 12 | nouveau | A | buffSlot u8 @7, counter @8 |
|  | 10B | S2C_SetUndoEnabled |  | 8 | nouveau | A | undoStackLength u8 @7 |
|  | 10C | S2C_SetInventory |  | 95 | nouveau | A | 8 x (objet u32, emplacement u8, nombre u8, charges u8) @7, puis 8 temps de recharge f32 (-1 en trafic) @3F |
|  | 10D | S2C_ChangeMissileSpeed |  | 15 | nouveau | A | speed f32 @7, delay f32 @B |
|  | 10E | S2C_SetCanSurrender |  | 8 | nouveau | A | bitfield u8 @7 |
|  | 10F | S2C_UnitSetLookAt |  | 24 | nouveau | A | type u8 @7, x f32 @8, y f32 @C, z f32 @10, targetID @14 |
|  | 110 | S2C_DestroyUnit |  | ? | nouveau | C |  |
|  | 111 | S2C_UnitSetSpellLevelOverrides |  | ? | nouveau | C |  |
|  | 112 | S2C_UnitSetMaxLevelOverride |  | 8 | nouveau | C | maxLevelOverride u8 @7 |
|  | 113 | S2C_UnitSetPARType |  | 8 | nouveau | C | parTypeID u8 @7 |
|  | 114 | S2C_MoveMarker |  | 28 ? | nouveau | C |  |
|  | 115 | ReplayOnly_MultiKillCountUpdate |  | 12 | nouveau | A | ownerID @7, multiKillCount u8 @B |
|  | 116 | S2C_NeutralMinionTimerUpdate |  | 15 | nouveau | A | typeHash @7, expiry f32 @B |
|  | 117 | S2C_UpdateDeathTimer |  | 11 | nouveau | A | DeathDuration f32 @7 |

## Client vers serveur

Relevé dans les fonctions d'envoi des deux exécutables. Les replays ne contiennent que les paquets du serveur : aucune ligne de ce tableau n'a été confirmée par du trafic. Les noms viennent du 4.17.

| 150 | 3.12 | Paquet | Taille 150 | Taille 3.12 | État | Preuve | Format 3.12 |
|---|---|---|---|---|---|---|---|
| 05 | 05 | C2S_TutorialAudioEventFinished | 9 | 9 | identique | C |  |
| 08 | 08 | SynchSimTimeC2S | 49 | 13 | changé | C | canal 2 ; temps du serveur reçu f32 @5, temps du client f32 @9 (le 150 ajoutait 36 octets de mesures) |
| 09 | 09 | RemoveItemReq | 6 | 6 | identique | C | vente |
| 0A | 0A | ResumePacket | 10 | 10 | identique | C |  |
| 14 | 14 | C2S_QueryStatusReq | 5 | 5 | identique | C |  |
| 16 | 16 | C2S_Ping_Load_Info | 29 | 29 | identique | C | comme 0x95 du serveur |
| 1D | 1D | C2S_WriteNavFlags_Acc | 9 | 9 | identique | C | sync u32 @5 |
| 20 | 20 | SwapItemReq | 7 | 7 | identique | C | source u8 @5, destination u8 @6 |
| 2D | 2D | World_SendCamera_Server | 34 | 34 | identique | C |  |
| 38 | 38 | NPC_UpgradeSpellReq | 7 | 7 | identique | C | emplacement u8 @5, évolution u8 @6 |
| 39 | 39 | UseObjectC2S | 9 | 9 | identique | C | objet visé u32 @5 |
|  | 46 | C2S_UpdateGameOptions |  | 6 | nouveau | C | bit 0 @5 : attaque automatique |
| 45 | 47 | C2S_PlayEmote | 6 | 6 | identique | C | emote u8 @5 |
| 46 | 48 | C2S_PlayVOCommand | 24 | 24 | identique | C |  |
| 4D | 4F | S2C_FaceDirection | 22 | 22 | identique | C | fonction d'envoi présente dans les deux clients ; usage non établi |
| 4F | 51 | C2S_ClientReady | 17 | 17 | identique | C |  |
| 53 | 55 | C2S_StatsUpdateReq | 5 | 5 | identique | C |  |
| 54 | 56 | C2S_MapPing | 18 | 18 | identique | C | x, z f32 @5 @9, cible u32 @D, catégorie u8 & 0xF @11 |
| 5A | 5C | C2S_OnShopOpened | 5 | 5 | identique | C |  |
| 6A | 6C | C2S_OnTipEvent | 10 | 10 | identique | C | événement u8 @5, conseil u32 @6 |
| 6F | 71 | NPC_IssueOrderReq | 18 + chemin | 18 + chemin | identique | C | ordre u8 @5, x, z f32 @6 @A, cible u32 @E, puis le chemin compressé (code du chemin non comparé) |
| 74 | 76 | Waypoint_Acc | 10 (canal 4) ou variable (canal 1) | 10 ou variable | identique | C | deux fonctions d'envoi à longueur variable, deux de 10 octets |
| 7B | 7D | ClientCheatDetectionSignal | 13 | 13 | identique | C | anti-triche de la caméra |
| 7F | 81 | World_LockCamera_Server | 10 | 10 | identique | C | verrou u8 @5, client u32 @6 |
| 80 | 82 | BuyItemReq | 9 | 9 | identique | C | objet u32 @5 |
| 8A | 8D | C2S_ClientFinished | 5 | 5 | identique | C |  |
| 8C | 8F | C2S_Exit | 5 | 5 | identique | C |  |
| 97 | 9A | NPC_CastSpellReq | 26 | 26 | identique | C | emplacement et bits u8 @5 (0-5 emplacement, 6 sort d'invocateur, 7 HUD), position x, z @6 @A, fin x, z @E @12, cible u32 @16 |
| 9E | A1 | PausePacket | 14 | 14 | identique | C |  |
| A1 | A4 | C2S_TeamSurrenderVote | 6 | 6 | identique | C | bit 0 @5 : pour |
| A5 | A8 | OnReplication_Acc | 9 | 9 | identique | C | canal 1 ; sync u32 @5 |
| AC | AF | SendSelectedObjID | 13 | 13 | identique | C | client u32 @5, objet u32 @9 |
| BA | BD | SynchVersionC2S | 265 | 265 | identique ? | C | taille lue ; en 4.17, même taille : client u32 @5, version char[256] @9 |
| BB | BE | C2S_CharSelected | 5 | 5 | identique | C |  |
| C9 | CC | C2S_OnTutorialPopupClosed | 5 | 5 | identique | C |  |
| CA | CD | C2S_OnQuestEvent | 10 | 10 | identique | C | événement u8 @5, quête u32 @6 |
| D3 | D6 | C2S_OnRespawnPointEvent | 7 | 7 | identique | C |  |
| DC | DF | C2S_AntiBot | 8 + n | 8 + n | identique | C | type u8 @5, longueur u16 @6, données |
| E3 | E6 | C2S_SpellChargeUpdateReq | 18 | 18 | identique | C | emplacement et bits u8 @5, position vec3 @6 |
| E7 | EA | C2S_SpectatorDataReq | 15 | 15 ? | identique ? | C | drapeaux u8 @5 @6, u32 @7, u32 @B ; client spectateur, taille déduite des champs |
|  | FA | C2S (vote d'équilibrage) |  | 33 | nouveau | C | envoyé par une commande de chat ; tout à zéro sauf client u32 @6 |
|  | FB | C2S_TeamBalanceVote |  | 6 | nouveau | C | comme 0xA4 ; remplace 0xA4 dans la fenêtre de vote quand le vote porte sur l'équilibrage |
|  | 106 | C2S_UnitSendDrawPath |  | 24 | nouveau | C | étendu ; cible u32 @7, type u8 @B, position vec3 @C |
|  | 10A | C2S_UndoItemReq |  | 7 | nouveau | C | étendu, sans données |

## Événements

Numéros de l'octet @5 de OnEvent (A3), OnEventWorld (44) et DeathRecap (21), lus dans la table du client 3.12 (149 noms). Supprimé depuis le 150 : OnQueuedParticleLimitReached (115).

Tailles des paramètres vues en trafic 3.12 : OnEvent 4, 31, 36 : 60 octets ; 67 : 32 ; 6, 10 à 13, 55, 62 à 64 : 5. OnEventWorld 109, 118 : 4 octets ; 110, 111 : 8 ; 139 à 142 : 72. DeathRecap 16, 17 : 31 ; 45 : 23 ; 46 : 19. Les autres tailles ne sont pas vérifiées.

En 3.11, les événements 105 à 138 portent le numéro 3.12 moins 4 : mêmes suites de tailles dans le trafic (105 : 4 octets ; 106, 107 : 8 ;
114 : 4 ; 135 à 138 : 72 ; 115 à 124 : 8 ; 125 à 129 : 4). Un événement de cette plage relevé dans un replay 3.11 doit être
converti avant usage. Déduit des tailles, pas lu dans un exécutable 3.11 ; 109 à 113 et 130 à 134 n'ont pas été vus, ni le début du décalage avant 105.

| 3.12 | 150 | Nom |
|---|---|---|
| 0 | 0 | OnDelete |
| 1 |  | OnSpawn |
| 2 | 1 | OnDie |
| 3 | 2 | OnKill |
| 4 | 3 | OnChampionDie |
| 5 | 4 | OnChampionKillPre |
| 6 | 5 | OnChampionKill |
| 7 |  | OnChampionKillBlind |
| 8 | 6 | OnChampionKillPost |
| 9 | 7 | OnChampionSingleKill |
| 10 | 8 | OnChampionDoubleKill |
| 11 | 9 | OnChampionTripleKill |
| 12 | 10 | OnChampionQuadraKill |
| 13 | 11 | OnChampionPentaKill |
| 14 | 12 | OnChampionUnrealKill |
| 15 | 13 | OnFirstBlood |
| 16 | 14 | OnDamageTaken |
| 17 | 15 | OnDamageGiven |
| 18 | 16 | OnSpellCast1 |
| 19 | 17 | OnSpellCast2 |
| 20 | 18 | OnSpellCast3 |
| 21 | 19 | OnSpellCast4 |
| 22 | 20 | OnSpellAvatarCast1 |
| 23 | 21 | OnSpellAvatarCast2 |
| 24 | 22 | OnGoldSpent |
| 25 | 23 | OnGoldEarned |
| 26 | 24 | OnItemConsumeablePurchased |
| 27 | 25 | OnCriticalStrike |
| 28 | 26 | OnAce |
| 29 | 27 | OnReincarnate |
| 30 | 28 | OnDampenerKill |
| 31 | 29 | OnDampenerDie |
| 32 | 30 | OnDampenerRespawnSoon |
| 33 | 31 | OnDampenerRespawn |
| 34 |  | OnDampenerDamage |
| 35 | 32 | OnTurretKill |
| 36 | 33 | OnTurretDie |
| 37 |  | OnTurretDamage |
| 38 | 34 | OnMinionKill |
| 39 | 35 | OnMinionDenied |
| 40 | 36 | OnNeutralMinionKill |
| 41 | 37 | OnSuperMonsterKill |
| 42 | 38 | OnHQKill |
| 43 | 39 | OnHQDie |
| 44 | 40 | OnHeal |
| 45 | 41 | OnCastHeal |
| 46 | 42 | OnBuff |
| 47 |  | OnCrowdControlDealt |
| 48 | 43 | OnKillingSpree |
| 49 | 44 | OnKillingSpreeSet1 |
| 50 | 45 | OnKillingSpreeSet2 |
| 51 | 46 | OnKillingSpreeSet3 |
| 52 | 47 | OnKillingSpreeSet4 |
| 53 | 48 | OnKillingSpreeSet5 |
| 54 | 49 | OnKillingSpreeSet6 |
| 55 | 50 | OnKilledUnitOnKillingSpree |
| 56 | 51 | OnKilledUnitOnKillingSpreeSet1 |
| 57 | 52 | OnKilledUnitOnKillingSpreeSet2 |
| 58 | 53 | OnKilledUnitOnKillingSpreeSet3 |
| 59 | 54 | OnKilledUnitOnKillingSpreeSet4 |
| 60 | 55 | OnKilledUnitOnKillingSpreeSet5 |
| 61 | 56 | OnKilledUnitOnKillingSpreeSet6 |
| 62 | 57 | OnKilledUnitOnKillingSpreeDoubleKill |
| 63 | 58 | OnKilledUnitOnKillingSpreeTripleKill |
| 64 | 59 | OnKilledUnitOnKillingSpreeQuadraKill |
| 65 | 60 | OnKilledUnitOnKillingSpreePentaKill |
| 66 | 61 | OnKilledUnitOnKillingSpreeUnrealKill |
| 67 | 62 | OnDeathAssist |
| 68 | 63 | OnQuit |
| 69 | 64 | OnLeave |
| 70 | 65 | OnReconnect |
| 71 | 66 | OnGameStart |
| 72 |  | OnAssistingSpreeSet1 |
| 73 |  | OnAssistingSpreeSet2 |
| 74 |  | OnChampionTripleAssist |
| 75 |  | OnChampionPentaAssist |
| 76 | 67 | OnPing |
| 77 | 68 | OnPingPlayer |
| 78 | 69 | OnPingBuilding |
| 79 | 70 | OnPingOther |
| 80 | 71 | OnEndGame |
| 81 | 72 | OnSpellLevelup1 |
| 82 | 73 | OnSpellLevelup2 |
| 83 | 74 | OnSpellLevelup3 |
| 84 | 75 | OnSpellLevelup4 |
| 85 | 76 | OnItemPurchased |
| 86 |  | OnItemSold |
| 87 |  | OnItemRemoved |
| 88 | 77 | OnItemCallout |
| 89 |  | OnItemChange |
| 90 |  | OnUndoEnabledChange |
| 91 | 78 | OnSurrenderVoteStart |
| 92 | 79 | OnSurrenderVote |
| 93 | 80 | OnSurrenderVoteAlready |
| 94 | 81 | OnSurrenderFailedVotes |
| 95 | 82 | OnSurrenderTooEarly |
| 96 | 83 | OnSurrenderAgreed |
| 97 | 84 | OnSurrenderSpam |
| 98 |  | OnEqualizeVoteStart |
| 99 |  | OnEqualizeVote |
| 100 |  | OnEqualizeVoteAlready |
| 101 |  | OnEqualizeFailedVotes |
| 102 |  | OnEqualizeTooEarly |
| 103 |  | OnEqualizeNotEnoughGold |
| 104 |  | OnEqualizeNotEnoughLevels |
| 105 |  | OnEqualizeAgreed |
| 106 |  | OnEqualizeSpam |
| 107 | 85 | OnPause |
| 108 | 86 | OnPauseResume |
| 109 | 87 | OnMinionsSpawn |
| 110 | 88 | OnStartGameMessage1 |
| 111 | 89 | OnStartGameMessage2 |
| 112 | 90 | OnStartGameMessage3 |
| 113 | 91 | OnStartGameMessage4 |
| 114 | 92 | OnStartGameMessage5 |
| 115 | 93 | OnAlert |
| 116 | 94 | OnScoreboardOpen |
| 117 | 95 | OnAudioEventFinished |
| 118 | 96 | OnNexusCrystalStart |
| 119 | 97 | OnCapturePointNeutralized_A |
| 120 | 98 | OnCapturePointNeutralized_B |
| 121 | 99 | OnCapturePointNeutralized_C |
| 122 | 100 | OnCapturePointNeutralized_D |
| 123 | 101 | OnCapturePointNeutralized_E |
| 124 | 102 | OnCapturePointCaptured_A |
| 125 | 103 | OnCapturePointCaptured_B |
| 126 | 104 | OnCapturePointCaptured_C |
| 127 | 105 | OnCapturePointCaptured_D |
| 128 | 106 | OnCapturePointCaptured_E |
| 129 | 107 | OnCapturePointFiveCap |
| 130 | 108 | OnVictoryPointThreshold1 |
| 131 | 109 | OnVictoryPointThreshold2 |
| 132 | 110 | OnVictoryPointThreshold3 |
| 133 | 111 | OnVictoryPointThreshold4 |
| 134 |  | OnMinionKillVictoryThreshold1 |
| 135 |  | OnMinionKillVictoryThreshold2 |
| 136 | 112 | OnReplayFastForwardStart |
| 137 | 113 | OnReplayFastForwardEnd |
| 138 | 114 | OnReplayOnKeyframeFinished |
| 139 | 116 | OnKillDragon |
| 140 | 117 | OnKillDragon_Spectator |
| 141 | 118 | OnKillWorm |
| 142 | 119 | OnKillWorm_Spectator |
| 143 | 120 | OnKillSpiderBoss |
| 144 | 121 | OnKillSpiderBoss_Spectator |
| 145 | 122 | OnCaptureAltar |
| 146 | 123 | OnCaptureAltar_Spectator |
| 147 |  | OnPlaceWard |
| 148 |  | OnKillWard |
