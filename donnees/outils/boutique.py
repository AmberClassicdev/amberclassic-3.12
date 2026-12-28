#!/usr/bin/env python3
"""Liste de prix et calendrier des soldes de la boutique 3.12.

Sources, aucune n'est dans le dépôt :
- l'historique complet du wiki (archive.org, wiki-leagueoflegendswikiacom, fichier -history.xml.7z) ;
- fontconfig_en_US.txt du client 3.12, pour relier les noms aux numéros des skins et des runes ;
- la liste des champions du client AIR 3.12 (« numéro<TAB>nom interne » par ligne), pour les numéros.

    7z x -so <historique>.7z <historique>.xml | python3 -I boutique.py lire <pages.jsonl>
    python3 -I boutique.py ecrire <pages.jsonl> <fontconfig_en_US.txt> <champions.tsv> <dossier content/store>

« ecrire » s'arrête si un nom du wiki n'a pas de correspondance dans le client, sauf dans les anciennes soldes, où il est signalé.
"""
import datetime
import html
import json
import re
import sys
import unicodedata

# Pages lues dans leur dernière version avant la sortie du patch 3.13 (29 octobre 2013).
LIMITE = "2013-10-28T23:59:59Z"
PAGES = {"Champion skin/Available skins", "List of runes (Historical)", "Rune Book", "Boost", "Champions Bundle",
         "Digital Collector's Pack"}
# Les soldes sont lues dans toutes les versions de la page : chaque version n'en montre que deux ou trois.
SOLDES = "Sales"
SOLDES_DEBUT, SOLDES_FIN = datetime.date(2012, 10, 29), datetime.date(2013, 10, 28)

# Noms du wiki qui diffèrent du client au-delà de la ponctuation.
ALIAS = {
    ("twistedfate", "jackofhearts"): "jackofheartstwistedfate", ("veigar", "greybeardveigar"): "veigargreybeard",
    ("rumble", "inthejungle"): "rumbleinthejungle", ("gragas", "esq"): "gragasesq", ("kennen", "md"): "kennenmd",
    ("drmundo", "rageborn"): "ragebornmundo", ("drmundo", "executioner"): "executionermundo", ("masteryi", "samurai"): "samuraiyi",
}
CHAMPIONS = {"mundo": "drmundo", "xinzhai": "xinzhao"}
# Vendu du 4 au 18 octobre 2013 (page Champion skin, « Championship Skins », et page V3.12) : dans la boutique pendant la 3.12.
LIMITES = [("Thresh", "Championship Thresh", 975, "2013-10-04")]

STATS = [  # texte de la rune dans le client -> ligne du tableau du wiki
    (r"armor penetration.*magic penetration", "Hybrid Penetration"), (r"armor penetration", "Armor Penetration"),
    (r"magic penetration", "Magic Penetration"), (r"attack damage", "Attack Damage"), (r"attack speed", "Attack Speed"),
    (r"critical damage", "Critical Damage"), (r"critical chance", "Critical Chance"), (r"cooldowns", "Cooldown Reduction"),
    (r"ability power", "Ability Power"), (r"magic resist", "Magic Resist"), (r"armor", "Armor"),
    (r"health regen", "Health Regeneration"), (r"mana regen", "Mana Regeneration"), (r"energy regen", "Energy Regeneration"),
    (r"% (increased )?health", "Percent Health"), (r"health", "Health"), (r"mana", "Mana"), (r"energy", "Energy"),
    (r"movement speed", "Movement Speed"), (r"life ?steal", "Life Steal"), (r"spell ?vamp", "Spell Vamp"),
    (r"experience", "Experience"), (r"gold", "Gold"), (r"time dead", "Revival"),
]


def cle(texte):
    return re.sub(r"[^a-z0-9]", "", unicodedata.normalize("NFKD", texte).lower())


def lire(sortie):
    """Garde du flux XML les pages utiles : la dernière version avant LIMITE, et toutes les versions des soldes."""
    pages, soldes, titre, date = {}, [], None, None
    flux = iter(sys.stdin.buffer)
    for ligne in flux:
        debut = ligne.lstrip()
        if debut.startswith(b"<title>"):
            titre = html.unescape(debut[7:debut.index(b"</title>")].decode())
        elif debut.startswith(b"<timestamp>"):
            date = debut[11:31].decode()
        elif debut.startswith(b"<text"):
            utile = titre == SOLDES or (date <= LIMITE and (titre in PAGES or titre.startswith("Template:Data ")))
            morceaux = [ligne]
            if b"</text>" not in ligne and not debut.rstrip().endswith(b"/>"):
                for ligne in flux:
                    if utile:
                        morceaux.append(ligne)
                    if b"</text>" in ligne:
                        break
            if not utile:
                continue
            texte = html.unescape(b"".join(morceaux).decode("utf-8", "replace"))
            if titre == SOLDES:
                soldes.append((titre, date, texte))
            elif titre not in pages or date >= pages[titre][1]:
                pages[titre] = (titre, date, texte)
    with open(sortie, "w", encoding="utf-8") as fichier:
        for page in sorted(pages.values()) + sorted(soldes):
            fichier.write(json.dumps(page, ensure_ascii=False) + "\n")
    print(f"{len(pages)} pages, {len(soldes)} versions des soldes")


