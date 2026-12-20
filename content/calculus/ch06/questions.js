const QS = [
  { n: 22, tag: 'Chapter 3 · Part 3', title: 'Distance between parallel planes',
    q: TeX`\text{Find the }\textbf{distance}\text{ between the parallel planes }\ 12x-6y+3z=4\ \text{ and }\ 4x-2y+z=7.`,
    fix: 'The original summary printed the second plane as 4x + 2y − z = 7, which is not parallel to the first plane (see Q23: the angle between them is 58.4°). With 4x − 2y + z = 7 the planes are parallel and the doctor’s answer 17√21/63 is correct.',
    idea: 'Two parallel planes never meet, and the gap between them is the same everywhere. So we take any point on one plane and find its (perpendicular) distance to the other plane.',
    rules: [{ txt: 'Planes are parallel when their normal vectors are multiples of each other.' },
      TeX`\text{Distance from }(x_1,y_1,z_1)\text{ to }\ ax+by+cz+d=0:\qquad D=\dfrac{|ax_1+by_1+cz_1+d|}{\sqrt{a^2+b^2+c^2}}`],
    parts: [
      { items: [
        { s: 1, h: TeX`\text{Check that the planes are parallel}`, tex: TeX`\vec n_1=\langle12,-6,3\rangle=3\langle4,-2,1\rangle=3\,\vec n_2`, why: 'The normals are parallel, so the planes are parallel (and not the same plane, because 12x − 6y + 3z = 4 is 4x − 2y + z = 4/3 ≠ 7).' },
        { s: 2, h: TeX`\text{Find a point on plane (1)}`, tex: TeX`y=0,\ z=0:\quad 12x=4\Rightarrow x=\dfrac13\ \Longrightarrow\ P\left(\dfrac13,0,0\right)`, why: 'Setting two variables to zero is the quickest way to get a point.' },
        { s: 3, h: TeX`\text{Write plane (2) in the form }\ ax+by+cz+d=0`, tex: TeX`4x-2y+z-7=0:\qquad a=4,\ b=-2,\ c=1,\ d=-7`, why: 'The distance formula needs everything on one side, so d = −7 (not +7).' },
      ] },
      { items: [
        { s: 4, h: TeX`\text{Apply the distance formula}`, tex: TeX`D=\dfrac{\left|4\left(\frac13\right)-2(0)+1(0)-7\right|}{\sqrt{16+4+1}}=\dfrac{\left|\frac43-7\right|}{\sqrt{21}}=\dfrac{\frac{17}{3}}{\sqrt{21}}=\dfrac{17}{3\sqrt{21}}=\dfrac{17\sqrt{21}}{63}\approx1.24`,
          why: 'Absolute value because distance is positive. Rationalise: 17/(3√21) · √21/√21 = 17√21/63.' },
        { final: TeX`D=\dfrac{17\sqrt{21}}{63}\approx1.24\ \text{units}` },
        { note: 'Quick method: divide plane (1) by 3: 4x − 2y + z = 4/3. For parallel planes ax + by + cz = d₁ and ax + by + cz = d₂, D = |d₁ − d₂| / √(a² + b² + c²) = |4/3 − 7| / √21. Same answer.' },
      ] },
    ] },

  { n: 23, tag: 'Chapter 3 · Part 3', title: 'Angle between planes',
    q: TeX`\text{Find the }\textbf{angle}\text{ between the planes }\ 12x-6y+3z=4\ \text{ and }\ 4x+2y-z=7.`,
    idea: 'The angle between two planes is the angle between their normal vectors. The normal vector of ax + by + cz = d is read directly from the coefficients: ⟨a, b, c⟩.',
    rules: [TeX`\cos\theta=\dfrac{|\vec n_1\cdot\vec n_2|}{|\vec n_1|\,|\vec n_2|}\qquad\text{(the absolute value gives the acute angle)}`],
    parts: [
      { items: [
        { s: 1, h: TeX`\text{Normal vectors}`, tex: TeX`\vec n_1=\langle12,-6,3\rangle,\qquad\vec n_2=\langle4,2,-1\rangle`, why: 'Coefficients of x, y, z; the constant on the right does not affect the direction of the plane.' },
        { s: 2, h: TeX`\text{Dot product}`, tex: TeX`\vec n_1\cdot\vec n_2=48-12-3=33` },
        { s: 3, h: TeX`\text{Magnitudes}`, tex: TeX`|\vec n_1|=\sqrt{144+36+9}=\sqrt{189},\qquad|\vec n_2|=\sqrt{16+4+1}=\sqrt{21},\qquad\sqrt{189}\cdot\sqrt{21}=\sqrt{3969}=63`, why: 'Multiplying the roots first gives a perfect square, which keeps the fraction exact.' },
      ] },
      { items: [
        { s: 4, h: TeX`\text{Angle}`, tex: TeX`\cos\theta=\dfrac{33}{63}=\dfrac{11}{21}\ \Longrightarrow\ \theta=\cos^{-1}\left(\dfrac{11}{21}\right)\approx58.4^\circ`, why: 'The cosine is positive, so the angle is already acute. Use degree mode for degrees (or about 1.02 rad).' },
        { final: TeX`\theta=\cos^{-1}\left(\tfrac{11}{21}\right)\approx58.4^\circ` },
        { mistake: 'Using the constant terms in the normal vector; forgetting to square negative components.' },
      ] },
    ] },

  { n: 24, tag: 'Chapter 3 · Part 3', title: 'Equation of a plane',
    q: TeX`\text{Find the }\textbf{equation of the plane}\text{ through the point }\ r_0(3,0,-2)\ \text{ with normal vector }\ \vec n=\langle-3,7,2\rangle.`,
    idea: 'A plane is fixed by one point on it and one direction perpendicular to it (the normal). Every vector inside the plane, from (x₀, y₀, z₀) to (x, y, z), is perpendicular to n, so its dot product with n is zero: that is the equation of the plane.',
    rules: [TeX`\text{Point-normal form: }\ a(x-x_0)+b(y-y_0)+c(z-z_0)=0,\ \text{ where }\ \vec n=\langle a,b,c\rangle`],
    parts: [
      { items: [
        { s: 1, h: TeX`\text{Identify the data}`, tex: TeX`(x_0,y_0,z_0)=(3,0,-2),\qquad(a,b,c)=(-3,7,2)` },
        { s: 2, h: TeX`\text{Substitute}`, tex: TeX`-3(x-3)+7(y-0)+2\big(z-(-2)\big)=0`, why: 'Careful with z₀ = −2: z − (−2) = z + 2.' },
        { s: 3, h: TeX`\text{Expand and simplify}`, tex: TeX`-3x+9+7y+2z+4=0\ \Longrightarrow\ -3x+7y+2z+13=0` },
        { s: 4, h: TeX`\text{Check with the point}`, tex: TeX`-3(3)+7(0)+2(-2)+13=-9-4+13=0\ \ \checkmark`, why: 'The given point must satisfy the equation.' },
        { final: TeX`-3x+7y+2z+13=0\qquad(\text{equivalently }\ 3x-7y-2z=13)` },
      ] },
    ] },

  { n: 25, tag: 'Chapter 3 · Part 2', title: 'Scalar and vector projections',
    q: TeX`\text{Find the }\textbf{scalar projection}\text{ and }\textbf{vector projection}\text{ of }\ \vec v=\langle7,1,-4\rangle\ \text{ onto }\ \vec u=\langle2,6,3\rangle.`,
    idea: 'The projection of v onto u is the "shadow" of v on the line of u. The scalar projection is the signed length of the shadow (a number); the vector projection is the shadow itself (a vector in the direction of u).',
    rules: [TeX`\text{comp}_{\vec u}\,\vec v=\dfrac{\vec u\cdot\vec v}{|\vec u|},\qquad \text{proj}_{\vec u}\,\vec v=\dfrac{\vec u\cdot\vec v}{|\vec u|^2}\,\vec u`, { txt: '"Onto u" means u is the vector in the denominator.' }],
    parts: [
      { items: [
        { s: 1, h: TeX`\text{Dot product}`, tex: TeX`\vec u\cdot\vec v=2(7)+6(1)+3(-4)=14+6-12=8` },
        { s: 2, h: TeX`\text{Length of }\vec u`, tex: TeX`|\vec u|=\sqrt{4+36+9}=\sqrt{49}=7`, why: 'We project onto u, so only the length of u is needed.' },
        { s: 3, h: TeX`\text{Scalar projection}`, tex: TeX`\text{comp}_{\vec u}\,\vec v=\dfrac87`, why: 'Positive, so the shadow points in the same direction as u.' },
      ] },
      { items: [
        { s: 4, h: TeX`\text{Vector projection}`, tex: TeX`\text{proj}_{\vec u}\,\vec v=\dfrac{8}{49}\langle2,6,3\rangle=\left\langle\dfrac{16}{49},\dfrac{48}{49},\dfrac{24}{49}\right\rangle`, why: 'Divide by |u|² = 49 (not 7) and multiply by the vector u. Equivalently: (scalar projection) × (unit vector) = 8/7 · u/7.' },
        { final: TeX`\text{comp}_{\vec u}\,\vec v=\dfrac87,\qquad\text{proj}_{\vec u}\,\vec v=\left\langle\dfrac{16}{49},\dfrac{48}{49},\dfrac{24}{49}\right\rangle` },
        { mistake: 'Dividing by |v| instead of |u|; dividing the vector projection by |u| instead of |u|².' },
      ] },
    ] },

  { n: 26, tag: 'Chapter 4', title: 'Domain of functions',
    q: [TeX`\text{Find the }\textbf{domain}\text{ of the following functions:}`,
      TeX`1)\ f(x,y)=\dfrac{x-y}{1-x^2-y^2}\qquad 2)\ h(x,y)=\ln\left|x^2+y^2-4\right|\qquad 3)\ g(x,y,z)=\dfrac{\sqrt y}{x^2-y^2+z^2}\qquad 4)\ k(x,y,z)=\dfrac{\sqrt{x-2y+z}}{z\sin2x}`],
    fix: 'Part 2: because of the absolute value, the condition is x² + y² − 4 ≠ 0 (the original summary wrote > 0).',
    idea: 'The domain is the set of all input points for which the formula gives a real number. We look for the three "dangers" and exclude the points that cause them.',
    rules: [{ txt: 'Denominator: must be ≠ 0.' }, { txt: 'Even root √( ): the inside must be ≥ 0.' }, { txt: 'Logarithm ln( ): the inside must be > 0; for ln| | the inside must only be ≠ 0.' }],
    parts: [
      { items: [
        { part: TeX`1)\ \ f(x,y)=\dfrac{x-y}{1-x^2-y^2}` },
        { s: 1, h: TeX`\text{Only danger: the denominator}`, tex: TeX`1-x^2-y^2\ne0\ \iff\ x^2+y^2\ne1`, why: 'The numerator x − y is defined everywhere. Geometric meaning: the whole plane except the unit circle.' },
        { part: TeX`2)\ \ h(x,y)=\ln\left|x^2+y^2-4\right|` },
        { s: 2, h: TeX`\text{Danger: the logarithm}`, tex: TeX`\left|x^2+y^2-4\right|>0\ \iff\ x^2+y^2-4\ne0\ \iff\ x^2+y^2\ne4`, why: 'An absolute value is always ≥ 0, and it is > 0 unless the inside is 0. So only the circle of radius 2 is removed; points inside the circle are allowed.' },
      ] },
      { items: [
        { part: TeX`3)\ \ g(x,y,z)=\dfrac{\sqrt y}{x^2-y^2+z^2}` },
        { s: 3, h: TeX`\text{Two dangers: a square root and a denominator}`, tex: TeX`y\ge0\qquad\text{and}\qquad x^2-y^2+z^2\ne0`, why: 'The root needs a non-negative inside; the denominator cannot be zero (the excluded set y² = x² + z² is a cone).' },
        { part: TeX`4)\ \ k(x,y,z)=\dfrac{\sqrt{x-2y+z}}{z\sin2x}` },
        { s: 4, h: TeX`\text{Three conditions}`, tex: TeX`x-2y+z\ge0,\qquad z\ne0,\qquad \sin2x\ne0\ \ \left(\text{i.e. }\ x\ne\tfrac{n\pi}{2},\ n\in\mathbb Z\right)`, why: 'A product in the denominator is zero when either factor is zero, so we exclude both. sin 2x = 0 when 2x = nπ.' },
      ] },
      { sub: 'answers', items: [
        { final: [TeX`1)\ x^2+y^2\ne1\qquad 2)\ x^2+y^2\ne4\qquad 3)\ y\ge0,\ \ x^2-y^2+z^2\ne0`, TeX`4)\ x-2y+z\ge0,\ \ z\ne0,\ \ \sin2x\ne0`] },
        { mistake: 'Writing > 0 for ln|…|; writing > 0 instead of ≥ 0 under a square root.' },
      ] },
    ] },
];

const BEATS = cqBeats({ title: 'Questions 22 – 26', sub: 'Distance between parallel planes · The angle between planes · The equation of a plane · Projections · Domains' }, QS);
