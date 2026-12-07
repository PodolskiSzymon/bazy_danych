"""Organizm 1 do druku: 2 strony A4 (obustronnie), każda tabela z przykładowymi danymi z przyklady.py.

Strona 1: platforma i to, co ją opisuje (8 tabel). Strona 2: API, wersje, endpointy i pola (16 tabel).
Między stronami przechodzi tylko jeden klucz obcy: PlatformAPI.SourcePlatformKey → SourcePlatform.

Użycie: python narzedzia/gen_druk_organizm1.py   →   druk/organizm_01_A4.html i druk/organizm_01_A4.pdf
"""
import html
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
import gen_organizmy as g  # noqa: E402

OUT = os.path.join(ROOT, "druk")
ESC = html.escape

# miejsce tabeli na kartce: (strona, lewo mm, góra mm, szerokość mm)
UKLAD = {
    # strona 1 – platforma
    "Country":                (1, 8, 24, 50),
    "PlatformMarket":         (1, 8, 72, 104),
    "SourcePlatform":         (1, 56, 132, 98),
    "PlatformType":           (1, 146, 24, 56),
    "PlatformClassification": (1, 120, 72, 82),
    "PlatformDomain":         (1, 8, 172, 104),
    "AgreementStatus":        (1, 158, 168, 44),
    "PartnerAgreement":       (1, 90, 214, 112),
    # strona 2 – API i pola
    "APIType":                (2, 6, 26, 30),
    "PlatformAPI":            (2, 42, 26, 120),
    "AuthMethod":             (2, 168, 26, 36),
    "DataFormat":             (2, 6, 62, 38),
    "APIVersion":             (2, 54, 62, 74),
    "APIDirection":           (2, 162, 62, 42),
    "APIEnvironment":         (2, 106, 94, 58),
    "EnvironmentType":        (2, 168, 98, 36),
    "APIEndpoint":            (2, 50, 128, 114),
    "HTTPMethod":             (2, 168, 132, 36),
    "EndpointResponse":       (2, 6, 172, 92),
    "DataSubject":            (2, 168, 168, 36),
    "FieldDataType":          (2, 6, 214, 32),
    "EndpointData":           (2, 42, 214, 118),
    "CanonicalField":         (2, 164, 208, 40),
    "FieldMapping":           (2, 112, 262, 82),
}
STRONY = {1: ("Organizm 1 · strona 1 z 2 · Platforma: kto daje nam dane",
              "Lista platform i to, co o każdej wiemy: rodzaje, adresy, kraje i umowy."),
          2: ("Organizm 1 · strona 2 z 2 · API: jak dane do nas płyną",
              "API platformy → wersja → środowisko i endpoint → odpowiedź → pole → nasza nazwa pola.")}
# klucz obcy, który przechodzi na drugą stronę
PRZEZ_STRONE = ("PlatformAPI", "SourcePlatformKey", "SourcePlatform")

PLATFORMY = {1: "p1", 2: "p2"}  # kolor wiersza wg platformy, do której wiersz należy


def platforma_wiersza(tables, name, row, depth=0):
    """Numer platformy, do której (po kluczach obcych) należy wiersz – albo None (słowniki)."""
    t = tables[name]
    if name == "SourcePlatform":
        return row[0]
    if depth > 8:
        return None
    for i, c in enumerate(t["columns"]):
        if "ref" in c and row[i] is not None and c["ref"] != name:
            parent = g.ex_row(tables, c["ref"], row[i])
            if parent is not None:
                p = platforma_wiersza(tables, c["ref"], parent, depth + 1)
                if p:
                    return p
    return None


def komorka(tables, c, v):
    if v is None:
        return '<td class="nul">–</td>'
    if "ref" in c:
        lab = g.row_label(tables, c["ref"], v)
        return f'<td class="fk">{v}{f" <i>{ESC(lab)}</i>" if lab else ""}</td>'
    return f"<td>{ESC(str(v))}</td>"


