// Calculus III (Math 203): the explained-solutions book. Load after engine.js, mathjax.js and mech.js.
// Every question is two kinds of scene, both built from data in the chapter:
//   cqIdea   the question, the main idea, the rules we use (and a correction when the sheet had one)
//   cqSteps  the solution, one item a mark (s1, s2, …): a step with its maths and its "Why?", a part heading,
//            the final answer, a note, or the common mistakes
// cqBeats(QS) turns a chapter's list of questions into BEATS. No questions for the students: explanation only.
// Every name starts with cq.
'use strict';
window.BOOK_LINE = 'Calculus III (Math 203)';
if (TRANSLATIONS.en) TRANSLATIONS.en.aboutMinutes = 'About {n} minutes, with sound: every step explained.';
const CQ = { blue: '#2f64d6', green: '#1f9d55', red: '#ff6b4a', orange: '#ff8c42', why: '#ffb347', note: '#9fb2e6',
  ink: COL.chalk, dim: COL.dim, gold: '#ffc23d', sky: '#4cc9ff', box: '#16285e', box2: '#1a2f6b' };
const CQ_L = 100, CQ_R = 1500;   // the text column on the 1600-wide stage

// A TeX formula's size at `size` px: width, height above and below the baseline.
function cqMeasure(tex, size) {
  const e = M(scene, [TX(tex)], { size, o: 0 }), r = { w: e._w, a: Math.max(e._ascent, size * .75), d: Math.max(e._descent, size * .25) };
  e.remove(); return r;
}
// The largest size (down to 60 %) at which a formula fits in maxW.
function cqFit(tex, size, maxW) { const w = cqMeasure(tex, size).w; return w > maxW ? Math.max(size * .6, size * maxW / w) : size; }
// One TeX formula at (x, baseline y), left-aligned.
const cqTex = (p, tex, x, y, size, fill = CQ.ink) => M(p, [TX(tex)], { x, y, size, fill, anchor: 'start' });
// Wrapped words; returns the group, its line count in g._n and its height in g._h.
function cqWords(p, str, x, y, w, { size = 27, fill = CQ.ink, weight = 600, lh = 1.32 } = {}) {
  const g = ipWrap(p, str, x, y + size * .8, w, undefined, { size, fill, weight, lh });
  g._h = g._n * size * lh; put(g, { o: 1 }); return g;
}
// A coloured tab with a heading (MAIN IDEA, RULES WE USE …), as on the sheet.
function cqTab(p, label, x, y, w, color) {
  mk('rect', { x, y, width: w, height: 38, rx: 8, fill: color }, p);
  T(p, label, { x: x + 16, y: y + 27, size: 22, fill: '#ffffff', weight: 800 });
}

/* ---------- the title card ---------- */
function cqIntro(title, sub, m, D) {
  const g = G(scene, { o: 0, y: 24 });
  mk('rect', { x: 260, y: 110, width: 1080, height: 330, rx: 26, fill: '#1f4aa8' }, g);
  T(g, 'Calculus III  (Math 203)', { x: 800, y: 196, size: 64, weight: 800, anchor: 'middle' });
  T(g, 'Course Summary  •  Final Review', { x: 800, y: 250, size: 32, fill: '#dfe7ff', anchor: 'middle', weight: 500 });
  mk('rect', { x: 560, y: 280, width: 480, height: 64, rx: 12, fill: CQ.red }, g);
  T(g, 'Step-by-Step Explained Solutions', { x: 800, y: 322, size: 30, weight: 800, anchor: 'middle' });
  T(g, 'The idea, the rules, every step and why we do it', { x: 800, y: 400, size: 26, fill: '#dfe7ff', anchor: 'middle', weight: 500 });
  T(g, title, { x: 800, y: 548, size: 66, weight: 800, anchor: 'middle', fill: CQ.gold });
  tw(g, { o: 1, y: 0 }, .2, 1.1, out);
  const s = G(scene, { o: 0 });
  ipLines(sub, 1080, 32).forEach((l, i) => T(s, l, { x: 800, y: 640 + i * 44, size: 32, fill: CQ.sky, anchor: 'middle', weight: 600 }));
  show(s, m('sub'));
  const f = ipTxt(scene, 'Prepared by Mr Abdelsalam Al Masry', 800, 830, 1, { size: 26, fill: COL.dim, anchor: 'middle' });
  tw(g, { o: 0, y: -24 }, D - .9, .8); hide(s, D - .9, .8); hide(f, D - .9, .8);
}

