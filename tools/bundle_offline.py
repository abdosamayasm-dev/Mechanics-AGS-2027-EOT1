"""Make the book shareable as plain files: one self-contained HTML file per chapter, plus the cover.

    python3 tools/mechanics-12a2/bundle_offline.py site/mechanics-12a2 offline/12A2-Mechanics

Each file holds everything it needs (engine, styles, logos, narration audio as data), so it works with no
internet and no server: a student double-clicks index.html (or any chNN.html) in the folder. The cover links to
ch01.html … and every chapter links back to index.html. Progress is shared between the files of one folder.
The site folder itself is not changed. Run it again after the real voice is added (tts.py), so the files carry it.
"""
import base64, json, re, sys
from pathlib import Path

src, out = Path(sys.argv[1]), Path(sys.argv[2])
out.mkdir(parents=True, exist_ok=True)
MIME = {".jpg": "image/jpeg", ".png": "image/png", ".mp3": "audio/mpeg", ".svg": "image/svg+xml", ".woff2": "font/woff2"}

def data_uri(p: Path) -> str:
    return f"data:{MIME[p.suffix]};base64," + base64.b64encode(p.read_bytes()).decode()

def css(p: Path) -> str:
    text = p.read_text(encoding="utf-8")
    def imp(m):
        return css(p.parent / m.group(1))
    text = re.sub(r'@import url\(([^)]+)\);', imp, text)
    def url(m):   # local files referenced from CSS become data
        ref = m.group(1).strip('\'"')
        f = p.parent / ref
        return f'url("{data_uri(f)}")' if not ref.startswith("data:") and f.exists() else m.group(0)
    return re.sub(r'url\(([^)]+)\)', url, text)

def js(p: Path) -> str:
    text = p.read_text(encoding="utf-8")
    if p.name == "engine.js":
        reps = [
            ("const src = `audio/${CHAPTER.language || 'en'}/${BEATS[i].id}.mp3?v=${TIMINGS[BEATS[i].id]?.dur ?? ''}`;",
             "const src = (window.AUDIO_DATA && AUDIO_DATA[BEATS[i].id]) || `audio/${CHAPTER.language || 'en'}/${BEATS[i].id}.mp3?v=${TIMINGS[BEATS[i].id]?.dur ?? ''}`;"),
            ('id="bHome" href="../"', 'id="bHome" href="index.html"'),
            ("$('bHome').href = `../#ch${", "$('bHome').href = `index.html#ch${"),
            ("new URL('../', location.href).pathname", "new URL('./', location.href).pathname"),
            ("document.head.append(Object.assign(document.createElement('script'), { src: new URL('volume.js', document.currentScript.src) }));",
             "setTimeout(() => document.head.append(Object.assign(document.createElement('script'), { textContent: "
             + json.dumps((p.parent / 'volume.js').read_text(encoding='utf-8')).replace('</', '<\\/') + " })), 0);   // volume.js, embedded"),
        ]
    elif p.name == "contents.js":
        reps = [('href="${id(n)}/"', 'href="${id(n)}.html"')]
    elif p.name == "mech.js" and (src / "img/logo-ags.jpg").exists():
        reps = [("'../img/logo-ags.jpg'", "'" + data_uri(src / "img/logo-ags.jpg") + "'")]
    else:
        reps = []
    for a, b in reps:
        if a not in text:
            sys.exit(f"bundle: {p.name} no longer contains {a[:60]}… (engine changed? update this script)")
        text = text.replace(a, b)
    return text.replace("</script", "<\\/script")

def page(html_path: Path, extra_head: str = "") -> str:
    html = re.sub(r"<!--.*?-->", "", html_path.read_text(encoding="utf-8"), flags=re.S)   # commented-out scripts stay out
    base = html_path.parent
    html = re.sub(r'<link rel="stylesheet" href="([^"]+)">', lambda m: f"<style>\n{css(base / m.group(1))}\n</style>", html)
    html = re.sub(r'<script src="([^"]+)"></script>', lambda m: f"<script>\n{js(base / m.group(1))}\n</script>", html)
    html = re.sub(r'<img ([^>]*?)src="(img/[^"]+)"', lambda m: f'<img {m.group(1)}src="{data_uri(base / m.group(2))}"', html)
    html = re.sub(r"next: '\.\./(ch\d\d)/'", r"next: '\1.html'", html)
    return html.replace("<head>", "<head>\n" + extra_head, 1) if extra_head else html

cover = re.sub(r'\s*<p class="ags-foot"><a href="[^"]+\.zip"[^<]*</a></p>', "", page(src / "index.html"))   # no download link inside the download
(out / "index.html").write_text(cover, encoding="utf-8")
total = 0
for ch in sorted(src.glob("ch[0-9][0-9]")):
    audio = {f.stem: data_uri(f) for f in sorted((ch / "audio/en").glob("*.mp3"))}
    head = "<script>window.AUDIO_DATA = " + json.dumps(audio) + ";</script>"
    f = out / f"{ch.name}.html"
    f.write_text(page(ch / "index.html", head), encoding="utf-8")
    total += f.stat().st_size
    print(f"{f.name}: {f.stat().st_size / 1e6:.1f} MB")
print(f"index.html: {(out / 'index.html').stat().st_size / 1e6:.1f} MB; all chapters {total / 1e6:.1f} MB -> {out}")