class Client:
    def __init__(self, fontconfig, champions):
        textes = {}
        with open(fontconfig, encoding="utf-8-sig", errors="replace") as fichier:
            for ligne in fichier:
                trouve = re.match(r'\s*tr\s+"(.*?)"\s*=\s*"(.*)"', ligne)
                if trouve:
                    textes[trouve[1]] = trouve[2]
        self.champions, self.skins, self.noms, self.runes = {}, {}, {}, {}
        internes = {}
        with open(champions, encoding="utf-8") as fichier:
            for ligne in fichier:
                numero, interne = ligne.rstrip("\n").split("\t")[:2]
                affiche = textes.get("game_character_displayname_" + interne, interne)
                internes[interne.lower()] = int(numero)
                self.noms[int(numero)] = affiche
                self.champions[cle(affiche)] = int(numero)
        for nom, valeur in textes.items():
            trouve = re.match(r"game_character_skin_displayname_(\w+)_(\d+)$", nom)
            if trouve and trouve[1].lower() in internes:
                champion = internes[trouve[1].lower()]
                self.skins[(champion, cle(valeur))] = (champion * 1000 + int(trouve[2]), valeur)
            trouve = re.match(r"game_item_displayname_(5\d\d\d)$", nom)
            if trouve:
                self.runes[int(trouve[1])] = (valeur, textes.get("game_item_description_" + trouve[1], ""))

    def champion(self, nom):
        return self.champions.get(CHAMPIONS.get(cle(nom), cle(nom)))

    def skin(self, champion, nom):
        numero = self.champion(champion)
        champion = CHAMPIONS.get(cle(champion), cle(champion))
        essais = [cle(nom), cle(nom) + champion]
        essais += [ALIAS[(champion, essai)] for essai in list(essais) if (champion, essai) in ALIAS]
        return next((self.skins[(numero, essai)] for essai in essais if (numero, essai) in self.skins), None)


def prix_champions(pages, client):
    lignes = []
    for titre, (_, texte) in pages.items():
        if not titre.startswith("Template:Data "):
            continue
        numero = client.champion(titre[14:])
        ip, rp, sortie = (re.search(motif, texte) for motif in (r"\|ip=(\d+)", r"\|rp=(\d+)", r"\|date=(\d{4}-\d\d-\d\d)"))
        if numero and ip and rp:
            lignes.append({"id": numero, "name": client.noms[numero], "ip": int(ip[1]), "rp": int(rp[1])}
                          | ({"released": sortie[1]} if sortie else {}))
    manquants = set(client.noms) - {ligne["id"] for ligne in lignes}
    if manquants:
        raise SystemExit(f"Champions sans prix : {[client.noms[numero] for numero in sorted(manquants)]}")
    return sorted(lignes, key=lambda ligne: ligne["id"])


def prix_skins(pages, client):
    texte = pages["Champion skin/Available skins"][1]
    lignes = [ligne.split("|") for ligne in re.findall(r"(?i)\{\{skin row\|(.*?)\}\}", texte)]
    lignes = [(ligne[0], ligne[1], int(ligne[3]), ligne[4][:10] if len(ligne) > 4 else "") for ligne in lignes]
    lignes += [(c, s, int(p), "") for c, s, p in re.findall(r"\{\{csi\|([^|]*)\|([^|}]*)\}\}\n!<span[^>]*>(\d+)", texte)]
    prix, sorties, inconnus = {}, {}, []
    for champion, nom, rp, sortie in lignes + LIMITES:
        skin = client.skin(champion, nom)
        if skin is None:
            inconnus.append(f"{champion} / {nom}")
        elif prix.setdefault(skin[0], (skin[1], rp))[1] != rp:
            raise SystemExit(f"Deux prix pour {skin[1]}")
        elif re.fullmatch(r"\d{4}-\d\d-\d\d", sortie):
            sorties[skin[0]] = sortie
    if inconnus:
        raise SystemExit(f"Skins du wiki absents du client : {inconnus}")
    limites = {client.skin(champion, nom)[0] for champion, nom, *_ in LIMITES}
    return [{"id": numero, "name": nom, "rp": rp} | ({"released": sorties[numero]} if numero in sorties else {})
            | ({"limited": True} if numero in limites else {}) for numero, (nom, rp) in sorted(prix.items())]


