// 11AS Statistics (AGS), from the 12A2 Mechanics library: shared helpers. Load after engine.js:  <script src="../lib/mech.js"></script>
// Colours, numbers to 3 s.f., force diagrams (slopes, floors, blocks, arrows, pulleys), the AGS title card,
// the summary and the narrated worked solution that follows every question. Every name starts with ip or mech.
'use strict';

/* ---------- colours that mean something (the same in every chapter) ---------- */
Object.assign(COL, { nat: '#ff8c42', whole: '#46c2ff', int: '#ffd23f', rat: '#ff5fa2', irr: '#3ee089', real: '#c39bff' });
const WCOL = COL.whole;   // weight and its components: sky blue
const RCOL = COL.irr;     // normal reaction: green
const FCOL = COL.nat;     // friction and resistance: orange
const PCOL = COL.int;     // a driving or applied force: gold
const TCOL = COL.rat;     // tension: pink
const VCOL = COL.real;    // velocity and acceleration: violet
const GOLD = '#ffc23d', SKY = '#4cc9ff';
const SURF = '#1d3577', BLOCK = '#2f56b0';   // slope and floor fill, block fill

const RAD = Math.PI / 180, g10 = 10;
const sinD = a => Math.sin(a * RAD), cosD = a => Math.cos(a * RAD), tanD = a => Math.tan(a * RAD);
const atanD = x => Math.atan(x) / RAD;
const f3 = x => (Math.abs(x) >= 1000 ? Math.round(Number(x.toPrecision(3))).toString() : x.toPrecision(3));   // 3 s.f. (2.90 keeps its 0)
// A typed answer is right when it rounds to the exact value at 3 s.f. (0.577, 0.5774 and 0.57735 all pass).
const sf3 = x => vals => { const u = 10 ** (Math.floor(Math.log10(Math.abs(x))) - 2); return Math.abs(vals[0] - x) <= u / 2 + 1e-9; };
// Round every number in the given objects to 9 decimals, so 2.5000000000000004 shows (and is marked) as 2.5.
function mechClean(...objs) { for (const o of objs) for (const k in o) if (typeof o[k] === 'number') o[k] = +o[k].toFixed(9); }
const sfBox = x => ({ box: f3(x) });

/* ---------- text and maths on the stage ---------- */
const ipTxt = (p, s, x, y, t0, { size = 32, fill = COL.chalk, anchor = 'start', weight = 600 } = {}) => {
  const e = T(p, s, { x, y, size, fill, anchor, weight, o: 0 }); show(e, t0); return e; };
const ipEq = (p, parts, x, y, t0, { fill = COL.chalk, size = 44, anchor = 'start' } = {}) => {
  const e = M(p, [].concat(parts), { x, y, size, fill, anchor, o: 0 }); show(e, t0); return e; };
// maths, then a unit set as upright text after it
function ipEqU(p, parts, unit, x, y, t0, { fill = COL.chalk, size = 44 } = {}) {
  const g = G(p, { o: 0 }), e = M(g, [].concat(parts), { x, y, size, fill, anchor: 'start' });
  if (unit) T(g, unit, { x: x + e._w + 12, y, size: size * .8, fill, weight: 500 });
  show(g, t0); return g;
}
function ipBox(p, x, y, w, h, t0, color = GOLD) {
  const r = mk('rect', { x, y, width: w, height: h, rx: 12, fill: 'none', stroke: color, 'stroke-width': 3 }, p);
  put(r, { o: 0 }); show(r, t0); return r;
}
// Lines of text no wider than w; returns the lines.
function ipLines(str, w, size, weight = 600) {
  ctx2d.font = `${weight} ${size}px ${UI}`;
  const out = []; let line = '';
  for (const word of String(str).split(' ')) {
    const t = line ? line + ' ' + word : word;
    if (line && ctx2d.measureText(t).width > w) { out.push(line); line = word; } else line = t;
  }
  if (line) out.push(line);
  return out;
}
// Wrapped text in a group (fades in at t0); g._n is its number of lines.
function ipWrap(p, str, x, y, w, t0, { size = 26, fill = COL.chalk, weight = 600, lh = 1.3 } = {}) {
  const g = G(p, { o: 0 }), ls = ipLines(str, w, size, weight);
  ls.forEach((s, i) => T(g, s, { x, y: y + i * size * lh, size, fill, weight }));
  g._n = ls.length; if (t0 !== undefined) show(g, t0); return g;
}

