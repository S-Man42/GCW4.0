#!/usr/bin/env python3
"""Prüft/stempelt die Mermaid-Hashes der HTML-Diagramme (ADR-0035, CHK-039).

    python handbuch/tool/check.py            # prüfen (CI)
    python handbuch/tool/check.py --stamp    # Hash nach dem Rendern eintragen

Der Hash steht als Kommentar in der SVG-Datei; er bezieht sich auf den
Mermaid-Block im Markdown. Ändert jemand den Block, ohne neu zu rendern,
schlägt die Prüfung fehl.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import sys
from pathlib import Path

TOOL = Path(__file__).resolve().parent
HANDBUCH = TOOL.parent
SRC = HANDBUCH / "src"
DIAGRAMS = HANDBUCH / "html" / "diagrams"
MARKER = re.compile(r"<!-- mermaid-sha256: ([0-9a-f]{64}) -->")


def blocks(path: Path) -> list[str]:
    text = path.read_text(encoding="utf-8")
    return [b.strip() for b in re.findall(r"```mermaid\s*\n(.*?)```", text, flags=re.S)]


def html_links() -> list[str]:
    """Prüft relative href/src-Ziele der gebauten Seiten (offline lesbar)."""
    out = HANDBUCH / "html"
    problems: list[str] = []
    for page in out.rglob("*.html"):
        rel_page = page.relative_to(out)
        if rel_page.parts and rel_page.parts[0] == "ui":
            # Eingebettetes UI-Handbuch: unveränderte Kopie (Rang 1), eigene Prüfung.
            continue
        text = page.read_text(encoding="utf-8", errors="ignore")
        for match in re.finditer(r'(?:href|src)="([^"]+)"', text):
            url = match.group(1)
            if url.startswith(("http", "#", "mailto:", "javascript:", "$")):
                continue
            path = url.split("#", 1)[0].split("?", 1)[0]
            if not path:
                continue
            if not (page.parent / path).resolve().exists():
                problems.append(f"{page.relative_to(out)} -> {url}")
    return problems


def html_structure() -> list[str]:
    """Grobe Strukturprüfung: eine h1, keine Sprünge, keine leeren Überschriften."""
    out = HANDBUCH / "html"
    problems: list[str] = []
    for page in out.rglob("*.html"):
        rel_page = page.relative_to(out)
        if rel_page.parts and rel_page.parts[0] == "ui":
            continue
        text = page.read_text(encoding="utf-8", errors="ignore")
        if text.count("<h1") != 1:
            problems.append(f"{rel_page}: {text.count('<h1')} h1")
        levels = [int(m.group(1)) for m in re.finditer(r"<h([1-6])[ >]", text)]
        for before, after in zip(levels, levels[1:]):
            if after > before + 1:
                problems.append(f"{rel_page}: Sprung h{before} -> h{after}")
                break
        if re.search(r"<h[1-6][^>]*>\s*</h[1-6]>", text):
            problems.append(f"{rel_page}: leere Überschrift")
        if "<code>n<a " in text or "```" in text:
            problems.append(f"{rel_page}: kaputter Markdown-Rest")
        for attr in re.finditer(r'alt="([^"]*)"', text):
            if re.search(r"[A-Za-z\u00c0-\u017f]\?[A-Za-z\u00c0-\u017f]", attr.group(1)):
                problems.append(f"{rel_page}: '?' in Alt-Text: {attr.group(1)[:60]}")
        for cap in re.finditer(r"<figcaption>(.*?)</figcaption>", text, re.S):
            if re.search(r"[A-Za-z\u00c0-\u017f]\?[A-Za-z\u00c0-\u017f]", cap.group(1)):
                problems.append(f"{rel_page}: '?' in Bildunterschrift: {cap.group(1)[:60]}")
    return problems


def source_fences(nav: list[dict]) -> list[str]:
    """CHK-041: jede Quelldatei hat eine gerade Zahl von Code-Fences.

    Ein vergessenes schließendes ``` macht den Rest des Kapitels zu Code. Der
    Mermaid-Hash bleibt dabei stimmig (er hasht den kaputten Block mit) – deshalb
    prüft diese Funktion die Quelle selbst.
    """
    problems: list[str] = []
    for entry in nav:
        text = (SRC / entry["file"]).read_text(encoding="utf-8")
        count = len(re.findall(r"(?m)^\s*```", text))
        if count % 2:
            problems.append(f"{entry['file']}: ungerade Zahl Code-Fences ({count})")
    return problems


def html_placeholders() -> list[str]:
    """CHK-041: kein interner Platzhalter des Builders im HTML."""
    out = HANDBUCH / "html"
    return [
        f"{page.relative_to(out)}: Platzhalter @@BLOCK im HTML"
        for page in out.glob("*.html")
        if "@@BLOCK" in page.read_text(encoding="utf-8", errors="ignore")
    ]


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--stamp", action="store_true")
    args = parser.parse_args()

    nav = json.loads((HANDBUCH / "nav.json").read_text(encoding="utf-8"))
    problems: list[str] = []

    for entry in nav:
        source = SRC / entry["file"]
        chapter = entry["file"].removesuffix(".md")
        for number, code in enumerate(blocks(source), start=1):
            digest = hashlib.sha256(code.encode("utf-8")).hexdigest()
            svg = DIAGRAMS / f"{chapter}-{number}.svg"
            if not svg.exists():
                problems.append(f"fehlt: {svg.relative_to(HANDBUCH)}")
                continue
            content = svg.read_text(encoding="utf-8", errors="ignore")
            match = MARKER.search(content)
            if args.stamp:
                marker = f"<!-- mermaid-sha256: {digest} -->"
                content = MARKER.sub(marker, content, count=1) if match else marker + "\n" + content
                svg.write_text(content, encoding="utf-8")
                continue
            if match is None:
                problems.append(f"ohne Hash: {svg.relative_to(HANDBUCH)}")
            elif match.group(1) != digest:
                problems.append(f"veraltet: {svg.relative_to(HANDBUCH)}")

    if args.stamp:
        print("Hashes gestempelt.")
        return 0
    problems += source_fences(nav)
    problems += html_placeholders()
    problems += html_links()
    problems += html_structure()
    if problems:
        print("Drift/fehlende Ziele:", file=sys.stderr)
        for problem in problems:
            print(f"  - {problem}", file=sys.stderr)
        return 1
    print("Prüfung ok: Code-Fences, Platzhalter, Mermaid-Hashes, relative Links, Struktur.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
