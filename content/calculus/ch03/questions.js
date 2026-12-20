const QS = [
  { n: 9, tag: 'Chapter 4', title: 'Limits: the two-path test',
    q: TeX`\text{Does }\ \displaystyle\lim_{(x,y)\to(0,0)}\frac{2xy^4}{x^2+xy^4+y^8}\ \text{ exist or not?}`,
    fix: 'The original summary printed the numerator as 2x⁴y. With 2x⁴y the limit actually exists and equals 0 (the denominator is at least x²/2, so |f| ≤ 4x²|y| → 0). The doctor’s working (the value 2/3 along x = y⁴) matches the numerator 2xy⁴, used here.',
    idea: 'For a limit of a function of two variables to exist, f(x, y) must approach the same value along every path to (0, 0). So, to prove that a limit does not exist, it is enough to find two paths with different limits (the two-path test).',
    rules: [TeX`\text{Two-path test: if } f\to L_1 \text{ along path 1 and } f\to L_2 \text{ along path 2 with } L_1\ne L_2,\ \text{the limit D.N.E.}`,
      TeX`\text{Useful paths: }\ y=0,\ \ x=0,\ \ y=mx,\ \text{ and curves like }\ x=y^2,\ x=y^4\ \text{ chosen to balance the powers}`],
    parts: [
      { items: [
        { s: 1, h: TeX`\text{Try direct substitution}`, tex: TeX`\dfrac{2(0)(0)}{0+0+0}=\dfrac{0}{0}`, why: 'The result is indeterminate, so we must investigate paths.' },
        { s: 2, h: TeX`\text{Path 1: the } x\text{-axis }(y=0)`, tex: TeX`f(x,0)=\dfrac{0}{x^2}=0\ \longrightarrow\ 0`, why: 'On the x-axis y = 0, so the numerator is zero while the denominator x² ≠ 0.' },
        { s: 3, h: TeX`\text{Path 2: the } y\text{-axis }(x=0)`, tex: TeX`f(0,y)=\dfrac{0}{y^8}=0\ \longrightarrow\ 0`, why: 'Same value. Two equal values do not prove the limit exists; we need a cleverer path.' },
      ] },
      { items: [
        { s: 4, h: TeX`\text{Choose a path that balances the powers: }\ x=y^4`, tex: TeX`f(y^4,y)=\dfrac{2y^4\cdot y^4}{y^8+y^4\cdot y^4+y^8}=\dfrac{2y^8}{3y^8}=\dfrac{2}{3}`, why: 'In the denominator x² and y⁸ have the same size when x ≈ y⁴. Substituting x = y⁴ makes every term a multiple of y⁸, so y⁸ cancels and we get a non-zero constant.' },
        { s: 5, h: TeX`\text{Conclusion}`, why: 'Along the axes the function approaches 0, but along x = y⁴ it approaches 2/3. Different paths give different values, so the limit does not exist.' },
        { final: TeX`\text{The limit }\textbf{does not exist}\ \ \text{(paths give }0\text{ and }\tfrac23\text{)}` },
        { mistake: 'Concluding that the limit exists because two straight paths give the same value; after substituting a path, the remaining variable must still go to 0 (we cannot keep a y in the answer).' },
      ] },
    ] },

  { n: 10, tag: 'Chapter 5 · Part 2', title: 'Tangent plane',
    q: TeX`\text{Find the }\textbf{tangent plane}\text{ to the elliptic paraboloid }\ z=5x^2+2y^2\ \text{ at the point }\ (1,-1,7).`,
    idea: 'Near a point, a smooth surface looks almost flat. The tangent plane is that flat plane. Its tilt in the x-direction is the slope fₓ and its tilt in the y-direction is the slope f_y at the point.',
    rules: [TeX`\text{Tangent plane to } z=f(x,y) \text{ at } (x_0,y_0,z_0):\quad z-z_0=f_x(x_0,y_0)(x-x_0)+f_y(x_0,y_0)(y-y_0)`,
      { txt: 'Partial derivative: differentiate with respect to one variable, treating the other as a constant.' }],
    parts: [
      { items: [
        { s: 1, h: TeX`\text{Check that the point is on the surface}`, tex: TeX`f(1,-1)=5(1)^2+2(-1)^2=5+2=7=z_0\ \ \checkmark`, why: 'The tangent plane must touch the surface at the given point.' },
        { s: 2, h: TeX`\text{Partial derivatives}`, tex: TeX`f_x=10x,\qquad f_y=4y`, why: '∂/∂x (5x²) = 10x, and 2y² is a constant with respect to x; similarly ∂/∂y (2y²) = 4y.' },
        { s: 3, h: TeX`\text{Evaluate at }(1,-1)`, tex: TeX`f_x(1,-1)=10,\qquad f_y(1,-1)=-4`, why: 'These numbers are the slopes of the surface at the point in the x- and y-directions.' },
      ] },
      { items: [
        { s: 4, h: TeX`\text{Substitute into the formula and simplify}`, tex: TeX`z-7=10(x-1)-4\big(y-(-1)\big)=10x-10-4y-4\ \Longrightarrow\ z=10x-4y-7`, why: 'y − y₀ = y − (−1) = y + 1. Expanding and adding 7 gives the plane in the form z = …' },
        { final: TeX`z=10x-4y-7\qquad(\text{or }\ 10x-4y-z=7)` },
        { mistake: 'Writing y − 1 instead of y + 1; using f_y = 4y without substituting y = −1.' },
      ] },
    ] },

  { n: 11, tag: 'Chapter 5 · Part 2', title: 'Chain rule',
    q: TeX`\text{If }\ w=x^3+2y^3+3xz^2,\ \text{ where }\ x=4st,\ \ y=3st^2\ \text{ and }\ z=st,\ \text{ then find }\ \dfrac{\partial w}{\partial t}\ \text{ when }\ t=1.`,
    idea: 'w depends on x, y, z, and each of them depends on s and t. When t changes, w changes through x, y and z. The chain rule adds the three "routes": (effect of x on w) × (effect of t on x) + the same for y and z.',
    rules: [TeX`\text{Chain rule: }\ \dfrac{\partial w}{\partial t}=\dfrac{\partial w}{\partial x}\dfrac{\partial x}{\partial t}+\dfrac{\partial w}{\partial y}\dfrac{\partial y}{\partial t}+\dfrac{\partial w}{\partial z}\dfrac{\partial z}{\partial t}`,
      { txt: 'We use ∂ because w depends on two variables (s and t); s is treated as a constant.' }],
    parts: [
      { items: [
        { s: 1, h: TeX`\text{Partial derivatives of } w`, tex: TeX`\dfrac{\partial w}{\partial x}=3x^2+3z^2,\qquad\dfrac{\partial w}{\partial y}=6y^2,\qquad\dfrac{\partial w}{\partial z}=6xz`, why: 'For ∂w/∂x: x³ → 3x² and 3xz² → 3z² (z is constant). For ∂w/∂z: 3xz² → 6xz.' },
        { s: 2, h: TeX`\text{Derivatives of } x,\ y,\ z \text{ with respect to } t`, tex: TeX`\dfrac{\partial x}{\partial t}=4s,\qquad\dfrac{\partial y}{\partial t}=6st,\qquad\dfrac{\partial z}{\partial t}=s`, why: 's is a constant here: ∂/∂t (3st²) = 3s · 2t = 6st.' },
        { s: 3, h: TeX`\text{Build the chain rule}`, tex: TeX`\dfrac{\partial w}{\partial t}=\left(3x^2+3z^2\right)(4s)+\left(6y^2\right)(6st)+(6xz)(s)`, why: 'Each product is one "route" from t to w.' },
      ] },
      { items: [
        { s: 4, h: TeX`\text{Find } x,\ y,\ z \text{ when } t=1`, tex: TeX`x=4s(1)=4s,\qquad y=3s(1)^2=3s,\qquad z=s(1)=s`, why: 'The answer must be in terms of s only, so we replace x, y, z (and t) by their values at t = 1.' },
        { s: 5, h: TeX`\text{Substitute and simplify}`, tex: [TeX`\left(3(16s^2)+3s^2\right)(4s)=51s^2\cdot4s=204s^3,\qquad 6(9s^2)(6s)=324s^3,\qquad 6(4s)(s)(s)=24s^3`, TeX`\left.\dfrac{\partial w}{\partial t}\right|_{t=1}=204s^3+324s^3+24s^3=552s^3`], size: 34,
          why: 'Square carefully: (4s)² = 16s² and (3s)² = 9s².' },
      ] },
      { sub: 'answer', items: [
        { final: TeX`\left.\dfrac{\partial w}{\partial t}\right|_{t=1}=552s^3` },
        { note: 'Check by direct substitution: w = 64s³t³ + 54s³t⁶ + 12s³t³ = 76s³t³ + 54s³t⁶, so w_t = 228s³t² + 324s³t⁵, which at t = 1 is 552s³. ✓' },
      ] },
    ] },

  { n: 12, tag: 'Chapter 5 · Part 2', title: 'Implicit differentiation',
    q: TeX`\text{If }\ x^2+z-xy^2=6,\ \text{ then find }\ \dfrac{\partial y}{\partial x},\ \ \dfrac{\partial x}{\partial y}\ \text{ and }\ \dfrac{\partial z}{\partial y}.\ \ \text{(Use implicit differentiation)}`,
    idea: 'The equation connects x, y and z without solving for one of them. Implicit differentiation lets us find how one variable changes with another using only partial derivatives of F. In each derivative, the third variable is held constant.',
    rules: [{ txt: 'Write the equation as F(x, y, z) = 0 (move everything to one side).' },
      TeX`\dfrac{\partial(\text{output})}{\partial(\text{input})}=-\dfrac{F_{\text{input}}}{F_{\text{output}}},\qquad\text{e.g. }\ \dfrac{\partial z}{\partial y}=-\dfrac{F_y}{F_z},\ \ \dfrac{\partial y}{\partial x}=-\dfrac{F_x}{F_y}`],
    parts: [
      { items: [
        { s: 1, h: TeX`\text{Write } F=0`, tex: TeX`F(x,y,z)=x^2+z-xy^2-6=0`, why: 'The formula −F_input / F_output comes from differentiating F = 0 with the chain rule, so everything must be on one side.' },
        { s: 2, h: TeX`\text{Partial derivatives of } F`, tex: TeX`F_x=2x-y^2,\qquad F_y=-2xy,\qquad F_z=1`, why: 'Fₓ: x² → 2x, −xy² → −y².  F_y: only −xy² contains y, giving −2xy.  F_z: only z contains z.' },
      ] },
      { items: [
        { s: 3, h: TeX`\partial y/\partial x`, tex: TeX`\dfrac{\partial y}{\partial x}=-\dfrac{F_x}{F_y}=-\dfrac{2x-y^2}{-2xy}=\dfrac{2x-y^2}{2xy}`, why: 'Output y, input x: the input’s derivative goes on top. The two minus signs cancel.' },
        { s: 4, h: TeX`\partial x/\partial y`, tex: TeX`\dfrac{\partial x}{\partial y}=-\dfrac{F_y}{F_x}=\dfrac{2xy}{2x-y^2}`, why: 'Now x is the output. Notice it is the reciprocal of ∂y/∂x (both hold z constant).' },
        { s: 5, h: TeX`\partial z/\partial y`, tex: TeX`\dfrac{\partial z}{\partial y}=-\dfrac{F_y}{F_z}=-\dfrac{-2xy}{1}=2xy`, why: 'Output z, input y. Check: z = 6 − x² + xy², so ∂z/∂y = 2xy. ✓' },
      ] },
      { sub: 'answer', items: [
        { final: TeX`\dfrac{\partial y}{\partial x}=\dfrac{2x-y^2}{2xy},\qquad\dfrac{\partial x}{\partial y}=\dfrac{2xy}{2x-y^2},\qquad\dfrac{\partial z}{\partial y}=2xy` },
        { mistake: 'Forgetting the minus sign in the formula; putting the derivatives upside-down.' },
      ] },
    ] },

  { n: 13, tag: 'Chapter 5 · Part 2', title: 'Implicit differentiation',
    q: TeX`\text{If }\ e^{2x}\cos3y+\ln|zy|=0,\ \text{ then find }\ \dfrac{\partial y}{\partial x},\ \ \dfrac{\partial x}{\partial y}\ \text{ and }\ \dfrac{\partial z}{\partial y}.\ \ \text{(Use implicit differentiation)}`,
    fix: 'In the original summary the last step of ∂z/∂y lost a minus sign; it is corrected below.',
    idea: 'Same idea as Q12: the variables are linked by F(x, y, z) = 0 and we use −F_input / F_output. The new skills here are differentiating an exponential times a trigonometric function, and a logarithm of a product.',
    rules: [TeX`\dfrac{d}{dx}e^{2x}=2e^{2x},\qquad\dfrac{d}{dy}\cos3y=-3\sin3y`, TeX`\dfrac{d}{du}\ln|g|=\dfrac{g'}{g};\qquad\text{also }\ \ln|zy|=\ln|z|+\ln|y|`,
      TeX`\text{Implicit formula: }\ \dfrac{\partial y}{\partial x}=-\dfrac{F_x}{F_y},\ \ \dfrac{\partial x}{\partial y}=-\dfrac{F_y}{F_x},\ \ \dfrac{\partial z}{\partial y}=-\dfrac{F_y}{F_z}`],
    parts: [
      { items: [
        { s: 1, h: TeX`F_x`, tex: TeX`F_x=2e^{2x}\cos3y`, why: 'cos 3y is a constant with respect to x; the chain rule on e²ˣ gives the factor 2. ln|zy| has no x, so its derivative is 0.' },
        { s: 2, h: TeX`F_y`, tex: TeX`F_y=e^{2x}(-3\sin3y)+\dfrac{z}{zy}=-3e^{2x}\sin3y+\dfrac{1}{y}`, why: 'e²ˣ is a constant with respect to y. For the log: the inside is zy, its y-derivative is z, so z/(zy) = 1/y (or use ln|zy| = ln|z| + ln|y|).' },
        { s: 3, h: TeX`F_z`, tex: TeX`F_z=\dfrac{y}{zy}=\dfrac{1}{z}`, why: 'Only the log contains z: the derivative of the inside zy with respect to z is y.' },
      ] },
      { items: [
        { s: 4, h: TeX`\partial y/\partial x`, tex: TeX`\dfrac{\partial y}{\partial x}=-\dfrac{2e^{2x}\cos3y}{-3e^{2x}\sin3y+\frac1y}=\dfrac{2e^{2x}\cos3y}{3e^{2x}\sin3y-\frac1y}`, why: 'Apply the formula; we may move the minus sign into the denominator to tidy the answer.' },
        { s: 5, h: TeX`\partial x/\partial y`, tex: TeX`\dfrac{\partial x}{\partial y}=-\dfrac{-3e^{2x}\sin3y+\frac1y}{2e^{2x}\cos3y}=\dfrac{3e^{2x}\sin3y-\frac1y}{2e^{2x}\cos3y}`, why: 'The reciprocal of ∂y/∂x, as expected.' },
        { s: 6, h: TeX`\partial z/\partial y`, tex: TeX`\dfrac{\partial z}{\partial y}=-\dfrac{-3e^{2x}\sin3y+\frac1y}{\frac1z}=-z\left(-3e^{2x}\sin3y+\dfrac1y\right)=3z\,e^{2x}\sin3y-\dfrac{z}{y}`, why: 'Dividing by 1/z is the same as multiplying by z. Distribute the −z carefully: (−z)(−3e²ˣ sin 3y) = +3z e²ˣ sin 3y.' },
      ] },
      { sub: 'answer', items: [
        { final: [TeX`\dfrac{\partial y}{\partial x}=\dfrac{2e^{2x}\cos3y}{3e^{2x}\sin3y-\frac1y},\qquad \dfrac{\partial x}{\partial y}=\dfrac{3e^{2x}\sin3y-\frac1y}{2e^{2x}\cos3y}`, TeX`\dfrac{\partial z}{\partial y}=3z\,e^{2x}\sin3y-\dfrac{z}{y}`] },
        { mistake: 'Losing a minus sign when two negatives meet; differentiating ln|zy| as 1/(zy) without multiplying by the inner derivative.' },
      ] },
    ] },
];

const BEATS = cqBeats({ title: 'Questions 9 – 13', sub: 'The two-path test for limits · The tangent plane · The chain rule · Implicit differentiation' }, QS);