/* ---------- surfaces ---------- */
// A slope: corner A = (x0, y0), surface L px long at th degrees. at(d) is the surface point d px up from A.
function ipSlope(p, { x0 = 110, y0 = 690, L = 860, th = 25, t0 = .2, quick = false, angle = `${th}°`, rough = true, note = '' } = {}) {
  const c = cosD(th), s = sinD(th), B = [x0 + L * c, y0 - L * s];
  const g = G(p, { o: quick ? 1 : 0 });
  mk('path', { d: `M${x0} ${y0}L${B[0]} ${B[1]}L${B[0]} ${y0}Z`, fill: SURF }, g);
  path(g, `M${x0 - 60} ${y0}H${B[0] + 60}`, { stroke: COL.faint, 'stroke-width': 3 });
  path(g, `M${x0} ${y0}L${B[0]} ${B[1]}L${B[0]} ${y0}`, { stroke: COL.chalk, 'stroke-width': 4, fill: 'none', 'stroke-linejoin': 'round' });
  if (rough) {   // short hatching just under the surface: a rough plane
    let d = '';
    for (let k = 26; k < L - 20; k += 24) {
      const px = x0 + k * c, py = y0 - k * s;
      d += `M${px} ${py}l${(s * 15 - c * 9).toFixed(1)} ${(c * 15 + s * 9).toFixed(1)}`;
    }
    path(g, d, { stroke: COL.dim, 'stroke-width': 2 });
  }
  const r = 96;
  path(g, `M${x0 + r} ${y0}A${r} ${r} 0 0 0 ${x0 + r * c} ${y0 - r * s}`, { stroke: GOLD, 'stroke-width': 2.5, fill: 'none' });
  const la = th / 2 * RAD;
  T(g, angle, { x: x0 + (r + 44) * Math.cos(la), y: y0 - (r + 44) * Math.sin(la) + 10, size: 30, fill: GOLD, anchor: 'middle', weight: 700 });
  if (note) T(g, note, { x: B[0] - 24, y: y0 - 26, size: 28, fill: COL.dim, anchor: 'end', weight: 600 });
  if (!quick) show(g, t0, .6);
  return { g, th, c, s, x0, y0, L, at: d => [x0 + d * c, y0 - d * s],
    up: -th, down: 180 - th, out: -90 - th, into: 90 - th };
}
// A horizontal floor from x0 to x1 at y, smooth or rough; the same interface as a slope (th = 0, up = right).
function ipFloor(p, { x0 = 80, x1 = 1000, y = 640, t0 = .2, quick = false, rough = false, note = '' } = {}) {
  const g = G(p, { o: quick ? 1 : 0 });
  mk('rect', { x: x0, y, width: x1 - x0, height: 40, fill: SURF }, g);
  path(g, `M${x0} ${y}H${x1}`, { stroke: COL.chalk, 'stroke-width': 4 });
  if (rough) { let d = ''; for (let x = x0 + 14; x < x1; x += 24) d += `M${x} ${y}l-9 15`; path(g, d, { stroke: COL.dim, 'stroke-width': 2 }); }
  if (note) T(g, note, { x: x1 - 16, y: y + 76, size: 28, fill: COL.dim, anchor: 'end', weight: 600 });
  if (!quick) show(g, t0, .6);
  return { g, th: 0, c: 1, s: 0, x0, y0: y, L: x1 - x0, at: d => [x0 + d, y], up: 0, down: 180, out: -90, into: 90 };
}

