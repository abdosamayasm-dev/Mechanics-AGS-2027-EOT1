window.TIMINGS = {
 "intro": {
  "dur": 9.816,
  "marks": {
   "sub": 2.982
  },
  "cues": [
   [
    0.102,
    "Questions fourteen to seventeen."
   ],
   [
    2.982,
    "The gradient and the directional derivative, Clairaut's theorem twice, and the method of Lagrange multipliers."
   ]
  ]
 },
 "q14": {
  "dur": 69.408,
  "marks": {
   "k1": 19.831,
   "r1": 37.852,
   "r2": 51.992
  },
  "cues": [
   [
    0.102,
    "Question fourteen."
   ],
   [
    2.227,
    "f of x, y, z equals inverse cos of x, plus e to the x y, plus three z squared."
   ],
   [
    9.232,
    "And u is the unit vector minus one over root two, zero, one over root two."
   ],
   [
    15.3,
    "Find the gradient, and the directional derivative in the direction of u."
   ],
   [
    19.831,
    "The main idea: the gradient, written with the nabla symbol, collects all the partial derivatives in one vector."
   ],
   [
    26.719,
    "It points in the direction of fastest increase of f."
   ],
   [
    30.482,
    "The directional derivative is the rate of change of f in the direction of a unit vector u, and it equals the gradient dot u."
   ],
   [
    37.852,
    "So the gradient is f x, f y, f z."
   ],
   [
    41.953,
    "And the directional derivative is f x times a, plus f y times b, plus f z times c, where u is a, b, c, with length one."
   ],
   [
    51.992,
    "We'll also need two derivatives."
   ],
   [
    54.792,
    "The derivative of inverse cos x is minus one over the square root of one minus x squared."
   ],
   [
    60.846,
    "And the partial derivatives of e to the x y are y e to the x y with respect to x, and x e to the x y with respect to y."
   ]
  ]
 },
 "q14a": {
  "dur": 43.128,
  "marks": {
   "s1": 0.102,
   "s2": 2.643,
   "s3": 21.836,
   "s4": 36.068
  },
  "cues": [
   [
    0.102,
    "Part one: the gradient."
   ],
   [
    2.643,
    "Step one: f x."
   ],
   [
    5.039,
    "The derivative of inverse cos x comes from the rule: minus one over root one minus x squared."
   ],
   [
    11.654,
    "For e to the x y, the chain rule multiplies by the derivative of x y with respect to x, which is y."
   ],
   [
    18.633,
    "And three z squared is a constant here."
   ],
   [
    21.836,
    "Step two: f y and f z."
   ],
   [
    24.87,
    "Only e to the x y contains y, with inner derivative x, so f y is x e to the x y."
   ],
   [
    31.979,
    "Only three z squared contains z, so f z is six z."
   ],
   [
    36.068,
    "Step three: write the gradient."
   ],
   [
    38.802,
    "The gradient is simply the vector of the three partial derivatives."
   ]
  ]
 },
 "q14b": {
  "dur": 55.008,
  "marks": {
   "s1": 0.102,
   "s2": 3.242,
   "s3": 22.031,
   "s4": 34.154
  },
  "cues": [
   [
    0.102,
    "Part two: the directional derivative."
   ],
   [
    3.242,
    "Step four: check that u is a unit vector."
   ],
   [
    7.005,
    "Its length is the square root of a half, plus zero, plus a half: one."
   ],
   [
    12.422,
    "We check this because the formula, gradient dot u, is only valid for a unit vector."
   ],
   [
    18.216,
    "If it were not, we would divide by its length first."
   ],
   [
    22.031,
    "Step five: the dot product with u."
   ],
   [
    24.232,
    "Multiply each component of the gradient by the matching component of u, and add."
   ],
   [
    29.479,
    "The middle term vanishes, because the middle component of u is zero."
   ],
   [
    34.154,
    "Step six: simplify."
   ],
   [
    36.758,
    "Take one over root two as a common factor."
   ],
   [
    40.286,
    "The minus sign from minus one over root two changes the signs inside the first bracket."
   ],
   [
    46.25,
    "So we get one over root two, times: one over root one minus x squared, minus y e to the x y, plus six z."
   ]
  ]
 },
 "q14c": {
  "dur": 12.96,
  "marks": {
   "s1": 0.102,
   "s2": 5.3
  },
  "cues": [
   [
    0.102,
    "Here are the final answers: the gradient vector, and the directional derivative."
   ],
   [
    5.3,
    "Common mistakes: forgetting the minus sign in the derivative of inverse cos x, and using a vector that is not a unit vector."
   ]
  ]
 },
 "q15": {
  "dur": 52.44,
  "marks": {
   "k1": 16.211,
   "r1": 35.521,
   "r2": 42.565
  },
  "cues": [
   [
    0.102,
    "Question fifteen."
   ],
   [
    2.148,
    "f of x, y equals x squared cos of y over two."
   ],
   [
    6.51,
    "Show that f satisfies the condition of Clairaut's theorem at the point two, pi."
   ],
   [
    11.875,
    "The hint: f x y equals f y x at the point."
   ],
   [
    16.211,
    "The main idea."
   ],
   [
    18.125,
    "Clairaut's theorem says: if the mixed partial derivatives f x y and f y x are continuous near a point, then they are equal there."
   ],
   [
    26.497,
    "The order of differentiation does not matter."
   ],
   [
    29.74,
    "We verify it by computing both mixed partial derivatives, and comparing them at the point."
   ],
   [
    35.521,
    "f x y means: differentiate with respect to x first, then y."
   ],
   [
    39.779,
    "f y x means: y first, then x."
   ],
   [
    42.565,
    "And we need these two derivatives: cos of y over two gives minus a half sine of y over two; and sine of y over two gives a half cos of y over two."
   ]
  ]
 },
 "q15a": {
  "dur": 50.712,
  "marks": {
   "s1": 0.102,
   "s2": 19.922,
   "s3": 34.102
  },
  "cues": [
   [
    0.102,
    "Step one: the first partial derivatives."
   ],
   [
    3.555,
    "For f x, cos of y over two is a constant, so f x is two x cos of y over two."
   ],
   [
    10.195,
    "For f y, x squared is a constant, and the chain rule gives the factor one half: f y is minus x squared over two, sine of y over two."
   ],
   [
    19.922,
    "Step two: the mixed partial f x y."
   ],
   [
    22.513,
    "Differentiate f x with respect to y."
   ],
   [
    25.911,
    "Two x is a constant, so we get two x times minus a half sine of y over two, which is minus x sine of y over two."
   ],
   [
    34.102,
    "Step three: the mixed partial f y x."
   ],
   [
    36.628,
    "Differentiate f y with respect to x."
   ],
   [
    39.987,
    "Now sine of y over two is the constant, and the derivative of minus x squared over two is minus x."
   ],
   [
    46.914,
    "So again, minus x sine of y over two."
   ]
  ]
 },
 "q15b": {
  "dur": 23.592,
  "marks": {
   "s1": 0.102,
   "s2": 16.302
  },
  "cues": [
   [
    0.102,
    "Step four: evaluate at two, pi."
   ],
   [
    3.75,
    "Sine of pi over two is one."
   ],
   [
    6.589,
    "So both mixed partials equal minus two times one, which is minus two."
   ],
   [
    11.81,
    "Both values agree, so Clairaut's condition holds at the point."
   ],
   [
    16.302,
    "Final answer: f x y at two, pi equals f y x at two, pi, equals minus two."
   ]
  ]
 },
 "q16": {
  "dur": 34.2,
  "marks": {
   "k1": 12.279,
   "r1": 19.674,
   "r2": 24.805
  },
  "cues": [
   [
    0.102,
    "Question sixteen."
   ],
   [
    2.135,
    "f of x, y equals x squared sine of y over three."
   ],
   [
    6.536,
    "Show that f satisfies the condition of Clairaut's theorem at the point two, pi over three."
   ],
   [
    12.279,
    "The idea is the same as question fifteen: compute f x y and f y x, and show they are equal at the point."
   ],
   [
    19.674,
    "The derivative of sine of y over three is one third cos of y over three."
   ],
   [
    24.805,
    "And at y equals pi over three, y over three is pi over nine radians, and cos of pi over nine is about zero point nine three nine seven."
   ]
  ]
 },
 "q16a": {
  "dur": 60.528,
  "marks": {
   "s1": 0.102,
   "s2": 16.055,
   "s3": 38.073,
   "s4": 53.503
  },
  "cues": [
   [
    0.102,
    "Step one: the first partial derivatives."
   ],
   [
    3.555,
    "Treat the other variable as a constant."
   ],
   [
    6.51,
    "f x is two x sine of y over three."
   ],
   [
    10.078,
    "For f y, the chain rule gives a third: x squared over three, cos of y over three."
   ],
   [
    16.055,
    "Step two: the mixed partials."
   ],
   [
    18.958,
    "Differentiating f x with respect to y gives two x over three, cos of y over three."
   ],
   [
    25.078,
    "Differentiating f y with respect to x gives the same: two x over three, cos of y over three."
   ],
   [
    31.979,
    "The two orders give the same expression, just as Clairaut's theorem predicts for smooth functions."
   ],
   [
    38.073,
    "Step three: evaluate at two, pi over three."
   ],
   [
    42.135,
    "Substitute x equals two and y equals pi over three: four thirds cos of pi over nine."
   ],
   [
    48.62,
    "With the calculator in radian mode, that's about one point two five."
   ],
   [
    53.503,
    "Final answer: both mixed partials equal four thirds cos pi over nine, about one point two five."
   ]
  ]
 },
 "q17": {
  "dur": 62.88,
  "marks": {
   "k1": 17.174,
   "r1": 41.615,
   "r2": 52.93
  },
  "cues": [
   [
    0.102,
    "Question seventeen."
   ],
   [
    2.279,
    "f of x, y, z equals five x y z, subject to the constraint three x z plus three y z plus three x y equals twenty-seven."
   ],
   [
    12.018,
    "Find the critical points which satisfy the condition of Lagrange multipliers."
   ],
   [
    17.174,
    "The main idea: we want the extreme values of f, but only on the surface g equals twenty-seven."
   ],
   [
    23.802,
    "That's the constraint."
   ],
   [
    25.885,
    "At such a point, the level surface of f just touches the constraint surface, so their normal vectors, the gradients, are parallel."
   ],
   [
    33.971,
    "The gradient of f equals lambda times the gradient of g."
   ],
   [
    38.216,
    "The number lambda is the Lagrange multiplier."
   ],
   [
    41.615,
    "So we solve the system: gradient f equals lambda gradient g, together with the constraint."
   ],
   [
    47.8,
    "Here that's four equations in four unknowns: x, y, z and lambda."
   ],
   [
    52.93,
    "And a useful trick for symmetric equations: multiply so that every left-hand side becomes the same, five x y z, then compare the right-hand sides."
   ]
  ]
 },
 "q17a": {
  "dur": 44.616,
  "marks": {
   "s1": 0.102,
   "s2": 29.31
  },
  "cues": [
   [
    0.102,
    "Step one: the gradients."
   ],
   [
    2.786,
    "For f x, treat y and z as constants: the derivative of five x y z with respect to x is five y z."
   ],
   [
    10.99,
    "Similarly, five x z and five x y."
   ],
   [
    14.831,
    "For g x: three x z gives three z, three y z gives zero, and three x y gives three y."
   ],
   [
    22.956,
    "So the gradient of g is three z plus three y, three z plus three x, three x plus three y."
   ],
   [
    29.31,
    "Step two: write the Lagrange system."
   ],
   [
    32.474,
    "Equate matching components of gradient f and lambda gradient g."
   ],
   [
    37.07,
    "That gives equations one, two and three."
   ],
   [
    40.638,
    "And don't forget the constraint itself: equation four."
   ]
  ]
 },
 "q17b": {
  "dur": 59.064,
  "marks": {
   "s1": 0.102,
   "s2": 17.396
  },
  "cues": [
   [
    0.102,
    "Step three: make the left-hand sides equal."
   ],
   [
    3.672,
    "Multiply equation one by x, equation two by y, and equation three by z."
   ],
   [
    9.766,
    "Now all three equations start with the same quantity, five x y z, so their right-hand sides must be equal."
   ],
   [
    17.396,
    "Step four: compare."
   ],
   [
    19.779,
    "Setting five equal to six, the three x y terms cancel, leaving three x z equals three y z, so x equals y."
   ],
   [
    27.513,
    "Setting five equal to seven, the three x z terms cancel, leaving three x y equals three y z, so x equals z."
   ],
   [
    36.263,
    "Why may we cancel lambda, z and y?"
   ],
   [
    40.104,
    "Because none of them is zero."
   ],
   [
    42.448,
    "If lambda were zero, then y z, x z and x y would all be zero, and the constraint would give zero equals twenty-seven."
   ],
   [
    51.211,
    "Similarly, if one variable were zero, the equations force another to be zero, and again zero equals twenty-seven."
   ]
  ]
 },
 "q17c": {
  "dur": 47.112,
  "marks": {
   "s1": 0.102,
   "s2": 22.565,
   "s3": 31.484,
   "s4": 38.346
  },
  "cues": [
   [
    0.102,
    "Step five: use the constraint."
   ],
   [
    3.112,
    "With x equals y equals z, the constraint becomes three z squared, three times: nine z squared equals twenty-seven."
   ],
   [
    11.497,
    "So z squared is three, and z is plus or minus root three."
   ],
   [
    16.198,
    "Substituting reduces the constraint to one equation in one unknown, and both signs are allowed."
   ],
   [
    22.565,
    "Final answer: the critical points are root three, root three, root three; and minus root three, minus root three, minus root three."
   ],
   [
    31.484,
    "Note: the values of f there are fifteen root three, about twenty-six, and minus fifteen root three."
   ],
   [
    38.346,
    "Common mistakes: forgetting the constraint equation; dividing by a variable without checking that it's non-zero; and forgetting the negative root."
   ]
  ]
 },
 "finish": {
  "dur": 5.136,
  "marks": {},
  "cues": [
   [
    0.102,
    "That completes questions fourteen to seventeen."
   ],
   [
    3.568,
    "Well done."
   ]
  ]
 }
};
