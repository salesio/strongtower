"""Gera web/og-image.jpg (1200x630) para preview em WhatsApp/Facebook/Twitter.

Uso: python tool/make_og_image.py
Descarrega a foto do hero (Unsplash, mesma da homepage), aplica um
escurecimento em gradiente e sobrepõe logótipo, título e contactos da marca.
"""

import io
import urllib.request
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parent.parent
HERO_URL = (
    "https://images.unsplash.com/photo-1600585154340-be6161a56a0c"
    "?auto=format&fit=crop&w=2200&q=85"
)
LOGO = ROOT / "assets" / "images" / "logo.png"
OUT = ROOT / "web" / "og-image.jpg"

W, H = 1200, 630
AMBER = (198, 134, 43)
INK_SOFT = (235, 232, 226)


def font(name, size):
    for candidate in (name, "georgia.ttf" if "Georgia" in name else "arial.ttf"):
        try:
            return ImageFont.truetype(candidate, size)
        except OSError:
            continue
    return ImageFont.load_default()


def center_crop(im, tw, th):
    scale = max(tw / im.width, th / im.height)
    im = im.resize((round(im.width * scale), round(im.height * scale)),
                   Image.LANCZOS)
    x = (im.width - tw) // 2
    y = (im.height - th) // 2
    return im.crop((x, y, x + tw, y + th))


def main():
    req = urllib.request.Request(HERO_URL, headers={"User-Agent": "Mozilla/5.0"})
    with urllib.request.urlopen(req, timeout=60) as resp:
        hero = Image.open(io.BytesIO(resp.read())).convert("RGB")
    img = center_crop(hero, W, H)

    # Gradiente escuro: forte à esquerda e em baixo, leve à direita/cima.
    overlay = Image.new("L", (W, H), 0)
    px = overlay.load()
    for yy in range(H):
        for xx in range(W):
            left = max(0.0, 1 - xx / (W * 0.82))
            bottom = max(0.0, (yy - H * 0.45) / (H * 0.55))
            v = int(205 * left + 120 * bottom)
            px[xx, yy] = min(230, v)
    dark = Image.new("RGB", (W, H), (10, 12, 11))
    img = Image.composite(dark, img, overlay)
    img = img.filter(ImageFilter.GaussianBlur(0.4))

    d = ImageDraw.Draw(img, "RGBA")
    pad = 56

    # Logótipo num cartão branco arredondado (como no cabeçalho do site).
    if LOGO.exists():
        logo = Image.open(LOGO).convert("RGBA")
        lh = 54
        logo = logo.resize((round(logo.width * lh / logo.height), lh),
                           Image.LANCZOS)
        card = Image.new("RGBA", (logo.width + 36, lh + 24), (255, 255, 255, 255))
        card.paste(logo, (18, 12), logo)
        mask = Image.new("L", card.size, 0)
        ImageDraw.Draw(mask).rounded_rectangle(
            [0, 0, card.width - 1, card.height - 1], 14, fill=255)
        img.paste(card, (pad, 44), mask)
        d = ImageDraw.Draw(img, "RGBA")

    # Badge com ponto âmbar.
    badge_y = 148
    text = "IMOBILIÁRIA DE REFERÊNCIA EM MAPUTO"
    f_badge = font("arialbd.ttf", 19)
    spaced = " ".join(text)
    tw = d.textlength(spaced, font=f_badge)
    d.rounded_rectangle([pad, badge_y, pad + tw + 76, badge_y + 38], 19,
                        fill=(255, 255, 255, 26), outline=(255, 255, 255, 70))
    d.ellipse([pad + 20, badge_y + 13, pad + 32, badge_y + 25], fill=AMBER)
    d.text((pad + 44, badge_y + 9), spaced, font=f_badge, fill=(255, 255, 255, 240))

    # Título editorial.
    f_title = font("Georgia", 62)
    y = badge_y + 66
    for line in ("Encontre o local perfeito", "para viver com a sua família"):
        d.text((pad, y), line, font=f_title, fill=(255, 255, 255, 255))
        y += 74

    # Subtítulo.
    f_sub = font("arial.ttf", 25)
    d.text((pad, y + 8),
           "Apartamentos, moradias e espaços comerciais selecionados em Maputo.",
           font=f_sub, fill=INK_SOFT + (255,))

    # Rodapé: barra âmbar + marca + telefone.
    fy = H - 78
    d.rectangle([pad, fy, pad + 46, fy + 5], fill=AMBER)
    f_foot = font("arialbd.ttf", 20)
    d.text((pad, fy + 16), "STRONG TOWER REAL ESTATE", font=f_foot,
           fill=(255, 255, 255, 255))
    f_phone = font("arial.ttf", 20)
    phone = "+258 87 872 0015  ·  comercial@strongtower.obiuba.com"
    pw = d.textlength(phone, font=f_phone)
    d.text((W - pad - pw, fy + 16), phone, font=f_phone, fill=INK_SOFT + (255,))

    OUT.parent.mkdir(parents=True, exist_ok=True)
    img.convert("RGB").save(OUT, quality=86, optimize=True)
    print(f"OK {OUT} {img.width}x{img.height} {OUT.stat().st_size/1024:.0f} KB")


if __name__ == "__main__":
    main()
