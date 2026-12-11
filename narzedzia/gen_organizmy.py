"""Buduje stronę web/organizmy.html i skrypty sql/organizmy/*.sql z danych w narzedzia/organizmy.py.

Użycie: python narzedzia/gen_organizmy.py
"""
import html
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
from organizmy import DO_ROZPISANIA, ETAPY, ORGANIZMY, PRZEDROSTEK_TABEL, SCHEMAT_PROWADZACEGO  # noqa: E402
from opisy_organizmow import ETAPY_OPIS, KONWENCJE, OPISY, SLOWNICZEK, WNIOSKI, WNIOSKI_WSTEP, WSPOLNE, WSTEP  # noqa: E402
from przyklady import ETYKIETY, PRZYKLADY  # noqa: E402
from przeplyw import CZESCI, KROKI, PRZEPLYW_WSTEP  # noqa: E402
from data import LAYERS  # noqa: E402

SQL_DIR = os.path.join(ROOT, "sql", "organizmy")
DM_DIR = os.path.join(SQL_DIR, "data_modeler")  # same CREATE i klucze – do File → Import → DDL File
DBML_DIR = os.path.join(SQL_DIR, "dbdiagram")  # ten sam model w języku DBML – do wklejenia na dbdiagram.io
OUT_HTML = os.path.join(ROOT, "web", "organizmy.html")

KIND_LABEL = {
    "słownik": "słownik wariantów",
    "łącząca": "tabela łącząca (wiele do wielu)",
    "przypisanie": "przypisanie w czasie (od–do, flaga)",
    "historia": "historia zmian",
    "zdarzenia": "dziennik zdarzeń",
    "migawka": "stan na dany dzień",
    "zbiorcza": "tabela zbiorcza (przeliczana z innych tabel)",
}
SQL_WORDS = {"IS", "NULL", "NOT", "OR", "AND", "BETWEEN", "IN", "REGEXP_LIKE", "NVL2", "TRUNC"}


def sql_words(expr):
    """Słowa z wyrażenia SQL bez tekstów w apostrofach – do sprawdzenia, czy kolumny istnieją."""
    return re.findall(r"[A-Za-z_][A-Za-z0-9_]*", re.sub(r"'[^']*'", "", expr))


def esc(s):
    return html.escape(str(s), quote=True)


def slug(s):
    s = s.lower()
    for a, b in zip("ąćęłńóśźż", "acelnoszz"):
        s = s.replace(a, b)
    return re.sub(r"[^a-z0-9]+", "_", s).strip("_")


def prefix(nr):
    """Przedrostek nazwy tabeli w bazie: ORG01_, ORG02_… (pusty, gdy PRZEDROSTEK_TABEL = False)."""
    return f"ORG{nr:02d}_" if PRZEDROSTEK_TABEL else ""


# ───────────── model: kolumny, klucze, ograniczenia ─────────────
def build_model():
    tables = {}
    for o in ORGANIZMY:
        o["own"] = []
        for t in o["tables"]:
            if t["name"] in tables:
                raise SystemExit(f"Tabela {t['name']} występuje w dwóch organizmach")
            t["org"] = o["id"]
            t["sql"] = prefix(o["id"]) + t["name"]
            # klucz tak duży, jak trzeba: tyle cyfr, ile ma szacowana największa liczba wierszy
            t["digits"] = len(str(t["rows_est"]))
            tables[t["name"]] = t
            o["own"].append(t["name"])
    for t in tables.values():
        cols = [{"name": t["name"] + "Key", "type": f"NUMBER({t['digits']})", "desc": "Klucz główny – numer wiersza",
                 "null": False, "pk": True}]
        for c in t["cols"]:
            c = dict(c)
            if "ref" in c:
                parent = tables.get(c["ref"])
                if parent is None:
                    raise SystemExit(f"{t['name']}.{c['name']}: nie ma tabeli {c['ref']}")
                c["type"] = f"NUMBER({parent['digits']})"
                c["ext"] = parent["org"] != t["org"]
            cols.append(c)
        names = [c["name"] for c in cols]
        dup = sorted({n for n in names if names.count(n) > 1})
        if dup:
            raise SystemExit(f"{t['name']}: powtórzone kolumny {dup}")
        t["columns"], t["colnames"] = cols, names
        # ograniczenia – te same nazwy na diagramie i w SQL
        t["pk_name"] = f"{t['sql']}_PK"
        singles = [[c["name"]] for c in cols if c.get("unique")]
        multi = t["unique"]
        for u in singles + multi:
            for n in u:
                if n not in names:
                    raise SystemExit(f"{t['name']}: klucz unikalny na nieistniejącej kolumnie {n}")
        uqs = [(f"{t['sql']}_{u[0]}_UN", u) for u in singles]
        uqs += [(f"{t['sql']}_UN" if len(multi) == 1 else f"{t['sql']}_UN{i}", u) for i, u in enumerate(multi, 1)]
        t["uqs"] = uqs
        cks = [(f"{t['sql']}_{c['name']}_CK", f"{c['name']} IN (0, 1)") for c in cols if c.get("flag")]
        for i, ch in enumerate(t["checks"], 1):
            for word in sql_words(ch):
                if word not in SQL_WORDS and word not in names:
                    raise SystemExit(f"{t['name']}: warunek „{ch}” – nie ma kolumny {word}")
            cks.append((f"{t['sql']}_CK{i}", ch))
        t["cks"] = cks
        # unikalne tylko w części wierszy (np. jeden aktualny) – w SQL unikalny indeks funkcyjny
        uxs = []
        for i, (cond, ucols) in enumerate(t["unique_when"], 1):
            for word in sql_words(cond) + ucols:
                if word not in SQL_WORDS and word not in names:
                    raise SystemExit(f"{t['name']}: unikalność gdy „{cond}” – nie ma kolumny {word}")
            uxs.append((f"{t['sql']}_UX" if len(t["unique_when"]) == 1 else f"{t['sql']}_UX{i}", cond, ucols))
        t["uxs"] = uxs
        fk_cols = [c for c in cols if "ref" in c]
        fks = []
        for c in fk_cols:
            same = [d for d in fk_cols if d["ref"] == c["ref"]]
            name = f"{t['sql']}_{c['ref']}_FK" if len(same) == 1 else f"{t['sql']}_{c['name']}_FK"
            fks.append((name, c))
        t["fks"] = fks
    # przykładowe wiersze
    for t in tables.values():
        if not t["rows"]:
            continue
        data_cols = t["columns"][1:]
        for r in t["rows"]:
            if len(r) != len(data_cols):
                raise SystemExit(f"{t['name']}: wiersz {r} ma {len(r)} wartości, a kolumn jest {len(data_cols)}")
            for c, v in zip(data_cols, r):
                if v is None:
                    if not c["null"]:
                        raise SystemExit(f"{t['name']}: pusta wartość w wymaganej kolumnie {c['name']}")
                    continue
                if c.get("flag") and v not in (0, 1):
                    raise SystemExit(f"{t['name']}.{c['name']}: flaga ma wartość {v}, a może mieć tylko 0 albo 1")
                if "ref" in c:
                    parent = tables[c["ref"]]  # wiersz może być też w innym organizmie, byle istniał
                    if not parent["rows"] or not 1 <= v <= len(parent["rows"]):
                        raise SystemExit(f"{t['name']}.{c['name']}: wartość {v} nie wskazuje wiersza w {c['ref']}")
    # tabele z innych organizmów
    for o in ORGANIZMY:
        ext = []
        for name in o["own"]:
            for c in tables[name]["columns"]:
                if c.get("ext") and c["ref"] not in ext:
                    ext.append(c["ref"])
        missing = [e for e in ext if e not in o["stubs"]]
        extra = [s for s in o["stubs"] if s not in ext]
        if missing or extra:
            raise SystemExit(f"Organizm {o['id']}: brak miejsca na diagramie dla {missing}, zbędne {extra}")
        o["ext"] = ext
    return tables


# ───────────── diagram ER (SVG) ─────────────
CH, CH_H, CH_F = 7.2, 7.9, 6.3          # szerokość znaku: wiersz 12 px, nagłówek 13 px, stopka 10.5 px (font mono)
PAD, HDR, TOP, ROW, FOOT = 10, 26, 8, 18, 15
GX, GY, MARGIN = 74, 58, 14


def disp_type(t):
    return t.replace("(", " (")


def make_box(t, stub):
    if stub:
        pk = t["columns"][0]
        rows = [("P", "*", pk["name"], disp_type(pk["type"]))]
        foot = []
        sub = f"z organizmu {t['org']}"
    else:
        uq_cols = {n for _, u in t["uqs"] for n in u}
        rows = []
        for c in t["columns"]:
            mk = "P" if c.get("pk") else ("F" if "ref" in c else "")
            if c["name"] in uq_cols:
                mk += "U"
            rows.append((mk, "" if c["null"] else "*", c["name"], disp_type(c["type"])))
        foot = ([f"{t['pk_name']} ({t['columns'][0]['name']})"] + [f"{n} ({', '.join(u)})" for n, u in t["uqs"]]
                + [f"{n} ({', '.join(u) or 'jeden wiersz'} gdy {cond})" for n, cond, u in t["uxs"]])
        sub = None
    namew = max(len(r[2]) for r in rows)
    typew = max(len(r[3]) for r in rows)
    w = max((3 + 2 + namew + 2 + typew) * CH, len(t["sql"]) * CH_H + 12,
            max((len(f) for f in foot), default=0) * CH_F) + 2 * PAD
    hdr = HDR + (12 if stub else 0)
    h = hdr + TOP + len(rows) * ROW + ((8 + len(foot) * FOOT) if foot else 0) + 6
    return {"name": t["name"], "label": t["sql"], "stub": stub, "rows": rows, "foot": foot, "sub": sub, "w": round(w), "h": h,
            "hdr": hdr, "namex": PAD + 5 * CH, "typex": PAD + (5 + namew + 2) * CH, "org": t["org"]}


def clip(cx, cy, w, h, dx, dy):
    tx = (w / 2) / abs(dx) if dx else float("inf")
    ty = (h / 2) / abs(dy) if dy else float("inf")
    t = min(tx, ty)
    return cx + dx * t, cy + dy * t


def seg_hits_box(p, q, b, pad=3):
    """Czy odcinek p–q przechodzi przez prostokąt b (algorytm Lianga–Barsky’ego)."""
    x0, y0, x1, y1 = b["x"] - pad, b["y"] - pad, b["x"] + b["w"] + pad, b["y"] + b["h"] + pad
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


