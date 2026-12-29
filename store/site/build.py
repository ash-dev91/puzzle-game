#!/usr/bin/env python3
"""Builds the public pages of the game from the texts in this repository.

    python3 store/site/build.py <folder>

Google Play links to them, so they have to stay public while this repository is
private. The folder is a copy of github.com/ash-dev91/brain-crown, which GitHub
shows at https://ash-dev91.github.io/brain-crown/.
"""
import html
import re
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
PAGES = {
    "privacy": ("app/assets/privacy.md", "en"),
    "privacy/ar": ("app/assets/privacy_ar.md", "ar"),
    "delete-account": ("store/delete-account.md", "en"),
}
STYLE = """
@font-face{font-family:Lexend;src:url(ROOT/fonts/Lexend-400.ttf);font-weight:400}
@font-face{font-family:Lexend;src:url(ROOT/fonts/Lexend-700.ttf);font-weight:700}
@font-face{font-family:Readex;src:url(ROOT/fonts/ReadexPro-400.ttf);font-weight:400}
@font-face{font-family:Readex;src:url(ROOT/fonts/ReadexPro-700.ttf);font-weight:700}
body{margin:0;background:#2e5b4f;color:#f4f7ee;font:17px/1.65 Lexend,Readex,sans-serif}
main,nav{max-width:42rem;margin:auto;padding:0 20px}
nav{display:flex;flex-wrap:wrap;gap:4px 20px;padding-top:24px}
main{padding-bottom:64px}
h1{font-size:1.9rem;line-height:1.25;margin:32px 0 16px}
h2{font-size:1.25rem;line-height:1.35;margin:36px 0 8px}
p,ul,ol{margin:0 0 14px}
ul,ol{padding-inline-start:24px}
li{margin-bottom:6px}
a{color:inherit;text-underline-offset:3px}
"""


def inline(text):
    text = html.escape(text, quote=False)
    text = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", text)
    return re.sub(r"\[(.+?)\]\((.+?)\)", r'<a href="\2">\1</a>', text)


def to_html(text):
    """Knows only what the texts use: headings, lists, bold words and links."""
    out = []
    for block in re.split(r"\n\s*\n", text.strip()):
        if heading := re.fullmatch(r"(#{1,2}) (.+)", block):
            level = len(heading[1])
            out.append(f"<h{level}>{inline(heading[2])}</h{level}>")
        elif marker := re.match(r"- |\d+\. ", block):
            tag = "ul" if marker[0] == "- " else "ol"
            items = re.split(r"^(?:- |\d+\. )", block, flags=re.M)[1:]
            body = "".join(f"<li>{inline(' '.join(i.split()))}</li>" for i in items)
            out.append(f"<{tag}>{body}</{tag}>")
        else:
            out.append(f"<p>{inline(' '.join(block.split()))}</p>")
    return "\n".join(out)


def page(title, body, language, root):
    links = [("privacy", "Privacy policy"), ("privacy/ar", "سياسة الخصوصية"),
             ("delete-account", "Delete your account")]
    nav = "".join(f'<a href="{root}/{path}/">{name}</a>' for path, name in links)
    direction = "rtl" if language == "ar" else "ltr"
    return f"""<!DOCTYPE html>
<html lang="{language}" dir="{direction}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{html.escape(title)}</title>
<style>{STYLE.replace("ROOT", root)}</style>
</head>
<body>
<nav>{nav}</nav>
<main>
{body}
</main>
</body>
</html>
"""


def write(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8")


def main():
    out = Path(sys.argv[1])
    for path, (source, language) in PAGES.items():
        text = (ROOT / source).read_text(encoding="utf-8")
        title = text.splitlines()[0].removeprefix("# ")
        if "Brain Crown" not in title:
            title += " – Brain Crown"
        root = "/".join([".."] * (path.count("/") + 1))
        write(out / path / "index.html", page(title, to_html(text), language, root))
    home = "<h1>Brain Crown: daily puzzles</h1>\n<p>A brain-training game for Android.</p>"
    write(out / "index.html", page("Brain Crown", home, "en", "."))
    write(out / ".nojekyll", "")
    write(out / "README.md",
          "# Brain Crown\n\nThe public pages of the game Brain Crown. "
          "They are built from the game's own texts, so don't change them here.\n")
    (out / "fonts").mkdir(exist_ok=True)
    for name in ["Lexend-400.ttf", "Lexend-700.ttf", "OFL.txt",
                 "ReadexPro-400.ttf", "ReadexPro-700.ttf", "ReadexPro-OFL.txt"]:
        shutil.copy(ROOT / "app/assets/fonts" / name, out / "fonts" / name)


main()
