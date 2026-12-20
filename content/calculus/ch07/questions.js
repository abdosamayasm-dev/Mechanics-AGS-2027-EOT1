// Q27's picture: a side view (cross-section) of the solid cone z = r under the plane z = 5.
const coneFig = (p, m, box) => {
  const A = cqAxes(p, box, [-6.5, 6.5], [-1, 7], m('s1'), { step: 1, lab: 5, xl: 'r', yl: 'z' });
  ipTxt(p, 'side view (cut through the z-axis)', A.X(0), A.Y(6.7), m('s1'), { size: 19, fill: COL.dim, anchor: 'middle' });
  cqCurve(p, A, t => [t, Math.abs(t)], -5, 5, m('s1', .3), { color: CQ.sky, w: 4, dur: 1 });
  cqCurve(p, A, t => [t, 5], -5, 5, m('s1', .9), { color: CQ.gold, w: 4, dur: .8 });
  cqCurve(p, A, t => t <= 5 ? [t, Math.abs(t)] : [10 - t, 5], -5, 15, m('s1', 1.4), { color: 'none', w: 0, dur: .1, fill: '#3ee089' });
  ipTxt(p, 'z = 5 (top)', A.X(0), A.Y(5.35), m('s1', .9), { size: 21, fill: CQ.gold, anchor: 'middle' });
  ipTxt(p, 'z = r (cone)', A.X(3.4), A.Y(2.2), m('s1', .3), { size: 21, fill: CQ.sky });
  cqPt(p, A, 5, 5, 'r = 5', m('s1', 1.2), { dx: 12, dy: 6 });
};
// Q30's picture: the region between y = 2x² (bottom) and y = 4 + x² (top), −2 ≤ x ≤ 2.
const regionFig = (p, m, box) => {
  const A = cqAxes(p, box, [-3, 3], [-1, 11], m('s1'), { step: 1, lab: 2 });
  cqCurve(p, A, t => [t, 2 * t * t], -2.3, 2.3, m('s1', .3), { color: CQ.sky, w: 4 });
  cqCurve(p, A, t => [t, 4 + t * t], -2.6, 2.6, m('s1', .6), { color: CQ.gold, w: 4 });
  cqCurve(p, A, t => t <= 2 ? [t, 2 * t * t] : [4 - t, 4 + (4 - t) ** 2], -2, 6, m('s1', 1.4), { color: 'none', w: 0, dur: .1, fill: '#3ee089' });
  ipTxt(p, 'y = 4 + x² (top)', A.X(-2.9), A.Y(10.3), m('s1', .6), { size: 20, fill: CQ.gold });
  ipTxt(p, 'y = 2x² (bottom)', A.X(.45), A.Y(1.2), m('s1', .3), { size: 20, fill: CQ.sky });
  cqPt(p, A, -2, 8, '(−2, 8)', m('s1', 1.1), { dx: -12, dy: -12, anchor: 'end' });
  cqPt(p, A, 2, 8, '(2, 8)', m('s1', 1.1), { dx: 12, dy: -12 });
  cqCurve(p, A, t => [0, t], 0, 4, m('s1', 1.8), { color: CQ.red, w: 3, dash: true });
  ipTxt(p, 'test x = 0', A.X(.12), A.Y(2.6), m('s1', 1.8), { size: 19, fill: '#ffb3a1' });
};
// Q31's picture: the circle r = 2 sin θ, i.e. x² + (y − 1)² = 1, with its tangent points.
const circleFig = pts => (p, m, box) => {
  const A = cqAxes(p, box, [-2.2, 2.2], [-.6, 2.6], m('s1'), { step: .5, lab: 1 });
  cqCurve(p, A, t => [2 * Math.sin(t) * Math.cos(t), 2 * Math.sin(t) * Math.sin(t)], 0, Math.PI, m('s1', .3), { color: CQ.ink, w: 4, dur: 1.4 });
  cqPt(p, A, 0, 1, 'centre (0, 1)', m('s1', 1.2), { color: CQ.sky, dx: 0, dy: 32, anchor: 'middle' });
  if (!pts) { ipTxt(p, 'x² + (y − 1)² = 1', A.X(0), A.Y(2.35), m('s1', 1.6), { size: 22, fill: CQ.gold, anchor: 'middle' }); return; }
  cqCurve(p, A, t => [t, 2], -1, 1, m('s1', .8), { color: '#3ee089', w: 3, dash: true });
  cqCurve(p, A, t => [t, 0], -1, 1, m('s1', .8), { color: '#3ee089', w: 3, dash: true });
  cqCurve(p, A, t => [1, t], .3, 1.7, m('s1', 1.2), { color: '#c39bff', w: 3, dash: true });
  cqCurve(p, A, t => [-1, t], .3, 1.7, m('s1', 1.2), { color: '#c39bff', w: 3, dash: true });
  cqPt(p, A, 0, 2, '(0, 2)', m('s1', .8), { color: '#3ee089', dx: 12, dy: -12 });
  cqPt(p, A, 0, 0, '(0, 0)', m('s1', .8), { color: '#3ee089', dx: 12, dy: 28 });
  cqPt(p, A, 1, 1, '(1, 1)', m('s1', 1.2), { color: '#c39bff', dx: 12, dy: -12 });
  cqPt(p, A, -1, 1, '(−1, 1)', m('s1', 1.2), { color: '#c39bff', dx: -12, dy: -12, anchor: 'end' });
  ipTxt(p, 'green: horizontal tangents', A.X(-2.1), A.Y(-.35), m('s1', .8), { size: 19, fill: '#3ee089' });
  ipTxt(p, 'purple: vertical tangents', A.X(-2.1), A.Y(-.52), m('s1', 1.2), { size: 19, fill: '#c39bff' });
};

