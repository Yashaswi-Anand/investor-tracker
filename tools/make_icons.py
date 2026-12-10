"""
Generate every app and website icon from the brand mark.

The icons used to be opaque binaries with no source, so when the brand
changed they silently kept the old one. This script IS their source: run it
after changing the mark or the brand colours, and commit what it writes.

    python tools/make_icons.py

The mark: three rising candlesticks, the newest and brightest one the fresh
listing. brand/logo/ipo-investor-mark.svg is the same drawing as a vector,
and web/app/components/Logo.jsx draws it inline for the site header.

The colours mirror web/app/globals.css (--brand-grad, --on-brand) and the
app's BrandColors.primaryOnDark. PNG pixels cannot read a CSS variable, so
they are repeated here; if the palette moves, change it there and re-run.

Not touched: the Diwali and New Year launcher icons, which are their own
designs, and the iOS launch image, which is still Flutter's blank default.
"""

import os

from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.normpath(os.path.join(os.path.dirname(__file__), ".."))

# --brand-grad, 120deg: #2e728b 0% -> #0f5d7a 48% -> #0b3f53 100%
GRADIENT = ((0x2E, 0x72, 0x8B), (0x0F, 0x5D, 0x7A), (0x0B, 0x3F, 0x53))
GRADIENT_MID = 0.48
ON_BRAND = (0xF2, 0xF6, 0xF7)  # --on-brand
SKY = (0x52, 0xB2, 0xD5)  # BrandColors.primaryOnDark
MIST = (0xA9, 0xDC, 0xEE)  # between the two

# The mark in a 1024 box: (centre x, wick top, wick bottom, body top, body
# bottom). Bodies are 123 wide; wicks 25. Oldest candle first.
CANDLES = [
    (308.2, 512.0, 814.4, 579.2, 747.2),
    (512.0, 377.6, 713.6, 444.8, 646.4),
    (715.8, 199.4, 600.3, 266.6, 533.4),
]
BODY_W, WICK_W, BODY_R = 123.2, 24.6, 24.6
# The mark's real bounds, so it can be centred optically, not by its box.
MARK_X0, MARK_X1 = 308.2 - BODY_W / 2, 715.8 + BODY_W / 2
MARK_Y0, MARK_Y1 = 199.4 - WICK_W / 2, 814.4 + WICK_W / 2

# On the brand ground: the oldest candle faint, the newest bright, as on a
# chart. One alpha per candle; the colours stay inside the brand palette.
ON_TILE = [(SKY, 150), (MIST, 225), (ON_BRAND, 255)]
# Single-colour uses (notification icon, Android monochrome): alpha only.
MONO = [(ON_BRAND, 120), (ON_BRAND, 190), (ON_BRAND, 255)]

# Drawn at 4x then downsampled: PIL has no antialiasing on shapes.
SUPERSAMPLE = 4


def gradient(size):
    """The 120-degree brand gradient, as an image."""
    image = Image.new("RGB", (size, size))
    pixels = image.load()
    for y in range(size):
        for x in range(size):
            t = ((x + y) / (2 * (size - 1))) if size > 1 else 0.0
            if t < GRADIENT_MID:
                a, b, local = GRADIENT[0], GRADIENT[1], t / GRADIENT_MID
            else:
                a, b = GRADIENT[1], GRADIENT[2]
                local = (t - GRADIENT_MID) / (1 - GRADIENT_MID)
            pixels[x, y] = tuple(
                round(a[i] + (b[i] - a[i]) * local) for i in range(3)
            )
    return image


