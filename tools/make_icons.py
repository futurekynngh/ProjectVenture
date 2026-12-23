#!/usr/bin/env python3
"""Generate app icons + launch screens as PNGs using only the stdlib.
Run in CI before export so binary assets don't need to live in git."""
import os, struct, zlib

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "assets")
os.makedirs(OUT, exist_ok=True)

def png(path, w, h, pixel):
    raw = bytearray()
    for y in range(h):
        raw.append(0)
        for x in range(w):
            raw.extend(pixel(x, y, w, h))
    def chunk(tag, data):
        c = struct.pack(">I", len(data)) + tag + data
        return c + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)
    data = (b"\x89PNG\r\n\x1a\n"
            + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0))
            + chunk(b"IDAT", zlib.compress(bytes(raw), 6))
            + chunk(b"IEND", b""))
    with open(path, "wb") as f:
        f.write(data)
    print("wrote", path)

BUILDINGS = [(242,183,5),(255,255,255),(228,87,46),(42,157,143)]
HEIGHTS = [0.35,0.50,0.65,0.42]

def pixel(x, y, w, h):
    # deep green background
    r, g, b = 11, 61, 46
    bw = w // 8
    for i, col in enumerate(BUILDINGS):
        bx = w // 8 + i * (bw + w // 32)
        bh = int(h * HEIGHTS[i])
        if bx <= x < bx + bw and y >= h - bh:
            return bytes(col)
    # rising white line
    t = x / max(w, 1)
    line_y = h * (0.55 - 0.41 * t)
    if abs(y - line_y) < max(3, h // 60):
        return bytes((255, 255, 255))
    return bytes((r, g, b))

for s in (120, 152, 167, 180, 1024):
    png(os.path.join(OUT, f"icon_{s}.png"), s, s, pixel)
png(os.path.join(OUT, "launch_landscape.png"), 2048, 1536, pixel)
png(os.path.join(OUT, "launch_portrait.png"), 1536, 2048, pixel)
