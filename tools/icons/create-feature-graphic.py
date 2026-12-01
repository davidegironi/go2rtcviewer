from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont


ROOT = Path(__file__).resolve().parent
OUTPUT = ROOT / "generated" / "feature-graphic.png"
ICON = ROOT / "generated" / "icon.png"
SCALE = 2
WIDTH, HEIGHT = 1024, 500


def px(value: float) -> int:
    return round(value * SCALE)


def font(size: int, bold: bool = False) -> ImageFont.FreeTypeFont:
    name = "segoeuib.ttf" if bold else "segoeui.ttf"
    path = Path("C:/Windows/Fonts") / name
    if path.exists():
        return ImageFont.truetype(str(path), px(size))
    return ImageFont.load_default(size=px(size))


def main() -> None:
    if not ICON.is_file():
        raise FileNotFoundError(
            f"Icon not found: {ICON}. Run the icon conversion script first."
        )

    width, height = px(WIDTH), px(HEIGHT)
    image = Image.new("RGB", (width, height))
    pixels = image.load()
    start = (250, 247, 245)
    end = (255, 237, 233)
    for y in range(height):
        blend = y / (height - 1)
        color = tuple(round(a + (b - a) * blend) for a, b in zip(start, end))
        ImageDraw.Draw(image).line((0, y, width, y), fill=color)

    draw = ImageDraw.Draw(image, "RGBA")
    draw.ellipse(
        (px(-160), px(-205), px(400), px(355)),
        fill=(255, 255, 255, 105),
    )
    draw.ellipse(
        (px(720), px(-300), px(1170), px(150)),
        fill=(239, 42, 55, 12),
    )
    draw.ellipse(
        (px(65), px(67), px(402), px(404)),
        outline=(222, 29, 45, 28),
        width=px(1),
    )
    draw.ellipse(
        (px(82), px(84), px(385), px(387)),
        outline=(222, 29, 45, 18),
        width=px(1),
    )

    shadow = Image.new("RGBA", (width, height))
    shadow_draw = ImageDraw.Draw(shadow)
    shadow_draw.rounded_rectangle(
        (px(93), px(91), px(379), px(377)),
        radius=px(38),
        fill=(30, 20, 20, 34),
    )
    shadow = shadow.filter(ImageFilter.GaussianBlur(px(18)))
    image = Image.alpha_composite(image.convert("RGBA"), shadow)
    draw = ImageDraw.Draw(image, "RGBA")

    draw.rounded_rectangle(
        (px(88), px(82), px(374), px(368)),
        radius=px(34),
        fill=(255, 255, 255, 245),
        outline=(255, 255, 255, 255),
        width=px(1),
    )
    icon = Image.open(ICON).convert("RGBA")
    icon.thumbnail((px(260), px(260)), Image.Resampling.LANCZOS)
    icon_x = px(101) + (px(260) - icon.width) // 2
    icon_y = px(95) + (px(260) - icon.height) // 2
    image.alpha_composite(icon, (icon_x, icon_y))

    draw = ImageDraw.Draw(image, "RGBA")
    draw.rounded_rectangle(
        (px(430), px(79), px(443), px(82)),
        radius=px(2),
        fill=(222, 29, 45, 255),
    )
    draw.text(
        (px(453), px(66)),
        "GO2RTC CAMERA VIEWER",
        font=font(13, bold=True),
        fill=(117, 70, 68, 255),
        stroke_width=0,
    )

    headline = font(49, bold=True)
    draw.text(
        (px(430), px(111)),
        "Every camera.",
        font=headline,
        fill=(38, 29, 30, 255),
    )
    draw.text(
        (px(430), px(170)),
        "One clear view.",
        font=headline,
        fill=(211, 31, 47, 255),
    )

    body = font(17)
    draw.text(
        (px(432), px(246)),
        "Connect your go2rtc servers and watch live",
        font=body,
        fill=(91, 77, 77, 255),
    )
    draw.text(
        (px(432), px(272)),
        "WebRTC streams, all in one clear view.",
        font=body,
        fill=(91, 77, 77, 255),
    )

    badges = [
        ("LIVE WEBRTC", 133),
        ("MULTI-SERVER", 148),
        ("CAMERA SEARCH", 158),
    ]
    x = 430
    for label, badge_width in badges:
        draw.rounded_rectangle(
            (px(x), px(341), px(x + badge_width), px(377)),
            radius=px(18),
            fill=(255, 255, 255, 190),
            outline=(228, 213, 210, 220),
            width=px(1),
        )
        draw.ellipse(
            (px(x + 13), px(356), px(x + 19), px(362)),
            fill=(222, 29, 45, 255),
        )
        draw.text(
            (px(x + 26), px(349)),
            label,
            font=font(11, bold=True),
            fill=(74, 57, 57, 255),
        )
        x += badge_width + 9

    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    image.convert("RGB").resize((WIDTH, HEIGHT), Image.Resampling.LANCZOS).save(
        OUTPUT, format="PNG", optimize=True
    )


if __name__ == "__main__":
    main()
