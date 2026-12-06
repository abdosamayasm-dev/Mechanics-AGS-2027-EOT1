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
    // 1 Trials until the first success: failure, failure, success.
    reset(C(300, 90, 22, 'a') + C(370, 90, 22, 'a') + C(440, 90, 22) + Tx(292, 98, 'F', 22, 'a') + Tx(362, 98, 'F', 22, 'a') + Tx(432, 98, 'S', 22) +
      Tx(500, 100, 'X = 3', 28)),
    // 2 The bars of P(X = r), each q times the one before.
    reset(P('M300 150H580', 'a') + [60, 42, 29, 20, 14, 10].map((h, i) => P(`M${320 + i * 44} 150V${150 - h * 1.6}`)).join('') + Tx(470, 50, 'qʳ⁻¹p', 28)),
  ];
})();