/* ---------- a question's badge and text ---------- */
// The question at the top of a scene: a red Qn badge, its chapter tag, its TeX lines. Returns the y below it.
function cqHead(p, Q, { small = false } = {}) {
  const size = small ? 30 : 36, top = 58;
  mk('rect', { x: CQ_L, y: top, width: 96, height: 50, rx: 10, fill: CQ.red }, p);
  T(p, 'Q' + Q.n, { x: CQ_L + 48, y: top + 36, size: 30, weight: 800, anchor: 'middle' });
  if (Q.tag) { const w = uiW(Q.tag, 20) + 28;
    mk('rect', { x: CQ_R - w, y: top + 8, width: w, height: 36, rx: 18, fill: 'none', stroke: CQ.red, 'stroke-width': 2 }, p);
    T(p, Q.tag, { x: CQ_R - w / 2, y: top + 32, size: 20, fill: '#ffb3a1', anchor: 'middle', weight: 700 }); }
  let y = top + 4;
  const tagW = Q.tag ? uiW(Q.tag, 20) + 48 : 0;
  [].concat(Q.q).forEach((tex, i) => {
    const sz = cqFit(tex, size, CQ_R - CQ_L - 120 - (i ? 0 : tagW)), b = cqMeasure(tex, sz); y += (i ? b.a + 12 : Math.max(b.a, 34));
    cqTex(p, tex, CQ_L + 120, y, sz, CQ.ink); y += b.d;
  });
  return Math.max(y, top + 50) + 26;
}

/* ---------- the idea scene: main idea, rules, correction (marks k1, r1…rN, fix) ---------- */
function cqIdea(Q) {
  return (m) => {
    const p = panel(0), body = G(p);
    let y = cqHead(body, Q);
    const fig = Q.ideaFig, w = fig ? 880 : CQ_R - CQ_L;
    if (Q.fix) {
      const g = G(body, { o: 0 }), t = cqWords(g, Q.fix, CQ_L + 150, y + 14, w - 170, { size: 23, fill: '#ffd9c2', weight: 600 });
      g.prepend(mk('rect', { x: CQ_L, y, width: w, height: t._h + 26, rx: 10, fill: '#3a2414', stroke: CQ.orange, 'stroke-width': 2 }, g));
      T(g, 'Correction', { x: CQ_L + 16, y: y + 36, size: 23, fill: CQ.orange, weight: 800 });
      show(g, m('fix')); y += t._h + 26 + 22;
    }
    // MAIN IDEA
    const gi = G(body, { o: 0 });
    cqTab(gi, 'Main idea of the question', CQ_L, y, w, CQ.blue);
    const ti = cqWords(gi, Q.idea, CQ_L + 18, y + 48, w - 36, { size: 28 });
    show(gi, m('k1')); y += 48 + ti._h + 26;
    // RULES WE USE
    if (Q.rules && Q.rules.length) {
      const gt = G(body, { o: 0 }); cqTab(gt, 'Rules and formulas we use', CQ_L, y, w, CQ.green); show(gt, m('r1', -.3)); y += 52;
      Q.rules.forEach((r, i) => {
        const g = G(body, { o: 0, x: -16 }), size = 32;
        if (r.txt) { const t = cqWords(g, '•  ' + r.txt, CQ_L + 18, y, w - 36, { size: 27, fill: CQ.ink }); y += t._h + 14; }
        else { const sz = cqFit(r, size, w - 60), b = cqMeasure(r, sz); mk('circle', { cx: CQ_L + 26, cy: y + b.a - 10, r: 6, fill: CQ.green }, g);
          cqTex(g, r, CQ_L + 48, y + b.a, sz); y += b.a + b.d + 16; }
        tw(g, { o: 1, x: 0 }, m('r' + (i + 1)), .5, out);
      });
    }
    if (fig) fig(p, m, { x: 1010, y: 150, w: 530, h: 690 });
    if (y > 870) { const k = (870 - 40) / (y - 40); put(body, { s: k, x: CQ_L * (1 - k), y: 40 * (1 - k) }); }
  };
}

