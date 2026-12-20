import sys, json
from pathlib import Path
n, title, minutes, nxt, body = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4], Path(sys.argv[5]).read_text(encoding="utf-8")
nn = "%02d" % int(n)
head = f"""<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{title}</title>
<link rel="icon" href="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 64 64'%3E%3Crect width='64' height='64' rx='14' fill='%230f1d48'/%3E%3Ctext x='32' y='47' text-anchor='middle' font-size='48' fill='%23ffc23d'%3E∫%3C/text%3E%3C/svg%3E">
<link rel="stylesheet" href="../lib/engine.css">
<link rel="expect" href="#bar" blocking="render">
</head>
<body>
<script src="../lib/engine.js"></script>
<script src="../lib/mathjax.js"></script>
<script src="../lib/mech.js"></script>
<script src="../lib/calc.js"></script>
<script src="audio/en/timings.js"></script>
<script>
'use strict';
// Calculus III (Math 203), explained solutions. The chapter's data lives in content/calculus/chNN/questions.js.
const CHAPTER = {{ number: {int(n)}, title: {json.dumps(title, ensure_ascii=False)}, minutes: {minutes}, language: 'en'{", next: '" + nxt + "'" if nxt != "-" else ""} }};
const TeX = String.raw;
"""
out = Path(f"docs/calculus/ch{nn}/index.html"); out.parent.mkdir(parents=True, exist_ok=True)
out.write_text(head + body.rstrip() + "\nboot();\n</script>\n</body>\n</html>\n", encoding="utf-8")
print("wrote", out)
