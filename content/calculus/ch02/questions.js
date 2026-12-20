const QS = [
  { n: 5, tag: 'Chapter 3 · Parts 1, 2', title: 'Vector operations',
    q: [TeX`\text{If }\ \vec u=\langle2,-3,1\rangle\ \text{ and }\ \vec v=\langle4,-5,2\rangle\text{, then find:}`,
      TeX`1)\ \ |2\vec u+3\vec v|\qquad 2)\ \ \vec v+2\vec j\qquad 3)\ \ (3\vec v)\cdot\vec u\qquad 4)\ \ (2\vec u)\times\vec u`],
    idea: 'Vectors are combined component by component. The length (magnitude) of a vector comes from Pythagoras in 3-D. The dot product gives a number; the cross product gives a vector perpendicular to both vectors, and it is the zero vector when the two vectors are parallel.',
    rules: [TeX`k\langle a,b,c\rangle=\langle ka,kb,kc\rangle,\qquad \langle a,b,c\rangle+\langle d,e,f\rangle=\langle a+d,\,b+e,\,c+f\rangle`,
      TeX`|\langle a,b,c\rangle|=\sqrt{a^2+b^2+c^2};\qquad \vec i=\langle1,0,0\rangle,\ \ \vec j=\langle0,1,0\rangle,\ \ \vec k=\langle0,0,1\rangle`,
      TeX`\langle a_1,a_2,a_3\rangle\cdot\langle b_1,b_2,b_3\rangle=a_1b_1+a_2b_2+a_3b_3`,
      TeX`\vec a\times\vec b=\begin{vmatrix}\vec i&\vec j&\vec k\\a_1&a_2&a_3\\b_1&b_2&b_3\end{vmatrix}=(a_2b_3-a_3b_2)\vec i-(a_1b_3-a_3b_1)\vec j+(a_1b_2-a_2b_1)\vec k`],
    parts: [
      { items: [
        { part: TeX`\text{Part 1: }\ |2\vec u+3\vec v|` },
        { s: 1, h: TeX`\text{Multiply each vector by its scalar}`, tex: TeX`2\vec u=\langle4,-6,2\rangle,\qquad 3\vec v=\langle12,-15,6\rangle`, why: 'Scalar multiplication multiplies every component.' },
        { s: 2, h: TeX`\text{Add the vectors}`, tex: TeX`2\vec u+3\vec v=\langle4+12,\ -6-15,\ 2+6\rangle=\langle16,-21,8\rangle`, why: 'We add the matching components (x with x, y with y, z with z).' },
        { s: 3, h: TeX`\text{Find the magnitude}`, tex: TeX`|\langle16,-21,8\rangle|=\sqrt{256+441+64}=\sqrt{761}\approx27.6`, why: 'The magnitude is the length of the vector, found by the 3-D Pythagoras rule. Squares make all terms positive.' },
      ] },
      { items: [
        { part: TeX`\text{Part 2: }\ \vec v+2\vec j` },
        { s: 4, h: TeX`\text{Write }\vec j\text{ in components and add}`, tex: TeX`\vec v+2\vec j=\langle4,-5,2\rangle+\langle0,2,0\rangle=\langle4,-3,2\rangle`, why: 'j is the unit vector in the y-direction, so 2j only changes the y-component.' },
        { part: TeX`\text{Part 3: }\ (3\vec v)\cdot\vec u` },
        { s: 5, h: TeX`\text{Scale, then take the dot product}`, tex: TeX`(3\vec v)\cdot\vec u=\langle12,-15,6\rangle\cdot\langle2,-3,1\rangle=(12)(2)+(-15)(-3)+(6)(1)=24+45+6=75`, why: 'The dot product multiplies matching components and adds them. The answer is a scalar (a number), not a vector.' },
      ] },
      { items: [
        { part: TeX`\text{Part 4: }\ (2\vec u)\times\vec u` },
        { s: 6, h: TeX`\text{Set up the determinant}`, tex: TeX`(2\vec u)\times\vec u=\begin{vmatrix}\vec i&\vec j&\vec k\\4&-6&2\\2&-3&1\end{vmatrix}`, why: 'First row: the unit vectors; second row: the first vector 2u = ⟨4, −6, 2⟩; third row: the second vector u.' },
        { s: 7, h: TeX`\text{Expand along the first row}`, tex: TeX`=\big((-6)(1)-(2)(-3)\big)\vec i-\big((4)(1)-(2)(2)\big)\vec j+\big((4)(-3)-(-6)(2)\big)\vec k=0\vec i-0\vec j+0\vec k=\vec 0`, why: 'Remember the minus sign in front of the j term.' },
      ] },
      { sub: 'answers', items: [
        { final: TeX`1)\ \sqrt{761}\approx27.6\qquad 2)\ \langle4,-3,2\rangle\qquad 3)\ 75\qquad 4)\ \vec 0` },
        { note: 'Part 4 can be answered with no calculation: 2u and u are parallel, and the cross product of parallel vectors is always the zero vector (because |a × b| = |a||b| sin 0° = 0).' },
      ] },
    ] },

  { n: 6, tag: 'Chapter 3 · Parts 1, 2', title: 'Proofs of vector properties',
    q: [TeX`\text{If }\ \vec u,\ \vec v\ \text{ and }\ \vec z\ \text{ are non-zero vectors and }\ c,\ d\ \text{ are scalars, then show that:}`,
      TeX`\text{i) }\ (c+d)\vec u=c\vec u+d\vec u\qquad \text{ii) }\ \vec u\times\vec v=-(\vec v\times\vec u)\qquad \text{iii) }\ \vec u\cdot(\vec v\times\vec z)=(\vec u\times\vec v)\cdot\vec z`],
    idea: 'To prove a vector property for all vectors we cannot use numbers. We write general vectors in components (u = ⟨u₁, u₂, u₃⟩, …), simplify the left-hand side and the right-hand side separately, and show they give the same result.',
    rules: [{ txt: 'Operations on vectors are done component by component.' },
      TeX`\text{Ordinary number rules: distributive law }\ (c+d)u=cu+du,\ \text{ and }\ ab=ba`,
      TeX`\text{Cross product determinant (see Q5) and dot product }\ a_1b_1+a_2b_2+a_3b_3`],
    parts: [
      { items: [
        { part: TeX`\text{i) }\ (c+d)\vec u=c\vec u+d\vec u` },
        { s: 1, h: TeX`\text{Left-hand side}`, tex: TeX`(c+d)\vec u=\langle(c+d)u_1,\ (c+d)u_2,\ (c+d)u_3\rangle=\langle cu_1+du_1,\ cu_2+du_2,\ cu_3+du_3\rangle`, why: 'Multiply every component by the scalar c + d, then use the distributive law for numbers.' },
        { s: 2, h: TeX`\text{Right-hand side}`, tex: TeX`c\vec u+d\vec u=\langle cu_1,cu_2,cu_3\rangle+\langle du_1,du_2,du_3\rangle=\langle cu_1+du_1,\ cu_2+du_2,\ cu_3+du_3\rangle`, why: 'Scale each vector, then add matching components.' },
        { s: 3, h: TeX`\text{Compare}`, why: 'Both sides give the same vector, so the property is proved. The vector rule is true because the number rule is true in each component.' },
      ] },
      { items: [
        { part: TeX`\text{ii) }\ \vec u\times\vec v=-(\vec v\times\vec u)\ \ \text{(the cross product is anti-commutative)}` },
        { s: 4, h: TeX`\text{Compute }\vec u\times\vec v`, tex: TeX`\vec u\times\vec v=(u_2v_3-u_3v_2)\vec i-(u_1v_3-u_3v_1)\vec j+(u_1v_2-u_2v_1)\vec k`, why: 'Expand the determinant with rows  i j k  /  u₁ u₂ u₃  /  v₁ v₂ v₃.' },
        { s: 5, h: TeX`\text{Compute }\vec v\times\vec u`, tex: TeX`\vec v\times\vec u=(v_2u_3-v_3u_2)\vec i-(v_1u_3-v_3u_1)\vec j+(v_1u_2-v_2u_1)\vec k`, why: 'Now the second and third rows are swapped. Every 2 × 2 determinant changes sign.' },
        { s: 6, h: TeX`\text{Multiply by }-1\text{ and compare}`, tex: TeX`-(\vec v\times\vec u)=(u_2v_3-u_3v_2)\vec i-(u_1v_3-u_3v_1)\vec j+(u_1v_2-u_2v_1)\vec k=\vec u\times\vec v`, why: 'Changing the sign inside each bracket (−(a − b) = b − a) gives exactly the components of u × v. Geometric meaning: u × v and v × u have the same length but point in opposite directions (right-hand rule).' },
      ] },
      { items: [
        { part: TeX`\text{iii) }\ \vec u\cdot(\vec v\times\vec z)=(\vec u\times\vec v)\cdot\vec z\ \ \text{(scalar triple product)}` },
        { s: 7, h: TeX`\text{Find }\vec v\times\vec z\text{, then dot with }\vec u`, tex: [TeX`\vec v\times\vec z=\langle v_2z_3-v_3z_2,\ \ -v_1z_3+v_3z_1,\ \ v_1z_2-v_2z_1\rangle`, TeX`\vec u\cdot(\vec v\times\vec z)=u_1v_2z_3-u_1v_3z_2-u_2v_1z_3+u_2v_3z_1+u_3v_1z_2-u_3v_2z_1`], size: 34,
          why: 'Always do the cross product first (it is inside the brackets), then the dot product, which multiplies matching components and adds.' },
        { s: 8, h: TeX`\text{Find }\vec u\times\vec v\text{, then dot with }\vec z`, tex: TeX`(\vec u\times\vec v)\cdot\vec z=u_2v_3z_1-u_3v_2z_1-u_1v_3z_2+u_3v_1z_2+u_1v_2z_3-u_2v_1z_3`, size: 34, why: 'Same method on the right-hand side.' },
        { s: 9, h: TeX`\text{Match the six terms}`, why: 'Pair the terms: u₁v₂z₃ appears in both, −u₁v₃z₂ in both, −u₂v₁z₃ in both, u₂v₃z₁ in both, u₃v₁z₂ in both, −u₃v₂z₁ in both. Since multiplication of numbers is commutative, the two sums are equal.' },
      ] },
      { sub: 'summary', items: [
        { note: 'Both sides of iii) equal the determinant whose rows are u, v and z. Its absolute value is the volume of the parallelepiped built on u, v and z. That is why we may swap the dot and the cross.' },
        { mistake: 'Proving the property with a numerical example (an example is not a proof); losing the minus sign of the j-term.' },
      ] },
    ] },

  { n: 7, tag: 'Chapter 3 · Part 2', title: 'Area of a triangle (cross product)',
    q: TeX`\text{Find the }\textbf{area}\text{ of the triangle with vertices }\ P(2,1,-3),\ \ Q(1,4,-4)\ \text{ and }\ R(2,-1,3).`,
    idea: 'The length of the cross product |a × b| equals the area of the parallelogram built on a and b. A triangle with the same two sides is exactly half of that parallelogram.',
    rules: [TeX`\overrightarrow{PQ}=Q-P\quad\text{(terminal point minus initial point)}`, TeX`\text{Area of triangle}=\dfrac12\left|\overrightarrow{PQ}\times\overrightarrow{PR}\right|`],
    parts: [
      { items: [
        { s: 1, h: TeX`\text{Make two vectors from the same vertex}`, tex: [TeX`\overrightarrow{PQ}=\langle1-2,\ 4-1,\ -4-(-3)\rangle=\langle-1,3,-1\rangle`, TeX`\overrightarrow{PR}=\langle2-2,\ -1-1,\ 3-(-3)\rangle=\langle0,-2,6\rangle`],
          why: 'Two sides of the triangle that start at the same point P span the triangle. Subtract coordinates carefully: −4 − (−3) = −1 and 3 − (−3) = 6.' },
        { s: 2, h: TeX`\text{Cross product}`, tex: TeX`\overrightarrow{PQ}\times\overrightarrow{PR}=\big((3)(6)-(-1)(-2)\big)\vec i-\big((-1)(6)-(-1)(0)\big)\vec j+\big((-1)(-2)-(3)(0)\big)\vec k=16\vec i+6\vec j+2\vec k`, why: 'Expand the determinant along the first row; note −(−6) = +6 for the j-component.' },
        { s: 3, h: TeX`\text{Magnitude and half}`, tex: TeX`|\langle16,6,2\rangle|=\sqrt{256+36+4}=\sqrt{296}=2\sqrt{74},\qquad \text{Area}=\dfrac{2\sqrt{74}}{2}=\sqrt{74}`, why: 'The magnitude is the parallelogram area; dividing by 2 gives the triangle. 296 = 4 × 74, so √296 = 2√74.' },
      ] },
      { sub: 'answer', items: [
        { final: TeX`\text{Area}=\sqrt{74}\approx8.60\ \text{square units}` },
        { mistake: 'Forgetting to divide by 2; using vectors that do not start at the same vertex (for example PQ and PR is fine, but mixing points randomly is not).' },
      ] },
    ] },

  { n: 8, tag: 'Chapter 3 · Part 2', title: 'Vector normal to a plane',
    q: [TeX`\text{Find a vector }\textbf{perpendicular}\text{ to the plane that passes through the points}`, TeX`P(1,2,-3),\ \ Q(2,-1,5)\ \text{ and }\ R(-1,2,2).`],
    idea: 'Two vectors lying in the plane determine it. Their cross product is perpendicular to both of them, so it is perpendicular (normal) to the whole plane.',
    rules: [TeX`\vec a\times\vec b\ \text{ is orthogonal to }\ \vec a\ \text{ and to }\ \vec b`, TeX`\text{Check of perpendicularity: dot product}=0`],
    parts: [
      { items: [
        { s: 1, h: TeX`\text{Two vectors in the plane}`, tex: [TeX`\overrightarrow{PQ}=\langle2-1,\ -1-2,\ 5-(-3)\rangle=\langle1,-3,8\rangle`, TeX`\overrightarrow{PR}=\langle-1-1,\ 2-2,\ 2-(-3)\rangle=\langle-2,0,5\rangle`], why: 'All three points lie in the plane, so the arrows joining them lie in the plane too.' },
        { s: 2, h: TeX`\text{Cross product}`, tex: TeX`\overrightarrow{PQ}\times\overrightarrow{PR}=\big((-3)(5)-(8)(0)\big)\vec i-\big((1)(5)-(8)(-2)\big)\vec j+\big((1)(0)-(-3)(-2)\big)\vec k=-15\vec i-21\vec j-6\vec k`, why: 'j-term: −(5 + 16) = −21;  k-term: 0 − 6 = −6.' },
      ] },
      { items: [
        { s: 3, h: TeX`\text{Check}`, tex: [TeX`\langle-15,-21,-6\rangle\cdot\langle1,-3,8\rangle=-15+63-48=0`, TeX`\langle-15,-21,-6\rangle\cdot\langle-2,0,5\rangle=30+0-30=0\ \ \checkmark`], why: 'A zero dot product confirms the vector is perpendicular to both vectors in the plane.' },
        { final: [TeX`\vec n=\langle-15,-21,-6\rangle`, TeX`\text{(any non-zero multiple, e.g. }\langle5,7,2\rangle\text{, is also correct)}`] },
      ] },
    ] },
];

const BEATS = cqBeats({ title: 'Questions 5 – 8', sub: 'Vector operations · Proofs of vector properties · Area of a triangle · A vector normal to a plane' }, QS);
