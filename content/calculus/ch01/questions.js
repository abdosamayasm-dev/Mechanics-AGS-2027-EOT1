// Q1's picture: the rose r = cos 3θ, with the part swept for π/4 ≤ θ ≤ π/2 shaded (r < 0 there).
const roseFig = (p, m, box) => {
  const A = cqAxes(p, box, [-1.15, 1.15], [-1.15, 1.15], m('s1'), { step: .5, lab: 1 });
  const rose = th => [Math.cos(3 * th) * Math.cos(th), Math.cos(3 * th) * Math.sin(th)];
  cqCurve(p, A, rose, 0, Math.PI, m('s1', .3), { color: COL.dim, w: 3, dur: 1.6 });
  cqCurve(p, A, t => [t * Math.cos(Math.PI / 4), t * Math.sin(Math.PI / 4)], 0, 1.1, m('s2'), { color: CQ.gold, w: 2.5, dash: true });
  ipTxt(p, 'θ = π/4', A.X(.8), A.Y(.95), m('s2'), { size: 20, fill: CQ.gold });
  ipTxt(p, 'θ = π/2', A.X(.06), A.Y(1.08), m('s2'), { size: 20, fill: CQ.gold });
  cqCurve(p, A, rose, Math.PI / 4, Math.PI / 2, m('s2', .6), { color: CQ.red, w: 5, fill: '#3ee089' });
  ipTxt(p, 'r < 0: the points appear', A.X(.55), A.Y(-.75), m('s2', 1.2), { size: 19, fill: '#ffb3a1', anchor: 'middle' });
  ipTxt(p, 'opposite the ray θ', A.X(.55), A.Y(-.86), m('s2', 1.2), { size: 19, fill: '#ffb3a1', anchor: 'middle' });
};
// Q3's sketch: the ellipse with centre (3, −2), a = 5 (vertical), b = 2.
const ellipseFig = (p, m, box) => {
  const A = cqAxes(p, box, [-2, 8], [-8, 4], m('s1'), { step: 1, lab: 2 });
  cqPt(p, A, 3, -2, 'C(3, −2)', m('s1', .3), { color: CQ.sky, dx: 12, dy: 28 });
  cqPt(p, A, 3, 3, 'V(3, 3)', m('s1', .7), { dx: 14, dy: 6 }); cqPt(p, A, 3, -7, 'V(3, −7)', m('s1', .7), { dx: 14, dy: 10 });
  cqPt(p, A, 5, -2, '(5, −2)', m('s1', 1), { color: '#c39bff', dx: 10, dy: -14 }); cqPt(p, A, 1, -2, '(1, −2)', m('s1', 1), { color: '#c39bff', dx: -10, dy: -14, anchor: 'end' });
  cqCurve(p, A, t => [3 + 2 * Math.cos(t), -2 + 5 * Math.sin(t)], 0, 2 * Math.PI, m('s1', 1.4), { color: CQ.ink, w: 4, dur: 1.4 });
  const c = Math.sqrt(21);
  cqPt(p, A, 3, -2 + c, 'F', m('s1', 2.6), { color: '#3ee089', dx: -14, dy: 8, anchor: 'end' }); cqPt(p, A, 3, -2 - c, 'F', m('s1', 2.6), { color: '#3ee089', dx: -14, dy: 8, anchor: 'end' });
};
// Q4's sketch: the hyperbola with centre (−3, 2), a = 6, b = √20, and its asymptotes.
const hyperFig = (p, m, box) => {
  const A = cqAxes(p, box, [-15, 9], [-7, 11], m('s1'), { step: 1, lab: 4 });
  const a = 6, b = Math.sqrt(20), x1 = -3 + 8 / (b / a), x2 = -3 - 8 / (b / a);
  cqCurve(p, A, t => [t, 2 + (b / a) * (t + 3)], x2, x1, m('s1', .2), { color: COL.dim, w: 2.5, dash: true });
  cqCurve(p, A, t => [t, 2 - (b / a) * (t + 3)], x2, x1, m('s1', .2), { color: COL.dim, w: 2.5, dash: true });
  cqPt(p, A, -3, 2, 'C(−3, 2)', m('s1', .5), { color: CQ.sky, dx: 0, dy: 30, anchor: 'middle' });
  cqPt(p, A, 3, 2, 'V(3, 2)', m('s1', .8), { dx: -6, dy: -14, anchor: 'end' }); cqPt(p, A, -9, 2, 'V(−9, 2)', m('s1', .8), { dx: 6, dy: -14 });
  cqCurve(p, A, u => [-3 + a * Math.cosh(u), 2 + b * Math.sinh(u)], -1.27, 1.27, m('s1', 1.2), { color: CQ.ink, w: 4 });
  cqCurve(p, A, u => [-3 - a * Math.cosh(u), 2 + b * Math.sinh(u)], -1.27, 1.27, m('s1', 1.2), { color: CQ.ink, w: 4 });
  const c = Math.sqrt(56);
  cqPt(p, A, -3 + c, 2, 'F', m('s1', 2.4), { color: '#3ee089', dx: 0, dy: 30, anchor: 'middle' }); cqPt(p, A, -3 - c, 2, 'F', m('s1', 2.4), { color: '#3ee089', dx: 0, dy: 30, anchor: 'middle' });
};

