"""Deterministic brand asset generator for HEUREKA (Sky Visual Thesis).

Generates:
  - assets/images/app_icon.png (1024x1024 RGB)
  - assets/images/splash_logo.png (1024x1024 RGBA)
  - assets/images/splash_logo_android12.png (1152x1152 RGBA, safe-zone centered)
"""

from __future__ import annotations

from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
IMG_DIR = ROOT / "assets" / "images"


def lerp_color(
    c1: tuple[int, int, int], c2: tuple[int, int, int], t: float
) -> tuple[int, int, int]:
    return (
        int(c1[0] + (c2[0] - c1[0]) * t),
        int(c1[1] + (c2[1] - c1[1]) * t),
        int(c1[2] + (c2[2] - c1[2]) * t),
    )


def render_sky_background(size: int) -> Image.Image:
    # Exact HeurekaTokens / UniverseThemeData.sky gradient
    top = (0xC9, 0xE3, 0xEE)
    mid = (0xE8, 0xF3, 0xF5)
    bot = (0xF8, 0xF4, 0xEA)

    img = Image.new("RGBA", (size, size))
    px = img.load()
    for y in range(size):
        t = y / max(1, size - 1)
        if t <= 0.56:
            c = lerp_color(top, mid, t / 0.56)
        else:
            c = lerp_color(mid, bot, (t - 0.56) / 0.44)
        for x in range(size):
            px[x, y] = (*c, 255)

    # Soft warm horizon glow
    glow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse(
        [
            int(-size * 0.15),
            int(size * 0.62),
            int(size * 1.15),
            int(size * 1.05),
        ],
        fill=(0xFF, 0xF8, 0xE8, 125),
    )
    glow = glow.filter(ImageFilter.GaussianBlur(radius=size * 0.09))
    return Image.alpha_composite(img, glow)


def draw_mark(canvas: Image.Image, center_x: float, center_y: float, scale: float) -> Image.Image:
    size = canvas.size[0]

    # Subtle constellation arc behind cloud
    constellation = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    cd = ImageDraw.Draw(constellation)
    nodes = [
        (center_x - 0.92 * scale, center_y - 0.52 * scale),
        (center_x - 0.48 * scale, center_y - 0.88 * scale),
        (center_x + 0.52 * scale, center_y - 0.78 * scale),
        (center_x + 0.94 * scale, center_y - 0.36 * scale),
    ]
    for i in range(len(nodes) - 1):
        cd.line(
            [nodes[i], nodes[i + 1]],
            fill=(0x4D, 0x82, 0x9C, 78),
            width=max(2, int(scale * 0.022)),
        )
    for nx, ny in nodes:
        r = scale * 0.042
        cd.ellipse(
            [nx - r, ny - r, nx + r, ny + r],
            fill=(0x2E, 0x61, 0x7A, 155),
        )
    canvas = Image.alpha_composite(canvas, constellation)

    # 5-lobe cloud silhouette (same harmonic proportions as UniversePainter)
    lobes = [
        (0.0, 0.16, 1.80, 1.00),
        (-0.62, 0.02, 0.98, 0.88),
        (0.64, 0.05, 0.92, 0.84),
        (-0.22, -0.36, 1.02, 0.94),
        (0.30, -0.24, 0.88, 0.80),
    ]

    # Soft offset shadow
    shadow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    for lx, ly, w, h in lobes:
        cx = center_x + lx * scale
        cy = center_y + (ly + 0.09) * scale
        rx = w * scale * 0.5
        ry = h * scale * 0.5
        sd.ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=(0x4D, 0x78, 0x90, 56))
    shadow = shadow.filter(ImageFilter.GaussianBlur(radius=scale * 0.08))
    canvas = Image.alpha_composite(canvas, shadow)

    # Luminous white cloud body
    cloud = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    cld = ImageDraw.Draw(cloud)
    for lx, ly, w, h in lobes:
        cx = center_x + lx * scale
        cy = center_y + ly * scale
        rx = w * scale * 0.5
        ry = h * scale * 0.5
        cld.ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=(0xFB, 0xFD, 0xFE, 250))
    canvas = Image.alpha_composite(canvas, cloud)

    # Warm ochre emergence spark nested cleanly at cloud crest
    spark = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    spd = ImageDraw.Draw(spark)
    sx = center_x + 0.06 * scale
    sy = center_y - 0.02 * scale
    outer = scale * 0.25
    inner = scale * 0.068
    star = [
        (sx, sy - outer),
        (sx + inner, sy - inner),
        (sx + outer, sy),
        (sx + inner, sy + inner),
        (sx, sy + outer),
        (sx - inner, sy + inner),
        (sx - outer, sy),
        (sx - inner, sy - inner),
    ]
    spd.polygon(star, fill=(0xD5, 0xAA, 0x70, 245))
    # Tiny deep-ink core dot for editorial focus
    cr = scale * 0.042
    spd.ellipse([sx - cr, sy - cr, sx + cr, sy + cr], fill=(0x17, 0x32, 0x4A, 230))
    canvas = Image.alpha_composite(canvas, spark)
    return canvas


def main() -> None:
    IMG_DIR.mkdir(parents=True, exist_ok=True)

    # Render at 2x and downsample with LANCZOS for crisp anti-aliasing
    work = 2048
    icon_bg = render_sky_background(work)
    icon_hi = draw_mark(icon_bg, work * 0.5, work * 0.54, work * 0.31)
    icon = icon_hi.resize((1024, 1024), Image.Resampling.LANCZOS).convert("RGB")
    icon.save(IMG_DIR / "app_icon.png", format="PNG")

    splash_blank = Image.new("RGBA", (work, work), (0, 0, 0, 0))
    splash_hi = draw_mark(splash_blank, work * 0.5, work * 0.53, work * 0.30)
    splash = splash_hi.resize((1024, 1024), Image.Resampling.LANCZOS)
    splash.save(IMG_DIR / "splash_logo.png", format="PNG")

    a12_blank = Image.new("RGBA", (work, work), (0, 0, 0, 0))
    a12_hi = draw_mark(a12_blank, work * 0.5, work * 0.52, work * 0.22)
    a12 = a12_hi.resize((1152, 1152), Image.Resampling.LANCZOS)
    a12.save(IMG_DIR / "splash_logo_android12.png", format="PNG")

    print("Generated app_icon.png, splash_logo.png, splash_logo_android12.png")


if __name__ == "__main__":
    main()
