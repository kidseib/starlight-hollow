#!/usr/bin/env python3
"""Paint the Sunbeam Meadow ground map.

The ground texture is the largest surface in most meadow frames. The previous
map was a hand-painted 2048 px image with soft repeating blobs and a dense
confetti of flower dots; at 5.9 cm per pixel both read as ripple artefacts and
noise rather than grass.

This script repaints it deterministically from the same data the game uses:

* the path polylines in ``world/meadow_world.gd`` (PATHS),
* the pond at (-16, 8) with radii 7.0 x 5.18,
* the world size and UV mapping from ``_build_terrain`` (u = x/SIZE + 0.5).

Run:  python3 tools/art/paint_meadow_ground.py
Out:  assets/nature/meadow_ground.png, assets/nature/meadow_detail.png
"""

from __future__ import annotations

import math
import re
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
WORLD_SIZE = 120.0
SIZE = 2048
POND = (-16.0, 8.0)
POND_RADIUS = (7.0, 5.18)


def read_paths() -> list[list[tuple[float, float]]]:
    source = (ROOT / "world/meadow_world.gd").read_text()
    block = source.split("const PATHS := [", 1)[1].split("\n]", 1)[0]
    lines = re.findall(r"\[(Vector2\([^]]+)\]", block)
    paths = []
    for line in lines:
        points = re.findall(r"Vector2\(([-\d.]+),\s*([-\d.]+)\)", line)
        paths.append([(float(a), float(b)) for a, b in points])
    return paths


def value_noise(freq: int, rng: np.random.Generator, tile: bool) -> np.ndarray:
    """Bilinear value noise over the unit square, optionally seamless."""
    grid = rng.random((freq, freq))
    t = np.arange(SIZE) * freq / SIZE
    i0 = np.floor(t).astype(int)
    frac = t - i0
    frac = frac * frac * (3.0 - 2.0 * frac)
    if tile:
        i0 %= freq
        i1 = (i0 + 1) % freq
    else:
        i0 = np.clip(i0, 0, freq - 1)
        i1 = np.clip(i0 + 1, 0, freq - 1)
    rows = grid[i0] * (1.0 - frac)[:, None] + grid[i1] * frac[:, None]
    out = rows[:, i0] * (1.0 - frac)[None, :] + rows[:, i1] * frac[None, :]
    return out


def fbm(freqs: list[int], rng: np.random.Generator, tile: bool = False) -> np.ndarray:
    total = np.zeros((SIZE, SIZE))
    weight = 0.0
    amplitude = 1.0
    for freq in freqs:
        total += value_noise(freq, rng, tile) * amplitude
        weight += amplitude
        amplitude *= 0.5
    return total / weight


def polyline_distance(points, box_pad: float) -> np.ndarray:
    """Distance in metres from every pixel centre to a polyline."""
    coords = (np.arange(SIZE) + 0.5) / SIZE * WORLD_SIZE - WORLD_SIZE / 2.0
    xs = coords[None, :]
    zs = coords[:, None]
    best = np.full((SIZE, SIZE), 1e9)
    for (ax, az), (bx, bz) in zip(points, points[1:]):
        lo_x, hi_x = min(ax, bx) - box_pad, max(ax, bx) + box_pad
        lo_z, hi_z = min(az, bz) - box_pad, max(az, bz) + box_pad
        cols = np.where((coords >= lo_x) & (coords <= hi_x))[0]
        rows = np.where((coords >= lo_z) & (coords <= hi_z))[0]
        if cols.size == 0 or rows.size == 0:
            continue
        px = xs[0, cols][None, :]
        pz = zs[rows, 0][:, None]
        dx, dz = bx - ax, bz - az
        length = dx * dx + dz * dz
        if length < 1e-6:
            continue
        t = np.clip(((px - ax) * dx + (pz - az) * dz) / length, 0.0, 1.0)
        dist = np.hypot(px - (ax + dx * t), pz - (az + dz * t))
        window = best[np.ix_(rows, cols)]
        best[np.ix_(rows, cols)] = np.minimum(window, dist)
    return best


def mix(a: np.ndarray, b: np.ndarray, t: np.ndarray) -> np.ndarray:
    t = np.clip(t, 0.0, 1.0)[..., None]
    return a * (1.0 - t) + b * t


