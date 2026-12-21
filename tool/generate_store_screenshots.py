#!/usr/bin/env python3
"""Generate crisp 1320x2868 (App Store 6.9-inch iPhone) marketing screenshots
for HEUREKA: Idea Sky from captured simulator renders."""

from __future__ import annotations

from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter, ImageFont

W, H = 1320, 2868
SCRATCH = Path("/Users/hdchom4/.gemini/antigravity/brain/e5bbdada-8040-4a4d-b774-a38b52a41522/scratch")
OUT_DIR = SCRATCH / "store_screenshots"
UPLOADS_DIR = Path("/Users/hdchom4/.gemini/antigravity/brain/e5bbdada-8040-4a4d-b774-a38b52a41522/browser_sandbox/uploads")

FONT_BOLD_CANDIDATES = [
    "/System/Library/Fonts/SFNS.ttf",
    "/System/Library/Fonts/HelveticaNeue.ttc",
    "/Library/Fonts/Arial Bold.ttf",
]
FONT_REG_CANDIDATES = [
    "/System/Library/Fonts/SFNS.ttf",
    "/System/Library/Fonts/HelveticaNeue.ttc",
    "/Library/Fonts/Arial.ttf",
]


def load_font(paths: list[str], size: int, index: int = 0) -> ImageFont.FreeTypeFont:
    for p in paths:
        if Path(p).exists():
            try:
                return ImageFont.truetype(p, size=size, index=index)
            except OSError:
                continue
    return ImageFont.load_default()


def make_sky_gradient(top_rgb: tuple[int, int, int], bottom_rgb: tuple[int, int, int]) -> Image.Image:
    grad = Image.new("RGBA", (1, H))
    px = grad.load()
    for y in range(H):
        t = y / (H - 1)
        r = int(top_rgb[0] + (bottom_rgb[0] - top_rgb[0]) * t)
        g = int(top_rgb[1] + (bottom_rgb[1] - top_rgb[1]) * t)
        b = int(top_rgb[2] + (bottom_rgb[2] - top_rgb[2]) * t)
        px[0, y] = (r, g, b, 255)
    return grad.resize((W, H), Image.Resampling.BILINEAR)


def rounded_mask(size: tuple[int, int], radius: int) -> Image.Image:
    mask = Image.new("L", size, 0)
    d = ImageDraw.Draw(mask)
    d.rounded_rectangle([0, 0, size[0], size[1]], radius=radius, fill=255)
    return mask