/* ---------- the solution scene (marks s1…sN, one per item) ---------- */
// items: { s: 3, h: 'Title', tex: 'TeX' | ['line 1', 'line 2'], why: 'reason' }  a numbered step (tex or why may be absent)
//        { part: 'TeX' }   a part heading       { final: 'TeX' }   the final answer
//        { note: 'words' } a note               { mistake: 'words' } the common mistakes
function cqSteps(Q, items, { fig, sub = '' } = {}) {
  return (m) => {
    const p = panel(0), body = G(p);
    mk('rect', { x: CQ_L, y: 40, width: 96, height: 44, rx: 10, fill: CQ.red }, body);
    T(body, 'Q' + Q.n, { x: CQ_L + 48, y: 72, size: 28, weight: 800, anchor: 'middle' });
    T(body, (Q.title || '') + (sub ? '  ·  ' + sub : ''), { x: CQ_L + 116, y: 72, size: 26, fill: CQ.gold, weight: 800 });
    path(body, `M${CQ_L} 104H${CQ_R}`, { stroke: COL.faint, 'stroke-width': 2 });
    const w = fig ? 900 : CQ_R - CQ_L;
    let y = 128;
    items.forEach((it, i) => {
      const g = G(body, { o: 0, x: -18 }), t0 = m('s' + (i + 1));
      if (it.part) {
        const ps = cqFit(it.part, 34, w), b = cqMeasure(it.part, ps);
        cqTex(g, it.part, CQ_L, y + b.a, ps, CQ.red);
        path(g, `M${CQ_L} ${y + b.a + b.d + 8}H${CQ_L + w}`, { stroke: CQ.red, 'stroke-width': 2 });
        y += b.a + b.d + 26;
      } else if (it.final) {
        const lab = 'Final answer:', lw = uiW(lab, 28) + 30, lines = [].concat(it.final), fs = lines.map(l => cqFit(l, 36, w - lw - 40)), bs = lines.map((l, k) => cqMeasure(l, fs[k]));
        const h = bs.reduce((a, b) => a + b.a + b.d + 10, 0) + 24;
        mk('rect', { x: CQ_L, y, width: w, height: h, rx: 12, fill: '#13361f', stroke: '#3ee089', 'stroke-width': 3 }, g);
        T(g, lab, { x: CQ_L + 18, y: y + 12 + bs[0].a, size: 28, fill: '#3ee089', weight: 800 });
        let yy = y + 12;
        lines.forEach((l, k) => { yy += bs[k].a; cqTex(g, l, CQ_L + 18 + lw, yy, fs[k], CQ.gold); yy += bs[k].d + 10; });
        y += h + 20;
      } else if (it.note || it.mistake) {
        const bad = !!it.mistake, lab = bad ? 'Common mistakes:' : 'Note:';
        const words = cqWords(g, lab + ' ' + (it.note || it.mistake), CQ_L + 18, y + 12, w - 36, { size: 24, fill: bad ? '#ffd0d0' : '#dfe7ff' });
        const ft = words.querySelector('text'), rest = ft.textContent.slice(lab.length);
        ft.textContent = ''; mk('tspan', { fill: bad ? '#ff7b7b' : CQ.note, 'font-weight': 800 }, ft).textContent = lab;
        mk('tspan', {}, ft).textContent = rest;
        const r = mk('rect', { x: CQ_L, y, width: w, height: words._h + 22, rx: 10, fill: bad ? '#3a1820' : '#1c2c60', stroke: bad ? '#ff7b7b' : CQ.note, 'stroke-width': 2 }, g);
        g.prepend(r); y += words._h + 22 + 18;
      } else {
        const ns = typeof it.s === 'string' ? it.s : 'Step ' + it.s, bw = uiW(ns, 22) + 26;
        mk('rect', { x: CQ_L, y, width: bw, height: 36, rx: 6, fill: CQ.blue }, g);
        T(g, ns, { x: CQ_L + bw / 2, y: y + 26, size: 22, weight: 800, anchor: 'middle' });
        if (it.h) cqTex(g, it.h, CQ_L + bw + 14, y + 28, cqFit(it.h, 30, w - bw - 20), CQ.sky);
        y += 50;
        for (const l of [].concat(it.tex || [])) {
          const size = cqFit(l, it.size || 36, w - (fig ? 30 : 60)), b = cqMeasure(l, size);
          cqTex(g, l, CQ_L + (fig ? 30 : 60), y + b.a, size); y += b.a + b.d + 12;
        }
        if (it.why) {
          y += 2;
          const t = cqWords(g, 'Why?  ' + it.why, CQ_L + 22, y + 10, w - 40, { size: 25, fill: '#fff1d6' });
          const ft = t.querySelector('text'), rest = ft.textContent.slice(4);
          ft.textContent = ''; const a = mk('tspan', { fill: CQ.why, 'font-weight': 800 }, ft); a.textContent = 'Why?';
          mk('tspan', {}, ft).textContent = rest;
          const r = mk('rect', { x: CQ_L, y, width: w, height: t._h + 18, fill: '#2b2a3f' }, g);
          const bar = mk('rect', { x: CQ_L, y, width: 6, height: t._h + 18, fill: CQ.why }, g);
          g.prepend(bar); g.prepend(r); y += t._h + 18;
        }
        y += 22;
      }
      tw(g, { o: 1, x: 0 }, t0, .5, out);
    });
    if (fig) fig(p, m, { x: 1030, y: 130, w: 520, h: 700 });
    if (y > 880) { const k = (880 - 40) / (y - 40); put(body, { s: k, x: CQ_L * (1 - k), y: 40 * (1 - k) }); }
  };
}

