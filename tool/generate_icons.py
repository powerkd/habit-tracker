#!/usr/bin/env python3
"""Generate Daymark app icons for Windows, Android and iOS.

Pure standard library (no Pillow) so it runs on any CI runner with
Python 3. Binary icons are not committed to this repo (text-only
snapshot pushes); tool/bootstrap_platform_assets.sh runs this script
after restoring the platform scaffolding so every build gets the
real icon instead of the Flutter default.

Design "Horizon": deep ink rounded square, a thin off-white horizon
line, a muted terracotta half-sun resting on it, and two faint
reflection lines below. Low-key, no checkmark.
Source of truth for the artwork is assets/icon.svg; keep both in sync.
"""

import math
import os
import struct
import sys
import zlib

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

INK = (35, 42, 51)         # #232A33
HORIZON = (216, 210, 200)  # soft off-white
SUN = (201, 154, 104)      # muted terracotta
REFLECTION = (120, 128, 138)

HORIZON_Y = 0.55
HORIZON_HALF = 0.25        # line spans x 0.25..0.75
HORIZON_WIDTH = 0.014
SUN_RADIUS = 0.085
# (y, half-length, alpha) faint reflection lines below the horizon.
REFLECTIONS = [(0.628, 0.062, 0.55), (0.678, 0.038, 0.38)]
CORNER_RADIUS = 0.225


def _dist_to_segment(px, py, ax, ay, bx, by):
    dx, dy = bx - ax, by - ay
    length_sq = dx * dx + dy * dy
    t = 0.0 if length_sq == 0 else max(
        0.0, min(1.0, ((px - ax) * dx + (py - ay) * dy) / length_sq))
    cx, cy = ax + t * dx, ay + t * dy
    return math.hypot(px - cx, py - cy)


def _inside_rounded(x, y, radius):
    """Signed distance to a unit rounded square; negative is inside."""
    qx = abs(x - 0.5) - (0.5 - radius)
    qy = abs(y - 0.5) - (0.5 - radius)
    outside = math.hypot(max(qx, 0.0), max(qy, 0.0))
    inside = min(max(qx, qy), 0.0)
    return outside + inside - radius


def render(size, rounded=True, foreground_only=False):
    """Render RGBA pixels (bytes) at `size` x `size` with 2x2 AA."""
    pixels = bytearray(size * size * 4)
    aa = 1.5 / size  # anti-alias band in unit space
    # Large masters are box-downscaled for every smaller size, which
    # anti-aliases on its own; only small direct renders need 2x2 AA.
    offsets = (0.5,) if size >= 256 else (0.25, 0.75)
    samples = len(offsets) * len(offsets)
    for row in range(size):
        for col in range(size):
            r = g = b = a = 0.0
            for sy in offsets:
                for sx in offsets:
                    x = (col + sx) / size
                    y = (row + sy) / size
                    pr, pg, pb, pa = _sample(x, y, rounded, foreground_only, aa)
                    r += pr * pa
                    g += pg * pa
                    b += pb * pa
                    a += pa
            i = (row * size + col) * 4
            if a > 0:
                pixels[i] = round(r / a)
                pixels[i + 1] = round(g / a)
                pixels[i + 2] = round(b / a)
                pixels[i + 3] = round(a / samples * 255)
    return bytes(pixels)


def _sample(x, y, rounded, foreground_only, aa):
    if foreground_only:
        # Adaptive-icon foreground: transparent, artwork scaled into
        # the safe zone (center 66%).
        x = 0.5 + (x - 0.5) / 0.72
        y = 0.5 + (y - 0.5) / 0.72
        base = (0, 0, 0, 0.0)
    else:
        base = (*INK, 1.0)
        if rounded:
            d = _inside_rounded(x, y, CORNER_RADIUS)
            alpha = max(0.0, min(1.0, 0.5 - d / aa))
            if alpha <= 0:
                return (0, 0, 0, 0.0)
            base = (base[0], base[1], base[2], alpha)

    alpha = base[3] if not foreground_only else 1.0
    # Terracotta half-sun resting on the horizon.
    if y <= HORIZON_Y and math.hypot(x - 0.5, y - HORIZON_Y) <= SUN_RADIUS:
        return (*SUN, alpha)
    # Off-white horizon line.
    if abs(y - HORIZON_Y) <= HORIZON_WIDTH / 2 and abs(x - 0.5) <= HORIZON_HALF:
        return (*HORIZON, alpha)
    # Faint reflections, blended over the ink (or kept translucent
    # on the adaptive foreground).
    for ry, half, strength in REFLECTIONS:
        if abs(y - ry) <= HORIZON_WIDTH / 2 and abs(x - 0.5) <= half:
            if foreground_only:
                return (*REFLECTION, strength)
            return tuple(
                REFLECTION[i] * strength + INK[i] * (1 - strength)
                for i in range(3)) + (alpha,)
    return base


