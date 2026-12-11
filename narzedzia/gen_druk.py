"""Ściągawki do druku: każdy organizm na 2 stronach A4 (obustronnie), tabele z przykładowymi danymi.

Dane: przyklady.py (te ze strony) + przyklady_druk.py (dużo więcej wierszy, ta sama historia).
Każda tabela ma wszystkie kolumny i wszystkie przykładowe wiersze. Tabela z innego organizmu albo z drugiej strony
jest szarą ramką z tymi wierszami, na które wskazują klucze obce z tej strony. Kolor wiersza = firma, której dotyczy
wiersz (w organizmie 1 – platforma).

Kroki: pomiar tabel w przeglądarce (Playwright) → podział na strony (jak najmniej kluczy między stronami) →
ułożenie w rzędy (żadna linia przez tabelę, krótkie linie) → HTML → PDF → sprawdzenie w przeglądarce.

Użycie: python narzedzia/gen_druk.py [numer organizmu ...]   (--sql: tylko przyklady_do_druku.sql, bez kartek;
        --plan N: tylko plan kartek organizmu N; --rysuj: wszystkie kartki z zapisanych planów, bez planowania)
Wynik: druk/organizm_NN_A4.pdf, druk/wszystkie_organizmy_A4.pdf, sql/organizmy/przyklady_do_druku.sql
"""
import html
import json
import math
import os
import random
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
import gen_organizmy as g  # noqa: E402
from przyklady_druk import DODATKOWE  # noqa: E402

OUT = os.path.join(ROOT, "druk")
TMP = os.path.join(tempfile.gettempdir(), "gen_druk")
ESC = html.escape

# ───────────── dane: przykłady ze strony + dodatkowe ─────────────
_rows_strony = g.example_rows


def wszystkie_wiersze(t):
    base = [tuple(r) for r in _rows_strony(t) if len(r) == len(t["columns"])]
    return base + [tuple(r) for r in DODATKOWE.get(t["name"], [])]


g.example_rows = wszystkie_wiersze  # podpisy kluczy obcych (row_label) widzą też nowe wiersze

# ───────────── strona A4 ─────────────
PAGE_W, PAGE_H = 210, 297
X0, X1 = 5, 205          # obszar na tabele
Y0, Y1 = 24, 292
GAP_X, GAP_Y = 5, 7      # najmniejsze odstępy między tabelami
MAX_W = 97               # najszersza tabela (mm) – dwie mieszczą się obok siebie
PAD = 1.2                # linia nie może przejść bliżej niż tyle od obcej tabeli

# kolor wiersza = firma (w organizmie 1 – platforma): mocne pastele, czarny tekst dobrze widać
KOLORY = ["#a9cdfb", "#ffc28f", "#a3e4b0", "#f7aed6", "#cbb8fb", "#ffe270", "#98e0ea", "#f0b89c"]
# kolor organizmu: nagłówek i ramka tabeli, nagłówki kolumn, linie; ten sam na wszystkich kartkach
ORG_KOLOR = {1: "#1565c0", 2: "#00897b", 3: "#6a1b9a", 4: "#c62828", 5: "#e65100", 6: "#2e7d32", 7: "#ad1457",
             8: "#8d6e00", 9: "#5d4037", 10: "#37474f"}


def jasny(hex_, t=0.86):
    """Kolor wymieszany z białym (t = udział bieli)."""
    r, g_, b = (int(hex_[i:i + 2], 16) for i in (1, 3, 5))
    return "#%02x%02x%02x" % tuple(round(c + (255 - c) * t) for c in (r, g_, b))


def wartosc(v):
    if v is None:
        return None
    if isinstance(v, float):
        return f"{v:.4f}".rstrip("0").rstrip(".").replace(".", ",")
    s = str(v)
    return s if len(s) <= 64 else s[:62].rstrip() + "…"


