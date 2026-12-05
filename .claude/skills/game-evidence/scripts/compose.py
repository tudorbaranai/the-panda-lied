#!/usr/bin/env python3
"""Turn raw captures from capture.gd into evidence images.

Scales each shot up (nearest neighbour, pixel art stays sharp), draws a red
box with a number around every marked area, crops when the shot asked for
it, and puts the "before" capture next to the "after" one when there is one.
Writes <name>.png per shot and evidence.md (captions + image links) to --out.

    python3 compose.py --after <dir> [--before <dir>] --out <dir>
        [--after-label "workflow-skills 1a2b3c4"] [--before-label "main 9f8e7d6"]

Needs Pillow (python3 -m pip install --user pillow).
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

RED = (230, 30, 30)
WHITE = (255, 255, 255)
HEADER_BG = (32, 32, 40)
CROP_MARGIN = 24  # viewport pixels around the marks when a shot is cropped
MIN_CROP = (160, 90)  # smallest crop, in viewport pixels (16:9)
SIDE_BY_SIDE_MAX_WIDTH = 1000  # wider shots are stacked instead


def load_manifest(folder: Path) -> dict:
    path = folder / "shots.json"
    if not path.is_file():
        sys.exit(f"compose.py: no shots.json in {folder}")
    return json.loads(path.read_text())


def font(size: int) -> ImageFont.ImageFont:
    try:
        return ImageFont.load_default(size=size)
    except TypeError:  # Pillow < 10.1
        return ImageFont.load_default()


def crop_box(shot: dict, marks: list) -> tuple[int, int, int, int] | None:
    """Box around all marks plus a margin, at least MIN_CROP, inside the frame."""
    if not shot.get("crop") or not marks:
        return None
    width, height = shot["size"]
    left = min(m["rect"][0] for m in marks) - CROP_MARGIN
    top = min(m["rect"][1] for m in marks) - CROP_MARGIN
    right = max(m["rect"][0] + m["rect"][2] for m in marks) + CROP_MARGIN
    bottom = max(m["rect"][1] + m["rect"][3] for m in marks) + CROP_MARGIN
    left, right = grow_span(left, right, MIN_CROP[0], width)
    top, bottom = grow_span(top, bottom, MIN_CROP[1], height)
    return (left, top, right, bottom)


def grow_span(start: float, end: float, minimum: int, limit: int) -> tuple[int, int]:
    """Widen [start, end) around its centre to at least minimum, kept in [0, limit)."""
    size = max(end - start, min(minimum, limit))
    start = (start + end) / 2 - size / 2
    start = min(max(0, start), limit - size)
    return int(max(0, start)), int(min(limit, start + size))


def scaled(image: Image.Image, box, scale: int) -> Image.Image:
    if box:
        image = image.crop(box)
    return image.resize((image.width * scale, image.height * scale), Image.NEAREST)


def draw_marks(image: Image.Image, marks: list, box, scale: int) -> None:
    draw = ImageDraw.Draw(image)
    offset_x, offset_y = (box[0], box[1]) if box else (0, 0)
    line = max(2, scale)
    label_font = font(9 * scale)
    for mark in marks:
        x, y, w, h = mark["rect"]
        left, top = (x - offset_x) * scale, (y - offset_y) * scale
        right, bottom = left + w * scale - 1, top + h * scale - 1
        draw.rectangle((left, top, right, bottom), outline=RED, width=line)
        if not mark["label"]:
            continue
        text_box = draw.textbbox((0, 0), mark["label"], font=label_font)
        badge_w = text_box[2] - text_box[0] + 4 * scale
        badge_h = text_box[3] - text_box[1] + 3 * scale
        if top - badge_h >= 0:
            badge_top = top - badge_h
        elif bottom + 1 + badge_h <= image.height:
            badge_top = bottom + 1
        else:
            badge_top = top
        draw.rectangle((left, badge_top, left + badge_w, badge_top + badge_h), fill=RED)
        draw.text((left + 2 * scale - text_box[0], badge_top + 1.5 * scale - text_box[1]),
                  mark["label"], font=label_font, fill=WHITE)


def with_header(image: Image.Image, text: str, scale: int) -> Image.Image:
    header_font = font(8 * scale)
    height = 14 * scale
    result = Image.new("RGB", (image.width, image.height + height), HEADER_BG)
    result.paste(image, (0, height))
    draw = ImageDraw.Draw(result)
    while len(text) > 1 and draw.textlength(text, font=header_font) > image.width - 8 * scale:
        text = text[:-2] + "…"
    draw.text((4 * scale, 3 * scale), text, font=header_font, fill=WHITE)
    return result


def join(before: Image.Image, after: Image.Image, scale: int) -> Image.Image:
    gap = 4 * scale
    if after.width <= SIDE_BY_SIDE_MAX_WIDTH:
        result = Image.new("RGB", (before.width + gap + after.width, max(before.height, after.height)), WHITE)
        result.paste(before, (0, 0))
        result.paste(after, (before.width + gap, 0))
    else:
        result = Image.new("RGB", (max(before.width, after.width), before.height + gap + after.height), WHITE)
        result.paste(before, (0, 0))
        result.paste(after, (0, before.height + gap))
    return result


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--after", required=True, type=Path)
    parser.add_argument("--before", type=Path)
    parser.add_argument("--out", required=True, type=Path)
    parser.add_argument("--scale", type=int, default=3)
    parser.add_argument("--after-label", default="After")
    parser.add_argument("--before-label", default="Before")
    args = parser.parse_args()

    after = load_manifest(args.after)
    before = load_manifest(args.before) if args.before else {"shots": []}
    before_by_name = {shot["name"]: shot for shot in before["shots"]}
    args.out.mkdir(parents=True, exist_ok=True)

    problems = [f"after run: {e}" for e in after.get("errors", [])]
    problems += [f"before run: {e}" for e in before.get("errors", []) if "off screen" not in e]
    lines = []
    for shot in after["shots"]:
        old = before_by_name.get(shot["name"])
        box = crop_box(shot, shot["marks"] + (old["marks"] if old else []))
        image = scaled(Image.open(args.after / shot["file"]).convert("RGB"), box, args.scale)
        draw_marks(image, shot["marks"], box, args.scale)
        for path in shot["missing"]:
            problems.append(f"{shot['name']}: mark target {path} does not exist in the after run")
        for mark in shot["marks"]:
            if mark.get("clipped"):
                problems.append(f"{shot['name']}: box {mark['target']} is cut off at the screen edge; move the player")
        if shot.get("crop") and not shot["marks"]:
            problems.append(f"{shot['name']}: crop asked but no boxes; the full frame is used")
        if old:
            old_image = scaled(Image.open(args.before / old["file"]).convert("RGB"), box, args.scale)
            draw_marks(old_image, old["marks"], box, args.scale)
            image = join(with_header(old_image, args.before_label, args.scale),
                         with_header(image, args.after_label, args.scale), args.scale)
        elif args.before:
            problems.append(f"{shot['name']}: no shot with this name in the before run")
        image.save(args.out / shot["file"])
        lines += [f"**Screenshot: {shot['caption'] or shot['name']}**", f"![{shot['name']}]({shot['file']})", ""]

    (args.out / "evidence.md").write_text("\n".join(lines))
    print(f"compose.py: {len(after['shots'])} image(s) in {args.out}")
    for problem in problems:
        print(f"compose.py: check: {problem}", file=sys.stderr)


if __name__ == "__main__":
    main()
