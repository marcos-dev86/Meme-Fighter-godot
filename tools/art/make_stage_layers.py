#!/usr/bin/env python3
"""Gera os cenários largos (2560x720) em camadas de Parallax, em pixel-art 4x.

Reaproveita as primitivas de tools/art_gen/original/make_stages.py (mesma paleta e estilo).
Saída: assets/stage-layers/stage<N>/{sky,clouds,far,mid,ground,front,float}.png (640x180, ampliadas 4x no jogo)
e a miniatura assets/legacy-art/stages/stage<N>.webp (recorte central 1280x720, usada nos menus).
O centro da imagem (x 160..480) corresponde ao mundo 0..1280. Semente fixa: rodar de novo dá o mesmo resultado.

Uso (na raiz do projeto): python3 tools/art/make_stage_layers.py
"""
import math
import os
import random
import sys

import numpy as np
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(ROOT, "tools", "art_gen", "original"))
import make_stages as ms  # noqa: E402
from make_stages import C, cloud, dead_tree, disc, ellipse, ground, height, pine, rect, ridge, round_tree, sky, tri  # noqa: E402

W, H, GY = 640, 180, 136
ms.W = W
KEY = np.array([1, 2, 3], np.uint8)  # cor-chave: vira transparência


def layer():
    im = np.zeros((H, W, 3), np.uint8)
    im[:] = KEY
    return im


def opaque_sky(stops, y1=130):
    im = np.zeros((H, W, 3), np.uint8)
    sky(im, stops, y1)
    im[y1:] = C(stops[-1])
    return im


