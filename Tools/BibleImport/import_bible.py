#!/usr/bin/env python3
"""Convert a 66-book USFM Bible zip/folder into deterministic per-book JSON."""

from __future__ import annotations

import argparse
import json
import re
import shutil
import tempfile
import zipfile
from pathlib import Path


BOOK_CODES = (
    "GEN EXO LEV NUM DEU JOS JDG RUT 1SA 2SA 1KI 2KI 1CH 2CH EZR NEH EST JOB "
    "PSA PRO ECC SNG ISA JER LAM EZK DAN HOS JOL AMO OBA JON MIC NAM HAB ZEP HAG "
    "ZEC MAL MAT MRK LUK JHN ACT ROM 1CO 2CO GAL EPH PHP COL 1TH 2TH 1TI 2TI TIT "
    "PHM HEB JAS 1PE 2PE 1JN 2JN 3JN JUD REV"
).split()

NOTE_BLOCK = re.compile(r"\\(?:f|fe|ef|x|ex)\b.*?\\(?:f|fe|ef|x|ex)\*", re.DOTALL)
WORD = re.compile(r"\\\+?w\s+([^|\\]+?)(?:\|[^\\]*?)?\\\+?w\*")
MILESTONE = re.compile(r"\\[^\s\\]+-s\b.*?\\\*")
END_MILESTONE = re.compile(r"\\[^\s\\]+-e\\\*")
INLINE_STYLE = re.compile(r"\\\+?(add|wj)\s+(.*?)\\\+?\1\*", re.DOTALL)
INLINE_MARKER = re.compile(r"\\\+?[A-Za-z0-9-]+\*?")
WHITESPACE = re.compile(r"\s+")

BLOCK_MARKERS = {"p", "m", "pi", "nb", "q1", "q2", "q3"}
HEADING_MARKERS = {"s", "s1", "s2", "s3", "s4"}
PSALM_BOOKS = {1: "BOOK I", 42: "BOOK II", 73: "BOOK III", 90: "BOOK IV", 107: "BOOK V"}


def strip_non_text(value: str) -> str:
    previous = None
    while previous != value:
        previous = value
        value = NOTE_BLOCK.sub("", value)
    value = WORD.sub(lambda match: match.group(1), value)
    value = MILESTONE.sub("", value)
    value = END_MILESTONE.sub("", value)
    value = value.replace("//", " ")
    return value


def clean_text(value: str) -> str:
    value = strip_non_text(value)
    value = INLINE_MARKER.sub("", value)
    return WHITESPACE.sub(" ", value).strip()


def text_runs(value: str) -> list[dict]:
    """Return plain/supplied/Jesus runs while discarding all other inline USFM."""
    value = strip_non_text(value)
    runs: list[dict] = []
    position = 0
    for match in INLINE_STYLE.finditer(value):
        append_run(runs, "t", clean_text(value[position:match.start()]))
        append_run(runs, "i" if match.group(1) == "add" else "j", clean_text(match.group(2)))
        position = match.end()
    append_run(runs, "t", clean_text(value[position:]))
    return runs


def append_run(runs: list[dict], key: str, value: str) -> None:
    if not value:
        return
    # Closing punctuation immediately after an inline style belongs to that styled run. Keeping it
    # there lets consumers join runs with one space without changing the displayed verse text.
    if key == "t" and runs:
        punctuation = re.match(r"^[,.;:!?’'”\)\]]+", value)
        if punctuation:
            previous_key = next(iter(runs[-1]))
            if previous_key != "v":
                runs[-1][previous_key] += punctuation.group(0)
                value = value[punctuation.end():].strip()
                if not value:
                    return
    if runs and key in runs[-1]:
        runs[-1][key] = f"{runs[-1][key]} {value}"
    else:
        runs.append({key: value})


