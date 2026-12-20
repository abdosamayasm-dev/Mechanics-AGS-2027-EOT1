const QS = [
  { n: 18, tag: 'Chapter 6', title: 'Triple integral over a box',
    q: TeX`\text{Evaluate }\ \displaystyle\int_0^{\sqrt\pi}\!\!\int_0^{\pi/2}\!\!\int_0^3 x^2\sin y\ dx\,dy\,dz.`,
    idea: 'When all the limits are constants and the integrand is a product of separate functions of x, y and z, the triple integral splits into the product of three single integrals (Fubini’s theorem). The region is a rectangular box.',
    rules: [TeX`\displaystyle\iiint_B g(x)h(y)k(z)\,dV=\int g(x)\,dx\cdot\int h(y)\,dy\cdot\int k(z)\,dz\quad\text{(constant limits)}`,
      TeX`\displaystyle\int x^2\,dx=\frac{x^3}{3},\qquad \int\sin y\,dy=-\cos y;\qquad \cos\tfrac{\pi}{2}=0,\ \ \cos0=1`],
    parts: [
      { items: [
        { s: 1, h: TeX`\text{Match each integral with its variable}`, why: 'The order is dx dy dz, so the inner limits 0 → 3 belong to x, the middle limits 0 → π/2 to y, and the outer limits 0 → √π to z.' },
        { s: 2, h: TeX`\text{Separate}`, tex: TeX`\displaystyle\int_0^3x^2\,dx\cdot\int_0^{\pi/2}\sin y\,dy\cdot\int_0^{\sqrt\pi}1\,dz`, why: 'All limits are numbers and x² sin y is a product of a function of x and a function of y (there is no z, so the z-integrand is 1).' },
        { s: 3, h: TeX`\text{Evaluate each integral}`, tex: TeX`\left[\dfrac{x^3}{3}\right]_0^3=9,\qquad\Big[-\cos y\Big]_0^{\pi/2}=-(0-1)=1,\qquad\Big[z\Big]_0^{\sqrt\pi}=\sqrt\pi`, why: 'Standard antiderivatives; watch the minus sign of −cos y.' },
      ] },
      { items: [
        { s: 4, h: TeX`\text{Multiply}`, tex: TeX`9\cdot1\cdot\sqrt\pi=9\sqrt\pi`, why: 'The triple integral is the product of the three single integrals (Step 2).' },
        { final: TeX`9\sqrt\pi\approx15.95` },
        { mistake: 'Matching the limits with the wrong variable; writing ∫ sin y dy = cos y.' },
      ] },
    ] },

  { n: 19, tag: 'Chapter 6', title: 'Spherical coordinates',
    q: TeX`\text{Evaluate }\ \displaystyle\int_0^{\pi/6}\!\!\int_0^{\pi/2}\!\!\int_1^2\rho^2\sin\phi\ d\rho\,d\theta\,d\phi.`,
    idea: 'This is an integral in spherical coordinates (ρ, θ, φ): ρ = distance from the origin, θ = angle around the z-axis, φ = angle down from the positive z-axis. The factor ρ² sin φ is the Jacobian (dV = ρ² sin φ dρ dθ dφ), so the integral gives the volume of the region between the spheres ρ = 1 and ρ = 2, inside the cone φ ≤ π/6, for 0 ≤ θ ≤ π/2.',
    rules: [{ txt: 'Constant limits and a product integrand ⇒ split into three single integrals.' }, TeX`\displaystyle\int\sin\phi\,d\phi=-\cos\phi;\qquad\cos\tfrac{\pi}{6}=\tfrac{\sqrt3}{2}`],
    parts: [
      { items: [
        { s: 1, h: TeX`\text{Separate the integral}`, tex: TeX`\displaystyle\int_1^2\rho^2\,d\rho\cdot\int_0^{\pi/2}d\theta\cdot\int_0^{\pi/6}\sin\phi\,d\phi`, why: 'Inner limits 1 → 2 go with ρ, middle 0 → π/2 with θ, outer 0 → π/6 with φ.' },
        { s: 2, h: TeX`\text{The }\rho\text{-integral}`, tex: TeX`\left[\dfrac{\rho^3}{3}\right]_1^2=\dfrac83-\dfrac13=\dfrac73` },
        { s: 3, h: TeX`\text{The }\theta\text{-integral}`, tex: TeX`\Big[\theta\Big]_0^{\pi/2}=\dfrac{\pi}{2}`, why: 'The integrand has no θ, so we integrate 1.' },
      ] },
      { items: [
        { s: 4, h: TeX`\text{The }\phi\text{-integral}`, tex: TeX`\Big[-\cos\phi\Big]_0^{\pi/6}=-\cos\dfrac{\pi}{6}+\cos0=1-\dfrac{\sqrt3}{2}`, why: 'Upper minus lower: (−cos π/6) − (−cos 0). The result is positive, as a volume must be.' },
        { s: 5, h: TeX`\text{Multiply}`, tex: TeX`\dfrac73\cdot\dfrac{\pi}{2}\cdot\left(1-\dfrac{\sqrt3}{2}\right)=\dfrac{7\pi}{6}\cdot\dfrac{2-\sqrt3}{2}=\dfrac{7\pi\left(2-\sqrt3\right)}{12}\approx0.49` },
        { final: TeX`\dfrac{7\pi\left(2-\sqrt3\right)}{12}\approx0.49` },
        { mistake: 'Writing (cos π/6 − cos 0), which gives a negative answer; forgetting that the θ-integral is not 1 but π/2.' },
      ] },
    ] },

  { n: 20, tag: 'Chapter 6', title: 'Cylindrical coordinates',
    q: [TeX`\text{Evaluate }\ \displaystyle\int_{-3}^{3}\!\int_{-\sqrt{9-x^2}}^{\sqrt{9-x^2}}\!\int_{x^2+y^2}^{3}2xz\sqrt{x^2+y^2}\ dz\,dy\,dx.`, TeX`\text{(Hint: use the cylindrical coordinates)}`],
    idea: 'The expressions x² + y² and √(9 − x²) show circular symmetry around the z-axis, so cylindrical coordinates make the integral much easier: a circle in x, y becomes simple constant limits for r and θ.',
    rules: [TeX`x=r\cos\theta,\ \ y=r\sin\theta,\ \ z=z,\qquad x^2+y^2=r^2,\ \ \sqrt{x^2+y^2}=r`, TeX`dV=dz\,dy\,dx=r\,dz\,dr\,d\theta\quad\text{(do not forget the extra } r\text{)}`, TeX`\displaystyle\int_0^{2\pi}\cos\theta\,d\theta=0`],
    parts: [
      { items: [
        { s: 1, h: TeX`\text{Describe the region from the limits}`, tex: TeX`-3\le x\le3,\quad -\sqrt{9-x^2}\le y\le\sqrt{9-x^2}\ \Longrightarrow\ x^2+y^2\le9:\ \text{a full disk of radius }3`, why: 'y = ±√(9 − x²) are the upper and lower halves of the circle x² + y² = 9. A full disk means 0 ≤ r ≤ 3 and 0 ≤ θ ≤ 2π.' },
        { s: 2, h: TeX`\text{Convert the } z\text{-limits}`, tex: TeX`x^2+y^2\le z\le3\ \Longrightarrow\ r^2\le z\le3` },
        { s: 3, h: TeX`\text{Convert the integrand and } dV`, tex: TeX`2xz\sqrt{x^2+y^2}\,dV=2(r\cos\theta)(z)(r)\cdot r\,dz\,dr\,d\theta=2r^3z\cos\theta\,dz\,dr\,d\theta`, why: 'x = r cos θ, √(x² + y²) = r, and the Jacobian adds one more r.' },
      ] },
      { items: [
        { s: 4, h: TeX`\text{Inner integral (with respect to } z)`, tex: TeX`\displaystyle\int_{r^2}^{3}2r^3\cos\theta\,z\,dz=2r^3\cos\theta\left[\frac{z^2}{2}\right]_{r^2}^{3}=2r^3\cos\theta\left(\frac92-\frac{r^4}{2}\right)=\left(9r^3-r^7\right)\cos\theta`, why: 'r and θ are constants while integrating in z; (r²)² = r⁴.' },
        { s: 5, h: TeX`\text{Separate the } r \text{ and } \theta \text{ integrals}`, tex: TeX`\displaystyle\int_0^3\left(9r^3-r^7\right)dr\cdot\int_0^{2\pi}\cos\theta\,d\theta`, why: 'Limits are constants and the integrand is (function of r) × (function of θ).' },
        { s: 6, h: TeX`\text{Evaluate the } \theta\text{-integral}`, tex: TeX`\displaystyle\int_0^{2\pi}\cos\theta\,d\theta=\Big[\sin\theta\Big]_0^{2\pi}=0-0=0\ \Longrightarrow\ \text{the whole integral}=0`, why: 'Anything multiplied by 0 is 0, so we do not even need the value of the r-integral.' },
      ] },
      { sub: 'answer', items: [
        { final: TeX`0` },
        { note: 'Symmetry gives the answer immediately: the integrand contains the factor x, so it is odd in x, while the region is symmetric about the plane x = 0. Positive and negative contributions cancel. (Also note: z = r² reaches z = 3 at r = √3, so for √3 < r ≤ 3 the lower z-limit is above the upper one; the integral is still defined and still 0.)' },
        { mistake: 'Forgetting the Jacobian r; writing 0 ≤ θ ≤ π (that is only half the disk).' },
      ] },
    ] },

  { n: 21, tag: 'Chapter 5 · Part 3', title: 'Second derivative test',
    q: [TeX`\text{If }\ f(x,y)=x^3+y^3-27x-12y+7,\ \text{ find the }\textbf{local maximum and minimum values}`, TeX`\text{and }\textbf{saddle points}.\quad\text{(Hint: use the }\textbf{Second Derivative Test}\text{)}`],
    fix: 'The values of f at the points were not written in the original summary; they are added here.',
    idea: 'Local maxima, minima and saddle points can only happen where the surface is "flat": both partial derivatives are zero (critical points). The Second Derivative Test then uses the second derivatives to classify each critical point.',
    rules: [{ txt: 'Critical points: solve fₓ = 0 and f_y = 0 together.' }, TeX`D=f_{xx}f_{yy}-\left(f_{xy}\right)^2\ \text{ at the point}`,
      TeX`D>0\text{ and }f_{xx}>0:\ \text{local min};\quad D>0\text{ and }f_{xx}<0:\ \text{local max};\quad D<0:\ \text{saddle point};\quad D=0:\ \text{test fails}`],
    parts: [
      { items: [
        { s: 1, h: TeX`\text{First partial derivatives}`, tex: TeX`f_x=3x^2-27,\qquad f_y=3y^2-12` },
        { s: 2, h: TeX`\text{Solve } f_x=0 \text{ and } f_y=0`, tex: TeX`3x^2=27\Rightarrow x^2=9\Rightarrow x=\pm3;\qquad 3y^2=12\Rightarrow y^2=4\Rightarrow y=\pm2`, why: 'Each equation has only one variable, so every x-value can be paired with every y-value: four critical points (3, 2), (3, −2), (−3, 2), (−3, −2). Do not forget the ± when taking square roots.' },
        { s: 3, h: TeX`\text{Second partial derivatives}`, tex: TeX`f_{xx}=6x,\qquad f_{yy}=6y,\qquad f_{xy}=0`, why: 'f_xy = ∂/∂y (3x² − 27) = 0 because fₓ has no y.' },
      ] },
      { items: [
        { s: 4, h: TeX`\text{Compute } D=f_{xx}f_{yy}-(f_{xy})^2=36xy \text{ at each point and classify}`, size: 34,
          tex: TeX`\begin{array}{|c|c|c|c|l|}\hline \text{Point}&f_{xx}&f_{yy}&D&\text{Decision}\\\hline (3,2)&18&12&216>0&f_{xx}>0\Rightarrow\text{local min}\\\hline (3,-2)&18&-12&-216<0&\text{saddle point}\\\hline (-3,2)&-18&12&-216<0&\text{saddle point}\\\hline (-3,-2)&-18&-12&216>0&f_{xx}<0\Rightarrow\text{local max}\\\hline\end{array}`,
          why: 'D > 0 means the surface bends the same way in all directions (bowl or dome), and the sign of fₓₓ tells which. D < 0 means it bends up in one direction and down in another (a saddle).' },
      ] },
      { items: [
        { s: 5, h: TeX`\text{Find the values}`, tex: [TeX`f(3,2)=27+8-81-24+7=-63,\qquad f(-3,-2)=-27-8+81+24+7=77`, TeX`f(3,-2)=27-8-81+24+7=-31,\qquad f(-3,2)=-27+8+81-24+7=45`], size: 34,
          why: 'The question asks for the maximum and minimum values, i.e. the heights f(x, y), not only the points.' },
        { final: [TeX`\text{Local min value } {-63} \text{ at } (3,2);\quad \text{local max value } 77 \text{ at } (-3,-2)`, TeX`\text{Saddle points }\ (3,-2,-31)\ \text{ and }\ (-3,2,45)`] },
        { mistake: 'Finding only two critical points (taking x = 3, y = 2 only); classifying using fₓₓ without checking the sign of D first.' },
      ] },
    ] },
];

const BEATS = cqBeats({ title: 'Questions 18 – 21', sub: 'A triple integral over a box · Spherical coordinates · Cylindrical coordinates · The second derivative test' }, QS);