def compose_shot(
    src_path: Path,
    out_name: str,
    eyebrow: str,
    headline_lines: list[str],
    subtitle: str,
    top_rgb: tuple[int, int, int] = (205, 232, 245),
    bottom_rgb: tuple[int, int, int] = (252, 248, 240),
) -> None:
    canvas = make_sky_gradient(top_rgb, bottom_rgb)
    draw = ImageDraw.Draw(canvas)

    # Subtle orbital background arcs
    arc_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ad = ImageDraw.Draw(arc_layer)
    ad.ellipse([W - 540, -180, W + 280, 640], outline=(77, 130, 156, 36), width=3)
    ad.ellipse([-260, 120, 440, 820], outline=(213, 170, 112, 34), width=3)
    canvas = Image.alpha_composite(canvas, arc_layer)
    draw = ImageDraw.Draw(canvas)

    # Typography
    eyebrow_font = load_font(FONT_BOLD_CANDIDATES, 32, index=0)
    title_font = load_font(FONT_BOLD_CANDIDATES, 82, index=0)
    sub_font = load_font(FONT_REG_CANDIDATES, 40, index=0)

    ink = (23, 50, 74, 255)
    soft = (82, 107, 126, 255)
    accent = (46, 97, 122, 255)

    # Eyebrow centered
    y = 148
    eb = draw.textbbox((0, 0), eyebrow, font=eyebrow_font)
    draw.text(((W - (eb[2] - eb[0])) / 2, y), eyebrow, font=eyebrow_font, fill=accent)
    y += 62

    # Headline lines centered
    for line in headline_lines:
        bb = draw.textbbox((0, 0), line, font=title_font)
        draw.text(((W - (bb[2] - bb[0])) / 2, y), line, font=title_font, fill=ink)
        y += 98

    y += 14
    sb = draw.textbbox((0, 0), subtitle, font=sub_font)
    draw.text(((W - (sb[2] - sb[0])) / 2, y), subtitle, font=sub_font, fill=soft)

    # Device frame placement
    screen_src = Image.open(src_path).convert("RGBA")
    phone_w = 1004
    phone_h = int(round(phone_w * (screen_src.height / screen_src.width)))
    max_phone_h = 2160
    if phone_h > max_phone_h:
        phone_h = max_phone_h
        phone_w = int(round(phone_h * (screen_src.width / screen_src.height)))

    screen_resized = screen_src.resize((phone_w, phone_h), Image.Resampling.LANCZOS)

    bezel = 22
    frame_w = phone_w + bezel * 2
    frame_h = phone_h + bezel * 2
    fx = (W - frame_w) // 2
    fy = H - frame_h - 86

    # Soft elevated shadow
    shadow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.rounded_rectangle(
        [fx + 6, fy + 26, fx + frame_w + 6, fy + frame_h + 26],
        radius=116,
        fill=(23, 50, 74, 48),
    )
    shadow = shadow.filter(ImageFilter.GaussianBlur(radius=38))
    canvas = Image.alpha_composite(canvas, shadow)

    # Clean titanium-ivory device shell
    shell = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    shd = ImageDraw.Draw(shell)
    shd.rounded_rectangle(
        [fx, fy, fx + frame_w, fy + frame_h],
        radius=112,
        fill=(24, 42, 58, 255),
        outline=(255, 255, 255, 190),
        width=4,
    )
    canvas = Image.alpha_composite(canvas, shell)

    # Paste rounded screen
    mask = rounded_mask((phone_w, phone_h), radius=92)
    canvas.paste(screen_resized, (fx + bezel, fy + bezel), mask)

    out_rgb = canvas.convert("RGB")
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    UPLOADS_DIR.mkdir(parents=True, exist_ok=True)
    out_path = OUT_DIR / out_name
    out_rgb.save(out_path, format="PNG", optimize=True)
    out_rgb.save(UPLOADS_DIR / out_name, format="PNG", optimize=True)
    print(f"Wrote {out_name}: {out_rgb.size} ({out_path.stat().st_size:,} bytes)")


def main() -> None:
    shots = [
        (
            SCRATCH / "playtest_01_live_home.png",
            "shot_1_sky.png",
            "PLAY FIRST · PRODUCE LATER",
            ["A Living Sky Where", "Ideas Collide"],
            "Tap any cloud to blossom related thoughts",
        ),
        (
            SCRATCH / "pt_03_discovery_sheet.png",
            "shot_2_discovery.png",
            "SERENDIPITY ENGINE",
            ["Collide Two Clouds.", "Spark Something New."],
            "Mutate ideas across generations & save favorites",
        ),
        (
            SCRATCH / "pt_04_share_poster_card.png",
            "shot_3_poster.png",
            "SHAREABLE SKY CARDS",
            ["Frame & Share", "Every Breakthrough"],
            "Export crisp 4:5 editorial cards in one tap",
        ),
        (
            SCRATCH / "pt_07_star_map.png",
            "shot_4_constellation.png",
            "YOUR CONSTELLATION",
            ["Watch Your Idea", "Universe Take Shape"],
            "Explore Star Map lineages & kept clouds offline",
        ),
        (
            SCRATCH / "pt_08_forge_page.png",
            "shot_5_forge.png",
            "FORGE · MAKE IT",
            ["Turn Any Spark Into", "A Ready Build Spec"],
            "One-tap 1/3/7-day plan & AI-ready Markdown brief",
        ),
    ]
    for src, out_name, eyebrow, headline, sub in shots:
        compose_shot(src, out_name, eyebrow, headline, sub)


if __name__ == "__main__":
    main()
