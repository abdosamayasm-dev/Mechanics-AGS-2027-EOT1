const QS = [
  { n: 14, tag: 'Chapter 5 · Part 3', title: 'Gradient and directional derivative',
    q: [TeX`\text{If }\ f(x,y,z)=\cos^{-1}x+e^{xy}+3z^2\ \text{ and the unit vector }\ \vec u=\left\langle-\tfrac{1}{\sqrt2},\ 0,\ \tfrac{1}{\sqrt2}\right\rangle,\ \text{ then find:}`,
      TeX`\text{i) the gradient }\ \nabla f\qquad\text{ii) the directional derivative }\ D_{\vec u}f`],
    idea: 'The gradient ∇f collects all the partial derivatives in one vector; it points in the direction of fastest increase of f. The directional derivative of f in the direction of a unit vector u is the rate of change of f in that direction; it equals ∇f · u.',
    rules: [TeX`\nabla f=\langle f_x,f_y,f_z\rangle;\qquad D_{\vec u}f=\nabla f\cdot\vec u=f_x\,a+f_y\,b+f_z\,c\ \ \text{ for }\ \vec u=\langle a,b,c\rangle,\ |\vec u|=1`,
      TeX`\dfrac{d}{dx}\cos^{-1}x=\dfrac{-1}{\sqrt{1-x^2}};\qquad \dfrac{\partial}{\partial x}e^{xy}=ye^{xy},\quad \dfrac{\partial}{\partial y}e^{xy}=xe^{xy}`],
    parts: [
      { items: [
        { part: TeX`\text{i) The gradient}` },
        { s: 1, h: TeX`f_x`, tex: TeX`f_x=\dfrac{-1}{\sqrt{1-x^2}}+ye^{xy}`, why: 'Derivative of cos⁻¹x from the rule; for eˣʸ the chain rule multiplies by ∂/∂x (xy) = y; 3z² is constant.' },
        { s: 2, h: TeX`f_y\ \text{ and }\ f_z`, tex: TeX`f_y=xe^{xy},\qquad f_z=6z`, why: 'Only eˣʸ contains y (inner derivative x); only 3z² contains z.' },
        { s: 3, h: TeX`\text{Write the gradient}`, tex: TeX`\nabla f=\left\langle\dfrac{-1}{\sqrt{1-x^2}}+ye^{xy},\ \ xe^{xy},\ \ 6z\right\rangle`, why: 'The gradient is simply the vector of the three partial derivatives.' },
      ] },
      { items: [
        { part: TeX`\text{ii) The directional derivative}` },
        { s: 4, h: TeX`\text{Check that }\vec u\text{ is a unit vector}`, tex: TeX`|\vec u|=\sqrt{\tfrac12+0+\tfrac12}=1\ \ \checkmark`, why: 'The formula (directional derivative = ∇f · u) is only valid for a unit vector. (If it were not, we would divide by its length first.)' },
        { s: 5, h: TeX`\text{Dot product with }\vec u`, tex: TeX`D_{\vec u}f=\left(\dfrac{-1}{\sqrt{1-x^2}}+ye^{xy}\right)\left(-\dfrac{1}{\sqrt2}\right)+\left(xe^{xy}\right)(0)+(6z)\left(\dfrac{1}{\sqrt2}\right)`, why: 'Multiply each component of the gradient by the matching component of u and add. The middle term vanishes because b = 0.' },
        { s: 6, h: TeX`\text{Simplify}`, tex: TeX`D_{\vec u}f=\dfrac{1}{\sqrt2}\left(\dfrac{1}{\sqrt{1-x^2}}-ye^{xy}+6z\right)`, why: 'Take 1/√2 as a common factor; the minus from −1/√2 changes the signs of the first bracket.' },
      ] },
      { sub: 'answer', items: [
        { final: [TeX`\nabla f=\left\langle\dfrac{-1}{\sqrt{1-x^2}}+ye^{xy},\ xe^{xy},\ 6z\right\rangle`, TeX`D_{\vec u}f=\dfrac{1}{\sqrt2}\left(\dfrac{1}{\sqrt{1-x^2}}-ye^{xy}+6z\right)`] },
        { mistake: 'Forgetting the minus in the derivative of cos⁻¹x; using a vector that is not a unit vector.' },
      ] },
    ] },

  { n: 15, tag: 'Chapter 5 · Part 2', title: 'Clairaut’s theorem',
    q: [TeX`\text{If }\ f(x,y)=x^2\cos\left(\dfrac y2\right),\ \text{ then show that the function } f \text{ satisfies the condition of}`,
      TeX`\textbf{Clairaut's theorem}\ \text{ at the point }\ (2,\pi).\qquad\left[\text{Hint: }\ f_{xy}(a,b)=f_{yx}(a,b)\right]`],
    idea: 'Clairaut’s theorem: if f_xy and f_yx are continuous near (a, b), then f_xy(a, b) = f_yx(a, b): the order of differentiation does not matter. We verify it by computing both mixed partial derivatives and comparing them at the point.',
    rules: [TeX`f_{xy}=(f_x)_y:\ \text{differentiate with respect to } x \text{ first, then } y.\qquad f_{yx}=(f_y)_x:\ y\ \text{first, then}\ x`,
      TeX`\dfrac{d}{dy}\cos\left(\tfrac y2\right)=-\tfrac12\sin\left(\tfrac y2\right),\qquad \dfrac{d}{dy}\sin\left(\tfrac y2\right)=\tfrac12\cos\left(\tfrac y2\right)`],
    parts: [
      { items: [
        { s: 1, h: TeX`\text{First partial derivatives}`, tex: TeX`f_x=2x\cos\left(\dfrac y2\right),\qquad f_y=-\dfrac{x^2}{2}\sin\left(\dfrac y2\right)`, why: 'For fₓ, cos(y/2) is a constant. For f_y, x² is a constant and the chain rule gives the factor ½.' },
        { s: 2, h: TeX`\text{Mixed partial }\ f_{xy}`, tex: TeX`f_{xy}=\dfrac{\partial}{\partial y}\left(2x\cos\dfrac y2\right)=2x\left(-\dfrac12\sin\dfrac y2\right)=-x\sin\left(\dfrac y2\right)`, why: 'Differentiate fₓ with respect to y; 2x is a constant.' },
        { s: 3, h: TeX`\text{Mixed partial }\ f_{yx}`, tex: TeX`f_{yx}=\dfrac{\partial}{\partial x}\left(-\dfrac{x^2}{2}\sin\dfrac y2\right)=-x\sin\left(\dfrac y2\right)`, why: 'Differentiate f_y with respect to x; sin(y/2) is a constant and d/dx (−x²/2) = −x.' },
      ] },
      { items: [
        { s: 4, h: TeX`\text{Evaluate at }(2,\pi)`, tex: TeX`f_{xy}(2,\pi)=-2\sin\dfrac{\pi}{2}=-2,\qquad f_{yx}(2,\pi)=-2\sin\dfrac{\pi}{2}=-2`, why: 'sin(π/2) = 1. Both values agree, so Clairaut’s condition holds at the point.' },
        { final: TeX`f_{xy}(2,\pi)=f_{yx}(2,\pi)=-2` },
      ] },
    ] },

  { n: 16, tag: 'Chapter 5 · Part 2', title: 'Clairaut’s theorem',
    q: [TeX`\text{If }\ f(x,y)=x^2\sin\left(\dfrac y3\right),\ \text{ then show that the function } f \text{ satisfies the condition of}`,
      TeX`\textbf{Clairaut's theorem}\ \text{ at the point }\ \left(2,\tfrac{\pi}{3}\right).\qquad\left[\text{Hint: }\ f_{xy}(a,b)=f_{yx}(a,b)\right]`],
    idea: 'Same as Q15: compute f_xy and f_yx and show they are equal at the point (Clairaut’s theorem).',
    rules: [TeX`\dfrac{d}{dy}\sin\left(\tfrac y3\right)=\tfrac13\cos\left(\tfrac y3\right)`, TeX`\text{At } y=\tfrac{\pi}{3}:\quad \tfrac y3=\tfrac{\pi}{9}\ \text{(radians)},\qquad \cos\tfrac{\pi}{9}\approx0.9397`],
    parts: [
      { items: [
        { s: 1, h: TeX`\text{First partial derivatives}`, tex: TeX`f_x=2x\sin\left(\dfrac y3\right),\qquad f_y=\dfrac{x^2}{3}\cos\left(\dfrac y3\right)`, why: 'Treat the other variable as a constant; the chain rule on sin(y/3) gives 1/3.' },
        { s: 2, h: TeX`\text{Mixed partials}`, tex: TeX`f_{xy}=\dfrac{\partial}{\partial y}\left(2x\sin\dfrac y3\right)=\dfrac{2x}{3}\cos\left(\dfrac y3\right),\qquad f_{yx}=\dfrac{\partial}{\partial x}\left(\dfrac{x^2}{3}\cos\dfrac y3\right)=\dfrac{2x}{3}\cos\left(\dfrac y3\right)`, size: 33, why: 'The two orders give the same expression, as Clairaut’s theorem predicts for smooth functions.' },
        { s: 3, h: TeX`\text{Evaluate at }\left(2,\tfrac{\pi}{3}\right)`, tex: TeX`f_{xy}=f_{yx}=\dfrac{2(2)}{3}\cos\dfrac{\pi}{9}=\dfrac43\cos\dfrac{\pi}{9}\approx\dfrac43(0.9397)\approx1.25`, why: 'Substitute x = 2 and y = π/3; the calculator must be in radian mode.' },
        { final: TeX`f_{xy}\left(2,\tfrac{\pi}{3}\right)=f_{yx}\left(2,\tfrac{\pi}{3}\right)=\tfrac43\cos\tfrac{\pi}{9}\approx1.25` },
      ] },
    ] },

  { n: 17, tag: 'Chapter 5 · Part 3', title: 'Lagrange multipliers',
    q: [TeX`\text{If }\ f(x,y,z)=5xyz\ \text{ subject to the constraint }\ g(x,y,z)=3xz+3yz+3xy=27,`, TeX`\text{then find the }\textbf{critical points}\text{ which satisfy the condition of }\textbf{Lagrange multipliers}.`],
    idea: 'We want the extreme values of f, but only on the surface g = 27 (a constraint). At such a point the level surface of f just touches the constraint surface, so their normal vectors, the gradients, are parallel: ∇f = λ∇g. The number λ is the Lagrange multiplier.',
    rules: [{ txt: 'Solve the system ∇f = λ∇g together with the constraint g = k (here 4 equations, 4 unknowns x, y, z, λ).' },
      { txt: 'Trick for symmetric equations: multiply so that every left-hand side becomes the same (5xyz), then compare right-hand sides.' }],
    parts: [
      { items: [
        { s: 1, h: TeX`\text{Gradients}`, tex: TeX`\nabla f=\langle5yz,\ 5xz,\ 5xy\rangle,\qquad\nabla g=\langle3z+3y,\ 3z+3x,\ 3x+3y\rangle`, why: 'For fₓ treat y, z as constants: ∂/∂x (5xyz) = 5yz. For gₓ: 3xz → 3z, 3yz → 0, 3xy → 3y.' },
        { s: 2, h: TeX`\text{Write the Lagrange system}`, tex: [TeX`5yz=\lambda(3z+3y)\ \ (1),\qquad 5xz=\lambda(3z+3x)\ \ (2),`, TeX`5xy=\lambda(3x+3y)\ \ (3),\qquad 3xz+3yz+3xy=27\ \ (4)`], why: 'Equate matching components of ∇f and λ∇g, and do not forget the constraint itself.' },
      ] },
      { items: [
        { s: 3, h: TeX`\text{Make the left-hand sides equal}`, tex: [TeX`(1)\times x:\quad 5xyz=\lambda(3xz+3xy)\qquad(5)`, TeX`(2)\times y:\quad 5xyz=\lambda(3yz+3xy)\qquad(6)`, TeX`(3)\times z:\quad 5xyz=\lambda(3xz+3yz)\qquad(7)`], size: 32,
          why: 'Now all three equations start with the same quantity 5xyz, so their right-hand sides must be equal.' },
        { s: 4, h: TeX`\text{Compare (5) with (6), and (5) with (7)}`, tex: [TeX`(5)=(6):\quad \lambda(3xz+3xy)=\lambda(3yz+3xy)\ \Rightarrow\ 3xz=3yz\ \Rightarrow\ x=y`, TeX`(5)=(7):\quad \lambda(3xz+3xy)=\lambda(3xz+3yz)\ \Rightarrow\ 3xy=3yz\ \Rightarrow\ x=z`], size: 32,
          why: 'We may cancel λ, z and y because none of them is zero: if λ = 0, then yz = xz = xy = 0 and the constraint would give 0 = 27; similarly, if one variable were 0, the equations force another to be 0, and again 0 = 27.' },
      ] },
      { items: [
        { s: 5, h: TeX`\text{Use the constraint}`, tex: TeX`x=y=z:\quad 3z^2+3z^2+3z^2=27\ \Rightarrow\ 9z^2=27\ \Rightarrow\ z^2=3\ \Rightarrow\ z=\pm\sqrt3`, why: 'Substituting reduces the constraint to one equation in one unknown. Both signs are allowed.' },
        { final: TeX`\text{Critical points: }\ \left(\sqrt3,\sqrt3,\sqrt3\right)\ \text{ and }\ \left(-\sqrt3,-\sqrt3,-\sqrt3\right)` },
        { note: 'The values are f(√3, √3, √3) = 5(√3)³ = 15√3 ≈ 26.0 and f(−√3, −√3, −√3) = −15√3.' },
        { mistake: 'Forgetting the constraint equation; dividing by a variable without checking that it is non-zero; forgetting the negative root.' },
      ] },
    ] },
];

const BEATS = cqBeats({ title: 'Questions 14 – 17', sub: 'The gradient and the directional derivative · Clairaut’s theorem (twice) · Lagrange multipliers' }, QS);
