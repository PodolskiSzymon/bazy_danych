// Rysuje linie kluczy obcych na stronach ściągawek, sprawdza kolizje i zapisuje PDF (używa go narzedzia/gen_druk.py).
// node gen_druk_rysuj.js plik.html plik.pdf [prefiks_png]
const { chromium } = require('playwright');
(async () => {
  const [src, pdf, png] = process.argv.slice(2);
  const b = await chromium.launch();
  const pg = await b.newPage({ deviceScaleFactor: 2 });
  await pg.goto('file://' + src);
  const rep = await pg.evaluate(() => {
    const MM = 96 / 25.4, out = [];
    const rect = (el, page) => { const r = el.getBoundingClientRect(), q = page.getBoundingClientRect();
      return { x: r.left - q.left, y: r.top - q.top, w: r.width, h: r.height }; };
    const clip = (cx, cy, b, dx, dy) => { const tx = dx ? (b.w / 2) / Math.abs(dx) : 1e9, ty = dy ? (b.h / 2) / Math.abs(dy) : 1e9;
      const t = Math.min(tx, ty); return [cx + dx * t, cy + dy * t]; };
    const hits = (p, q, b, pad) => {
      const x0 = b.x - pad, y0 = b.y - pad, x1 = b.x + b.w + pad, y1 = b.y + b.h + pad;
      let t0 = 0, t1 = 1; const dx = q[0] - p[0], dy = q[1] - p[1];
      for (const [pp, qq] of [[-dx, p[0] - x0], [dx, x1 - p[0]], [-dy, p[1] - y0], [dy, y1 - p[1]]]) {
        if (pp === 0) { if (qq < 0) return false; }
        else { const r = qq / pp; if (pp < 0) t0 = Math.max(t0, r); else t1 = Math.min(t1, r); if (t0 > t1) return false; }
      }
      return true;
    };
    document.querySelectorAll('.page').forEach((page, pi) => {
      const svg = page.querySelector('svg.ln'), ns = 'http://www.w3.org/2000/svg';
      const add = (d, sw, dash, col) => { const e = document.createElementNS(ns, 'path'); e.setAttribute('d', d);
        e.setAttribute('stroke', col || '#b33'); e.setAttribute('stroke-width', sw); e.setAttribute('fill', 'none');
        if (dash) e.setAttribute('stroke-dasharray', '3 2'); svg.appendChild(e); };
      const boxes = {}; page.querySelectorAll('.tb').forEach(el => boxes[el.dataset.t] = rect(el, page));
      const seen = {};
      for (const [c, r, nul, col] of JSON.parse(page.dataset.edges)) {
        const a = boxes[c], bb = boxes[r];
        const k = [c, r].sort().join('|'); const i = seen[k] = (seen[k] ?? -1) + 1;
        const off = i * 2.6 * MM, M2 = 2 * MM;
        let p, q;
        const ox0 = Math.max(a.x, bb.x) + M2, ox1 = Math.min(a.x + a.w, bb.x + bb.w) - M2;
        const oy0 = Math.max(a.y, bb.y) + M2, oy1 = Math.min(a.y + a.h, bb.y + bb.h) - M2;
        if (ox1 - ox0 > 4 * MM + off && (a.y + a.h <= bb.y || bb.y + bb.h <= a.y)) {
          const x = (ox0 + ox1) / 2 + off;
          if (a.y + a.h <= bb.y) { p = [x, a.y + a.h]; q = [x, bb.y]; } else { p = [x, a.y]; q = [x, bb.y + bb.h]; }
        } else if (oy1 - oy0 > 4 * MM + off && (a.x + a.w <= bb.x || bb.x + bb.w <= a.x)) {
          const y = (oy0 + oy1) / 2 + off;
          if (a.x + a.w <= bb.x) { p = [a.x + a.w, y]; q = [bb.x, y]; } else { p = [a.x, y]; q = [bb.x + bb.w, y]; }
        } else {
          let acx = a.x + a.w / 2, acy = a.y + a.h / 2, bcx = bb.x + bb.w / 2, bcy = bb.y + bb.h / 2;
          const dx = bcx - acx, dy = bcy - acy, ln = Math.hypot(dx, dy), ux = dx / ln, uy = dy / ln;
          acx -= uy * off; acy += ux * off; bcx -= uy * off; bcy += ux * off;
          p = clip(acx, acy, a, ux, uy); q = clip(bcx, bcy, bb, -ux, -uy);
        }
        const ln2 = Math.hypot(q[0] - p[0], q[1] - p[1]) || 1, ux = (q[0] - p[0]) / ln2, uy = (q[1] - p[1]) / ln2, nx = -uy, ny = ux;
        for (const [n, box] of Object.entries(boxes))
          if (n !== c && n !== r && hits(p, q, box, 0.8 * MM)) out.push(`strona ${pi + 1}: linia ${c} -> ${r} przez ${n}`);
        add(`M${p[0]} ${p[1]}L${q[0]} ${q[1]}`, 0.9, nul, col);
        const f = [p[0] + ux * 8, p[1] + uy * 8];   // kurza łapka przy tabeli z wieloma wierszami
        add(`M${f[0]} ${f[1]}L${p[0] + nx * 4.5} ${p[1] + ny * 4.5}M${f[0]} ${f[1]}L${p[0]} ${p[1]}` +
            `M${f[0]} ${f[1]}L${p[0] - nx * 4.5} ${p[1] - ny * 4.5}`, 1.3, false, col);
        const t = [q[0] - ux * 5.5, q[1] - uy * 5.5];  // kreska przy tabeli z jednym wierszem
        add(`M${t[0] + nx * 4.5} ${t[1] + ny * 4.5}L${t[0] - nx * 4.5} ${t[1] - ny * 4.5}`, 1.3, false, col);
      }
      const els = Object.entries(boxes);
      for (let i = 0; i < els.length; i++) {
        const [n, r] = els[i];
        if (r.y + r.h > 293 * MM || r.x + r.w > 206 * MM || r.y < 19.5 * MM) out.push(`strona ${pi + 1}: ${n} poza obszarem`);
        for (let j = i + 1; j < els.length; j++) {
          const [m, s] = els[j];
          if (r.x < s.x + s.w + MM && s.x < r.x + r.w + MM && r.y < s.y + s.h + MM && s.y < r.y + r.h + MM)
            out.push(`strona ${pi + 1}: ${n} nachodzi na ${m}`);
        }
      }
      const hd = page.querySelector('header').getBoundingClientRect().bottom - page.getBoundingClientRect().top;
      if (hd > 23.6 * MM) out.push(`strona ${pi + 1}: nagłówek za wysoki (${(hd / MM).toFixed(1)} mm)`);
    });
    return out;
  });
  console.log(JSON.stringify(rep));
  await pg.pdf({ path: pdf, format: 'A4', printBackground: true, margin: { top: 0, bottom: 0, left: 0, right: 0 } });
  if (png) { const ps = await pg.$$('.page'); for (let i = 0; i < ps.length; i++) await ps[i].screenshot({ path: `${png}_${i + 1}.png` }); }
  await b.close();
})();