def clouds(rng, n=9, light="#ffffff", shade="#c9d6f0"):
    im = layer()
    for i in range(n):
        cloud(im, 30 + i * (W - 60) // n + rng.randint(-14, 14), rng.randint(14, 52), rng.uniform(0.6, 1.3), light, shade)
    return im


def speckle(im, rng, colors, y0, y1, n):
    for _ in range(n):
        im[rng.randrange(y0, y1), rng.randrange(W)] = C(rng.choice(colors))


def floor(bands, rng, speck, edge=None):
    im = layer()
    ground(im, GY, bands, rng, speck, edge, 2)
    speckle(im, rng, speck, GY + 3, H, 500)
    return im


def tufts(rng, colors, n=34, hmax=8):
    """Primeiro plano: moitas baixas, só nas últimas linhas (abaixo dos pés)."""
    im = layer()
    for i in range(n):
        x = i * W // n + rng.randint(-6, 6)
        for k in range(-4, 5):
            h = max(2, rng.randint(3, hmax) - abs(k))
            xx = (x + k) % W
            im[H - h:H, xx] = C(colors[k % len(colors)])
    return im


def rocks(rng, dark, light, n=20):
    im = layer()
    for i in range(n):
        x = i * W // n + rng.randint(-10, 10)
        r = rng.randint(3, 7)
        ellipse(im, x, H + 1, r * 2, r, dark)
        ellipse(im, x - 1, H, r, r // 2 + 1, light)
    return im


def house(im, x, base, w, h, wall, roof, rng):
    rect(im, x, base - h, x + w, base, wall)
    tri(im, x + w // 2, base - h - w // 2, base - h, w // 2 + 2, roof)
    rect(im, x + w // 2 - 2, base - 7, x + w // 2 + 2, base, "#5a3418")
    for wx in (x + 2, x + w - 5):
        rect(im, wx, base - h + 4, wx + 3, base - h + 8, rng.choice(["#ffe9a8", "#8cd0f0"]))


def fence(im, y, color, step=6):
    for x in range(0, W, step):
        rect(im, x, y - 6, x + 2, y + 1, color)
    rect(im, 0, y - 4, W, y - 3, color)


# ------------------------------------------------------------------------------- cenários
def s1(r):  # montanhas
    far = layer()
    ridge(far, height(r, 100, 66, 58, 3, True), "#a9bbe0", GY, "#ffffff", 24, 76)
    ridge(far, height(r, 112, 46, 44, 3, True), "#7e93c0", GY, "#eef4ff", 12, 90)
    mid = layer()
    ridge(mid, height(r, 124, 50, 50, 3, True), "#4a7d70", GY)
    for x in range(0, W, 9):
        pine(mid, x + r.randint(-2, 2), 132 + r.randint(0, 3), r.randint(14, 24), "#2c6a3c", "#48964e")
    for x in range(24, W, 74):
        round_tree(mid, x + r.randint(-8, 8), GY, r.randint(7, 10), "#2f8a3a", "#62c058")
    for x in (118, 512):  # cabanas
        house(mid, x, GY, 24, 16, "#9a6a3c", "#8a2f28", r)
    for x in (398,):  # cachoeira
        rect(mid, x, 92, x + 9, GY, "#bfe4f8")
        for y in range(92, GY, 3):
            rect(mid, x + (y % 6) // 2, y, x + 3 + (y % 6) // 2, y + 1, "#ffffff")
        rect(mid, x - 3, 90, x + 12, 93, "#3a6a50")
    g = floor([("#58b04a", 3), ("#d8ac6c", 8), ("#c4975a", 10), ("#a87f4a", 40)], r, ["#e8c48a", "#8a6438", "#f4dcae"], "#58b04a")
    for x in range(30, W, 97):
        ellipse(g, x, GY + 3, 6, 3, "#9a9a8a")
        ellipse(g, x - 1, GY + 2, 4, 1, "#c8c8b8")
    return dict(sky=opaque_sky(["#4f9fe4", "#7cbcf0", "#a8d6f6", "#d2eefb"]), clouds=clouds(r), far=far, mid=mid, ground=g,
                front=tufts(r, ["#2f8a3a", "#4aa844", "#6cc85a"]))


def s2(r):  # vilarejo
    far = layer()
    ridge(far, height(r, 108, 40, 70, 3, True), "#8cc48a", GY)
    ridge(far, height(r, 118, 26, 50, 3, False), "#6aac6a", GY)
    mid = layer()
    walls = ["#e8c890", "#d8a878", "#f0dcae", "#c89870"]
    roofs = ["#b8453a", "#5a62b0", "#8a5030", "#c86a3a"]
    x = 6
    while x < W - 30:
        w = r.randint(18, 28)
        house(mid, x, 130, w, r.randint(18, 30), r.choice(walls), r.choice(roofs), r)
        x += w + r.randint(5, 14)
    for cx in (232, 556):  # torres
        rect(mid, cx - 7, 74, cx + 7, 130, "#e8e0d0")
        tri(mid, cx, 54, 74, 10, "#b8453a")
        rect(mid, cx - 1, 46, cx + 1, 56, "#5a3418")
        rect(mid, cx - 3, 80, cx + 3, 90, "#5a62b0")
    cx = 84  # moinho (as pás são animadas no jogo)
    for y in range(84, 130):
        rect(mid, cx - 8 - (y - 84) // 8, y, cx + 9 + (y - 84) // 8, y + 1, "#d8c8a8")
    tri(mid, cx, 72, 84, 11, "#8a5030")
    for x in range(18, W, 58):
        round_tree(mid, x + r.randint(-6, 6), 134, r.randint(6, 9), "#3f8a3a", "#66bc54")
    fence(mid, 135, "#efe6d0")
    for x, c in ((148, "#d63a4a"), (318, "#2a8ad0"), (470, "#e0a020")):  # barracas
        rect(mid, x, 120, x + 2, GY, "#6a4424")
        rect(mid, x + 24, 120, x + 26, GY, "#6a4424")
        for k in range(0, 30, 6):
            rect(mid, x - 2 + k, 114, x + 1 + k, 122, c)
            rect(mid, x + 1 + k, 114, x + 4 + k, 122, "#ffffff")
        rect(mid, x, 128, x + 26, GY, "#9a6a3c")
    g = floor([("#c9995c", 2), ("#b8854e", 44)], r, ["#d8ac6c", "#9a6c3c"])
    for row, y in enumerate(range(GY + 5, H, 7)):
        rect(g, 0, y, W, y + 1, "#8a5c34")
        for x in range((row % 2) * 9, W, 18):
            rect(g, x, y - 6, x + 1, y, "#8a5c34")
    return dict(sky=opaque_sky(["#4a9ee4", "#72baf0", "#9ed2f6", "#d8f0fa"]), clouds=clouds(r), far=far, mid=mid, ground=g,
                front=tufts(r, ["#3f8a3a", "#66bc54"], 22, 7))


def s3(r):  # rio outonal
    s = opaque_sky(["#7ea8d8", "#b8c8e0", "#ecd8c0", "#f8d8a0", "#f8c880"], 120)
    disc(s, 420, 88, 17, "#ffe8a8")
    disc(s, 420, 88, 13, "#fff6d0")
    far = layer()
    ridge(far, height(r, 108, 46, 50, 3, True), "#b88068", 120)
    ridge(far, height(r, 116, 24, 34, 3, True), "#9a6458", 120)
    mid = layer()
    leaves = [("#a8382a", "#d85a34"), ("#c86a1a", "#f09a2a"), ("#b89020", "#f0c440"), ("#5a7a2a", "#8ab03a")]
    for x in range(4, W, 8):
        d, lt = r.choice(leaves)
        round_tree(mid, x + r.randint(-2, 2), 114 + r.randint(-1, 2), r.randint(6, 10), d, lt)
    rect(mid, 0, 113, W, 117, "#c8a060")
    rect(mid, 0, 117, W, GY, "#3a7ab8")
    for y in range(119, GY, 2):
        for x in range(0, W, 3):
            if r.random() < 0.18:
                rect(mid, x, y, x + r.randint(2, 6), y + 1, r.choice(["#6aa8d8", "#a8d0ea", "#e8b070"]))
    for x in (170, 470):  # coretos
        for dx in (0, 22):
            rect(mid, x + dx, 98, x + dx + 2, 115, "#6a3a20")
        tri(mid, x + 12, 84, 99, 17, "#a8382a")
        rect(mid, x - 3, 114, x + 27, 118, "#8a5a30")
    fence(mid, 135, "#6a5848", 24)
    g = floor([("#b0a090", 3), ("#9a8a7c", 12), ("#86766a", 40)], r, ["#c0b0a0", "#6e6058"])
    for row, y in enumerate(range(GY + 6, H, 9)):
        rect(g, 0, y, W, y + 1, "#6e6058")
        for x in range((row % 2) * 13, W, 26):
            rect(g, x, y - 8, x + 1, y, "#6e6058")
    for x in range(40, W, 140):  # balaústres
        rect(g, x, GY - 14, x + 5, GY + 3, "#7a5a44")
        disc(g, x + 2, GY - 15, 3, "#a8886a")
    return dict(sky=s, clouds=clouds(r, 7, "#ffe8d0", "#e8b8a8"), far=far, mid=mid, ground=g,
                front=tufts(r, ["#a8382a", "#d87a2a", "#f0b040"], 24, 7))


def s4(r):  # vulcão
    s = opaque_sky(["#5a423c", "#9a6a54", "#d89a6a", "#f0c090"], 120)
    disc(s, 214, 30, 12, "#ffe0b0")
    disc(s, 214, 30, 9, "#fff4d8")
    far = layer()
    ridge(far, height(r, 118, 55, 60, 3, True), "#4a3430", GY)
    for cx, top, slope in ((365, 40, 0.95), (78, 78, 1.2)):
        for y in range(top, GY):
            w = int(8 + (y - top) * slope)
            far[y, max(0, cx - w):min(W, cx + w)] = C("#2e1a18")
        rect(far, cx - 12, top, cx + 12, top + 6, "#ff7a2a")
        rect(far, cx - 10, top + 5, cx + 10, top + 11, "#ffb347")
        for i in range(7):
            x0 = cx - 10 + i * 4 + r.randint(-1, 1)
            for y in range(top + 8, min(GY, top + 8 + r.randint(24, 66))):
                far[y, max(0, min(W - 1, x0 + int(math.sin(y / 5 + i) * 2)))] = C("#ff6a1f")
    mid = layer()
    ridge(mid, height(r, 130, 28, 30, 3, True), "#2a1a18", GY)
    for x in range(12, W, 46):  # obeliscos de basalto
        hh = r.randint(14, 34)
        tri(mid, x + r.randint(-8, 8), GY - hh, GY, r.randint(4, 8), "#1e1012")
    for x in range(0, W, 3):
        if r.random() < 0.55:
            rect(mid, x, GY - 3, x + 2, GY, "#ff5a1a")
    g = floor([("#4a3638", 5), ("#3a292b", 12), ("#2c1e20", 40)], r, ["#5a4144", "#14090b", "#ff8a3c"], "#5a4144")
    for x in range(10, W, 53):
        rect(g, x, GY + 14, x + 18, GY + 17, "#ff5a1a")
        rect(g, x + 1, GY + 14, x + 17, GY + 15, "#ffb347")
    return dict(sky=s, far=far, mid=mid, ground=g, front=rocks(r, "#140a0a", "#3a2422"))


def s5(r):  # neve
    far = layer()
    ridge(far, height(r, 96, 70, 55, 3, True), "#9db3d8", GY, "#ffffff", 22, 82)
    ridge(far, height(r, 112, 40, 38, 3, True), "#7f97c4", GY, "#f1f6ff", 14, 100)
    mid = layer()
    for x in range(8, W, 17):
        pine(mid, x + r.randint(-3, 3), 130 + r.randint(0, 3), r.randint(16, 30), "#27557a", "#3f7aa8", "#ffffff")
    for x in (132, 500):  # iglus
        ellipse(mid, x, GY, 22, 18, "#c8daf0")
        ellipse(mid, x - 2, GY - 1, 19, 15, "#eef6ff")
        for y in (GY - 10, GY - 4):
            rect(mid, x - 19, y, x + 17, y + 1, "#a8c0e0")
        ellipse(mid, x + 6, GY, 6, 8, "#3a5070")
    x = 372  # boneco de neve
    disc(mid, x, GY - 6, 8, "#ffffff")
    disc(mid, x, GY - 17, 6, "#ffffff")
    rect(mid, x - 5, GY - 25, x + 5, GY - 22, "#2a2a3a")
    rect(mid, x - 3, GY - 30, x + 3, GY - 25, "#2a2a3a")
    rect(mid, x + 2, GY - 17, x + 8, GY - 16, "#f08a2a")
    rect(mid, x - 6, GY - 12, x + 6, GY - 10, "#d63a3a")
    g = floor([("#ffffff", 3), ("#e5eefb", 5), ("#cddcf0", 40)], r, ["#ffffff", "#b8cbe6", "#9bb5d9"], "#ffffff")
    for x in range(30, W, 90):
        ellipse(g, x, GY + 2, 18, 3, "#ffffff")
    return dict(sky=opaque_sky(["#9cc4ea", "#c3dcf4", "#e6f1fb", "#f6fbff"], 120), clouds=clouds(r, 9, "#ffffff", "#d3e2f5"),
                far=far, mid=mid, ground=g, front=rocks(r, "#a8c0e4", "#ffffff", 26))


def s6(r):  # trevas
    s = opaque_sky(["#3c2e5c", "#6a5890", "#a08cb8", "#c8b8d8"], 125)
    disc(s, 420, 36, 17, "#e8dcf0")
    disc(s, 425, 33, 14, "#f8f0ff")
    far = layer()
    ridge(far, height(r, 108, 50, 50, 3, True), "#4a3868", GY)
    x = 250  # castelo
    for dx, wd, hh in ((0, 18, 52), (18, 40, 36), (58, 18, 62), (-22, 16, 32)):
        rect(far, x + dx, GY - 14 - hh, x + dx + wd, GY, "#241740")
        tri(far, x + dx + wd // 2, GY - 30 - hh, GY - 14 - hh, wd // 2 + 2, "#180e30")
        for wy in range(GY - 6 - hh, GY - 20, 12):
            rect(far, x + dx + wd // 2 - 1, wy, x + dx + wd // 2 + 1, wy + 4, "#ffd86a")
    mid = layer()
    ridge(mid, height(r, 126, 24, 30, 3, True), "#33244f", GY)
    for x in range(10, W, 29):
        dead_tree(mid, r, x + r.randint(-6, 6), 132 + r.randint(0, 3), r.randint(18, 40), "#1c1230")
    for x in range(30, W, 47):  # lápides
        xx = x + r.randint(-10, 10)
        rect(mid, xx, GY - 9, xx + 8, GY, "#5a4a7a")
        disc(mid, xx + 4, GY - 9, 4, "#5a4a7a")
        rect(mid, xx + 3, GY - 10, xx + 5, GY - 3, "#2a1c3f")
        rect(mid, xx + 1, GY - 8, xx + 7, GY - 6, "#2a1c3f")
    g = floor([("#54406e", 4), ("#43315a", 12), ("#33244a", 40)], r, ["#4d3273", "#120820", "#7a4fb0"], "#6a5088")
    return dict(sky=s, clouds=clouds(r, 7, "#8a78a8", "#6a5890"), far=far, mid=mid, ground=g,
                front=tufts(r, ["#120a24", "#2a1840", "#3a2457"], 30, 10))


def s7(r):  # ilha misteriosa
    s = opaque_sky(["#3ab8e0", "#6fd8e0", "#b8f0e0", "#fff6c8"], 120)
    disc(s, 230, 34, 20, "#fff7b0")
    disc(s, 230, 34, 15, "#ffffe0")
    fl = layer()  # ilhas flutuantes: balançam no jogo
    for cx, cy, sc in ((60, 56, 0.8), (178, 34, 1.0), (350, 40, 1.3), (424, 24, 0.9), (592, 52, 1.1)):
        k = lambda v: int(v * sc)
        ellipse(fl, cx, cy, k(22), k(5), "#5a7a4a")
        tri(fl, cx, cy + 2, cy + k(22), k(18), "#6b4f3a")
        rect(fl, cx - k(20), cy - 1, cx + k(20), cy + 1, "#7ec06a")
        disc(fl, cx - k(6), cy - k(8), k(5), "#3f8a5a")
        rect(fl, cx - k(7), cy - k(4), cx - k(5), cy, "#4a2e1a")
        rect(fl, cx + k(8), cy, cx + k(9) + 1, cy + k(16), "#a8e8f8")
    far = layer()
    ridge(far, height(r, 112, 40, 45, 3, False), "#1d6e6a", GY)
    mid = layer()
    for x in range(24, W, 61):  # palmeiras
        rect(mid, x, 100, x + 2, GY, "#6b4a2a")
        for k in range(6):
            a = -0.2 + k * 0.5 - 1.2
            for t in range(16):
                xx = min(W - 1, max(0, x + 1 + int(math.cos(a) * t)))
                yy = 100 + int(math.sin(a) * t * 0.7) + t // 4
                mid[yy:yy + 2, xx] = C("#2f9a5a")
    for x in range(14, W, 38):  # cristais
        hh = r.randint(14, 30)
        for k in range(3):
            tri(mid, x + k * 5 - 5, GY - hh + k * 4, GY, 3, ["#7affd8", "#b9fff0", "#4bd6c0"][k])
    for x in (118, 492):  # ruínas
        for dx in (0, 16, 32):
            hh = r.randint(20, 36)
            rect(mid, x + dx, GY - hh, x + dx + 7, GY, "#9aa890")
            rect(mid, x + dx - 1, GY - hh, x + dx + 8, GY - hh + 3, "#c0ccb0")
    g = floor([("#e8d49a", 4), ("#d4bd7e", 12), ("#b99f62", 40)], r, ["#f5e6b0", "#a08650", "#7affd8"], "#f0dfa8")
    return dict(sky=s, clouds=clouds(r, 6), float=fl, far=far, mid=mid, ground=g, front=tufts(r, ["#2f9a5a", "#4bd6c0"], 24, 8))


def s8(r):  # cassino
    s = np.zeros((H, W, 3), np.uint8)
    s[:] = C("#2a0f22")
    for x in range(0, W, 16):
        rect(s, x, 0, x + 8, H, "#34132a")
    far = layer()
    rect(far, 0, 0, W, 10, "#5a0f1f")
    for x in range(0, W, 12):
        rect(far, x, 0, x + 6, 22, "#8a1428")
        rect(far, x + 6, 0, x + 12, 22, "#6a0f20")
    rect(far, 0, 22, W, 25, "#f2c14e")
    for cx in range(60, W, 104):
        rect(far, cx, 25, cx + 1, 40, "#f2c14e")
        ellipse(far, cx, 44, 14, 6, "#f2c14e")
        ellipse(far, cx, 42, 10, 3, "#ffe9a8")
        for k in range(-3, 4):
            rect(far, cx + k * 4, 46, cx + k * 4 + 2, 52, "#fff3c4")
    for cx in range(112, W, 208):  # letreiros
        rect(far, cx - 26, 52, cx + 26, 70, "#f2c14e")
        rect(far, cx - 24, 54, cx + 24, 68, "#1a1a2e")
        for k, col in enumerate(["#ff5566", "#ffdd55", "#66ddff"]):
            tri(far, cx - 12 + k * 12, 56, 66, 4, col)
    mid = layer()
    for i, x in enumerate(range(6, W, 28)):
        if 250 < x < 390:
            continue
        rect(mid, x, 78, x + 22, GY, "#7a1020")
        rect(mid, x + 2, 82, x + 20, 100, "#1a1a2e")
        for k in range(3):
            rect(mid, x + 4 + k * 6, 86, x + 8 + k * 6, 96, ["#ffdd55", "#ff5566", "#66ddff"][(i + k) % 3])
        rect(mid, x + 2, 104, x + 20, 108, "#f2c14e")
        rect(mid, x + 8, 112, x + 14, 118, "#222222")
        rect(mid, x + 22, 82, x + 24, 98, "#d4d4d4")
    ellipse(mid, 320, 112, 54, 10, "#f2c14e")  # mesa da roleta
    ellipse(mid, 320, 111, 50, 8, "#0f6a3a")
    rect(mid, 312, 120, 328, GY, "#5a3418")
    disc(mid, 292, 106, 9, "#3a2412")
    disc(mid, 292, 106, 6, "#d63a3a")
    g = floor([("#a3142c", 4), ("#8a1024", 10), ("#6e0c1c", 44)], r, ["#b5223a", "#4f0914", "#f2c14e"])
    for y in range(GY + 4, H, 12):
        rect(g, 0, y, W, y + 1, "#541022")
    rect(g, 0, GY + 2, W, GY + 3, "#f2c14e")
    for x in range(0, W, 24):
        for k, y in enumerate(range(GY + 8, H, 12)):
            xx = x + (12 if k % 2 else 0)
            rect(g, xx, y, xx + 2, y + 2, "#c4962e")
    front = layer()
    for x in range(0, W, 48):  # cordão de isolamento
        rect(front, x, H - 9, x + 3, H, "#f2c14e")
        disc(front, x + 1, H - 9, 2, "#fff3c4")
        for t in range(48):
            y = H - 8 + int(math.sin(math.pi * t / 48) * 4)
            front[y:y + 2, (x + t) % W] = C("#8a1428")
    return dict(sky=s, far=far, mid=mid, ground=g, front=front)


def s9(r):  # floresta
    far = layer()
    ridge(far, height(r, 100, 46, 60, 3, True), "#5e8fa8", GY)
    ridge(far, height(r, 112, 30, 40, 3, True), "#3f7a5a", GY)
    mid = layer()
    for x in range(0, W, 9):
        pine(mid, x + r.randint(-2, 2), 128 + r.randint(0, 3), r.randint(20, 36), "#1f5a34", "#2f8a4a")
    for x in range(12, W, 36):
        round_tree(mid, x + r.randint(-4, 4), 132 + r.randint(0, 3), r.randint(7, 11), "#2f8a3a", "#52b84e")
    for x in (52, 236, 438, 604):  # troncos gigantes
        rect(mid, x, 20, x + 16, GY, "#5a3a22")
        rect(mid, x + 3, 20, x + 6, GY, "#7a5232")
        tri(mid, x + 8, GY - 12, GY + 2, 18, "#5a3a22")
        for k in range(6):
            disc(mid, x + r.randint(-18, 34), r.randint(12, 34), r.randint(10, 17), r.choice(["#1f5a34", "#2f8a3a", "#276a34"]))
    for x in (140, 372, 540):  # cogumelos
        rect(mid, x, GY - 9, x + 5, GY, "#e8e8d0")
        ellipse(mid, x + 2, GY - 10, 11, 6, "#d63a3a")
        for dx in (-6, 1, 7):
            disc(mid, x + 2 + dx, GY - 11, 1, "#ffffff")
    g = floor([("#58b04a", 3), ("#3f8a3a", 5), ("#8a6a3c", 8), ("#6e5230", 40)], r, ["#a0845a", "#4a3a22", "#7ed36a"], "#58b04a")
    s = opaque_sky(["#6ec1e8", "#a5dff2", "#d7f2ea"], 105)
    disc(s, 408, 26, 11, "#fff7b0")
    return dict(sky=s, clouds=clouds(r, 7), far=far, mid=mid, ground=g, front=tufts(r, ["#1f5a34", "#2f8a3a", "#52b84e"], 34, 11))


def s10(r):  # acampamento
    s = opaque_sky(["#5aa8e0", "#9ad0f0", "#d0ecf8"], 120)
    disc(s, 220, 30, 12, "#fff7b0")
    far = layer()
    ridge(far, height(r, 108, 40, 60, 3, True), "#4a7a98", GY)
    mid = layer()
    for x in range(0, W, 8):
        pine(mid, x + r.randint(-2, 2), 126 + r.randint(0, 4), r.randint(20, 40), "#14502a", "#2a8a46")
    for cx, col in ((112, "#4a7ac0"), (240, "#c4782a"), (405, "#c4782a"), (534, "#b8453a")):  # barracas
        tri(mid, cx, 106, GY, 24, col)
        tri(mid, cx, 110, GY, 9, "#2a1408")
        rect(mid, cx - 1, 99, cx + 1, 107, "#4a2e1a")
    x = 446  # carroça
    rect(mid, x, GY - 20, x + 36, GY - 6, "#8a5a30")
    ellipse(mid, x + 18, GY - 20, 18, 12, "#e8dcc0")
    rect(mid, x, GY - 20, x + 36, GY - 18, "#6a4424")
    for dx in (7, 29):
        disc(mid, x + dx, GY - 5, 6, "#3a2412")
        disc(mid, x + dx, GY - 5, 2, "#c4962e")
    for x in (172, 330, 362):  # troncos de sentar
        rect(mid, x, GY - 5, x + 20, GY, "#6a4424")
        ellipse(mid, x + 20, GY - 3, 3, 3, "#c4965e")
    rect(mid, 310, GY - 2, 330, GY + 1, "#5a3a1e")  # lenha da fogueira (o fogo é animado)
    g = floor([("#8a7a4a", 3), ("#6e5e38", 12), ("#5a4a2a", 40)], r, ["#5e4a2a", "#1a130b", "#ffb347"], "#8a7a4a")
    return dict(sky=s, clouds=clouds(r, 6), far=far, mid=mid, ground=g, front=tufts(r, ["#14502a", "#2a8a46"], 24, 8))


def s11(r):  # praia
    s = opaque_sky(["#2e8ae0", "#6ab8f0", "#a8dcf8", "#e0f4ff"], 100)
    disc(s, 395, 28, 14, "#fff7b0")
    disc(s, 395, 28, 10, "#ffffe0")
    far = layer()
    rect(far, 0, 96, W, GY, "#2a8ae0")
    for y in range(97, 126):
        for x in range(W):
            if (x * 3 + y * 7) % 23 == 0:
                far[y, x] = C("#8ccaf8")
            elif abs(x - 395) < 22 and (x + y) % 5 == 0:
                far[y, x] = C("#fff3c4")
    rect(far, 0, 96, W, 98, "#d0ecff")
    for cx, rx, hh in ((96, 46, 16), (250, 28, 10), (548, 60, 20)):  # ilhas
        ellipse(far, cx, 100, rx, hh, "#3f8a6a")
        rect(far, cx - rx, 101, cx + rx + 1, 120, "#2a8ae0")
        rect(far, cx - rx + 3, 100, cx + rx - 2, 102, "#e8d8a0")
    mid = layer()
    for x in (44, 66, 180, 430, 578, 600):  # coqueiros
        lean = r.choice((-1, 1))
        for k in range(48):
            xx = x + int(math.sin(k / 30) * 6 * lean)
            mid[GY - k, xx:xx + 3] = C("#6b4a2a")
        top = x + int(math.sin(47 / 30) * 6 * lean) + 1
        for k in range(7):
            a = -math.pi + k * math.pi / 6
            for t in range(24):
                xx = top + int(math.cos(a) * t)
                yy = GY - 48 + int(math.sin(a) * t * 0.55 + t * t / 46)
                mid[yy:yy + 3, max(0, xx - 1):xx + 2] = C("#1f8a4a" if k % 2 else "#2faa56")
        disc(mid, top, GY - 46, 3, "#7a4a1a")
    for x, col in ((130, "#d63a4a"), (356, "#2a6ad0"), (512, "#e0a020")):  # guarda-sóis
        rect(mid, x, GY - 22, x + 2, GY, "#e8e8e8")
        for k in range(-18, 19):
            top = GY - 24 - int(math.sqrt(max(0, 18 * 18 - k * k)) * 0.5)
            mid[top:GY - 22, x + 1 + k] = C(col if (k + 18) // 6 % 2 == 0 else "#ffffff")
    for x in range(0, W, 6):
        rect(mid, x, 124 + (x // 6) % 2, x + 5, 127, "#ffffff")
    rect(mid, 0, 126, W, GY, "#ffe9a8")
    g = floor([("#ffe9a8", 4), ("#f0d58a", 8), ("#e0c070", 8), ("#d4b062", 40)], r, ["#fff3c4", "#b89850", "#ffffff"])
    for x in range(50, W, 90):
        rect(g, x, GY + 20, x + 3, GY + 22, "#ff9ab0")
    return dict(sky=s, clouds=clouds(r, 8), far=far, mid=mid, ground=g, front=rocks(r, "#a8884a", "#e8d090", 18))


def s12(r):  # caverna
    s = opaque_sky(["#0c0a14", "#1c1626", "#2e2438"], 130)
    far = layer()
    ridge(far, height(r, 96, 20, 20, 3, False), "#18121e", GY)
    for x in range(20, W, 90):  # boca de túnel
        ellipse(far, x + r.randint(-10, 10), 112, 20, 28, "#08060e")
    mid = layer()
    for x in range(0, W, 14):
        hh = r.randint(10, 44)
        tri(mid, x + 6, 0, hh, 6, "#2c2238")
        tri(mid, x + 6, 0, hh - 3, 3, "#3d3150")
    for x in range(4, W, 40):
        hh = r.randint(14, 34)
        tri(mid, x + 8, GY - hh, GY, 7, "#241c30")
    for cx, cy, col in CRYSTALS:
        tri(mid, cx, cy - 8, cy + 8, 3, col)
        tri(mid, cx + 4, cy - 3, cy + 8, 2, col)
        tri(mid, cx - 4, cy, cy + 8, 2, col)
    for x in range(60, W, 130):  # vigas de mina
        rect(mid, x, 72, x + 5, GY, "#5a3a22")
        rect(mid, x + 40, 72, x + 45, GY, "#5a3a22")
        rect(mid, x - 3, 70, x + 48, 76, "#7a5232")
    x = 470  # carrinho
    rect(mid, x, GY - 14, x + 26, GY - 4, "#6a6a7a")
    for k in range(6):
        tri(mid, x + 4 + k * 4, GY - 20, GY - 14, 3, "#a28bff" if k % 2 else "#6affd0")
    for dx in (5, 21):
        disc(mid, x + dx, GY - 3, 3, "#2a2234")
    g = floor([("#4a3f58", 3), ("#392f46", 12), ("#2a2234", 40)], r, ["#5e5270", "#1a1422", "#a28bff"], "#4a3f58")
    for y in (GY + 30, GY + 38):  # trilho
        rect(g, 0, y, W, y + 2, "#8a8a9a")
    for x in range(0, W, 12):
        rect(g, x, GY + 28, x + 3, GY + 42, "#4a3222")
    return dict(sky=s, far=far, mid=mid, ground=g, front=rocks(r, "#100c18", "#2e2640"))


CRYSTALS = ((70, 70, "#6affd0"), (148, 100, "#ff8ae6"), (232, 62, "#a28bff"), (330, 58, "#a28bff"),
            (410, 80, "#6aaaff"), (525, 96, "#ff8ae6"), (600, 66, "#6affd0"))

STAGES = [s1, s2, s3, s4, s5, s6, s7, s8, s9, s10, s11, s12]


def rgba(im):
    alpha = np.where(np.all(im == KEY, axis=-1), 0, 255).astype(np.uint8)
    out = np.dstack([im, alpha])
    out[alpha == 0] = 0
    return Image.fromarray(out, "RGBA")


def save_stage(n, layers):
    out = os.path.join(ROOT, "assets", "stage-layers", f"stage{n}")
    os.makedirs(out, exist_ok=True)
    preview = Image.new("RGBA", (W, H))
    for name in ("sky", "clouds", "float", "far", "mid", "ground", "front"):
        if name in layers:
            img = rgba(layers[name])
            img.save(os.path.join(out, name + ".png"), optimize=True)
            preview.alpha_composite(img)
    return preview.crop((160, 0, 480, 180)).resize((1280, 720), Image.NEAREST).convert("RGB")


def main():
    for i, fn in enumerate(STAGES):
        n = i + 1
        thumb = save_stage(n, fn(random.Random(4100 + n)))
        thumb.save(os.path.join(ROOT, "assets", "legacy-art", "stages", f"stage{n}.webp"), "WEBP", lossless=True)
    # Cenário 13 é uma pintura: mantida no centro e estendida por espelhamento dos dois lados.
    src = Image.open(os.path.join(ROOT, "assets", "legacy-art", "stages", "stage13.webp")).convert("RGB")
    src = src.resize((1280, 720), Image.LANCZOS)
    wide = Image.new("RGB", (2560, 720))
    flipped = src.transpose(Image.FLIP_LEFT_RIGHT)
    wide.paste(flipped.crop((640, 0, 1280, 720)), (0, 0))
    wide.paste(src, (640, 0))
    wide.paste(flipped.crop((0, 0, 640, 720)), (1920, 0))
    out = os.path.join(ROOT, "assets", "stage-layers", "stage13")
    os.makedirs(out, exist_ok=True)
    wide.resize((640, 180), Image.LANCZOS).quantize(96, dither=Image.NONE).convert("RGBA").save(os.path.join(out, "sky.png"), optimize=True)
    print("ok")


if __name__ == "__main__":
    main()