/* ---------- graphs ---------- */
// Axes with a light grid in a box: world [x0, x1] × [y0, y1] mapped into the pixel box. Returns X, Y and the group.
function cqAxes(p, box, [x0, x1], [y0, y1], t0, { step = 1, lab = 2, xl = 'x', yl = 'y', fit = true } = {}) {
  let k = Math.min(box.w / (x1 - x0), box.h / (y1 - y0));
  if (!fit) k = box.w / (x1 - x0);
  const ox = box.x + (box.w - k * (x1 - x0)) / 2, oy = box.y + (box.h - k * (y1 - y0)) / 2;
  const X = x => ox + (x - x0) * k, Y = y => oy + (y1 - y) * k, g = G(p, { o: 0 });
  mk('rect', { x: X(x0), y: Y(y1), width: k * (x1 - x0), height: k * (y1 - y0), fill: '#0b1740', stroke: COL.faint, 'stroke-width': 1.5 }, g);
  let d = '';
  for (let x = Math.ceil(x0 / step) * step; x <= x1; x += step) d += `M${X(x)} ${Y(y0)}V${Y(y1)}`;
  for (let y = Math.ceil(y0 / step) * step; y <= y1; y += step) d += `M${X(x0)} ${Y(y)}H${X(x1)}`;
  path(g, d, { stroke: COL.chalk, 'stroke-opacity': .1, 'stroke-width': 1.2 });
  const ax = { stroke: '#7fa2ff', 'stroke-width': 3 };
  if (y0 <= 0 && y1 >= 0) path(g, `M${X(x0)} ${Y(0)}H${X(x1) + 14}`, ax);
  if (x0 <= 0 && x1 >= 0) path(g, `M${X(0)} ${Y(y0)}V${Y(y1) - 14}`, ax);
  T(g, xl, { x: X(x1) + 22, y: Y(0) + 8, size: 24, fill: '#7fa2ff', weight: 800 });
  T(g, yl, { x: X(0) + 10, y: Y(y1) - 18, size: 24, fill: '#7fa2ff', weight: 800 });
  for (let x = Math.ceil(x0 / lab) * lab; x <= x1; x += lab) if (x) T(g, String(x).replace('-', '−'), { x: X(x), y: Y(0) + 26, size: 18, fill: COL.dim, anchor: 'middle' });
  for (let y = Math.ceil(y0 / lab) * lab; y <= y1; y += lab) if (y) T(g, String(y).replace('-', '−'), { x: X(0) - 8, y: Y(y) + 6, size: 18, fill: COL.dim, anchor: 'end' });
  show(g, t0, .5);
  return { g, X, Y, k };
}
// A curve (x(t), y(t)) for t in [a, b], drawn in from t0.
function cqCurve(p, A, f, a, b, t0, { color = CQ.ink, w = 4, n = 240, dash = false, dur = 1.2, fill } = {}) {
  let d = '';
  for (let i = 0; i <= n; i++) { const [x, y] = f(a + (b - a) * i / n); d += (i ? 'L' : 'M') + A.X(x).toFixed(1) + ' ' + A.Y(y).toFixed(1); }
  if (fill) { const s = mk('path', { d: d + 'Z', fill, 'fill-opacity': .35, stroke: 'none' }, p); put(s, { o: 0 }); show(s, t0 + dur * .7, .5); }
  const e = path(p, d, { stroke: color, 'stroke-width': w, ...(dash ? { 'stroke-dasharray': '10 8' } : {}) }, dash ? { o: 0 } : { d: 0 });
  if (dash) show(e, t0, .5); else draw(e, t0, dur);
  return e;
}
// A labelled point.
function cqPt(p, A, x, y, label, t0, { color = CQ.red, dx = 10, dy = -12, anchor = 'start', size = 20 } = {}) {
  const g = G(p, { o: 0 });
  mk('circle', { cx: A.X(x), cy: A.Y(y), r: 7, fill: color }, g);
  if (label) T(g, label, { x: A.X(x) + dx, y: A.Y(y) + dy, size, fill: color, weight: 800, anchor });
  show(g, t0, .35); return g;
}

