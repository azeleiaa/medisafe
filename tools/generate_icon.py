"""Generator ikon MediSafe (teal #0D6E6E + kapsul putih) memakai Pillow & numpy.
Menghasilkan:
- design/icon/medisafe_icon_1024.png (master)
- app/android/app/src/main/res/mipmap-*/ic_launcher.png (legacy)
- app/android/app/src/main/res/drawable-*/ic_launcher_foreground.png (adaptive foreground)
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
RES = ROOT / "app" / "android" / "app" / "src" / "main" / "res"
MASTER_DIR = ROOT / "design" / "icon"

S = 3  # supersampling
BASE = 1024

TEAL = (13, 110, 110, 255)       # #0D6E6E
MINT = (176, 226, 221, 255)      # #B0E2DD
WHITE = (255, 255, 255, 255)


def gradient_bg(size: int) -> Image.Image:
    """Latar gradasi diagonal teal gelap -> terang + glow lembut di kiri atas."""
    c1 = np.array([10, 92, 92], dtype=np.float32)    # #0A5C5C
    c2 = np.array([18, 143, 138], dtype=np.float32)  # #128F8A
    y, x = np.mgrid[0:size, 0:size].astype(np.float32)
    t = np.clip((x / (size - 1)) * 0.55 + (y / (size - 1)) * 0.45, 0, 1)[..., None]
    rgb = c1 * (1 - t) + c2 * t
    cx, cy = size * 0.28, size * 0.22
    d = np.sqrt((x - cx) ** 2 + (y - cy) ** 2) / (size * 0.72)
    glow = np.clip(1 - d, 0, 1)[..., None] ** 2 * 0.16
    rgb = rgb + (np.array([120, 220, 212], dtype=np.float32) - rgb) * glow
    return Image.fromarray(np.clip(rgb, 0, 255).astype(np.uint8), "RGB").convert("RGBA")


def capsule_layer(size: int, scale: float = 1.0, shadow: bool = True) -> Image.Image:
    """Layer transparan (size x size) berisi kapsul obat miring 45° + centang teal."""
    size = int(size)
    cx = cy = size / 2
    L = 540 * scale / 1024 * size
    W = 236 * scale / 1024 * size
    r = W / 2
    x0, x1 = cx - L / 2, cx + L / 2
    y0, y1 = cy - W / 2, cy + W / 2

    # Bentuk kapsul utuh sebagai mask
    mask = Image.new("L", (size, size), 0)
    ImageDraw.Draw(mask).rounded_rectangle([x0, y0, x1, y1], radius=r, fill=255)

    body = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    bd = ImageDraw.Draw(body)
    bd.rectangle([x0, y0, cx, y1], fill=MINT)
    bd.rectangle([cx, y0, x1, y1], fill=WHITE)
    layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    layer.paste(body, (0, 0), mask)

    # Seam tipis di tengah kapsul
    seam_card = 0.016 * W
    seam = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    ImageDraw.Draw(seam).rectangle(
        [cx - seam_card / 2, y0, cx + seam_card / 2, y1], fill=(13, 110, 110, 48)
    )
    seam_masked = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    seam_masked.paste(seam, (0, 0), mask)
    layer = Image.alpha_composite(layer, seam_masked)

    # Rotasi 45° CCW -> kapsul diagonal kiri-bawah ke kanan-atas
    layer = layer.rotate(45, resample=Image.BICUBIC, expand=False)

    # Centang teal tegak (tidak ikut miring) di separuh putih
    d = ImageDraw.Draw(layer)
    k = 0.70710678
    ck_cx = cx + L * 0.245 * k
    ck_cy = cy - L * 0.245 * k
    u = W * 0.44
    pts = [
        (ck_cx - 0.62 * u, ck_cy + 0.02 * u),
        (ck_cx - 0.16 * u, ck_cy + 0.46 * u),
        (ck_cx + 0.68 * u, ck_cy - 0.46 * u),
    ]
    sw = max(2, int(W * 0.16))
    d.line(pts, fill=TEAL, width=sw, joint="curve")
    rr = sw / 2
    for px, py in pts:
        d.ellipse([px - rr, py - rr, px + rr, py + rr], fill=TEAL)

    if shadow:
        alpha = layer.split()[3]
        pad = int(size * 0.06)
        sh = Image.new("L", (size + pad * 2, size + pad * 2), 0)
        sh.paste(alpha, (pad, pad))
        sh = sh.filter(ImageFilter.GaussianBlur(size * 0.022))
        sh = sh.point(lambda v: int(v * 0.30))
        offset = int(size * 0.020)
        shadow = Image.new("RGBA", (size, size), (4, 48, 48, 255))
        shadow.putalpha(sh.crop((pad, pad - offset, pad + size, pad - offset + size)))
        layer = Image.alpha_composite(shadow, layer)
    return layer


def stat_icon(size: int) -> Image.Image:
    """Ikon notifikasi monokrom (putih + transparan) untuk status bar."""
    big = size * S
    cx = cy = big / 2
    L = 540 * 0.86 / 1024 * big
    W = 236 * 0.86 / 1024 * big
    r = W / 2
    x0, x1 = cx - L / 2, cx + L / 2
    y0, y1 = cy - W / 2, cy + W / 2
    mask = Image.new("L", (big, big), 0)
    ImageDraw.Draw(mask).rounded_rectangle([x0, y0, x1, y1], radius=r, fill=255)
    # potong seam tipis agar bentuk kapsul terbaca di ukuran kecil
    ImageDraw.Draw(mask).rectangle(
        [cx - W * 0.04, y0 - 1, cx + W * 0.04, y1 + 1], fill=0
    )
    mask = mask.rotate(45, resample=Image.BICUBIC, expand=False)
    img = Image.new("RGBA", (big, big), (255, 255, 255, 0))
    img.putalpha(mask)
    return img.resize((size, size), Image.LANCZOS)


def rounded_mask(size: int, radius: int) -> Image.Image:
    m = Image.new("L", (size * 4, size * 4), 0)
    ImageDraw.Draw(m).rounded_rectangle(
        [0, 0, size * 4 - 1, size * 4 - 1], radius=radius * 4, fill=255
    )
    return m.resize((size, size), Image.LANCZOS)


def legacy_icon(size: int) -> Image.Image:
    big = size * S
    bg = gradient_bg(big)
    cap = capsule_layer(big, scale=0.90, shadow=True)
    img = Image.alpha_composite(bg, cap).resize((size, size), Image.LANCZOS)
    img.putalpha(rounded_mask(size, int(size * 0.22)))
    return img


def foreground(size: int) -> Image.Image:
    return capsule_layer(size * S, scale=0.86, shadow=True).resize(
        (size, size), Image.LANCZOS
    )


def main():
    MASTER_DIR.mkdir(parents=True, exist_ok=True)
    master = legacy_icon(BASE)
    master.save(MASTER_DIR / "medisafe_icon_1024.png")
    master.resize((512, 512), Image.LANCZOS).save(MASTER_DIR / "medisafe_icon_512.png")

    legacy_sizes = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
    fg_sizes = {"mdpi": 108, "hdpi": 162, "xhdpi": 216, "xxhdpi": 324, "xxxhdpi": 432}
    for density, px in legacy_sizes.items():
        d = RES / f"mipmap-{density}"
        d.mkdir(parents=True, exist_ok=True)
        legacy_icon(px).save(d / "ic_launcher.png")
    stat_sizes = {"mdpi": 24, "hdpi": 36, "xhdpi": 48, "xxhdpi": 72, "xxxhdpi": 96}
    for density, px in fg_sizes.items():
        d = RES / f"drawable-{density}"
        d.mkdir(parents=True, exist_ok=True)
        foreground(px).save(d / "ic_launcher_foreground.png")
        stat_icon(stat_sizes[density]).save(d / "ic_stat_medisafe.png")
    print("Ikon MediSafe dibuat.")


if __name__ == "__main__":
    main()
