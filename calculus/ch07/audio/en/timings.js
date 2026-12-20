window.TIMINGS = {
 "intro": {
  "dur": 14.448,
  "marks": {
   "sub": 4.505
  },
  "cues": [
   [
    0.102,
    "Questions twenty-seven to thirty-one, the last part of the summary."
   ],
   [
    4.505,
    "A triple integral in cylindrical coordinates, two iterated integrals, a double integral over a region between two parabolas, and tangents to a polar curve."
   ]
  ]
 },
 "q27": {
  "dur": 54.432,
  "marks": {
   "k1": 19.18,
   "r1": 44.167
  },
  "cues": [
   [
    0.102,
    "Question twenty-seven."
   ],
   [
    2.318,
    "Evaluate the triple integral of x squared plus y squared, times z, where z goes from root x squared plus y squared up to five, y goes from minus root twenty-five minus x squared to plus root twenty-five minus x squared, and x goes from minus five to five."
   ],
   [
    19.18,
    "The main idea: first, read the region."
   ],
   [
    22.617,
    "The bottom surface, z equals root x squared plus y squared, is a cone with its vertex at the origin."
   ],
   [
    29.635,
    "The top is the plane z equals five."
   ],
   [
    32.995,
    "And the shadow on the x y plane is the disk x squared plus y squared less than or equal to twenty-five."
   ],
   [
    39.922,
    "The region is round, so we use cylindrical coordinates."
   ],
   [
    44.167,
    "The rules: x squared plus y squared is r squared, root x squared plus y squared is r, and the volume element d V is r d z d r d theta."
   ]
  ]
 },
 "q27a": {
  "dur": 52.032,
  "marks": {
   "s1": 0.102,
   "s2": 21.081,
   "s3": 32.917
  },
  "cues": [
   [
    0.102,
    "Step one: convert the limits."
   ],
   [
    2.995,
    "The x and y limits describe the full disk of radius five, so r goes from zero to five, and theta from zero to two pi."
   ],
   [
    11.589,
    "And z goes from the cone, z equals r, up to five."
   ],
   [
    16.133,
    "You can see it in the side view: the cone at the bottom, the plane on top."
   ],
   [
    21.081,
    "Step two: convert the integrand."
   ],
   [
    24.167,
    "x squared plus y squared becomes r squared, z stays z, and the Jacobian gives one more r."
   ],
   [
    31.159,
    "So we integrate r cubed z."
   ],
   [
    32.917,
    "Step three: integrate with respect to z."
   ],
   [
    35.456,
    "r cubed is a constant here."
   ],
   [
    38.021,
    "The integral of z is z squared over two, from r to five."
   ],
   [
    42.8,
    "That gives r cubed times twenty-five over two minus r squared over two: twenty-five over two r cubed, minus r to the fifth over two."
   ]
  ]
 },
 "q27b": {
  "dur": 48.36,
  "marks": {
   "s1": 0.102,
   "s2": 33.568
  },
  "cues": [
   [
    0.102,
    "Step four: integrate with respect to r, from zero to five."
   ],
   [
    5.0,
    "We get twenty-five r to the fourth over eight, minus r to the sixth over twelve."
   ],
   [
    10.339,
    "At r equals five, twenty-five times five to the fourth is five squared times five to the fourth, five to the sixth: fifteen thousand six hundred and twenty-five."
   ],
   [
    20.755,
    "So we have fifteen six two five over eight, minus fifteen six two five over twelve."
   ],
   [
    27.018,
    "With the common denominator twenty-four, that's fifteen thousand six hundred and twenty-five over twenty-four."
   ],
   [
    33.568,
    "Step five: integrate with respect to theta."
   ],
   [
    37.175,
    "Nothing depends on theta, so this step simply multiplies by the full angle, two pi."
   ],
   [
    43.294,
    "The result is fifteen thousand six hundred and twenty-five pi over twelve."
   ]
  ]
 },
 "q27c": {
  "dur": 18.912,
  "marks": {
   "s1": 0.102,
   "s2": 7.943
  },
  "cues": [
   [
    0.102,
    "Final answer: fifteen thousand six hundred and twenty-five pi over twelve, about four thousand and ninety point six."
   ],
   [
    7.943,
    "Common mistakes: writing x squared plus y squared as r instead of r squared, forgetting the Jacobian r, and taking z from zero instead of from the cone, z equals r."
   ]
  ]
 },
 "q28": {
  "dur": 41.856,
  "marks": {
   "k1": 10.326,
   "r1": 28.034,
   "r2": 33.542
  },
  "cues": [
   [
    0.102,
    "Question twenty-eight."
   ],
   [
    2.227,
    "Evaluate the integral from zero to two, of the integral from y to three y, of two x y, d x d y."
   ],
   [
    10.326,
    "The main idea: an iterated integral is evaluated from the inside out."
   ],
   [
    15.677,
    "The inner limits, y to three y, depend on y, so the inner integral must be with respect to x, and y is treated as a constant there."
   ],
   [
    24.141,
    "After substituting the limits, only y remains."
   ],
   [
    28.034,
    "The rules: the inner integral first, and the outer variable is a constant inside."
   ],
   [
    33.542,
    "The integral of x is x squared over two."
   ],
   [
    37.044,
    "And when we substitute, it's always the upper limit minus the lower limit."
   ]
  ]
 },
 "q28a": {
  "dur": 55.8,
  "marks": {
   "s1": 0.102,
   "s2": 24.661,
   "s3": 39.727,
   "s4": 42.5
  },
  "cues": [
   [
    0.102,
    "Step one: the inner integral, with respect to x."
   ],
   [
    4.05,
    "Two y is a constant, so the integral of two x y is two y times x squared over two, which is y x squared."
   ],
   [
    12.161,
    "Substitute three y and y: y times nine y squared minus y squared."
   ],
   [
    17.93,
    "Remember, three y all squared is nine y squared."
   ],
   [
    22.174,
    "That gives eight y cubed."
   ],
   [
    24.661,
    "Step two: the outer integral, with respect to y."
   ],
   [
    28.659,
    "The integral of eight y cubed is eight times y to the fourth over four, which is two y to the fourth."
   ],
   [
    35.143,
    "From zero to two: two times sixteen, which is thirty-two."
   ],
   [
    39.727,
    "Final answer: thirty-two."
   ],
   [
    42.5,
    "Common mistakes: writing three y, all squared, as three y squared instead of nine y squared, and integrating in the wrong order."
   ],
   [
    51.146,
    "The inner limits contain y, so the inner variable must be x."
   ]
  ]
 },
 "q29": {
  "dur": 40.8,
  "marks": {
   "k1": 11.237,
   "r1": 27.24,
   "r2": 36.836
  },
  "cues": [
   [
    0.102,
    "Question twenty-nine."
   ],
   [
    2.279,
    "Evaluate the integral from zero to two, of the integral from y to three y, of x squared plus three x y, d x d y."
   ],
   [
    11.237,
    "The main idea: the same structure as question twenty-eight."
   ],
   [
    15.495,
    "Integrate with respect to x first, treating y as a constant."
   ],
   [
    20.052,
    "Substitute x equals three y and x equals y, collect the y cubed terms, then integrate in y."
   ],
   [
    27.24,
    "The rules: the integral of x squared is x cubed over three, and the integral of three x y with respect to x is three y times x squared over two."
   ],
   [
    36.836,
    "Then we collect like terms, using a common denominator."
   ]
  ]
 },
 "q29a": {
  "dur": 61.728,
  "marks": {
   "s1": 0.102,
   "s2": 11.654,
   "s3": 39.062
  },
  "cues": [
   [
    0.102,
    "Step one: the antiderivative with respect to x."
   ],
   [
    2.928,
    "x cubed over three, plus three x squared y over two."
   ],
   [
    7.344,
    "Three y is just a constant multiplier for the second term."
   ],
   [
    11.654,
    "Step two: substitute the limits, x equals three y, then x equals y."
   ],
   [
    17.669,
    "Three y cubed is twenty-seven y cubed, and three y squared is nine y squared."
   ],
   [
    23.789,
    "So the upper limit gives nine y cubed plus twenty-seven over two y cubed."
   ],
   [
    29.245,
    "And from that we subtract the whole lower bracket: one third y cubed plus three halves y cubed."
   ],
   [
    35.651,
    "Every term is now a multiple of y cubed."
   ],
   [
    39.062,
    "Step three: collect the coefficients, with the common denominator six."
   ],
   [
    43.802,
    "Nine plus twenty-seven halves, minus one third, minus three halves, is fifty-four plus eighty-one minus two minus nine, over six."
   ],
   [
    52.956,
    "That's one hundred and twenty-four over six, which is sixty-two thirds."
   ],
   [
    57.695,
    "So the inner integral is sixty-two thirds y cubed."
   ]
  ]
 },
 "q29b": {
  "dur": 29.616,
  "marks": {
   "s1": 0.102,
   "s2": 16.615,
   "s3": 22.513
  },
  "cues": [
   [
    0.102,
    "Step four: the outer integral."
   ],
   [
    2.982,
    "Sixty-two thirds times y to the fourth over four, from zero to two."
   ],
   [
    8.216,
    "Two to the fourth over four is four."
   ],
   [
    11.185,
    "So we get sixty-two thirds times four: two hundred and forty-eight over three."
   ],
   [
    16.615,
    "Final answer: two hundred and forty-eight over three, about eighty-two point six seven."
   ],
   [
    22.513,
    "Common mistake: forgetting the brackets around the lower-limit terms, so only the first term gets the minus sign."
   ]
  ]
 },
 "q30": {
  "dur": 50.952,
  "marks": {
   "k1": 12.721,
   "r1": 30.69,
   "r2": 41.849
  },
  "cues": [
   [
    0.102,
    "Question thirty."
   ],
   [
    1.992,
    "Evaluate the double integral of x plus two y over D, where D is the region bounded by the parabolas y equals two x squared, and y equals four plus x squared."
   ],
   [
    12.721,
    "The main idea: for a double integral over a general region, we first sketch the region, to find which curve is on top, and where the curves meet."
   ],
   [
    21.654,
    "Here, for every x between the intersection points, y runs from the lower parabola to the upper one."
   ],
   [
    28.086,
    "This is called a type one region."
   ],
   [
    30.69,
    "The rule for a type one region: integrate f with respect to y, from g one, the lower curve, up to g two, the upper curve, and then with respect to x, from a to b."
   ],
   [
    41.849,
    "We'll also need the expansion of a plus b all squared, and one more fact: an odd function on an interval from minus a to a integrates to zero."
   ]
  ]
 },
 "q30a": {
  "dur": 42.696,
  "marks": {
   "s1": 0.102
  },
  "cues": [
   [
    0.102,
    "Step one: the intersection points, and the order of the curves."
   ],
   [
    4.688,
    "Setting the curves equal gives where they meet: two x squared equals four plus x squared, so x squared is four, and x is plus or minus two."
   ],
   [
    14.141,
    "The points are minus two, eight, and two, eight."
   ],
   [
    18.112,
    "Then we test one x value between them."
   ],
   [
    21.25,
    "At x equals zero, two x squared is zero, but four plus x squared is four."
   ],
   [
    27.474,
    "So y equals four plus x squared is on top, and two x squared is at the bottom."
   ],
   [
    33.229,
    "You can see the shaded region in the picture."
   ],
   [
    36.25,
    "So x goes from minus two to two, and y goes from two x squared to four plus x squared."
   ]
  ]
 },
 "q30b": {
  "dur": 51.12,
  "marks": {
   "s1": 0.102,
   "s2": 25.703
  },
  "cues": [
   [
    0.102,
    "Step two: the inner integral, with respect to y."
   ],
   [
    4.01,
    "Here x is a constant: the integral of x is x y, and the integral of two y is y squared."
   ],
   [
    10.703,
    "Substitute the upper curve: x times four plus x squared, plus four plus x squared all squared."
   ],
   [
    17.253,
    "Then subtract the lower curve: x times two x squared is two x cubed, and two x squared all squared is four x to the fourth."
   ],
   [
    25.703,
    "Step three: expand and simplify."
   ],
   [
    28.854,
    "Four plus x squared, all squared, is sixteen plus eight x squared plus x to the fourth."
   ],
   [
    35.143,
    "Then combine: x cubed minus two x cubed is minus x cubed, and x to the fourth minus four x to the fourth is minus three x to the fourth."
   ],
   [
    44.336,
    "We get four x minus x cubed, plus sixteen plus eight x squared minus three x to the fourth."
   ]
  ]
 },
 "q30c": {
  "dur": 55.296,
  "marks": {
   "s1": 0.102,
   "s2": 24.844
  },
  "cues": [
   [
    0.102,
    "Step four: use symmetry, then integrate."
   ],
   [
    3.776,
    "Four x minus x cubed is an odd function, so it cancels over the interval from minus two to two."
   ],
   [
    10.339,
    "Its integral is zero."
   ],
   [
    12.708,
    "The remaining part is even, so its integral is twice the integral from zero to two."
   ],
   [
    18.398,
    "Substituting plus and minus two directly, as in the original solution, gives the same result."
   ],
   [
    24.844,
    "Step five: evaluate."
   ],
   [
    27.526,
    "Two times sixteen x plus eight x cubed over three, minus three x to the fifth over five, from zero to two."
   ],
   [
    35.195,
    "That's two times thirty-two, plus sixty-four thirds, minus ninety-six fifths."
   ],
   [
    41.055,
    "With the common denominator fifteen: four hundred and eighty plus three hundred and twenty minus two hundred and eighty-eight, over fifteen, which is five hundred and twelve over fifteen."
   ],
   [
    51.146,
    "Times two: one thousand and twenty-four over fifteen."
   ]
  ]
 },
 "q30d": {
  "dur": 16.872,
  "marks": {
   "s1": 0.102,
   "s2": 6.393
  },
  "cues": [
   [
    0.102,
    "Final answer: one thousand and twenty-four over fifteen, about sixty-eight point two seven."
   ],
   [
    6.393,
    "Common mistakes: putting the lower curve on top, which gives a negative answer, and expanding four plus x squared, all squared, as just sixteen plus x to the fourth."
   ]
  ]
 },
 "q31": {
  "dur": 87.144,
  "marks": {
   "fix": 12.643,
   "k1": 22.044,
   "r1": 54.284,
   "r2": 71.693,
   "r3": 81.12
  },
  "cues": [
   [
    0.102,
    "Question thirty-one."
   ],
   [
    2.175,
    "If r equals two sine theta, find: a, the slope at theta equals pi over six; b, the horizontal tangents; and c, the vertical tangents."
   ],
   [
    12.643,
    "A correction first."
   ],
   [
    14.727,
    "r equals two sine theta is a circle, not a cardioid, and the wording of parts b and c has been corrected."
   ],
   [
    22.044,
    "The main idea: a polar curve, r equals f of theta, can be seen as a parametric curve, with theta as the parameter: x equals r cos theta, and y equals r sine theta."
   ],
   [
    33.477,
    "The slope, d y by d x, is d y by d theta divided by d x by d theta."
   ],
   [
    40.417,
    "A tangent is horizontal when d y by d theta is zero, and d x by d theta is not zero."
   ],
   [
    47.643,
    "It's vertical when d x by d theta is zero, and d y by d theta is not zero."
   ],
   [
    54.284,
    "The derivatives: d y by d theta is d r by d theta times sine theta, plus r cos theta."
   ],
   [
    61.784,
    "That's the product rule on r sine theta."
   ],
   [
    65.065,
    "And d x by d theta is d r by d theta times cos theta, minus r sine theta."
   ],
   [
    71.693,
    "The double-angle identities: two sine theta cos theta is sine two theta, and cos squared theta minus sine squared theta is cos two theta."
   ],
   [
    81.12,
    "And from polar to Cartesian: x equals r cos theta, and y equals r sine theta."
   ]
  ]
 },
 "q31a": {
  "dur": 31.944,
  "marks": {
   "s1": 0.102
  },
  "cues": [
   [
    0.102,
    "First, what is the curve?"
   ],
   [
    2.682,
    "Multiply r equals two sine theta by r: r squared equals two r sine theta."
   ],
   [
    8.763,
    "In Cartesian form, that's x squared plus y squared equals two y, which becomes x squared plus y minus one all squared equals one."
   ],
   [
    17.904,
    "It's a circle with centre zero, one, and radius one."
   ],
   [
    22.396,
    "A circle has horizontal tangents at its top and bottom, and vertical tangents at its left and right ends."
   ],
   [
    28.945,
    "The answers below will match this picture."
   ]
  ]
 },
 "q31b": {
  "dur": 61.536,
  "marks": {
   "s1": 0.102,
   "s2": 4.258,
   "s3": 13.464,
   "s4": 40.117
  },
  "cues": [
   [
    0.102,
    "Part a: the slope at theta equals pi over six."
   ],
   [
    4.258,
    "Step one: find d r by d theta."
   ],
   [
    8.034,
    "r is two sine theta, so d r by d theta is two cos theta."
   ],
   [
    13.464,
    "Step two: substitute into the slope formula."
   ],
   [
    17.253,
    "The numerator is two cos theta sine theta plus two sine theta cos theta, which is four sine theta cos theta, or two sine two theta."
   ],
   [
    26.133,
    "The denominator is two cos squared theta minus two sine squared theta, which is two cos two theta."
   ],
   [
    32.773,
    "So the slope is simply tan two theta."
   ],
   [
    35.99,
    "The double-angle identities make the expression very short."
   ],
   [
    40.117,
    "Step three: evaluate at theta equals pi over six."
   ],
   [
    44.505,
    "Tan of pi over three is root three."
   ],
   [
    47.63,
    "Directly: the numerator is four times root three over two, times one half, which is root three, and the denominator is two times three quarters minus one quarter, which is one."
   ],
   [
    58.984,
    "So the slope is root three."
   ]
  ]
 },
 "q31c": {
  "dur": 58.968,
  "marks": {
   "s1": 0.102,
   "s2": 4.844,
   "s3": 38.112
  },
  "cues": [
   [
    0.102,
    "Part b: horizontal tangents, where the numerator is zero."
   ],
   [
    4.844,
    "Step four: solve d y by d theta equals zero."
   ],
   [
    9.427,
    "Four sine theta cos theta equals zero."
   ],
   [
    12.878,
    "A product is zero when one factor is zero, so sine theta is zero, or cos theta is zero: theta is zero, or pi over two."
   ],
   [
    22.591,
    "The circle is traced once for theta from zero to pi, so these two angles are enough."
   ],
   [
    28.294,
    "And at both angles, the denominator, two cos two theta, is plus or minus two, not zero."
   ],
   [
    35.078,
    "So the tangent really is horizontal."
   ],
   [
    38.112,
    "Step five: convert to points."
   ],
   [
    41.133,
    "The question asks for points, so we change r and theta into x and y."
   ],
   [
    46.615,
    "At theta equals pi over two, r is two, and the point is zero, two."
   ],
   [
    52.37,
    "At theta equals zero, r is zero, and the point is the origin, zero, zero."
   ]
  ]
 },
 "q31d": {
  "dur": 61.8,
  "marks": {
   "s1": 0.102,
   "s2": 4.766,
   "s3": 35.469
  },
  "cues": [
   [
    0.102,
    "Part c: vertical tangents, where the denominator is zero."
   ],
   [
    4.766,
    "Step six: solve d x by d theta equals zero."
   ],
   [
    9.401,
    "Two cos squared theta minus two sine squared theta equals zero."
   ],
   [
    14.518,
    "Dividing by cos squared theta, which is not zero here, changes the equation into tan squared theta equals one."
   ],
   [
    22.214,
    "So tan theta is plus or minus one, and theta is pi over four, or three pi over four."
   ],
   [
    28.776,
    "At these angles, the numerator, two sine two theta, is plus or minus two, not zero."
   ],
   [
    35.469,
    "Step seven: convert to points."
   ],
   [
    38.438,
    "At pi over four, r is root two, and the point is one, one."
   ],
   [
    43.477,
    "At three pi over four, r is root two again, and the point is minus one, one."
   ],
   [
    49.622,
    "The original solution used minus pi over four, which gives r equals minus root two, and the same point, minus one, one."
   ],
   [
    58.112,
    "Using three pi over four avoids a negative r."
   ]
  ]
 },
 "q31e": {
  "dur": 31.152,
  "marks": {
   "s1": 0.102,
   "s2": 20.742
  },
  "cues": [
   [
    0.102,
    "The final answers: a, the slope is root three."
   ],
   [
    4.193,
    "b, horizontal tangents at zero, zero, and zero, two: the bottom and the top of the circle."
   ],
   [
    11.419,
    "c, vertical tangents at one, one, and minus one, one: the right and left ends."
   ],
   [
    17.969,
    "Exactly as the picture shows."
   ],
   [
    20.742,
    "Common mistakes: using d r by d theta alone as the slope, giving the answer as angles instead of points, and forgetting to check that the other derivative is not zero."
   ]
  ]
 },
 "finish": {
  "dur": 8.328,
  "marks": {},
  "cues": [
   [
    0.102,
    "That completes questions twenty-seven to thirty-one, and the whole summary."
   ],
   [
    4.74,
    "Well done, and good luck in your final exam."
   ]
  ]
 }
};
