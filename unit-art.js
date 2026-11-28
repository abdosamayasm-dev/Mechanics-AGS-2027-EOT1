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
    // 4 Forces in equilibrium: three forces on a particle, and the same forces closing into a triangle.
    reset(C(330, 100, 7) + P('M330 100H420M410 92L420 100L410 108') + P('M330 100V40M322 50L330 40L338 50') + P('M330 100L270 150', 'a') +
      P('M470 140H560L560 60Z', 'a') + Tx(520, 40, 'ΣF = 0', 26)),
    // 5 Newton's laws: two blocks over a pulley.
    reset(P('M470 20H560', 'a') + P('M515 20V40', 'a') + C(515, 52, 14) + P('M501 52V110M529 52V80') + P('M486 110h30v34h-30Z') + P('M514 80h30v28h-30Z') +
      Tx(260, 90, 'F = ma', 30)),
    // 6 Friction: a block on a rough slope, friction up the plane, weight straight down.
    reset(P('M228 150H580', 'a') + P('M260 150L560 40L560 150', 'a') +
      Array.from({ length: 11 }, (_, i) => P(`M${280 + i * 25} ${143 - i * 9.17}l6 9`, 'faint')).join('') +
      P('M395 95L445 77L458 113L408 131Z') + P('M452 110L512 88M500 85L512 88L504 98') +
      P('M426 104V160M420 150L426 160L432 150', 'a') + Tx(500, 70, 'F', 26) + Tx(305, 140, 'θ', 22, 'a')),
  ];
})();
