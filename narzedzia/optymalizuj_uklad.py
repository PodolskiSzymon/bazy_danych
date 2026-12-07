"""Szuka ułożenia tabel na diagramach organizmów: jak najmniej linii przez tabele, krótkie linie, zwarty rysunek.

Wynik zapisuje do narzedzia/uklad.py (UKLAD = {numer organizmu: {tabela: (kolumna, wiersz)}}).
Użycie: python narzedzia/optymalizuj_uklad.py [numer ...]
"""
import math
import os
import pprint
import random
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import gen_organizmy as g  # noqa: E402

try:
    from uklad import UKLAD
except ImportError:
    UKLAD = {}


def geometry(o, tables, pos):
    boxes = {}
    for n in list(o["own"]) + list(o["stubs"]):
        b = g.make_box(tables[n], n not in o["own"])
        b["pos"] = pos[n]
        boxes[n] = b
    ncol = max(p[0] for p in pos.values()) + 1
    nrow = max(p[1] for p in pos.values()) + 1
    colw = [max([b["w"] for b in boxes.values() if b["pos"][0] == c] or [0]) for c in range(ncol)]
    rowh = [max([b["h"] for b in boxes.values() if b["pos"][1] == r] or [0]) for r in range(nrow)]
    xs = [g.MARGIN + sum(colw[:c]) + g.GX * c for c in range(ncol)]
    ys = [g.MARGIN + sum(rowh[:r]) + g.GY * r for r in range(nrow)]
    for b in boxes.values():
        c, r = b["pos"]
        b["x"] = xs[c] + (colw[c] - b["w"]) / 2
        b["y"] = ys[r] + (rowh[r] - b["h"]) / 2
    return boxes, xs[-1] + colw[-1], ys[-1] + rowh[-1]


def edges_of(o, tables):
    out = []
    for n in o["own"]:
        for _, c in tables[n]["fks"]:
            if c["ref"] != n:
                out.append((n, c["ref"]))
    return out


def cost(o, tables, pos, edges):
    boxes, W, H = geometry(o, tables, pos)
    hits, length = 0, 0.0
    for a_n, b_n in edges:
        a, b = boxes[a_n], boxes[b_n]
        acx, acy = a["x"] + a["w"] / 2, a["y"] + a["h"] / 2
        bcx, bcy = b["x"] + b["w"] / 2, b["y"] + b["h"] / 2
        dx, dy = bcx - acx, bcy - acy
        ln = math.hypot(dx, dy) or 1
        ux, uy = dx / ln, dy / ln
        p = g.clip(acx, acy, a["w"], a["h"], ux, uy)
        q = g.clip(bcx, bcy, b["w"], b["h"], -ux, -uy)
        length += ln
        for other in boxes.values():
            if other is not a and other is not b and g.seg_hits_box(p, q, other, pad=8):
                hits += 1
    # szeroki rysunek jest gorszy niż wysoki (strona przewija się w dół)
    return hits * 100000 + length + 0.6 * max(W, 1.3 * H) + 0.15 * W * H / 1000, hits


def compact(pos):
    cols = sorted({p[0] for p in pos.values()})
    rows = sorted({p[1] for p in pos.values()})
    cm = {c: i for i, c in enumerate(cols)}
    rm = {r: i for i, r in enumerate(rows)}
    return {n: (cm[c], rm[r]) for n, (c, r) in pos.items()}


def optimize(o, tables, start, iters=60000, seed=1):
    rnd = random.Random(seed)
    edges = edges_of(o, tables)
    names = list(start)
    n = len(names)
    ncol = max(3, math.ceil(math.sqrt(n * 1.6)) + 1)
    nrow = max(3, math.ceil(n / ncol) + 3)
    pos = dict(start)
    best = cur = cost(o, tables, compact(pos), edges)
    best_pos = dict(pos)
    T0 = 4000.0
    for i in range(iters):
        T = T0 * (1 - i / iters) + 1
        new = dict(pos)
        a = rnd.choice(names)
        cell = (rnd.randrange(ncol), rnd.randrange(nrow))
        other = next((k for k, v in new.items() if v == cell), None)
        if other:
            new[other] = new[a]
        new[a] = cell
        c = cost(o, tables, compact(new), edges)
        if c[0] < cur[0] or rnd.random() < math.exp((cur[0] - c[0]) / T):
            pos, cur = new, c
            if c[0] < best[0]:
                best, best_pos = c, dict(new)
    return compact(best_pos), best


def main():
    tables = g.build_model()
    wanted = {int(a) for a in sys.argv[1:]} or {o["id"] for o in g.ORGANIZMY}
    result = dict(UKLAD)
    for o in g.ORGANIZMY:
        if o["id"] not in wanted:
            continue
        start = {n: tables[n]["pos"] for n in o["own"]}
        start.update(o["stubs"])
        edges = edges_of(o, tables)
        base = cost(o, tables, start, edges)
        best = None
        for seed in range(4):
            p, c = optimize(o, tables, start, seed=seed)
            if best is None or c[0] < best[1][0]:
                best = (p, c)
        print(f"organizm {o['id']}: przecięcia {base[1]} → {best[1][1]}, koszt {base[0]:.0f} → {best[1][0]:.0f}")
        if best[1][0] < base[0]:
            result[o["id"]] = best[0]
    with open(os.path.join(HERE, "uklad.py"), "w", encoding="utf-8") as f:
        f.write('"""Ułożenie tabel na diagramach organizmów – wynik narzedzia/optymalizuj_uklad.py."""\n\nUKLAD = ')
        f.write(pprint.pformat(result, width=120, sort_dicts=True))
        f.write("\n")


if __name__ == "__main__":
    main()
