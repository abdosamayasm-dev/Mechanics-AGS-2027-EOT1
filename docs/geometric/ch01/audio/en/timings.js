window.TIMINGS = {
 "intro": {
  "dur": 9.6,
  "marks": {
   "sub": 3.722
  },
  "cues": [
   [
    0.1,
    "Chapter eight: the geometric distribution."
   ],
   [
    3.722,
    "It's all about one simple idea: you keep trying, until you get your first success."
   ]
  ]
 },
 "story": {
  "dur": 44.616,
  "marks": {
   "s1": 12.003,
   "s2": 16.274,
   "s3": 20.636,
   "x": 26.066
  },
  "cues": [
   [
    0.1,
    "Let's start with a story."
   ],
   [
    2.29,
    "Fatima has a spinner with four equal sections: red, green, blue and black."
   ],
   [
    8.123,
    "She wants green, so she spins until she gets it."
   ],
   [
    12.003,
    "First spin: black."
   ],
   [
    14.412,
    "That's a failure."
   ],
   [
    16.274,
    "Second spin: red."
   ],
   [
    18.722,
    "Another failure."
   ],
   [
    20.636,
    "Third spin: green!"
   ],
   [
    23.097,
    "A success, so she stops."
   ],
   [
    26.066,
    "The number of spins she needed is our random variable, X."
   ],
   [
    30.467,
    "Here, X equals three."
   ],
   [
    33.24,
    "Next time she might need one spin, or seven, or twelve."
   ],
   [
    37.797,
    "X changes from one go to the next, and the geometric distribution tells us how likely each value is."
   ]
  ]
 },
 "meaning": {
  "dur": 33.576,
  "marks": {
   "m1": 10.831,
   "m2": 14.803,
   "m5": 18.904,
   "values": 23.214
  },
  "cues": [
   [
    0.1,
    "So, what exactly does X count?"
   ],
   [
    3.162,
    "X is the number of trials, up to and including the first success."
   ],
   [
    7.836,
    "Count the success itself, too."
   ],
   [
    10.831,
    "Success on the very first try: X equals one."
   ],
   [
    14.803,
    "One failure, then a success: X equals two."
   ],
   [
    18.904,
    "Four failures, then a success: X equals five."
   ],
   [
    23.214,
    "X can be one, two, three, four, and so on."
   ],
   [
    28.032,
    "There's no upper limit, because in theory, you could keep failing for a very long time."
   ]
  ]
 },
 "q1": {
  "dur": 5.184,
  "marks": {},
  "cues": [
   [
    0.1,
    "Quick check."
   ],
   [
    1.821,
    "Decide whether each X is geometric."
   ]
  ]
 },
 "conditions": {
  "dur": 37.632,
  "marks": {
   "c1": 5.623,
   "c2": 11.547,
   "c3": 16.99,
   "c4": 27.198,
   "note": 33.54
  },
  "cues": [
   [
    0.1,
    "When can we use the geometric distribution?"
   ],
   [
    3.501,
    "Check four conditions."
   ],
   [
    5.623,
    "One: the trials are independent."
   ],
   [
    8.709,
    "One spin doesn't affect the next."
   ],
   [
    11.547,
    "Two: each trial has only two outcomes, success or failure."
   ],
   [
    16.99,
    "Three: the probability of success, p, is the same on every trial."
   ],
   [
    22.602,
    "The probability of failure is q, which is one minus p."
   ],
   [
    27.198,
    "Four: we repeat until the first success."
   ],
   [
    30.753,
    "There's no fixed number of trials."
   ],
   [
    33.54,
    "When all four hold, we write X follows Geo of p."
   ]
  ]
 },
 "formula": {
  "dur": 53.544,
  "marks": {
   "seq": 5.688,
   "mult": 9.425,
   "gen": 20.076,
   "ex": 35.415
  },
  "cues": [
   [
    0.1,
    "Now the formula."
   ],
   [
    2.029,
    "Suppose the first success comes on trial three."
   ],
   [
    5.688,
    "That means failure, failure, success."
   ],
   [
    9.425,
    "The trials are independent, so we multiply: q times q times p."
   ],
   [
    15.193,
    "So the probability that X equals three is q squared times p."
   ],
   [
    20.076,
    "In general, for X to equal r, we need r minus one failures, and then one success."
   ],
   [
    26.613,
    "So the probability that X equals r is q to the power r minus one, times p."
   ],
   [
    32.459,
    "This is the key formula of the chapter."
   ],
   [
    35.415,
    "For Fatima, p is zero point two five, because one section in four is green, and q is zero point seven five."
   ],
   [
    43.943,
    "The probability she needs exactly three spins is zero point seven five squared, times zero point two five: zero point one four one."
   ]
  ]
 },
 "examples": {
  "dur": 38.76,
  "marks": {
   "e1": 6.261,
   "e2": 11.001,
   "e3": 16.261,
   "e4": 20.037,
   "e5": 23.956,
   "e6": 28.045
  },
  "cues": [
   [
    0.1,
    "Where do we meet this in real life?"
   ],
   [
    2.902,
    "Listen for the words until, and first."
   ],
   [
    6.261,
    "A basketball player shooting until she scores her first basket."
   ],
   [
    11.001,
    "A factory checking items one by one until it finds the first faulty one."
   ],
   [
    16.261,
    "A call centre ringing people until someone answers."
   ],
   [
    20.037,
    "Waiting by the road until the first taxi passes."
   ],
   [
    23.956,
    "A gamer replaying a level until a rare item drops."
   ],
   [
    28.045,
    "And of course, throwing a die until you get a six."
   ],
   [
    32.016,
    "Each time: independent tries, the same chance on every try, and we stop at the first success."
   ]
  ]
 },
 "sol-q1": {
  "dur": 49.2,
  "marks": {
   "s1": 2.081,
   "s2": 14.021,
   "s3": 25.818,
   "s4": 36.782
  },
  "cues": [
   [
    0.1,
    "Let's go through them."
   ],
   [
    2.081,
    "One: tossing a coin until a head."
   ],
   [
    5.245,
    "The tosses are independent, p is a half every time, and we stop at the first head."
   ],
   [
    11.144,
    "So yes, it's geometric."
   ],
   [
    14.021,
    "Two: tossing a coin twenty times and counting heads."
   ],
   [
    18.201,
    "The number of trials is fixed, and we're counting successes."
   ],
   [
    22.524,
    "That's binomial, not geometric."
   ],
   [
    25.818,
    "Three: drawing cards without replacement."
   ],
   [
    29.36,
    "Each card removed changes the chance of an ace, so p is not constant."
   ],
   [
    34.646,
    "Not geometric."
   ],
   [
    36.782,
    "Four: rolling two dice until the total is twelve."
   ],
   [
    40.675,
    "Only six and six gives twelve, so p is one over thirty-six on every roll."
   ],
   [
    46.56,
    "Yes, geometric."
   ]
  ]
 },
 "vsbin": {
  "dur": 46.272,
  "marks": {
   "r0": 5.454,
   "r1": 11.183,
   "r2": 17.745,
   "r3": 25.818,
   "r4": 32.394,
   "r5": 35.011
  },
  "cues": [
   [
    0.1,
    "Students often mix up the geometric and the binomial, so let's compare them."
   ],
   [
    5.454,
    "On the left, the binomial."
   ],
   [
    8.266,
    "On the right, the geometric."
   ],
   [
    11.183,
    "In the binomial, the number of trials is fixed: n."
   ],
   [
    14.568,
    "In the geometric, it is not fixed."
   ],
   [
    17.745,
    "The binomial X counts successes in n trials."
   ],
   [
    21.508,
    "The geometric X counts the trials until the first success."
   ],
   [
    25.818,
    "So binomial X can be zero up to n, while geometric X starts at one and has no end."
   ],
   [
    32.394,
    "The formulas are different too."
   ],
   [
    35.011,
    "And listen for the key words."
   ],
   [
    37.589,
    "Out of n, or in ten throws, means binomial."
   ],
   [
    41.951,
    "Until, first, or before means geometric."
   ]
  ]
 },
 "wrap": {
  "dur": 33.792,
  "marks": {
   "w1": 1.743,
   "w2": 6.066,
   "w3": 14.269,
   "w4": 22.238,
   "end": 27.433
  },
  "cues": [
   [
    0.1,
    "To sum up."
   ],
   [
    1.743,
    "X is the number of trials up to and including the first success."
   ],
   [
    6.066,
    "Check the conditions: independent trials, two outcomes, constant p, and repeating until the first success."
   ],
   [
    14.269,
    "Then X follows Geo of p, and the probability that X equals r is q to the power r minus one, times p."
   ],
   [
    22.238,
    "And remember: until means geometric, out of n means binomial."
   ],
   [
    27.433,
    "Try the practice, and then, in the next lesson, the rules for more than, less than, and more."
   ]
  ]
 },
 "final1": {
  "dur": 6.528,
  "marks": {},
  "cues": [
   [
    0.1,
    "Chapter practice."
   ],
   [
    2.198,
    "After the practice, the worked solutions play one by one."
   ]
  ]
 },
 "sol-p1": {
  "dur": 26.376,
  "marks": {
   "s1": 2.602,
   "s2": 9.946,
   "s3": 16.157,
   "s4": 23.123
  },
  "cues": [
   [
    0.1,
    "Here is the worked solution."
   ],
   [
    2.602,
    "Always write down p and q first: p is zero point four, so q is zero point six."
   ],
   [
    9.946,
    "X equals two means the first success is on the second trial, so the first trial was a failure."
   ],
   [
    16.157,
    "Use the formula: q to the power one, times p: zero point six times zero point four."
   ],
   [
    23.123,
    "That's exactly zero point two four."
   ]
  ]
 },
 "sol-p2": {
  "dur": 30.192,
  "marks": {
   "s1": 2.602,
   "s2": 11.209,
   "s3": 17.719,
   "s4": 22.732
  },
  "cues": [
   [
    0.1,
    "Here is the worked solution."
   ],
   [
    2.602,
    "First decide what counts as success."
   ],
   [
    5.727,
    "Here it's a six, so p is one sixth, and q is five sixths."
   ],
   [
    11.209,
    "The throws are independent, and we stop at the first six, so X follows Geo of one sixth."
   ],
   [
    17.719,
    "X equals four means three throws that are not a six, and then the six."
   ],
   [
    22.732,
    "So the probability is five sixths cubed, times one sixth: zero point zero nine six five."
   ]
  ]
 },
 "finish": {
  "dur": 5.952,
  "marks": {},
  "cues": [
   [
    0.1,
    "Well done."
   ],
   [
    1.782,
    "That's the end of the first lesson on the geometric distribution."
   ]
  ]
 }
};
