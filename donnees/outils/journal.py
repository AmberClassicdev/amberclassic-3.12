#!/usr/bin/env python3
"""Journal de Justice : page /story du client AIR (« storyPageURL »), depuis la page « Universe:Journal of Justice » du wiki.

Le client n'a pas ces textes : il ouvre une page web. Aucun texte ni image n'est dans le dépôt, tout est écrit dans le dossier content/home.

    curl -o <page.html> https://wiki.leagueoflegends.com/en-us/Universe:Journal_of_Justice
    python3 -I journal.py <page.html> <dossier content/home>

Les numéros sont repris dans l'ordre du wiki. Seule la mise en forme change : les liens et les petites icônes que le wiki ajoute dans le texte
sont retirés. Le script s'arrête si le texte d'un numéro écrit diffère de celui de la page lue.
"""
import html
import html.parser
import os
import re
import sys
import urllib.parse
import urllib.request

WIKI = "https://wiki.leagueoflegends.com"
VIDES = {"br", "hr", "img", "input", "meta", "link"}
GARDES = {"p", "i", "b", "ul", "ol", "li", "small", "sub", "sup", "dl", "dt", "dd", "table", "tr", "td", "th", "center"}
NOM = re.compile(r"[A-Za-z0-9][A-Za-z0-9_-]{0,63}\.(png|jpg|gif)")  # les seuls noms que la plateforme sert (PlatformHome.MapImages)
ICONE = 48  # largeur, en pixels, jusqu'à laquelle une image est une icône du wiki


class Numeros(html.parser.HTMLParser):
    """Découpe la page en numéros : [titre de l'onglet, HTML gardé, texte lu]."""

    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.numeros, self.images, self.pile = [], {}, None

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if self.pile is None:
            if tag == "div" and a.get("class") == "tabbertab":
                self.numeros.append([a["data-title"], [], []])
                self.pile = [("div", "")]
            return
        ouvre = ferme = ""
        style = a.get("style") or ""
        if tag == "img":
            self.image(a)
        elif tag in ("br", "hr"):
            ouvre = f"<{tag}>"
        elif tag == "table" and "border-left:10px" in style:
            ouvre, ferme = "<table class=art>", "</table>"
        elif tag == "table" and "font-size: small" in style and "margin-top" in style:
            ouvre, ferme = "<table class=date>", "</table>"
        elif tag in GARDES:
            portee = "".join(f" {k}={int(a[k])}" for k in ("rowspan", "colspan") if (a.get(k) or "").isdigit())
            ouvre, ferme = f"<{tag}{portee}>", f"</{tag}>"
        elif tag == "figure":
            cote = next((c for c in ("left", "right") if f"mw-halign-{c}" in (a.get("class") or "")), "center")
            ouvre, ferme = f"<div class='fig {cote}'>", "</div>"
        elif tag == "figcaption":
            ouvre, ferme = "<div class=cap>", "</div>"
        elif tag == "div":
            ouvre, ferme = "<div>", "</div>"
        elif tag == "span" and "BeaufortLoL" in style:
            ouvre, ferme = "<b>", "</b>"
        self.ecrire(ouvre)
        if tag not in VIDES:
            self.pile.append((tag, ferme))

    def handle_startendtag(self, tag, attrs):
        self.handle_starttag(tag, attrs)
        if tag not in VIDES:
            self.handle_endtag(tag)

    def handle_endtag(self, tag):
        if self.pile is None or tag in VIDES or not any(t == tag for t, _ in self.pile):
            return
        while self.pile:
            t, ferme = self.pile.pop()
            if not self.pile:  # fin de l'onglet
                self.pile = None
                return
            self.ecrire(ferme)
            if t == tag:
                return

    def handle_data(self, data):
        if self.pile is not None and not any(t in ("script", "style") for t, _ in self.pile):
            self.ecrire(html.escape(data, quote=False))
            self.numeros[-1][2].append(data)

    def ecrire(self, morceau):
        self.numeros[-1][1].append(morceau)

    def image(self, a):
        source = a["src"].split("?")[0]
        largeur, hauteur = int(a["width"]), int(a["height"])
        fichier = re.sub(r"^\d+px-", "", urllib.parse.unquote(source.rsplit("/", 1)[1]))
        if fichier == "Separator.png":
            self.ecrire("<hr>")
        elif largeur > ICONE:
            nom = "joj-" + re.sub(r"[^A-Za-z0-9-]+", "-", fichier.rsplit(".", 1)[0]) + "." + fichier.rsplit(".", 1)[1].lower()
            if not NOM.fullmatch(nom):
                sys.exit(f"Nom d'image non servi par la plateforme : {nom}")
            if self.images.setdefault(nom, source) != source:
                nom = nom.replace(".", f"-{largeur}.")
                self.images[nom] = source
            # Chargée quand le numéro s'affiche (voir montrer) : la page en a près d'une centaine.
            self.ecrire(f"<img alt='' width={largeur} height={hauteur} data-src='/img/home/{nom}'>")


def texte(morceaux):
    return re.sub(r"\s+", "", "".join(morceaux))