def layout(o, tables):
    boxes = {}
    for name in o["own"]:
        b = make_box(tables[name], False)
        b["pos"] = tables[name]["pos"]
        boxes[name] = b
    for name, pos in o["stubs"].items():
        b = make_box(tables[name], True)
        b["pos"] = pos
        boxes[name] = b
    seen = {}
    for b in boxes.values():
        if b["pos"] in seen:
            raise SystemExit(f"Organizm {o['id']}: {b['name']} i {seen[b['pos']]} mają to samo miejsce {b['pos']}")
        seen[b["pos"]] = b["name"]
    ncol = max(b["pos"][0] for b in boxes.values()) + 1
    nrow = max(b["pos"][1] for b in boxes.values()) + 1
    colw = [max([b["w"] for b in boxes.values() if b["pos"][0] == c] or [0]) for c in range(ncol)]
    rowh = [max([b["h"] for b in boxes.values() if b["pos"][1] == r] or [0]) for r in range(nrow)]
    xs = [MARGIN + sum(colw[:c]) + GX * c for c in range(ncol)]
    ys = [MARGIN + sum(rowh[:r]) + GY * r for r in range(nrow)]
    for b in boxes.values():
        c, r = b["pos"]
        b["x"] = round(xs[c] + (colw[c] - b["w"]) / 2)
        b["y"] = round(ys[r] + (rowh[r] - b["h"]) / 2)
    width = round(xs[-1] + colw[-1] + MARGIN + 40)
    height = round(ys[-1] + rowh[-1] + MARGIN)
    # krawędzie: od tabeli z kluczem obcym do tabeli, na którą wskazuje
    edges = []
    for name in o["own"]:
        for fk_name, c in tables[name]["fks"]:
            edges.append({"from": name, "to": c["ref"], "opt": c["null"], "col": c["name"], "fk": fk_name})
    groups = {}
    for e in edges:
        groups.setdefault(tuple(sorted((e["from"], e["to"]))), []).append(e)
    for g in groups.values():
        for i, e in enumerate(g):
            e["off"] = (i - (len(g) - 1) / 2) * 12
    return boxes, edges, width, height


def foot_path(px, py, ux, uy):
    """Kurza łapka przy tabeli podrzędnej (wiele), zwrócona w stronę tabeli nadrzędnej."""
    nx, ny = -uy, ux
    ax, ay = px + ux * 13, py + uy * 13
    toes = [(px + nx * 7, py + ny * 7), (px, py), (px - nx * 7, py - ny * 7)]
    d = "".join(f"M{ax:.1f} {ay:.1f}L{tx:.1f} {ty:.1f}" for tx, ty in toes)
    bx, by = px + ux * 17, py + uy * 17
    d += f"M{bx + nx * 6:.1f} {by + ny * 6:.1f}L{bx - nx * 6:.1f} {by - ny * 6:.1f}"
    return d


def head_path(px, py, ux, uy):
    """Grot przy tabeli nadrzędnej."""
    nx, ny = -uy, ux
    bx, by = px - ux * 10, py - uy * 10
    return (f"M{px:.1f} {py:.1f}L{bx + nx * 5:.1f} {by + ny * 5:.1f}"
            f"L{bx - nx * 5:.1f} {by - ny * 5:.1f}Z")


def render_svg(o, tables, warnings):
    boxes, edges, W, H = layout(o, tables)
    parts = []
    for e in edges:
        a, b = boxes[e["from"]], boxes[e["to"]]
        cls = "edge" + (" opt" if e["opt"] else "")
        title = f"{a['label']}.{e['col']} → {b['label']}"
        if a is b:  # relacja do samej siebie
            sx, sy = a["x"] + a["w"], a["y"] + a["h"] * 0.34
            ex, ey = a["x"] + a["w"], a["y"] + a["h"] * 0.62
            d = f"M{sx} {sy:.1f}H{sx + 34}V{ey:.1f}H{ex}"
            parts.append(f'<g class="{cls}" data-from="{a["label"]}" data-to="{a["label"]}"><title>{esc(title)}</title>'
                         f'<path class="e-line" d="{d}"/><path class="e-foot" d="{foot_path(sx, sy, 1, 0)}"/>'
                         f'<path class="e-head" d="{head_path(ex, ey, -1, 0)}"/></g>')
            continue
        acx, acy = a["x"] + a["w"] / 2, a["y"] + a["h"] / 2
        bcx, bcy = b["x"] + b["w"] / 2, b["y"] + b["h"] / 2
        dx, dy = bcx - acx, bcy - acy
        ln = (dx * dx + dy * dy) ** 0.5
        ux, uy = dx / ln, dy / ln
        nx, ny = -uy, ux
        off = e["off"]
        acx, acy, bcx, bcy = acx + nx * off, acy + ny * off, bcx + nx * off, bcy + ny * off
        p = clip(acx, acy, a["w"], a["h"], ux, uy)
        q = clip(bcx, bcy, b["w"], b["h"], -ux, -uy)
        for other in boxes.values():
            if other is not a and other is not b and seg_hits_box(p, q, other):
                warnings.append(f"organizm {o['id']}: linia {e['from']} → {e['to']} przecina tabelę {other['name']}")
        parts.append(f'<g class="{cls}" data-from="{a["label"]}" data-to="{b["label"]}"><title>{esc(title)}</title>'
                     f'<path class="e-line" d="M{p[0]:.1f} {p[1]:.1f}L{q[0]:.1f} {q[1]:.1f}"/>'
                     f'<path class="e-foot" d="{foot_path(p[0], p[1], ux, uy)}"/>'
                     f'<path class="e-head" d="{head_path(q[0], q[1], ux, uy)}"/></g>')
    edges_svg = "".join(parts)
    parts = []
    for b in sorted(boxes.values(), key=lambda b: (b["pos"][1], b["pos"][0])):
        x, y, w, h = b["x"], b["y"], b["w"], b["h"]
        cls = "tbl stub" if b["stub"] else "tbl"
        label = (f"Tabela {b['label']} z organizmu {b['org']} – przejdź" if b["stub"]
                 else f"Tabela {b['label']} – pokaż opis")
        g = [f'<g class="{cls}" data-t="{b["label"]}" data-org="{b["org"]}" tabindex="0" role="button" '
             f'aria-label="{esc(label)}">',
             f'<rect class="t-box" x="{x}" y="{y}" width="{w}" height="{h}"/>',
             f'<rect class="t-hdr" x="{x}" y="{y}" width="{w}" height="{b["hdr"]}"/>',
             f'<text class="t-title" x="{x + w / 2:.1f}" y="{y + 17}" text-anchor="middle">{esc(b["label"])}</text>']
        if b["sub"]:
            g.append(f'<text class="t-sub" x="{x + w / 2:.1f}" y="{y + 31}" text-anchor="middle">{esc(b["sub"])}</text>')
        ry = y + b["hdr"] + TOP + 12
        for mk, rq, name, typ in b["rows"]:
            g.append(f'<text class="t-row" y="{ry}"><tspan class="t-mk" x="{x + PAD}">{mk}</tspan>'
                     f'<tspan class="t-rq" x="{x + PAD + 3 * CH:.1f}">{rq}</tspan>'
                     f'<tspan x="{x + b["namex"]:.1f}">{esc(name)}</tspan>'
                     f'<tspan class="t-ty" x="{x + b["typex"]:.1f}">{esc(typ)}</tspan></text>')
            ry += ROW
        if b["foot"]:
            sy = ry - 12 + 6
            g.append(f'<line class="t-sep" x1="{x}" x2="{x + w}" y1="{sy}" y2="{sy}"/>')
            fy = sy + 14
            for f in b["foot"]:
                g.append(f'<text class="t-foot" x="{x + PAD}" y="{fy}">{esc(f)}</text>')
                fy += FOOT
        g.append("</g>")
        parts.append("".join(g))
    boxes_svg = "".join(parts)
    return (f'<svg class="er" viewBox="0 0 {W} {H}" width="{W}" height="{H}" role="group" '
            f'aria-label="Diagram tabel organizmu {o["id"]}: {esc(o["title"])}">'
            f'<g class="edges">{edges_svg}</g><g class="boxes">{boxes_svg}</g></svg>')


# ───────────── SQL ─────────────
def sql_value(c, v):
    if v is None:
        return "NULL"
    if isinstance(v, (int, float)):
        return str(v)
    s = str(v).replace("'", "''")
    if c["type"] == "DATE":
        return f"DATE '{s}'"
    if c["type"].startswith("TIMESTAMP"):
        return f"TIMESTAMP '{s}:00'" if len(s) == 16 else f"TIMESTAMP '{s}'"
    return f"'{s}'"


def seed_order(names, tables, all_tables=False):
    """Kolejność wstawiania wierszy: najpierw tabele, na które inne wskazują (domyślnie tylko tabele z wierszami
    startowymi)."""
    order, done = [], set()

    def visit(n):
        if n in done:
            return
        done.add(n)
        for c in tables[n]["columns"]:
            if "ref" in c and c["ref"] in names and c["ref"] != n:
                visit(c["ref"])
        order.append(n)

    for n in names:
        visit(n)
    return order if all_tables else [n for n in order if tables[n]["rows"]]


def ux_expr(cond, cols):
    """Wyrażenie unikalnego indeksu funkcyjnego: wartości tylko w wierszach spełniających warunek."""
    return ", ".join(f"CASE WHEN {cond} THEN {c} END" for c in cols) or f"CASE WHEN {cond} THEN 1 END"


