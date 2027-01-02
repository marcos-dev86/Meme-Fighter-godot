#!/usr/bin/env python3
"""Recria as expressões (exp*.png) dos lutadores a partir do idle, sem mudar o tamanho do personagem.

Os antigos eram poses de corrida, menores que o idle. Agora: exp1 neutra, exp2 grito,
exp3 séria (inclinada à frente), exp4 orgulhosa (para trás); _a é a boca aberta e _b meio aberta.
Quem usa máscara ou capuz "fala" com o brilho dos olhos. Também alimenta a abertura e a vitória.
Uso (na raiz do projeto): python3 tools/art/make_cutscene_poses.py
"""
import os

import numpy as np
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PAD = 24  # igual dos dois lados: o apoio dos pés continua no mesmo lugar
# lutador -> (boca x, boca y, largura, altura) em pixels do idle
MOUTHS = {
    "dogge": (166, 45, 10, 8), "gadigago": (95, 101, 18, 11), "orc": (163, 90, 10, 8),
    "soldier": (105, 51, 7, 6), "tank": (148, 51, 11, 7), "cara_tranquilo": (61, 71, 13, 8),
    "sahur": (63, 63, 15, 10), "sahur_god": (89, 69, 13, 9), "sahur_evil": (131, 73, 15, 10),
    "troll_face": (52, 51, 40, 12),
}
# sem boca à mostra: (olhos, cor do brilho)
GLOWS = {
    "dogking": (((75, 49), (92, 49)), (255, 60, 60)),
    "ninja": (((86, 68),), (190, 150, 255)),
    "mystic": (((104, 41),), (255, 110, 245)),
    "poseidon": (((189, 89),), (140, 230, 255)),
}


def shifts(alpha, lean, nod):
    """Deslocamento (dx, dy) de cada linha: o tronco inclina e a cabeça acena; os pés não saem."""
    ys = np.nonzero(alpha.any(axis=1))[0]
    top, floor = ys.min(), ys.max() + 1
    hip, neck = top + (floor - top) * 0.7, top + (floor - top) * 0.34

    def at(y):
        dx = int(round(lean * min(1.0, max(0.0, (hip - y) / (hip - top)))))
        return dx, (nod if y < neck else 0)
    return at


def pose(idle, lean=0, nod=0):
    src = np.pad(idle, ((0, 0), (PAD, PAD), (0, 0)))
    at = shifts(src[..., 3] > 100, lean, nod)
    out = np.zeros_like(src)
    height, width = src.shape[:2]
    # De baixo para cima, para a cabeça ficar por cima do pescoço quando acena.
    for y in range(height - 1, -1, -1):
        dx, dy = at(y)
        target = y + dy
        if not 0 <= target < height:
            continue
        row = np.roll(src[y], dx, axis=0)
        mask = row[:, 3] > 0
        out[target][mask] = row[mask]
    return out, at


def open_mouth(frame, at, fighter, amount):
    """Desenha a boca aberta (0 a 1) no rosto já deslocado."""
    if fighter in GLOWS:
        return glow(frame, at, fighter, amount)
    x, y, w, h = MOUTHS[fighter]
    dx, dy = at(y)
    x, y = x + PAD + dx, y + dy
    if fighter == "troll_face":  # o queixo cai
        drop = max(1, int(round(3 * amount)))
        out = frame.copy()
        x0, x1 = x - w // 2, x + w // 2
        jaw = frame[y:y + h + 6, x0:x1].copy()
        out[y:y + drop, x0:x1][jaw[:drop, :, 3] > 0] = (22, 10, 12, 255)
        area = out[y + drop:y + drop + jaw.shape[0], x0:x1]
        area[jaw[..., 3] > 0] = jaw[jaw[..., 3] > 0]
        return out
    h = max(3, int(round(h * amount)))
    big = Image.fromarray(frame)
    draw = ImageDraw.Draw(big)
    draw.ellipse([x - w // 2, y - 1, x + w // 2, y - 1 + h], fill=(48, 10, 14, 255), outline=(16, 4, 6, 255))
    if h >= 6:
        draw.ellipse([x - w // 4, y + h // 2 - 1, x + w // 4, y + h - 2], fill=(196, 72, 78, 255))
        draw.line([(x - w // 4, y), (x + w // 4, y)], fill=(244, 240, 228, 255))
    return np.array(big)


def glow(frame, at, fighter, amount):
    eyes, color = GLOWS[fighter]
    halo = Image.new("RGBA", (frame.shape[1], frame.shape[0]))
    draw = ImageDraw.Draw(halo)
    r = 3 + int(round(5 * amount))
    for x, y in eyes:
        dx, dy = at(y)
        x, y = x + PAD + dx, y + dy
        draw.ellipse([x - r, y - r, x + r, y + r], fill=color + (80,))
        draw.line([(x - r - 3, y), (x + r + 3, y)], fill=color + (210,), width=1)
        draw.line([(x, y - r), (x, y + r)], fill=color + (210,), width=1)
        draw.rectangle([x - 1, y - 1, x + 1, y + 1], fill=(255, 255, 255, 255))
    big = Image.fromarray(frame)
    big.alpha_composite(halo)
    return np.array(big)


def frames_for(fighter, idle):
    neutral, n_at = pose(idle)
    serious, s_at = pose(idle, lean=7, nod=2)
    proud, p_at = pose(idle, lean=-8)
    shout, h_at = pose(idle, lean=10, nod=1)
    base = {"exp1": neutral, "exp2": open_mouth(shout, h_at, fighter, 1.0), "exp3": serious, "exp4": proud}
    extra = {
        "exp1_a": open_mouth(neutral, n_at, fighter, 0.9), "exp1_b": open_mouth(neutral, n_at, fighter, 0.45),
        "exp3_a": open_mouth(serious, s_at, fighter, 0.9), "exp3_b": open_mouth(serious, s_at, fighter, 0.45),
        "exp4_a": open_mouth(proud, p_at, fighter, 0.9),
    }
    return base, extra


def main():
    for fighter in list(MOUTHS) + list(GLOWS):
        idle = np.array(Image.open(os.path.join(ROOT, "assets", "sprites-v2", fighter, "idle.png")).convert("RGBA"))
        base, extra = frames_for(fighter, idle)
        for folder, frames in (("sprites-v2", base), ("sprites-v2-extra", extra)):
            for name, array in frames.items():
                Image.fromarray(array).save(os.path.join(ROOT, "assets", folder, fighter, name + ".png"), optimize=True)


if __name__ == "__main__":
    main()
