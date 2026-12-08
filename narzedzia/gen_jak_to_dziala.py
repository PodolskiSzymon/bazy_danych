"""Buduje stronę web/jak_to_dziala.html i jej wersję do czytania na GitHubie: docs/04-jak-to-dziala.md.

Co jest na stronie:
1. Widok główny bazy – tylko tabele, z którymi styka się użytkownik nakładki (konto, aplikacja, przypomnienie,
   zgłoszenie, ogłoszenie, firma, platforma, karta firmy, Trust Score). Reszta modelu to szare bloki na brzegach;
   technika połączeń z platformami (organizm 1) i liczenie Trust Score są najdalej.
2. Co widzi użytkownik nakładki – karta firmy i ogłoszenia, skąd jest każda informacja, zapytania SQL.
3. Jak liczymy Trust Score – sygnały, punkty, wagi, brakujące sygnały, pewność, odznaka, przykłady, kalkulator.
4. Jak płyną dane – osiem sytuacji krok po kroku, z wierszami z przykładów i kluczami, które je łączą.

Wszystkie liczby i wiersze bierze z modelu (organizmy.py), przykładów (przyklady.py, przyklady_druk.py) i wzoru
(trust_score.py). Po zmianie modelu: python narzedzia/build_web.py
"""
import html
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
import gen_organizmy as g  # noqa: E402
import trust_score as ts  # noqa: E402
from przyklady_druk import DODATKOWE  # noqa: E402

OUT_HTML = os.path.join(ROOT, "web", "jak_to_dziala.html")
OUT_MD = os.path.join(ROOT, "docs", "04-jak-to-dziala.md")
OUT_DBML = os.path.join(ROOT, "sql", "organizmy", "dbdiagram", "00_widok_glowny.dbml")
ESC = html.escape
T = g.build_model()
g.TABLES.update(T)
_wiersze_strony = g.example_rows


def _wszystkie_wiersze(t):
    base = [tuple(r) for r in _wiersze_strony(t) if len(r) == len(t["columns"])]
    return base + [tuple(r) for r in DODATKOWE.get(t["name"], [])]


g.example_rows = _wszystkie_wiersze  # podpisy kluczy obcych (row_label) widzą też wiersze ze ściągawek

ORG_KOLOR = g.ORG_KOLOR
ORG_NAZWA = {o["id"]: o["title"] for o in g.ORGANIZMY}
OSTRZEZENIA = []


# ───────────── dane z przykładów ─────────────
def wiersze(name, druk=False):
    """Wiersze przykładowe tabeli jako słowniki (kolumna → wartość); druk=True dokłada wiersze ze ściągawek."""
    t = T[name]
    cols = [c["name"] for c in t["columns"]]
    rows = [tuple(r) for r in _wiersze_strony(t) if len(r) == len(cols)]
    if druk:
        rows += [tuple(r) for r in DODATKOWE.get(name, [])]
    return [dict(zip(cols, r)) for r in rows]


def wiersz(name, key, druk=True):
    pk = T[name]["columns"][0]["name"]
    for r in wiersze(name, druk):
        if r[pk] == key:
            return r
    raise KeyError(f"{name} {key}")


def nazwa(name, key, druk=True):
    """Druga kolumna słownika (nazwa wariantu) dla klucza."""
    r = wiersz(name, key, druk)
    return list(r.values())[1]


def liczba(v, n=None):
    """Liczba po polsku: przecinek dziesiętny, bez zbędnych zer."""
    if v is None:
        return "—"
    if isinstance(v, float):
        s = f"{v:.{n}f}" if n is not None else f"{v:.4f}".rstrip("0").rstrip(".")
        return s.replace(".", ",")
    return str(v)


MIESIACE = ["stycznia", "lutego", "marca", "kwietnia", "maja", "czerwca", "lipca", "sierpnia", "września",
            "października", "listopada", "grudnia"]


def data_pl(s, godzina=True):
    """„2026-03-02” → „2 marca 2026”; „2026-12-10 02:00” → „10 grudnia 2026, 2:00”."""
    m = re.match(r"(\d{4})-(\d{2})-(\d{2})(?: (\d{2}):(\d{2}))?$", str(s))
    if not m:
        return str(s)
    t = f"{int(m.group(3))} {MIESIACE[int(m.group(2)) - 1]} {m.group(1)}"
    if godzina and m.group(4):
        t += f", {int(m.group(4))}:{m.group(5)}"
    return t


def sql_nazwa(name):
    return T[name]["sql"]


# ───────────── widok główny: tabele, bloki, układ ─────────────
GLOWNE = {
    # tabela: (x, y, krótki tytuł po polsku)
    "UserSession": (470, 40, "Logowania"),
    "AppUser": (470, 215, "Konto użytkownika nakładki"),
    "Consent": (40, 300, "Zgody użytkownika"),
    "Application": (470, 470, "Aplikacja – wysłane CV"),
    "Reminder": (40, 470, "Przypomnienie po 30 dniach"),
    "RecruitmentReport": (40, 690, "Zgłoszenie wyniku"),
    "JobPosting": (900, 470, "Ogłoszenie"),
    "PostingCard": (900, 720, "Karta ogłoszenia (zbiorcza)"),
    "EmployerAccount": (1310, 470, "Konto firmy na platformie"),
    "SourcePlatform": (1310, 720, "Platforma (portal)"),
    "Employer": (1710, 470, "Firma"),
    "EmployerScoreCard": (1710, 720, "Karta firmy (zbiorcza)"),
    "BadgeLevel": (2130, 720, "Odznaka zaufania"),
    "PublishedScore": (2130, 470, "Wynik pokazany użytkownikom"),
    "TrustScore": (2560, 470, "Wynik Trust Score"),
}
# bloki: reszta modelu zebrana w szare prostokąty; (id, tytuł, opis, tabele, x, y, z którą tabelą łączyć)
O = {o["id"]: o for o in g.ORGANIZMY}


def tabele_org(nr):
    return [n for n, t in T.items() if t["org"] == nr]


LICZENIE_TS = g.LICZENIE_TS
BLOKI = [
    ("o1", "Organizm 1 – technika połączenia z platformą", "umowy, API, wersje, środowiska, endpointy, pola "
     "odpowiedzi i ich znaczenie", [n for n in tabele_org(1) if n != "SourcePlatform"], 1310, 1290, ["SourcePlatform"]),
    ("ts", "Organizm 8 – liczenie Trust Score", "stan firmy na dzień, wartości i punkty sygnałów, metody, wagi, "
     "powody wyniku", LICZENIE_TS, 2560, 1290, ["TrustScore"]),
    ("o2", "Organizm 2 – odbiór danych", "dostawy z API, surowe rekordy, błędy, wersje konta firmy",
     [n for n in tabele_org(2) if n != "EmployerAccount"], 1310, 215, ["EmployerAccount"]),
    ("o3", "Organizm 3 – firma w rejestrach", "NIP, REGON, KRS, PKD, sprawdzenia w rejestrach, dowody powiązania "
     "konta z firmą", [n for n in tabele_org(3) if n != "Employer"], 1710, 160, ["Employer"]),
    ("o45", "Organizmy 4–5 – szczegóły ogłoszenia", "miejsce, umowy i widełki, wymagania, wersje treści, rodziny "
     "powtórek", [n for n in tabele_org(4) + tabele_org(5) if n != "JobPosting"], 900, 1100, ["JobPosting"]),
    ("o6", "Organizm 6 – słowniki i historia", "skąd wiemy o aplikacji, stany aplikacji i przypomnienia, wyniki, "
     "etapy, kanały, treści zgód", [n for n in tabele_org(6) if n not in GLOWNE], 470, 720, ["Application"]),
    ("o7", "Organizm 7 – sprawdzanie zgłoszeń", "4 sprawdzenia, ocena z wagą, urządzenia, alerty o falach zgłoszeń",
     tabele_org(7), 40, 1010, ["RecruitmentReport"]),
    ("o8p", "Organizm 8 – publikacja i raporty", "stany publikacji, wyświetlenia odznak, raporty publiczne",
     [n for n in tabele_org(8) if n not in GLOWNE and n not in LICZENIE_TS], 2130, 1000, ["BadgeLevel"]),
    ("o9", "Organizm 9 – role, moderacja, RODO", "role osób, przedstawiciele firm, odwołania, sprawy moderatora, "
     "wnioski RODO", tabele_org(9), 40, 40, ["AppUser"]),
    ("o10", "Organizm 10 – zaplecze", "programy, ustawienia, harmonogram, kolejka zadań, AI, dziennik audytu",
     tabele_org(10), 900, 40, ["UserSession"]),
]
# linie, które omijają inne tabele (punkty pośrednie)
PRZEZ = {("o45", "JobPosting"): [(872, 1075), (872, 655)]}
# klucze obce rysowane tylko jako tekst „→ Tabela” (skróty w tabelach zbiorczych – linia przecinałaby diagram)
BEZ_LINII = {("PostingCard", "Employer"), ("PostingCard", "SourcePlatform"), ("PostingCard", "BadgeLevel")}
ETYKIETY = {
    ("UserSession", "AppUser"): "kto się logował",
    ("Consent", "AppUser"): "czyja zgoda",
    ("Application", "AppUser"): "kto aplikował",
    ("Application", "JobPosting"): "na które ogłoszenie",
    ("Reminder", "Application"): "o którą aplikację pytamy",
    ("RecruitmentReport", "Application"): "której aplikacji dotyczy",
    ("RecruitmentReport", "Reminder"): "po którym przypomnieniu",
    ("JobPosting", "EmployerAccount"): "które konto opublikowało",
    ("EmployerAccount", "SourcePlatform"): "na której platformie",
    ("EmployerAccount", "Employer"): "do której firmy należy",
    ("PostingCard", "JobPosting"): "karta tego ogłoszenia",
    ("PostingCard", "Employer"): "firma",
    ("PostingCard", "SourcePlatform"): "platforma",
    ("PostingCard", "BadgeLevel"): "odznaka",
    ("EmployerScoreCard", "Employer"): "karta tej firmy",
    ("EmployerScoreCard", "PublishedScore"): "pokazywany wynik",
    ("EmployerScoreCard", "BadgeLevel"): "odznaka",
    ("PublishedScore", "Employer"): "czyj wynik",
    ("PublishedScore", "TrustScore"): "który wynik pokazujemy",
}
CH = 6.6        # szerokość znaku czcionki o stałej szerokości 11 px
ROWH = 15
HDRH = 40
PADX = 9


def pudelko(name):
    t = T[name]
    uq = {n for _, u in t["uqs"] for n in u}
    rows = []
    for c in t["columns"]:
        mk = "P" if c.get("pk") else ("F" if "ref" in c else "")
        if c["name"] in uq:
            mk += "U"
        prawa = "→ " + c["ref"] if "ref" in c else c["type"]
        rows.append((mk, "" if c["null"] else "*", c["name"], prawa, c.get("desc") or ""))
    namew = max(len(r[2]) for r in rows)
    prw = max(len(r[3]) for r in rows)
    x, y, tytul = GLOWNE[name]
    w = max(PADX * 2 + (4 + namew + 2 + prw) * CH, len(t["sql"]) * 7.4 + 2 * PADX, len(tytul) * 6.3 + 2 * PADX)
    h = HDRH + 6 + len(rows) * ROWH + 6
    return {"name": name, "x": x, "y": y, "w": round(w), "h": h, "rows": rows, "namex": PADX + 4 * CH,
            "prx": PADX + (4 + namew + 2) * CH, "tytul": tytul, "org": t["org"], "sql": t["sql"], "blok": False}


def zawin(tekst, n):
    linie, cur = [], ""
    for slowo in tekst.split():
        if cur and len(cur) + 1 + len(slowo) > n:
            linie.append(cur)
            cur = slowo
        else:
            cur = (cur + " " + slowo).strip()
    if cur:
        linie.append(cur)
    return linie


def blok(b):
    bid, tytul, opis, tabele, x, y, _ = b
    orgs = sorted({T[n]["org"] for n in tabele})
    nazwy = sorted(tabele)
    kol = 2
    kolw = max(len(n) for n in nazwy) * 6.05 + 14
    w = round(max(300, 16 + kol * kolw + 6, len(tytul) * 7.0 + 26))
    linie = zawin(opis, int((w - 26) / 5.9))
    wierszy = (len(nazwy) + kol - 1) // kol
    h = 22 + 16 + len(linie) * 14 + 8 + wierszy * 12 + 10
    return {"name": bid, "x": x, "y": y, "w": w, "h": h, "tytul": tytul, "linie": linie, "nazwy": nazwy, "kol": kol,
            "kolw": kolw, "orgs": orgs, "blok": True, "tabele": set(tabele), "liczba": len(tabele)}


def krawedzie(boxes):
    out = []
    for name in GLOWNE:
        for fk_name, c in T[name]["fks"]:
            if c["ref"] in GLOWNE and (name, c["ref"]) not in BEZ_LINII:
                out.append({"from": name, "to": c["ref"], "opt": c["null"], "col": c["name"], "blok": False,
                            "etykieta": ETYKIETY.get((name, c["ref"]))})
    # bloki: jedna linia do wskazanej tabeli głównej; w opisie – ile kluczy obcych łączy blok z widokiem
    for b in BLOKI:
        bid, _, _, tabele, _, _, cele = b
        ile = 0
        for n in tabele:
            for _, c in T[n]["fks"]:
                if c["ref"] in GLOWNE:
                    ile += 1
        for n in GLOWNE:
            for _, c in T[n]["fks"]:
                if c["ref"] in tabele:
                    ile += 1
        boxes[bid]["fk"] = ile
        for cel in cele:
            out.append({"from": bid, "to": cel, "opt": True, "col": None, "blok": True, "etykieta": None})
    return out


def odcinek(a, b, off=0.0):
    acx, acy = a["x"] + a["w"] / 2, a["y"] + a["h"] / 2
    bcx, bcy = b["x"] + b["w"] / 2, b["y"] + b["h"] / 2
    dx, dy = bcx - acx, bcy - acy
    ln = (dx * dx + dy * dy) ** 0.5
    ux, uy = dx / ln, dy / ln
    nx, ny = -uy, ux
    acx, acy, bcx, bcy = acx + nx * off, acy + ny * off, bcx + nx * off, bcy + ny * off
    p = g.clip(acx, acy, a["w"], a["h"], ux, uy)
    q = g.clip(bcx, bcy, b["w"], b["h"], -ux, -uy)
    return p, q, ux, uy