def sql_organism(o, tables, seeds=True):
    out = [f"-- Organizm {o['id']}: {o['title']}",
           f"-- {o['short']}",
           "-- Wygenerowane z narzedzia/organizmy.py (python narzedzia/build_web.py) – zmiany wprowadzaj tam.",
           "-- Klucze obce do innych organizmów są w pliku 99_polaczenia_miedzy_organizmami.sql.",
           ""]
    if not seeds:
        out[3:3] = ["-- Wersja do Oracle SQL Developer Data Modeler (File → Import → DDL File): bez przykładowych wierszy",
                    "-- i bez indeksów warunkowych (nie są potrzebne do diagramu)."]
    for n in o["own"]:
        t = tables[n]
        w = max(len(c["name"]) for c in t["columns"])
        tw = max(len(c["type"]) for c in t["columns"])
        lines = [f"    {c['name'].ljust(w)}  {c['type'].ljust(tw)}{'' if c['null'] else '  NOT NULL'}".rstrip()
                 for c in t["columns"]]
        out.append(f"CREATE TABLE {t['sql']} (\n" + ",\n".join(lines) + "\n);")
        out.append("")
    for n in o["own"]:
        t = tables[n]
        out.append(f"COMMENT ON TABLE {t['sql']} IS '{t['desc'].replace(chr(39), chr(39) * 2)}';")
        for c in t["columns"]:
            out.append(f"COMMENT ON COLUMN {t['sql']}.{c['name']} IS '{c['desc'].replace(chr(39), chr(39) * 2)}';")
        out.append("")
    for n in o["own"]:
        t = tables[n]
        out.append(f"ALTER TABLE {t['sql']} ADD CONSTRAINT {t['pk_name']} PRIMARY KEY ({t['columns'][0]['name']});")
        for name, cols in t["uqs"]:
            out.append(f"ALTER TABLE {t['sql']} ADD CONSTRAINT {name} UNIQUE ({', '.join(cols)});")
        for name, expr in t["cks"]:
            out.append(f"ALTER TABLE {t['sql']} ADD CONSTRAINT {name} CHECK ({expr});")
    out.append("")
    for n in o["own"]:
        t = tables[n]
        for name, c in t["fks"]:
            if not c["ext"]:
                out.append(f"ALTER TABLE {t['sql']} ADD CONSTRAINT {name} FOREIGN KEY ({c['name']})"
                           f" REFERENCES {tables[c['ref']]['sql']} ({c['ref']}Key);")
    uxs = [(tables[n], ux) for n in o["own"] for ux in tables[n]["uxs"]] if seeds else []
    if uxs:
        out.append("")
        out.append("-- Unikalne tylko w części wierszy, np. jeden aktualny wiersz (unikalny indeks funkcyjny).")
        for t, (name, cond, ucols) in uxs:
            out.append(f"CREATE UNIQUE INDEX {name} ON {t['sql']} ({ux_expr(cond, ucols)});")
    seeds = seed_order(o["own"], tables) if seeds else []
    if seeds:
        out.append("")
        out.append("-- Przykładowe wiersze: w słownikach to warianty, o które pytaliśmy („jakie mogą być warianty?”).")
        for n in seeds:
            t = tables[n]
            cols = t["columns"]
            for i, r in enumerate(t["rows"], 1):
                vals = [str(i)] + [sql_value(c, v) for c, v in zip(cols[1:], r)]
                out.append(f"INSERT INTO {t['sql']} ({', '.join(c['name'] for c in cols)}) VALUES ({', '.join(vals)});")
        out.append("COMMIT;")
    return "\n".join(out) + "\n"


def sql_links(tables):
    out = ["-- Połączenia między organizmami: klucze obce do tabel z innych organizmów.",
           "-- Uruchom po plikach 01–18. Wygenerowane z narzedzia/organizmy.py.", ""]
    for o in ORGANIZMY:
        lines = []
        for n in o["own"]:
            for name, c in tables[n]["fks"]:
                if c["ext"]:
                    lines.append(f"ALTER TABLE {tables[n]['sql']} ADD CONSTRAINT {name} FOREIGN KEY ({c['name']})"
                                 f" REFERENCES {tables[c['ref']]['sql']} ({c['ref']}Key);")
        if lines:
            out.append(f"-- organizm {o['id']}: {o['title']}")
            out += lines
            out.append("")
    return "\n".join(out)


def sql_drop(tables):
    out = ["-- Usuwa wszystkie tabele organizmów (np. przed ponownym utworzeniem po poprawkach).",
           "-- Uwaga: kasuje też dane w tych tabelach.", ""]
    for o in reversed(ORGANIZMY):
        for n in reversed(o["own"]):
            out.append(f"DROP TABLE {tables[n]['sql']} CASCADE CONSTRAINTS PURGE;")
    return "\n".join(out) + "\n"


# ───────────── strona HTML ─────────────
def tchip(name, tables, org_id):
    t = tables[name]
    q = t["sql"]
    if t["org"] == org_id:
        return f'<button type="button" class="tchip" data-t="{q}">{q}</button>'
    return f'<a class="tchip ext" href="#o{t["org"]}/{q}" title="Organizm {t["org"]}">{q}</a>'


def key_cell(c, t, tables):
    out = []
    if c.get("pk"):
        out.append('<span class="kb kb-p">PK</span>')
    if "ref" in c:
        parent = tables[c["ref"]]
        target = (f'<a href="#o{parent["org"]}/{parent["sql"]}">{parent["sql"]}</a> '
                  f'<span class="dim">(organizm {parent["org"]})</span>' if c["ext"]
                  else f'<button type="button" class="linkish" data-t="{parent["sql"]}">{parent["sql"]}</button>')
        out.append(f'<span class="kb kb-f">FK</span> → {target}')
    if any(c["name"] in u for _, u in t["uqs"]):
        out.append('<span class="kb kb-u">UQ</span>')
    return " ".join(out) or '<span class="dim">–</span>'


def value_label(tables, ref, key):
    t = tables[ref]
    first = t["rows"][key - 1][0]
    return f"{key} · {first}"


def rows_block(t, tables):
    if not t["rows"]:
        return ""
    data_cols = t["columns"][1:]
    if len(data_cols) == 1:
        chips = "".join(f'<li><span class="vk">{i}</span>{esc(r[0])}</li>' for i, r in enumerate(t["rows"], 1))
        return f'<div class="vals"><p class="vals-h">Warianty (wiersze w tabeli)</p><ul class="vchips">{chips}</ul></div>'
    head = "".join(f'<th class="mono">{esc(c["name"])}</th>' for c in t["columns"])
    body = []
    for i, r in enumerate(t["rows"], 1):
        cells = [f'<td class="mono">{i}</td>']
        for c, v in zip(data_cols, r):
            if v is None:
                cells.append('<td class="dim">pusta</td>')
            elif "ref" in c:
                cells.append(f"<td>{esc(value_label(tables, c['ref'], v))}</td>")
            else:
                cells.append(f"<td>{esc(v)}</td>")
        body.append("<tr>" + "".join(cells) + "</tr>")
    return (f'<div class="vals"><p class="vals-h">Przykładowe wiersze</p><div class="tscroll"><table class="vt">'
            f'<thead><tr>{head}</tr></thead><tbody>{"".join(body)}</tbody></table></div></div>')


def grp(n):
    """Liczba z odstępami między tysiącami: 5 000, 1 000 000."""
    return f"{n:,}".replace(",", "\u00a0")


def table_card(t, tables):
    kind = f'<span class="badge">{esc(KIND_LABEL[t["kind"]])}</span>' if t["kind"] else ""
    rows = []
    for c in t["columns"]:
        req = '<span class="req" title="wymagana">*</span>' if not c["null"] else '<span class="req"></span>'
        rows.append(f'<tr><td class="mono cname">{req}{esc(c["name"])}</td><td class="mono ctype">{esc(c["type"])}</td>'
                    f'<td class="ckey">{key_cell(c, t, tables)}</td><td>{esc(c["desc"])}</td></tr>')
    extra = []
    if t["uxs"]:
        conds = "; ".join(f'<code>{esc(", ".join(u) or "jeden wiersz")}</code> gdy <code>{esc(cond)}</code>'
                          for _, cond, u in t["uxs"])
        extra.append(f'<p class="cnote">Unikalne tylko w części wierszy: {conds}</p>')
    if t["cks"]:
        conds = "; ".join(f'<code>{esc(expr)}</code>' for _, expr in t["cks"])
        extra.append(f'<p class="cnote">Warunki poprawności: {conds}</p>')
    return (f'<article class="tcard" id="t-{t["sql"]}" data-t="{t["sql"]}">'
            f'<header class="tcard-h"><h3 class="mono">{esc(t["sql"])}</h3>{kind}</header>'
            f'<p class="tdesc">{esc(t["desc"])}</p>'
            f'<p class="tsize">Szacunek: do {grp(t["rows_est"])} wierszy → klucz <span class="mono">NUMBER({t["digits"]})</span>'
            f' (do {grp(10 ** t["digits"] - 1)})</p>'
            f'<div class="tscroll"><table class="ct"><thead><tr><th>Kolumna</th><th>Typ</th><th>Klucz</th><th>Opis</th>'
            f'</tr></thead><tbody>{"".join(rows)}</tbody></table></div>'
            f'{"".join(extra)}{rows_block(t, tables)}</article>')


# ───────────── opisy organizmów (opisy_organizmow.py) ─────────────
CODE = re.compile(r"`([^`]+)`")
KIND_COUNT = {
    "słownik": ("słownik", "słowniki", "słowników"),
    "łącząca": ("łącząca", "łączące", "łączących"),
    "historia": ("historia", "historie", "historii"),
    "zdarzenia": ("dziennik zdarzeń", "dzienniki zdarzeń", "dzienników zdarzeń"),
    "migawka": ("stan na dzień", "stany na dzień", "stanów na dzień"),
    "przypisanie": ("przypisanie w czasie", "przypisania w czasie", "przypisań w czasie"),
    "zbiorcza": ("tabela zbiorcza", "tabele zbiorcze", "tabel zbiorczych"),
}


def rich(s):
    """Tekst opisu: `kod` staje się <code>."""
    return CODE.sub(lambda m: f"<code>{m.group(1)}</code>", esc(s))


def num(n, forms):
    one, few, many = forms
    word = one if n == 1 else few if n % 10 in (2, 3, 4) and n % 100 not in (12, 13, 14) else many
    return f"{n} {word}"


def tref(t):
    return (f'<a class="tref" href="#o{t["org"]}/{t["sql"]}" title="{esc(t["sql"])} – organizm {t["org"]}">'
            f'{esc(t["name"])}</a>')


def check_desc(tables, warnings):
    """Opis ma pokrywać tabele organizmu, a nazwy w `kodzie` mają istnieć w modelu."""
    known = set(tables) | {c["name"] for t in tables.values() for c in t["columns"]}
    known |= {a for a, _ in SCHEMAT_PROWADZACEGO}  # nazwy ze schematu z zajęć, np. PlatformAPIData

    def words(texts, where):
        for s in texts:
            for code in CODE.findall(s):
                for w in re.findall(r"\b[A-Z][a-z]+(?:[A-Z][A-Za-z]*)+\b", code):
                    if w not in known:
                        warnings.append(f"{where}: w opisie jest {w}, a nie ma takiej tabeli ani kolumny")

    words(KONWENCJE + [x for pair in WSPOLNE for x in pair], "opisy wspólne")
    for title, text, names in WNIOSKI:
        warnings += [f"wnioski „{title}”: nie ma tabeli {n}" for n in names if n not in tables]
        words([text], f"wnioski „{title}”")
    for o in ORGANIZMY:
        d = OPISY.get(o["id"])
        if not d:
            warnings.append(f"organizm {o['id']}: brak opisu w opisy_organizmow.py")
            continue
        described = [row[0] for row in d["tabele"]]
        warnings += [f"organizm {o['id']}: opis pomija tabelę {n}" for n in o["own"] if n not in described]
        warnings += [f"organizm {o['id']}: opis tabeli {n}, której nie ma w organizmie" for n in described
                     if n not in o["own"]]
        words([d["skrot"]] + [x for pair in d["decyzje"] for x in pair] + d["luki"], f"organizm {o['id']}")
    check_examples(tables, warnings, known)
    check_flow(tables, warnings, known)
    # nazwy tabel z przedrostkiem w danych startowych (np. słownik AuditedObjectType) muszą pasować do numeru organizmu
    for t in tables.values():
        for r in t["rows"] or []:
            for v in r if isinstance(r, tuple) else (r,):
                for m in re.finditer(r"\bORG(\d\d)_(\w+)", str(v)):
                    if m.group(2) not in tables or tables[m.group(2)]["sql"] != m.group(0):
                        warnings.append(f"{t['name']}: wartość {m.group(0)} nie pasuje do nazwy tabeli w bazie")