class Organizm:
    def __init__(self, o, tables):
        self.o, self.T = o, tables
        self.own = list(o["own"])
        self.edges = []          # (dziecko, kolumna, rodzic) – tylko w obrębie organizmu i do tabel z zewnątrz
        for n in self.own:
            for _, c in tables[n]["fks"]:
                if c["ref"] != n:
                    self.edges.append((n, c["name"], c["ref"], bool(c["null"])))
        self.rodzice_zewn = sorted({e[2] for e in self.edges if e[2] not in self.own})
        self.kolor = self._kolory()

    # ── kolor wiersza: firma (albo platforma w organizmie 1) ──
    def _kolory(self):
        T = self.T
        rows = {n: wszystkie_wiersze(T[n]) for n in T}
        idx = {n: {r[0]: r for r in rows[n]} for n in T}
        link = {}
        for r in rows["AccountEmployerLink"]:
            cols = [c["name"] for c in T["AccountEmployerLink"]["columns"]]
            d = dict(zip(cols, r))
            if d["IsActive"] == 1:
                link[d["EmployerAccountKey"]] = d["EmployerKey"]
        root = "SourcePlatform" if self.o["id"] == 1 else "Employer"
        memo = {}

        def find(n, key, depth=0):
            if (n, key) in memo:
                return memo[(n, key)]
            res = None
            if n == root:
                res = key
            elif root == "Employer" and n == "EmployerAccount":
                res = link.get(key)
            elif depth < 9 and key in idx[n]:
                r = idx[n][key]
                for c, v in zip(T[n]["columns"], r):
                    if "ref" in c and v is not None and c["ref"] != n:
                        res = find(c["ref"], v, depth + 1)
                        if res:
                            break
            memo[(n, key)] = res
            return res
        self.root, self.find, self.rows = root, find, rows
        return {}

    def nazwa_korzenia(self, key):
        r = next((r for r in self.rows[self.root] if r[0] == key), None)
        return str(r[1]) if r else str(key)

    # ── HTML jednej tabeli ──
    def ramka(self, n, strona=None, p=None):
        """Pełna tabela. p = podział na strony (None przy pierwszym pomiarze)."""
        t = self.T[n]
        cols = t["columns"]
        uniq = {c for _, cs in t["uqs"] for c in cs if len(cs) == 1}
        head = []
        for c in cols:
            mk = "PK" if c.get("pk") else ("FK" if "ref" in c else "")
            if c["name"] in uniq:
                mk += "U"
            opt = "" if c.get("pk") or not c["null"] else "?"
            ref, styl = "", ""
            if "ref" in c and c["ref"] != n:
                r = c["ref"]
                if r not in self.own:   # kolumna z kluczem do innego organizmu – w kolorze tamtego organizmu
                    org_r = self.T[r]["org"]
                    ref = f'<i class="ref">→ {ESC(self.T[r]["sql"])} (organizm {org_r})</i>'
                    styl = f' class="ext" style="background:{ORG_KOLOR[org_r]}"'
                elif p is not None and p[r] != p[n]:
                    ref = f'<i class="ref">→ {ESC(self.T[r]["sql"])}, strona {p[r] + 1}</i>'
            head.append(f'<th{styl}><b>{mk}</b>{ESC(c["name"])}{opt}<span>{ESC(g.disp_type(c["type"]))}</span>{ref}</th>')
        body = []
        for r in self.rows[n]:
            cells = []
            for c, v in zip(cols, r):
                w = wartosc(v)
                ext = "ref" in c and c["ref"] not in self.own
                kl = " ext" if ext else ""
                st = f' style="border-left:.6mm solid {ORG_KOLOR[self.T[c["ref"]]["org"]]}"' if ext else ""
                if w is None:
                    cells.append(f'<td class="nul{kl}"{st}>–</td>')
                elif c.get("pk"):
                    cells.append(f'<td class="pk">{ESC(w)}</td>')
                elif "ref" in c:
                    lab = g.row_label(self.T, c["ref"], v)
                    cells.append(f'<td class="fk{kl}"{st}><b>{v}</b>{f" <i>{ESC(lab)}</i>" if lab else ""}</td>')
                else:
                    cells.append(f"<td>{ESC(w)}</td>")
            body.append(f"<tr{self._cls(n, r)}>{''.join(cells)}</tr>")
        szac = f'{t["rows_est"]:,}'.replace(",", " ")
        rodzaj = t.get("kind") or ""
        dalej = ""
        k = ORG_KOLOR[self.o["id"]]
        # tabela zbiorcza (karta firmy, karta ogłoszenia) ma wiele kolumn – może zająć całą szerokość kartki
        szeroka = "max-width:196mm;" if rodzaj == "zbiorcza" else ""
        return (f'<div class="tb" data-t="{n}" style="{{POS}}{szeroka}border-color:{k};--tint:{jasny(k)}">'
                f'<div class="h" style="background:{k}">'
                f'{ESC(t["sql"])}<span>{ESC(rodzaj)}'
                f'{" · " if rodzaj else ""}{len(self.rows[n])} z ok. {szac} wierszy</span><em>{ESC(dalej)}</em></div>'
                f'<table><tr>{"".join(head)}</tr>{"".join(body)}</table></div>')

    def znaczniki(self, p, s_):
        """Ramki „→ tabela na stronie N” / „← tabela ze strony N” dla kluczy obcych między stronami.
        Zwraca [(id, html, (od, do), klucz_może_być_pusty)]."""
        out = []
        for c, col, r, nul in self.edges:
            if r not in p or p[c] == p[r]:
                continue
            if p[c] == s_:
                tid = f"do:{c}:{col}"
                html_ = (f'<div class="tb tag" data-t="{tid}" style="{{POS}}border-color:{ORG_KOLOR[self.o["id"]]};color:{ORG_KOLOR[self.o["id"]]}"><b>→ {ESC(self.T[r]["sql"])}</b>'
                         f'<span>na stronie {p[r] + 1} · klucz {ESC(col)}</span></div>')
                out.append((tid, html_, (c, tid), nul))
            elif p[r] == s_:
                tid = f"od:{c}:{col}"
                html_ = (f'<div class="tb tag" data-t="{tid}" style="{{POS}}border-color:{ORG_KOLOR[self.o["id"]]};color:{ORG_KOLOR[self.o["id"]]}"><b>← {ESC(self.T[c]["sql"])}</b>'
                         f'<span>ze strony {p[c] + 1} · klucz {ESC(col)}</span></div>')
                out.append((tid, html_, (tid, r), nul))
        return out

    def zewnetrzne(self, p, s_):
        """Ramki tabel z innych organizmów (w kolorze tamtego organizmu), jedna na parę tabela – tabela obca.
        Zwraca [(id, html, (od, do), klucz_może_być_pusty, kolor)]."""
        pary = {}
        for c, col, r, nul in self.edges:
            if r in self.own or p[c] != s_:
                continue
            pary.setdefault((c, r), []).append((col, nul))
        out = []
        for (c, r), cols in pary.items():
            org_r = self.T[r]["org"]
            k = ORG_KOLOR[org_r]
            tytul = next(o["title"] for o in g.ORGANIZMY if o["id"] == org_r)
            tid = f"ext:{c}:{r}"
            html_ = (f'<div class="tb ext" data-t="{tid}" style="{{POS}}border-color:{k};background:{jasny(k, .9)}">'
                     f'<div class="h" style="background:{k}">{ESC(self.T[r]["sql"])}</div>'
                     f'<div class="x"><b>z organizmu {org_r}</b> · {ESC(tytul)}<br>klucz: {ESC(", ".join(col for col, _ in cols))}</div></div>')
            out.append((tid, html_, (c, tid), all(nul for _, nul in cols), k))
        return out

    def _cls(self, n, r):
        k = self.find(n, r[0])
        return f' class="k{(k - 1) % len(KOLORY)}"' if k else ""

    def wskazywane(self, n, zrodla):
        """Klucze wierszy tabeli n, na które wskazują tabele ze zbioru zrodla."""
        keys = set()
        for child, col, parent, _ in self.edges:
            if parent == n and child in zrodla:
                ci = [c["name"] for c in self.T[child]["columns"]].index(col)
                keys |= {r[ci] for r in self.rows[child] if r[ci] is not None}
        return keys