const QS = [
  { n: 1, tag: 'Chapter 1 · Part 3', title: 'Area in polar coordinates',
    q: TeX`\text{If } r=\cos 3\theta\text{, find the }\textbf{area}\text{ enclosed by the curve, where }\theta\in\left[\tfrac{\pi}{4},\tfrac{\pi}{2}\right].`,
    idea: 'In polar coordinates a region is built from thin "pizza slices" (sectors) that start at the origin. A sector of radius r and tiny angle dθ has area ½r² dθ. Adding (integrating) all the slices from θ = a to θ = b gives the area swept by the curve.',
    rules: [TeX`\text{Polar area: }\ A=\dfrac12\displaystyle\int_a^b r^2\,d\theta`, TeX`\text{Power-reducing identity: }\ \cos^2 a\theta=\tfrac12\left(1+\cos 2a\theta\right)`,
      TeX`\displaystyle\int\cos k\theta\,d\theta=\frac{\sin k\theta}{k}+C`, TeX`\text{Values: }\ \sin 3\pi=0,\quad \sin\tfrac{3\pi}{2}=-1`],
    parts: [
      { items: [
        { s: 1, h: TeX`\text{Write the area formula and the limits}`, tex: TeX`A=\dfrac12\displaystyle\int_{\pi/4}^{\pi/2} r^2\,d\theta`, why: 'The question gives the interval θ ∈ [π/4, π/2], so a = π/4 (lower limit) and b = π/2 (upper limit).' },
        { s: 2, h: TeX`\text{Substitute } r=\cos3\theta`, tex: TeX`A=\dfrac12\displaystyle\int_{\pi/4}^{\pi/2}\cos^2 3\theta\,d\theta`, why: 'The formula needs r², so we square the given r: r² = cos² 3θ.' },
        { s: 3, h: TeX`\text{Use the power-reducing identity}`, tex: TeX`\cos^2 3\theta=\tfrac12\left(1+\cos6\theta\right)\ \Longrightarrow\ A=\dfrac12\cdot\dfrac12\displaystyle\int_{\pi/4}^{\pi/2}\left(1+\cos6\theta\right)d\theta=\dfrac14\displaystyle\int_{\pi/4}^{\pi/2}\left(1+\cos6\theta\right)d\theta`, size: 32,
          why: 'There is no direct rule to integrate cos². The identity changes the square into a first power of cosine, which we can integrate. Here a = 3, so 2aθ = 6θ.' },
      ] },
      { items: [
        { s: 4, h: TeX`\text{Integrate term by term}`, tex: TeX`A=\dfrac14\left[\theta+\dfrac{\sin6\theta}{6}\right]_{\pi/4}^{\pi/2}`, why: '∫1 dθ = θ. For ∫cos 6θ dθ we divide by the inner coefficient 6 (reverse of the chain rule): if we differentiate sin 6θ / 6 we get back cos 6θ.' },
        { s: 5, h: TeX`\text{Substitute the limits (upper minus lower)}`, tex: [TeX`A=\dfrac14\left[\left(\dfrac{\pi}{2}+\dfrac{\sin3\pi}{6}\right)-\left(\dfrac{\pi}{4}+\dfrac{\sin\frac{3\pi}{2}}{6}\right)\right]=\dfrac14\left[\left(\dfrac{\pi}{2}+0\right)-\left(\dfrac{\pi}{4}-\dfrac16\right)\right]`], size: 32,
          why: '6 · π/2 = 3π and sin 3π = 0;  6 · π/4 = 3π/2 and sin(3π/2) = −1, so the second bracket becomes π/4 − 1/6.' },
        { s: 6, h: TeX`\text{Simplify}`, tex: TeX`A=\dfrac14\left(\dfrac{\pi}{4}+\dfrac16\right)=\dfrac{\pi}{16}+\dfrac{1}{24}\approx0.196+0.042=0.238`, why: 'Distribute the ¼. Keep the exact form first, then use the calculator (in radians).' },
      ] },
      { fig: roseFig, sub: 'answer and picture', items: [
        { final: TeX`A=\dfrac{\pi}{16}+\dfrac{1}{24}\approx0.238\ \text{square units}` },
        { note: 'Interesting point: for π/4 ≤ θ ≤ π/2 we have 3θ between 3π/4 and 3π/2, so r = cos 3θ is negative. The points are drawn in the opposite direction (the shaded part of the lower-left petal). The formula still works because it uses r², which is always positive.' },
        { mistake: 'Forgetting the ½ in front of the integral; forgetting to divide by 6 when integrating cos 6θ; using the calculator in degrees instead of radians.' },
      ] },
    ] },

  { n: 2, tag: 'Chapter 1 · Part 2', title: 'Arc length of a parametric curve',
    q: TeX`\text{Find the exact }\textbf{arc length}\text{ of the curve } x=\cos3t\text{ and } y=\sin3t\text{, where } 0\le t\le\pi.`,
    idea: 'Arc length is the total distance travelled along the curve. A very small piece of the curve is almost a straight segment with horizontal change dx and vertical change dy, so by Pythagoras its length is √(dx² + dy²). Dividing and multiplying by dt gives the parametric formula. We add all the small pieces with an integral.',
    rules: [TeX`\text{Arc length (parametric): }\ L=\displaystyle\int_a^b\sqrt{\left(\frac{dx}{dt}\right)^2+\left(\frac{dy}{dt}\right)^2}\,dt`,
      TeX`\text{Chain rule: }\ \dfrac{d}{dt}\cos3t=-3\sin3t,\quad \dfrac{d}{dt}\sin3t=3\cos3t`, TeX`\text{Pythagorean identity: }\ \sin^2A+\cos^2A=1`],
    parts: [
      { items: [
        { s: 1, h: TeX`\text{Differentiate } x \text{ and } y \text{ with respect to } t`, tex: TeX`\dfrac{dx}{dt}=-3\sin3t,\qquad \dfrac{dy}{dt}=3\cos3t`, why: 'The formula needs the rates of change of x and y. The inner function is 3t, so the chain rule multiplies by 3.' },
        { s: 2, h: TeX`\text{Square and add}`, tex: TeX`\left(-3\sin3t\right)^2+\left(3\cos3t\right)^2=9\sin^2 3t+9\cos^2 3t=9\left(\sin^2 3t+\cos^2 3t\right)=9`, size: 34, why: 'Squaring removes the negative sign. Taking out the common factor 9 shows the identity sin² + cos² = 1.' },
        { s: 3, h: TeX`\text{Take the square root and integrate}`, tex: TeX`L=\displaystyle\int_0^{\pi}\sqrt9\,dt=\int_0^{\pi}3\,dt=\Big[3t\Big]_0^{\pi}=3\pi-0=3\pi`, why: '√9 = 3 is a constant, so the integral is just 3 × (length of the interval) = 3 × π.' },
      ] },
      { sub: 'answer', items: [
        { final: TeX`L=3\pi\approx9.42\ \text{units}` },
        { note: 'Check: x² + y² = cos² 3t + sin² 3t = 1, so the point moves on the unit circle (circumference 2π). As t goes from 0 to π, the angle 3t goes from 0 to 3π, i.e. one and a half turns, so the distance is 1.5 × 2π = 3π. ✓' },
        { mistake: 'Forgetting the factor 3 from the chain rule (this gives π instead of 3π); forgetting to square the derivatives.' },
      ] },
    ] },

  { n: 3, tag: 'Chapter 2 · Part 2', title: 'Ellipse: center, foci, vertices',
    q: TeX`\text{Find the }\textbf{center}\text{, }\textbf{foci}\text{ and }\textbf{vertices}\text{ of the ellipse }\ 4(y+2)^2+25(x-3)^2=100\text{, then sketch it.}`,
    idea: 'An ellipse is the set of points whose distances to two fixed points (the foci) add up to a constant. To read its center, vertices and foci we must first write the equation in standard form (right-hand side equal to 1). The larger denominator is a² and tells us the direction of the major (long) axis.',
    rules: [TeX`\text{Case 1 (horizontal): }\dfrac{(x-h)^2}{a^2}+\dfrac{(y-k)^2}{b^2}=1;\qquad \text{Case 2 (vertical): }\dfrac{(y-k)^2}{a^2}+\dfrac{(x-h)^2}{b^2}=1,\ \text{with } a>b`,
      TeX`\text{Ellipse: }\ c^2=a^2-b^2\quad(c=\text{distance from the center to each focus})`,
      TeX`\text{Vertical case: vertices }(h,\,k\pm a),\ \text{ foci }(h,\,k\pm c),\ \text{ co-vertices }(h\pm b,\,k)`],
    parts: [
      { items: [
        { s: 1, h: TeX`\text{Divide both sides by 100}`, tex: TeX`\dfrac{4(y+2)^2}{100}+\dfrac{25(x-3)^2}{100}=1\ \Longrightarrow\ \dfrac{(y+2)^2}{25}+\dfrac{(x-3)^2}{4}=1`, why: 'Standard form needs 1 on the right. Then 4/100 = 1/25 and 25/100 = 1/4.' },
        { s: 2, h: TeX`\text{Decide the direction and find } a,\ b`, tex: TeX`a^2=25\Rightarrow a=5,\qquad b^2=4\Rightarrow b=2`, why: 'The larger denominator (25) is under the y-term, so the major axis is vertical (Case 2). a is always the larger one.' },
        { s: 3, h: TeX`\text{Find } c`, tex: TeX`c^2=a^2-b^2=25-4=21\ \Longrightarrow\ c=\sqrt{21}\approx4.58`, why: 'For an ellipse the foci are inside the curve, so c < a; that is why we subtract.' },
      ] },
      { items: [
        { s: 4, h: TeX`\text{Read the center}`, tex: TeX`(y+2)=\big(y-(-2)\big),\quad (x-3)\ \Longrightarrow\ (h,k)=(3,-2)`, why: 'The center is the point that makes each bracket zero. Watch the signs: y + 2 means k = −2.' },
        { s: 5, h: TeX`\text{Vertices, foci and co-vertices}`, tex: [TeX`\text{Vertices: }(h,\,k\pm a)=(3,\,-2\pm5)=(3,3)\text{ and }(3,-7)`, TeX`\text{Foci: }(h,\,k\pm c)=(3,\,-2\pm\sqrt{21})\approx(3,\,2.58)\text{ and }(3,\,-6.58)`, TeX`\text{Co-vertices: }(h\pm b,\,k)=(5,-2)\text{ and }(1,-2)`], size: 34,
          why: 'The major axis is vertical, so we move up and down from the center by a (vertices) and by c (foci); we move left and right by b (co-vertices).' },
      ] },
      { fig: ellipseFig, sub: 'the sketch', items: [
        { s: 6, h: TeX`\text{Sketch}`, why: 'Plot the center, go 5 units up and down, 2 units left and right, and join the four points with a smooth oval. The foci lie on the long axis, inside the ellipse.' },
        { final: [TeX`\text{Center }(3,-2)`, TeX`\text{Vertices }(3,3),\ (3,-7)`, TeX`\text{Foci }(3,\,-2\pm\sqrt{21})`] },
        { mistake: 'Not dividing by 100 first; choosing a from the x-term just because it comes first; using c² = a² + b² (that is the hyperbola rule).' },
      ] },
    ] },

  { n: 4, tag: 'Chapter 2 · Part 3', title: 'Hyperbola: asymptotes, foci, vertices',
    q: [TeX`\text{If the given curve }\ \dfrac{(x+3)^2}{36}-\dfrac{(y-2)^2}{20}=1\ \text{ represents a }\textbf{hyperbola}\text{, then find the}`, TeX`\text{asymptotes, center, foci and vertices, and sketch it.}`],
    idea: 'A hyperbola is the set of points whose distances to two foci have a constant difference. It has two branches that open away from the center and approach two straight lines called asymptotes. The variable with the positive sign tells us the direction the branches open.',
    rules: [TeX`\text{Case 1 (opens left/right): }\ \dfrac{(x-h)^2}{a^2}-\dfrac{(y-k)^2}{b^2}=1`, TeX`\text{Hyperbola: }\ c^2=a^2+b^2`,
      TeX`\text{Case 1: vertices }(h\pm a,\,k),\ \text{ foci }(h\pm c,\,k),\ \text{ asymptotes }\ y-k=\pm\dfrac{b}{a}(x-h)`],
    parts: [
      { items: [
        { s: 1, h: TeX`\text{Identify the case}`, why: 'The equation is already in standard form (right side = 1). The positive term contains x, so the hyperbola opens left and right (Case 1). For a hyperbola, a² is under the positive term even if it is smaller.' },
        { s: 2, h: TeX`\text{Find } a,\ b \text{ and } c`, tex: TeX`a^2=36\Rightarrow a=6,\qquad b^2=20\Rightarrow b=\sqrt{20}=2\sqrt5,\qquad c^2=a^2+b^2=56\Rightarrow c=\sqrt{56}\approx7.48`, size: 33, why: 'For a hyperbola the foci are outside the vertices, so c > a; that is why we add.' },
        { s: 3, h: TeX`\text{Center}`, tex: TeX`(x+3)=\big(x-(-3)\big),\quad (y-2)\ \Longrightarrow\ (h,k)=(-3,\,2)`, why: 'Each bracket is zero at the center; note the sign change for x + 3.' },
      ] },
      { items: [
        { s: 4, h: TeX`\text{Asymptotes}`, tex: TeX`y-2=\pm\dfrac{\sqrt{20}}{6}(x+3),\qquad \dfrac{b}{a}=\dfrac{\sqrt{20}}{6}=\dfrac{2\sqrt5}{6}=\dfrac{\sqrt5}{3}`, why: 'The asymptotes pass through the center with slopes ±b/a (rise b, run a in the "central box"). We simplify √20 = 2√5.' },
        { s: 5, h: TeX`\text{Vertices and foci}`, tex: [TeX`\text{Vertices: }(h\pm a,\,k)=(-3\pm6,\,2)=(3,\,2)\text{ and }(-9,\,2)`, TeX`\text{Foci: }(h\pm c,\,k)=(-3\pm\sqrt{56},\,2)\approx(4.48,\,2)\text{ and }(-10.48,\,2)`], size: 34,
          why: 'The branches open horizontally, so we move left and right from the center: a units for the vertices and c units for the foci.' },
      ] },
      { fig: hyperFig, sub: 'the sketch', items: [
        { s: 6, h: TeX`\text{Sketch}`, why: 'Draw the two dashed asymptotes through C(−3, 2), mark the vertices, and draw each branch starting at a vertex and bending towards the asymptotes. The foci are just outside the vertices.' },
        { final: [TeX`\text{Center }(-3,\,2);\ \text{ vertices }(3,\,2),\ (-9,\,2)`, TeX`\text{Foci }(-3\pm\sqrt{56},\,2)`, TeX`\text{Asymptotes }\ y-2=\pm\tfrac{\sqrt5}{3}(x+3)`] },
        { mistake: 'Using c² = a² − b² (ellipse rule); writing the slope as a/b; forgetting the ± (there are two asymptotes).' },
      ] },
    ] },
];

const BEATS = cqBeats({ title: 'Questions 1 – 4', sub: 'Area in polar coordinates · Arc length of a parametric curve · The ellipse · The hyperbola' }, QS);
