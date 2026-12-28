"""Generates Android launcher icons and Play Store graphics.

Run from the repository root with Pillow installed:
    python mobile/tool/generate_brand_assets.py
"""

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
RES = ROOT / "android" / "app" / "src" / "main" / "res"
STORE = ROOT.parent / "docs" / "phase-12" / "store-assets"

PRIMARY = (31, 95, 203, 255)
PRIMARY_LIGHT = (61, 121, 222, 255)
TEAL = (15, 126, 120, 255)
WHITE = (255, 255, 255, 255)


def _mark(draw: ImageDraw.ImageDraw, canvas: int, span: float, include_check: bool) -> None:
    """Draws the house-and-check mark centered in a square canvas."""
    k = (canvas * span) / 760.0

    def p(x: float, y: float) -> tuple[float, float]:
        return (canvas / 2 + (x - 500) * k, canvas / 2 + (y - 500) * k)

    # House body.
    bx0, by0 = p(270, 445)
    bx1, by1 = p(730, 825)
    draw.rounded_rectangle((bx0, by0, bx1, by1), radius=int(50 * k), fill=WHITE)
    # Roof band.
    roof = [
        p(115, 500),
        p(500, 150),
        p(885, 500),
        p(790, 500),
        p(500, 285),
        p(210, 500),
    ]
    draw.polygon(roof, fill=WHITE)
    if include_check:
        points = [p(365, 640), p(455, 740), p(645, 545)]
        width = max(2, int(72 * k))
        draw.line(points, fill=TEAL, width=width, joint="curve")
        r = width / 2
        for x, y in points:
            draw.ellipse((x - r, y - r, x + r, y + r), fill=TEAL)


def legacy_icon(size: int) -> Image.Image:
    scale = 4
    canvas = size * scale
    image = Image.new("RGBA", (canvas, canvas), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle((0, 0, canvas - 1, canvas - 1), radius=int(canvas * 0.22), fill=PRIMARY)
    _mark(draw, canvas, 0.72, include_check=True)
    return image.resize((size, size), Image.LANCZOS)


def adaptive_foreground(size: int, monochrome: bool = False) -> Image.Image:
    scale = 4
    canvas = size * scale
    image = Image.new("RGBA", (canvas, canvas), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)
    _mark(draw, canvas, 0.58, include_check=not monochrome)
    return image.resize((size, size), Image.LANCZOS)


def rounded_master(size: int) -> Image.Image:
    scale = 3
    canvas = size * scale
    image = Image.new("RGBA", (canvas, canvas), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle((0, 0, canvas - 1, canvas - 1), radius=int(canvas * 0.22), fill=PRIMARY)
    _mark(draw, canvas, 0.72, include_check=True)
    return image.resize((size, size), Image.LANCZOS)


def find_font(bold: bool, size: int) -> ImageFont.FreeTypeFont | ImageFont.ImageFont:
    candidates = (
        ["C:/Windows/Fonts/segoeuib.ttf", "C:/Windows/Fonts/arialbd.ttf"]
        if bold
        else ["C:/Windows/Fonts/segoeui.ttf", "C:/Windows/Fonts/arial.ttf"]
    )
    for name in candidates:
        if Path(name).exists():
            return ImageFont.truetype(name, size)
    return ImageFont.load_default()


def feature_graphic() -> Image.Image:
    width, height = 1024, 500
    image = Image.new("RGB", (width, height), PRIMARY)
    draw = ImageDraw.Draw(image)
    # Soft decorative circles on the right.
    draw.ellipse((690, -160, 1230, 380), fill=PRIMARY_LIGHT)
    draw.ellipse((820, 190, 1180, 550), fill=(23, 75, 166))
    icon = rounded_master(170)
    image.paste(icon, (64, 165), icon)
    title = find_font(True, 64)
    subtitle = find_font(False, 30)
    small = find_font(False, 24)
    draw.text((270, 150), "Real Estate CRM", font=title, fill=WHITE)
    draw.text(
        (272, 246),
        "No enquiry is left without a next action.",
        font=subtitle,
        fill=(201, 220, 251),
    )
    draw.text(
        (272, 300),
        "Leads  ·  Follow-ups  ·  Site visits  ·  Properties",
        font=small,
        fill=(201, 220, 251),
    )
    return image


def main() -> None:
    densities = {
        "mdpi": 1.0,
        "hdpi": 1.5,
        "xhdpi": 2.0,
        "xxhdpi": 3.0,
        "xxxhdpi": 4.0,
    }
    for name, factor in densities.items():
        folder = RES / f"mipmap-{name}"
        folder.mkdir(parents=True, exist_ok=True)
        legacy_icon(int(48 * factor)).save(folder / "ic_launcher.png")
        adaptive_size = int(108 * factor)
        adaptive_foreground(adaptive_size).save(folder / "ic_launcher_foreground.png")
        adaptive_foreground(adaptive_size, monochrome=True).save(
            folder / "ic_launcher_monochrome.png"
        )

    anydpi = RES / "mipmap-anydpi-v26"
    anydpi.mkdir(parents=True, exist_ok=True)
    (anydpi / "ic_launcher.xml").write_text(
        """<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
    <monochrome android:drawable="@mipmap/ic_launcher_monochrome" />
</adaptive-icon>
""",
        encoding="utf-8",
    )
    values = RES / "values"
    values.mkdir(parents=True, exist_ok=True)
    (values / "colors.xml").write_text(
        """<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">#1F5FCB</color>
</resources>
""",
        encoding="utf-8",
    )

    STORE.mkdir(parents=True, exist_ok=True)
    rounded_master(512).convert("RGB").save(STORE / "play-icon-512.png")
    feature_graphic().save(STORE / "play-feature-graphic-1024x500.png")
    print("Wrote launcher icons and store graphics.")


if __name__ == "__main__":
    main()