CSS = r'''
@page { size: A4; margin: 0 }
* { box-sizing: border-box }
body { margin: 0; font-family: "DejaVu Sans Condensed", "Arial Narrow", Arial, sans-serif; color: #111 }
.page { position: relative; width: 210mm; height: 297mm; overflow: hidden; page-break-after: always; background: #fff }
header { position: absolute; left: 5mm; top: 4mm; right: 5mm; border-bottom: .3mm solid #b33; padding-bottom: .8mm }
header .t { font-size: 9pt; font-weight: bold } header .s { font-size: 6pt; color: #444; margin-top: .4mm }
header .lg { font-size: 4.8pt; color: #333; margin-top: .5mm; line-height: 1.45 }
.sw { display: inline-block; width: 3mm; height: 2mm; border: .1mm solid #777; vertical-align: middle; margin: 0 .6mm 0 1.6mm }
footer { position: absolute; left: 5mm; right: 5mm; top: 292.6mm; font-size: 4.6pt; color: #333; white-space: nowrap; overflow: hidden }
.og { display: inline-block; color: #fff; font-weight: bold; padding: 0 .8mm; margin-left: .8mm; border-radius: .4mm }
svg.ln { position: absolute; left: 0; top: 0; width: 210mm; height: 297mm; z-index: 0 }
.tb { position: absolute; z-index: 1; background: #fff; border: .25mm solid #b33; font-size: 4.3pt; line-height: 1.16;
      width: max-content; max-width: 97mm }
.tb.stub { border: .25mm dashed #888; background: #f6f6f6 }
.tb.stub .h { background: #e9e9e9; border-bottom-color: #888 }
.tb { border-width: .35mm }
.tb .h { color: #fff; font-weight: bold; font-size: 5.6pt; padding: .4mm .8mm; white-space: nowrap }
.tb .h span { font-weight: normal; font-size: 4.1pt; color: rgba(255,255,255,.85); margin-left: 1mm }
.tb .h em { display: block; font-style: normal; font-weight: bold; font-size: 4.2pt; color: #b33 }
.tb .h em:empty { display: none }
.tb.tag { border: .4mm dashed #b33; padding: .5mm 1.1mm; color: #b33; font-size: 4.4pt; line-height: 1.25 }
.tb.ext { border-style: solid; font-size: 4.4pt; line-height: 1.3; max-width: 62mm }
.tb.ext .x { padding: .45mm .9mm; color: #222 }
.tb.tag b { display: block; font-size: 5.4pt } .tb.tag span { color: #555 }
.tb table { border-collapse: collapse; width: 100% }
.tb th, .tb td { border: .1mm solid #ccc; padding: .2mm .45mm; text-align: left; vertical-align: top; max-width: 30mm; overflow-wrap: anywhere }
.tb th { background: var(--tint); font-weight: bold; font-size: 4.1pt }
.tb th b { color: #c00; margin-right: .4mm }
.tb th span { display: block; font-weight: normal; color: #666; font-size: 3.7pt }
.tb th i.ref { display: block; font-style: normal; font-weight: bold; color: #c00; font-size: 3.7pt }
.tb th.ext, .tb th.ext b, .tb th.ext span, .tb th.ext i.ref { color: #fff }
.tb td.fk i { color: #444 } .tb td.nul { color: #999 }
.tb td.pk { font-weight: bold; box-shadow: inset 0 0 0 99mm rgba(0,0,0,.10) }
.tb tr:nth-child(2n+3) td { box-shadow: inset 0 0 0 99mm rgba(0,0,0,.06) }
.tb tr:nth-child(2n+3) td.pk { box-shadow: inset 0 0 0 99mm rgba(0,0,0,.16) }
''' + "".join(f"tr.k{i} td {{ background: {k} }}\n.sw.k{i} {{ background: {k} }}\n" for i, k in enumerate(KOLORY))