def prix_runes(pages, client):
    texte = pages["List of runes (Historical)"][1]
    texte = texte[texte.index("== Full Runes List"):]
    texte = texte[:texte.index("\n==")]
    table, stat = {}, None
    for bloc in texte.split("\n|-"):
        nom = re.search(r"rowspan=\"?\d\"?[^|]*\|\s*'''(.*?)'''", bloc)
        stat = nom[1] if nom else stat
        genre = re.search(r"'''(Mark|Seal|Glyph|Quintessence)'''", bloc)
        if genre:
            # Une ligne incomplète n'a que les rangs supérieurs : les prix se lisent depuis la droite.
            prix = [int(valeur) for valeur in re.findall(r"'''(\d+) \{\{IP\}\}'''", bloc)]
            for rang, valeur in zip((3, 2, 1), reversed(prix)):
                table[(stat, genre[1], rang)] = valeur
    lignes, sans = [], []
    for numero, (nom, effet) in sorted(client.runes.items()):
        genre = re.search(r"Mark|Seal|Glyph|Quintessence", nom)
        stat = next((ligne for motif, ligne in STATS if re.search(motif, effet.lower())), None)
        rang = 1 if nom.startswith("Lesser") else 3 if nom.startswith("Greater") else 2
        ip = table.pop((stat + (", Scaling" if re.search("(per |/)level", effet) else ""), genre[0], rang), None) if stat and genre else None
        if ip:
            lignes.append({"id": numero, "name": nom, "ip": ip, "basis": "wiki"})
        else:
            sans.append((numero, nom, effet))
    if table:
        raise SystemExit(f"Runes du wiki sans correspondance dans le client : {table}")
    return lignes, sans


def packs(pages):
    lignes = []
    texte = pages["Boost"][1]
    for ligne in texte.split("\n|-"):
        trouve = re.search(r"File:(IP|XP)_Boost_Icon.*?\n\|(\d+) (day|win)s?\s*\n\|(\d+)\{\{RP\}\}", ligne, re.S)
        if trouve:
            lignes.append({"kind": trouve[1].lower(), "unit": trouve[3] + "s", "amount": int(trouve[2]), "rp": int(trouve[4])})
    return lignes


def jour(texte, annee):
    texte = re.sub(r"(\d+)(st|nd|rd|th)", r"\1", texte.replace(",", " ").strip()).split()
    if not texte:
        return None
    if len(texte) == 2:
        texte.append(str(annee))
    for forme in ("%B %d %Y", "%b %d %Y"):
        try:
            return datetime.datetime.strptime(" ".join(texte), forme).date()
        except ValueError:
            pass
    return None


def soldes(versions, client, prix):
    ventes, ignores = {}, set()
    for date, texte in versions:
        trouvees = {}
        texte = re.sub(r"(?s)<!--.*?-->", "", texte)
        # Les soldes propres au serveur du Brésil sont laissées de côté.
        texte = re.sub(r"(?is)BR Server Sale.*?\{\{sale box.*?\}\}", "", texte)
        for boite in re.findall(r"(?is)\{\{sale box(.*?)\}\}", texte):
            champs = {nom.strip(): valeur.strip() for nom, valeur in re.findall(r"\|\s*(\w+)\s*=([^|\n]*)", boite)}
            debut = jour(champs.get("startdate", ""), date[:4])
            fin = jour(champs.get("enddate", ""), date[:4])
            if debut is None or fin is None or fin < debut or not SOLDES_DEBUT <= debut <= SOLDES_FIN:
                continue
            articles = []
            for rang in range(1, 8):
                champion, skin = champs.get(f"champ{rang}"), champs.get(f"skin{rang}")
                if not champion:
                    continue
                if skin:
                    trouve = client.skin(champion, skin)
                    article = trouve and ("CHAMPION_SKIN", f"skin:{trouve[0]}", trouve[1])
                else:
                    numero = client.champion(champion)
                    article = numero and ("CHAMPION", f"champion:{numero}", client.noms[numero])
                if not article:
                    ignores.add(f"{debut} {champion} / {skin}")
                    continue
                remise = champs.get(f"discount{rang}") or "0.5"
                articles.append((*article, round(float(remise) * 100), champs.get(f"price{rang}", "")))
            if articles:
                trouvees.setdefault(debut, []).append((fin, articles))
        # La dernière version qui parle d'une solde l'emporte : les précédentes l'annonçaient.
        for debut, boites in trouvees.items():
            ventes[debut] = (date, boites)
    entrees = []
    for debut, (date, boites) in sorted(ventes.items()):
        vus = set()
        for fin, articles in sorted(boites, key=lambda boite: boite[0]):
            articles = [article for article in articles if article[1] not in vus]
            vus.update(article[1] for article in articles)
            for genre, pourcent in sorted({(article[0], article[3]) for article in articles}):
                items = []
                for article in articles:
                    if (article[0], article[3]) == (genre, pourcent):
                        item = {"id": article[1], "name": article[2]}
                        # Prix imprimé gardé seulement s'il est encore celui de la 3.12 : la remise s'applique au prix de la 3.12.
                        if article[4].isdigit() and int(article[4]) == prix.get(article[1]):
                            item["rp"] = int(article[4])
                        items.append(item)
                # Une fenêtre reste dans une seule année civile.
                bornes = [(debut, fin)] if debut.year == fin.year else [
                    (debut, datetime.date(debut.year, 12, 31)), (datetime.date(fin.year, 1, 1), fin)]
                for premier, dernier in bornes:
                    entrees.append({"start": premier.isoformat(), "end": dernier.isoformat(), "kind": genre, "percent": pourcent,
                                    "announced": min(debut, datetime.date.fromisoformat(date[:10])).isoformat(),
                                    "source": "leagueoflegends.wikia.com/wiki/Sales", "captured": date, "items": items})
    return entrees, sorted(ignores)


