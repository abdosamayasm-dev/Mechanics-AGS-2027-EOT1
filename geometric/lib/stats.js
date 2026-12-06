// 11AS Statistics (AGS): drawings for the geometric distribution. Load after engine.js and mech.js.
// Trials as a row of discs (F = failure, S = success), number lines that show which values are included,
// bar charts of P(X = r), a spinner and a die. Every name starts with gd.
'use strict';
window.BOOK_LINE = 'Grade 11AS · Statistics (9709)';
const SUC = '#3ee089', FAI = '#ff5d6c', QC = '#ff8fb1', PC = '#ffd23f', XC = '#c39bff';

// A row of trials from (x, y): seq like 'FFFS'; disc i appears at t0 + i*gap. Returns the discs (groups).
function gdTrials(p, x, y, seq, t0, { gap = .45, r = 34, step = 92, labels = true, nums = true } = {}) {
  return [...seq].map((c, i) => {
    const g = G(p, { x: x + i * step, y, o: 0, s: .6 });
    const col = c === 'S' ? SUC : c === 'F' ? FAI : COL.faint;
    mk('circle', { r, fill: col, stroke: '#0b1633', 'stroke-width': 3 }, g);
    if (labels) T(g, c === '?' ? '?' : c, { y: 12, size: 34, fill: '#0b1633', anchor: 'middle', weight: 800 });
    if (nums) T(g, String(i + 1), { y: r + 38, size: 24, fill: COL.dim, anchor: 'middle', weight: 600 });
    tw(g, { o: 1, s: 1 }, t0 + i * gap, .35, back);
    return g;
  });
}
// A number line of whole numbers lo..hi from x0, k px apart, at y. Returns { x(v), g }.
function gdLine(p, lo, hi, x0, y, k, t0, { size = 26 } = {}) {
  const g = G(p, { o: 0 });
  path(g, `M${x0 - 30} ${y}H${x0 + (hi - lo) * k + 50}`, { stroke: COL.dim, 'stroke-width': 3 });
  path(g, `M${x0 + (hi - lo) * k + 40} ${y - 9}l12 9l-12 9`, { stroke: COL.dim, 'stroke-width': 3, fill: 'none' });
  for (let v = lo; v <= hi; v++) { mk('rect', { x: x0 + (v - lo) * k - 1.5, y: y - 9, width: 3, height: 18, fill: COL.dim }, g);
    T(g, String(v), { x: x0 + (v - lo) * k, y: y + 44, size, fill: COL.chalk, anchor: 'middle', weight: 600 }); }
  show(g, t0);
  return { g, x: v => x0 + (v - lo) * k };
}
// Mark the values in vals on a line L: filled discs in colour col, popping in from t0.
function gdMark(p, L, vals, y, t0, col = SUC, { gap = .08, r = 13 } = {}) {
  return vals.map((v, i) => { const c = mk('circle', { cx: L.x(v), cy: y, r, fill: col }, p); put(c, { o: 0 }); show(c, t0 + i * gap, .25); return c; });
}
// A hollow ring at v (a value NOT included).
function gdRing(p, L, v, y, t0, col = FAI) {
  const c = mk('circle', { cx: L.x(v), cy: y, r: 13, fill: 'none', stroke: col, 'stroke-width': 4 }, p); put(c, { o: 0 }); show(c, t0); return c;
}
// Bars of P(X = r) for r = 1..n with Geo(pp): from x0 along a baseline at y0, bar width bw, h px per unit.
function gdBars(p, pp, n, x0, y0, bw, h, t0, { gap = .12, col = SKY, label = true } = {}) {
  const g = G(p);
  path(g, `M${x0 - 20} ${y0}H${x0 + n * (bw + 14) + 10}`, { stroke: COL.dim, 'stroke-width': 3 });
  const bars = [];
  for (let r = 1; r <= n; r++) {
    const v = (1 - pp) ** (r - 1) * pp, x = x0 + (r - 1) * (bw + 14);
    const b = mk('rect', { x, y: y0 - v * h, width: bw, height: v * h, rx: 4, fill: col }, g);
    put(b, { o: 0 }); show(b, t0 + (r - 1) * gap, .3); bars.push(b);
    if (label) { const t = T(g, String(r), { x: x + bw / 2, y: y0 + 32, size: 22, fill: COL.dim, anchor: 'middle', weight: 600 }); put(t, { o: 0 }); show(t, t0 + (r - 1) * gap); }
  }
  return bars;
}
// A spinner of equal sectors (colours) at (x, y), radius r; the pointer is on top. turn(deg) rotates the disc.
function gdSpinner(p, x, y, r, cols, names = []) {
  const g = G(p, { x, y }), disc = G(g), n = cols.length;
  cols.forEach((c, i) => {
    const a0 = (i / n) * 2 * Math.PI - Math.PI / 2, a1 = ((i + 1) / n) * 2 * Math.PI - Math.PI / 2;
    mk('path', { d: `M0 0L${r * Math.cos(a0)} ${r * Math.sin(a0)}A${r} ${r} 0 0 1 ${r * Math.cos(a1)} ${r * Math.sin(a1)}Z`, fill: c, stroke: '#0b1633', 'stroke-width': 3 }, disc);
    if (names[i]) { const am = (a0 + a1) / 2; T(disc, names[i], { x: r * .62 * Math.cos(am), y: r * .62 * Math.sin(am) + 9, size: 24, fill: '#0b1633', anchor: 'middle', weight: 800 }); }
  });
  mk('circle', { r: 10, fill: COL.chalk }, g);
  mk('path', { d: `M-16 ${-r - 26}L16 ${-r - 26}L0 ${-r + 6}Z`, fill: COL.chalk }, g);
  put(disc, { r: 0 });
  return { g, disc };
}
// A die face showing n (1..6), centred on (x, y), size s.
function gdDie(p, x, y, n, s = 70, col = '#ffffff') {
  const g = G(p, { x, y });
  mk('rect', { x: -s / 2, y: -s / 2, width: s, height: s, rx: s * .18, fill: col, stroke: '#0b1633', 'stroke-width': 3 }, g);
  const d = s * .27, P = { 1: [[0, 0]], 2: [[-d, -d], [d, d]], 3: [[-d, -d], [0, 0], [d, d]], 4: [[-d, -d], [d, -d], [-d, d], [d, d]],
    5: [[-d, -d], [d, -d], [0, 0], [-d, d], [d, d]], 6: [[-d, -d], [d, -d], [-d, 0], [d, 0], [-d, d], [d, d]] }[n];
  P.forEach(([px, py]) => mk('circle', { cx: px, cy: py, r: s * .085, fill: n === 1 ? FAI : '#0b1633' }, g));
  return g;
}
// The question on a card at the top of the stage: number, text (wrapped), and its parts as a list.
function gdQuestion(p, num, text, t0, { w = 1400, size = 30 } = {}) {
  const g = G(p, { o: 0 });
  mk('rect', { x: 70, y: 60, width: 1460, height: 10, rx: 5, fill: GOLD }, g);
  T(g, `QUESTION ${num}`, { x: 100, y: 120, size: 26, fill: GOLD, weight: 800 });
  const t = ipWrap(g, text, 100, 168, w, undefined, { size, fill: COL.chalk, weight: 600 }); put(t, { o: 1 });
  show(g, t0);
  g._bottom = 168 + t._n * size * 1.3;
  return g;
}
// A highlighted key phrase: a gold underline under a text drawn at (x, y).
function gdKey(p, str, x, y, t0, { size = 30, fill = GOLD, note = '', anchor = 'start' } = {}) {
  const g = G(p, { o: 0 }), w = uiW(str, size);
  T(g, str, { x, y, size, fill, weight: 800, anchor });
  const x0 = anchor === 'middle' ? x - w / 2 : x;
  path(g, `M${x0} ${y + 10}H${x0 + w}`, { stroke: fill, 'stroke-width': 4, 'stroke-linecap': 'round' });
  if (note) T(g, note, { x: x0, y: y + 46, size: size * .8, fill: SKY, weight: 600 });
  tw(g, { o: 1 }, t0, .4);
  return g;
}