# ───────────── przykład na danych przy każdej tabeli (przyklady.py) ─────────────
LABEL_MAX = 40


def example_rows(t):
    """Wiersze przykładu z kluczem na początku: wiersze startowe (i „dodatkowe”) albo wiersze z przyklady.py."""
    p = PRZYKLADY.get(t["name"], {})
    if t["rows"]:
        return [(i, *r) for i, r in enumerate(t["rows"], 1)] + [tuple(r) for r in p.get("dodatkowe", [])]
    return [tuple(r) for r in (p.get("wiersze") or [])]


def ex_row(tables, name, key):
    return next((r for r in example_rows(tables[name]) if r[0] == key), None)


def row_label(tables, name, key, depth=0):
    """Krótki podpis wiersza do pokazania obok numeru klucza obcego, np. „pracuj.pl”."""
    t = tables[name]
    r = ex_row(tables, name, key)
    if r is None:
        return None
    vals = dict(zip((c["name"] for c in t["columns"]), r))
    fmt = ETYKIETY.get(name)
    if fmt is None:
        col = next((c["name"] for c in t["columns"][1:] if c["name"].endswith("Name") and "ref" not in c), None)
        text = "" if col is None or vals[col] is None else str(vals[col])
    else:
        def sub(m):
            col, follow = m.group(1), m.group(2)
            v = vals[col]
            if v is None:
                return ""
            if follow and depth < 2:
                ref = next(c["ref"] for c in t["columns"] if c["name"] == col)
                return row_label(tables, ref, v, depth + 1) or str(v)
            return str(v)
        text = re.sub(r"\{(\w+)(>?)\}", sub, fmt).strip()
    if not text:
        return None
    return text if len(text) <= LABEL_MAX else text[:LABEL_MAX - 1].rstrip() + "…"


def ex_cell(tables, c, v):
    if v is None:
        return '<td class="mn">puste</td>'
    if "ref" in c:
        label = row_label(tables, c["ref"], v)
        if not label:
            return f"<td>{v}</td>"
        # podpis z własnym nawiasem, np. „Brak odpowiedzi (cisza)”, bez nawiasu w nawiasie
        label = f"– {esc(label)}" if "(" in label else f"({esc(label)})"
        cls = ' class="long-fk"' if len(label) > 24 else ""
        return f'<td{cls}>{v} <span class="mn">{label}</span></td>'
    if isinstance(v, float):
        return "<td>" + f"{v:.4f}".rstrip("0").rstrip(".").replace(".", ",") + "</td>"
    s = str(v)
    return f'<td class="long">{esc(s)}</td>' if len(s) > 40 else f"<td>{esc(s)}</td>"


def example_cols(t):
    p = PRZYKLADY.get(t["name"], {})
    return p.get("pokaz") or [c["name"] for c in t["columns"] if c["type"] != "CLOB"]


def example_html(name, tables):
    """Przykład na danych pod opisem tabeli: zdanie wstępu, mała tabelka z wierszami i wyjaśnienie."""
    p = PRZYKLADY.get(name)
    if not p:
        return ""
    t = tables[name]
    rows = example_rows(t)
    if p.get("klucze"):
        rows = [r for r in rows if r[0] in p["klucze"]]
    names = [c["name"] for c in t["columns"]]
    show = example_cols(t)
    idx = [names.index(n) for n in show]
    limit = p.get("ile") or len(rows)
    why = p.get("znaczy")
    head = "".join(f"<th>{esc(n)}</th>" for n in show) + ("<th>co to znaczy</th>" if why else "")
    body = []
    rows = [r for r in rows if len(r) == len(names)]  # zła liczba wartości – ostrzeżenie daje check_examples
    for j, r in enumerate(rows[:limit]):
        cells = "".join(ex_cell(tables, t["columns"][i], r[i]) for i in idx)
        if why:
            cells += f"<td>{rich(why[j])}</td>"
        body.append(f"<tr>{cells}</tr>")
    rest = len(rows) - limit
    if rest > 0:
        body.append(f'<tr><td class="mn" colspan="{len(show) + bool(why)}">… i jeszcze '
                    f'{num(rest, ("wiersz", "wiersze", "wierszy"))}</td></tr>')
    notes = [n for n, ok in (("wybrane kolumny", len(show) < len(names)), ("wybrane wiersze", bool(p.get("klucze")))) if ok]
    caption = t["sql"] + (f" ({', '.join(notes)})" if notes else "")
    return (f'<div class="ex-data"><p class="ex-h">{rich(p["wstep"])}</p>'
            f'<div class="tscroll"><table class="vt ex-t"><caption>{esc(caption)}</caption>'
            f'<thead><tr>{head}</tr></thead><tbody>{"".join(body)}</tbody></table></div>'
            f'<p class="ex-h">{rich(p["koniec"])}</p></div>')


def check_examples(tables, warnings, known):
    """Każda tabela ma przykład; wiersze pasują do kolumn, wymagane są wypełnione, klucze obce wskazują na wiersze."""
    for n in PRZYKLADY:
        if n not in tables:
            warnings.append(f"przykład dla tabeli {n}, której nie ma w modelu")
    for n, t in tables.items():
        p = PRZYKLADY.get(n)
        if not p:
            warnings.append(f"tabela {n}: brak przykładu na danych (przyklady.py)")
            continue
        where = f"przykład {n}"
        if t["rows"] and p.get("wiersze"):
            warnings.append(f"{where}: tabela ma wiersze startowe – przykład je bierze, dopisz tylko „dodatkowe”")
        if not t["rows"] and p.get("dodatkowe"):
            warnings.append(f"{where}: „dodatkowe” są tylko dla tabel z wierszami startowymi")
        rows = example_rows(t)
        if not rows:
            warnings.append(f"{where}: brak wierszy")
        keys = [r[0] for r in rows]
        if len(set(keys)) != len(keys):
            warnings.append(f"{where}: powtórzony klucz")
        for r in rows:
            if len(r) != len(t["columns"]):
                warnings.append(f"{where}: wiersz {r[0]} ma {len(r)} wartości, a tabela {len(t['columns'])} kolumn")
                continue
            for c, v in zip(t["columns"], r):
                if v is None and not c["null"]:
                    warnings.append(f"{where}: wiersz {r[0]}: pusta wymagana kolumna {c['name']}")
                elif v is not None and "ref" in c and ex_row(tables, c["ref"], v) is None:
                    warnings.append(f"{where}: wiersz {r[0]}: {c['name']} = {v}, a w przykładzie {c['ref']} nie ma "
                                    f"takiego wiersza")
                elif c.get("flag") and v not in (0, 1, None):
                    warnings.append(f"{where}: wiersz {r[0]}: flaga {c['name']} = {v}")
        names = [c["name"] for c in t["columns"]]
        for col in p.get("pokaz") or []:
            if col not in names:
                warnings.append(f"{where}: w „pokaz” jest {col}, a nie ma takiej kolumny")
        if len(example_cols(t)) > 9:
            warnings.append(f"{where}: za dużo kolumn ({len(example_cols(t))}) – wybierz je w „pokaz”")
        shown = [r for r in rows if not p.get("klucze") or r[0] in p["klucze"]][:p.get("ile") or None]
        if p.get("znaczy") and len(p["znaczy"]) != len(shown):
            warnings.append(f"{where}: „znaczy” ma {len(p['znaczy'])} zdań, a pokazanych wierszy jest {len(shown)}")
        for text in (p["wstep"], p["koniec"]):
            for code in CODE.findall(text):
                for w in re.findall(r"\b[A-Z][a-z]+(?:[A-Z][A-Za-z]*)+\b", code):
                    if w not in known:
                        warnings.append(f"{where}: w tekście jest {w}, a nie ma takiej tabeli ani kolumny")


def sql_examples(tables):
    """Skrypt INSERT ze wszystkimi przykładami (bez wierszy startowych z plików organizmów) – do sprawdzenia w bazie."""
    out = ["-- Przykłady na danych ze strony organizmy.html: te same wiersze, które są w opisach tabel.",
           "-- Uruchom po plikach 01–19 (wiersze startowe słowników są już w nich); plik 99 nie jest potrzebny.",
           "-- Każdy wiersz ma ustalony klucz, więc skrypt da się uruchomić tylko raz (drugi raz: naruszenie klucza).", ""]
    for n in seed_order(list(tables), tables, all_tables=True):
        t = tables[n]
        p = PRZYKLADY.get(n, {})
        rows = p.get("dodatkowe", []) if t["rows"] else (p.get("wiersze") or [])
        for r in rows:
            vals = []
            for c, v in zip(t["columns"], r):
                vals.append(sql_value(c, v))
            out.append(f"INSERT INTO {t['sql']} ({', '.join(c['name'] for c in t['columns'])}) VALUES ({', '.join(vals)});")
    out.append("COMMIT;")
    return "\n".join(out) + "\n"


def desc_plain(o, tables):
    d = OPISY[o["id"]]
    about = "".join(f"<p>{rich(p)}</p>" for p in d["o_czym"])
    rows = "".join(f'<div><dt><b>{esc(name_pl)}</b> {tref(tables[n])}</dt><dd><p class="dd-t">{rich(text)}</p>{example_html(n, tables)}</dd></div>'
                   for n, name_pl, text in d["tabele"] if n in tables)
    return (f'<div class="dv dv-prosto"><p class="dv-h">Dla każdego</p>'
            f'<h4 class="dh">O czym jest ten organizm</h4>{about}'
            f'<h4 class="dh">Przykład</h4><p class="example">{rich(d["przyklad"])}</p>'
            f'<h4 class="dh">Co zapisujemy – tabela po tabeli</h4><dl class="dl">{rows}</dl>'
            f'<p class="hint">Nie znasz jakiegoś słowa? Zajrzyj do <a href="#opisy/slowniczek">słowniczka</a>.</p></div>')


