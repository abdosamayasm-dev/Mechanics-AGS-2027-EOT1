window.TIMINGS = {
 "intro": {
  "dur": 24.432,
  "marks": {
   "sub": 9.531
  },
  "cues": [
   [
    0.102,
    "Welcome to the Calculus Three course summary, with step-by-step explained solutions."
   ],
   [
    5.794,
    "In this chapter we work through questions one to four."
   ],
   [
    9.531,
    "The area inside a polar curve, the arc length of a parametric curve, and then two conic sections: an ellipse and a hyperbola."
   ],
   [
    17.591,
    "For every question you'll hear the main idea, the rules we use, and then each step, with the reason we do it."
   ]
  ]
 },
 "q1": {
  "dur": 61.632,
  "marks": {
   "k1": 9.87,
   "r1": 34.596,
   "r2": 42.344,
   "r3": 50.391,
   "r4": 54.857
  },
  "cues": [
   [
    0.102,
    "Question one."
   ],
   [
    1.901,
    "If r equals cos three theta, find the area enclosed by the curve, where theta goes from pi over four to pi over two."
   ],
   [
    9.87,
    "Here is the main idea."
   ],
   [
    12.175,
    "In polar coordinates, a region is built from thin pizza slices, called sectors, that all start at the origin."
   ],
   [
    19.492,
    "A sector with radius r and a tiny angle d theta has an area of one half r squared d theta."
   ],
   [
    26.185,
    "So if we add up, or integrate, all the slices from theta equals a to theta equals b, we get the area swept out by the curve."
   ],
   [
    34.596,
    "That gives us the polar area formula: A equals one half, times the integral from a to b of r squared d theta."
   ],
   [
    42.344,
    "We'll also need the power-reducing identity: cos squared of a theta equals one half, times one plus cos two a theta."
   ],
   [
    50.391,
    "The integral of cos k theta is sine k theta over k."
   ],
   [
    54.857,
    "And two values: sine of three pi is zero, and sine of three pi over two is minus one."
   ]
  ]
 },
 "q1a": {
  "dur": 55.32,
  "marks": {
   "s1": 1.94,
   "s2": 15.846,
   "s3": 26.602
  },
  "cues": [
   [
    0.102,
    "Let's solve it."
   ],
   [
    1.94,
    "Step one: write the area formula with the limits."
   ],
   [
    5.82,
    "The question gives the interval from pi over four to pi over two, so a, the lower limit, is pi over four, and b, the upper limit, is pi over two."
   ],
   [
    15.846,
    "Step two: substitute r equals cos three theta."
   ],
   [
    20.026,
    "The formula needs r squared, so we square the given r."
   ],
   [
    23.32,
    "r squared is cos squared three theta."
   ],
   [
    26.602,
    "Step three: use the power-reducing identity."
   ],
   [
    30.234,
    "Why?"
   ],
   [
    31.706,
    "Because there is no direct rule to integrate cos squared."
   ],
   [
    35.716,
    "The identity changes the square into a first power of cosine, which we can integrate."
   ],
   [
    41.25,
    "Here a is three, so two a theta is six theta."
   ],
   [
    45.208,
    "Cos squared three theta becomes one half, times one plus cos six theta."
   ],
   [
    50.82,
    "The two halves multiply to give one quarter in front of the integral."
   ]
  ]
 },
 "q1b": {
  "dur": 57.456,
  "marks": {
   "s1": 0.102,
   "s2": 18.086,
   "s3": 41.094
  },
  "cues": [
   [
    0.102,
    "Step four: integrate term by term."
   ],
   [
    3.464,
    "The integral of one is theta."
   ],
   [
    6.107,
    "For cos six theta, we divide by the inner coefficient, six."
   ],
   [
    10.898,
    "That's the reverse of the chain rule: if you differentiate sine six theta over six, you get back cos six theta."
   ],
   [
    18.086,
    "Step five: substitute the limits, upper minus lower."
   ],
   [
    22.37,
    "At the upper limit, six times pi over two is three pi, and sine three pi is zero."
   ],
   [
    28.594,
    "At the lower limit, six times pi over four is three pi over two, and sine of three pi over two is minus one."
   ],
   [
    36.315,
    "So the second bracket becomes pi over four, minus one sixth."
   ],
   [
    41.094,
    "Step six: simplify."
   ],
   [
    43.698,
    "One quarter times pi over four plus one sixth gives pi over sixteen, plus one over twenty-four."
   ],
   [
    50.456,
    "Keep the exact form first, then use the calculator, in radians: about zero point two three eight."
   ]
  ]
 },
 "q1c": {
  "dur": 44.928,
  "marks": {
   "s1": 0.102,
   "s2": 8.971,
   "s3": 34.076
  },
  "cues": [
   [
    0.102,
    "So the final answer: the area is pi over sixteen plus one over twenty-four, which is about zero point two three eight square units."
   ],
   [
    8.971,
    "Here is an interesting point, shown in the picture."
   ],
   [
    12.63,
    "Between pi over four and pi over two, three theta is between three pi over four and three pi over two, so r equals cos three theta is negative."
   ],
   [
    22.487,
    "Those points are drawn in the opposite direction, which is the shaded part of the lower-left petal."
   ],
   [
    28.086,
    "The formula still works, because it uses r squared, and r squared is always positive."
   ],
   [
    34.076,
    "Common mistakes: forgetting the one half in front of the integral, forgetting to divide by six when you integrate cos six theta, and using the calculator in degrees instead of radians."
   ]
  ]
 },
 "q2": {
  "dur": 61.032,
  "marks": {
   "k1": 10.352,
   "r1": 36.094,
   "r2": 46.354,
   "r3": 55.716
  },
  "cues": [
   [
    0.102,
    "Question two."
   ],
   [
    1.914,
    "Find the exact arc length of the curve x equals cos three t, and y equals sine three t, where t goes from zero to pi."
   ],
   [
    10.352,
    "The main idea: arc length is the total distance travelled along the curve."
   ],
   [
    15.326,
    "A very small piece of the curve is almost a straight line, with a horizontal change d x and a vertical change d y."
   ],
   [
    22.969,
    "So by Pythagoras, its length is the square root of d x squared plus d y squared."
   ],
   [
    28.919,
    "Dividing and multiplying by d t gives the parametric formula, and we add all the small pieces with an integral."
   ],
   [
    36.094,
    "So the arc length, L, is the integral from a to b of the square root of d x by d t, squared, plus d y by d t, squared, d t."
   ],
   [
    46.354,
    "We'll use the chain rule: the derivative of cos three t is minus three sine three t, and the derivative of sine three t is three cos three t."
   ],
   [
    55.716,
    "And the Pythagorean identity: sine squared plus cos squared equals one."
   ]
  ]
 },
 "q2a": {
  "dur": 55.824,
  "marks": {
   "s1": 0.102,
   "s2": 21.224,
   "s3": 41.003
  },
  "cues": [
   [
    0.102,
    "Step one: differentiate x and y with respect to t."
   ],
   [
    3.657,
    "d x by d t is minus three sine three t, and d y by d t is three cos three t."
   ],
   [
    10.925,
    "Why?"
   ],
   [
    12.396,
    "The formula needs the rates of change of x and y."
   ],
   [
    16.276,
    "The inner function is three t, so the chain rule multiplies by three."
   ],
   [
    21.224,
    "Step two: square and add."
   ],
   [
    24.062,
    "Squaring removes the negative sign, and we get nine sine squared three t, plus nine cos squared three t."
   ],
   [
    31.536,
    "Take out the common factor nine, and inside the bracket we see sine squared plus cos squared, which is one."
   ],
   [
    38.411,
    "So the total is just nine."
   ],
   [
    41.003,
    "Step three: take the square root and integrate."
   ],
   [
    44.57,
    "The square root of nine is three, a constant."
   ],
   [
    48.086,
    "So the integral is three times the length of the interval, which is three times pi."
   ],
   [
    53.411,
    "L equals three pi."
   ]
  ]
 },
 "q2b": {
  "dur": 37.704,
  "marks": {
   "s1": 0.102,
   "s2": 5.833,
   "s3": 29.206
  },
  "cues": [
   [
    0.102,
    "Final answer: the arc length is three pi, about nine point four two units."
   ],
   [
    5.833,
    "And we can check it."
   ],
   [
    7.76,
    "x squared plus y squared equals one, so the point moves on the unit circle, whose circumference is two pi."
   ],
   [
    14.987,
    "As t goes from zero to pi, the angle three t goes from zero to three pi: one and a half turns."
   ],
   [
    22.305,
    "So the distance is one point five times two pi, which is three pi."
   ],
   [
    27.552,
    "It matches."
   ],
   [
    29.206,
    "Common mistakes: forgetting the factor three from the chain rule, which gives pi instead of three pi, and forgetting to square the derivatives."
   ]
  ]
 },
 "q3": {
  "dur": 68.376,
  "marks": {
   "k1": 14.297,
   "r1": 36.237,
   "r2": 49.453,
   "r3": 57.057
  },
  "cues": [
   [
    0.102,
    "Question three."
   ],
   [
    1.953,
    "Find the center, foci and vertices of the ellipse: four, y plus two, squared, plus twenty-five, x minus three, squared, equals one hundred."
   ],
   [
    12.526,
    "Then sketch it."
   ],
   [
    14.297,
    "The main idea: an ellipse is the set of points whose distances to two fixed points, the foci, add up to a constant."
   ],
   [
    21.745,
    "To read its center, vertices and foci, we must first write the equation in standard form, with one on the right-hand side."
   ],
   [
    29.714,
    "The larger denominator is a squared, and it tells us the direction of the major, or long, axis."
   ],
   [
    36.237,
    "There are two cases."
   ],
   [
    38.372,
    "Case one is horizontal, with a squared under the x term."
   ],
   [
    42.513,
    "Case two is vertical, with a squared under the y term."
   ],
   [
    46.576,
    "In both, a is bigger than b."
   ],
   [
    49.453,
    "For an ellipse, c squared equals a squared minus b squared, where c is the distance from the center to each focus."
   ],
   [
    57.057,
    "And in the vertical case: the vertices are at h, k plus or minus a; the foci at h, k plus or minus c; and the co-vertices at h plus or minus b, k."
   ]
  ]
 },
 "q3a": {
  "dur": 64.488,
  "marks": {
   "s1": 0.102,
   "s2": 23.372,
   "s3": 45.638
  },
  "cues": [
   [
    0.102,
    "Step one: divide both sides by one hundred."
   ],
   [
    3.945,
    "Why?"
   ],
   [
    5.417,
    "Standard form needs one on the right."
   ],
   [
    8.516,
    "Then four over one hundred is one over twenty-five, and twenty-five over one hundred is one quarter."
   ],
   [
    15.182,
    "So we get y plus two, squared, over twenty-five, plus x minus three, squared, over four, equals one."
   ],
   [
    23.372,
    "Step two: decide the direction and find a and b."
   ],
   [
    27.643,
    "The larger denominator, twenty-five, is under the y term, so the major axis is vertical."
   ],
   [
    34.193,
    "That's case two."
   ],
   [
    36.107,
    "a squared is twenty-five, so a is five; b squared is four, so b is two."
   ],
   [
    42.344,
    "Remember, a is always the larger one."
   ],
   [
    45.638,
    "Step three: find c."
   ],
   [
    47.292,
    "c squared is a squared minus b squared: twenty-five minus four, which is twenty-one."
   ],
   [
    53.555,
    "So c is root twenty-one, about four point five eight."
   ],
   [
    57.917,
    "We subtract because, for an ellipse, the foci are inside the curve, so c is smaller than a."
   ]
  ]
 },
 "q3b": {
  "dur": 50.544,
  "marks": {
   "s1": 0.102,
   "s2": 19.219
  },
  "cues": [
   [
    0.102,
    "Step four: read the center."
   ],
   [
    2.839,
    "The center is the point that makes each bracket zero."
   ],
   [
    6.419,
    "Watch the signs: y plus two means y minus minus two, so k is minus two."
   ],
   [
    12.63,
    "And x minus three gives h equals three."
   ],
   [
    16.172,
    "The center is three, minus two."
   ],
   [
    19.219,
    "Step five: the vertices, foci and co-vertices."
   ],
   [
    23.698,
    "The major axis is vertical, so we move up and down from the center."
   ],
   [
    28.346,
    "By a, five units, for the vertices: three, three and three, minus seven."
   ],
   [
    34.466,
    "By c, root twenty-one, for the foci: about three, two point five eight, and three, minus six point five eight."
   ],
   [
    42.656,
    "Then we move left and right by b, two units, for the co-vertices: five, minus two and one, minus two."
   ]
  ]
 },
 "q3c": {
  "dur": 37.44,
  "marks": {
   "s1": 0.102,
   "s2": 13.906,
   "s3": 25.365
  },
  "cues": [
   [
    0.102,
    "Step six: the sketch."
   ],
   [
    2.526,
    "Plot the center, go five units up and down, two units left and right, and join the four points with a smooth oval."
   ],
   [
    10.013,
    "The foci lie on the long axis, inside the ellipse."
   ],
   [
    13.906,
    "Final answer: the center is three, minus two; the vertices are three, three and three, minus seven; and the foci are three, minus two plus or minus root twenty-one."
   ],
   [
    25.365,
    "Common mistakes: not dividing by one hundred first; choosing a from the x term just because it comes first; and using c squared equals a squared plus b squared, which is the hyperbola rule."
   ]
  ]
 },
 "q4": {
  "dur": 62.496,
  "marks": {
   "k1": 16.628,
   "r1": 34.349,
   "r2": 44.01,
   "r3": 48.828
  },
  "cues": [
   [
    0.102,
    "Question four."
   ],
   [
    1.888,
    "The curve x plus three, squared, over thirty-six, minus y minus two, squared, over twenty, equals one, represents a hyperbola."
   ],
   [
    11.354,
    "Find the asymptotes, center, foci and vertices, and sketch it."
   ],
   [
    16.628,
    "The main idea: a hyperbola is the set of points whose distances to two foci have a constant difference."
   ],
   [
    23.307,
    "It has two branches that open away from the center, and they approach two straight lines called asymptotes."
   ],
   [
    29.674,
    "The variable with the positive sign tells us the direction the branches open."
   ],
   [
    34.349,
    "Case one opens left and right: x minus h, squared, over a squared, minus y minus k, squared, over b squared, equals one."
   ],
   [
    44.01,
    "For a hyperbola, c squared equals a squared plus b squared."
   ],
   [
    48.828,
    "And in case one: the vertices are at h plus or minus a, k; the foci at h plus or minus c, k; and the asymptotes are y minus k equals plus or minus b over a, times x minus h."
   ]
  ]
 },
 "q4a": {
  "dur": 60.528,
  "marks": {
   "s1": 0.102,
   "s2": 19.831,
   "s3": 44.896
  },
  "cues": [
   [
    0.102,
    "Step one: identify the case."
   ],
   [
    3.242,
    "The equation is already in standard form, with one on the right."
   ],
   [
    7.669,
    "The positive term contains x, so the hyperbola opens left and right: case one."
   ],
   [
    13.607,
    "Note that for a hyperbola, a squared is under the positive term, even if it is the smaller number."
   ],
   [
    19.831,
    "Step two: find a, b and c."
   ],
   [
    22.461,
    "a squared is thirty-six, so a is six."
   ],
   [
    26.081,
    "b squared is twenty, so b is root twenty, which is two root five."
   ],
   [
    31.172,
    "And c squared is a squared plus b squared: fifty-six, so c is root fifty-six, about seven point four eight."
   ],
   [
    39.232,
    "We add because, for a hyperbola, the foci are outside the vertices, so c is bigger than a."
   ],
   [
    44.896,
    "Step three: the center."
   ],
   [
    47.292,
    "Each bracket is zero at the center."
   ],
   [
    50.169,
    "Note the sign change: x plus three gives h equals minus three, and y minus two gives k equals two."
   ],
   [
    57.357,
    "The center is minus three, two."
   ]
  ]
 },
 "q4b": {
  "dur": 39.864,
  "marks": {
   "s1": 0.102,
   "s2": 18.919
  },
  "cues": [
   [
    0.102,
    "Step four: the asymptotes."
   ],
   [
    2.904,
    "They pass through the center with slopes plus or minus b over a."
   ],
   [
    6.406,
    "Think of rise b and run a in the central box."
   ],
   [
    9.948,
    "b over a is root twenty over six."
   ],
   [
    13.125,
    "We simplify root twenty to two root five, so the slope is root five over three."
   ],
   [
    18.919,
    "Step five: the vertices and foci."
   ],
   [
    22.305,
    "The branches open horizontally, so we move left and right from the center."
   ],
   [
    27.174,
    "Six units for the vertices: three, two and minus nine, two."
   ],
   [
    32.344,
    "Root fifty-six units for the foci: about four point four eight, two and minus ten point four eight, two."
   ]
  ]
 },
 "q4c": {
  "dur": 48.96,
  "marks": {
   "s1": 0.102,
   "s2": 16.979,
   "s3": 37.018
  },
  "cues": [
   [
    0.102,
    "Step six: the sketch."
   ],
   [
    2.526,
    "Draw the two dashed asymptotes through the center, minus three, two."
   ],
   [
    7.37,
    "Mark the vertices, and draw each branch starting at a vertex and bending towards the asymptotes."
   ],
   [
    13.62,
    "The foci are just outside the vertices."
   ],
   [
    16.979,
    "Final answer: the center is minus three, two."
   ],
   [
    21.081,
    "The vertices are three, two and minus nine, two."
   ],
   [
    25.404,
    "The foci are minus three plus or minus root fifty-six, two."
   ],
   [
    30.117,
    "And the asymptotes are y minus two equals plus or minus root five over three, times x plus three."
   ],
   [
    37.018,
    "Common mistakes: using c squared equals a squared minus b squared, which is the ellipse rule; writing the slope as a over b; and forgetting the plus or minus, because there are two asymptotes."
   ]
  ]
 },
 "finish": {
  "dur": 4.608,
  "marks": {},
  "cues": [
   [
    0.102,
    "That completes questions one to four."
   ],
   [
    3.034,
    "Well done."
   ]
  ]
 }
};