// A question's opening beat: the question on top, then THE MAIN IDEA, one row a mark (k1, k2, …):
// items = [['Success', 'landing on green'], ['p', '0.25'], …]; pic(p, m) draws on the right (x > 1000).
function gdIdea(num, text, items, pic) {
  return (m) => {
    const p = panel(0), q = gdQuestion(p, num, text, .2), top = q._bottom + 70;
    ipTxt(p, 'THE MAIN IDEA', 100, top, m('k1', -.6), { size: 26, fill: GOLD, weight: 800 });
    items.forEach(([lab, val], i) => {
      const y = top + 70 + i * 66, g = G(p, { o: 0, x: -20 });
      mk('rect', { x: 100, y: y - 42, width: pic ? 900 : 1300, height: 58, rx: 12, fill: '#16285e' }, g);
      T(g, lab, { x: 124, y, size: 26, fill: SKY, weight: 800 });
      T(g, val, { x: 300, y, size: 27, fill: COL.chalk, weight: 600 });
      tw(g, { o: 1, x: 0 }, m('k' + (i + 1)), .45, out);
    });
    if (pic) pic(p, m, top);
  };
}
// The picture behind a "try it" card: the question again on the left, so it stays readable beside the card.
function gdTry(num, text) {
  return () => {
    const p = panel(0);
    ipTxt(p, `QUESTION ${num}  ·  TRY IT FIRST`, 90, 110, .1, { size: 26, fill: GOLD, weight: 800 });
    ipWrap(p, text, 90, 170, 780, .2, { size: 30, fill: COL.chalk });
    ipTxt(p, 'Pause, work it out on paper, then type your answers.', 90, 820, .4, { size: 24, fill: SKY });
  };
}