// A block standing on a surface S, its bottom centre at distance d. ctr(d) is its centre, edge(d, ±1) a bottom corner.
function ipBlock(p, S, d, { w = 130, h = 84, label = '', o = 1, inside = false } = {}) {
  const g = G(p, { r: -S.th, o });
  mk('rect', { x: -w / 2, y: -h, width: w, height: h, rx: 8, fill: BLOCK, stroke: COL.chalk, 'stroke-width': 3 }, g);
  if (label) T(g, label, inside ? { y: -h / 2 + 11, size: 30, fill: COL.chalk, anchor: 'middle', weight: 800 }
    : { x: w / 2 + 6, y: -h - 14, size: 28, fill: COL.chalk, anchor: 'start', weight: 700 });
  g._h = h; g._w = w;
  g.ctr = dd => { const [x, y] = S.at(dd); return [x - S.s * h / 2, y - S.c * h / 2]; };
  g.place = dd => { const [x, y] = S.at(dd); put(g, { x, y }); };
  g.edge = (dd, dir) => S.at(dd + dir * w / 2);
  g.place(d);
  return g;
}
// A box hanging free (a lift, a weight on a string), centred on (x, y).
function ipHanger(p, x, y, { w = 110, h = 90, label = '', o = 1 } = {}) {
  const g = G(p, { x, y, o });
  mk('rect', { x: -w / 2, y: -h / 2, width: w, height: h, rx: 8, fill: BLOCK, stroke: COL.chalk, 'stroke-width': 3 }, g);
  if (label) T(g, label, { y: 11, size: 30, fill: COL.chalk, anchor: 'middle', weight: 800 });
  return g;
}
// A particle (a dot) at (x, y).
function ipDot(p, x, y, { r = 13, label = '', o = 1 } = {}) {
  const g = G(p, { x, y, o });
  mk('circle', { r, fill: COL.chalk }, g);
  if (label) T(g, label, { x: 22, y: -18, size: 30, fill: COL.chalk, weight: 700 });
  return g;
}
// A fixed smooth pulley at (x, y), radius r, with its support.
function ipPulley(p, x, y, { r = 34, up = true, o = 1 } = {}) {
  const g = G(p, { o });
  if (up) path(g, `M${x} ${y}V${y - 90}M${x - 70} ${y - 90}H${x + 70}`, { stroke: COL.dim, 'stroke-width': 4 });
  mk('circle', { cx: x, cy: y, r, fill: SURF, stroke: COL.chalk, 'stroke-width': 4 }, g);
  mk('circle', { cx: x, cy: y, r: 5, fill: COL.chalk }, g);
  return g;
}
// A ceiling bar from x0 to x1 at y, hatched above.
function ipCeiling(p, x0, x1, y, t0 = .2) {
  const g = G(p, { o: 0 });
  path(g, `M${x0} ${y}H${x1}`, { stroke: COL.chalk, 'stroke-width': 5 });
  let d = ''; for (let x = x0 + 10; x < x1; x += 22) d += `M${x} ${y}l12 -14`;
  path(g, d, { stroke: COL.dim, 'stroke-width': 2 });
  show(g, t0); return g;
}

/* ---------- force arrows ---------- */
// a.set(x, y, len, ang, text, dx, dy): from (x, y), len px, at ang degrees (0 right, 90 down); label past the tip.
function ipArrow(p, color, { w = 7, dash = false, size = 30, lab = [0, 0] } = {}) {
  const g = G(p);
  const shaft = mk('path', { stroke: color, 'stroke-width': w, fill: 'none', 'stroke-linecap': 'round', ...(dash ? { 'stroke-dasharray': '14 10' } : {}) }, g);
  const head = mk('path', { fill: color }, g);
  const t = T(g, '', { size, fill: color, anchor: 'middle', weight: 700 });
  g.set = (x, y, len, ang, text = '', dx = lab[0], dy = lab[1]) => {
    const r = ang * RAD, c = Math.cos(r), s = Math.sin(r), hl = 14 + 2 * w, hw = 7 + w;
    if (len < 4) { shaft.setAttribute('d', ''); head.setAttribute('d', ''); t.textContent = ''; put(t, { x, y }); return; }   // same frame however it was reached
    const x2 = x + len * c, y2 = y + len * s, bx = x2 - hl * c, by = y2 - hl * s;
    shaft.setAttribute('d', `M${x.toFixed(1)} ${y.toFixed(1)}L${bx.toFixed(1)} ${by.toFixed(1)}`);
    head.setAttribute('d', `M${x2.toFixed(1)} ${y2.toFixed(1)}L${(bx - hw * s).toFixed(1)} ${(by + hw * c).toFixed(1)}L${(bx + hw * s).toFixed(1)} ${(by - hw * c).toFixed(1)}Z`);
    if (t.textContent !== text) t.textContent = text;
    const half = uiW(text, size) / 2, k = 16 + Math.abs(c) * half + Math.abs(s) * size * .45;
    put(t, { x: x2 + c * k + dx, y: y2 + s * k + size * .35 + dy });
  };
  return g;
}
// An arrow that grows from nothing to len over dur, from t0 (label offset dx, dy).
function ipGrow(a, x, y, len, ang, text, t0, dur = .6, dx = 0, dy = 0) {
  a.set(x, y, 0, ang, ''); prog(q => a.set(x, y, len * q, ang, text, dx, dy), t0, dur, out);
}
// One call: a new arrow in colour col, grown at t0.
function ipForce(p, col, x, y, len, ang, text, t0, { dash = false, w = 7, dx = 0, dy = 0, dur = .6 } = {}) {
  const a = ipArrow(p, col, { dash, w: dash ? 5 : w }); ipGrow(a, x, y, len, ang, text, t0, dur, dx, dy); return a;
}