def mark(size, span, colours, glow=False):
    """The candles on a transparent layer, fitted into `span` of `size`."""
    layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    scale = span / max(MARK_X1 - MARK_X0, MARK_Y1 - MARK_Y0)
    ox = (size - (MARK_X1 - MARK_X0) * scale) / 2 - MARK_X0 * scale
    oy = (size - (MARK_Y1 - MARK_Y0) * scale) / 2 - MARK_Y0 * scale

    def px(x, y):
        return x * scale + ox, y * scale + oy

    if glow:
        # A soft light behind the newest candle, like the latest tick lit up.
        halo = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        cx, cy = px(715.8, 400)
        r = 190 * scale
        ImageDraw.Draw(halo).ellipse(
            (cx - r, cy - r, cx + r, cy + r), fill=SKY + (120,)
        )
        layer = Image.alpha_composite(
            layer, halo.filter(ImageFilter.GaussianBlur(r * 0.45))
        )

    # Each candle on its own layer and composited: ImageDraw replaces pixels
    # rather than blending, so a translucent wick drawn straight over its
    # body would punch a hole through it.
    for (x, wt, wb, bt, bb), (rgb, alpha) in zip(CANDLES, colours):
        candle = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        draw = ImageDraw.Draw(candle)
        x0, y0 = px(x - WICK_W / 2, wt - WICK_W / 2)
        x1, y1 = px(x + WICK_W / 2, wb + WICK_W / 2)
        draw.rounded_rectangle((x0, y0, x1, y1), radius=(x1 - x0) / 2, fill=rgb + (255,))
        x0, y0 = px(x - BODY_W / 2, bt)
        x1, y1 = px(x + BODY_W / 2, bb)
        draw.rounded_rectangle((x0, y0, x1, y1), radius=BODY_R * scale, fill=rgb + (255,))
        candle.putalpha(candle.getchannel("A").point(lambda a: a * alpha // 255))
        layer = Image.alpha_composite(layer, candle)
    return layer


def tile(size, inset=0.2, rounded=True, sheen=True):
    """The full icon: brand gradient, candles, optional rounded corners."""
    big = size * SUPERSAMPLE
    icon = gradient(big).convert("RGBA")
    if sheen:
        # A faint light from the top left, so the tile reads as an object.
        light = Image.new("RGBA", (big, big), (0, 0, 0, 0))
        ImageDraw.Draw(light).ellipse(
            (-big * 0.35, -big * 0.45, big * 0.75, big * 0.55),
            fill=(255, 255, 255, 30),
        )
        icon = Image.alpha_composite(
            icon, light.filter(ImageFilter.GaussianBlur(big * 0.12))
        )
    icon = Image.alpha_composite(
        icon, mark(big, big * (1 - 2 * inset), ON_TILE, glow=True)
    )
    if rounded:
        mask = Image.new("L", (big, big), 0)
        ImageDraw.Draw(mask).rounded_rectangle(
            (0, 0, big - 1, big - 1), radius=round(big * 0.22), fill=255
        )
        icon.putalpha(mask)
    return icon.resize((size, size), Image.LANCZOS)


def glyph(size, span_fraction, colours, glow=False):
    """The candles alone on transparency, e.g. an adaptive foreground."""
    big = size * SUPERSAMPLE
    return mark(big, big * span_fraction, colours, glow).resize(
        (size, size), Image.LANCZOS
    )


def save(image, *parts):
    path = os.path.join(ROOT, *parts)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    image.save(path, "PNG", optimize=True)
    print(f"  wrote {os.path.relpath(path, ROOT)}  {image.size[0]}x{image.size[1]}")


def size_of(*parts):
    """Keep each platform file at the size it already has."""
    with Image.open(os.path.join(ROOT, *parts)) as existing:
        return existing.size[0]


def main():
    # Website: favicon, PWA and Apple icons. The app also shows icon-512 as
    # its logo, through app_logo in app-config.json.
    web = ("web", "public", "icons")
    save(tile(192), *web, "icon-192.png")
    save(tile(512), *web, "icon-512.png")
    # Maskable: Android crops to a circle over the middle 80%, so the mark
    # sits smaller and the tile is square, with no corners to cut.
    save(tile(512, inset=0.3, rounded=False), *web, "icon-maskable-512.png")
    save(tile(180, rounded=False), *web, "apple-touch-icon.png")
    save(tile(48, inset=0.16), *web, "favicon.png")

    # The app's bundled logo, shown before (and instead of) the remote one.
    save(tile(512), "mobile", "assets", "images", "logo.png")

    # Android launcher. Legacy launchers use ic_launcher as is; Android 8+
    # composes ic_launcher_foreground over the solid ic_launcher_background
    # colour and masks it, keeping only the middle 66 of 108 dp, so the
    # candles stay well inside that. Monochrome (themed icons) reuses the
    # foreground's alpha, which is why the candles keep their fade there.
    res = ("mobile", "android", "app", "src", "main", "res")
    for density in ("mdpi", "hdpi", "xhdpi", "xxhdpi", "xxxhdpi"):
        folder = f"mipmap-{density}"
        n = size_of(*res, folder, "ic_launcher.png")
        save(tile(n, inset=0.18), *res, folder, "ic_launcher.png")
        n = size_of(*res, folder, "ic_launcher_foreground.png")
        save(glyph(n, 0.46, ON_TILE, glow=True), *res, folder, "ic_launcher_foreground.png")

        folder = f"drawable-{density}"
        # The native splash logo, handed over to the Flutter splash.
        n = size_of(*res, folder, "launch_logo.png")
        save(tile(n), *res, folder, "launch_logo.png")
        # Status-bar notification icon: Android paints it from alpha alone.
        n = size_of(*res, folder, "ic_stat_notify.png")
        save(glyph(n, 0.84, MONO), *res, folder, "ic_stat_notify.png")

    # iOS app icons: opaque and square; iOS rounds the corners itself.
    ios = ("mobile", "ios", "Runner", "Assets.xcassets", "AppIcon.appiconset")
    folder = os.path.join(ROOT, *ios)
    for name in sorted(os.listdir(folder)):
        if name.endswith(".png"):
            n = size_of(*ios, name)
            save(tile(n, inset=0.18, rounded=False).convert("RGB"), *ios, name)


if __name__ == "__main__":
    main()