def smoothstep(edge0: float, edge1: float, x: np.ndarray) -> np.ndarray:
    t = np.clip((x - edge0) / (edge1 - edge0), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def rgb(hex_value: str) -> np.ndarray:
    value = hex_value.lstrip("#")
    return np.array([int(value[i : i + 2], 16) / 255.0 for i in (0, 2, 4)])


def paint_ground() -> Image.Image:
    rng = np.random.default_rng(20261203)
    tone = fbm([3, 6, 12, 24, 48], rng)
    patch = fbm([2, 5, 10], rng)
    grain = fbm([96, 192], rng)

    grass_deep = rgb("#6ea75c")
    grass_mid = rgb("#86bd68")
    grass_light = rgb("#a4d183")
    grass_dry = rgb("#b9c47c")
    grass_cool = rgb("#6da276")

    base = mix(grass_deep, grass_mid, smoothstep(0.30, 0.72, tone))
    base = mix(base, grass_light, smoothstep(0.62, 0.95, tone) * 0.85)
    base = mix(base, grass_dry, smoothstep(0.60, 0.95, patch) * 0.13)
    base = mix(base, grass_cool, smoothstep(0.40, 0.05, patch) * 0.22)
    base = base * (0.965 + grain[..., None] * 0.07)

    paths = read_paths()
    nearest = np.full((SIZE, SIZE), 1e9)
    for line in paths:
        nearest = np.minimum(nearest, polyline_distance(line, 6.0))
    edge_wobble = (fbm([24, 64], rng) - 0.5) * 0.55
    half_width = 1.12 + edge_wobble
    path_mask = smoothstep(half_width + 0.55, half_width - 0.55, nearest)

    earth_dark = rgb("#9c8058")
    earth_mid = rgb("#b2946a")
    earth_worn = rgb("#c2a67d")
    tread = fbm([16, 48, 96], rng)
    path_color = mix(earth_dark, earth_mid, smoothstep(0.30, 0.70, tread))
    path_color = mix(path_color, earth_worn, smoothstep(0.60, 0.92, tread) * 0.6)
    path_color = path_color * (0.96 + grain[..., None] * 0.08)

    shoulder = smoothstep(half_width + 0.55, half_width + 0.05, nearest) * 0.16
    base = mix(base, path_color * 0.95, shoulder)
    base = mix(base, path_color, path_mask)

    coords = (np.arange(SIZE) + 0.5) / SIZE * WORLD_SIZE - WORLD_SIZE / 2.0
    px, pz = np.meshgrid(coords, coords)
    pond_d = np.hypot((px - POND[0]) / POND_RADIUS[0], (pz - POND[1]) / POND_RADIUS[1])
    shore = smoothstep(1.30, 1.02, pond_d) * 0.40
    base = mix(base, rgb("#8f9067"), shore)
    water_deep = rgb("#33605a")
    water_shallow = rgb("#4a7a6c")
    water = mix(water_shallow, water_deep, smoothstep(0.45, 1.0, pond_d))
    base = mix(base, water, smoothstep(1.14, 0.78, pond_d) * 0.92)

    return paint_flowers(base, rng, pond_d, nearest)


def paint_flowers(base, rng, pond_d, nearest) -> Image.Image:
    """Sparse, clustered blooms instead of an even confetti field."""
    canvas = Image.fromarray((np.clip(base, 0.0, 1.0) * 255).astype(np.uint8))
    pixels = canvas.load()
    palette = ["#f7e9a8", "#f8c9d9", "#d3e6fa", "#ffffff", "#f6d79b"]

    def to_px(x: float, z: float) -> tuple[int, int]:
        return int((x / WORLD_SIZE + 0.5) * SIZE), int((z / WORLD_SIZE + 0.5) * SIZE)

    for _ in range(220):
        cx = rng.uniform(-52.0, 52.0)
        cz = rng.uniform(-52.0, 52.0)
        if math.hypot(cx - POND[0], cz - POND[1]) < 9.5:
            continue
        radius_m = rng.uniform(0.7, 2.4)
        count = int(rng.integers(4, 11))
        colour = palette[int(rng.integers(0, len(palette)))]
        for _ in range(count):
            angle = rng.uniform(0.0, math.tau)
            dist = math.sqrt(rng.random()) * radius_m
            x, z = cx + math.cos(angle) * dist, cz + math.sin(angle) * dist
            col, row = to_px(x, z)
            if not (0 <= col < SIZE and 0 <= row < SIZE):
                continue
            if pond_d[row, col] < 1.05 or nearest[row, col] < 1.4:
                continue
            shade = rng.uniform(0.82, 1.0)
            tint = tuple(int(int(colour[i : i + 2], 16) * shade) for i in (1, 3, 5))
            pixels[col, row] = tint
            if rng.random() < 0.5 and col + 1 < SIZE:
                pixels[col + 1, row] = tint
    return canvas


def paint_detail() -> Image.Image:
    """Seamless organic grain for the close-up detail layer."""
    rng = np.random.default_rng(99123)
    grain = fbm([8, 16, 32, 64, 128], rng, tile=True)
    grain = 0.5 + (grain - 0.5) * 2.1
    channel = (np.clip(grain, 0.0, 1.0) * 255).astype(np.uint8)
    tint = np.stack([channel, channel, channel], axis=-1)
    tint[..., 1] = np.clip(channel.astype(int) + 4, 0, 255)
    return Image.fromarray(tint)


def main() -> None:
    ground = paint_ground()
    ground_path = ROOT / "assets/nature/meadow_ground.png"
    ground.save(ground_path)
    detail_path = ROOT / "assets/nature/meadow_detail.png"
    paint_detail().save(detail_path)
    print(f"wrote {ground_path.name} {ground.size}")
    print(f"wrote {detail_path.name}")


if __name__ == "__main__":
    main()