def tabela_html(tables, name, uniq):
    t = tables[name]
    strona, x, y, w = UKLAD[name]
    rows = [r for r in g.example_rows(t) if len(r) == len(t["columns"])]
    head = []
    for c in t["columns"]:
        mk = "PK" if c.get("pk") else ("FK" if "ref" in c else "")
        if c["name"] in uniq:
            mk += "U"
        opt = "" if c.get("pk") or not c["null"] else "?"
        head.append(f'<th><b>{mk}</b>{ESC(c["name"])}{opt}<span>{ESC(g.disp_type(c["type"]))}</span></th>')
    body = []
    for r in rows:
        p = platforma_wiersza(tables, name, r)
        cls = f' class="{PLATFORMY.get(p, "")}"' if p else ""
        body.append(f"<tr{cls}>" + "".join(komorka(tables, c, v) for c, v in zip(t["columns"], r)) + "</tr>")
    rodzaj = t.get("kind") or ""
    szac = f'{t["rows_est"]:,}'.replace(",", " ")
    return (f'<div class="tb" id="t-{name}" style="left:{x}mm;top:{y}mm;width:{w}mm">'
            f'<div class="h">{ESC(t["sql"])}<span>{ESC(rodzaj)} · {len(rows)} z ok. {szac} wierszy</span></div>'
            f'<table><tr>{"".join(head)}</tr>{"".join(body)}</table></div>')


def main():
    tables = g.build_model()
    o = g.ORGANIZMY[0]
    assert set(UKLAD) == set(o["own"]), set(o["own"]) ^ set(UKLAD)
    krawedzie = []
    for n in o["own"]:
        for _, c in tables[n]["fks"]:
            if c["ref"] == n:
                continue
            krawedzie.append({"z": n, "do": c["ref"], "kol": c["name"], "opc": bool(c["null"]),
                              "sz": UKLAD[n][0], "sd": UKLAD[c["ref"]][0]})
    przez = [k for k in krawedzie if k["sz"] != k["sd"]]
    assert [(k["z"], k["kol"], k["do"]) for k in przez] == [PRZEZ_STRONE], przez
    strony = []
    for s in (1, 2):
        tyt, pod = STRONY[s]
        tbl = []
        for n in o["own"]:
            if UKLAD[n][0] != s:
                continue
            t = tables[n]
            uniq = {col for _, cols in t["uqs"] for col in cols if len(cols) == 1}
            tbl.append(tabela_html(tables, n, uniq))
        strony.append(f'<section class="page" id="s{s}"><svg class="ln"></svg><header><b>{ESC(tyt)}</b>'
                      f'<span>{ESC(pod)}</span></header>{"".join(tbl)}{STOPKA[s]}</section>')
    doc = SZABLON.replace("%STRONY%", "".join(strony)).replace("%KRAWEDZIE%", str(krawedzie).replace("True", "true")
                                                               .replace("False", "false"))
    os.makedirs(OUT, exist_ok=True)
    path = os.path.join(OUT, "organizm_01_A4.html")
    with open(path, "w", encoding="utf-8") as f:
        f.write(doc)
    print("zapisano", path)


STOPKA = {
    1: '''<div class="note" style="left:8mm;top:242mm;width:78mm">
<b>Jak czytać.</b> Każda tabela to nazwa z bazy (przedrostek ORG01_), nagłówki kolumn z typem i przykładowe wiersze.
<b>PK</b> – klucz główny (numer wiersza), <b>FK</b> – klucz obcy (numer wiersza z innej tabeli; obok kursywą, co ten numer
znaczy), <b>U</b> – wartość nie może się powtórzyć, <b>?</b> – kolumna może być pusta (–). Linia z „kurzą łapką” (trzy
kreski) dochodzi do tabeli, w której jest wiele wierszy; pojedyncza kreska – do tabeli, z której jest jeden wiersz.
Linia przerywana – klucz obcy może być pusty.<br>
<span class="sw p1"></span> wiersze pracuj.pl &nbsp; <span class="sw p2"></span> wiersze OLX &nbsp; białe – słowniki (listy do wyboru).
<br><b>Na drugą stronę:</b> z SourcePlatform wychodzi klucz do <b>PlatformAPI</b> (str. 2) – każda platforma ma swoje API.</div>''',
    2: '''<div class="note" style="left:6mm;top:266mm;width:102mm">
<b>Jak płyną dane (pracuj.pl).</b> PlatformAPI 1 „Partner API” → wersja 2 (v2) → środowisko produkcyjne
https://api.pracuj.example → endpoint 1 GET /v2/jobs → odpowiedź 1 (200, JSON) → pola: id, title, salary,
salary.from… → pole 4 salary.from przypisane do naszej nazwy 1 „Wynagrodzenie od”. Pole 8 wynagrodzenie_min z OLX
trafia do tej samej nazwy, z regułą „grosze na złote”.<br>
<span class="sw p1"></span> pracuj.pl &nbsp; <span class="sw p2"></span> OLX &nbsp; białe – słowniki.
Klucz <b>SourcePlatformKey</b> z PlatformAPI prowadzi do SourcePlatform na stronie 1.</div>''',
}

