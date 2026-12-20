window.TIMINGS = {
 "intro": {
  "dur": 13.392,
  "marks": {
   "sub": 4.688
  },
  "cues": [
   [
    0.102,
    "Questions nine to thirteen: functions of several variables."
   ],
   [
    4.688,
    "We'll use the two-path test for a limit, find a tangent plane, apply the chain rule, and finish with two questions on implicit differentiation."
   ]
  ]
 },
 "q9": {
  "dur": 69.36,
  "marks": {
   "fix": 11.979,
   "k1": 33.997,
   "r1": 50.703,
   "r2": 59.505
  },
  "cues": [
   [
    0.102,
    "Question nine."
   ],
   [
    1.901,
    "Does the limit, as x and y go to zero, of two x y to the fourth, over x squared plus x y to the fourth plus y to the eighth, exist or not?"
   ],
   [
    11.979,
    "First, a correction."
   ],
   [
    14.271,
    "The original summary printed the numerator as two x to the fourth y."
   ],
   [
    19.349,
    "With that numerator the limit actually exists and equals zero."
   ],
   [
    23.906,
    "The working in the summary, with the value two thirds along x equals y to the fourth, matches the numerator two x y to the fourth, so that's the one we use here."
   ],
   [
    33.997,
    "The main idea: for a limit of a function of two variables to exist, f must approach the same value along every path to the origin."
   ],
   [
    42.422,
    "So to prove that a limit does not exist, it's enough to find two paths with different limits."
   ],
   [
    48.32,
    "This is the two-path test."
   ],
   [
    50.703,
    "If f tends to L one along one path, and L two along another, and L one is not equal to L two, then the limit does not exist."
   ],
   [
    59.505,
    "Useful paths are the axes, the lines y equals m x, and curves like x equals y squared or x equals y to the fourth, chosen to balance the powers."
   ]
  ]
 },
 "q9a": {
  "dur": 43.752,
  "marks": {
   "s1": 0.102,
   "s2": 10.026,
   "s3": 25.456
  },
  "cues": [
   [
    0.102,
    "Step one: try direct substitution."
   ],
   [
    3.451,
    "We get zero over zero."
   ],
   [
    6.068,
    "That's indeterminate, so we must investigate paths."
   ],
   [
    10.026,
    "Step two: path one, the x axis, where y equals zero."
   ],
   [
    15.117,
    "The numerator is zero, while the denominator, x squared, is not zero."
   ],
   [
    20.859,
    "So the function is zero along this path, and it tends to zero."
   ],
   [
    25.456,
    "Step three: path two, the y axis, where x equals zero."
   ],
   [
    30.521,
    "Again the function is zero, so it tends to zero."
   ],
   [
    34.557,
    "The same value."
   ],
   [
    36.432,
    "But careful: two equal values do not prove that the limit exists."
   ],
   [
    41.263,
    "We need a cleverer path."
   ]
  ]
 },
 "q9b": {
  "dur": 65.688,
  "marks": {
   "s1": 0.102,
   "s2": 30.495,
   "s3": 45.885,
   "s4": 51.927
  },
  "cues": [
   [
    0.102,
    "Step four: choose a path that balances the powers: x equals y to the fourth."
   ],
   [
    5.612,
    "Why this path?"
   ],
   [
    7.565,
    "In the denominator, x squared and y to the eighth have the same size when x is about y to the fourth."
   ],
   [
    14.193,
    "Substituting x equals y to the fourth makes every term a multiple of y to the eighth."
   ],
   [
    19.831,
    "The numerator becomes two y to the eighth, and the denominator three y to the eighth."
   ],
   [
    25.221,
    "So y to the eighth cancels, and we get a non-zero constant: two thirds."
   ],
   [
    30.495,
    "Step five: the conclusion."
   ],
   [
    33.216,
    "Along the axes, the function approaches zero."
   ],
   [
    36.758,
    "Along x equals y to the fourth, it approaches two thirds."
   ],
   [
    41.211,
    "Different paths give different values, so the limit does not exist."
   ],
   [
    45.885,
    "Final answer: the limit does not exist, because the paths give zero and two thirds."
   ],
   [
    51.927,
    "Common mistakes: concluding that the limit exists because two straight paths give the same value."
   ],
   [
    58.008,
    "And after substituting a path, the remaining variable must still go to zero, so we cannot keep a y in the answer."
   ]
  ]
 },
 "q10": {
  "dur": 45.312,
  "marks": {
   "k1": 11.003,
   "r1": 26.315,
   "r2": 38.555
  },
  "cues": [
   [
    0.102,
    "Question ten."
   ],
   [
    1.927,
    "Find the tangent plane to the elliptic paraboloid z equals five x squared plus two y squared, at the point one, minus one, seven."
   ],
   [
    11.003,
    "The main idea: near a point, a smooth surface looks almost flat."
   ],
   [
    15.977,
    "The tangent plane is that flat plane."
   ],
   [
    19.076,
    "Its tilt in the x direction is the slope f x, and its tilt in the y direction is the slope f y, at the point."
   ],
   [
    26.315,
    "The tangent plane formula: z minus z nought equals f x times, x minus x nought, plus f y times, y minus y nought, with both partial derivatives evaluated at the point."
   ],
   [
    38.555,
    "And a partial derivative means: differentiate with respect to one variable, treating the other as a constant."
   ]
  ]
 },
 "q10a": {
  "dur": 40.104,
  "marks": {
   "s1": 0.102,
   "s2": 16.992,
   "s3": 27.604
  },
  "cues": [
   [
    0.102,
    "Step one: check that the point is on the surface."
   ],
   [
    3.763,
    "Five times one squared plus two times minus one squared is five plus two, which is seven."
   ],
   [
    10.0,
    "That matches z nought."
   ],
   [
    12.214,
    "We check this because the tangent plane must touch the surface at the given point."
   ],
   [
    16.992,
    "Step two: the partial derivatives."
   ],
   [
    20.117,
    "f x is ten x, because two y squared is a constant with respect to x."
   ],
   [
    25.469,
    "Similarly, f y is four y."
   ],
   [
    27.604,
    "Step three: evaluate at one, minus one."
   ],
   [
    31.393,
    "f x is ten and f y is minus four."
   ],
   [
    35.013,
    "These numbers are the slopes of the surface at the point, in the x and y directions."
   ]
  ]
 },
 "q10b": {
  "dur": 44.496,
  "marks": {
   "s1": 0.102,
   "s2": 26.094,
   "s3": 35.182
  },
  "cues": [
   [
    0.102,
    "Step four: substitute into the formula and simplify."
   ],
   [
    4.401,
    "z minus seven equals ten, x minus one, minus four, y minus minus one."
   ],
   [
    10.729,
    "Notice that y minus minus one is y plus one."
   ],
   [
    14.753,
    "Expanding gives ten x minus ten, minus four y minus four."
   ],
   [
    19.688,
    "Adding seven to both sides gives the plane in the form z equals ten x minus four y minus seven."
   ],
   [
    26.094,
    "Final answer: z equals ten x minus four y minus seven; or, equivalently, ten x minus four y minus z equals seven."
   ],
   [
    35.182,
    "Common mistakes: writing y minus one instead of y plus one, and using f y equals four y without substituting y equals minus one."
   ]
  ]
 },
 "q11": {
  "dur": 61.56,
  "marks": {
   "k1": 16.992,
   "r1": 36.979,
   "r2": 50.911
  },
  "cues": [
   [
    0.102,
    "Question eleven."
   ],
   [
    1.992,
    "w equals x cubed plus two y cubed plus three x z squared, where x equals four s t, y equals three s t squared, and z equals s t."
   ],
   [
    11.758,
    "Find the partial derivative of w with respect to t, when t equals one."
   ],
   [
    16.992,
    "The main idea: w depends on x, y and z, and each of them depends on s and t."
   ],
   [
    23.542,
    "When t changes, w changes through x, y and z."
   ],
   [
    28.385,
    "The chain rule adds up the three routes: the effect of x on w, times the effect of t on x; plus the same for y, and for z."
   ],
   [
    36.979,
    "So, d w by d t is: d w by d x times d x by d t, plus d w by d y times d y by d t, plus d w by d z times d z by d t."
   ],
   [
    50.911,
    "We use the curly d, because w depends on two variables, s and t."
   ],
   [
    56.68,
    "When we differentiate with respect to t, s is treated as a constant."
   ]
  ]
 },
 "q11a": {
  "dur": 49.872,
  "marks": {
   "s1": 0.102,
   "s2": 19.284,
   "s3": 35.117
  },
  "cues": [
   [
    0.102,
    "Step one: the partial derivatives of w."
   ],
   [
    3.633,
    "With respect to x: x cubed gives three x squared, and three x z squared gives three z squared, since z is constant."
   ],
   [
    12.096,
    "With respect to y: six y squared."
   ],
   [
    15.508,
    "With respect to z: three x z squared gives six x z."
   ],
   [
    19.284,
    "Step two: the derivatives of x, y and z with respect to t."
   ],
   [
    23.438,
    "s is a constant here."
   ],
   [
    25.703,
    "So d x by d t is four s; d y by d t is three s times two t, which is six s t; and d z by d t is s."
   ],
   [
    35.117,
    "Step three: build the chain rule."
   ],
   [
    38.034,
    "Each product is one route from t to w: three x squared plus three z squared, times four s; plus six y squared times six s t; plus six x z times s."
   ]
  ]
 },
 "q11b": {
  "dur": 49.752,
  "marks": {
   "s1": 0.102,
   "s2": 16.393
  },
  "cues": [
   [
    0.102,
    "Step four: find x, y and z when t equals one."
   ],
   [
    5.052,
    "The answer must be in terms of s only, so we replace x, y, z, and t, by their values at t equals one."
   ],
   [
    13.164,
    "x is four s, y is three s, and z is s."
   ],
   [
    16.393,
    "Step five: substitute and simplify."
   ],
   [
    19.857,
    "Square carefully: four s, squared, is sixteen s squared, and three s, squared, is nine s squared."
   ],
   [
    27.878,
    "The first route gives fifty-one s squared times four s: two hundred and four s cubed."
   ],
   [
    33.88,
    "The second: six times nine s squared times six s: three hundred and twenty-four s cubed."
   ],
   [
    40.365,
    "The third: six times four s times s times s: twenty-four s cubed."
   ],
   [
    46.094,
    "Adding: five hundred and fifty-two s cubed."
   ]
  ]
 },
 "q11c": {
  "dur": 31.92,
  "marks": {
   "s1": 0.102,
   "s2": 7.969
  },
  "cues": [
   [
    0.102,
    "Final answer: at t equals one, the derivative of w with respect to t is five hundred and fifty-two s cubed."
   ],
   [
    7.969,
    "And we can check it by direct substitution."
   ],
   [
    11.198,
    "Writing w in terms of s and t gives seventy-six s cubed t cubed plus fifty-four s cubed t to the sixth."
   ],
   [
    19.141,
    "Differentiating with respect to t and putting t equals one gives two hundred and twenty-eight s cubed plus three hundred and twenty-four s cubed: five hundred and fifty-two s cubed."
   ],
   [
    30.247,
    "It matches."
   ]
  ]
 },
 "q12": {
  "dur": 53.16,
  "marks": {
   "k1": 13.516,
   "r1": 31.003,
   "r2": 38.125
  },
  "cues": [
   [
    0.102,
    "Question twelve."
   ],
   [
    2.07,
    "If x squared plus z minus x y squared equals six, find d y by d x, d x by d y, and d z by d y, using implicit differentiation."
   ],
   [
    13.516,
    "The main idea: the equation connects x, y and z without solving for one of them."
   ],
   [
    19.479,
    "Implicit differentiation lets us find how one variable changes with another using only the partial derivatives of F."
   ],
   [
    26.823,
    "In each derivative, the third variable is held constant."
   ],
   [
    31.003,
    "First, write the equation as F of x, y, z equals zero, by moving everything to one side."
   ],
   [
    38.125,
    "Then the derivative of the output with respect to the input is minus F of the input, over F of the output."
   ],
   [
    44.44,
    "For example, d z by d y is minus F y over F z, and d y by d x is minus F x over F y."
   ]
  ]
 },
 "q12a": {
  "dur": 36.672,
  "marks": {
   "s1": 0.102,
   "s2": 18.906
  },
  "cues": [
   [
    0.102,
    "Step one: write F equals zero."
   ],
   [
    3.425,
    "F is x squared plus z minus x y squared minus six."
   ],
   [
    8.151,
    "Why?"
   ],
   [
    9.622,
    "The formula, minus F input over F output, comes from differentiating F equals zero with the chain rule, so everything must be on one side."
   ],
   [
    18.906,
    "Step two: the partial derivatives of F."
   ],
   [
    21.276,
    "F x: x squared gives two x, and minus x y squared gives minus y squared."
   ],
   [
    27.435,
    "F y: only minus x y squared contains y, giving minus two x y."
   ],
   [
    32.695,
    "F z: only z contains z, giving one."
   ]
  ]
 },
 "q12b": {
  "dur": 57.312,
  "marks": {
   "s1": 0.102,
   "s2": 21.406,
   "s3": 37.826
  },
  "cues": [
   [
    0.102,
    "Step three: d y by d x."
   ],
   [
    3.672,
    "The output is y and the input is x, so the input's derivative goes on top: minus F x over F y."
   ],
   [
    10.911,
    "That's minus two x minus y squared, over minus two x y."
   ],
   [
    16.198,
    "The two minus signs cancel, giving two x minus y squared, over two x y."
   ],
   [
    21.406,
    "Step four: d x by d y."
   ],
   [
    24.818,
    "Now x is the output: minus F y over F x, which is two x y over two x minus y squared."
   ],
   [
    32.318,
    "Notice it's the reciprocal of d y by d x, because both hold z constant."
   ],
   [
    37.826,
    "Step five: d z by d y."
   ],
   [
    40.273,
    "Output z, input y: minus F y over F z, which is minus, minus two x y over one: two x y."
   ],
   [
    48.021,
    "Check: z equals six minus x squared plus x y squared, so d z by d y is two x y."
   ],
   [
    55.651,
    "It matches."
   ]
  ]
 },
 "q12c": {
  "dur": 20.256,
  "marks": {
   "s1": 0.102,
   "s2": 13.984
  },
  "cues": [
   [
    0.102,
    "Final answers: d y by d x is two x minus y squared, over two x y."
   ],
   [
    5.961,
    "d x by d y is two x y, over two x minus y squared."
   ],
   [
    11.445,
    "And d z by d y is two x y."
   ],
   [
    13.984,
    "Common mistakes: forgetting the minus sign in the formula, and putting the derivatives upside down."
   ]
  ]
 },
 "q13": {
  "dur": 63.24,
  "marks": {
   "fix": 17.135,
   "k1": 25.664,
   "r1": 42.383,
   "r2": 50.664,
   "r3": 59.727
  },
  "cues": [
   [
    0.102,
    "Question thirteen."
   ],
   [
    2.201,
    "If e to the two x, times cos three y, plus the natural log of the absolute value of z y, equals zero, find d y by d x, d x by d y, and d z by d y, using implicit differentiation."
   ],
   [
    17.135,
    "A correction: in the original summary, the last step of d z by d y lost a minus sign."
   ],
   [
    23.607,
    "It's corrected here."
   ],
   [
    25.664,
    "The main idea is the same as question twelve."
   ],
   [
    29.18,
    "The variables are linked by F equals zero, and we use minus F input over F output."
   ],
   [
    35.469,
    "The new skills are differentiating an exponential times a trigonometric function, and the logarithm of a product."
   ],
   [
    42.383,
    "The derivative of e to the two x is two e to the two x, and the derivative of cos three y is minus three sine three y."
   ],
   [
    50.664,
    "The derivative of the log of g is g dash over g."
   ],
   [
    54.714,
    "Also, the log of z y equals the log of z plus the log of y."
   ],
   [
    59.727,
    "And the implicit formulas from question twelve."
   ]
  ]
 },
 "q13a": {
  "dur": 57.072,
  "marks": {
   "s1": 0.102,
   "s2": 15.078,
   "s3": 42.474
  },
  "cues": [
   [
    0.102,
    "Step one: F x."
   ],
   [
    1.443,
    "cos three y is a constant with respect to x, and the chain rule on e to the two x gives the factor two."
   ],
   [
    8.177,
    "The log has no x, so its derivative is zero."
   ],
   [
    12.057,
    "F x is two e to the two x cos three y."
   ],
   [
    15.078,
    "Step two: F y."
   ],
   [
    17.578,
    "Now e to the two x is the constant, and cos three y gives minus three sine three y."
   ],
   [
    23.789,
    "For the log, the inside is z y, and its y derivative is z."
   ],
   [
    28.75,
    "So we get z over z y, which is one over y."
   ],
   [
    33.086,
    "You can also see this by splitting the log of z y into log z plus log y."
   ],
   [
    37.617,
    "F y is minus three e to the two x sine three y, plus one over y."
   ],
   [
    42.474,
    "Step three: F z."
   ],
   [
    44.87,
    "Only the log contains z."
   ],
   [
    47.422,
    "The derivative of the inside, z y, with respect to z is y."
   ],
   [
    52.422,
    "So F z is y over z y, which is one over z."
   ]
  ]
 },
 "q13b": {
  "dur": 51.6,
  "marks": {
   "s1": 0.102,
   "s2": 15.495,
   "s3": 25.052
  },
  "cues": [
   [
    0.102,
    "Step four: d y by d x is minus F x over F y."
   ],
   [
    5.43,
    "We can move the minus sign into the denominator to tidy the answer: two e to the two x cos three y, over three e to the two x sine three y, minus one over y."
   ],
   [
    15.495,
    "Step five: d x by d y is minus F y over F x."
   ],
   [
    20.742,
    "It's the reciprocal of d y by d x, as expected."
   ],
   [
    25.052,
    "Step six: d z by d y is minus F y over F z."
   ],
   [
    29.154,
    "Dividing by one over z is the same as multiplying by z."
   ],
   [
    33.802,
    "So it's minus z, times the bracket."
   ],
   [
    37.096,
    "Distribute the minus z carefully: minus z times minus three e to the two x sine three y is plus three z e to the two x sine three y."
   ],
   [
    46.836,
    "And minus z times one over y is minus z over y."
   ]
  ]
 },
 "q13c": {
  "dur": 20.688,
  "marks": {
   "s1": 0.102,
   "s2": 10.456
  },
  "cues": [
   [
    0.102,
    "Here are the final answers for all three derivatives."
   ],
   [
    3.893,
    "Note in particular that d z by d y is three z e to the two x sine three y, minus z over y."
   ],
   [
    10.456,
    "Common mistakes: losing a minus sign when two negatives meet, and differentiating the log of z y as one over z y, without multiplying by the inner derivative."
   ]
  ]
 },
 "finish": {
  "dur": 4.92,
  "marks": {},
  "cues": [
   [
    0.102,
    "That completes questions nine to thirteen."
   ],
   [
    3.346,
    "Well done."
   ]
  ]
 }
};