/* ---------- AGS title card, summary, worked solutions ---------- */
// The chapter's opening: AGS crest and name, the pack's section, the title and one line of purpose.
function mechIntro(section, title, sub, m, D, { subMark = 'sub' } = {}) {
  const g = G(scene, { o: 0, y: 24 });
  mk('rect', { x: 640, y: 92, width: 320, height: 164, rx: 18, fill: '#ffffff' }, g);
  mk('image', { href: '../img/logo-ags.jpg', x: 662, y: 104, width: 276, height: 141 }, g);
  T(g, 'ADVANCED GENERATIONS INTERNATIONAL SCHOOLS', { x: 800, y: 300, size: 24, fill: GOLD, anchor: 'middle', weight: 800 });
  T(g, `${window.BOOK_LINE || 'Grade 12A2 · Mechanics (9709)'} · ${section}`, { x: 800, y: 345, size: 28, fill: COL.dim, anchor: 'middle', weight: 600 });
  T(g, title, { x: 800, y: 450, size: 78, weight: 700, anchor: 'middle' });
  path(g, 'M560 486H1040', { stroke: GOLD, 'stroke-width': 5, 'stroke-linecap': 'round' });
  tw(g, { o: 1, y: 0 }, .2, 1.1, out);
  const s = ipTxt(scene, sub, 800, 560, m(subMark), { size: 34, fill: SKY, anchor: 'middle' });
  const f = ipTxt(scene, 'AGS High School Math Dept.', 800, 830, 1, { size: 22, fill: COL.faint, anchor: 'middle' });
  tw(g, { o: 0, y: -24 }, D - .9, .8); hide(s, D - .9, .8); hide(f, D - .9, .8);
}
// The summary: numbered takeaways at marks w1, w2, …
function mechWrap(items) {
  return (m) => {
    const p = panel(0);
    ipTxt(p, 'KEY POINTS', 200, 150, .2, { size: 26, fill: GOLD, weight: 800 });
    const hues = [SKY, COL.irr, COL.nat, COL.int, COL.rat];
    items.forEach((str, i) => {
      const g = G(p, { x: -16, y: 250 + i * 125, o: 0 });
      mk('circle', { cx: 200, cy: -12, r: 28, fill: hues[i % hues.length] }, g);
      T(g, String(i + 1), { x: 200, y: -1, size: 30, fill: '#0b1633', weight: 800, anchor: 'middle' });
      T(g, str, { x: 262, size: 34, weight: 600 });
      tw(g, { o: 1, x: 0 }, m('w' + (i + 1)), .6);
    });
  };
}
// A worked solution, one step a mark (s1, s2, …): the step's maths on the left, the reason beside it.
// steps: [{ m: 'R = 50 cos 30°', u: 'N', why: 'the reason', ans: true?, txt: true? (words, not maths) }]
function mechSol(label, prompt, steps) {
  return (m) => {
    const p = panel(0);
    ipTxt(p, 'WORKED SOLUTION  ·  ' + label.toUpperCase(), 100, 86, .1, { size: 24, fill: GOLD, weight: 800 });
    const q = ipWrap(p, prompt, 100, 136, 1400, .3, { size: 27, fill: COL.dim, weight: 600 });
    const top = 136 + q._n * 35 + 40, rowH = Math.min(100, (800 - top) / steps.length);
    path(p, `M100 ${top - 34}H1500`, { stroke: COL.faint, 'stroke-width': 2 });
    steps.forEach((st, i) => {
      const y = top + i * rowH + 28, t0 = m('s' + (i + 1)), g = G(p, { o: 0, x: -20 });
      mk('circle', { cx: 130, cy: y - 12, r: 22, fill: st.ans ? GOLD : SKY }, g);
      T(g, String(i + 1), { x: 130, y: y - 2, size: 24, fill: '#0b1633', weight: 800, anchor: 'middle' });
      const col = st.ans ? GOLD : COL.chalk, size = st.ans ? 40 : 36;
      let w;
      if (st.txt) { w = T(g, st.m, { x: 175, y, size: 30, fill: col, weight: 700 }); }
      else { const e = M(g, [].concat(st.m), { x: 175, y, size, fill: col, anchor: 'start' }); w = e;
        if (st.u) T(g, st.u, { x: 175 + e._w + 10, y, size: size * .8, fill: col, weight: 500 }); }
      if (st.ans) mk('rect', { x: 160, y: y - size - 6, width: Math.min(740, (w._w || uiW(st.m, 30)) + (st.u ? uiW(st.u, 32) + 40 : 30)), height: size + 26, rx: 10, fill: 'none', stroke: GOLD, 'stroke-width': 3 }, g);
      const why = ipWrap(g, st.why, 910, y - 12, 600, undefined, { size: 24, fill: SKY, weight: 600, lh: 1.25 });
      put(why, { o: 1, y: -(why._n - 1) * 15 });
      tw(g, { o: 1, x: 0 }, t0, .5, out);
    });
  };
}
// The short note under a card's answer: the result and a pointer to the full solution.
const CARD = { x: 930, y: 60, w: 650, cls: 'side' };   // top right, as tall as its content needs
const mechNote = s => `${s}  ▶ The full worked solution plays next.`;