def org_stats(o, tables):
    ts = [tables[n] for n in o["own"]]
    kinds = [num(sum(1 for t in ts if t["kind"] == k), forms) for k, forms in KIND_COUNT.items()
             if any(t["kind"] == k for t in ts)]
    fks = [c for t in ts for _, c in t["fks"]]
    ext = sum(1 for c in fks if c["ext"])
    return " · ".join([
        num(len(ts), ("tabela", "tabele", "tabel")) + (f" ({', '.join(kinds)})" if kinds else ""),
        num(len(fks), ("klucz obcy", "klucze obce", "kluczy obcych")) + (f", w tym {ext} do innych organizmów" if ext else ""),
        num(sum(len(t["uqs"]) for t in ts), ("klucz unikalny", "klucze unikalne", "kluczy unikalnych")),
        num(sum(len(t["cks"]) for t in ts), ("warunek CHECK", "warunki CHECK", "warunków CHECK")),
        num(sum(len(t["uxs"]) for t in ts), ("indeks unikalny warunkowy", "indeksy unikalne warunkowe",
                                             "indeksów unikalnych warunkowych")),
        num(sum(len(t["rows"] or []) for t in ts), ("wiersz startowy", "wiersze startowe", "wierszy startowych")),
    ])


def fk_label(t, c, tables):
    p = tables[c["ref"]]
    label = tref(p)
    if c["name"] != c["ref"] + "Key":
        label = f'<code>{esc(c["name"])}</code> → {label}'
    notes = ["1:1" if c.get("unique") else "N:1"]
    if c["ref"] == t["name"]:
        notes.append("ta sama tabela")
    if c["null"]:
        notes.append("opcjonalny")
    if c["ext"]:
        notes.append(f"organizm {p['org']}")
    return f'{label} <span class="dim">({", ".join(notes)})</span>'


def rel_items(o, tables):
    items = []
    for n in o["own"]:
        t = tables[n]
        if not t["fks"]:
            continue
        line = f'{tref(t)} → ' + "; ".join(fk_label(t, c, tables) for _, c in t["fks"])
        if t["kind"] in ("łącząca", "przypisanie") and len(t["fks"]) == 2:
            (_, a), (_, b) = t["fks"]
            if not a.get("unique") and not b.get("unique"):
                line += f' <span class="mn">= {tref(tables[a["ref"]])} M:N {tref(tables[b["ref"]])}</span>'
            elif a.get("unique") != b.get("unique"):
                one, many = (b, a) if a.get("unique") else (a, b)
                line += f' <span class="mn">= {tref(tables[one["ref"]])} 1:N {tref(tables[many["ref"]])}</span>'
        items.append(f"<li>{line}</li>")
    return "".join(items)


def deps_html(o, tables):
    uses = [(tables[n], c) for n in o["own"] for _, c in tables[n]["fks"] if c["ext"]]
    used = sorted(((t, c) for t in tables.values() if t["org"] != o["id"]
                   for _, c in t["fks"] if tables[c["ref"]]["org"] == o["id"]),
                  key=lambda tc: (tc[0]["org"], tc[0]["name"]))
    out = []
    if uses:
        lines = "".join(f'<li>{tref(t)}.<code>{esc(c["name"])}</code> → {tref(tables[c["ref"]])} '
                        f'<span class="dim">(organizm {tables[c["ref"]]["org"]})</span></li>' for t, c in uses)
        out.append(f'<p>Korzysta z tabel innych organizmów (klucze w pliku 99):</p><ul class="tl">{lines}</ul>')
    else:
        out.append("<p>Nie korzysta z tabel innych organizmów.</p>")
    if used:
        lines = "".join(f'<li><span class="dim">organizm {t["org"]}:</span> {tref(t)}.<code>{esc(c["name"])}</code> → '
                        f'{tref(tables[c["ref"]])}</li>' for t, c in used)
        out.append(f'<p>Korzystają z niego:</p><ul class="tl">{lines}</ul><p class="hint">Zmiana klucza albo usunięcie '
                   f'tych tabel wymaga zmian w tych organizmach i w pliku 99.</p>')
    else:
        out.append("<p>Żaden inny organizm z niego nie korzysta.</p>")
    return "".join(out)


def desc_tech(o, tables):
    d = OPISY[o["id"]]
    dec = "".join(f'<li><span class="dec-a">{rich(a)}</span> → {rich(b)}</li>' for a, b in d["decyzje"])
    gaps = "".join(f"<li>{rich(x)}</li>" for x in d["luki"])
    gaps = f'<h4 class="dh">Czego baza jeszcze nie pilnuje</h4><ul class="tl">{gaps}</ul>' if gaps else ""
    rel = rel_items(o, tables)
    rel = f'<h4 class="dh">Relacje</h4><ul class="tl">{rel}</ul>' if rel else ""
    return (f'<div class="dv dv-tech"><p class="dv-h">Dla technicznych</p>'
            f'<p>{rich(d["skrot"])}</p><p class="stats">{org_stats(o, tables)}</p>{rel}'
            f'<h4 class="dh">Decyzje i skutki</h4><ul class="tl">{dec}</ul>{gaps}'
            f'<h4 class="dh">Zależności między organizmami</h4>{deps_html(o, tables)}</div>')


def desc_block(o, tables):
    if o["id"] not in OPISY:
        return ""
    return (f'<section class="desc" aria-labelledby="d-o{o["id"]}"><div class="desc-bar">'
            f'<h3 class="eyebrow" id="d-o{o["id"]}">Opis organizmu</h3>'
            f'<div class="seg" role="group" aria-label="Wersja opisu">'
            f'<button type="button" data-set-desc="prosto" aria-pressed="false">Dla każdego</button>'
            f'<button type="button" data-set-desc="tech" aria-pressed="false">Dla technicznych</button>'
            f'<button type="button" data-set-desc="brak" aria-pressed="false">Ukryj</button></div>'
            f'<a class="doc-link" href="#opisy/o{o["id"]}">Wszystkie opisy jako dokument →</a></div>'
            f'{desc_plain(o, tables)}{desc_tech(o, tables)}</section>')


def doc_org(o, tables):
    if o["id"] not in OPISY:
        return ""
    return (f'<article class="doc-org" id="opis-o{o["id"]}" aria-labelledby="hd-o{o["id"]}">'
            f'<h3 class="doc-h" id="hd-o{o["id"]}"><span class="onum">{o["id"]}</span>{esc(o["title"])}</h3>'
            f'<p class="doc-short">{esc(o["short"])}</p>{desc_plain(o, tables)}{desc_tech(o, tables)}'
            f'<div class="doc-ask"><b>{"Pytanie" if len(o["questions"]) == 1 else "Pytania"} do prowadzącego:</b>'
            f'{questions_html(o)}</div>'
            f'<p class="doc-more"><a href="#o{o["id"]}">Diagram, kolumny i SQL tego organizmu →</a></p></article>')


def doc_view(tables):
    toc, stages = [], []
    for key, name in ETAPY.items():
        orgs = [o for o in ORGANIZMY if o["stage"] == key]
        rng = f"organizm {orgs[0]['id']}" if len(orgs) == 1 else f"organizmy {orgs[0]['id']}–{orgs[-1]['id']}"
        items = "".join(f'<li value="{o["id"]}"><a href="#opisy/o{o["id"]}">{esc(o["title"])}</a></li>' for o in orgs)
        toc.append(f'<li><a href="#opisy/etap-{key}"><b>{key}. {esc(name)}</b></a><ol>{items}</ol></li>')
        stages.append(f'<section class="doc-stage" id="opis-etap-{key}" aria-labelledby="hs-{key}">'
                      f'<h2 class="stage-h" id="hs-{key}"><span class="stage-k">{key}</span>{esc(name)}</h2>'
                      f'<p class="stage-d">{esc(ETAPY_OPIS[key])} <span class="dim">({rng})</span></p>'
                      f'{"".join(doc_org(o, tables) for o in orgs)}</section>')
    gloss = "".join(f"<div><dt>{esc(a)}</dt><dd>{esc(b)}</dd></div>" for a, b in SLOWNICZEK)
    conv = "".join(f"<li>{rich(x)}</li>" for x in KONWENCJE)
    common = "".join(f'<li><span class="dec-a">{rich(a)}</span> → {rich(b)}</li>' for a, b in WSPOLNE)
    po_co = "".join(f"<p>{esc(p)}</p>" for p in WSTEP["po_co"])
    return f'''
<section class="view doc" id="opisy" aria-labelledby="h-opisy">
  <nav class="crumbs" aria-label="Nawigacja"><a class="back" href="#start">← Wszystkie organizmy</a></nav>
  <p class="eyebrow">Projekt bazy danych · opisy organizmów</p>
  <h1 class="h1" id="h-opisy" tabindex="-1">Opisy organizmów</h1>
  <p class="lede">{esc(WSTEP["lede"])}</p>
  <div class="doc-bar">
    <div class="seg" role="group" aria-label="Która wersja opisów">
      <button type="button" data-set-doc="prosto" aria-pressed="false">Dla każdego</button>
      <button type="button" data-set-doc="tech" aria-pressed="false">Dla technicznych</button>
      <button type="button" data-set-doc="oba" aria-pressed="false">Obie wersje</button></div>
    <button type="button" class="tbtn" data-print>Drukuj albo zapisz jako PDF</button>
  </div>
  <nav class="toc" aria-label="Spis treści"><ol class="toc-l">{"".join(toc)}
    <li><a href="#opisy/wnioski"><b>Co zmieniliśmy po uwagach prowadzącego</b></a></li>
    <li><a href="#opisy/slowniczek"><b>Słowniczek</b></a></li></ol></nav>
  <section class="dv dv-prosto doc-intro" aria-labelledby="h-po-co"><p class="dv-h">Dla każdego</p>
    <h2 class="h2" id="h-po-co">Po co jest ta baza</h2>{po_co}
    <h3 class="dh">Jeden przykład przez cały dokument</h3><p class="example">{esc(WSTEP["przyklad"])}</p></section>
  <section class="dv dv-tech doc-intro" aria-labelledby="h-konw"><p class="dv-h">Dla technicznych</p>
    <h2 class="h2" id="h-konw">Konwencje</h2><ul class="tl">{conv}</ul>
    <h3 class="dh">Decyzje wspólne dla wszystkich organizmów</h3><ul class="tl">{common}</ul></section>
  {lessons_html("opis")}
  {"".join(stages)}
  <section class="doc-gloss" id="opis-slowniczek" aria-labelledby="h-gloss">
    <h2 class="h2" id="h-gloss">Słowniczek</h2>
    <p class="hint">Słowa, które pojawiają się w opisach – wyjaśnione bez wiedzy o bazach danych.</p>
    <dl class="dl gloss">{gloss}</dl></section>
</section>'''


def merged_note(o):
    if not o["merged"]:
        return ""
    a, b = o["merged"][0], o["merged"][-1]
    return f' · połączony z dawnych organizmów {a}–{b}'


def questions_html(o):
    q = o["questions"]
    if len(q) == 1:
        return f"<p>{esc(q[0])}</p>"
    return '<ol class="plain">' + "".join(f"<li>{esc(x)}</li>" for x in q) + "</ol>"


