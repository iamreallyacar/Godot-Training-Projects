# Draws the grass and dirt ground tiles as seamless pixel art, from a fixed seed so a rerun gives the same art
import random
import sys
from pathlib import Path

from PIL import Image

TILE = 48

# Each palette is a base colour scaled by brightness factors; the spread of the factors sets the tile's contrast.
# The grass reference keeps almost every pixel within about 10% of the mean brightness; the dirt one has darker streaks.
GRASS_BASE = (84, 134, 58)
GRASS_BRIGHTNESS = [0.84, 0.91, 0.97, 1.03, 1.09, 1.16]
DIRT_BASE = (116, 86, 58)
DIRT_BRIGHTNESS = [0.66, 0.80, 0.93, 1.0, 1.12, 1.24]
# Per-pixel jitter on top of the broad patches; the grass reference is more speckled than the dirt one
GRASS_GRAIN = 0.32
DIRT_GRAIN = 0.18


def scaled_palette(base: tuple[int, int, int], brightness: list[float]) -> list[tuple[int, int, int]]:
    return [tuple(min(255, round(channel * factor)) for channel in base) for factor in brightness]


GRASS_SHADES = scaled_palette(GRASS_BASE, GRASS_BRIGHTNESS)
DIRT_SHADES = scaled_palette(DIRT_BASE, DIRT_BRIGHTNESS)

# Each grass variant: blades inside the tile and their lengths, and the rows its stray blades reach into the
# tile above (MapView draws a taller tile bottom-aligned) with how many and how tall they are.
# The seed offset keeps each variant's art fixed when another variant is added; dirt uses offset 1
GRASS_VARIANTS = {
    "flat": {"seed_offset": 2, "blades": 110, "lengths": [1, 2, 2, 2, 3], "overhang": 4, "overhang_blades": 10, "overhang_heights": [1, 2, 2, 3]},
    "medium": {"seed_offset": 0, "blades": 140, "lengths": [2, 2, 3, 3, 4], "overhang": 8, "overhang_blades": 20, "overhang_heights": [2, 3, 3, 4, 5, 6]},
    "tall": {"seed_offset": 3, "blades": 150, "lengths": [3, 4, 4, 5, 6], "overhang": 12, "overhang_blades": 28, "overhang_heights": [4, 6, 7, 8, 9, 10]},
}
DIRT_STREAKS = 95
DIRT_PEBBLES = 14


# Smooth noise that repeats every TILE pixels, so the tile has no seam
def wrapped_noise(rng: random.Random, period: int) -> list[list[float]]:
    cells = TILE // period
    grid = [[rng.random() for _ in range(cells)] for _ in range(cells)]
    noise = [[0.0] * TILE for _ in range(TILE)]
    for y in range(TILE):
        for x in range(TILE):
            gx, gy = x / period, y / period
            x0, y0 = int(gx), int(gy)
            fx, fy = gx - x0, gy - y0
            fx, fy = fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy)
            a = grid[y0 % cells][x0 % cells]
            b = grid[y0 % cells][(x0 + 1) % cells]
            c = grid[(y0 + 1) % cells][x0 % cells]
            d = grid[(y0 + 1) % cells][(x0 + 1) % cells]
            noise[y][x] = (a * (1 - fx) + b * fx) * (1 - fy) + (c * (1 - fx) + d * fx) * fy
    return noise


# Base shade per pixel: broad patches plus per-pixel grain, as the references are mottled
def mottled_base(rng: random.Random, low: int, high: int, grain: float) -> list[list[int]]:
    broad = wrapped_noise(rng, 16)
    fine = wrapped_noise(rng, 6)
    base = [[0] * TILE for _ in range(TILE)]
    for y in range(TILE):
        for x in range(TILE):
            value = broad[y][x] * 0.6 + fine[y][x] * 0.4 + rng.uniform(-grain, grain)
            base[y][x] = max(low, min(high, low + int(value * (high - low + 1))))
    return base


def draw_grass(rng: random.Random, variant: dict) -> Image.Image:
    shade = mottled_base(rng, 1, 3, GRASS_GRAIN)
    # A blade is a short upright stroke, lit at the tip, with a shadow pixel at its root
    for _ in range(variant["blades"]):
        x, y = rng.randrange(TILE), rng.randrange(TILE)
        length = rng.choice(variant["lengths"])
        shade[(y + 1) % TILE][x] = 0
        for step in range(length):
            shade[(y - step) % TILE][x] = 4 if step < length - 1 else rng.choice([4, 4, 5])

    overhang = variant["overhang"]
    image = Image.new("RGBA", (TILE, TILE + overhang), (0, 0, 0, 0))
    for y in range(TILE):
        for x in range(TILE):
            image.putpixel((x, y + overhang), GRASS_SHADES[shade[y][x]] + (255,))

    # Stray blades rooted on the top rows, growing past the edge into the tile above
    for _ in range(variant["overhang_blades"]):
        x = rng.randrange(TILE)
        height = min(overhang, rng.choice(variant["overhang_heights"]))
        body = rng.choice([2, 3])
        for step in range(height + 2):
            colour = GRASS_SHADES[body] if step <= height else GRASS_SHADES[4]
            image.putpixel((x, overhang + 1 - step), colour + (255,))
    return image


def draw_dirt(rng: random.Random) -> Image.Image:
    shade = mottled_base(rng, 2, 3, DIRT_GRAIN)
    # Packed soil reads as short horizontal streaks, dark cracks with a lit edge above
    for _ in range(DIRT_STREAKS):
        x, y = rng.randrange(TILE), rng.randrange(TILE)
        length = rng.randint(2, 5)
        dark = rng.random() < 0.7
        for step in range(length):
            shade[y][(x + step) % TILE] = 1 if dark else 4
        if dark and rng.random() < 0.5:
            shade[(y - 1) % TILE][(x + rng.randrange(length)) % TILE] = 4
    for _ in range(DIRT_PEBBLES):
        x, y = rng.randrange(TILE), rng.randrange(TILE)
        width = rng.choice([1, 2, 2])
        for step in range(width):
            shade[y][(x + step) % TILE] = 5
            shade[(y + 1) % TILE][(x + step) % TILE] = 0

    image = Image.new("RGBA", (TILE, TILE))
    for y in range(TILE):
        for x in range(TILE):
            image.putpixel((x, y), DIRT_SHADES[shade[y][x]] + (255,))
    return image


def main() -> int:
    tiles_folder = Path(__file__).resolve().parent.parent / "assets" / "tiles"
    seed = int(sys.argv[1]) if len(sys.argv) > 1 else 7
    written = []
    for name, variant in GRASS_VARIANTS.items():
        file_name = f"tile_grass_{name}.png"
        draw_grass(random.Random(seed + variant["seed_offset"]), variant).save(tiles_folder / file_name)
        written.append(file_name)
    draw_dirt(random.Random(seed + 1)).save(tiles_folder / "tile_dirt.png")
    written.append("tile_dirt.png")
    print(f"Wrote {', '.join(written)} to {tiles_folder} from seed {seed}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