PAGE = """<!doctype html><html lang=en><head><meta charset=utf-8><title>Journal of Justice</title><style>
html,body{margin:0;padding:0;height:100%;overflow:hidden;background:#04070d;color:#c9ced8;font:14px/21px Arial,Helvetica,sans-serif}
#nav{position:absolute;left:0;top:0;bottom:0;width:190px;overflow-y:auto;background:#07152a;border-right:1px solid #1b3e6a}
#nav div{padding:7px 14px;border-bottom:1px solid #0d2342;cursor:pointer;color:#3f94e0;font-size:13px;line-height:16px}
#nav div small{display:block;color:#7f93ab;font-size:11px}
#nav div.on{background:#123661;color:#fff}
#page{position:absolute;left:191px;top:0;right:0;bottom:0;overflow-y:auto}
.issue{display:none;max-width:760px;padding:22px 30px 40px}
h1{margin:0 0 4px;color:#daeffe;font:normal 24px/30px Georgia,serif}
.date{margin:0 0 20px;color:#7f93ab;font-size:12px}.date td{padding:0}
.art{clear:both;width:100%;margin:26px 0 12px;border-collapse:collapse;border-left:4px solid #1b3e6a;background:#07152a}
.art td{padding:4px 12px;font-size:12px;line-height:17px;color:#8fa7c2}
.art tr:first-child td{color:#daeffe;font:normal 20px/25px Georgia,serif}
.art td[rowspan]{width:100px;padding:0}.art img{display:block}
p{margin:0 0 12px}hr{clear:both;height:1px;border:0;margin:22px 0;background:#1b3e6a}
dt{margin:14px 0 6px;color:#daeffe;font-weight:bold}dl{margin:0}td{vertical-align:top}
.fig{margin:14px 0;text-align:center}.fig.left{float:left;margin:4px 18px 10px 0}.fig.right{float:right;margin:4px 0 10px 18px}
.fig.left,.fig.right{max-width:350px}.fig img{max-width:100%;height:auto}.cap{color:#7f93ab;font-size:12px;line-height:16px}
#src{padding:12px 14px;color:#5f7a99;font-size:11px;line-height:15px}
</style></head><body><div id=nav>@NAV@<p id=src>Issues published by Riot Games from 2010 to 2012. Text and pictures from the League of Legends Wiki (CC BY-SA 3.0).</p></div>
<div id=page>@NUMEROS@</div><script type="text/javascript">
var courant=null;
function montrer(n){var e=document.getElementById('n'+n),i,l;if(!e)return;
if(courant!==null){document.getElementById('n'+courant).style.display='none';document.getElementById('m'+courant).className='';}
l=e.getElementsByTagName('img');for(i=0;i<l.length;i++)if(!l[i].getAttribute('src'))l[i].setAttribute('src',l[i].getAttribute('data-src'));
e.style.display='block';document.getElementById('m'+n).className='on';document.getElementById('page').scrollTop=0;courant=n;}
montrer(@DERNIER@);
</script></body></html>
"""


def main(page, dossier):
    with open(page, encoding="utf-8") as f:
        lecteur = Numeros()
        lecteur.feed(f.read())
    if not lecteur.numeros or lecteur.pile is not None:
        sys.exit("La page ne contient pas les numéros attendus.")
    menu, corps, rang = [], [], 0
    for n, (onglet, morceaux, lu) in enumerate(lecteur.numeros):
        contenu = "".join(morceaux)
        if texte([html.unescape(re.sub(r"<[^>]+>", "", contenu))]) != texte(lu):
            sys.exit(f"Texte différent de la source : {onglet}")
        date = re.search(r"<table class=date>.*?<td>(.*?)</td>", contenu, re.S)
        if not date:
            sys.exit(f"Numéro sans date : {onglet}")
        date = re.sub(r"<[^>]+>", "", date.group(1)).strip()
        if re.fullmatch(r"[IVXL]+", onglet):
            rang += 1
            titre = f"Volume 1, Issue {rang}"
        else:
            titre = html.escape(onglet)
        menu.insert(0, f"<div id=m{n} onclick='montrer({n})'>{titre}<small>{date}</small></div>")
        corps.append(f"<div class=issue id=n{n}><h1>Journal of Justice: {titre}</h1>{contenu}</div>")
    os.makedirs(dossier, exist_ok=True)
    for nom, source in sorted(lecteur.images.items()):
        cible = os.path.join(dossier, nom)
        if not os.path.exists(cible):
            demande = urllib.request.Request(WIKI + source, headers={"User-Agent": "journal.py"})
            with urllib.request.urlopen(demande, timeout=60) as reponse:
                donnees = reponse.read()
            if not donnees.startswith((b"\x89PNG", b"\xff\xd8\xff", b"GIF8")):
                sys.exit(f"Ce n'est pas une image : {source}")
            with open(cible, "wb") as f:
                f.write(donnees)
    sortie = PAGE.replace("@NAV@", "".join(menu)).replace("@DERNIER@", str(len(corps) - 1)).replace("@NUMEROS@", "".join(corps))
    with open(os.path.join(dossier, "story.html"), "w", encoding="utf-8") as f:
        f.write(sortie)
    print(f"{rang} numéros, {len(corps) - rang} hors série, {len(lecteur.images)} images : {dossier}")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(*sys.argv[1:])