def widok_glowny_svg():
    boxes = {n: pudelko(n) for n in GLOWNE}
    for b in BLOKI:
        boxes[b[0]] = blok(b)
    wszystkie = set(GLOWNE) | {n for b in BLOKI for n in b[3]}
    brak = set(T) - wszystkie
    if brak:
        raise SystemExit(f"jak_to_dziala: tabele bez miejsca w widoku głównym: {sorted(brak)}")
    podwojne = [n for n in T if sum(n in b[3] for b in BLOKI) + (n in GLOWNE) > 1]
    if podwojne:
        raise SystemExit(f"jak_to_dziala: tabele w dwóch miejscach: {podwojne}")
    lista = list(boxes.values())
    for i, a in enumerate(lista):
        for b in lista[i + 1:]:
            if (a["x"] < b["x"] + b["w"] + 20 and b["x"] < a["x"] + a["w"] + 20
                    and a["y"] < b["y"] + b["h"] + 20 and b["y"] < a["y"] + a["h"] + 20):
                OSTRZEZENIA.append(f"widok główny: {a['name']} i {b['name']} są za blisko")
    edges = krawedzie(boxes)
    grupy = {}
    for e in edges:
        grupy.setdefault(tuple(sorted((e["from"], e["to"]))), []).append(e)
    for gr in grupy.values():
        for i, e in enumerate(gr):
            e["off"] = (i - (len(gr) - 1) / 2) * 12
    W = max(b["x"] + b["w"] for b in boxes.values()) + 40
    H = max(b["y"] + b["h"] for b in boxes.values()) + 40
    parts = []
    etyk = []
    for e in edges:
        a, b = boxes[e["from"]], boxes[e["to"]]
        p, q, ux, uy = odcinek(a, b, e["off"])
        if not e["blok"]:
            for o in boxes.values():
                if o is not a and o is not b and g.seg_hits_box(p, q, o, pad=4):
                    OSTRZEZENIA.append(f"widok główny: linia {e['from']} → {e['to']} przecina {o['name']}")
        if e["blok"]:
            przez = PRZEZ.get((e["from"], e["to"]))
            if przez:
                pts = [przez[0]] + przez[1:]
                a0 = (a["x"] + a["w"] / 2, a["y"] + a["h"] / 2)
                dx, dy = pts[0][0] - a0[0], pts[0][1] - a0[1]
                ln = (dx * dx + dy * dy) ** 0.5
                p = g.clip(a0[0], a0[1], a["w"], a["h"], dx / ln, dy / ln)
                b0 = (b["x"] + b["w"] / 2, b["y"] + b["h"] / 2)
                dx, dy = b0[0] - pts[-1][0], b0[1] - pts[-1][1]
                ln = (dx * dx + dy * dy) ** 0.5
                q = g.clip(b0[0], b0[1], b["w"], b["h"], -dx / ln, -dy / ln)
                droga = [p] + pts + [q]
            else:
                droga = [p, q]
            for o in boxes.values():
                if o is a or o is b:
                    continue
                if any(g.seg_hits_box(droga[i], droga[i + 1], o, pad=4) for i in range(len(droga) - 1)):
                    OSTRZEZENIA.append(f"widok główny: linia {e['from']} → {e['to']} przecina {o['name']}")
            d = "M" + "L".join(f"{x:.1f} {y:.1f}" for x, y in droga)
            tytul = f"{a['tytul']}: {a['fk']} kluczy obcych łączy ten blok z tabelami widoku głównego"
            parts.append(f'<g class="edge far" data-from="{a["name"]}" data-to="{b["name"]}"><title>{ESC(tytul)}</title>'
                         f'<path class="e-line" d="{d}"/><circle class="e-dot" cx="{q[0]:.1f}" cy="{q[1]:.1f}" r="3.5"/>'
                         f'</g>')
            continue
        cls = "edge" + (" opt" if e["opt"] else "")
        tytul = f"{sql_nazwa(e['from'])}.{e['col']} → {sql_nazwa(e['to'])}"
        parts.append(f'<g class="{cls}" data-from="{e["from"]}" data-to="{e["to"]}"><title>{ESC(tytul)}</title>'
                     f'<path class="e-line" d="M{p[0]:.1f} {p[1]:.1f}L{q[0]:.1f} {q[1]:.1f}"/>'
                     f'<path class="e-foot" d="{g.foot_path(p[0], p[1], ux, uy)}"/>'
                     f'<path class="e-head" d="{g.head_path(q[0], q[1], ux, uy)}"/></g>')
        if e["etykieta"]:
            mx, my = (p[0] + q[0]) / 2, (p[1] + q[1]) / 2
            dl = ((q[0] - p[0]) ** 2 + (q[1] - p[1]) ** 2) ** 0.5
            poziomo = abs(q[0] - p[0]) > abs(q[1] - p[1])
            linie = [e["etykieta"]]
            if poziomo and len(e["etykieta"]) * 5.7 > dl - 24:
                linie = zawin(e["etykieta"], max(8, len(e["etykieta"]) // 2 + 2))
            szer = max(len(x_) for x_ in linie) * 5.7
            if poziomo and szer > dl - 24:
                OSTRZEZENIA.append(f"widok główny: podpis „{e['etykieta']}” nie mieści się na linii "
                                   f"{e['from']} → {e['to']}")
                continue
            y0 = my - 6 - 12 * (len(linie) - 1) if poziomo else my + 4
            lx = mx if poziomo else mx + 8
            tsp = "".join(f'<tspan x="{lx:.1f}" y="{y0 + 12 * i:.1f}">{ESC(t)}</tspan>' for i, t in enumerate(linie))
            etyk.append(f'<text class="e-lab" data-from="{e["from"]}" data-to="{e["to"]}" '
                        f'text-anchor="{"middle" if poziomo else "start"}">{tsp}</text>')
    tabs = []
    for b in boxes.values():
        x, y, w, h = b["x"], b["y"], b["w"], b["h"]
        if b["blok"]:
            kolor = ORG_KOLOR[b["orgs"][0]]
            gg = [f'<g class="blk" data-t="{b["name"]}" style="--org:{kolor}">',
                  f'<title>{ESC(b["tytul"])} – {b["liczba"]} tabel</title>',
                  f'<rect class="b-box" x="{x}" y="{y}" width="{w}" height="{h}" rx="8"/>',
                  f'<rect class="b-stripe" x="{x}" y="{y}" width="6" height="{h}" rx="3"/>',
                  f'<text class="b-title" x="{x + 16}" y="{y + 19}">{ESC(b["tytul"])}</text>',
                  f'<text class="b-count" x="{x + 16}" y="{y + 35}">{b["liczba"]} tabel – szczegóły na stronie '
                  f'organizmów</text>']
            ly = y + 51
            for ln in b["linie"]:
                gg.append(f'<text class="b-desc" x="{x + 16}" y="{ly}">{ESC(ln)}</text>')
                ly += 14
            ly += 6
            wierszy = (len(b["nazwy"]) + b["kol"] - 1) // b["kol"]
            for i, n in enumerate(b["nazwy"]):
                cx = x + 16 + (i // wierszy) * b["kolw"]
                cy = ly + (i % wierszy) * 12
                gg.append(f'<text class="b-tab" x="{cx}" y="{cy}">{ESC(n)}</text>')
            gg.append("</g>")
            tabs.append("".join(gg))
            continue
        kolor = ORG_KOLOR[b["org"]]
        gg = [f'<g class="tbl" data-t="{b["name"]}" style="--org:{kolor}" tabindex="0" '
              f'aria-label="{ESC(b["sql"] + " – " + b["tytul"])}">',
              f'<rect class="t-box" x="{x}" y="{y}" width="{w}" height="{h}" rx="4"/>',
              f'<rect class="t-hdr" x="{x}" y="{y}" width="{w}" height="{HDRH}" rx="4"/>',
              f'<rect class="t-hdr" x="{x}" y="{y + HDRH - 6}" width="{w}" height="6"/>',
              f'<text class="t-title" x="{x + PADX}" y="{y + 17}">{ESC(b["sql"])}</text>',
              f'<text class="t-sub" x="{x + PADX}" y="{y + 32}">{ESC(b["tytul"])}</text>']
        ry = y + HDRH + 6 + 11
        for mk, rq, cname, prawa, opis in b["rows"]:
            fk = prawa.startswith("→")
            gg.append(f'<text class="t-row{" fk" if fk else ""}" y="{ry}"><title>{ESC(cname + " – " + opis)}</title>'
                      f'<tspan class="t-mk" x="{x + PADX}">{mk}</tspan>'
                      f'<tspan class="t-rq" x="{x + PADX + 2.6 * CH:.1f}">{rq}</tspan>'
                      f'<tspan x="{x + b["namex"]:.1f}">{ESC(cname)}</tspan>'
                      f'<tspan class="t-ty" x="{x + b["prx"]:.1f}">{ESC(prawa)}</tspan></text>')
            ry += ROWH
        gg.append("</g>")
        tabs.append("".join(gg))
    svg = (f'<svg class="mv" viewBox="0 0 {W} {H}" width="{W}" height="{H}" role="img" '
           f'aria-label="Widok główny bazy: {len(GLOWNE)} tabel użytkownika nakładki, firmy i platformy; reszta '
           f'modelu w {len(BLOKI)} blokach">'
           f'<g class="edges">{"".join(parts)}</g><g class="labels">{"".join(etyk)}</g>'
           f'<g class="boxes">{"".join(tabs)}</g></svg>')
    return svg, edges, boxes


# ───────────── HTML: pomocnicze ─────────────
def chip(name, tekst=None):
    t = T[name]
    return (f'<a class="chip" style="--org:{ORG_KOLOR[t["org"]]}" href="organizmy.html#o{t["org"]}" '
            f'title="{ESC(t["desc"])}">{ESC(tekst or t["sql"])}</a>')


def tabela_html(naglowki, wiersze_, klasa="data", podpis=None):
    out = [f'<div class="tw"><table class="{klasa}">']
    if podpis:
        out.append(f"<caption>{podpis}</caption>")
    out.append("<thead><tr>" + "".join(f"<th>{h}</th>" for h in naglowki) + "</tr></thead><tbody>")
    for w in wiersze_:
        out.append("<tr>" + "".join(f"<td>{c}</td>" for c in w) + "</tr>")
    out.append("</tbody></table></div>")
    return "".join(out)


def wartosc_html(v):
    if v is None:
        return '<span class="null">puste</span>'
    if isinstance(v, float):
        return ESC(liczba(v))
    return ESC(str(v))


def wiersz_html(name, key, kolumny, akcja="nowy wiersz", druk=False):
    """Mała karta jednego wiersza: tabela, klucz, wybrane kolumny z wartościami."""
    r = wiersz(name, key, druk=True)
    t = T[name]
    pk = t["columns"][0]["name"]
    zrodlo = "" if any(x[pk] == key for x in wiersze(name)) else ' <span class="src" title="Wiersz z danych do ' \
        'ściągawek (sql/organizmy/przyklady_do_druku.sql)">ściągawka</span>'
    kol = {c["name"]: c for c in t["columns"]}
    pozycje = []
    for k in kolumny:
        c = kol[k]
        v = r[k]
        if "ref" in c and v is not None:
            etyk = g.row_label(T, c["ref"], v)
            pokaz = f"{ESC(str(v))}" + (f' <span class="lab">({ESC(str(etyk))})</span>' if etyk else "")
            pozycje.append(f'<div class="kv fk"><span class="k">{ESC(k)}</span><span class="v">→ {pokaz}</span></div>')
        else:
            pozycje.append(f'<div class="kv"><span class="k">{ESC(k)}</span><span class="v">{wartosc_html(v)}</span></div>')
    return (f'<div class="row-card" style="--org:{ORG_KOLOR[t["org"]]}"><div class="rc-h"><b>{ESC(t["sql"])}</b> '
            f'<span class="rc-k">{ESC(pk)} = {key}</span> <span class="rc-a">{ESC(akcja)}</span>{zrodlo}</div>'
            f'<div class="rc-b">{"".join(pozycje)}</div></div>')


def sekcja(id_, nr, tytul, tresc, wstep=""):
    return (f'<section id="{id_}" class="sec"><h2><span class="nr">{nr}</span> {tytul}</h2>'
            + (f'<p class="lead">{wstep}</p>' if wstep else "") + tresc + "</section>")


# ───────────── 1. widok główny – tekst wokół diagramu ─────────────
def opis_kolumny(name, col):
    for c in T[name]["columns"]:
        if c["name"] == col:
            return c.get("desc") or ""
    raise KeyError(f"{name}.{col}")


def polaczenia_html(edges):
    wiersze_ = []
    for e in edges:
        if e["blok"]:
            continue
        a, b = e["from"], e["to"]
        wiersze_.append([chip(a) + f'.<code>{ESC(e["col"])}</code>', chip(b),
                         ESC(opis_kolumny(a, e["col"])),
                         "wiele → jeden" + (", może być puste" if e["opt"] else "")])
    for a, b in sorted(BEZ_LINII):
        col = next(c["name"] for _, c in T[a]["fks"] if c["ref"] == b)
        wiersze_.append([chip(a) + f'.<code>{ESC(col)}</code>', chip(b), ESC(opis_kolumny(a, col)),
                         "wiele → jeden; skrót w tabeli zbiorczej, na diagramie bez linii"])
    return tabela_html(["Z tabeli (kolumna)", "Do tabeli", "Co znaczy", "Ile"], wiersze_, "data conn")


def firmy_platformy_html():
    konta = wiersze("EmployerAccount", druk=True)
    firmy = {r["EmployerKey"]: r["OfficialName"] for r in wiersze("Employer", druk=True)}
    platformy = {r["SourcePlatformKey"]: r["SourcePlatformName"] for r in wiersze("SourcePlatform", druk=True)}
    kolejnosc_p = sorted(platformy)
    # macierz: firma × platforma → numer konta
    wiersze_ = []
    for ek in sorted(firmy):
        komorki = []
        for pk in kolejnosc_p:
            k = [r for r in konta if r["EmployerKey"] == ek and r["SourcePlatformKey"] == pk]
            komorki.append(", ".join(f'<span class="acc">konto {ESC(r["ExternalAccountId"])}</span>' for r in k)
                           or '<span class="null">–</span>')
        wiersze_.append([f"<b>{ESC(firmy[ek])}</b>"] + komorki)
    bez = [r for r in konta if r["EmployerKey"] is None]
    macierz = tabela_html(["Firma (Employer)"] + [ESC(platformy[p]) for p in kolejnosc_p], wiersze_, "data matrix")
    przyklad = "".join(wiersz_html("EmployerAccount", k, ["SourcePlatformKey", "EmployerKey", "ExternalAccountId",
                                                          "AccountTypeKey", "FirstSeenAt"], "wiersz")
                       for k in (1, 3))
    return (f'<p>Firma i platforma łączą się przez jedną tabelę: {chip("EmployerAccount")} – <b>konto firmy na '
            f'platformie</b>. Jeden wiersz to jedno konto: na której platformie (<code>SourcePlatformKey</code>) i do '
            f'której firmy należy (<code>EmployerKey</code>). Firma z kontami na trzech portalach ma trzy wiersze. '
            f'Kolumna <code>EmployerKey</code> jest pusta, dopóki nie ustalimy, czyje to konto – np. konto osoby '
            f'prywatnej. Jak ustaliliśmy firmę (ten sam NIP, podobna nazwa, decyzja moderatora) i z jaką pewnością, '
            f'zapisuje historia powiązań {chip("AccountEmployerLink")} w organizmie 3.</p>'
            f'<div class="cards2">{przyklad}</div>'
            f'<h3>Które firmy są na których platformach (wszystkie przykłady)</h3>{macierz}'
            f'<p class="note">Kont bez firmy: {len(bez)} (np. konto {ESC(bez[0]["ExternalAccountId"])} na '
            f'{ESC(platformy[bez[0]["SourcePlatformKey"]])} – „osoba prywatna”). Zapytanie, które daje tę tabelę, '
            f'jest w części 2.</p>')


CO_O_FIRMIE = [
    ("Employer", "jedna prawdziwa firma: nazwa urzędowa, forma prawna, kraj, status w rejestrze, data wpisu"),
    ("EmployerIdentifier", "jej numery: NIP, REGON, KRS (każdy sprawdzony sumą kontrolną)"),
    ("EmployerPKD", "czym się zajmuje – kody PKD, jeden główny"),
    ("RegistryCheck", "kiedy i w którym rejestrze ją sprawdziliśmy i co wyszło"),
    ("EmployerAccount", "jej konta na platformach – łącznik firma ↔ platforma"),
    ("AccountEmployerLink", "jak ustaliliśmy, że konto należy do firmy, z jaką pewnością i od kiedy"),
    ("AgencyClient", "gdy firma jest agencją: dla kogo rekrutuje"),
    ("EmployerScoreCard", "wszystko, co pokazujemy użytkownikowi: wynik, odznaka, liczby z aplikacji i ogłoszeń"),
]


def co_o_firmie_html():
    e = wiersz("Employer", 1)
    ident = [r for r in wiersze("EmployerIdentifier") if r["EmployerKey"] == 1]
    lista = "".join(f"<li>{chip(n)} – {ESC(o)}</li>" for n, o in CO_O_FIRMIE)
    numery = ", ".join(f'{ESC(nazwa("IdentifierType", r["IdentifierTypeKey"]))} {ESC(r["IdentifierValue"])}'
                       for r in ident)
    forma = nazwa("LegalForm", e["LegalFormKey"])
    return (f'<p>Tabela firm to {chip("Employer")}. Jeden wiersz to jedna prawdziwa firma (podmiot z rejestru), bez '
            f'względu na to, ile ma kont na platformach. Wokół niej są tabele z tym, co o firmie wiemy:</p>'
            f'<ul class="tight">{lista}</ul>'
            f'<p>Przykład: <b>{ESC(e["OfficialName"])}</b> – {ESC(forma)}, status w rejestrze '
            f'„{ESC(nazwa("EmployerStatus", e["EmployerStatusKey"]))}”, wpis z {ESC(e["RegistrationDate"])}; numery: '
            f'{numery}.</p>')


# ───────────── 2. co widzi użytkownik ─────────────
def karta_mock(ek, posting):
    c = wiersz("EmployerScoreCard", ek)
    pc = wiersz("PostingCard", posting)
    jp = wiersz("JobPosting", posting)
    konto = wiersz("EmployerAccount", jp["EmployerAccountKey"])
    plat = wiersz("SourcePlatform", konto["SourcePlatformKey"])
    odz = wiersz("BadgeLevel", c["BadgeLevelKey"])
    status = nazwa("EmployerStatus", c["RegistryStatusKey"])
    pub = next(r for r in wiersze("PublishedScore", True) if r["EmployerKey"] == ek and r["IsCurrent"] == 1)
    powody = sorted((r for r in wiersze("ScoreReason", True) if r["TrustScoreKey"] == pub["TrustScoreKey"]),
                    key=lambda r: r["ReasonRank"])
    konta = [r for r in wiersze("EmployerAccount", True) if r["EmployerKey"] == ek]
    plats = ", ".join(sorted({nazwa("SourcePlatform", r["SourcePlatformKey"]) for r in konta}))
    poziom = {1: "hi", 2: "mid", 3: "lo", 4: "na"}[c["BadgeLevelKey"]]
    if c["TrustScoreValue"] is None:
        wynik = f'<div class="ov-score na"><b>?</b><span>{ESC(odz["BadgeLevelName"])}</span></div>'
        meta = (f'<p class="ov-meta">Za mało danych, żeby pokazać wynik: pewność {liczba(c["ScoreConfidence"], 2)}'
                f'<sup>3</sup> – potrzeba co najmniej {liczba(ts.PROG_PUBLIKACJI)}.</p>')
    else:
        wynik = f'<div class="ov-score {poziom}"><b>{c["TrustScoreValue"]}</b><span>Trust Score /100</span></div>'
        meta = (f'<p class="ov-meta"><span class="ov-badge {poziom}">{ESC(odz["BadgeLevelName"])}<sup>2</sup></span> '
                f'Pewność wyniku: <b>{liczba(c["ScoreConfidence"], 2)}</b><sup>3</sup></p>')
    lista_powodow = "".join(f"<li>{ESC(r['ReasonText'])}</li>" for r in powody) if c["TrustScoreValue"] else ""
    powody_html = (f'<div class="ov-sec"><h4>Dlaczego taki wynik<sup>4</sup></h4><ol>{lista_powodow}</ol></div>'
                   if lista_powodow else "")
    odp = (f'{liczba(c["ResponseRatePercent"])}% dostało odpowiedź firmy, {c["SilenceCount"]} zgłosiło ciszę, '
           f'{c["HireCount"]} – zatrudnienie' if c["TrackedApplicationCount"] else "brak aplikacji")
    return f'''<div class="ov">
  <div class="ov-top"><span class="ov-logo">Ghost-Job Scanner</span><span class="ov-on">przy ogłoszeniu na
  {ESC(plat["SourcePlatformName"])}</span></div>
  <div class="ov-firm"><div><h3>{ESC(c["DisplayName"])}<sup>1</sup></h3>
  <p class="ov-reg">Status w rejestrze: <b>{ESC(status)}</b><sup>5</sup></p></div>{wynik}</div>
  {meta}
  {powody_html}
  <div class="ov-sec"><h4>Aplikacje osób z nakładki do tej firmy<sup>6</sup></h4>
  <p>{c["TrackedApplicationCount"]} aplikacji: {odp}{"; połowa odpowiedzi w " + str(c["MedianDaysToResponse"]) +
   " dni" if c["MedianDaysToResponse"] else ""}.</p></div>
  <div class="ov-sec"><h4>Ogłoszenia firmy<sup>7</sup></h4>
  <p>{c["PostingCount12M"]} ogłoszeń w 12 miesięcy, {liczba(c["RepostPercent"])}% wróciło po przerwie,
  {liczba(c["SalaryRangePercent"])}% z widełkami płacy.</p></div>
  <div class="ov-sec ov-post"><h4>To ogłoszenie: „{ESC(jp["PostingTitle"])}”<sup>8</sup></h4>
  <p>Stanowisko publikowane {pc["PublicationCount"]} {"raz" if pc["PublicationCount"] == 1 else "razy"} od
  {ESC(data_pl(pc["FirstPublishedDate"]))}, widoczne łącznie {pc["DaysVisible"]} dni{", z widełkami" if pc["HasSalaryRange"]
   else ", bez widełek"}. Aplikacje z nakładki: {pc["TrackedApplicationCount"]}, odpowiedzi: {pc["ResponseCount"]},
  zgłoszenia ciszy: {pc["SilenceCount"]}.</p></div>
  <div class="ov-src">Skąd dane<sup>9</sup>: konta firmy na {ESC(plats)} · rejestry publiczne · zgłoszenia
  użytkowników nakładki. Karta przeliczona {ESC(data_pl(c["CardUpdatedAt"]))}.</div>
</div>'''


ZRODLA_KARTY = [
    ("1", "Nazwa firmy", "EmployerScoreCard", "DisplayName", "z rejestru (Employer.OfficialName)"),
    ("2", "Wynik i odznaka", "EmployerScoreCard", "TrustScoreValue, BadgeLevelKey",
     "z aktualnej publikacji (PublishedScore → TrustScore); odznaka z przedziału w BadgeLevel"),
    ("3", "Pewność", "EmployerScoreCard", "ScoreConfidence", "z TrustScore – ile danych stało za wynikiem"),
    ("4", "Powody", "ScoreReason", "ReasonText, ReasonRank", "2–3 sygnały, które najbardziej wpłynęły na wynik"),
    ("5", "Status w rejestrze", "EmployerScoreCard", "RegistryStatusKey", "z Employer.EmployerStatusKey (KRS, CEIDG)"),
    ("6", "Aplikacje i odpowiedzi", "EmployerScoreCard", "TrackedApplicationCount, ResponseRatePercent, SilenceCount, "
     "HireCount, MedianDaysToResponse", "z aplikacji i przyjętych zgłoszeń wyniku (organizmy 6 i 7)"),
    ("7", "Ogłoszenia firmy", "EmployerScoreCard", "PostingCount12M, RepostPercent, SalaryRangePercent",
     "z ogłoszeń i rodzin powtórek (organizmy 4 i 5)"),
    ("8", "To ogłoszenie", "PostingCard", "PublicationCount, FirstPublishedDate, DaysVisible, …",
     "karta ogłoszenia – przeliczana co noc"),
    ("9", "Skąd dane", "EmployerAccount → SourcePlatform", "SourcePlatformName",
     "konta firmy na platformach (łącznik firma ↔ platforma)"),
]

SQL_KARTY = """SELECT c.DisplayName, c.TrustScoreValue, b.BadgeLevelName, c.ScoreConfidence,
       s.EmployerStatusName AS RegistryStatus, c.PlatformCount,
       c.TrackedApplicationCount, c.ResponseRatePercent, c.SilenceCount, c.HireCount
FROM ORG08_EmployerScoreCard c
JOIN ORG08_BadgeLevel b    ON b.BadgeLevelKey = c.BadgeLevelKey
JOIN ORG03_EmployerStatus s ON s.EmployerStatusKey = c.RegistryStatusKey
ORDER BY c.TrustScoreValue DESC NULLS LAST, c.DisplayName;"""

SQL_POWODY = """SELECT r.ReasonRank, r.ReasonText
FROM ORG08_PublishedScore p
JOIN ORG08_ScoreReason r ON r.TrustScoreKey = p.TrustScoreKey
WHERE p.EmployerKey = 1 AND p.IsCurrent = 1
ORDER BY r.ReasonRank;"""

SQL_PLATFORMY = """SELECT e.OfficialName,
       LISTAGG(p.SourcePlatformName || ' (konto ' || a.ExternalAccountId || ')', ', ')
         WITHIN GROUP (ORDER BY a.FirstSeenAt) AS Platforms
FROM ORG03_Employer e
JOIN ORG02_EmployerAccount a ON a.EmployerKey = e.EmployerKey
JOIN ORG01_SourcePlatform p  ON p.SourcePlatformKey = a.SourcePlatformKey
GROUP BY e.OfficialName
ORDER BY e.OfficialName;"""

SQL_OGLOSZENIE = """SELECT j.PostingTitle, p.SourcePlatformName, c.PublicationCount, c.FirstPublishedDate,
       c.DaysVisible, c.TrackedApplicationCount, c.ResponseCount, c.SilenceCount, b.BadgeLevelName
FROM ORG04_JobPosting j
JOIN ORG08_PostingCard c    ON c.JobPostingKey = j.JobPostingKey
JOIN ORG01_SourcePlatform p ON p.SourcePlatformKey = c.SourcePlatformKey
JOIN ORG08_BadgeLevel b     ON b.BadgeLevelKey = c.BadgeLevelKey
WHERE j.JobPostingKey = 1;"""


def wynik_karty():
    out = []
    for c in wiersze("EmployerScoreCard", True):
        out.append([c["DisplayName"], c["TrustScoreValue"], nazwa("BadgeLevel", c["BadgeLevelKey"]),
                    c["ScoreConfidence"], nazwa("EmployerStatus", c["RegistryStatusKey"]), c["PlatformCount"],
                    c["TrackedApplicationCount"], c["ResponseRatePercent"], c["SilenceCount"], c["HireCount"]])
    out.sort(key=lambda r: (r[1] is None, -(r[1] or 0), r[0]))
    return out


def wynik_powody():
    pub = next(r for r in wiersze("PublishedScore", True) if r["EmployerKey"] == 1 and r["IsCurrent"] == 1)
    return [[r["ReasonRank"], r["ReasonText"]] for r in sorted(wiersze("ScoreReason", True),
                                                             key=lambda r: r["ReasonRank"])
            if r["TrustScoreKey"] == pub["TrustScoreKey"]]


def wynik_platformy():
    firmy = {r["EmployerKey"]: r["OfficialName"] for r in wiersze("Employer", True)}
    out = {}
    for a in sorted(wiersze("EmployerAccount", True), key=lambda r: r["FirstSeenAt"]):
        if a["EmployerKey"] is None:
            continue
        out.setdefault(firmy[a["EmployerKey"]], []).append(
            f'{nazwa("SourcePlatform", a["SourcePlatformKey"])} (konto {a["ExternalAccountId"]})')
    return [[f, ", ".join(v)] for f, v in sorted(out.items())]


def wynik_ogloszenie():
    j = wiersz("JobPosting", 1)
    c = next(r for r in wiersze("PostingCard", True) if r["JobPostingKey"] == 1)
    return [[j["PostingTitle"], nazwa("SourcePlatform", c["SourcePlatformKey"]), c["PublicationCount"],
             c["FirstPublishedDate"], c["DaysVisible"], c["TrackedApplicationCount"], c["ResponseCount"],
             c["SilenceCount"], nazwa("BadgeLevel", c["BadgeLevelKey"])]]


def sql_blok(sql, naglowki, wynik, opis):
    tab = tabela_html([ESC(h) for h in naglowki], [[wartosc_html(v) for v in w] for w in wynik], "data res")
    return (f'<div class="sqlbox"><p>{opis}</p><pre class="sql"><code>{ESC(sql)}</code></pre>'
            f'<p class="res-h">Wynik na przykładowych danych:</p>{tab}</div>')


def co_widzi_html():
    mock1 = karta_mock(1, 1)
    mock2 = karta_mock(2, 2)
    zr = tabela_html(["Nr", "Na karcie", "Tabela", "Kolumny", "Skąd się bierze"],
                     [[f"<b>{n}</b>", ESC(co), ESC(tab), f"<code>{ESC(kol)}</code>", ESC(sk)]
                      for n, co, tab, kol, sk in ZRODLA_KARTY], "data")
    q1 = sql_blok(SQL_KARTY, ["DISPLAYNAME", "TRUSTSCOREVALUE", "BADGELEVELNAME", "SCORECONFIDENCE",
                              "REGISTRYSTATUS", "PLATFORMCOUNT", "TRACKEDAPPLICATIONCOUNT", "RESPONSERATEPERCENT",
                              "SILENCECOUNT", "HIRECOUNT"], wynik_karty(),
                  "<b>Lista firm z wynikami</b> – jedna tabela zbiorcza i dwa słowniki, bez długiej drogi po kluczach:")
    q2 = sql_blok(SQL_POWODY, ["REASONRANK", "REASONTEXT"], wynik_powody(),
                  "<b>Powody wyniku</b> Przykład Logistyka – z aktualnej publikacji:")
    q3 = sql_blok(SQL_PLATFORMY, ["OFFICIALNAME", "PLATFORMS"], wynik_platformy(),
                  "<b>Na których platformach jest firma</b> – firma ← konto → platforma:")
    q4 = sql_blok(SQL_OGLOSZENIE, ["POSTINGTITLE", "SOURCEPLATFORMNAME", "PUBLICATIONCOUNT", "FIRSTPUBLISHEDDATE",
                                   "DAYSVISIBLE", "TRACKEDAPPLICATIONCOUNT", "RESPONSECOUNT", "SILENCECOUNT",
                                   "BADGELEVELNAME"], wynik_ogloszenie(),
                  "<b>Karta ogłoszenia</b>, które Katarzyna ogląda:")
    return (f'<p>Katarzyna Wójcik szuka pracy. Zainstalowała nakładkę Ghost-Job Scanner i założyła w niej konto. '
            f'Gdy otwiera ogłoszenie na pracuj.pl, nakładka pokazuje obok kartę firmy. Poniżej dwie karty: firma z '
            f'wynikiem i firma, o której mamy za mało danych. Numery przy informacjach prowadzą do tabeli „Skąd ta '
            f'informacja”.</p><div class="mocks">{mock1}{mock2}</div>'
            f'<h3>Skąd jest każda informacja na karcie</h3>{zr}'
            f'<p>Karta firmy i karta ogłoszenia to <b>tabele zbiorcze</b>: program co noc liczy je z tabel '
            f'szczegółowych i zapisuje w jednym wierszu. Dzięki temu nakładka czyta jeden wiersz, a nie kilkanaście '
            f'tabel – a w tabelach szczegółowych dalej widać, skąd wzięła się każda liczba.</p>'
            f'<h3>Te same informacje w SQL</h3>{q1}{q2}{q3}{q4}')


# ───────────── 3. Trust Score ─────────────
def sygnaly_html():
    st = {r["SignalTypeKey"]: r for r in wiersze("SignalType")}
    grupy = {r["SignalGroupKey"]: r["SignalGroupName"] for r in wiersze("SignalGroup")}
    wagi = {r["SignalTypeKey"]: r["WeightValue"] for r in wiersze("ScoringWeight") if r["ScoringMethodKey"] == 1}
    skad = {1: "ogłoszenia i rodziny powtórek (organizmy 4–5)", 2: "ogłoszenia i rodziny powtórek (organizmy 4–5)",
            3: "zgłoszenia wyniku i ich oceny (organizmy 6–7)", 4: "zgłoszenia wyniku i ich oceny (organizmy 6–7)",
            5: "widełki w ogłoszeniach (organizm 4)", 6: "data wpisu do rejestru (organizm 3)"}
    out = []
    for k in sorted(st):
        r = st[k]
        assert abs(wagi[k] - ts.WAGI[k]) < 1e-9 and r["PointsFormula"] == ts.SYGNALY[k][2], k
        kier = "więcej = lepiej" if r["HigherIsBetter"] else "więcej = gorzej"
        out.append([f"<b>{k}</b>", f"<b>{ESC(r['SignalTypeName'])}</b><br><small>{ESC(grupy[r['SignalGroupKey']])}"
                    f"</small>", ESC(r["SignalDescription"]), ESC(skad[k]), f"<code>{ESC(r['PointsFormula'])}</code>",
                    kier, f"<b>{liczba(wagi[k])}</b>"])
    return tabela_html(["Nr", "Sygnał", "Jak liczymy wartość", "Skąd dane", "Punkty (0–100)", "Kierunek", "Waga"],
                       out, "data sig")


def przyklad_e1_html():
    wart = {r["SignalTypeKey"]: r for r in wiersze("SignalValue") if r["SignalSnapshotKey"] == 2}
    nazwy = {r["SignalTypeKey"]: r["SignalTypeName"] for r in wiersze("SignalType")}
    wynik_, rozpis = ts.wynik({k: v["SignalNumericValue"] for k, v in wart.items()})
    tsr = wiersz("TrustScore", 1)
    assert wynik_ == tsr["ScoreValue"]
    out, suma = [], 0
    for s, v, p, w, wk in rozpis:
        assert abs(p - wart[s]["PointsValue"]) < 1e-9
        wzor = ts.SYGNALY[s][2].replace("wartość", liczba(v) if isinstance(v, float) else str(v))
        suma += wk
        out.append([f"{s}. {ESC(nazwy[s])}", f"{liczba(v)}", ESC(str(wart[s]["BasedOnCount"] or "–")),
                    f"<code>{ESC(wzor)}</code> = <b>{liczba(float(p), 2)}</b>", liczba(w),
                    f"{liczba(float(p), 2)} × {liczba(w)} = <b>{liczba(wk, 2)}</b>"])
    out.append(["<b>Razem</b>", "", "", "", "<b>1</b>", f"<b>{liczba(suma, 2)} → {wynik_}</b>"])
    apl, ogl, syg = tsr["ApplicationCountUsed"], tsr["PostingCountUsed"], tsr["SignalCountUsed"]
    p1 = 0.5 * min(1, apl / ts.PEWNOSC_APLIKACJE)
    p2 = 0.3 * min(1, ogl / ts.PEWNOSC_OGLOSZENIA)
    p3 = 0.2 * syg / 6
    pew = ts.pewnosc(apl, ogl, syg)
    assert pew == tsr["ScoreConfidence"]
    tab = tabela_html(["Sygnał", "Wartość", "Na podstawie", "Punkty", "Waga", "Punkty × waga"], out, "data calc")
    return (f'<p>Przykład Logistyka, stan na 1 grudnia 2026 ({chip("SignalSnapshot")} 2). Wartości i punkty są w '
            f'{chip("SignalValue")}, wagi w {chip("ScoringWeight")}, wynik w {chip("TrustScore")} 1.</p>{tab}'
            f'<p><b>Pewność</b> = 0,5 × min(1; {apl} / {ts.PEWNOSC_APLIKACJE}) + 0,3 × min(1; {ogl} / '
            f'{ts.PEWNOSC_OGLOSZENIA}) + 0,2 × {syg} / 6 = {liczba(p1, 3)} + {liczba(p2, 3)} + {liczba(p3, 3)} = '
            f'<b>{liczba(pew, 2)}</b>. To co najmniej {liczba(ts.PROG_PUBLIKACJI)}, więc wynik pokazujemy. '
            f'{wynik_} mieści się w przedziale 40–69, więc odznaka to „Średnie zaufanie”.</p>')


def brak_sygnalu_html():
    wart = {r["SignalTypeKey"]: r["SignalNumericValue"] for r in wiersze("SignalValue") if r["SignalSnapshotKey"] == 3}
    wynik_, rozpis = ts.wynik(wart)
    suma_wag = sum(ts.WAGI[s] for s in wart)
    out = []
    for s, v, p, w, wk in rozpis:
        out.append([f"{s}", liczba(v), liczba(float(p), 2), f"{liczba(ts.WAGI[s])} / {liczba(suma_wag)} = "
                    f"{liczba(w, 4)}", liczba(wk, 2)])
    out.append(["6", '<span class="null">brak</span>', "–", "pominięty", "–"])
    tsr = wiersz("TrustScore", 2)
    tab = tabela_html(["Sygnał", "Wartość", "Punkty", "Waga po przeliczeniu", "Punkty × waga"], out, "data calc")
    return (f'<p>Agencja Kadry Przykład nie ma jeszcze daty wpisu do rejestru w naszych danych, więc sygnał 6 nie '
            f'ma wartości. Nie liczymy go jako zero – pomijamy go, a wagi pozostałych pięciu dzielimy przez ich sumę '
            f'({liczba(suma_wag)}), żeby znów dawały razem 1.</p>{tab}'
            f'<p>Wynik: <b>{wynik_}</b>. Pewność: <b>{liczba(tsr["ScoreConfidence"])}</b> (100 aplikacji, '
            f'9 ogłoszeń, 5 sygnałów) – mniej niż {liczba(ts.PROG_PUBLIKACJI)}, więc użytkownik widzi „za mało '
            f'danych”, a nie 78 ({chip("PublishedScore")} 2 ma stan „Za mało danych”).</p>')


def wszystkie_wyniki_html():
    firmy = {r["EmployerKey"]: r["OfficialName"] for r in wiersze("Employer", True)}
    stany = {r["SignalSnapshotKey"]: r for r in wiersze("SignalSnapshot", True)}
    pubs = wiersze("PublishedScore", True)
    out = []
    for r in sorted(wiersze("TrustScore", True), key=lambda r: r["TrustScoreKey"]):
        st = stany[r["SignalSnapshotKey"]]
        p = [x for x in pubs if x["TrustScoreKey"] == r["TrustScoreKey"]]
        pokaz = "; ".join(nazwa("PublicationStatus", x["PublicationStatusKey"]) for x in
                          sorted(p, key=lambda x: x["PublishedFrom"])) or "nie publikujemy (test metody)"
        meto = "wagi zespołu 1.0" if r["ScoringMethodKey"] == 1 else "model 0.9 (test)"
        out.append([r["TrustScoreKey"], ESC(firmy[st["EmployerKey"]]), ESC(data_pl(st["SnapshotDate"])), meto,
                    f"<b>{r['ScoreValue']}</b>", liczba(r["ScoreConfidence"], 2), r["ApplicationCountUsed"],
                    r["PostingCountUsed"], r["SignalCountUsed"], ESC(pokaz)])
    return tabela_html(["TS", "Firma", "Stan na", "Metoda", "Wynik", "Pewność", "Aplikacje", "Ogłoszenia",
                        "Sygnały", "Co widzi użytkownik"], out, "data")


SQL_SPRAWDZ = """SELECT ts.TrustScoreKey, e.OfficialName, ts.ScoringMethodKey,
       ts.ScoreValue AS saved,
       ROUND(SUM(sv.PointsValue * w.WeightValue) / SUM(w.WeightValue)) AS recomputed,
       COUNT(*) AS signals, ts.ScoreConfidence
FROM ORG08_TrustScore ts
JOIN ORG08_SignalSnapshot sn ON sn.SignalSnapshotKey = ts.SignalSnapshotKey
JOIN ORG03_Employer e        ON e.EmployerKey = sn.EmployerKey
JOIN ORG08_SignalValue sv    ON sv.SignalSnapshotKey = ts.SignalSnapshotKey
JOIN ORG08_ScoringWeight w   ON w.ScoringMethodKey = ts.ScoringMethodKey
                            AND w.SignalTypeKey = sv.SignalTypeKey
GROUP BY ts.TrustScoreKey, e.OfficialName, ts.ScoringMethodKey, ts.ScoreValue, ts.ScoreConfidence
ORDER BY ts.TrustScoreKey;"""


def sprawdz_wynik():
    """Ten sam rachunek co SQL_SPRAWDZ, ale w Pythonie – i sprawdzenie, że wychodzi zapisany wynik."""
    firmy = {r["EmployerKey"]: r["OfficialName"] for r in wiersze("Employer", True)}
    stany = {r["SignalSnapshotKey"]: r for r in wiersze("SignalSnapshot", True)}
    wagi = {(r["ScoringMethodKey"], r["SignalTypeKey"]): r["WeightValue"] for r in wiersze("ScoringWeight", True)}
    out = []
    for r in sorted(wiersze("TrustScore", True), key=lambda r: r["TrustScoreKey"]):
        sv = [v for v in wiersze("SignalValue", True) if v["SignalSnapshotKey"] == r["SignalSnapshotKey"]]
        lic = sum(v["PointsValue"] * wagi[(r["ScoringMethodKey"], v["SignalTypeKey"])] for v in sv)
        mian = sum(wagi[(r["ScoringMethodKey"], v["SignalTypeKey"])] for v in sv)
        policz = ts.zaokr(lic / mian)
        if policz != r["ScoreValue"] or len(sv) != r["SignalCountUsed"]:
            raise SystemExit(f"jak_to_dziala: TrustScore {r['TrustScoreKey']}: zapisany {r['ScoreValue']}, "
                             f"policzony {policz}")
        out.append([r["TrustScoreKey"], firmy[stany[r["SignalSnapshotKey"]]["EmployerKey"]], r["ScoringMethodKey"],
                    r["ScoreValue"], policz, len(sv), r["ScoreConfidence"]])
    return out


def wplyw_zgloszenia():
    """O ile zmienia się wynik Przykład Logistyka po jednym zgłoszeniu ciszy więcej (410 aplikacji)."""
    apl = wiersz("TrustScore", 1)["ApplicationCountUsed"]
    karta = wiersz("EmployerScoreCard", 1)
    cisza = karta["SilenceCount"]
    przed = cisza / apl * 100
    po = (cisza + 0.9) / apl * 100
    d_pkt = ts.SYGNALY[4][3](po) - ts.SYGNALY[4][3](przed)
    return cisza, apl, przed, po, d_pkt, d_pkt * ts.WAGI[4]


def trust_score_html():
    cisza, apl, przed, po, d_pkt, d_wyn = wplyw_zgloszenia()
    odznaki = tabela_html(["Odznaka", "Wynik od", "do", "Kiedy"],
                          [[ESC(r["BadgeLevelName"]), wartosc_html(r["MinScore"]), wartosc_html(r["MaxScore"]),
                            "pewność ≥ 0,6" if r["MinScore"] is not None else "pewność < 0,6 albo brak wyniku"]
                           for r in wiersze("BadgeLevel")], "data")
    sprawdz = sql_blok(SQL_SPRAWDZ, ["TRUSTSCOREKEY", "OFFICIALNAME", "SCORINGMETHODKEY", "SAVED", "RECOMPUTED",
                                     "SIGNALS", "SCORECONFIDENCE"], sprawdz_wynik(),
                       "<b>Każdy wynik da się sprawdzić w bazie</b>: punkty sygnałów razy wagi metody, podzielone "
                       "przez sumę wag (to samo przeliczenie wag przy brakującym sygnale):")
    kolejnosc = {19: 1, 20: 2, 22: 3, 17: 4}
    harmonogram = sorted((r for r in wiersze("JobSchedule", True) if r["SystemProgramKey"] in kolejnosc),
                         key=lambda r: kolejnosc[r["SystemProgramKey"]])
    harm = "".join(f"<li><code>{ESC(r['CronExpression'])}</code> – {ESC(r['ScheduleNote'])} "
                   f"({ESC(nazwa('SystemProgram', r['SystemProgramKey']))})</li>" for r in harmonogram)
    return f'''
<div class="steps5">
  <div><b>1</b><p>Dla firmy liczymy <b>6 sygnałów</b> z ostatnich 12 miesięcy – np. ile ogłoszeń wraca po przerwie
  i ile aplikacji kończy się ciszą.</p></div>
  <div><b>2</b><p>Każdą wartość zamieniamy na <b>punkty od 0 do 100</b> prostym wzorem. Wynik poza przedziałem
  ucinamy do 0 albo 100.</p></div>
  <div><b>3</b><p><b>Trust Score = suma punktów × wag.</b> Wagi sumują się do 1. Brakujący sygnał pomijamy, a wagi
  pozostałych przeliczamy.</p></div>
  <div><b>4</b><p>Liczymy <b>pewność</b> od 0 do 1: im więcej aplikacji, ogłoszeń i sygnałów, tym wyższa.</p></div>
  <div><b>5</b><p>Wynik pokazujemy tylko przy pewności <b>co najmniej 0,6</b>. Inaczej użytkownik widzi „za mało
  danych”. Odznaka wynika z przedziału wyniku.</p></div>
</div>
<h3 id="sygnaly">Sześć sygnałów</h3>
{sygnaly_html()}
<p class="note">Sygnały i wzory są w {chip("SignalType")}, wagi w {chip("ScoringWeight")} (metoda {chip("ScoringMethod",
 "1.0")}). Nowy sygnał to nowy wiersz w <code>SignalType</code> i nowa waga – bez zmiany tabel.</p>
<h3 id="przyklad">Przykład krok po kroku: Przykład Logistyka – wynik 41</h3>
{przyklad_e1_html()}
<h3 id="brak">Gdy brakuje sygnału: Kadry Przykład</h3>
{brak_sygnalu_html()}
<h3 id="pewnosc">Pewność i próg 0,6</h3>
<p>Pewność mówi, na ilu danych stoi wynik: <b>0,5 × min(1; aplikacje / 600) + 0,3 × min(1; ogłoszenia / 40) +
0,2 × sygnały / 6</b>. 600 aplikacji i 40 ogłoszeń dają pełną część za aplikacje i ogłoszenia. Próg 0,6 jest
ustawieniem w organizmie 10 ({chip("ParameterValue")}: „Próg pewności do publikacji wyniku”), więc można go zmienić
bez zmiany programu. Przykład z danych: Piekarnia Kłos ma wynik 100 (jedno ogłoszenie z widełkami, firma od 2009 roku),
ale pewność tylko 0,14 – nie ma ani jednej aplikacji. Pokazanie „100” byłoby mylące, więc użytkownik widzi „za mało
danych”.</p>
<h3 id="odznaka">Odznaka</h3>
{odznaki}
<h3 id="wszystkie">Wszystkie wyniki z przykładów</h3>
{wszystkie_wyniki_html()}
<p class="note">Przykład Logistyka w listopadzie miała wynik 47, ale pewność 0,57 (280 aplikacji, 18 ogłoszeń) – był
„za mało danych”. W grudniu doszło 130 aplikacji i 3 ogłoszenia: pewność 0,70, więc wynik 41 jest już pokazany.
Wynik 7 to test drugiej metody (wytrenowany model, inne wagi) na tych samych danych – nie publikujemy go.</p>
<h3 id="kiedy">Kiedy liczymy</h3>
<ul class="tight">{harm}
<li>Poza harmonogramem: gdy nową firmę połączymy z kontem na platformie, program dostaje zadanie „Przelicz sygnały
firmy” ({chip("TaskQueueItem")}) i liczy jej pierwszy wynik – tak dostała go Piekarnia Kłos 2 grudnia o 1:15.</li></ul>
<p>Karty firm i ogłoszeń ({chip("EmployerScoreCard")}, {chip("PostingCard")}) program przelicza co noc – z ostatniego
opublikowanego wyniku i bieżących liczb.</p>
<h3 id="co-nie">Co nie wchodzi do wyniku</h3>
<ul class="tight">
<li>Zgłoszenia, które nie przeszły sprawdzenia: każde zgłoszenie dostaje ocenę z wagą od 0 do 1
({chip("ReportVerdict")}). Odrzucone mają wagę 0, „do moderacji” nie liczą się, dopóki moderator nie zdecyduje.</li>
<li>Zgłoszenia z kont wyłączonych przez moderatora (fale fałszywych zgłoszeń, organizm 7).</li>
<li>Stare dane: sygnały biorą ostatnie 12 miesięcy.</li>
</ul>
<h3 id="jedno">Ile znaczy jedno zgłoszenie</h3>
<p>Przykład Logistyka ma {apl} aplikacji i {cisza} przyjętych zgłoszeń ciszy, czyli {liczba(przed, 2)} na 100
aplikacji. Jedno nowe zgłoszenie ciszy z wagą 0,9 daje {liczba(po, 2)} na 100: punkty sygnału 4 spadają o
{liczba(-d_pkt, 2)}, a wynik – o {liczba(-d_wyn, 2)} punktu. Pojedyncze zgłoszenie prawie nie zmienia wyniku; wynik
zmieniają dopiero dziesiątki zgłoszeń. Dlatego fala fałszywych zgłoszeń musi być duża, a takie fale wykrywamy
(część 4, sytuacja 6).</p>
<h3 id="sql-ts">Sprawdź w bazie</h3>
{sprawdz}
<h3 id="kalkulator">Kalkulator</h3>
<p>Zmień wartości sygnałów albo liczbę aplikacji i ogłoszeń – kalkulator liczy tym samym wzorem co program
(<code>narzedzia/trust_score.py</code>). Pole puste = brak sygnału.</p>
<div id="calc" class="calc"></div>'''


# ───────────── 4. przepływ danych ─────────────
def krok(tekst, wiersze_=(), lacza=()):
    return {"tekst": tekst, "wiersze": list(wiersze_), "lacza": list(lacza)}


def W(name, key, kolumny, akcja="nowy wiersz"):
    return (name, key, kolumny, akcja)


SCENARIUSZE = [
    {"id": "s-portal", "tytul": "Dodajemy nowy portal (justjoin.it)",
     "wstep": "Portal podpisuje z nami umowę i udostępnia API. Najpierw opisujemy portal i jego API (organizm 1), "
              "potem przychodzą pierwsze dane (organizm 2), z nich powstają konta firm i ogłoszenia.",
     "kroki": [
         krok("Dopisujemy platformę: nazwa, strona główna, data dodania.",
              [W("SourcePlatform", 3, ["SourcePlatformName", "MainHomePage", "AddedDate"])]),
         krok("Zapisujemy, jakiego rodzaju to serwis i pod jakimi adresami działa – po adresie nakładka rozpoznaje "
              "portal.",
              [W("PlatformClassification", 4, ["SourcePlatformKey", "PlatformTypeKey", "IsMainType"]),
               W("PlatformDomain", 5, ["SourcePlatformKey", "DomainName", "IsMainDomain", "IsCurrent"])],
              ["PlatformClassification.SourcePlatformKey → SourcePlatform",
               "PlatformDomain.SourcePlatformKey → SourcePlatform"]),
         krok("Umowa: najpierw negocjacje, od 1 grudnia umowa aktywna z umową powierzenia danych (RODO).",
              [W("PartnerAgreement", 7, ["SourcePlatformKey", "AgreementStatusKey", "SignedDate", "ValidFrom",
                                         "IsCurrent", "HasDataProcessingAgreement"])],
              ["PartnerAgreement.SourcePlatformKey → SourcePlatform"]),
         krok("Opisujemy API portalu: rodzaj, format danych, sposób logowania i kierunek (my pobieramy dane).",
              [W("PlatformAPI", 4, ["SourcePlatformKey", "APITypeKey", "DataFormatKey", "AuthMethodKey",
                                    "APIDirectionKey", "PlatformAPIName"])],
              ["PlatformAPI.SourcePlatformKey → SourcePlatform"]),
         krok("Wersja API i adres serwera produkcyjnego z limitem zapytań.",
              [W("APIVersion", 5, ["PlatformAPIKey", "VersionLabel", "IsInUse"]),
               W("APIEnvironment", 7, ["APIVersionKey", "EnvironmentTypeKey", "BaseURL", "RequestLimitPerMinute"])],
              ["APIVersion.PlatformAPIKey → PlatformAPI", "APIEnvironment.APIVersionKey → APIVersion"]),
         krok("Endpoint z ofertami i pola w jego odpowiedzi. Każde pole wiążemy z naszym polem – np. "
              "<code>employment.salary_from</code> to u nas „Wynagrodzenie od”.",
              [W("APIEndpoint", 8, ["APIVersionKey", "HTTPMethodKey", "DataSubjectKey", "EndpointPath"]),
               W("EndpointData", 20, ["EndpointResponseKey", "DataName", "DataPath", "FieldDataTypeKey"]),
               W("FieldMapping", 11, ["EndpointDataKey", "CanonicalFieldKey"])],
              ["APIEndpoint.APIVersionKey → APIVersion", "EndpointData.EndpointResponseKey → EndpointResponse → "
               "APIEndpoint", "FieldMapping.EndpointDataKey → EndpointData"]),
         krok("1 grudnia o 6:00 pierwsza dostawa: 230 rekordów, 229 przyjętych. Każdy rekord zapisujemy w surowej "
              "postaci – można do niego wrócić.",
              [W("DataDelivery", 11, ["APIEndpointKey", "APIEnvironmentKey", "StartedAt", "RecordsReceived",
                                      "RecordsAccepted"]),
               W("RawRecord", 9, ["DataDeliveryKey", "ExternalRecordId", "RecordPayload"])],
              ["DataDelivery.APIEndpointKey → APIEndpoint", "RawRecord.DataDeliveryKey → DataDelivery"]),
         krok("Z rekordów powstaje konto firmy na platformie i ogłoszenie. Program rozpoznaje firmę po NIP i wpisuje "
              "ją do konta – od tej chwili wiadomo, że to DataNest S.A.",
              [W("EmployerAccount", 5, ["SourcePlatformKey", "EmployerKey", "ExternalAccountId", "FirstSeenAt"]),
               W("AccountEmployerLink", 5, ["EmployerAccountKey", "EmployerKey", "MatchMethodKey",
                                            "MatchConfidence"]),
               W("JobPosting", 6, ["EmployerAccountKey", "PostingTitle", "PublishedDate", "RawRecordKey"])],
              ["EmployerAccount.SourcePlatformKey → SourcePlatform", "EmployerAccount.EmployerKey → Employer",
               "JobPosting.EmployerAccountKey → EmployerAccount", "JobPosting.RawRecordKey → RawRecord"]),
         krok("W nocy program przelicza karty: ogłoszenie ma kartę, a karta firmy liczy już 2 platformy "
              "(justjoin.it i pracuj.pl).",
              [W("PostingCard", 6, ["JobPostingKey", "EmployerKey", "SourcePlatformKey", "BadgeLevelKey"],
                 "nowy wiersz (co noc)"),
               W("EmployerScoreCard", 3, ["DisplayName", "PlatformCount", "TrustScoreValue", "BadgeLevelKey"],
                 "zmiana (co noc)")],
              ["PostingCard.JobPostingKey → JobPosting", "EmployerScoreCard.EmployerKey → Employer"]),
     ]},
    {"id": "s-konto", "tytul": "Nowy użytkownik zakłada konto i loguje się",
     "wstep": "Katarzyna Wójcik instaluje nakładkę i zakłada konto. Zapisujemy jej dane, zgody i każde logowanie.",
     "kroki": [
         krok("Konto: imię, nazwisko, e-mail (to także login) i skrót hasła – samego hasła nie zapisujemy. "
              "Ten sam e-mail może być tylko raz.",
              [W("AppUser", 6, ["FirstName", "LastName", "Email", "PhoneNumber", "PasswordHash", "CreatedAt",
                                "IsActive"])]),
         krok("Akceptuje regulamin i zgadza się na przypomnienia e-mailem. Zapisujemy, którą wersję treści zgody "
              "widziała – gdy treść się zmieni, wiadomo, na co się zgodziła.",
              [W("Consent", 1, ["AppUserKey", "ConsentTextVersionKey", "IsGranted", "DecidedAt"]),
               W("Consent", 2, ["AppUserKey", "ConsentTextVersionKey", "IsGranted", "DecidedAt"])],
              ["Consent.AppUserKey → AppUser", "Consent.ConsentTextVersionKey → ConsentTextVersion → ConsentType"]),
         krok("Dostaje rolę „Użytkownik nakładki”. Ta sama tabela kont obsługuje też personel i przedstawicieli firm – "
              "różnią się rolą.",
              [W("UserRole", 7, ["AppUserKey", "RoleKey", "ValidFrom", "IsCurrent"])],
              ["UserRole.AppUserKey → AppUser", "UserRole.RoleKey → Role"]),
         krok("Logowanie to sesja. Zamiast adresu IP zapisujemy skrót przeglądarki i adresu.",
              [W("UserSession", 5, ["AppUserKey", "StartedAt", "EndedAt", "IsSuccessful", "ClientHash"])],
              ["UserSession.AppUserKey → AppUser"]),
     ]},
    {"id": "s-karta", "tytul": "Użytkownik ogląda ogłoszenie i widzi kartę firmy",
     "wstep": "Katarzyna otwiera na pracuj.pl ogłoszenie „Magazynier/ka – praca od zaraz”. Nakładka wysyła adres "
              "strony i numer ogłoszenia, a baza odpowiada kartą ogłoszenia i kartą firmy (część 2).",
     "kroki": [
         krok("Po adresie strony baza znajduje platformę, a po numerze ogłoszenia w tej platformie – ogłoszenie.",
              [W("PlatformDomain", 1, ["SourcePlatformKey", "DomainName"], "odczyt"),
               W("JobPosting", 1, ["EmployerAccountKey", "ExternalPostingId", "PostingTitle"], "odczyt")],
              ["PlatformDomain.SourcePlatformKey → SourcePlatform",
               "JobPosting.EmployerAccountKey → EmployerAccount → SourcePlatform"]),
         krok("Karta ogłoszenia: ile razy publikowano stanowisko i co stało się z aplikacjami z nakładki.",
              [W("PostingCard", 1, ["JobPostingKey", "EmployerKey", "PublicationCount", "DaysVisible",
                                    "TrackedApplicationCount", "SilenceCount", "BadgeLevelKey"], "odczyt")],
              ["PostingCard.JobPostingKey → JobPosting", "PostingCard.EmployerKey → Employer"]),
         krok("Karta firmy – jeden wiersz ze wszystkim, co pokazujemy.",
              [W("EmployerScoreCard", 1, ["DisplayName", "TrustScoreValue", "ScoreConfidence", "BadgeLevelKey",
                                          "RegistryStatusKey", "TrackedApplicationCount", "SilenceCount"], "odczyt")],
              ["EmployerScoreCard.EmployerKey → Employer", "EmployerScoreCard.BadgeLevelKey → BadgeLevel"]),
         krok("Powody wyniku: aktualna publikacja wskazuje wynik, a do wyniku należą powody.",
              [W("PublishedScore", 1, ["EmployerKey", "TrustScoreKey", "PublicationStatusKey", "IsCurrent"], "odczyt"),
               W("ScoreReason", 1, ["TrustScoreKey", "SignalTypeKey", "ReasonRank", "ReasonText"], "odczyt")],
              ["PublishedScore.TrustScoreKey → TrustScore", "ScoreReason.TrustScoreKey → TrustScore"]),
         krok("Nakładka liczy wyświetlenia odznaki – raz dziennie zbiorczo, bez zapisywania, kto oglądał.",
              [W("BadgeViewDaily", 1, ["JobPostingKey", "BadgeLevelKey", "ViewDate", "ViewCount",
                                       "DetailsClickCount"], "zmiana (licznik dnia)")],
              ["BadgeViewDaily.JobPostingKey → JobPosting"]),
     ]},
    {"id": "s-aplikacja", "tytul": "Aplikacja, przypomnienie po 30 dniach i odpowiedź użytkownika",
     "wstep": "Katarzyna wysyła CV i zaznacza w nakładce „wysłałam CV”. Po 30 dniach pytamy, czy firma "
              "odpowiedziała. Jej odpowiedź to zgłoszenie wyniku, które – po sprawdzeniu – wpływa na Trust Score.",
     "kroki": [
         krok("4 listopada 18:20: powstaje aplikacja i od razu plan przypomnienia: dzień aplikacji + 30 dni (liczba "
              "dni jest w ustawieniach), godzina 10:00.",
              [W("Application", 1, ["AppUserKey", "JobPostingKey", "ApplicationSourceKey", "AppliedAt"]),
               W("ParameterValue", 1, ["SystemParameterKey", "NumericValue", "IsCurrent"], "odczyt"),
               W("Reminder", 1, ["ApplicationKey", "ReminderNumber", "PlannedAt"])],
              ["Application.AppUserKey → AppUser", "Application.JobPostingKey → JobPosting",
               "Reminder.ApplicationKey → Application"]),
         krok("Wieczorem pracuj.pl przysyła log aplikacji. Platforma nie podaje e-maila, tylko jego skrót – "
              "porównujemy go ze skrótem e-maila Katarzyny. Zgadza się, więc aplikacja jest potwierdzona.",
              [W("RawRecord", 4, ["DataDeliveryKey", "ExternalRecordId", "RecordPayload"], "odczyt"),
               W("Application", 1, ["PlatformConfirmedAt", "DataDeliveryKey"], "zmiana")],
              ["Application.DataDeliveryKey → DataDelivery", "RawRecord.DataDeliveryKey → DataDelivery"]),
         krok("Platforma podaje też stany rekrutacji: 6 listopada firma wyświetliła aplikację. Potem nic.",
              [W("ApplicationStatusChange", 2, ["ApplicationKey", "ApplicationStatusKey", "ChangedAt", "IsCurrent"])],
              ["ApplicationStatusChange.ApplicationKey → Application"]),
         krok("4 grudnia o 10:00 program wysyłający przypomnienia (codziennie o 10:00) wysyła e-mail: „Czy firma "
              "odpowiedziała?”.",
              [W("Reminder", 1, ["PlannedAt", "SentAt", "ReminderChannelKey"], "zmiana")]),
         krok("5 grudnia Katarzyna odpowiada: brak odpowiedzi (cisza), etap „po wysłaniu CV”. To zgłoszenie wyniku – "
              "wskazuje aplikację i przypomnienie; liczba dni od aplikacji zapisuje się sama.",
              [W("RecruitmentReport", 1, ["ApplicationKey", "ReportOutcomeKey", "RecruitmentStageKey",
                                          "ReportChannelKey", "ReminderKey", "DaysSinceApplication"]),
               W("Reminder", 1, ["ReminderStatusKey", "AnsweredAt"], "zmiana")],
              ["RecruitmentReport.ApplicationKey → Application", "RecruitmentReport.ReminderKey → Reminder"]),
         krok("Zgłoszenie przechodzi 4 sprawdzenia (człowiek czy bot, dowód aplikacji, urządzenie, fala zgłoszeń) i "
              "dostaje ocenę „Przyjęte” z wagą 0,9.",
              [W("ReportCheck", 2, ["RecruitmentReportKey", "CheckTypeKey", "CheckResultKey", "CheckDetails"]),
               W("ReportVerdict", 1, ["RecruitmentReportKey", "VerdictDecisionKey", "ReportWeight", "IsCurrent"])],
              ["ReportCheck.RecruitmentReportKey → RecruitmentReport",
               "ReportVerdict.RecruitmentReportKey → RecruitmentReport"]),
         krok("Wpływ na Trust Score: przy najbliższym liczeniu (1 stycznia) zgłoszenie wejdzie do sygnału 4 "
              "„Zgłoszenia ciszy na 100 aplikacji” z wagą 0,9. Wynik zmieni się o ułamek punktu (część 3, „Ile znaczy "
              "jedno zgłoszenie”), a karta firmy już następnej nocy pokaże o jedno zgłoszenie ciszy więcej."),
     ]},
    {"id": "s-liczenie", "tytul": "Comiesięczne liczenie Trust Score (1 grudnia)",
     "wstep": "Pierwszego dnia miesiąca programy liczą sygnały, wynik i publikują go. Każde przeliczenie to nowe "
              "wiersze – stare zostają, więc widać historię.",
     "kroki": [
         krok("2:00 – stan firmy na dzień i 6 wartości sygnałów, każda z punktami.",
              [W("SignalSnapshot", 2, ["EmployerKey", "SnapshotDate"]),
               W("SignalValue", 4, ["SignalSnapshotKey", "SignalTypeKey", "SignalNumericValue", "BasedOnCount",
                                    "PointsValue"])],
              ["SignalValue.SignalSnapshotKey → SignalSnapshot", "SignalValue.SignalTypeKey → SignalType"]),
         krok("3:00 – wynik metodą 1.0: suma punktów × wag = 41, pewność 0,70; 3 powody.",
              [W("TrustScore", 1, ["SignalSnapshotKey", "ScoringMethodKey", "ScoreValue", "ScoreConfidence",
                                   "ApplicationCountUsed", "PostingCountUsed", "SignalCountUsed"]),
               W("ScoreReason", 2, ["TrustScoreKey", "SignalTypeKey", "ReasonRank", "ReasonText"])],
              ["TrustScore.SignalSnapshotKey → SignalSnapshot", "TrustScore.ScoringMethodKey → ScoringMethod",
               "ScoreReason.TrustScoreKey → TrustScore"]),
         krok("3:05 – publikacja: pewność ≥ 0,6, więc stan „Opublikowany”. Kadry Przykład (pewność 0,32) dostaje "
              "stan „Za mało danych”.",
              [W("PublishedScore", 1, ["EmployerKey", "TrustScoreKey", "PublicationStatusKey", "PublishedFrom",
                                       "IsCurrent"]),
               W("PublishedScore", 2, ["EmployerKey", "TrustScoreKey", "PublicationStatusKey", "IsCurrent"])],
              ["PublishedScore.TrustScoreKey → TrustScore", "PublishedScore.EmployerKey → Employer"]),
         krok("Co noc o 2:00 – karta firmy bierze wynik z aktualnej publikacji i bieżące liczby.",
              [W("EmployerScoreCard", 1, ["PublishedScoreKey", "TrustScoreValue", "ScoreConfidence",
                                          "BadgeLevelKey", "CardUpdatedAt"], "zmiana (co noc)")],
              ["EmployerScoreCard.PublishedScoreKey → PublishedScore"]),
     ]},
    {"id": "s-fala", "tytul": "Fala fałszywych zgłoszeń",
     "wstep": "8 grudnia wieczorem ktoś zakłada 12 kont i z każdego zgłasza „cisza” o ogłoszeniu Przykład Logistyka, "
              "żeby obniżyć jej wynik. Sprawdzenia i moderator to zatrzymują – wynik się nie zmienia.",
     "kroki": [
         krok("19:54–22:28: 12 nowych kont, każde od razu zaznacza aplikację i zgłasza ciszę (0 dni od aplikacji).",
              [W("AppUser", 8, ["FirstName", "LastName", "Email", "CreatedAt"]),
               W("RecruitmentReport", 2, ["ApplicationKey", "ReportOutcomeKey", "ReportedAt",
                                          "DaysSinceApplication"])],
              ["Application.AppUserKey → AppUser", "RecruitmentReport.ApplicationKey → Application"]),
         krok("Sprawdzenia: platforma nie potwierdziła żadnej aplikacji, wszystkie zgłoszenia z jednego urządzenia. "
              "Ocena: „Do moderacji” – takie zgłoszenie jeszcze się nie liczy.",
              [W("ReportCheck", 6, ["RecruitmentReportKey", "CheckTypeKey", "CheckResultKey", "CheckDetails"]),
               W("ReportVerdict", 2, ["RecruitmentReportKey", "VerdictDecisionKey", "ReportWeight", "IsCurrent"])],
              ["ReportCheck.RecruitmentReportKey → RecruitmentReport"]),
         krok("23:05 – program wykrywający fale podnosi alert i otwiera sprawę dla moderatora; teczkę sprawy "
              "przygotowuje AI.",
              [W("AbuseAlert", 1, ["EmployerKey", "AlertTypeKey", "WindowStart", "WindowEnd", "ReportCount"]),
               W("ModerationCase", 2, ["AbuseAlertKey", "OpenedAt", "DueDate"]),
               W("CaseFile", 1, ["ModerationCaseKey", "CaseSummary"])],
              ["AlertReport.AbuseAlertKey → AbuseAlert (12 wierszy: które zgłoszenia)",
               "ModerationCase.AbuseAlertKey → AbuseAlert"]),
         krok("9 grudnia 9:30 – moderatorka Anna Nowak potwierdza nadużycie: zgłoszenia odrzucone (waga 0), konta "
              "wyłączone, wszystko w dzienniku audytu.",
              [W("ModeratorDecision", 1, ["ModerationCaseKey", "DecisionTypeKey", "AppUserKey", "DecidedAt"]),
               W("ReportVerdict", 3, ["RecruitmentReportKey", "VerdictDecisionKey", "ReportWeight", "AppUserKey"]),
               W("AppUser", 8, ["IsActive", "DeactivatedAt"], "zmiana"),
               W("AuditEntry", 2, ["OccurredAt", "UserSessionKey", "AuditedObjectTypeKey", "ChangeDescription"])],
              ["ModeratorDecision.ModerationCaseKey → ModerationCase", "AuditEntry.UserSessionKey → UserSession"]),
         krok("Druga, odwrotna fala jest w danych do ściągawek: 5 grudnia 4 nowe konta zgłaszają „zatrudnienie” w "
              "firmie Transport Kowalczyk. Jej pierwszy wynik (6 grudnia) dostaje stan „Wstrzymany do decyzji "
              "moderatora”, a po odrzuceniu fali – „Za mało danych”.",
              [W("PublishedScore", 4, ["EmployerKey", "TrustScoreKey", "PublicationStatusKey", "PublishedFrom",
                                       "PublishedTo"]),
               W("PublishedScore", 5, ["EmployerKey", "TrustScoreKey", "PublicationStatusKey", "PublishedFrom"])]),
     ]},
    {"id": "s-odwolanie", "tytul": "Firma odwołuje się od wyniku",
     "wstep": "Ewa Kowalska z Przykład Logistyka uważa, że część „powtórek” to ogłoszenia z innego magazynu.",
     "kroki": [
         krok("Ewa ma konto w tej samej tabeli kont co użytkownicy nakładki; jest przedstawicielką firmy "
              "(sprawdzoną 10 grudnia).",
              [W("EmployerRepresentative", 1, ["AppUserKey", "EmployerKey", "ValidFrom", "VerifiedAt"])],
              ["EmployerRepresentative.AppUserKey → AppUser", "EmployerRepresentative.EmployerKey → Employer"]),
         krok("Odwołanie dotyczy konkretnej publikacji wyniku; dołącza plik.",
              [W("Appeal", 1, ["PublishedScoreKey", "EmployerRepresentativeKey", "AppealReasonKey", "AppealText"]),
               W("AppealAttachment", 1, ["AppealKey", "FileName", "FileSizeKB"])],
              ["Appeal.PublishedScoreKey → PublishedScore",
               "Appeal.EmployerRepresentativeKey → EmployerRepresentative"]),
         krok("Sprawa dla moderatora z terminem 14 dni, teczka i prowadząca.",
              [W("ModerationCase", 1, ["AppealKey", "OpenedAt", "DueDate"]),
               W("CaseAssignment", 2, ["ModerationCaseKey", "AppUserKey", "AssignedAt", "IsCurrent"])],
              ["ModerationCase.AppealKey → Appeal", "CaseAssignment.AppUserKey → AppUser"]),
         krok("Decyzja: „Uznano częściowo” – dwie publikacje dotyczyły innego magazynu, liczba powtórek zostanie "
              "przeliczona przy najbliższym liczeniu.",
              [W("ModeratorDecision", 2, ["ModerationCaseKey", "DecisionTypeKey", "AppUserKey", "Justification"])],
              ["ModeratorDecision.ModerationCaseKey → ModerationCase"]),
     ]},
    {"id": "s-rodo", "tytul": "Wniosek RODO: „pokażcie, co o mnie macie”",
     "wstep": "Skoro zapisujemy imię, nazwisko i e-mail, musimy obsłużyć wnioski RODO. Katarzyna prosi o kopię "
              "danych (art. 15).",
     "kroki": [
         krok("Wniosek z terminem miesiąca i stanem „Przyjęty”.",
              [W("PrivacyRequest", 1, ["PrivacyRequestTypeKey", "AppUserKey", "ReceivedAt", "DueDate"]),
               W("PrivacyRequestStatusChange", 1, ["PrivacyRequestKey", "PrivacyRequestStatusKey", "ChangedAt"])],
              ["PrivacyRequest.AppUserKey → AppUser"]),
         krok("Zakres: których kategorii danych dotyczy (aplikacje, zgody).",
              [W("PrivacyRequestScope", 1, ["PrivacyRequestKey", "DataCategoryKey"]),
               W("PrivacyRequestScope", 2, ["PrivacyRequestKey", "DataCategoryKey"])],
              ["PrivacyRequestScope.PrivacyRequestKey → PrivacyRequest",
               "PrivacyRequestScope.DataCategoryKey → DataCategory"]),
         krok("Programy-właściciele danych dostają zadania w kolejce i zapisują, co zrobiły.",
              [W("TaskQueueItem", 3, ["TaskTypeKey", "AssignedProgramKey", "TaskStatusKey", "ReferenceKey"]),
               W("PrivacyAction", 1, ["PrivacyRequestScopeKey", "PrivacyActionTypeKey", "TaskQueueItemKey",
                                      "AffectedRowCount"])],
              ["PrivacyAction.PrivacyRequestScopeKey → PrivacyRequestScope",
               "PrivacyAction.TaskQueueItemKey → TaskQueueItem"]),
         krok("15 grudnia – wniosek zrealizowany; wydanie kopii danych jest w dzienniku audytu.",
              [W("PrivacyRequestStatusChange", 2, ["PrivacyRequestStatusKey", "AppUserKey", "ChangedAt",
                                                   "IsCurrent"]),
               W("AuditEntry", 5, ["OccurredAt", "AuditActionTypeKey", "AuditedObjectTypeKey", "ObjectKey",
                                   "ChangeDescription"])]),
     ]},
]


def scenariusz_html(i, s):
    kroki = []
    for j, k in enumerate(s["kroki"], 1):
        karty = "".join(wiersz_html(n, key, kol, akcja) for n, key, kol, akcja in k["wiersze"])
        lacza = ""
        if k["lacza"]:
            lacza = '<ul class="links">' + "".join(f"<li><code>{ESC(x)}</code></li>" for x in k["lacza"]) + "</ul>"
        kroki.append(f'<li><p>{k["tekst"]}</p>{lacza}<div class="rows">{karty}</div></li>')
    tabele = []
    for k in s["kroki"]:
        for n, *_ in k["wiersze"]:
            if n not in tabele:
                tabele.append(n)
    sciezka = " ".join(chip(n, n) for n in tabele)
    return (f'<article class="scn" id="{s["id"]}"><h3><span class="nr">{i}</span> {ESC(s["tytul"])}</h3>'
            f'<p>{s["wstep"]}</p><p class="path"><b>Tabele po kolei:</b> {sciezka}</p>'
            f'<ol class="steps">{"".join(kroki)}</ol></article>')


def przeplyw_html():
    spis = "".join(f'<li><a href="#{s["id"]}">{ESC(s["tytul"])}</a></li>' for s in SCENARIUSZE)
    return (f'<p>Osiem sytuacji, krok po kroku. Przy każdym kroku są prawdziwe wiersze z przykładowych danych (te '
            f'same, które są w <code>sql/organizmy/przyklady_danych.sql</code> i w ściągawkach) i klucze obce, które '
            f'łączą nowy wiersz z poprzednimi. Kolor ramki = organizm.</p><ol class="toc2">{spis}</ol>'
            + "".join(scenariusz_html(i, s) for i, s in enumerate(SCENARIUSZE, 1)))


# ───────────── strona ─────────────
CSS = r"""
:root {
  --bg: #f3f5f8; --surface: #ffffff; --ink: #16202c; --muted: #586476; --line: #d5dbe4; --soft: #eef1f5;
  --accent: #2461c8; --hi: #1b8655; --mid: #b7791f; --lo: #c53030; --na: #6b7280;
  --box: #ffffff; --row: #1b1f26; --type: #6a7282; --edge: #4b5260; --far: #98a2b3; --blk: #f1f3f6;
  --code-bg: #f6f8fa;
  --font-display: "Archivo", "Segoe UI", system-ui, sans-serif;
  --font-body: "IBM Plex Sans", "Segoe UI", system-ui, sans-serif;
  --font-mono: "IBM Plex Mono", ui-monospace, SFMono-Regular, Menlo, Consolas, monospace;
}
@media (prefers-color-scheme: dark) {
  :root:not([data-theme="light"]) {
    --bg: #0f141b; --surface: #161d26; --ink: #e5eaf1; --muted: #9ca8b8; --line: #2c3644; --soft: #1c2430;
    --accent: #74a4f6; --hi: #4fc48c; --mid: #e6b450; --lo: #ff8a8a; --na: #9ca3af;
    --box: #1b222c; --row: #e6e9ef; --type: #9aa3b2; --edge: #aab2bf; --far: #5e6a7b; --blk: #1b2129;
    --code-bg: #111821; color-scheme: dark;
  }
}
:root[data-theme="dark"] {
  --bg: #0f141b; --surface: #161d26; --ink: #e5eaf1; --muted: #9ca8b8; --line: #2c3644; --soft: #1c2430;
  --accent: #74a4f6; --hi: #4fc48c; --mid: #e6b450; --lo: #ff8a8a; --na: #9ca3af;
  --box: #1b222c; --row: #e6e9ef; --type: #9aa3b2; --edge: #aab2bf; --far: #5e6a7b; --blk: #1b2129;
  --code-bg: #111821; color-scheme: dark;
}
* { box-sizing: border-box; }
html { scroll-behavior: smooth; scroll-padding-top: 64px; }
body { margin: 0; background: var(--bg); color: var(--ink); font: 15px/1.55 var(--font-body); }
a { color: var(--accent); }
code { font-family: var(--font-mono); font-size: .86em; background: var(--code-bg); padding: 1px 4px; border-radius: 4px; }
h1, h2, h3, h4 { font-family: var(--font-display); line-height: 1.2; }
.topbar { position: sticky; top: 0; z-index: 10; background: color-mix(in srgb, var(--surface) 92%, transparent);
  backdrop-filter: blur(6px); border-bottom: 1px solid var(--line); }
.topbar-in { max-width: 1240px; margin: 0 auto; padding: 8px 16px; display: flex; gap: 12px; align-items: center;
  flex-wrap: wrap; }
.brand { font: 700 15px var(--font-display); color: var(--ink); text-decoration: none; margin-right: 6px; }
.pills { display: flex; gap: 6px; flex-wrap: wrap; }
.pill { font-size: 13px; padding: 4px 10px; border: 1px solid var(--line); border-radius: 999px; color: var(--ink);
  text-decoration: none; background: var(--surface); }
.pill:hover, .pill:focus-visible { border-color: var(--accent); color: var(--accent); }
.wrap { max-width: 1240px; margin: 0 auto; padding: 16px; }
.hero { padding: 28px 0 8px; }
.hero h1 { font-size: clamp(26px, 4vw, 38px); margin: 0 0 10px; }
.hero p { max-width: 900px; color: var(--muted); font-size: 16px; margin: 0 0 10px; }
.sec { background: var(--surface); border: 1px solid var(--line); border-radius: 12px; padding: 20px 22px 24px;
  margin: 22px 0; }
.sec > h2 { font-size: 24px; margin: 0 0 8px; display: flex; gap: 10px; align-items: center; }
.nr { display: inline-grid; place-items: center; min-width: 30px; height: 30px; border-radius: 8px;
  background: var(--accent); color: #fff; font: 700 15px var(--font-display); padding: 0 6px; }
.lead { color: var(--muted); max-width: 940px; margin-top: 0; }
.sec h3 { font-size: 18px; margin: 26px 0 8px; }
.note { color: var(--muted); font-size: 14px; }
.tight { margin: 6px 0 10px; padding-left: 22px; }
.tight li { margin: 3px 0; }
/* diagram */
.mv-tools { display: flex; gap: 8px; align-items: center; flex-wrap: wrap; margin: 6px 0 8px; font-size: 13px;
  color: var(--muted); }
.mv-tools button { font: 13px var(--font-body); padding: 5px 10px; border-radius: 8px; border: 1px solid var(--line);
  background: var(--surface); color: var(--ink); cursor: pointer; }
.mv-tools button[aria-pressed="true"] { border-color: var(--accent); color: var(--accent); }
.mv-scroll { overflow: auto; border: 1px solid var(--line); border-radius: 10px; background: var(--bg);
  max-height: 78vh; }
.mv-scroll.fit { max-height: none; }
.mv-scroll.fit svg { width: 100%; height: auto; }
svg.mv { display: block; font-family: var(--font-body); }
.tbl .t-box { fill: var(--box); stroke: var(--org); stroke-width: 1.6; }
.tbl .t-hdr { fill: var(--org); }
.tbl .t-title { fill: #fff; font: 700 12.5px var(--font-mono); }
.tbl .t-sub { fill: #fff; font: 500 11px var(--font-body); opacity: .92; }
.tbl .t-row { fill: var(--row); font: 11px var(--font-mono); }
.tbl .t-row.fk tspan:last-child { fill: var(--org); font-weight: 600; }
.tbl .t-mk { fill: #b4232b; font-weight: 700; }
.tbl .t-rq { fill: var(--type); }
.tbl .t-ty { fill: var(--type); }
.tbl:hover .t-box, .tbl:focus .t-box, .tbl.hl .t-box { stroke-width: 3; }
.tbl:focus { outline: none; }
.blk .b-box { fill: var(--blk); stroke: var(--far); stroke-dasharray: 6 4; stroke-width: 1.4; }
.blk .b-stripe { fill: var(--org); }
.blk .b-title { fill: var(--ink); font: 700 12.5px var(--font-body); }
.blk .b-count { fill: var(--muted); font: 11px var(--font-body); }
.blk .b-desc { fill: var(--muted); font: 11px var(--font-body); }
.blk .b-tab { fill: var(--type); font: 10px var(--font-mono); }
.edge .e-line { stroke: var(--edge); stroke-width: 1.4; fill: none; }
.edge.opt .e-line { stroke-dasharray: 5 4; }
.edge .e-foot, .edge .e-head { stroke: var(--edge); stroke-width: 1.4; fill: none; }
.edge .e-head { fill: var(--edge); }
.edge.far .e-line { stroke: var(--far); stroke-dasharray: 2 5; stroke-width: 1.6; }
.edge .e-dot { fill: var(--far); }
.edge.hl .e-line, .edge.hl .e-foot { stroke: var(--accent); stroke-width: 2.6; }
.edge.hl .e-head { fill: var(--accent); stroke: var(--accent); }
.e-lab { font: 600 10.5px var(--font-body); fill: var(--muted); paint-order: stroke; stroke: var(--bg);
  stroke-width: 4px; stroke-linejoin: round; }
.e-lab.hl { fill: var(--accent); }
.legend { display: flex; flex-wrap: wrap; gap: 6px 16px; margin: 10px 0 0; padding: 0; list-style: none;
  font-size: 13px; color: var(--muted); }
.legend li { display: flex; align-items: center; gap: 6px; }
.sw { width: 12px; height: 12px; border-radius: 3px; display: inline-block; background: var(--org); }
/* tabele danych */
.tw { overflow-x: auto; margin: 8px 0 14px; }
table.data { border-collapse: collapse; width: 100%; font-size: 13.5px; }
table.data th, table.data td { border: 1px solid var(--line); padding: 6px 8px; text-align: left; vertical-align: top; }
table.data th { background: var(--soft); font-weight: 600; }
table.data caption { text-align: left; font-weight: 600; padding: 4px 0; }
table.res td, table.res th { font-family: var(--font-mono); font-size: 12px; white-space: nowrap; }
table.calc td:nth-child(n+2) { white-space: nowrap; }
table.matrix td { white-space: nowrap; }
.acc { font-family: var(--font-mono); font-size: 12px; background: var(--soft); border-radius: 4px; padding: 1px 5px; }
.null { color: var(--muted); font-style: italic; }
.lab { color: var(--muted); }
.chip { display: inline-block; font: 600 12px var(--font-mono); color: var(--org); border: 1px solid var(--org);
  border-left-width: 4px; border-radius: 5px; padding: 0 5px; text-decoration: none; background: var(--surface);
  white-space: nowrap; margin: 1px 0; }
.chip:hover { background: var(--soft); }
/* karta nakładki */
.mocks { display: grid; grid-template-columns: repeat(auto-fit, minmax(330px, 1fr)); gap: 18px; margin: 12px 0; }
.ov { border: 1px solid var(--line); border-radius: 14px; background: var(--surface);
  box-shadow: 0 6px 24px rgba(20, 30, 50, .10); overflow: hidden; font-size: 14px; }
.ov sup { color: var(--accent); font-weight: 700; margin-left: 2px; }
.ov-top { display: flex; justify-content: space-between; gap: 8px; padding: 8px 14px; background: var(--ink);
  color: var(--bg); font-size: 12px; }
.ov-logo { font: 700 13px var(--font-display); }
.ov-firm { display: flex; justify-content: space-between; gap: 12px; padding: 12px 14px 4px; align-items: flex-start; }
.ov-firm h3 { margin: 0 0 4px; font-size: 17px; }
.ov-reg { margin: 0; color: var(--muted); font-size: 13px; }
.ov-score { text-align: center; border-radius: 12px; padding: 6px 12px; color: #fff; min-width: 96px; flex: none; }
.ov-score b { font: 700 30px var(--font-display); display: block; line-height: 1.1; }
.ov-score span { font-size: 11px; }
.ov-score.hi { background: var(--hi); } .ov-score.mid { background: var(--mid); } .ov-score.lo { background: var(--lo); }
.ov-score.na { background: var(--na); }
.ov-badge { display: inline-block; margin-right: 8px; padding: 2px 10px; border-radius: 999px; font-size: 12.5px;
  font-weight: 600; border: 1px solid currentColor; }
.ov-meta { margin: 4px 14px 0; color: var(--muted); font-size: 13px; }
.ov-badge.hi { color: var(--hi); } .ov-badge.mid { color: var(--mid); } .ov-badge.lo { color: var(--lo); }
.ov-conf, .ov-why { margin: 6px 14px 0; color: var(--muted); font-size: 13px; }
.ov-sec { padding: 8px 14px 2px; border-top: 1px dashed var(--line); margin-top: 8px; }
.ov-sec h4 { margin: 0 0 4px; font: 600 13px var(--font-body); }
.ov-sec p, .ov-sec ol { margin: 0 0 6px; font-size: 13.5px; }
.ov-sec ol { padding-left: 20px; }
.ov-post { background: var(--soft); }
.ov-src { padding: 8px 14px; font-size: 12px; color: var(--muted); border-top: 1px solid var(--line); }
/* SQL */
.sqlbox { border-left: 3px solid var(--accent); padding: 2px 0 2px 14px; margin: 14px 0 18px; }
pre.sql { background: var(--code-bg); border: 1px solid var(--line); border-radius: 8px; padding: 10px 12px;
  overflow-x: auto; font: 12.5px/1.5 var(--font-mono); margin: 6px 0; }
pre.sql code { background: none; padding: 0; font-size: inherit; }
.res-h { margin: 6px 0 0; font-size: 13px; color: var(--muted); }
/* Trust Score */
.steps5 { display: grid; grid-template-columns: repeat(auto-fit, minmax(190px, 1fr)); gap: 10px; margin: 10px 0 6px; }
.steps5 > div { border: 1px solid var(--line); border-radius: 10px; padding: 10px 12px; background: var(--soft); }
.steps5 > div > b:first-child { display: inline-grid; place-items: center; width: 26px; height: 26px; border-radius: 50%;
  background: var(--accent); color: #fff; font-family: var(--font-display); }
.steps5 p { margin: 6px 0 0; font-size: 14px; }
.calc { border: 1px solid var(--line); border-radius: 12px; padding: 14px; background: var(--soft); }
.calc .presets { display: flex; flex-wrap: wrap; gap: 6px; margin-bottom: 10px; }
.calc button { font: 13px var(--font-body); padding: 5px 10px; border-radius: 8px; border: 1px solid var(--line);
  background: var(--surface); color: var(--ink); cursor: pointer; }
.calc button:hover { border-color: var(--accent); }
.calc table { border-collapse: collapse; width: 100%; font-size: 13.5px; background: var(--surface); }
.calc th, .calc td { border: 1px solid var(--line); padding: 5px 8px; text-align: left; }
.calc input { width: 96px; font: 13px var(--font-mono); padding: 3px 6px; border: 1px solid var(--line);
  border-radius: 6px; background: var(--surface); color: var(--ink); }
.calc .counts { display: flex; gap: 16px; flex-wrap: wrap; margin: 10px 0; font-size: 14px; }
.calc .out { display: flex; gap: 14px; flex-wrap: wrap; align-items: center; margin-top: 12px; font-size: 15px; }
.calc .big { font: 700 28px var(--font-display); }
.pillbadge { padding: 3px 12px; border-radius: 999px; color: #fff; font-weight: 600; font-size: 13px; }
/* przepływ */
.toc2 { columns: 2 280px; margin: 8px 0 4px; }
.scn { border-top: 1px solid var(--line); margin-top: 22px; padding-top: 6px; }
.scn h3 { display: flex; gap: 10px; align-items: center; }
.path { font-size: 13px; line-height: 1.9; }
ol.steps { padding-left: 22px; }
ol.steps > li { margin: 12px 0 16px; }
ol.steps > li > p { margin: 0 0 6px; }
.links { margin: 0 0 6px; padding-left: 18px; font-size: 12.5px; color: var(--muted); }
.rows { display: grid; grid-template-columns: repeat(auto-fill, minmax(290px, 1fr)); gap: 10px; }
.cards2 { display: grid; grid-template-columns: repeat(auto-fit, minmax(290px, 1fr)); gap: 10px; margin: 10px 0; }
.row-card { border: 1px solid var(--line); border-top: 4px solid var(--org); border-radius: 8px; background: var(--surface);
  font-size: 12.5px; overflow: hidden; }
.rc-h { padding: 6px 9px; background: var(--soft); display: flex; flex-wrap: wrap; gap: 4px 8px; align-items: baseline; }
.rc-h b { font-family: var(--font-mono); font-size: 12px; color: var(--org); }
.rc-k { font-family: var(--font-mono); font-size: 11.5px; color: var(--muted); }
.rc-a { font-size: 11px; color: var(--muted); border: 1px solid var(--line); border-radius: 999px; padding: 0 7px; }
.src { font-size: 10.5px; color: var(--muted); border: 1px dashed var(--line); border-radius: 999px; padding: 0 6px; }
.rc-b { padding: 6px 9px 8px; }
.kv { display: grid; grid-template-columns: minmax(120px, 42%) 1fr; gap: 8px; padding: 2px 0;
  border-bottom: 1px dotted var(--line); }
.kv:last-child { border-bottom: 0; }
.kv .k { font-family: var(--font-mono); font-size: 11.5px; color: var(--muted); overflow-wrap: anywhere; }
.kv .v { overflow-wrap: anywhere; }
.kv.fk .v { font-family: var(--font-mono); font-size: 12px; }
footer { color: var(--muted); font-size: 13px; padding: 20px 16px 40px; text-align: center; }
@media (max-width: 640px) {
  .sec { padding: 14px 14px 18px; border-radius: 10px; }
  .kv { grid-template-columns: 1fr; gap: 0; }
}
@media print {
  .topbar, .mv-tools, #calc { display: none; }
  .sec { break-inside: auto; border: 0; }
  .mv-scroll { max-height: none; overflow: visible; }
}
"""

JS = r"""
(() => {
  // podświetlenie linii przy najechaniu na tabelę
  const svg = document.querySelector('svg.mv');
  if (svg) {
    const on = (name, v) => {
      svg.querySelectorAll(`[data-from="${name}"], [data-to="${name}"]`).forEach(e => e.classList.toggle('hl', v));
    };
    svg.querySelectorAll('.tbl, .blk').forEach(g => {
      const n = g.dataset.t;
      g.addEventListener('mouseenter', () => on(n, true));
      g.addEventListener('mouseleave', () => on(n, false));
      g.addEventListener('focus', () => on(n, true));
      g.addEventListener('blur', () => on(n, false));
    });
  }
  const fit = document.getElementById('fit');
  if (fit) fit.addEventListener('click', () => {
    const sc = document.querySelector('.mv-scroll');
    const v = !sc.classList.contains('fit');
    sc.classList.toggle('fit', v);
    fit.setAttribute('aria-pressed', String(v));
    fit.textContent = v ? 'Pokaż w 100%' : 'Dopasuj do szerokości';
  });
  // kalkulator Trust Score – ten sam wzór co narzedzia/trust_score.py
  const D = JSON.parse(document.getElementById('ts-data').textContent);
  const F = {1: v => 100 - 2 * v, 2: v => 100 - 25 * (v - 1), 3: v => 25 * v, 4: v => 100 - v, 5: v => v,
             6: v => v / 3650 * 100};
  const zaokr = (x, n = 0) => { const m = Math.pow(10, n); return Math.floor(x * m + 0.5) / m; };
  const fmt = (x, n) => (n === undefined ? String(x) : x.toFixed(n)).replace('.', ',');
  const el = document.getElementById('calc');
  if (!el) return;
  let h = '<div class="presets"><span>Przykłady:</span>';
  D.presets.forEach((p, i) => { h += `<button type="button" data-p="${i}">${p.name}</button>`; });
  h += '</div><div class="tw"><table><thead><tr><th>Sygnał</th><th>Wartość</th><th>Punkty</th><th>Waga</th>' +
       '<th>Punkty × waga</th></tr></thead><tbody>';
  D.signals.forEach(s => {
    h += `<tr><td>${s.k}. ${s.name}<br><small><code>${s.formula}</code></small></td>` +
         `<td><input type="text" inputmode="decimal" data-s="${s.k}" aria-label="${s.name}"></td>` +
         `<td data-o="p${s.k}"></td><td data-o="w${s.k}"></td><td data-o="c${s.k}"></td></tr>`;
  });
  h += '</tbody></table></div><div class="counts"><label>Aplikacje użytkowników: <input type="text" ' +
       'inputmode="numeric" id="c-apl"></label><label>Ogłoszenia: <input type="text" inputmode="numeric" ' +
       'id="c-ogl"></label></div><div class="out" aria-live="polite"></div>';
  el.innerHTML = h;
  const num = s => { const v = parseFloat(String(s).replace(',', '.')); return isNaN(v) ? null : v; };
  function licz() {
    const vals = {};
    D.signals.forEach(s => { vals[s.k] = num(el.querySelector(`input[data-s="${s.k}"]`).value); });
    const dost = D.signals.filter(s => vals[s.k] !== null);
    const sw = dost.reduce((a, s) => a + s.w, 0);
    let suma = 0;
    D.signals.forEach(s => {
      const v = vals[s.k];
      const cell = k => el.querySelector(`[data-o="${k}${s.k}"]`);
      if (v === null) { cell('p').textContent = '–'; cell('w').textContent = 'pominięty'; cell('c').textContent = '–'; return; }
      const p = zaokr(Math.min(100, Math.max(0, F[s.k](v))), 2);
      const w = s.w / sw;
      suma += p * w;
      cell('p').textContent = fmt(p, 2); cell('w').textContent = fmt(w, 4); cell('c').textContent = fmt(p * w, 2);
    });
    const apl = num(document.getElementById('c-apl').value) || 0;
    const ogl = num(document.getElementById('c-ogl').value) || 0;
    const out = el.querySelector('.out');
    if (!dost.length) { out.textContent = 'Wpisz co najmniej jeden sygnał.'; return; }
    const wynik = zaokr(suma);
    const pew = zaokr(0.5 * Math.min(1, apl / D.apl) + 0.3 * Math.min(1, ogl / D.ogl) + 0.2 * dost.length / 6, 2);
    let odz = D.badges.find(b => pew >= D.prog && wynik >= b.min && wynik <= b.max);
    const nazwa = odz ? odz.name : D.na;
    const kolor = odz ? odz.color : 'var(--na)';
    out.innerHTML = `<span>Trust Score: <span class="big">${wynik}</span></span>` +
      `<span>Pewność: <b>${fmt(pew, 2)}</b> (próg ${fmt(D.prog)})</span>` +
      `<span class="pillbadge" style="background:${kolor}">${nazwa}</span>` +
      (pew < D.prog ? '<span>Użytkownik widzi „za mało danych” zamiast wyniku.</span>' : '');
  }
  function ustaw(p) {
    D.signals.forEach(s => {
      const v = p.values[s.k];
      el.querySelector(`input[data-s="${s.k}"]`).value = v === null || v === undefined ? '' : fmt(v);
    });
    document.getElementById('c-apl').value = p.apl;
    document.getElementById('c-ogl').value = p.ogl;
    licz();
  }
  el.addEventListener('input', licz);
  el.querySelectorAll('[data-p]').forEach(b => b.addEventListener('click', () => ustaw(D.presets[+b.dataset.p])));
  ustaw(D.presets[0]);
})();
"""


def dane_kalkulatora():
    stany = {r["SignalSnapshotKey"]: r for r in wiersze("SignalSnapshot", True)}
    firmy = {r["EmployerKey"]: r["OfficialName"] for r in wiersze("Employer", True)}
    presets = []
    for tk in (1, 6, 2, 3, 4, 5):
        r = wiersz("TrustScore", tk)
        st = stany[r["SignalSnapshotKey"]]
        vals = {v["SignalTypeKey"]: v["SignalNumericValue"] for v in wiersze("SignalValue", True)
                if v["SignalSnapshotKey"] == st["SignalSnapshotKey"]}
        krotka = re.sub(r" (sp\. z o\.o\.|S\.A\.|s\.c\.|Jan Kowalczyk)$", "", firmy[st["EmployerKey"]])
        presets.append({"name": f'{krotka} ({data_pl(st["SnapshotDate"])[:-5]})',
                        "values": {k: vals.get(k) for k in ts.SYGNALY}, "apl": r["ApplicationCountUsed"],
                        "ogl": r["PostingCountUsed"], "expect": [r["ScoreValue"], r["ScoreConfidence"]]})
    kolory = {1: "var(--hi)", 2: "var(--mid)", 3: "var(--lo)"}
    return {"signals": [{"k": k, "name": n, "w": w, "formula": f} for k, (n, w, f, _) in ts.SYGNALY.items()],
            "presets": presets, "apl": ts.PEWNOSC_APLIKACJE, "ogl": ts.PEWNOSC_OGLOSZENIA, "prog": ts.PROG_PUBLIKACJI,
            "badges": [{"name": n, "min": lo, "max": hi, "color": kolory[k]} for k, n, lo, hi in ts.ODZNAKI],
            "na": nazwa("BadgeLevel", ts.ZA_MALO_DANYCH)}


def legenda_html():
    org = "".join(f'<li><span class="sw" style="--org:{ORG_KOLOR[i]}"></span>{i}. {ESC(ORG_NAZWA[i])}</li>'
                  for i in sorted(ORG_NAZWA))
    return (f'<ul class="legend"><li><b>P</b> klucz główny, <b>F</b> klucz obcy, <b>U</b> unikalny, <b>*</b> '
            f'wymagane</li><li>linia ciągła z „kurzą łapką”: wiele wierszy → jeden (grot przy tabeli, na którą '
            f'wskazuje klucz)</li><li>linia przerywana: klucz może być pusty</li><li>szary blok i kropkowana linia: '
            f'reszta modelu, schowana</li><li>„→ Tabela” bez linii: klucz do słownika albo tabeli w bloku</li>'
            f'</ul><ul class="legend">{org}</ul>')


def strona():
    svg, edges, boxes = widok_glowny_svg()
    n_glowne, n_blok = len(GLOWNE), len(T) - len(GLOWNE)
    widok = (f'<p>Na diagramie są tylko tabele, z którymi styka się użytkownik nakładki: jego konto, aplikacje, '
             f'przypomnienia i zgłoszenia, ogłoszenie, <b>firma</b>, <b>platforma</b> i karta firmy z Trust Score – '
             f'{n_glowne} z {len(T)} tabel. Pozostałe {n_blok} tabel zebraliśmy w szare bloki na brzegach: '
             f'technika połączeń z platformami (organizm 1) i liczenie Trust Score są najdalej, na dole. Pełne '
             f'diagramy każdego organizmu są na stronie <a href="organizmy.html">organizmów</a>.</p>'
             f'<div class="mv-tools"><button type="button" id="fit" aria-pressed="false">Dopasuj do szerokości'
             f'</button><span>Najedź na tabelę, żeby podświetlić jej połączenia.</span></div>'
             f'<div class="mv-scroll">{svg}</div>{legenda_html()}'
             f'<h3 id="firma-platforma">Firma i platforma</h3>{firmy_platformy_html()}'
             f'<h3 id="o-firmie">Co zapisujemy o firmie</h3>{co_o_firmie_html()}'
             f'<h3 id="polaczenia">Wszystkie połączenia na diagramie</h3>{polaczenia_html(edges)}')
    sekcje = [
        sekcja("widok", 1, "Widok główny bazy", widok),
        sekcja("co-widzi", 2, "Co widzi użytkownik nakładki", co_widzi_html()),
        sekcja("trust-score", 3, "Jak liczymy Trust Score", trust_score_html(),
               "Trust Score to liczba od 0 do 100: im wyższa, tym bardziej firma zachowuje się jak uczciwy "
               "pracodawca – nie publikuje w kółko tych samych ogłoszeń, odpowiada na aplikacje, podaje widełki."),
        sekcja("przeplyw", 4, "Jak płyną dane", przeplyw_html()),
    ]
    nav = "".join(f'<a class="pill" href="#{i}">{t}</a>' for i, t in (
        ("widok", "1. Widok główny"), ("co-widzi", "2. Co widzi użytkownik"), ("trust-score", "3. Trust Score"),
        ("przeplyw", "4. Przepływ danych")))
    dane = json.dumps(dane_kalkulatora(), ensure_ascii=False)
    return f'''<!doctype html>
<html lang="pl">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<title>Jak to działa – Ghost-Job Scanner</title>
<meta name="description" content="Baza Ghost-Job Scanner od strony użytkownika nakładki: widok główny tabel, karta firmy, wyliczanie Trust Score krok po kroku i przepływ danych w ośmiu sytuacjach.">
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Archivo:wght@600;700&family=IBM+Plex+Mono:wght@400;500;600&family=IBM+Plex+Sans:wght@400;500;600&display=swap">
<style>
/* Strona generowana przez narzedzia/gen_jak_to_dziala.py – nie edytuj web/jak_to_dziala.html ręcznie. */
{CSS}
</style>
</head>
<body>
<header class="topbar"><div class="topbar-in"><a class="brand" href="#top">Ghost-Job Scanner – jak to działa</a>
<nav class="pills" aria-label="Części strony">{nav}<a class="pill" href="organizmy.html">Organizmy tabel →</a>
<a class="pill" href="index.html">Mapa programów →</a></nav></div></header>
<main class="wrap" id="top">
<div class="hero">
<h1>Jak działa baza – od strony użytkownika nakładki</h1>
<p>Ghost-Job Scanner to nakładka na portale z ogłoszeniami o pracę. Osoba szukająca pracy zakłada w niej konto (imię,
nazwisko, e-mail). Przy każdym ogłoszeniu widzi kartę firmy: <b>Trust Score</b> od 0 do 100, odznakę zaufania i to,
co stało się z aplikacjami innych osób – czy firma odpowiada, czy milczy, czy ogłoszenie wraca w kółko.</p>
<p>Ta strona pokazuje bazę z tej perspektywy: najpierw najważniejsze tabele na jednym diagramie, potem kartę firmy,
potem dokładny sposób liczenia Trust Score i na końcu – jak dane płyną przez tabele w ośmiu typowych sytuacjach.
Wszystkie liczby pochodzą z przykładowych danych, które są w bazie testowej.</p>
</div>
{"".join(sekcje)}
</main>
<footer>Strona wygenerowana z modelu (<code>narzedzia/organizmy.py</code>), przykładów i wzoru
(<code>narzedzia/trust_score.py</code>) przez <code>narzedzia/gen_jak_to_dziala.py</code>. Ta sama treść w skrócie:
<code>docs/04-jak-to-dziala.md</code>.</footer>
<script type="application/json" id="ts-data">{dane}</script>
<script>{JS}</script>
</body>
</html>
'''


# ───────────── wersja Markdown (GitHub pokazuje diagram Mermaid) ─────────────
def md_tabela(naglowki, wiersze_):
    def c(x):
        return re.sub(r"<[^>]+>", "", str(x)).replace("|", "\\|").replace("\n", " ")
    out = ["| " + " | ".join(naglowki) + " |", "|" + "---|" * len(naglowki)]
    out += ["| " + " | ".join(c(x) for x in w) + " |" for w in wiersze_]
    return "\n".join(out)


def md_typ(t):
    return re.sub(r"\(.*\)", "", t)


def mermaid():
    out = ["```mermaid", "erDiagram"]
    for name in GLOWNE:
        for _, c in T[name]["fks"]:
            if c["ref"] in GLOWNE:
                lab = ETYKIETY.get((name, c["ref"]), c["name"])
                rel = "}o--o|" if c["null"] else "}o--||"
                out.append(f'    {name} {rel} {c["ref"]} : "{lab}"')
    for name in GLOWNE:
        out.append(f"    {name} {{")
        for c in T[name]["columns"]:
            klucz = " PK" if c.get("pk") else (" FK" if "ref" in c else "")
            out.append(f"        {md_typ(c['type'])} {c['name']}{klucz}")
        out.append("    }")
    out.append("```")
    return "\n".join(out)


def markdown():
    wart = {r["SignalTypeKey"]: r for r in wiersze("SignalValue") if r["SignalSnapshotKey"] == 2}
    nazwy = {r["SignalTypeKey"]: r["SignalTypeName"] for r in wiersze("SignalType")}
    st = {r["SignalTypeKey"]: r for r in wiersze("SignalType")}
    wynik_, rozpis = ts.wynik({k: v["SignalNumericValue"] for k, v in wart.items()})
    przyklad = md_tabela(["Sygnał", "Wartość", "Na podstawie", "Punkty", "Waga", "Punkty × waga"],
                         [[f"{s}. {nazwy[s]}", liczba(v), wart[s]["BasedOnCount"] or "–", liczba(float(p), 2),
                           liczba(w), liczba(wk, 2)] for s, v, p, w, wk in rozpis]
                         + [["**Razem**", "", "", "", "1", f"**{liczba(sum(r[4] for r in rozpis), 2)} → {wynik_}**"]])
    sygn = md_tabela(["Nr", "Sygnał", "Jak liczymy", "Punkty", "Waga"],
                     [[k, st[k]["SignalTypeName"], st[k]["SignalDescription"], f"`{st[k]['PointsFormula']}`",
                       liczba(ts.WAGI[k])] for k in sorted(st)])
    wyniki = md_tabela(["TS", "Firma", "Metoda", "Wynik", "Pewność", "Aplikacje", "Ogłoszenia", "Sygnały"],
                       [[r[0], r[1], r[2], r[3], liczba(r[6]), "", "", r[5]] for r in sprawdz_wynik()])
    wyniki = md_tabela(["TS", "Firma", "Metoda", "Zapisany wynik", "Policzony w SQL", "Sygnały", "Pewność"],
                       [[r[0], r[1], r[2], r[3], r[4], r[5], liczba(r[6])] for r in sprawdz_wynik()])
    scen = []
    for i, s in enumerate(SCENARIUSZE, 1):
        scen.append(f"### 4.{i}. {s['tytul']}\n\n{re.sub(r'<[^>]+>', '', s['wstep'])}\n")
        for j, k in enumerate(s["kroki"], 1):
            tab = ", ".join(f"`{T[n]['sql']}` {key} ({a})" for n, key, _, a in k["wiersze"])
            lacz = "; ".join(f"`{x}`" for x in k["lacza"])
            scen.append(f"{j}. {re.sub(r'<[^>]+>', '', k['tekst'])}"
                        + (f"  \n   Wiersze: {tab}." if tab else "") + (f"  \n   Połączenia: {lacz}." if lacz else ""))
        scen.append("")
    karty = md_tabela(["Firma", "Trust Score", "Odznaka", "Pewność", "Status w rejestrze", "Platformy",
                       "Aplikacje", "Odpowiedzi %", "Cisza", "Zatrudnienia"],
                      [[w[0], w[1] if w[1] is not None else "—", w[2], liczba(w[3]), w[4], w[5], w[6],
                        liczba(w[7]), w[8], w[9]] for w in wynik_karty()])
    plat = md_tabela(["Firma", "Konta na platformach"], wynik_platformy())
    return f"""# Jak działa baza – od strony użytkownika nakładki

> Wygenerowane przez `narzedzia/gen_jak_to_dziala.py` (nie edytuj ręcznie). Pełna wersja z kartą firmy, kalkulatorem
> i wierszami z przykładów: [`web/jak_to_dziala.html`](../web/jak_to_dziala.html).

Ghost-Job Scanner to nakładka na portale z ogłoszeniami o pracę. Osoba szukająca pracy zakłada w niej konto
(imię, nazwisko, e-mail) i przy każdym ogłoszeniu widzi kartę firmy: Trust Score od 0 do 100, odznakę zaufania
i to, co stało się z aplikacjami innych osób.

## 1. Widok główny bazy

Tylko {len(GLOWNE)} z {len(T)} tabel – te, z którymi styka się użytkownik nakładki. Firma (`Employer`) łączy się
z platformą (`SourcePlatform`) przez konto firmy na platformie (`EmployerAccount`: `SourcePlatformKey` +
`EmployerKey`). Reszta modelu (technika API w organizmie 1, liczenie Trust Score, moderacja, RODO, zaplecze) jest
na stronie organizmów.

{mermaid()}

Firmy z przykładów i ich konta na platformach:

{plat}

## 2. Co widzi użytkownik

Karta firmy to jeden wiersz tabeli zbiorczej `ORG08_EmployerScoreCard` (przeliczanej co noc):

```sql
{SQL_KARTY}
```

{karty}

## 3. Jak liczymy Trust Score

1. Dla firmy liczymy 6 sygnałów z ostatnich 12 miesięcy (`SignalValue`).
2. Każdą wartość zamieniamy na punkty od 0 do 100 wzorem z `SignalType.PointsFormula` (poza przedziałem – ucinamy).
3. Trust Score = suma punktów × wag (`ScoringWeight`, razem 1). Brakujący sygnał pomijamy, a wagi pozostałych
   dzielimy przez ich sumę.
4. Pewność = 0,5 × min(1; aplikacje / 600) + 0,3 × min(1; ogłoszenia / 40) + 0,2 × sygnały / 6.
5. Wynik pokazujemy tylko przy pewności ≥ 0,6 (ustawienie w organizmie 10); inaczej – „za mało danych”.
   Odznaka: 70–100 wysokie, 40–69 średnie, 0–39 niskie zaufanie.

{sygn}

Przykład: Przykład Logistyka, 1 grudnia 2026 – wynik {wynik_}, pewność {liczba(wiersz("TrustScore", 1)["ScoreConfidence"])}:

{przyklad}

Wszystkie wyniki z przykładów, policzone jeszcze raz w SQL z punktów i wag:

```sql
{SQL_SPRAWDZ}
```

{wyniki}

## 4. Jak płyną dane

{chr(10).join(scen)}
"""


GRUPY_DBML = [
    ("uzytkownik_nakladki", "Użytkownik nakładki: konto, zgody, logowania, aplikacje, przypomnienia, zgłoszenia",
     ["AppUser", "UserSession", "Consent", "Application", "Reminder", "RecruitmentReport"], ORG_KOLOR[6]),
    ("ogloszenie_firma_platforma", "Ogłoszenie, firma i platforma – firma łączy się z platformą przez konto firmy",
     ["JobPosting", "EmployerAccount", "Employer", "SourcePlatform"], ORG_KOLOR[3]),
    ("co_widzi_uzytkownik", "Co widzi użytkownik: karty (tabele zbiorcze), odznaka i Trust Score",
     ["PostingCard", "EmployerScoreCard", "BadgeLevel", "PublishedScore", "TrustScore"], ORG_KOLOR[8]),
]


def dbml_widok():
    """Widok główny jako DBML: 15 tabel, ich klucze obce i notatka o tym, co jest schowane."""
    assert sorted(n for _, _, ns, _ in GRUPY_DBML for n in ns) == sorted(GLOWNE)
    poza = set(GLOWNE)
    body, groups = [], []
    for gid, tytul, nazwy, kolor in GRUPY_DBML:
        body += [g.dbml_table(T[n], kolor=ORG_KOLOR[T[n]["org"]], poza=poza) for n in nazwy]
        groups += ([f"TableGroup {gid} [color: {kolor}, note: {g.dbml_text(tytul)}] {{"]
                   + [f"  {T[n]['sql']}" for n in nazwy] + ["}", ""])
    refs = g.dbml_refs([n for _, _, ns, _ in GRUPY_DBML for n in ns], poza, T)
    schowane = "; ".join(f"{b[1]} ({len(b[3])} tabel)" for b in BLOKI)
    notatka = (f"Widok główny: {len(GLOWNE)} z {len(T)} tabel – to, co dotyczy użytkownika nakładki, firmy i "
               f"platformy. Firma (ORG03_Employer) łączy się z platformą (ORG01_SourcePlatform) przez konto firmy na "
               f"platformie (ORG02_EmployerAccount). Schowane, z pełnym opisem w wszystkie_organizmy.dbml i na stronie "
               f"web/organizmy.html: {schowane}.")
    head = ["// Widok główny Ghost-Job Scanner – najważniejsze tabele. Wklej na https://dbdiagram.io.",
            "// Kolor nagłówka = organizm. Pełny model: wszystkie_organizmy.dbml. Wygenerowane przez "
            "narzedzia/gen_jak_to_dziala.py.", ""]
    note = ["Note schowane_tabele {", "  " + g.dbml_text(notatka), "}", ""]
    return "\n".join(head + ["\n\n".join(body), ""] + groups + note + refs) + "\n"


def main():
    page = strona()
    with open(OUT_HTML, "w", encoding="utf-8") as f:
        f.write(page)
    with open(OUT_MD, "w", encoding="utf-8") as f:
        f.write(markdown())
    with open(OUT_DBML, "w", encoding="utf-8") as f:
        f.write(dbml_widok())
    for o in OSTRZEZENIA:
        print("UWAGA:", o)
    print(f"zapisano web/jak_to_dziala.html ({len(page) // 1024} KB), docs/04-jak-to-dziala.md i "
          f"sql/organizmy/dbdiagram/00_widok_glowny.dbml")


if __name__ == "__main__":
    main()