def ecrire(source, fontconfig, champions, dossier):
    pages, versions = {}, []
    with open(source, encoding="utf-8") as fichier:
        for ligne in fichier:
            titre, date, texte = json.loads(ligne)
            if titre == SOLDES:
                versions.append((date, texte))
            else:
                pages[titre] = (date, texte)
    client = Client(fontconfig, champions)
    listes = {"champions": prix_champions(pages, client), "skins": prix_skins(pages, client)}
    listes["runes"], sans = prix_runes(pages, client)
    page_rune = pages["Rune Book"][1]
    supplementaire = re.search(r"Additional Rune Page.*?\{\{RP\}\}(\d+)\s*\n\|\{\{IP\}\}(\d+)", page_rune, re.S)
    sept = re.search(r"\|\n7 Rune Page Bundle.*?\{\{RP\}\}(\d+)", page_rune, re.S)
    listes["bundles"] = [{"id": "bundle:rune-pages-7", "rp": int(sept[1])}]
    for numero, titre in (("bundle:champions-bundle", "Champions Bundle"), ("bundle:digital-collectors-pack", "Digital Collector's Pack")):
        listes["bundles"].append({"id": numero, "rp": int(re.search(r"costs \{\{RP\|(\d+)\}\}", pages[titre][1])[1])})
    listes["runePage"] = {"ip": int(supplementaire[2]), "rp": int(supplementaire[1])}
    listes["boosts"] = packs(pages)

    def origine(nom, titre, date=None):
        return {"id": nom, "url": "http://leagueoflegends.wikia.com/wiki/" + titre.replace(" ", "_"), "captured": date or pages[titre][0],
                "note": "Historique du wiki, archive.org wiki-leagueoflegendswikiacom",
                "label": f"League of Legends Wiki, {titre}, {(date or pages[titre][0])[:10]}"}

    listes["sources"] = [
        origine("champions", "List of champions", max(date for titre, (date, _) in pages.items() if titre.startswith("Template:Data "))),
        origine("skins", "Champion skin/Available skins"), origine("runes", "List of runes (Historical)"),
        origine("boosts", "Boost"), origine("runePage", "Rune Book"), origine("bundles", "Champions Bundle")]
    prix = {f"champion:{ligne['id']}": ligne["rp"] for ligne in listes["champions"]}
    prix |= {f"skin:{ligne['id']}": ligne["rp"] for ligne in listes["skins"]}
    entrees, ignores = soldes(sorted(versions), client, prix)
    for nom, contenu in (("prices.json", listes), ("sales.json", {"sales": entrees, "runeWindows": []})):
        with open(f"{dossier}/{nom}", "w", encoding="utf-8") as fichier:
            json.dump(contenu, fichier, ensure_ascii=False, indent=1)
            fichier.write("\n")
    print({nom: len(contenu) for nom, contenu in listes.items()}, "soldes :", len(entrees))
    print("Runes sans prix dans le wiki :", len(sans), sorted({nom.split(" of ")[-1] for _, nom, _ in sans}))
    print("Articles de soldes non reconnus :", ignores)


if __name__ == "__main__":
    if len(sys.argv) == 3 and sys.argv[1] == "lire":
        lire(sys.argv[2])
    elif len(sys.argv) == 6 and sys.argv[1] == "ecrire":
        ecrire(*sys.argv[2:])
    else:
        raise SystemExit(__doc__)