SZABLON = r'''<!doctype html><html lang="pl"><head><meta charset="utf-8"><title>Organizm 1 – druk A4</title>
<style>
@page { size: A4; margin: 0 }
* { box-sizing: border-box }
body { margin: 0; font-family: "DejaVu Sans Condensed", "Arial Narrow", Arial, sans-serif; color: #111 }
.page { position: relative; width: 210mm; height: 297mm; overflow: hidden; page-break-after: always; background: #fff }
header { position: absolute; left: 6mm; top: 6mm; right: 6mm; font-size: 9pt; border-bottom: .3mm solid #b33; padding-bottom: 1mm }
header span { display: block; font-size: 6.5pt; color: #444; margin-top: .5mm }
svg.ln { position: absolute; inset: 0; width: 210mm; height: 297mm; z-index: 0 }
.tb { position: absolute; z-index: 1; background: #fff; border: .25mm solid #b33; font-size: 4.6pt; line-height: 1.18 }
.tb .h { background: #f3d9d9; font-weight: bold; font-size: 6pt; padding: .4mm .8mm; border-bottom: .25mm solid #b33 }
.tb .h span { font-weight: normal; font-size: 4.3pt; color: #555; margin-left: 1.2mm }
.tb table { border-collapse: collapse; width: 100% }
.tb th, .tb td { border: .1mm solid #ccc; padding: .25mm .5mm; text-align: left; vertical-align: top; word-break: break-word }
.tb th { background: #faf6f6; font-weight: bold; font-size: 4.4pt }
.tb th b { color: #b33; margin-right: .5mm }
.tb th span { display: block; font-weight: normal; color: #777; font-size: 3.9pt }
.tb td.fk i { color: #555 }
.tb td.nul { color: #aaa }
tr.p1 td { background: #e8f0fb }
tr.p2 td { background: #fff2dc }
.sw { display: inline-block; width: 3mm; height: 2mm; border: .1mm solid #999; vertical-align: middle }
.sw.p1 { background: #e8f0fb } .sw.p2 { background: #fff2dc }
.note { position: absolute; z-index: 1; font-size: 5.6pt; line-height: 1.3; color: #222; border: .2mm solid #ddd; padding: 1.2mm; background: #fff }
#s1 .tb { font-size: 6.2pt } #s1 .tb .h { font-size: 7.6pt } #s1 .tb th { font-size: 5.8pt } #s1 .tb th span { font-size: 5pt } #s1 .note { font-size: 6pt }
.off { position: absolute; z-index: 2; font-size: 5.5pt; font-weight: bold; color: #b33; background: #fff; padding: .3mm .8mm; border: .2mm dashed #b33 }
</style></head><body>%STRONY%
<script>
const E = %KRAWEDZIE%;
const MM = 96 / 25.4;
function box(id) { const el = document.getElementById('t-' + id), p = el.closest('.page').getBoundingClientRect(), r = el.getBoundingClientRect();
  return { x: r.left - p.left, y: r.top - p.top, w: r.width, h: r.height, page: el.closest('.page') }; }
function clip(cx, cy, b, dx, dy) { const tx = dx ? (b.w / 2) / Math.abs(dx) : 1e9, ty = dy ? (b.h / 2) / Math.abs(dy) : 1e9, t = Math.min(tx, ty);
  return [cx + dx * t, cy + dy * t]; }
function hits(p, q, b, pad) { const x0 = b.x - pad, y0 = b.y - pad, x1 = b.x + b.w + pad, y1 = b.y + b.h + pad;
  let t0 = 0, t1 = 1; const dx = q[0] - p[0], dy = q[1] - p[1];
  for (const [pp, qq] of [[-dx, p[0] - x0], [dx, x1 - p[0]], [-dy, p[1] - y0], [dy, y1 - p[1]]]) {
    if (pp === 0) { if (qq < 0) return false; } else { const r = qq / pp; if (pp < 0) t0 = Math.max(t0, r); else t1 = Math.min(t1, r); if (t0 > t1) return false; } }
  return true; }
function draw(svg, p, q, ux, uy, opt) {
  const nx = -uy, ny = ux, ns = 'http://www.w3.org/2000/svg';
  const add = (d, sw) => { const e = document.createElementNS(ns, 'path'); e.setAttribute('d', d); e.setAttribute('stroke', '#b33');
    e.setAttribute('stroke-width', sw); e.setAttribute('fill', 'none'); if (opt && sw < 1.2) e.setAttribute('stroke-dasharray', '3 2'); svg.appendChild(e); };
  add(`M${p[0]} ${p[1]}L${q[0]} ${q[1]}`, 0.8);
  const a = [p[0] + ux * 9, p[1] + uy * 9];   // kurza łapka przy tabeli z wieloma wierszami
  add(`M${a[0]} ${a[1]}L${p[0] + nx * 5} ${p[1] + ny * 5}M${a[0]} ${a[1]}L${p[0]} ${p[1]}M${a[0]} ${a[1]}L${p[0] - nx * 5} ${p[1] - ny * 5}`, 1.3);
  const b = [q[0] - ux * 6, q[1] - uy * 6];   // jedna kreska przy tabeli z jednym wierszem
  add(`M${b[0] + nx * 5} ${b[1] + ny * 5}L${b[0] - nx * 5} ${b[1] - ny * 5}`, 1.3);
}
const report = [];
const offsets = {};
for (const e of E) {
  const a = box(e.z), b = box(e.do);
  const svg = a.page.querySelector('svg.ln');
  if (e.sz !== e.sd) {  // klucz przechodzi na drugą stronę
    const ax = a.x + a.w / 2, ay = a.y;
    draw(svg, [ax, ay], [ax, 22 * MM], 0, -1, e.opc);
    const l1 = document.createElement('div'); l1.className = 'off'; l1.style.left = (ax / MM - 30) + 'mm'; l1.style.top = '19mm';
    l1.textContent = `${e.kol} → ${e.do} (strona ${e.sd}, organizm 1)`; a.page.appendChild(l1);
    const sb = b.page.querySelector('svg.ln'), bx = b.x + b.w, by = b.y + b.h / 2;
    draw(sb, [204 * MM, by], [bx, by], -1, 0, e.opc);
    const l2 = document.createElement('div'); l2.className = 'off'; l2.style.left = (bx / MM + 3) + 'mm';
    l2.style.top = (by / MM - 10) + 'mm'; l2.style.width = (201 - bx / MM - 3) + 'mm';
    l2.textContent = `→ ${e.z}.${e.kol} na stronie ${e.sz}: jedna platforma, wiele API`; b.page.appendChild(l2);
    continue;
  }
  const key = [e.z, e.do].sort().join('|'); const i = offsets[key] = (offsets[key] ?? -1) + 1;
  let acx = a.x + a.w / 2, acy = a.y + a.h / 2, bcx = b.x + b.w / 2, bcy = b.y + b.h / 2;
  const dx = bcx - acx, dy = bcy - acy, ln = Math.hypot(dx, dy), ux = dx / ln, uy = dy / ln;
  const off = i * 10; acx += -uy * off; acy += ux * off; bcx += -uy * off; bcy += ux * off;
  const p = clip(acx, acy, a, ux, uy), q = clip(bcx, bcy, b, -ux, -uy);
  for (const el of a.page.querySelectorAll('.tb, .note')) {
    const id = el.id.slice(2); if (id === e.z || id === e.do) continue;
    const r = el.getBoundingClientRect(), pr = a.page.getBoundingClientRect();
    if (hits(p, q, { x: r.left - pr.left, y: r.top - pr.top, w: r.width, h: r.height }, 2)) report.push(`PRZECINA ${e.z}->${e.do} przez ${el.id || 'notka'}`);
  }
  draw(svg, p, q, ux, uy, e.opc);
}
for (const pg of document.querySelectorAll('.page')) {
  const els = [...pg.querySelectorAll('.tb, .note')], pr = pg.getBoundingClientRect();
  for (let i = 0; i < els.length; i++) { const r = els[i].getBoundingClientRect();
    if (r.bottom - pr.top > 291 * MM || r.right - pr.left > 206 * MM) report.push(`POZA KARTKĄ ${els[i].id || 'notka'}`);
    for (let j = i + 1; j < els.length; j++) { const s = els[j].getBoundingClientRect();
      if (r.left < s.right + 4 && s.left < r.right + 4 && r.top < s.bottom + 4 && s.top < r.bottom + 4) report.push(`NACHODZI ${els[i].id} / ${els[j].id}`); } } }
window.REPORT = report;
</script></body></html>'''

if __name__ == "__main__":
    main()
