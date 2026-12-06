window.TIMINGS = {
 "intro": {
  "dur": 15.336,
  "marks": {
   "sub": 7.889
  },
  "cues": [
   [
    0.1,
    "Section eight point three: modelling with the geometric distribution."
   ],
   [
    4.711,
    "Questions thirty-seven to thirty-nine."
   ],
   [
    7.889,
    "Here you decide whether a situation is geometric or binomial, and you meet a game where two players take turns."
   ]
  ]
 },
 "q37": {
  "dur": 31.536,
  "marks": {
   "k1": 5.662,
   "k2": 15.297,
   "k3": 25.896
  },
  "cues": [
   [
    0.1,
    "Question thirty-seven asks you to decide whether each situation is geometric."
   ],
   [
    5.662,
    "Use the four conditions every time: independent trials, two outcomes, a constant probability p, and repeating until the first success."
   ],
   [
    15.297,
    "The two classic ways it fails: the probability changes, for example when we take things without replacement, or the number of trials is fixed, which makes it binomial."
   ],
   [
    25.896,
    "If it is geometric, give p: the probability of success on one trial."
   ]
  ]
 },
 "t37": {
  "dur": 4.824,
  "marks": {},
  "cues": [
   [
    0.1,
    "Your turn."
   ],
   [
    1.717,
    "Decide for each part, then check."
   ]
  ]
 },
 "s37ab": {
  "dur": 37.08,
  "marks": {
   "s1": 2.224,
   "s2": 13.045,
   "s3": 16.704,
   "s4": 31.86
  },
  "cues": [
   [
    0.1,
    "Parts a and b."
   ],
   [
    2.224,
    "In part a, the die is thrown until a one appears."
   ],
   [
    6.3,
    "The throws are independent, the probability of a one is a sixth every time, and we stop at the first one."
   ],
   [
    13.045,
    "So yes: X follows Geo of one sixth."
   ],
   [
    16.704,
    "In part b, the balls are taken without replacement."
   ],
   [
    20.779,
    "The first time, the probability of blue is twenty-five out of seventy-five."
   ],
   [
    26.196,
    "But after that, there are only seventy-four balls left, so the probability changes."
   ],
   [
    31.86,
    "So no, it's not geometric: the probability is not constant."
   ]
  ]
 },
 "s37cd": {
  "dur": 36.432,
  "marks": {
   "s1": 2.381,
   "s2": 14.021,
   "s3": 18.006,
   "s4": 28.579
  },
  "cues": [
   [
    0.1,
    "Parts c and d."
   ],
   [
    2.381,
    "In part c, one trial is a throw of both dice, and a success is a double one."
   ],
   [
    8.409,
    "That's one sixth times one sixth: one thirty-sixth, the same on every throw."
   ],
   [
    14.021,
    "So yes: X follows Geo of one thirty-sixth."
   ],
   [
    18.006,
    "In part d, the die is thrown ten times, a fixed number of trials, and we count how many ones we get."
   ],
   [
    25.428,
    "We're not waiting for a first success."
   ],
   [
    28.579,
    "So no: this is binomial, B of ten and one sixth."
   ],
   [
    33.344,
    "The words thrown ten times are the clue."
   ]
  ]
 },
 "q38": {
  "dur": 43.848,
  "marks": {
   "k1": 6.977,
   "k2": 15.636,
   "k3": 25.675,
   "k4": 31.365,
   "k5": 38.995
  },
  "cues": [
   [
    0.1,
    "Question thirty-eight mixes the binomial and the geometric, which is exactly why it's a good exam question."
   ],
   [
    6.977,
    "Aisha scores with probability zero point seven, so she misses with probability zero point three, and the shots are independent."
   ],
   [
    15.636,
    "In part a, she takes eight shots."
   ],
   [
    18.865,
    "That's a fixed number, and we count the scores, so it's binomial: B of eight and zero point seven."
   ],
   [
    25.675,
    "In part b, she shoots until she misses."
   ],
   [
    29.23,
    "That's geometric."
   ],
   [
    31.365,
    "But be careful: now the event we're waiting for is a miss, so p is zero point three, not zero point seven."
   ],
   [
    38.995,
    "And part c asks for the expected number of shots: one over p."
   ]
  ]
 },
 "t38": {
  "dur": 5.904,
  "marks": {},
  "cues": [
   [
    0.1,
    "Your turn."
   ],
   [
    1.717,
    "Decide binomial or geometric for each part first."
   ]
  ]
 },
 "s38a": {
  "dur": 33.264,
  "marks": {
   "s1": 1.691,
   "s2": 14.126,
   "s3": 26.508,
   "s4": 29.152
  },
  "cues": [
   [
    0.1,
    "Part a."
   ],
   [
    1.691,
    "There's a fixed number of shots, eight, and we count the scores."
   ],
   [
    6.04,
    "So the number of scores, S, follows B of eight and zero point seven."
   ],
   [
    11.248,
    "This part is not geometric."
   ],
   [
    14.126,
    "Use the binomial formula: eight choose six, times zero point seven to the sixth, times zero point three squared."
   ],
   [
    22.407,
    "Eight choose six counts the ways to pick which six shots score."
   ],
   [
    26.508,
    "Eight choose six is twenty-eight."
   ],
   [
    29.152,
    "So the probability is zero point two nine six."
   ]
  ]
 },
 "s38bc": {
  "dur": 41.76,
  "marks": {
   "s1": 2.394,
   "s2": 13.071,
   "s3": 23.344,
   "s4": 34.347
  },
  "cues": [
   [
    0.1,
    "Parts b and c."
   ],
   [
    2.394,
    "Now Aisha shoots until her first miss, so a miss is the success we're waiting for."
   ],
   [
    8.318,
    "p is zero point three, and q is zero point seven."
   ],
   [
    13.071,
    "M is the number of shots up to and including the first miss, so M follows Geo of zero point three."
   ],
   [
    19.529,
    "M equals five means four scores, then a miss."
   ],
   [
    23.344,
    "So it's zero point seven to the fourth, times zero point three: zero point zero seven two zero."
   ],
   [
    30.623,
    "Keep the final zero for three significant figures."
   ],
   [
    34.347,
    "For part c, the mean is one over zero point three: ten thirds, or three point three three shots."
   ]
  ]
 },
 "q39": {
  "dur": 35.712,
  "marks": {
   "k1": 4.816,
   "k2": 13.032,
   "k3": 19.633,
   "k4": 27.524
  },
  "cues": [
   [
    0.1,
    "Question thirty-nine is a game with turns, and it has a clever trick."
   ],
   [
    4.816,
    "Omar and Bilal share one die."
   ],
   [
    7.758,
    "Omar throws first, then Bilal, then Omar again, and so on."
   ],
   [
    13.032,
    "On every throw, the chance of a six is one sixth, and the chance of no six is five sixths."
   ],
   [
    19.633,
    "The trick: number the throws of the whole game."
   ],
   [
    22.863,
    "The number of throws until the first six follows Geo of one sixth."
   ],
   [
    27.524,
    "Omar makes throws one, three, five, and so on."
   ],
   [
    32.042,
    "Bilal makes throws two, four, six."
   ]
  ]
 },
 "t39": {
  "dur": 4.776,
  "marks": {},
  "cues": [
   [
    0.1,
    "Your turn."
   ],
   [
    1.717,
    "Number the throws of the whole game first."
   ]
  ]
 },
 "s39a": {
  "dur": 28.776,
  "marks": {
   "s1": 0.634,
   "s2": 5.857,
   "s3": 14.321,
   "s4": 22.146
  },
  "cues": [
   [
    0.1,
    "Part a."
   ],
   [
    0.634,
    "Omar throws first, so Bilal's first throw is throw number two of the game."
   ],
   [
    5.857,
    "For Bilal to win then, Omar must not throw a six on throw one, because then the game would end, and Bilal must throw a six on throw two."
   ],
   [
    14.321,
    "So we multiply: five sixths times one sixth."
   ],
   [
    18.579,
    "That's the probability that the game ends on throw two."
   ],
   [
    22.146,
    "The answer is five thirty-sixths."
   ],
   [
    25.245,
    "An exact fraction is a perfect answer here."
   ]
  ]
 },
 "s39b": {
  "dur": 33.072,
  "marks": {
   "s1": 0.816,
   "s2": 7.224,
   "s3": 11.235,
   "s4": 20.636,
   "s5": 28.878
  },
  "cues": [
   [
    0.1,
    "Part b."
   ],
   [
    0.816,
    "Number every throw of the game."
   ],
   [
    3.24,
    "Omar throws on throws one, three and five."
   ],
   [
    7.224,
    "So Omar's third throw is throw number five of the game."
   ],
   [
    11.235,
    "For him to win then, nobody can throw a six on throws one to four, and Omar throws a six on throw five: four failures, then a success."
   ],
   [
    20.636,
    "That's five sixths to the fourth, times one sixth: six hundred and twenty-five over seven thousand seven hundred and seventy-six."
   ],
   [
    28.878,
    "As a decimal, zero point zero eight zero four."
   ]
  ]
 },
 "s39c": {
  "dur": 21.504,
  "marks": {
   "s1": 1.821,
   "s2": 6.977,
   "s3": 13.566,
   "s4": 17.823
  },
  "cues": [
   [
    0.1,
    "Part c."
   ],
   [
    1.821,
    "More than six throws in total means the game is still going after six throws."
   ],
   [
    6.977,
    "So none of the first six throws was a six."
   ],
   [
    10.336,
    "If any of them were, the game would have ended."
   ],
   [
    13.566,
    "By the more than rule, that's five sixths to the power six."
   ],
   [
    17.823,
    "The answer is zero point three three five."
   ]
  ]
 },
 "wrap": {
  "dur": 33.96,
  "marks": {
   "w1": 2.98,
   "w2": 10.024,
   "w3": 16.521,
   "w4": 22.264,
   "end": 26.339
  },
  "cues": [
   [
    0.1,
    "To sum up section eight point three."
   ],
   [
    2.98,
    "It's geometric when the trials are independent, p is constant, and we wait until the first success."
   ],
   [
    10.024,
    "It's not geometric when p changes, or when the number of trials is fixed: that's binomial."
   ],
   [
    16.521,
    "Remember, a success is just the event we're waiting for, and it can even be a miss."
   ],
   [
    22.264,
    "And in games with turns, number the throws of the whole game."
   ],
   [
    26.339,
    "Well done."
   ],
   [
    28.019,
    "You've now worked through every question in the worksheet."
   ],
   [
    31.573,
    "Good luck in your exam!"
   ]
  ]
 },
 "finish": {
  "dur": 5.664,
  "marks": {},
  "cues": [
   [
    0.1,
    "Well done."
   ],
   [
    1.782,
    "That's the end of the geometric distribution worksheet."
   ]
  ]
 }
};