def node(cmd_js, args):
    os.makedirs(TMP, exist_ok=True)
    path = os.path.join(TMP, f"run_{os.getpid()}.js")
    with open(path, "w") as f:
        f.write(cmd_js)
    return subprocess.run(["node", path] + args, capture_output=True, text=True, check=True).stdout


MEASURE_JS = r'''
const { chromium } = require('playwright');
(async () => {
  const b = await chromium.launch(); const p = await b.newPage();
  await p.goto('file://' + process.argv[2]);
  const r = await p.evaluate(() => [...document.querySelectorAll('.tb')].map(e => {
    const q = e.getBoundingClientRect(); return [e.dataset.id, q.width * 25.4 / 96, q.height * 25.4 / 96]; }));
  console.log(JSON.stringify(r)); await b.close();
})();
'''


def zmierz(org, p=None, tylko=None):
    """Rozmiary (mm) tabel organizmu (z opisem kluczy do innych stron, gdy podano podział p)."""
    parts = [org.ramka(n, p=p).replace('class="tb"', f'class="tb" data-id="{n}"', 1)
             for n in org.own if tylko is None or n in tylko]
    if p is not None:
        for s_ in sorted(set(p.values())):
            parts += [h.replace('class="tb tag"', f'class="tb tag" data-id="{tid}"', 1) for tid, h, _, _ in org.znaczniki(p, s_)]
            parts += [h.replace('class="tb ext"', f'class="tb ext" data-id="{tid}"', 1) for tid, h, _, _, _ in org.zewnetrzne(p, s_)]
    parts = [h.replace("{POS}", "") for h in parts]
    doc = (f'<!doctype html><html><head><meta charset="utf-8"><style>{CSS} .tb{{position:static;margin:2mm}}</style>'
           f'</head><body>{"".join(parts)}</body></html>')
    path = os.path.join(TMP, f"pomiar_{org.o['id']:02d}.html")
    os.makedirs(TMP, exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write(doc)
    return {i: (w + 0.3, h + 0.3) for i, w, h in json.loads(node(MEASURE_JS, [path]))}


# ───────────── podział na strony ─────────────
def podzialy(org, sz, stron):
    """Kandydaci na podział tabel między strony, od najmniejszej liczby kluczy między stronami."""
    own = org.own
    area = {n: sz[n][0] * sz[n][1] for n in own}
    cap = (X1 - X0) * (Y1 - Y0)

    def fill_cut(p):
        cut = sum(1 for c, _, r, _ in org.edges if r in p and p[c] != p[r])
        fill = [0.0] * stron
        for n in own:
            fill[p[n]] += area[n]
        return cut, fill

    found = {}
    for frac in (0.45, 0.52, 0.6, 0.68, 0.76):
        for seed in range(6):
            rnd = random.Random(seed * 31 + int(frac * 100))

            def koszt(p):
                cut, fill = fill_cut(p)
                return cut * 3000 + sum(max(0, f - frac * cap) for f in fill) * 3 + (max(fill) - min(fill)) * 0.02
            p = {n: rnd.randrange(stron) for n in own}
            cur = koszt(p)
            for it in range(2500):
                n = rnd.choice(own)
                old = p[n]
                p[n] = rnd.randrange(stron)
                c = koszt(p)
                if c <= cur or rnd.random() < math.exp((cur - c) / max(1, 500 * (1 - it / 2500))):
                    cur = c
                else:
                    p[n] = old
            # strona 1 = tabele bliżej początku organizmu (kolejność z organizmy.py)
            order = sorted(range(stron), key=lambda s_: sum(own.index(n) for n in own if p[n] == s_) /
                           max(1, sum(1 for n in own if p[n] == s_)))
            q = {n: order.index(p[n]) for n in own}
            if len({q[n] for n in own}) < stron:
                continue
            key = tuple(q[n] for n in own)
            cut, fill = fill_cut(q)
            found[key] = (cut, max(fill) / cap, q)
    # podziały przez „mosty”: usunięcie połączenia jednej pary tabel rozcina organizm na dwie części
    if stron == 2:
        pary = {tuple(sorted((c, r))) for c, _, r, _ in org.edges if r in area}
        for u, v in pary:
            sasiedzi = {n: set() for n in own}
            for c, _, r, _ in org.edges:
                if r in area and tuple(sorted((c, r))) != (u, v):
                    sasiedzi[c].add(r)
                    sasiedzi[r].add(c)
            comp, stos = {u}, [u]
            while stos:
                for m in sasiedzi[stos.pop()]:
                    if m not in comp:
                        comp.add(m)
                        stos.append(m)
            if v in comp:
                continue
            rest = set(own) - comp
            # reszta musi być spójna z v (inaczej to więcej niż dwie części)
            r2, stos = {v}, [v]
            while stos:
                for m in sasiedzi[stos.pop()]:
                    if m not in r2:
                        r2.add(m)
                        stos.append(m)
            if r2 != rest:
                continue
            first = comp if min(own.index(n) for n in comp) < min(own.index(n) for n in rest) else rest
            q = {n: 0 if n in first else 1 for n in own}
            cut, fill = fill_cut(q)
            if max(fill) / cap < 0.95:
                found[tuple(q[n] for n in own)] = (cut, max(fill) / cap, q)
    return [v[2] for v in sorted(found.values(), key=lambda v: (v[0], v[1]))]


# ───────────── ułożenie jednej strony w rzędy ─────────────
def seg_hits(p, q, b, pad):
    x0, y0, x1, y1 = b[0] - pad, b[1] - pad, b[0] + b[2] + pad, b[1] + b[3] + pad
    dx, dy = q[0] - p[0], q[1] - p[1]
    t0, t1 = 0.0, 1.0
    for pp, qq in ((-dx, p[0] - x0), (dx, x1 - p[0]), (-dy, p[1] - y0), (dy, y1 - p[1])):
        if pp == 0:
            if qq < 0:
                return False
        else:
            r = qq / pp
            if pp < 0:
                t0 = max(t0, r)
            else:
                t1 = min(t1, r)
            if t0 > t1:
                return False
    return True


def clip(cx, cy, w, h, ux, uy):
    tx = (w / 2) / abs(ux) if ux else 1e9
    ty = (h / 2) / abs(uy) if uy else 1e9
    t = min(tx, ty)
    return cx + ux * t, cy + uy * t


def seg_cross(a, b, c, d):
    def o(p, q, r):
        return (q[0] - p[0]) * (r[1] - p[1]) - (q[1] - p[1]) * (r[0] - p[0])
    return (o(a, b, c) * o(a, b, d) < 0) and (o(c, d, a) * o(c, d, b) < 0)


GAP_STOS = 3.5  # odstęp między ramkami w jednym stosie


def pozycje(rows, size):
    """Układ: rzędy → kolumny → stosy ramek. Rzędy rozłożone na całą wysokość, kolumny równo rozstawione."""
    W, H = X1 - X0, Y1 - Y0
    col_wh = [[(max(size[n][0] for n in col), sum(size[n][1] for n in col) + GAP_STOS * (len(col) - 1)) for col in r]
              for r in rows]
    hs = [max(h for _, h in r) for r in col_wh]
    free_v = H - sum(hs)
    over = max(0.0, GAP_Y * (len(rows) - 1) - free_v)
    gap_v = free_v / (len(rows) - 1) if len(rows) > 1 else 0
    gap_v = min(max(gap_v, GAP_Y), 24)
    pos, y = {}, Y0
    for r, cw, h in zip(rows, col_wh, hs):
        ws = [w for w, _ in cw]
        free_h = W - sum(ws)
        over += max(0.0, GAP_X * (len(r) - 1) - free_h)
        gap_h = free_h / (len(r) + 1)
        if gap_h >= GAP_X or len(r) == 1:
            x, between = X0 + max(gap_h, 0), gap_h
        else:                     # ciasno: bez marginesów po bokach, cały zapas między ramkami
            x, between = X0, free_h / (len(r) - 1)
        for col, (w, _) in zip(r, cw):
            yy = y
            for n in col:
                bw, bh = size[n]
                pos[n] = (x + (w - bw) / 2, yy, bw, bh)
                yy += bh + GAP_STOS
            x += w + between
        y += h + gap_v
    over += max(0.0, y - gap_v - Y1)
    return pos, over


def kotwice(A, B, i):
    """Końce linii między ramkami A i B (x, y, w, h). Gdy ramki leżą jedna nad drugą (albo obok siebie),
    linia jest pionowa (pozioma) przez ich wspólny fragment; inaczej łączy środki. i – numer linii w parze."""
    off = i * 2.6
    ox0, ox1 = max(A[0], B[0]) + 2, min(A[0] + A[2], B[0] + B[2]) - 2
    if ox1 - ox0 > 4 + off:
        x = (ox0 + ox1) / 2 + off
        if A[1] + A[3] <= B[1]:
            return (x, A[1] + A[3]), (x, B[1])
        if B[1] + B[3] <= A[1]:
            return (x, A[1]), (x, B[1] + B[3])
    oy0, oy1 = max(A[1], B[1]) + 2, min(A[1] + A[3], B[1] + B[3]) - 2
    if oy1 - oy0 > 4 + off:
        y = (oy0 + oy1) / 2 + off
        if A[0] + A[2] <= B[0]:
            return (A[0] + A[2], y), (B[0], y)
        if B[0] + B[2] <= A[0]:
            return (A[0], y), (B[0] + B[2], y)
    acx, acy = A[0] + A[2] / 2, A[1] + A[3] / 2
    bcx, bcy = B[0] + B[2] / 2, B[1] + B[3] / 2
    dx, dy = bcx - acx, bcy - acy
    ln = math.hypot(dx, dy) or 1
    ux, uy = dx / ln, dy / ln
    acx, acy, bcx, bcy = acx - uy * off, acy + ux * off, bcx - uy * off, bcy + ux * off
    return clip(acx, acy, A[2], A[3], ux, uy), clip(bcx, bcy, B[2], B[3], -ux, -uy)


def koszt_ukladu(rows, size, edges):
    pos, over = pozycje(rows, size)
    hits = length = 0.0
    segs = []
    seen = {}
    for a, b in edges:
        k = tuple(sorted((a, b)))
        i = seen[k] = seen.get(k, -1) + 1
        p, q = kotwice(pos[a], pos[b], i)
        length += math.hypot(q[0] - p[0], q[1] - p[1])
        for n, box in pos.items():
            if n != a and n != b and seg_hits(p, q, box, PAD):
                hits += 1
        segs.append((p, q, a, b))
    cross = 0
    for i in range(len(segs)):
        for j in range(i + 1, len(segs)):
            s1, s2 = segs[i], segs[j]
            if {s1[2], s1[3]} & {s2[2], s2[3]}:
                continue
            if seg_cross(s1[0], s1[1], s2[0], s2[1]):
                cross += 1
    return over * 5000 + hits * 3000 + cross * 60 + length, (round(over, 1), int(hits), cross)


def start_uklad(names, size, edges):
    depth = {n: 0 for n in names}
    for _ in range(len(names)):
        for a, b in edges:  # a wskazuje na b → a niżej
            depth[a] = max(depth[a], depth[b] + 1)
    rows = []
    for d in sorted(set(depth.values())):
        layer = sorted([n for n in names if depth[n] == d], key=lambda n: -size[n][0])
        cur, w = [], 0
        for n in layer:
            if cur and w + size[n][0] + GAP_X > X1 - X0:
                rows.append(cur)
                cur, w = [], 0
            cur.append([n])
            w += size[n][0] + GAP_X
        if cur:
            rows.append(cur)
    return rows


def start_kolumny(names, size, edges, k):
    depth = {n: 0 for n in names}
    for _ in range(len(names)):
        for a, b in edges:
            depth[a] = max(depth[a], depth[b] + 1)
    cols, hs = [[] for _ in range(k)], [0.0] * k
    for n in sorted(names, key=lambda n: (depth[n], -size[n][1])):
        i = min(range(k), key=lambda i: hs[i])
        cols[i].append(n)
        hs[i] += size[n][1] + GAP_STOS
    return [[c for c in cols if c]]


def uloz(names, size, edges, seed=0, iters=15000, start=None):
    rnd = random.Random(seed)
    rows = start or start_uklad(names, size, edges)
    cur_c, cur_d = koszt_ukladu(rows, size, edges)
    best = (cur_c, rows, cur_d)
    for it in range(iters):
        T = 2500 * (1 - it / iters) + 5
        new = [[list(c) for c in r] for r in rows]
        where = [(i, j, k) for i, r in enumerate(new) for j, c in enumerate(r) for k in range(len(c))]
        i, j, k = rnd.choice(where)
        m = rnd.random()
        if m < 0.2:       # zamień dwie ramki miejscami
            i2, j2, k2 = rnd.choice(where)
            new[i][j][k], new[i2][j2][k2] = new[i2][j2][k2], new[i][j][k]
        else:
            n = new[i][j].pop(k)
            if m < 0.5:   # do istniejącego stosu
                i2 = rnd.randrange(len(new))
                j2 = rnd.randrange(len(new[i2]))
                new[i2][j2].insert(rnd.randrange(len(new[i2][j2]) + 1), n)
            elif m < 0.9:  # nowa kolumna w rzędzie
                i2 = rnd.randrange(len(new))
                new[i2].insert(rnd.randrange(len(new[i2]) + 1), [n])
            else:          # nowy rząd
                new.insert(rnd.randrange(len(new) + 1), [[n]])
        new = [[c for c in r if c] for r in new]
        new = [r for r in new if r]
        c, d = koszt_ukladu(new, size, edges)
        if c < cur_c or rnd.random() < math.exp((cur_c - c) / T):
            rows, cur_c = new, c
            if c < best[0]:
                best = (c, [[list(x) for x in r] for r in new], d)
    return best


def uloz_strone(names, size, edges, proby=3, iters=15000):
    starty = [start_uklad(names, size, edges)] + [start_kolumny(names, size, edges, k) for k in (2, 3)]
    best = None
    base = next((int(a.split("=")[1]) for a in sys.argv if a.startswith("--ziarno=")), 0)
    for st in starty:
        for seed in range(base, base + proby):
            b = uloz(names, size, edges, seed=seed, iters=iters, start=[[list(c) for c in r] for r in st])
            if best is None or b[0] < best[0]:
                best = b
            if best[2] == (0, 0, 0):
                return best
    return best


def strona_dane(org, p, s_):
    """Ramki na stronie (tabele + znaczniki kluczy do drugiej strony) i linie między nimi."""
    on = [n for n in org.own if p[n] == s_]
    edges = [(c, r) for c, _, r, _ in org.edges if c in on and r in p and p[r] == s_]
    tags = org.znaczniki(p, s_)
    ext = org.zewnetrzne(p, s_)
    return on + [t[0] for t in tags] + [e[0] for e in ext], edges + [t[2] for t in tags] + [e[2] for e in ext]


def zaplanuj(org, sz0, stron=2, kandydatow=8):
    """Pierwszy podział (od najmniejszej liczby kluczy między stronami), który daje strony bez kolizji."""
    best = None
    for p in podzialy(org, sz0, stron)[:kandydatow]:
        sz = zmierz(org, p)
        strony = []
        for s_ in range(stron):
            on, edges = strona_dane(org, p, s_)
            strony.append((on, edges, uloz_strone(on, sz, edges)))
        cut = sum(1 for c, _, r, _ in org.edges if r in p and p[c] != p[r])
        # kolizje (wystaje, linia przez tabelę) wykluczają układ; skrzyżowanie dwóch linii kosztuje mniej niż klucz więcej
        kolizje = sum(st[2][2][0] + st[2][2][1] for st in strony)
        bad = (1000 + kolizje * 100 if kolizje else 0) + cut * 2 + sum(st[2][2][2] for st in strony)
        print(f"  organizm {org.o['id']}: {cut} kluczy między stronami → (wystaje mm, linie przez tabele, "
              f"skrzyżowania linii) {[st[2][2] for st in strony]}", flush=True)
        if best is None or (bad, cut) < best[0]:
            best = ((bad, cut), p, sz, strony)
        if not kolizje and sum(st[2][2][2] for st in strony) == 0:
            break
    if best[0][0] >= 1000:
        # mało brakuje? dokładniejsze szukanie dla najlepszego podziału, zanim przejdziemy na więcej stron
        p, sz = best[1], best[2]
        strony = []
        for s_ in range(stron):
            on, edges = strona_dane(org, p, s_)
            st = best[3][s_]
            if st[2][2][0] + st[2][2][1] == 0:
                strony.append(st)
            else:
                strony.append((on, edges, uloz_strone(on, sz, edges, proby=8, iters=40000)))
        kolizje = sum(st[2][2][0] + st[2][2][1] for st in strony)
        cut = best[0][1]
        bad = (1000 + kolizje * 100 if kolizje else 0) + cut * 2 + sum(st[2][2][2] for st in strony)
        print(f"  organizm {org.o['id']}: dokładniej → {[st[2][2] for st in strony]}", flush=True)
        if bad < best[0][0]:
            best = ((bad, cut), p, sz, strony)
    return best


# ───────────── HTML, rysowanie linii i sprawdzenie w przeglądarce ─────────────
LEGENDA = ("<b>PK</b> klucz główny · <b>FK</b> klucz obcy (kursywą: co znaczy) · <b>U</b> bez powtórzeń · <b>?</b> może "
           "być puste · ramka w kolorze innego organizmu = tabela z tamtego organizmu · przerywana ramka = tabela z drugiej "
           "strony · łapka = „wiele”, kreska = „jeden”, linia przerywana = klucz może być pusty")


def strona_html(org, p, sz, s_, rows, stron):
    o = org.o
    on = [n for n in org.own if p[n] == s_]
    names, _ = strona_dane(org, p, s_)
    pos, _ = pozycje(rows, {n: sz[n] for n in names})
    korzenie = sorted({k for n in on for r in org.rows[n] for k in [org.find(n, r[0])] if k})
    kol = " ".join(f'<span class="sw k{(k - 1) % len(KOLORY)}"></span>{ESC(org.nazwa_korzenia(k))}' for k in korzenie)
    co = "platforma" if org.root == "SourcePlatform" else "firma"
    boxes = []
    for n in on:
        x, y, w, h = pos[n]
        boxes.append(org.ramka(n, p=p).replace("{POS}", f"left:{x:.2f}mm;top:{y:.2f}mm;width:{w:.2f}mm;", 1))
    tags = org.znaczniki(p, s_)
    for tid, h, _, _ in tags:
        x, y, w, _ = pos[tid]
        boxes.append(h.replace("{POS}", f"left:{x:.2f}mm;top:{y:.2f}mm;width:{w:.2f}mm;", 1))
    ext = org.zewnetrzne(p, s_)
    for tid, h, _, _, _ in ext:
        x, y, w, _ = pos[tid]
        boxes.append(h.replace("{POS}", f"left:{x:.2f}mm;top:{y:.2f}mm;width:{w:.2f}mm;", 1))
    k = ORG_KOLOR[o["id"]]
    edges = [[c, r, nul, k] for c, _, r, nul in org.edges if c in on and r in p and p[r] == s_]
    edges += [[a, b, nul, k] for _, _, (a, b), nul in tags]
    edges += [[a, b, nul, kol_] for _, _, (a, b), nul, kol_ in ext]
    stopka = ("Kolory organizmów: " + "".join(
        f'<span class="og" style="background:{ORG_KOLOR[x["id"]]}">{x["id"]}</span> {ESC(x["title"].split(":")[0].split(",")[0])}'
        for x in g.ORGANIZMY))
    return (f'<section class="page" data-edges=\'{json.dumps(edges)}\'><svg class="ln"></svg><header>'
            f'<div class="t">Organizm {o["id"]} · strona {s_ + 1} z {stron} · {ESC(o["title"])}</div>'
            f'<div class="s">{ESC(o["short"])}</div>'
            f'<div class="lg">{LEGENDA}{" · kolor wiersza – " + co + ", której dotyczy: " + kol if kol else ""}</div>'
            f'</header>{"".join(boxes)}<footer>{stopka}</footer></section>')


DRAW_JS = open(os.path.join(HERE, "gen_druk_rysuj.js"), encoding="utf-8").read() if os.path.exists(
    os.path.join(HERE, "gen_druk_rysuj.js")) else None


def dokument(strony_html, tytul):
    return (f'<!doctype html><html lang="pl"><head><meta charset="utf-8"><title>{ESC(tytul)}</title>'
            f'<style>{CSS}</style></head><body>{"".join(strony_html)}</body></html>')


def renderuj(html_doc, nazwa, png=None):
    os.makedirs(OUT, exist_ok=True)
    src = os.path.join(OUT, nazwa + ".html")
    with open(src, "w", encoding="utf-8") as f:
        f.write(html_doc)
    args = [src, os.path.join(OUT, nazwa + ".pdf")] + ([png] if png else [])
    return json.loads(node(DRAW_JS, args))


def zapisz_sql(tables):
    out = ["-- Dodatkowe przykłady do ściągawek (druk/organizm_NN_A4.pdf) – ta sama historia co na stronie, więcej wierszy.",
           "-- Uruchom po przyklady_danych.sql. Źródło: narzedzia/przyklady_druk.py.", "SET DEFINE OFF", ""]
    for n in g.seed_order(list(tables), tables, all_tables=True):
        t = tables[n]
        for r in DODATKOWE.get(n, []):
            out.append(f"INSERT INTO {t['sql']} ({', '.join(c['name'] for c in t['columns'])}) VALUES "
                       f"({', '.join(g.sql_value(c, v) for c, v in zip(t['columns'], r))});")
    out.append("COMMIT;")
    with open(os.path.join(g.SQL_DIR, "przyklady_do_druku.sql"), "w", encoding="utf-8") as f:
        f.write("\n".join(out) + "\n")


def main():
    tables = g.build_model()
    g.TABLES.update(tables)
    for n, rows in DODATKOWE.items():
        assert all(len(r) == len(tables[n]["columns"]) for r in rows), n
    zapisz_sql(tables)
    if "--sql" in sys.argv:  # tylko sql/organizmy/przyklady_do_druku.sql, bez kartek
        print("zapisano sql/organizmy/przyklady_do_druku.sql")
        return
    wanted = {int(a) for a in sys.argv[1:] if a.isdigit()} or {o["id"] for o in g.ORGANIZMY}
    plan_path = os.path.join(HERE, "uklad_druku.json")
    plany = json.load(open(plan_path)) if os.path.exists(plan_path) else {}
    wszystkie = []
    for o in g.ORGANIZMY:
        if ("--plan" in sys.argv or "--znaczniki" in sys.argv) and o["id"] not in wanted:
            continue
        org = Organizm(o, tables)
        key = str(o["id"])
        if "--znaczniki" not in sys.argv and "--rysuj" not in sys.argv and (o["id"] in wanted or key not in plany):
            sz0 = zmierz(org)
            stron = next((int(a.split("=")[1]) for a in sys.argv if a.startswith("--stron=")), 2)
            (bad, cut), p, sz, strony = zaplanuj(org, sz0, stron=stron)
            if bad >= 1000:  # na 2 stronach się nie mieści bez kolizji – 3 strony (2 kartki)
                print(f"  organizm {o['id']}: 2 strony za mało – układam na 3", flush=True)
                (bad, cut), p, sz, strony = zaplanuj(org, sz0, stron=3)
            plany[key] = {"p": p, "rows": [st[2][1] for st in strony]}
            import fcntl
            with open(plan_path + ".lock", "w") as lk:
                fcntl.flock(lk, fcntl.LOCK_EX)
                zapisane = json.load(open(plan_path)) if os.path.exists(plan_path) else {}
                zapisane[key] = plany[key]
                with open(plan_path, "w") as f:
                    json.dump(zapisane, f, ensure_ascii=False, indent=1)
            os.remove(plan_path + ".lock") if os.path.exists(plan_path + ".lock") else None
        elif "--znaczniki" in sys.argv:
            p = plany[key]["p"]
            sz = zmierz(org, p)
            stron = len(plany[key]["rows"])
            nowe = []
            for s_ in range(stron):
                if not org.znaczniki(p, s_) and not org.zewnetrzne(p, s_) and "--wszystkie" not in sys.argv:
                    nowe.append(plany[key]["rows"][s_])
                    continue
                names, edges = strona_dane(org, p, s_)
                b = uloz_strone(names, sz, edges)
                if b[2][0] + b[2][1]:
                    b = min(b, uloz_strone(names, sz, edges, proby=8, iters=40000), key=lambda x: x[0])
                print(f"  organizm {o['id']} strona {s_ + 1}: {b[2]}", flush=True)
                nowe.append(b[1])
            plany[key]["rows"] = nowe
            import fcntl
            with open(plan_path + ".lock", "w") as lk:
                fcntl.flock(lk, fcntl.LOCK_EX)
                zapisane = json.load(open(plan_path)) if os.path.exists(plan_path) else {}
                zapisane[key] = plany[key]
                with open(plan_path, "w") as f:
                    json.dump(zapisane, f, ensure_ascii=False, indent=1)
        if "--plan" in sys.argv or "--znaczniki" in sys.argv:
            continue
        p, rows = plany[key]["p"], plany[key]["rows"]
        sz = zmierz(org, p)
        html_stron = [strona_html(org, p, sz, s_, rows[s_], len(rows)) for s_ in range(len(rows))]
        wszystkie += html_stron
        nazwa = f"organizm_{o['id']:02d}_A4"
        rep = renderuj(dokument(html_stron, f"Organizm {o['id']} – ściągawka"), nazwa,
                       os.path.join(TMP, nazwa) if "--png" in sys.argv else None)
        cut = sorted({f"{c}.{col} → {r}" for c, col, r, _ in org.edges if r in p and p[c] != p[r]})
        print(f"organizm {o['id']}: {len(rows)} strony, kluczy między stronami {len(cut)} {cut}",
              "OK" if not rep else rep, flush=True)
    if "--plan" in sys.argv or "--znaczniki" in sys.argv:
        return
    rep = renderuj(dokument(wszystkie, "Organizmy 1–10 – ściągawki"), "wszystkie_organizmy_A4")
    print("wszystkie:", "OK" if not rep else rep)


if __name__ == "__main__":
    main()
