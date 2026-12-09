"""Gera o avatar quadrado do Agente Mabulo a partir da foto original.

Uso: python tool/make_agent_avatar.py
Entrada : assets/images/agents/daniel-mabulo-original.png (748x928, RGBA)
Saída   : assets/images/agents/daniel-mabulo-avatar.jpg (800x800)

Enquadramento "frame to the head": corte quadrado centrado na cabeça
(centro do rosto a ~49,5% da largura e ~25% da altura), excluindo a
casa/mãos na base. O fundo transparente é achatado para #F8F6F2.
"""

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "assets" / "images" / "agents" / "daniel-mabulo-original.png"
OUT = ROOT / "assets" / "images" / "agents" / "daniel-mabulo-avatar.jpg"

BACKGROUND = (248, 246, 242)  # AppColors.canvas


def main():
    im = Image.open(SRC).convert("RGBA")
    w, h = im.size

    side = int(w * 0.78)
    center_x = int(w * 0.495)
    face_center_y = int(h * 0.25)
    left = max(0, min(w - side, center_x - side // 2))
    top = max(0, min(h - side, int(face_center_y - side * 0.38)))
    box = (left, top, left + side, top + side)

    crop = im.crop(box)
    flat = Image.new("RGB", crop.size, BACKGROUND)
    flat.paste(crop, (0, 0), crop)
    flat = flat.resize((800, 800), Image.LANCZOS)
    flat.save(OUT, quality=88, optimize=True)
    print(f"OK {OUT} caixa={box} {flat.width}x{flat.height} "
          f"{OUT.stat().st_size / 1024:.0f} KB")


if __name__ == "__main__":
    main()