def lessons_html(where):
    """Wnioski z uwag prowadzącego i co zmieniliśmy w modelu.
    where="start": krótka lista na przeglądzie; where="opis": pełny tekst w dokumencie z opisami."""
    if where == "start":
        items = "".join(f"<li>{esc(title)}</li>" for title, _, _ in WNIOSKI)
        return (f'<section class="lessons lessons-short" id="start-wnioski" aria-labelledby="h-wn-start">'
                f'<h3 class="eyebrow" id="h-wn-start">Co zmieniliśmy po uwagach prowadzącego</h3>'
                f'<ol class="lessons-l">{items}</ol>'
                f'<p class="doc-more"><a href="#opisy/wnioski">Każda zmiana z opisem i tabelami, których dotyczy →</a></p>'
                f'</section>')
    items = []
    for title, text, names in WNIOSKI:
        refs = ", ".join(tref(TABLES[n]) for n in names if n in TABLES)
        refs = f'<p class="lesson-t">Tabele: {refs}</p>' if refs else ""
        items.append(f"<li><b>{esc(title)}</b><p>{rich(text)}</p>{refs}</li>")
    return (f'<section class="doc-intro lessons" id="opis-wnioski" aria-labelledby="h-wn-opis">'
            f'<h2 class="h2" id="h-wn-opis">Co zmieniliśmy po uwagach prowadzącego</h2>'
            f'<p class="stage-d">{esc(WNIOSKI_WSTEP)}</p><ol class="lessons-l">{"".join(items)}</ol></section>')


def org_section(o, tables, warnings):
    i = ORGANIZMY.index(o)
    prev_o = ORGANIZMY[i - 1] if i > 0 else None
    next_o = ORGANIZMY[i + 1] if i + 1 < len(ORGANIZMY) else None
    pn = (f'<a class="pn" href="#o{prev_o["id"]}">← {prev_o["id"]}. {esc(prev_o["title"])}</a>' if prev_o
          else '<span></span>')
    nn = (f'<a class="pn nx" href="#o{next_o["id"]}">{next_o["id"]}. {esc(next_o["title"])} →</a>' if next_o
          else '<a class="pn nx" href="#start">Przegląd wszystkich →</a>')
    variants = "".join(
        f'<li><p>{esc(v["text"])}</p><p class="vt-to"><span class="arrow" aria-hidden="true">→</span> '
        f'{" ".join(tchip(tn, tables, o["id"]) for tn in v["tables"])}</p></li>' for v in o["variants"])
    ext = ""
    if o["ext"]:
        items = "".join(
            f'<li><a href="#o{tables[e]["org"]}/{tables[e]["sql"]}" class="mono">{tables[e]["sql"]}</a> – organizm {tables[e]["org"]}: '
            f'{esc(next(p["title"] for p in ORGANIZMY if p["id"] == tables[e]["org"]))}</li>' for e in o["ext"])
        ext = (f'<section class="block"><h3 class="eyebrow">Połączenia z innymi organizmami</h3>'
               f'<p class="hint">Szare ramki na diagramie. Klucze obce do nich są w pliku 99_polaczenia_miedzy_organizmami.sql, '
               f'bo te organizmy nie są jeszcze połączone.</p><ul class="plain">{items}</ul></section>')
    maps = "".join(f'<li><a href="index.html#warstwa-{m["layer"]}">Warstwa {m["layer"]}</a> – {esc(m["what"])}</li>'
                   for m in o["map"])
    cards = "".join(table_card(tables[tn], tables) for tn in o["own"])
    sql = esc(sql_organism(o, tables))
    stage = ETAPY[o["stage"]]
    db_hint = (f'<p class="db-hint">W bazie Oracle wpisz <b class="mono">{prefix(o["id"])}</b> w wyszukiwarkę tabel '
               f'(Database Actions → Navigator), żeby zobaczyć tylko tabele tego organizmu.</p>'
               if PRZEDROSTEK_TABEL else "")
    return f'''
<section class="view org" id="o{o["id"]}" data-org="{o["id"]}" aria-labelledby="h-o{o["id"]}">
  <nav class="crumbs" aria-label="Nawigacja organizmów"><a class="back" href="#start">← Wszystkie organizmy</a>
    <span class="crumb-pn">{pn}{nn}</span></nav>
  <p class="eyebrow">Organizm {o["id"]} · {o["stage"]}. {esc(stage)}{merged_note(o)}</p>
  <h2 class="h1" id="h-o{o["id"]}" tabindex="-1">{esc(o["title"])}</h2>
  <p class="lede">{esc(o["short"])}</p>{db_hint}
  {desc_block(o, tables)}
  <div class="qa">
    <section class="qa-box"><h3 class="eyebrow">Co to jest w szerszym kontekście?</h3><p>{esc(o["context"])}</p></section>
    <section class="qa-box"><h3 class="eyebrow">Jakie mogą być warianty? → tabele</h3><ul class="variants">{variants}</ul></section>
  </div>
  <section class="block">
    <div class="dg-bar"><h3 class="eyebrow">Diagram tabel</h3>
      <button type="button" class="tbtn zoom" aria-pressed="false">Pełny rozmiar</button></div>
    <div class="dg">{render_svg(o, tables, warnings)}</div>
    <p class="sel" aria-live="polite"><span class="dim">Kliknij tabelę na diagramie, żeby zobaczyć jej opis i połączenia.</span></p>
  </section>
  <aside class="ask"><h3 class="eyebrow">{"Pytanie" if len(o["questions"]) == 1 else "Pytania"} do prowadzącego</h3>{questions_html(o)}</aside>
  <section class="block"><h3 class="eyebrow">Tabele organizmu ({len(o["own"])})</h3><div class="cards">{cards}</div></section>
  {ext}
  <section class="block"><h3 class="eyebrow">Na mapie warstw</h3><ul class="plain">{maps}</ul></section>
  <details class="sqlbox"><summary>SQL tego organizmu – do Oracle</summary>
    <div class="sql-bar"><span class="hint mono">sql/organizmy/{o["id"]:02d}_{slug(o["title"])}.sql</span>
    <button type="button" class="tbtn copy">Kopiuj SQL</button></div>
    <p class="hint">Do programu Data Modeler (File → Import → DDL File) bierz plik bez przykładowych wierszy: <span class="mono">sql/organizmy/data_modeler/{o["id"]:02d}_{slug(o["title"])}.sql</span> – <a href="#start/data-modeler">jak otworzyć diagram</a>.</p><pre class="sql"><code>{sql}</code></pre></details>
  <nav class="pn-bottom" aria-label="Poprzedni i następny organizm">{pn}{nn}</nav>
</section>'''


DATA_MODELER = '''<section class="block" id="start-data-modeler" aria-labelledby="h-dm">
    <h3 class="eyebrow" id="h-dm">Diagram w Oracle Data Modeler – jak na zajęciach</h3>
    <div class="qa">
      <section class="qa-box"><h4 class="dh">W przeglądarce, bez instalowania</h4>
        <ol class="steps"><li>Zaloguj się do Database Actions (konto GHOSTJOB).</li>
        <li>Na stronie startowej (Launchpad) wybierz zakładkę <b>Development</b> → <b>Data Modeler</b>.</li>
        <li>W zakładce <b>Diagrams</b> kliknij <b>New Diagram</b>.</li>
        <li>W zakładce <b>Navigator</b> wybierz tabele i wpisz w wyszukiwarkę np. <span class="mono">ORG01_</span> (organizm 1).</li>
        <li>Przeciągnij tabele na diagram albo kliknij tabelę prawym przyciskiem → <b>Add Object with dependencies to Diagram</b> (doda też tabele połączone z nią kluczami).</li></ol>
        <p class="hint">Linie między tabelami pojawią się same, bo klucze obce są już w bazie. Diagram zapisuje się w bazie (przy pierwszym użyciu Data Modeler zakłada tabelę <span class="mono">OSDDMW_DIAGRAMS</span>), więc cały zespół widzi te same diagramy.</p></section>
      <section class="qa-box"><h4 class="dh">W programie Oracle SQL Developer Data Modeler (jak na zdjęciu z zajęć)</h4>
        <ol class="steps"><li>Wybierz <b>File → Import → DDL File</b>, kliknij <b>+</b> i wskaż plik organizmu z folderu <span class="mono">sql/organizmy/data_modeler/</span>, np. <span class="mono">01_zrodlo_danych_platforma_api_i_endpointy.sql</span>.</li>
        <li>Jeśli program zapyta o rodzaj bazy, wybierz Oracle Database (najnowszą wersję z listy) i zatwierdź <b>OK</b> – powstanie model relacyjny z diagramem.</li>
        <li>Jeśli tabele nachodzą na siebie: prawy klik na tle diagramu → <b>Auto Layout</b>.</li></ol>
        <p class="hint">Pliki w <span class="mono">data_modeler/</span> mają same tabele i klucze – bez przykładowych wierszy i bez indeksów „jeden aktualny” (te są w zwykłych plikach organizmów). Plik <span class="mono">wszystkie_organizmy.sql</span> daje cały model naraz, razem z kluczami między organizmami.</p></section>
    </div>
    <p class="hint">Kroki według dokumentacji Oracle – nie sprawdziliśmy ich jeszcze w samym programie.</p></section>'''