/* ---------- the chapter's beats ---------- */
// QS: [{ n, tag, title, q, idea, rules, fix?, ideaFig?, parts: [{ items, fig?, sub? }, …] }, …]
function cqBeats(intro, QS, wrap) {
  const out = [['intro', intro.title, (m, D) => cqIntro(intro.title, intro.sub, m, D)]];
  for (const Q of QS) {
    out.push([`q${Q.n}`, `Question ${Q.n}: the idea`, cqIdea(Q)]);
    Q.parts.forEach((pt, i) => out.push([`q${Q.n}${'abcdefgh'[i]}`, `Question ${Q.n}: step by step` + (Q.parts.length > 1 ? ` (${i + 1})` : ''), cqSteps(Q, pt.items, pt)]));
  }
  if (wrap) out.push(['wrap', 'Summary', mechWrap(wrap)]);
  out.push(['finish', 'Finished', () => { panel(0); }, { ask: finishCard }]);
  return out.map(([id, title, run, extra]) => ({ id, title, run, ...extra }));
}

// The end card: no scores in this book (it has no questions to answer), just the way on.
finishCard = function () {
  const c = card(SCREEN, 'fin');
  progress(p => { p.done = [...new Set([...(p.done || []), CHAPTER.number])]; });
  const home = h('a', 'btn quiet', translate('allChapters')); home.href = $('bHome').href;
  const again = h('button', 'btn' + (CHAPTER.next ? ' quiet' : ' go'), [translate('watchAgain'), kbd(CHAPTER.next ? 'R' : 'Enter')]);
  again.onclick = restart;
  const next = CHAPTER.next && h('button', 'btn go', [translate('nextChapter'), kbd('Enter')]);
  if (next) next.onclick = () => { location.href = CHAPTER.next; };
  P.keys = e => e.key === 'Enter' ? ((next ? next.onclick() : restart()), true) : isShortcut(e, 'r') ? (restart(), true) : false;
  const guide = mascotEl(240);
  c.append(h('div', 'finwrap', [guide, h('p', 'kicker', translate('chapterComplete', { n: CHAPTER.label ?? CHAPTER.number })), h('p', 'prompt', CHAPTER.title),
    h('p', 'fb', 'Well done. Watch any question again from the chapter list (≡) whenever you need it.'), h('div', 'acts', next ? [home, again, next] : [home, again])]));
};
