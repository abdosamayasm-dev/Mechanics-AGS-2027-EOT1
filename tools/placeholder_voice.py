"""Stand-in for tts.py when no voice service is reachable: silent clips plus estimated word times.

    python3 tools/mechanics-12a2/placeholder_voice.py content/mechanics-12a2/ch01/narration.en.json site/mechanics-12a2/ch01/audio/en

It writes <beat>.mp3 (silence of the estimated length) and timings.js in the same shape tts.py writes
(dur, marks, cues), so the chapter plays with captions and every [[mark]] fires near where the voice will
say it. Pace: about 2.4 words a second (the lesson pace in core/sound.md), longer words a little longer,
pauses at commas and sentence ends. Running the real tts.py later overwrites both files; nothing else changes.
"""
import json, re, subprocess, sys
from pathlib import Path

src, out = Path(sys.argv[1]), Path(sys.argv[2])
out.mkdir(parents=True, exist_ok=True)
data = json.loads(src.read_text(encoding="utf-8"))

def shown(s):  # captions show the written form of {{shown|spoken}}
    return re.sub(r"\{\{([^|}]*)\|[^}]*\}\}", r"\1", s)

def word_len(w):
    return 0.16 + 0.052 * len(re.sub(r"[^\w]", "", w))   # mean ≈ 0.42 s, i.e. ~2.4 words a second

timings = {}
for beat, text in data["beats"].items():
    if not isinstance(text, str):
        text = " ".join(x["text"] if isinstance(x, dict) else x for x in text)
    t, marks, cues = 0.1, {}, []
    pending, sentence, s_start = [], [], None
    for tok in re.findall(r"\[\[\w+\]\]|\S+", shown(text)):
        m = re.fullmatch(r"\[\[(\w+)\]\]", tok)
        if m:
            pending.append(m.group(1)); continue
        for name in pending:
            marks[name] = round(t, 3)
        if pending and sentence:            # a mark starts a new caption line, as a pause in speech would
            cues.append([round(s_start, 3), " ".join(sentence)]); sentence = []
        pending = []
        if not sentence:
            s_start = t
        sentence.append(tok)
        t += word_len(tok)
        if re.search(r"[.!?]$", tok):
            t += 0.45
            cues.append([round(s_start, 3), " ".join(sentence)]); sentence = []
        elif re.search(r"[,;:]$", tok):
            t += 0.22
    if sentence:
        cues.append([round(s_start, 3), " ".join(sentence)])
    dur = round(t + 0.2, 3)
    timings[beat] = {"dur": dur, "marks": marks, "cues": cues}
    subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-f", "lavfi", "-i", "anullsrc=r=24000:cl=mono",
                    "-t", str(dur), "-c:a", "libmp3lame", "-b:a", "32k", str(out / f"{beat}.mp3")], check=True)
    print(f"{beat:10s} {dur:6.2f} s  {len(marks)} marks")

(out / "timings.js").write_text("window.TIMINGS = " + json.dumps(timings, indent=1) + ";\n", encoding="utf-8")
print("total", round(sum(v["dur"] for v in timings.values()), 1), "s of placeholder voice")
