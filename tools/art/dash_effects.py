"""Poeira e energia desenhadas nos quadros de entrada e saída do dash (pixel-art, semente fixa)."""
import json
import math
import os
import random

import numpy as np
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DUST = ((122, 100, 76), (184, 154, 116), (226, 208, 174))
with open(os.path.join(ROOT, "data", "combat", "dash_colors.json"), encoding="utf-8") as handle:
    COLORS = json.load(handle)


def rgb(value, alpha=255):
    return tuple(int(value[i:i + 2], 16) for i in (1, 3, 5)) + (alpha,)


class Layer:
    def __init__(self, size):
        self.img = Image.new("RGBA", size)
        self.draw = ImageDraw.Draw(self.img)

    def puff(self, x, y, r, thin=False):
        """Nuvem de poeira em três tons; `thin` a esburaca, para parecer que está sumindo."""
        piece = Image.new("RGBA", self.img.size)
        d = ImageDraw.Draw(piece)
        rng = random.Random(int(x * 31 + y * 17 + r * 7))
        lumps = [(0.0, 0.0, 0.9)] + [(rng.uniform(-1, 1), rng.uniform(-0.8, 0.3), rng.uniform(0.4, 0.72)) for _ in range(5)]
        for (sx, sy, k), tone in zip(((0, 0, 1.0), (-0.1, -0.2, 0.7), (-0.2, -0.36, 0.34)), DUST):
            for lx, ly, lk in lumps:
                cx, cy, rr = x + (lx + sx * lk) * r, y + (ly + sy * lk) * r, r * lk * k
                d.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], fill=tone + (235,))
        for _ in range(4):  # pedrinhas soltas
            gx, gy = x + rng.uniform(-2, 2) * r, y + rng.uniform(-1.6, 0.4) * r
            d.rectangle([gx, gy, gx + 2, gy + 2], fill=DUST[1] + (255,))
        if thin:
            a = np.array(piece)
            yy, xx = np.mgrid[0:a.shape[0], 0:a.shape[1]]
            a[(((xx // 2) + (yy // 2)) % 2 == 0), 3] = 0
            piece = Image.fromarray(a)
        self.img.alpha_composite(piece)
        self.draw = ImageDraw.Draw(self.img)

    def spark(self, x, y, angle, length, colors):
        dx, dy = math.cos(angle), math.sin(angle)
        self.draw.line([(x - dx * length, y - dy * length), (x, y)], fill=rgb(colors[1]), width=3)
        self.draw.rectangle([x - 2, y - 2, x + 2, y + 2], fill=rgb(colors[0]))

    def flare(self, x, y, r, colors, start=-68, end=68):
        """Meia-lua de energia na frente do golpe."""
        box = [x - r, y - r, x + r * 0.7, y + r]
        self.draw.arc(box, start, end, fill=rgb(colors[1], 235), width=max(4, int(r * 0.3)))
        self.draw.arc(box, start + 12, end - 12, fill=rgb(colors[0]), width=max(2, int(r * 0.13)))

    def core(self, x, y, r, colors):
        for k, tone, alpha in ((1.0, colors[1], 130), (0.62, colors[1], 235), (0.32, colors[0], 255)):
            rr = r * k
            self.draw.polygon([(x - rr * 1.5, y), (x, y - rr), (x + rr * 1.5, y), (x, y + rr)], fill=rgb(tone, alpha))


def decorate(fighter, frame, pose, bounds):
    """Compõe poeira (atrás) e energia (na frente) sobre a pose; `bounds` é a caixa do corpo."""
    x0, y0, x1, floor = bounds
    tall = floor - y0
    u = tall / 190.0
    colors = COLORS.get(fighter, ["#ffffff", "#8cc8ff"])
    rng = random.Random(fighter + pose)
    body = Image.fromarray(frame)
    back, front = Layer(body.size), Layer(body.size)
    mid = floor - tall * 0.46
    if pose.startswith("airdash"):  # no ar: só energia e riscos de velocidade
        stretch = 1.0 if pose.endswith("1") else 1.25
        for i, dy in enumerate((-0.74, -0.5, -0.24)):
            y = floor + tall * dy
            back.draw.line([(x0 - (66 - i * 9) * u * stretch, y), (x0 + 6 * u, y)], fill=rgb(colors[i % 2], 220), width=3)
        front.flare(x1 + 18 * u, mid, 44 * u * stretch, colors)
        front.core(x1 + 24 * u, mid, 15 * u, colors)
    elif pose == "dash_in1":  # pé finca: primeiro sopro de poeira e energia juntando
        for i in range(4):
            back.puff(x0 - i * 11 * u, floor - (6 + rng.uniform(0, 7)) * u, (12 - i * 1.6) * u)
        front.core(x1 + 10 * u, mid, 14 * u, colors)
        for i in range(12):
            a = -math.pi + i * math.tau / 12
            d = rng.uniform(34, 54) * u
            front.spark(x1 + 10 * u + math.cos(a) * d * 0.5, mid + math.sin(a) * d * 0.5, a + math.pi, d * 0.45, colors)
    elif pose == "dash_in2":  # arranque: poeira chutada para trás e a meia-lua se forma
        for i in range(6):
            back.puff(x0 + 6 * u - i * 14 * u, floor - (7 + i * 3 + rng.uniform(-5, 9)) * u, rng.uniform(11, 18) * u)
        for i, dy in enumerate((-0.68, -0.48, -0.26)):
            y = floor + tall * dy
            back.draw.line([(x0 - (58 - i * 9) * u, y), (x0 + 6 * u, y)], fill=rgb(colors[i % 2], 220), width=3)
        front.flare(x1 + 22 * u, mid, 60 * u, colors)
        front.flare(x1 + 12 * u, mid, 40 * u, colors, -50, 50)
        front.core(x1 + 30 * u, mid, 22 * u, colors)
        for i in range(8):
            front.spark(x1 + rng.uniform(-6, 44) * u, mid + rng.uniform(-46, 46) * u, rng.uniform(-0.5, 0.5), 14 * u, colors)
    elif pose == "dash_out1":  # freada: derrapa levantando poeira e a meia-lua se parte
        for i in range(5):
            back.puff(x1 - 4 * u + i * 13 * u, floor - (7 + i * 2 + rng.uniform(-3, 10)) * u, rng.uniform(10, 17) * u)
        for i in range(4):
            back.puff(x0 - i * 17 * u, floor - (12 + i * 5 + rng.uniform(-4, 8)) * u, (15 - i) * u, thin=i > 1)
        for a0, a1 in ((-72, -38), (-14, 16), (40, 70)):
            front.flare(x1 + 30 * u, mid, 40 * u, colors, a0, a1)
        for i in range(14):
            a = rng.uniform(-1.5, 1.5)
            d = rng.uniform(24, 60) * u
            front.spark(x1 + math.cos(a) * d, mid + math.sin(a) * d, a, 11 * u, colors)
    else:  # saída: poeira e faíscas se espalhando pelo ar
        late = pose == "dash_out3"
        cx = (x0 + x1) / 2
        for i in range(12 if not late else 9):
            side = -1 if i % 2 else 1
            reach = rng.uniform(34, 70) + (18 if late else 0)
            rise = rng.uniform(6, 34) + (24 if late else 0)
            back.puff(cx + side * reach * u, floor - rise * u, rng.uniform(8, 16) * u * (0.7 if late else 1), thin=True)
        for i in range(22 if not late else 14):
            a = rng.uniform(-math.pi, 0.1)
            d = rng.uniform(40, 78) * u * (1.18 if late else 1)
            x, y = cx + math.cos(a) * d, mid + math.sin(a) * d * 0.9
            front.spark(x, max(4, y), a, (5 if late else 9) * u, colors)
    out = back.img
    out.alpha_composite(body)
    out.alpha_composite(front.img)
    return np.array(out)