def overview(tables):
    groups = []
    for key, name in ETAPY.items():
        cards = []
        for o in [p for p in ORGANIZMY if p["stage"] == key]:
            names = ", ".join(tables[n]["sql"] for n in o["own"])
            merged = (f'<span class="omerged">połączony z dawnych {o["merged"][0]}–{o["merged"][-1]}</span>'
                      if o["merged"] else "")
            cards.append(f'<a class="ocard" href="#o{o["id"]}"><span class="onum">{o["id"]}</span>{merged}'
                         f'<span class="otitle">{esc(o["title"])}</span><span class="oshort">{esc(o["short"])}</span>'
                         f'<span class="otabs mono">{len(o["own"])} tabel: {esc(names)}</span></a>')
        groups.append(f'<section class="stage"><h3 class="stage-h"><span class="stage-k">{key}</span>{esc(name)}</h3>'
                      f'<div class="ocards">{"".join(cards)}</div></section>')
    lecturer = []
    for a, b in SCHEMAT_PROWADZACEGO:
        in_db = (f' <span class="dim">(w bazie <span class="mono">{tables[a]["sql"]}</span>)</span>'
                 if a in tables and tables[a]["sql"] != a else "")
        lecturer.append(f'<li><span class="mono">{esc(a)}</span>{in_db} – {esc(b)}</li>')
    lecturer = "".join(lecturer)
    todo = "".join(f'<li><b>{esc(a)}</b> <span class="dim">(warstwa {w}: {esc(z)})</span></li>' for a, w, z in DO_ROZPISANIA)
    todo = (f'<section class="block"><h3 class="eyebrow">Jeszcze nierozpisane – tym samym sposobem</h3>'
            f'<ul class="plain">{todo}</ul></section>' if DO_ROZPISANIA else
            '<section class="block"><h3 class="eyebrow">Cała mapa rozpisana</h3><p class="hint">Wszystkie zbiory z mapy '
            'warstw mają już swoje tabele: warstwy 5 i 6 rozpisaliśmy w organizmach 8–10 (odznaka i '
            'raporty, moderacja, RODO, programy, AI, dziennik audytu).</p></section>')
    total = sum(len(o["own"]) for o in ORGANIZMY)
    links = esc(sql_links(tables))
    prefix_li = (f'<li><span class="lg-mk">{prefix(1)}</span> przedrostek nazwy tabeli w bazie: ORG i numer organizmu – tabele jednego '
                 'organizmu stoją na liście obok siebie</li>' if PRZEDROSTEK_TABEL else "")
    return f'''
<section class="view" id="start" aria-labelledby="h-start">
  <p class="eyebrow">Projekt bazy danych · model tabel</p>
  <h1 class="h1" id="h-start" tabindex="-1">Organizmy tabel – od źródła danych</h1>
  <p class="lede">Zaczynamy od platformy, która dostarcza dane, i idziemy ich drogą aż do Trust Score. Każdy etap to osobny
  „organizm” – kilka tabel relacyjnych, które działają razem. Razem {len(ORGANIZMY)} organizmów i {total} tabel.</p>
  <a class="to-doc" href="#przeplyw"><b>Jak płyną dane – krok po kroku →</b><span>Droga danych od platformy do oceny firmy, odwołań i zaplecza: który program działa, co czyta, które tabele zapisuje i po co.</span></a>
  <a class="to-doc" href="#opisy"><b>Opisy organizmów →</b><span>Każdy organizm opisany prostym językiem dla każdego i krótko dla osób technicznych – do czytania i druku.</span></a>
  {lessons_html("start")}
  <div class="qa">
    <section class="qa-box"><h3 class="eyebrow">Jak powstał każdy organizm</h3>
      <p>Przy każdej tabeli zadawaliśmy dwa pytania:</p>
      <ol class="steps"><li><b>Co to jest w szerszym kontekście?</b> – np. platforma to każde źródło ofert pracy, nie tylko portal.</li>
      <li><b>Jakie mogą być warianty?</b> – np. portal, agregator, urząd pracy, strona kariery firmy.</li></ol>
      <p>Wariant, który może się powtarzać albo zmieniać, dostaje własną tabelę: słownik (lista wariantów), tabelę łączącą
      (wiele do wielu) albo historię (każda zmiana to nowy wiersz).</p></section>
    <section class="qa-box"><h3 class="eyebrow">Punkt wyjścia: schemat z zajęć</h3>
      <ul class="plain">{lecturer}</ul>
      <p class="hint">Nazwy i typy jak na schemacie: tabele po angielsku w PascalCase, klucz główny <span class="mono">&lt;Tabela&gt;Key</span>
      typu NUMBER, klucz obcy nazywa się tak samo jak klucz, do którego prowadzi.</p></section>
  </div>
  <section class="block legend-box" aria-label="Legenda diagramu"><h3 class="eyebrow">Jak czytać diagramy</h3>
    <ul class="legend">
      <li><span class="lg-mk">P</span> klucz główny</li><li><span class="lg-mk">F</span> klucz obcy</li>
      <li><span class="lg-mk">U</span> wartość unikalna</li><li><span class="lg-mk">*</span> kolumna wymagana (NOT NULL)</li>
      <li><span class="lg-mk">_UX</span> pod tabelą: unikalne tylko w części wierszy, np. jeden aktualny wiersz (flaga 1)</li>
      {prefix_li}
      <li><svg width="70" height="18" aria-hidden="true"><path class="lg-line" d="M4 9H62"/><path class="lg-line" d="M17 9L4 2M17 9L4 9M17 9L4 16M21 3V15"/><path class="lg-head" d="M66 9L56 4L56 14Z"/></svg> wiele wierszy → jeden wiersz (grot przy tabeli, na którą wskazuje klucz obcy)</li>
      <li><svg width="70" height="18" aria-hidden="true"><path class="lg-line lg-opt" d="M4 9H62"/><path class="lg-head" d="M66 9L56 4L56 14Z"/></svg> linia przerywana: klucz obcy może być pusty</li>
      <li><span class="lg-stub">Tabela</span> szara ramka: tabela z innego organizmu</li>
    </ul></section>
  {"".join(groups)}
  {DATA_MODELER}
  {todo}
  <details class="sqlbox"><summary>SQL połączeń między organizmami (99_polaczenia_miedzy_organizmami.sql)</summary>
    <div class="sql-bar"><span class="hint">Uruchom po plikach 01–18, gdy organizmy mają już działać razem.</span>
    <button type="button" class="tbtn copy">Kopiuj SQL</button></div><pre class="sql"><code>{links}</code></pre></details>
</section>'''


def nav_html():
    items = ['<a class="pill" href="#start" data-nav="start">Przegląd</a>',
             '<a class="pill" href="#przeplyw" data-nav="przeplyw">Przepływ</a>',
             '<a class="pill" href="#opisy" data-nav="opisy">Opisy</a>',
             '<a class="pill" href="jak_to_dziala.html" title="Widok główny, Trust Score krok po kroku, przepływ danych">'
             'Jak to działa →</a>']
    for o in ORGANIZMY:
        items.append(f'<a class="pill" href="#o{o["id"]}" data-nav="o{o["id"]}" title="{esc(o["title"])}">{o["id"]}</a>')
    return "".join(items)


# ───────────── przepływ danych krok po kroku (przeplyw.py) ─────────────
PROGRAMY = {p["key"]: p["name"] for w in LAYERS for p in w["programs"]}


def flow_chip(t, dashed=False):
    return (f'<a class="tchip{" ext" if dashed else ""}" href="#o{t["org"]}/{t["sql"]}" '
            f'title="Organizm {t["org"]}">{esc(t["sql"])}</a>')


def flow_step(k, tables, names_pl):
    progs = ", ".join(f"<b>{esc(PROGRAMY[p])}</b>" for p in k["programs"])
    reads = (" ".join(flow_chip(tables[n], dashed=True) for n in k["reads"]) if k["reads"]
             else '<span class="dim">nic – tu dane powstają po raz pierwszy</span>')
    writes = "".join(f'<li>{flow_chip(tables[n])} <b>{esc(names_pl.get(n, n))}</b> – {esc(tables[n]["desc"])}</li>'
                     for n in k["tables"])
    dicts = " ".join(flow_chip(tables[n]) for n in k["dicts"]) or '<span class="dim">–</span>'
    return (f'<article class="flow-step" id="przeplyw-krok-{k["nr"]}" aria-labelledby="h-krok-{k["nr"]}">'
            f'<header class="flow-h"><span class="flow-num">{k["nr"]}</span><h3 id="h-krok-{k["nr"]}">{esc(k["title"])}</h3>'
            f'</header><p class="flow-prog">Kto to robi: {progs}</p><p>{rich(k["text"])}</p>'
            f'<p class="example">{rich(k["example"])}</p>'
            f'<div class="flow-row"><span class="flow-l">Czyta</span><div class="flow-chips">{reads}</div></div>'
            f'<div class="flow-row"><span class="flow-l">Zapisuje</span><ul class="flow-tabs">{writes}</ul></div>'
            f'<div class="flow-row"><span class="flow-l">Listy wartości</span><div class="flow-chips">{dicts}</div></div>'
            f'<p class="flow-next"><span class="flow-l">Dalej</span> {rich(k["next"])}</p></article>')


def flow_view(tables):
    """Widok „Przepływ”: droga danych krok po kroku, każda tabela z zadaniem w jednym zdaniu."""
    names_pl = {n: npl for d in OPISY.values() for n, npl, _ in d["tabele"]}
    rows, secs = [], []
    for key, title in CZESCI:
        steps = [k for k in KROKI if k["part"] == key]
        chips = '<span class="flow-arr" aria-hidden="true">→</span>'.join(
            f'<a class="flow-chip" href="#przeplyw/krok-{k["nr"]}"><b>{k["nr"]}</b> {esc(k["title"])}</a>' for k in steps)
        rows.append(f'<li><span class="flow-part">{key}. {esc(title)}</span><div class="flow-chips">{chips}</div></li>')
        secs.append(f'<section class="flow-sec" aria-labelledby="h-fl-{key}"><h2 class="h2" id="h-fl-{key}">'
                    f'<span class="stage-k">{key}</span>{esc(title)}</h2>'
                    f'{"".join(flow_step(k, tables, names_pl) for k in steps)}</section>')
    return f'''
<section class="view" id="przeplyw" aria-labelledby="h-przeplyw">
  <p class="eyebrow">Projekt bazy danych · droga danych</p>
  <h1 class="h1" id="h-przeplyw" tabindex="-1">Jak płyną dane – krok po kroku</h1>
  <p class="lede">{esc(PRZEPLYW_WSTEP)}</p>
  <nav class="legend-box" aria-label="Kroki"><h3 class="eyebrow">Wszystkie kroki</h3><ol class="flow-map">{"".join(rows)}</ol>
    <p class="hint">Ramka przerywana przy „Czyta” = tabela zapisana we wcześniejszym (albo innym) kroku. Kliknięcie nazwy tabeli otwiera jej kartę w organizmie.</p></nav>
  {"".join(secs)}
</section>'''


def check_flow(tables, warnings, known):
    """Każda tabela w dokumentnie jednym kroku; czytane tabele i programy istnieją."""
    parts = {k for k, _ in CZESCI}
    seen = {}
    for k in KROKI:
        where = f"przepływ, krok {k['nr']}"
        if k["part"] not in parts:
            warnings.append(f"{where}: nieznana część {k['part']}")
        for n in k["tables"] + k["dicts"]:
            if n not in tables:
                warnings.append(f"{where}: nie ma tabeli {n}")
            elif n in seen:
                warnings.append(f"{where}: tabela {n} jest też w kroku {seen[n]}")
            else:
                seen[n] = k["nr"]
        warnings += [f"{where}: czyta {n}, a nie ma takiej tabeli" for n in k["reads"] if n not in tables]
        warnings += [f"{where}: nie ma programu {p}" for p in k["programs"] if p not in PROGRAMY]
        for text in (k["text"], k["example"], k["next"]):
            for code in CODE.findall(text):
                for w in re.findall(r"\b[A-Z][a-z]+(?:[A-Z][A-Za-z]*)+\b", code):
                    if w not in known:
                        warnings.append(f"{where}: w tekście jest {w}, a nie ma takiej tabeli ani kolumny")
    warnings += [f"przepływ: tabeli {n} nie ma w żadnym kroku" for n in tables if n not in seen]