def parse_usfm(path: Path, abbreviation: str) -> tuple[str, dict]:
    content = path.read_text(encoding="utf-8-sig")
    id_match = re.search(r"^\\id\s+([0-9A-Z]{3})\b", content, re.MULTILINE)
    if not id_match:
        raise ValueError(f"No USFM book id in {path}")
    code = id_match.group(1)
    if code not in BOOK_CODES:
        return code, {}

    chapters: dict[str, dict] = {}
    chapter: dict | None = None
    chapter_number = 0
    current_block: dict | None = None
    seen_verses: set[int] = set()

    def add_block(kind: str, runs: list[dict] | None = None) -> dict:
        nonlocal current_block
        assert chapter is not None
        block = {"k": kind, "r": runs or []}
        chapter["blocks"].append(block)
        current_block = block if kind in BLOCK_MARKERS else None
        return block

    for raw_line in content.splitlines():
        line = raw_line.strip()
        if not line:
            continue
        marker_match = re.match(r"^\\([^\s\\]+)\s*(.*)", line)
        if not marker_match:
            if current_block is not None:
                for run in text_runs(line):
                    append_run(current_block["r"], next(iter(run)), next(iter(run.values())))
            continue
        marker, remainder = marker_match.groups()
        inline_selah = bool(re.search(r"\\qs\s+.*?\\qs\*", remainder))
        if inline_selah:
            remainder = re.sub(r"\\qs\s+.*?\\qs\*", "", remainder)

        if marker == "c":
            number_match = re.match(r"(\d+)\b", remainder)
            if not number_match:
                raise ValueError(f"Invalid chapter marker in {path}: {line}")
            chapter_number = int(number_match.group(1))
            chapter = {"blocks": []}
            chapters[str(chapter_number)] = chapter
            current_block = None
            seen_verses = set()
            if code == "PSA" and chapter_number in PSALM_BOOKS:
                add_block("ms", [{"t": PSALM_BOOKS[chapter_number]}])
            continue
        if chapter is None:
            continue

        if marker in ("ms", "ms1", "ms2", "ms3", "ms4"):
            # Psalm book dividers are inserted at chapter creation for consistent placement.
            continue
        if marker == "d":
            runs = text_runs(remainder)
            title = " ".join(next(iter(run.values())) for run in runs).strip()
            if title and "title" not in chapter:
                chapter["title"] = title
            elif runs:
                add_block("d", runs)
            current_block = None
            continue
        if marker in ("qc", "qa") or (
            code == "PSA" and chapter_number == 119 and marker in HEADING_MARKERS and "\\tl" in remainder
        ):
            runs = text_runs(remainder)
            if runs:
                add_block("qc", runs)
            continue
        if marker in HEADING_MARKERS:
            runs = text_runs(remainder)
            if runs:
                add_block("colophon" if abbreviation.upper() == "KJV" else "s", runs)
            continue
        if marker in ("qs", "qr"):
            text = clean_text(remainder).lstrip("[").strip()
            if "Selah" in text:
                add_block("qs", [{"t": "Selah"}])
            continue
        if marker == "b":
            add_block("b")
            continue
        if marker in BLOCK_MARKERS:
            block = add_block(marker)
            for run in text_runs(remainder):
                append_run(block["r"], next(iter(run)), next(iter(run.values())))
            if inline_selah:
                add_block("qs", [{"t": "Selah"}])
            continue
        if marker == "v":
            verse_match = re.match(r"(\S+)\s*(.*)", remainder)
            if not verse_match or not verse_match.group(1).isdigit():
                number = verse_match.group(1) if verse_match else remainder
                raise ValueError(f"Unsupported verse number {number!r} in {path}")
            number = int(verse_match.group(1))
            if number in seen_verses:
                raise ValueError(f"Duplicate verse {number} in {path}")
            seen_verses.add(number)
            if current_block is None:
                current_block = add_block("p")
            current_block["r"].append({"v": number})
            for run in text_runs(verse_match.group(2)):
                append_run(current_block["r"], next(iter(run)), next(iter(run.values())))
            if inline_selah:
                add_block("qs", [{"t": "Selah"}])
            continue

        if marker not in {"r", "rq", "rem", "cl", "cp", "ca", "cd", "sp"} and current_block is not None:
            for run in text_runs(remainder):
                append_run(current_block["r"], next(iter(run)), next(iter(run.values())))

    if not chapters:
        raise ValueError(f"No chapters in {path}")
    for number, parsed_chapter in chapters.items():
        if not any("v" in run for block in parsed_chapter["blocks"] for run in block["r"]):
            raise ValueError(f"No verses in {code} {number} from {path}")
    return code, {"chapters": chapters}


def source_folder(source: Path) -> tuple[Path, tempfile.TemporaryDirectory | None]:
    if source.is_dir():
        return source, None
    if not zipfile.is_zipfile(source):
        raise ValueError("Source must be a USFM zip or folder")
    temporary = tempfile.TemporaryDirectory(prefix="bible-import-")
    with zipfile.ZipFile(source) as archive:
        archive.extractall(temporary.name)
    return Path(temporary.name), temporary


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("source", type=Path, help="USFM zip file or extracted folder")
    parser.add_argument("abbreviation", help="Output translation folder, such as ASV")
    parser.add_argument("--output-root", type=Path, default=Path("Promised Land/Bible/Texts"))
    args = parser.parse_args()

    folder, temporary = source_folder(args.source)
    try:
        parsed: dict[str, dict] = {}
        for path in sorted(folder.rglob("*.usfm")):
            code, book = parse_usfm(path, args.abbreviation)
            if code in BOOK_CODES:
                parsed[code] = book
        missing = [code for code in BOOK_CODES if code not in parsed]
        if missing:
            raise SystemExit(f"Missing canonical books: {', '.join(missing)}")

        output = args.output_root / args.abbreviation.upper()
        if output.exists():
            shutil.rmtree(output)
        output.mkdir(parents=True)
        for code in BOOK_CODES:
            data = json.dumps(parsed[code], ensure_ascii=False, separators=(",", ":"), sort_keys=True)
            (output / f"{args.abbreviation.upper()}_{code}.json").write_text(data + "\n", encoding="utf-8")
        print(f"Wrote {len(BOOK_CODES)} books to {output}")
    finally:
        if temporary:
            temporary.cleanup()


if __name__ == "__main__":
    main()