def downscale(pixels, src, dst):
    """Box-downscale RGBA bytes from src x src to dst x dst."""
    if src == dst:
        return pixels
    out = bytearray(dst * dst * 4)
    scale = src / dst
    for row in range(dst):
        y0, y1 = int(row * scale), max(int((row + 1) * scale), int(row * scale) + 1)
        for col in range(dst):
            x0 = int(col * scale)
            x1 = max(int((col + 1) * scale), x0 + 1)
            r = g = b = a = 0
            for yy in range(y0, min(y1, src)):
                base = yy * src * 4
                for xx in range(x0, min(x1, src)):
                    i = base + xx * 4
                    alpha = pixels[i + 3]
                    r += pixels[i] * alpha
                    g += pixels[i + 1] * alpha
                    b += pixels[i + 2] * alpha
                    a += alpha
            i = (row * dst + col) * 4
            if a > 0:
                out[i] = r // a
                out[i + 1] = g // a
                out[i + 2] = b // a
                out[i + 3] = a // ((y1 - y0) * (x1 - x0))
    return bytes(out)


def png_bytes(pixels, size):
    def chunk(tag, data):
        return (struct.pack(">I", len(data)) + tag + data
                + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF))

    raw = bytearray()
    stride = size * 4
    for row in range(size):
        raw.append(0)
        raw.extend(pixels[row * stride:(row + 1) * stride])
    return (b"\x89PNG\r\n\x1a\n"
            + chunk(b"IHDR", struct.pack(">IIBBBBB", size, size, 8, 6, 0, 0, 0))
            + chunk(b"IDAT", zlib.compress(bytes(raw), 9))
            + chunk(b"IEND", b""))


def write_png(path, pixels, size):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as f:
        f.write(png_bytes(pixels, size))
    print(f"icon {os.path.relpath(path, ROOT)} ({size}x{size})")


def write_ico(path, sizes):
    entries = []
    blobs = []
    offset = 6 + 16 * len(sizes)
    for size in sizes:
        blob = png_bytes(render(size, rounded=True), size)
        entries.append(struct.pack(
            "<BBBBHHII", size % 256, size % 256, 0, 0, 1, 32,
            len(blob), offset))
        blobs.append(blob)
        offset += len(blob)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as f:
        f.write(struct.pack("<HHH", 0, 1, len(sizes)))
        for entry in entries:
            f.write(entry)
        for blob in blobs:
            f.write(blob)
    print(f"icon {os.path.relpath(path, ROOT)} (ico {sizes})")


def main():
    # Render each target size directly: faster than downscaling a
    # 1024 master for every output, and 2x2 AA covers small sizes.
    write_ico(os.path.join(ROOT, "windows/runner/resources/app_icon.ico"),
              [16, 24, 32, 48, 64, 128, 256])

    densities = {"mdpi": 48, "hdpi": 72, "xhdpi": 96,
                 "xxhdpi": 144, "xxxhdpi": 192}
    for name, size in densities.items():
        write_png(os.path.join(
            ROOT, f"android/app/src/main/res/mipmap-{name}/ic_launcher.png"),
            render(size, rounded=True), size)
        fg_size = round(size * 2.25)
        write_png(os.path.join(
            ROOT,
            f"android/app/src/main/res/mipmap-{name}/ic_launcher_foreground.png"),
            render(fg_size, foreground_only=True), fg_size)

    ios_icons = {
        "Icon-App-20x20@1x.png": 20, "Icon-App-20x20@2x.png": 40,
        "Icon-App-20x20@3x.png": 60, "Icon-App-29x29@1x.png": 29,
        "Icon-App-29x29@2x.png": 58, "Icon-App-29x29@3x.png": 87,
        "Icon-App-40x40@1x.png": 40, "Icon-App-40x40@2x.png": 80,
        "Icon-App-40x40@3x.png": 120, "Icon-App-60x60@2x.png": 120,
        "Icon-App-60x60@3x.png": 180, "Icon-App-76x76@1x.png": 76,
        "Icon-App-76x76@2x.png": 152, "Icon-App-83.5x83.5@2x.png": 167,
        "Icon-App-1024x1024@1x.png": 1024,
    }
    for filename, size in ios_icons.items():
        write_png(os.path.join(
            ROOT, "ios/Runner/Assets.xcassets/AppIcon.appiconset", filename),
            render(size, rounded=False), size)

    if "--preview" in sys.argv:
        path = sys.argv[sys.argv.index("--preview") + 1]
        write_png(path, render(512, rounded=True), 512)


if __name__ == "__main__":
    main()