# ───────────── DBML (dbdiagram.io) ─────────────
# kolor organizmu – ten sam na stronach, ściągawkach i w DBML
ORG_KOLOR = {1: "#1565c0", 2: "#00897b", 3: "#6a1b9a", 4: "#c62828", 5: "#e65100", 6: "#2e7d32", 7: "#ad1457",
             8: "#8d6e00", 9: "#5d4037", 10: "#37474f"}
SZARY = "#9aa3b0"
# tabele, które liczą Trust Score – na widoku głównym schowane razem z techniką API (organizm 1)
LICZENIE_TS = ["SignalSnapshot", "SignalValue", "SignalType", "SignalGroup", "MeasureUnit", "ScoringMethod",
               "ScoringMethodType", "ScoringWeight", "ScoreReason"]


def dbml_text(s):
    return "'" + s.replace("\\", "\\\\").replace("'", "\\'").replace("\n", " ") + "'"


def dbml_table(t, stub_of=None, kolor=None, poza=None):
    """Tabela w DBML; stub = tylko klucz główny tabeli z innego organizmu (jak szara ramka na diagramie).
    kolor – kolor nagłówka; poza – zbiór tabel pokazanych w pliku (klucz do innej tabeli dostaje dopisek w notatce)."""
    cols = t["columns"][:1] if stub_of else t["columns"]
    single = {u[0] for _, u in t["uqs"] if len(u) == 1}
    kolor = kolor or (SZARY if stub_of else None)
    lines = [f'Table {t["sql"]}' + (f" [headercolor: {kolor}]" if kolor else "") + " {"]
    for i, c in enumerate(cols):
        opts = ["pk"] if i == 0 else []
        if not c["null"]:
            opts.append("not null")
        if c["name"] in single and not stub_of:
            opts.append("unique")
        if not stub_of:
            opis = c["desc"]
            if poza is not None and "ref" in c and c["ref"] not in poza:
                opis += f" – klucz do {TABLES[c['ref']]['sql']} (poza tym widokiem)"
            opts.append("note: " + dbml_text(opis))
        lines.append(f'  {c["name"]} {c["type"].replace(" ", "")} [{", ".join(opts)}]')
    multi = [(n, u) for n, u in t["uqs"] if len(u) > 1] if not stub_of else []
    if multi:
        lines.append("  indexes {")
        lines += [f'    ({", ".join(u)}) [unique, name: {dbml_text(n)}]' for n, u in multi]
        lines.append("  }")
    if stub_of:
        note = f"Tabela z organizmu {stub_of} – tu pokazany tylko klucz."
    else:
        extra = [f"Szacunek: do {t['rows_est']} wierszy."]
        extra += [f"Unikalne, gdy {cond}: {', '.join(u) or 'jeden wiersz'}." for _, cond, u in t["uxs"]]
        extra += [f"Warunek: {expr}." for _, expr in t["cks"] if "IN (0, 1)" not in expr]
        note = t["desc"] + " " + " ".join(extra)
    lines.append(f"  Note: {dbml_text(note)}")
    lines.append("}")
    return "\n".join(lines)


def dbml_refs(names, targets, tables):
    """Klucze obce z tabel `names` do tabel z `targets` (szare ramki pokazują tylko klucz, więc nie mają linii)."""
    out = []
    for n in names:
        t = tables[n]
        for _, c in t["fks"]:
            if c["ref"] in targets:
                r = tables[c["ref"]]
                out.append(f'Ref: {t["sql"]}.{c["name"]} > {r["sql"]}.{r["columns"][0]["name"]}')
    return out


def dbml_organism(o, tables):
    """Jeden organizm: jego tabele, szare ramki z innych organizmów i klucze obce."""
    head = [f"// Organizm {o['id']}: {o['title']} – wklej na https://dbdiagram.io (Ghost-Job Scanner).", ""]
    own = list(o["own"])
    body = [dbml_table(tables[n], kolor=ORG_KOLOR[o["id"]]) for n in own]
    body += [dbml_table(tables[n], stub_of=tables[n]["org"]) for n in o["stubs"]]
    group = ([f"TableGroup organizm_{o['id']:02d} [color: {ORG_KOLOR[o['id']]}, note: {dbml_text(o['title'])}] {{"]
             + [f"  {tables[n]['sql']}" for n in own] + ["}"])
    refs = dbml_refs(own, set(own) | set(o["stubs"]), tables)
    return "\n".join(head + ["\n\n".join(body), "", "\n".join(group), ""] + refs) + "\n"


# kolejność organizmów w pełnym pliku DBML: najpierw to, co dotyczy użytkownika nakładki, na końcu technika
KOLEJNOSC_DBML = [6, 8, 4, 3, 2, 7, 5, 9, 10, 1]


def dbml_all(tables):
    """Cały model: wszystkie organizmy jako kolorowe grupy tabel i wszystkie klucze, także między organizmami.
    Technika API (organizm 1) i liczenie Trust Score są na końcu pliku i mają szare nagłówki."""
    head = ["// Cały model Ghost-Job Scanner – wszystkie organizmy. Wklej na https://dbdiagram.io.",
            "// Kolor nagłówka = organizm. Szare nagłówki: technika API (organizm 1) i liczenie Trust Score – są na "
            "końcu pliku,",
            "// więc dbdiagram stawia je na końcu. Czytelny widok najważniejszych tabel: 00_widok_glowny.dbml.", ""]
    grupy = []
    for nr in KOLEJNOSC_DBML:
        o = next(x for x in ORGANIZMY if x["id"] == nr)
        own = [n for n in o["own"] if n not in LICZENIE_TS]
        if own:
            grupy.append((f"organizm_{nr:02d}", o["title"], own, SZARY if nr == 1 else ORG_KOLOR[nr]))
        if nr == 8:
            ts_own = [n for n in o["own"] if n in LICZENIE_TS]
    grupy.insert(len(grupy) - 1, ("organizm_08_liczenie_trust_score", "Liczenie Trust Score (część organizmu 8)",
                                  ts_own, SZARY))
    body, groups, kolejne = [], [], []
    for gid, tytul, nazwy, kolor in grupy:
        body += [dbml_table(tables[n], kolor=kolor) for n in nazwy]
        groups += ([f"TableGroup {gid} [color: {kolor}, note: {dbml_text(tytul)}] {{"]
                   + [f"  {tables[n]['sql']}" for n in nazwy] + ["}", ""])
        kolejne += nazwy
    assert sorted(kolejne) == sorted(tables), "DBML: każda tabela dokładnie raz"
    refs = dbml_refs(kolejne, set(tables), tables)
    return "\n".join(head + ["\n\n".join(body), ""] + groups + refs) + "\n"


TABLES = {}


def main():
    tables = build_model()
    TABLES.update(tables)
    warnings = []
    check_desc(tables, warnings)
    sections = ([overview(tables), flow_view(tables), doc_view(tables)]
                + [org_section(o, tables, warnings) for o in ORGANIZMY])
    os.makedirs(SQL_DIR, exist_ok=True)
    for old in os.listdir(SQL_DIR):
        if old.endswith(".sql") and old != "przyklady_do_druku.sql":  # ten plik pisze gen_druk.py --sql
            os.remove(os.path.join(SQL_DIR, old))
    for o in ORGANIZMY:
        with open(os.path.join(SQL_DIR, f"{o['id']:02d}_{slug(o['title'])}.sql"), "w", encoding="utf-8") as f:
            f.write(sql_organism(o, tables))
    with open(os.path.join(SQL_DIR, "99_polaczenia_miedzy_organizmami.sql"), "w", encoding="utf-8") as f:
        f.write(sql_links(tables))
    with open(os.path.join(SQL_DIR, "usun_wszystkie_tabele.sql"), "w", encoding="utf-8") as f:
        f.write(sql_drop(tables))
    with open(os.path.join(SQL_DIR, "przyklady_danych.sql"), "w", encoding="utf-8") as f:
        f.write(sql_examples(tables))
    os.makedirs(DM_DIR, exist_ok=True)
    for old in os.listdir(DM_DIR):
        if old.endswith(".sql"):
            os.remove(os.path.join(DM_DIR, old))
    for o in ORGANIZMY:
        with open(os.path.join(DM_DIR, f"{o['id']:02d}_{slug(o['title'])}.sql"), "w", encoding="utf-8") as f:
            f.write(sql_organism(o, tables, seeds=False))
    with open(os.path.join(DM_DIR, "wszystkie_organizmy.sql"), "w", encoding="utf-8") as f:
        f.write("-- Cały model naraz: wszystkie organizmy i klucze obce między nimi – do Data Modeler.\n\n"
                + "\n".join(sql_organism(o, tables, seeds=False) for o in ORGANIZMY) + "\n" + sql_links(tables))
    os.makedirs(DBML_DIR, exist_ok=True)
    for old in os.listdir(DBML_DIR):
        if old.endswith(".dbml") and old != "00_widok_glowny.dbml":  # ten plik pisze gen_jak_to_dziala.py
            os.remove(os.path.join(DBML_DIR, old))
    for o in ORGANIZMY:
        with open(os.path.join(DBML_DIR, f"{o['id']:02d}_{slug(o['title'])}.dbml"), "w", encoding="utf-8") as f:
            f.write(dbml_organism(o, tables))
    with open(os.path.join(DBML_DIR, "wszystkie_organizmy.dbml"), "w", encoding="utf-8") as f:
        f.write(dbml_all(tables))
    titles = {"opisy": "Opisy organizmów", "przeplyw": "Przepływ danych"}
    titles.update({f"o{o['id']}": f"{o['id']}. {o['title']}" for o in ORGANIZMY})
    tpl = open(os.path.join(HERE, "template_organizmy.html"), encoding="utf-8").read()
    for key in ("__NAV__", "__SECTIONS__", "__TITLES__"):
        assert tpl.count(key) == 1, key
    page = (tpl.replace("__NAV__", nav_html())
               .replace("__TITLES__", json.dumps(titles, ensure_ascii=False).replace("</", "<\\/"))
               .replace("__SECTIONS__", "".join(sections)))
    with open(OUT_HTML, "w", encoding="utf-8") as f:
        f.write(page)
    total = sum(len(o["own"]) for o in ORGANIZMY)
    print(f"zapisano {os.path.relpath(OUT_HTML, ROOT)} ({len(page) // 1024} KB), {len(ORGANIZMY)} organizmów, {total} tabel,"
          f" SQL w {os.path.relpath(SQL_DIR, ROOT)}/")
    for w in warnings:
        print("UWAGA:", w)


if __name__ == "__main__":
    main()