const QS = [
  { n: 27, tag: 'Chapter 6', title: 'Triple integral in cylindrical coordinates',
    q: TeX`\text{Evaluate }\ \displaystyle\int_{-5}^{5}\int_{-\sqrt{25-x^2}}^{\sqrt{25-x^2}}\int_{\sqrt{x^2+y^2}}^{5}\left(x^2+y^2\right)z\,dz\,dy\,dx.`,
    idea: 'The region is a solid cone: the bottom surface z = √(x² + y²) is a cone with vertex at the origin, the top is the plane z = 5, and the shadow on the xy-plane is the disk x² + y² ≤ 25. Circular symmetry ⇒ cylindrical coordinates.',
    rules: [TeX`x^2+y^2=r^2,\qquad\sqrt{x^2+y^2}=r,\qquad dV=r\,dz\,dr\,d\theta`],
    parts: [
      { fig: coneFig, items: [
        { s: 1, h: TeX`\text{Convert the limits}`, tex: [TeX`-5\le x\le5,\ \ -\sqrt{25-x^2}\le y\le\sqrt{25-x^2}\ \Longrightarrow\ 0\le r\le5,\ \ 0\le\theta\le2\pi`, TeX`\sqrt{x^2+y^2}\le z\le5\ \Longrightarrow\ r\le z\le5`], why: 'The x, y limits describe the full disk of radius 5.' },
        { s: 2, h: TeX`\text{Convert the integrand}`, tex: TeX`\left(x^2+y^2\right)z\,dV=r^2\cdot z\cdot r\,dz\,dr\,d\theta=r^3z\,dz\,dr\,d\theta`, why: 'x² + y² = r², and the Jacobian gives one more r.' },
        { s: 3, h: TeX`\text{Integrate with respect to } z`, tex: TeX`\displaystyle\int_r^5 r^3z\,dz=r^3\left[\frac{z^2}{2}\right]_r^5=r^3\left(\frac{25}{2}-\frac{r^2}{2}\right)=\frac{25}{2}r^3-\frac{r^5}{2}` },
      ] },
      { items: [
        { s: 4, h: TeX`\text{Integrate with respect to } r`, tex: TeX`\displaystyle\int_0^5\left(\frac{25}{2}r^3-\frac{r^5}{2}\right)dr=\left[\frac{25r^4}{8}-\frac{r^6}{12}\right]_0^5=\frac{15625}{8}-\frac{15625}{12}=\frac{15625}{24}`,
          why: '25 · 5⁴ = 5² · 5⁴ = 5⁶ = 15625. Common denominator 24: (3 · 15625 − 2 · 15625) / 24.' },
        { s: 5, h: TeX`\text{Integrate with respect to } \theta`, tex: TeX`\displaystyle\int_0^{2\pi}\frac{15625}{24}\,d\theta=\frac{15625}{24}\cdot2\pi=\frac{15625\pi}{12}`, why: 'Nothing depends on θ, so this step multiplies by the full angle 2π.' },
      ] },
      { sub: 'answer', items: [
        { final: TeX`\dfrac{15625\pi}{12}\approx4090.6` },
        { mistake: 'Writing (x² + y²) = r instead of r²; forgetting the Jacobian r; taking z from 0 instead of from the cone z = r.' },
      ] },
    ] },

  { n: 28, tag: 'Chapter 6', title: 'An iterated integral',
    q: TeX`\text{Evaluate }\ \displaystyle\int_0^2\int_y^{3y}2xy\,dx\,dy.`,
    idea: 'An iterated integral is evaluated from the inside out. The inner limits (y to 3y) depend on y, so the inner integral must be with respect to x, and y is treated as a constant there. After substituting the limits, only y remains.',
    rules: [{ txt: 'Inner integral first; the outer variable is a constant inside.' }, TeX`\displaystyle\int x\,dx=\frac{x^2}{2};\quad\text{substitute: upper limit minus lower limit.}`],
    parts: [
      { items: [
        { s: 1, h: TeX`\text{Inner integral (with respect to } x)`, tex: TeX`\displaystyle\int_y^{3y}2xy\,dx=y\Big[x^2\Big]_y^{3y}=y\left(9y^2-y^2\right)=8y^3`, why: '2y is a constant: ∫2xy dx = 2y · x²/2 = yx². Then (3y)² = 9y².' },
        { s: 2, h: TeX`\text{Outer integral (with respect to } y)`, tex: TeX`\displaystyle\int_0^2 8y^3\,dy=8\left[\frac{y^4}{4}\right]_0^2=2\left(2^4-0\right)=32` },
        { final: TeX`32` },
        { mistake: 'Writing (3y)² = 3y²; integrating in the wrong order (the inner limits contain y, so the inner variable must be x).' },
      ] },
    ] },

  { n: 29, tag: 'Chapter 6', title: 'An iterated integral with two terms',
    q: TeX`\text{Evaluate }\ \displaystyle\int_0^2\int_y^{3y}\left(x^2+3xy\right)dx\,dy.`,
    idea: 'Same structure as Q28: integrate with respect to x first (treating y as a constant), substitute x = 3y and x = y, collect the y³ terms, then integrate in y.',
    rules: [TeX`\displaystyle\int x^2\,dx=\frac{x^3}{3},\qquad\int3xy\,dx=3y\,\frac{x^2}{2}`, { txt: 'Collect like terms using a common denominator.' }],
    parts: [
      { items: [
        { s: 1, h: TeX`\text{Antiderivative with respect to } x`, tex: TeX`\displaystyle\int\left(x^2+3xy\right)dx=\frac{x^3}{3}+\frac{3x^2y}{2}`, why: '3y is a constant multiplier for the second term.' },
        { s: 2, h: TeX`\text{Substitute the limits } x=3y \text{ and } x=y`, tex: TeX`\left(\dfrac{(3y)^3}{3}+\dfrac{3(3y)^2y}{2}\right)-\left(\dfrac{y^3}{3}+\dfrac{3y^2\cdot y}{2}\right)=9y^3+\dfrac{27}{2}y^3-\left(\dfrac13y^3+\dfrac32y^3\right)`,
          why: '(3y)³ = 27y³ and (3y)² = 9y². Every term becomes a multiple of y³.' },
        { s: 3, h: TeX`\text{Collect the coefficients}`, tex: TeX`9+\dfrac{27}{2}-\dfrac13-\dfrac32=\dfrac{54+81-2-9}{6}=\dfrac{124}{6}=\dfrac{62}{3}\ \Longrightarrow\ \dfrac{62}{3}y^3`, why: 'Common denominator 6.' },
      ] },
      { items: [
        { s: 4, h: TeX`\text{Outer integral}`, tex: TeX`\displaystyle\int_0^2\frac{62}{3}y^3\,dy=\frac{62}{3}\left[\frac{y^4}{4}\right]_0^2=\frac{62}{3}\cdot4=\frac{248}{3}` },
        { final: TeX`\dfrac{248}{3}\approx82.67` },
        { mistake: 'Forgetting the brackets around the lower-limit terms, so only the first term gets the minus sign.' },
      ] },
    ] },

  { n: 30, tag: 'Chapter 6', title: 'Double integral over a general region',
    q: [TeX`\text{Evaluate }\ \displaystyle\iint_D(x+2y)\,dA\text{, where } D \text{ is the region bounded by the}`, TeX`\text{parabolas } y=2x^2 \text{ and } y=4+x^2.`],
    idea: 'For a double integral over a general region we first sketch the region to find which curve is on top and where the curves meet. Here, for every x between the intersection points, y runs from the lower parabola to the upper one (a "Type I" region).',
    rules: [TeX`\text{Type I region: }\ \displaystyle\iint_D f\,dA=\int_a^b\int_{g_1(x)}^{g_2(x)}f(x,y)\,dy\,dx,\ \ g_1=\text{lower curve},\ g_2=\text{upper curve}`, TeX`(a+b)^2=a^2+2ab+b^2.\qquad\text{Odd functions on }[-a,a]\text{ integrate to }0.`],
    parts: [
      { fig: regionFig, items: [
        { s: 1, h: TeX`\text{Intersection points and the order of the curves}`, tex: [TeX`2x^2=4+x^2\ \Rightarrow\ x^2=4\ \Rightarrow\ x=\pm2\quad\text{(points }(\pm2,8))`, TeX`x=0:\ \ 2x^2=0,\ \ 4+x^2=4\ \Rightarrow\ y=4+x^2\ \text{is on top}`, TeX`-2\le x\le2,\qquad 2x^2\le y\le4+x^2`],
          why: 'Setting the curves equal gives where they meet. Testing one x-value between them shows which curve is on top.' },
      ] },
      { items: [
        { s: 2, h: TeX`\text{Inner integral (with respect to } y)`, tex: TeX`\displaystyle\int_{2x^2}^{4+x^2}(x+2y)\,dy=\Big[xy+y^2\Big]_{2x^2}^{4+x^2}=\left[x(4+x^2)+(4+x^2)^2\right]-\left[2x^3+4x^4\right]`,
          why: 'x is a constant: ∫x dy = xy and ∫2y dy = y². At the lower limit: x(2x²) = 2x³ and (2x²)² = 4x⁴.' },
        { s: 3, h: TeX`\text{Expand and simplify}`, tex: TeX`4x+x^3+16+8x^2+x^4-2x^3-4x^4=4x-x^3+16+8x^2-3x^4`, why: '(4 + x²)² = 16 + 8x² + x⁴. Combine x³ − 2x³ = −x³ and x⁴ − 4x⁴ = −3x⁴.' },
      ] },
      { items: [
        { s: 4, h: TeX`\text{Use symmetry, then integrate}`, tex: TeX`\displaystyle\int_{-2}^{2}\left(4x-x^3\right)dx=0,\qquad\int_{-2}^{2}\left(16+8x^2-3x^4\right)dx=2\int_0^2\left(16+8x^2-3x^4\right)dx`,
          why: '4x − x³ is odd, so it cancels over [−2, 2]; the remaining even part is twice its integral over [0, 2]. (The doctor’s direct substitution of ±2 gives the same result.)' },
        { s: 5, h: TeX`\text{Evaluate}`, tex: TeX`2\left[16x+\dfrac{8x^3}{3}-\dfrac{3x^5}{5}\right]_0^2=2\left(32+\dfrac{64}{3}-\dfrac{96}{5}\right)=2\cdot\dfrac{480+320-288}{15}=2\cdot\dfrac{512}{15}=\dfrac{1024}{15}` },
      ] },
      { sub: 'answer', items: [
        { final: TeX`\dfrac{1024}{15}\approx68.27` },
        { mistake: 'Putting the lower curve on top (gives a negative answer); expanding (4 + x²)² as 16 + x⁴.' },
      ] },
    ] },

  { n: 31, tag: 'Chapter 1 · Part 3', title: 'Tangents to a polar curve',
    q: TeX`\text{If } r=2\sin\theta\text{, find: a) the slope at }\theta=\tfrac{\pi}{6}\text{; b) the horizontal tangents; c) the vertical tangents.}`,
    fix: 'r = 2 sin θ is a circle (x² + (y − 1)² = 1), not a cardioid; the wording of parts b) and c) is corrected.',
    idea: 'A polar curve r = f(θ) can be seen as a parametric curve with parameter θ: x = r cos θ, y = r sin θ. The slope is dy/dx = (dy/dθ) ÷ (dx/dθ). A tangent is horizontal when dy/dθ = 0 (and dx/dθ ≠ 0), and vertical when dx/dθ = 0 (and dy/dθ ≠ 0).',
    rules: [TeX`\dfrac{dy}{d\theta}=\dfrac{dr}{d\theta}\sin\theta+r\cos\theta\ \ (\text{product rule on } r\sin\theta),\qquad\dfrac{dx}{d\theta}=\dfrac{dr}{d\theta}\cos\theta-r\sin\theta`,
      TeX`\text{Double angle: }\ 2\sin\theta\cos\theta=\sin2\theta,\qquad\cos^2\theta-\sin^2\theta=\cos2\theta`, TeX`\text{Polar to Cartesian: }\ x=r\cos\theta,\quad y=r\sin\theta`],
    parts: [
      { fig: circleFig(false), sub: 'what is the curve?', items: [
        { s: 'The curve', h: TeX`\text{Change to Cartesian form}`, tex: [TeX`r=2\sin\theta\ \xrightarrow{\ \times r\ }\ r^2=2r\sin\theta`, TeX`x^2+y^2=2y\ \Longrightarrow\ x^2+(y-1)^2=1`],
          why: 'It is a circle with centre (0, 1) and radius 1. A circle has horizontal tangents at its top and bottom and vertical tangents at its left and right ends; the answers below match this picture.' },
      ] },
      { items: [
        { part: TeX`\text{a) Slope at }\ \theta=\tfrac{\pi}{6}` },
        { s: 1, h: TeX`\text{Find }\ \tfrac{dr}{d\theta}`, tex: TeX`r=2\sin\theta\ \Longrightarrow\ \dfrac{dr}{d\theta}=2\cos\theta` },
        { s: 2, h: TeX`\text{Substitute into the slope formula}`, tex: TeX`\dfrac{dy}{dx}=\dfrac{2\cos\theta\sin\theta+2\sin\theta\cos\theta}{2\cos\theta\cos\theta-2\sin\theta\sin\theta}=\dfrac{2\sin2\theta}{2\cos2\theta}=\tan2\theta`,
          why: 'Numerator = 4 sin θ cos θ = 2 sin 2θ; denominator = 2(cos² θ − sin² θ) = 2 cos 2θ. The double-angle identities make the expression very short.' },
        { s: 3, h: TeX`\text{Evaluate at }\ \theta=\tfrac{\pi}{6}`, tex: TeX`\dfrac{dy}{dx}=\tan\dfrac{\pi}{3}=\sqrt3`, why: 'Directly: numerator = 4 · (√3/2) · (1/2) = √3, denominator = 2(3/4 − 1/4) = 1, so the slope = √3.' },
      ] },
      { items: [
        { part: TeX`\text{b) Horizontal tangents: numerator }=0` },
        { s: 4, h: TeX`\text{Solve }\ \tfrac{dy}{d\theta}=0`, tex: TeX`4\sin\theta\cos\theta=0\ \Longrightarrow\ \sin\theta=0\ \text{ or }\ \cos\theta=0\ \Longrightarrow\ \theta=0\ \text{ or }\ \theta=\dfrac{\pi}{2}`,
          why: 'A product is zero when one factor is zero. The circle is traced once for 0 ≤ θ < π, so these two angles are enough. At both, the denominator 2 cos 2θ = ±2 ≠ 0, so the tangent really is horizontal.' },
        { s: 5, h: TeX`\text{Convert to points}`, tex: TeX`\theta=\tfrac{\pi}{2}:\ r=2,\ (x,y)=\left(2\cos\tfrac{\pi}{2},\,2\sin\tfrac{\pi}{2}\right)=(0,2);\qquad\theta=0:\ r=0,\ (x,y)=(0,0)`, why: 'The question asks for points, so we change (r, θ) into (x, y).' },
      ] },
      { items: [
        { part: TeX`\text{c) Vertical tangents: denominator }=0` },
        { s: 6, h: TeX`\text{Solve }\ \tfrac{dx}{d\theta}=0`, tex: TeX`2\cos^2\theta-2\sin^2\theta=0\ \Longrightarrow\ \tan^2\theta=1\ \Longrightarrow\ \tan\theta=\pm1\ \Longrightarrow\ \theta=\dfrac{\pi}{4},\ \dfrac{3\pi}{4}\ \left(\text{or }-\dfrac{\pi}{4}\right)`,
          why: 'Dividing by cos² θ (not zero here) changes the equation into tan² θ = 1. The numerator 2 sin 2θ = ±2 ≠ 0 at these angles.' },
        { s: 7, h: TeX`\text{Convert to points}`, tex: TeX`\theta=\tfrac{\pi}{4}:\ r=\sqrt2,\ (x,y)=(1,1);\qquad\theta=\tfrac{3\pi}{4}:\ r=\sqrt2,\ (x,y)=\left(\sqrt2\cos\tfrac{3\pi}{4},\,\sqrt2\sin\tfrac{3\pi}{4}\right)=(-1,1)`,
          why: 'The doctor used θ = −π/4, which gives r = −√2 and the same point (−1, 1). Using 3π/4 avoids a negative r.' },
      ] },
      { fig: circleFig(true), sub: 'answers and picture', items: [
        { final: [TeX`\text{a) slope}=\sqrt3`, TeX`\text{b) }(0,0)\text{ and }(0,2)`, TeX`\text{c) }(1,1)\text{ and }(-1,1)`] },
        { mistake: 'Using dr/dθ alone as the slope; giving the answer as angles instead of points; forgetting to check that the other derivative is not zero.' },
      ] },
    ] },
];

const BEATS = cqBeats({ title: 'Questions 27 – 31', sub: 'Triple integral in cylindrical coordinates · Iterated integrals · A double integral over a region · Tangents to a polar curve' }, QS);
