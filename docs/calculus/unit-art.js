// Chalk sketches for the unit headers on the contents page, one per unit, drawn in the unit's colour.
// Each entry is the inside of an SVG with viewBox 0 0 600 180; keep the left ~200 px light (the unit title sits there
// on narrow screens). Classes, styled in lib/units.css:
//   d  a stroke that draws itself in when the unit scrolls into view (--k orders the strokes)
//   t  text or a filled shape that fades in
//   a  faint chalk white instead of the unit colour;  faint  even fainter
// A sketch may add one looping motion after it is drawn: give an element a class that lib/units.css animates (swap-a,
// hop, orbit, ride, spin, tilt, breathe, ...), or add your own .seen .unit-art .NAME rule and keyframes in a <style> in index.html.
'use strict';
(() => {
  let k = 0;
  const P = (d, cls = '', extra = '') => `<path class="d ${cls}" pathLength="1" style="--k:${k++}" d="${d}" ${extra}/>`;
  const Tx = (x, y, s, size = 24, cls = '', anchor = 'start') => `<text class="t ${cls}" style="--k:${k++}" x="${x}" y="${y}" font-size="${size}" text-anchor="${anchor}">${s}</text>`;
  const C = (cx, cy, r, cls = '') => `<circle class="d ${cls}" pathLength="1" style="--k:${k++}" cx="${cx}" cy="${cy}" r="${r}"/>`;
  const reset = s => { k = 0; return s; };

  window.UNIT_ART = [
    // 1 A three-petal rose and a vector arrow.
    reset(P('M330 90 C 360 40, 400 40, 330 90 C 290 40, 270 70, 330 90 C 330 150, 370 140, 330 90') +
      P('M430 140 L540 60', 'a') + P('M520 62 L540 60 L534 80', 'a') + Tx(470, 160, 'u · v', 26)),
    // 2 A surface's level curves and a gradient arrow.
    reset(C(400, 95, 20, 'a') + C(400, 95, 42, 'a') + C(400, 95, 66, 'a') + P('M420 95 L520 95') + P('M502 85 L520 95 L502 105') + Tx(470, 160, '∇f', 28)),
    // 3 The region between two parabolas, and a double integral.
    reset(P('M340 20 Q 400 220 460 20', 'a') + P('M300 50 Q 400 150 500 50') + Tx(520, 110, '∬ f dA', 28)),
  ];
})();
