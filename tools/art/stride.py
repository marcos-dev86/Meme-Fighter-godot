#!/usr/bin/env python3
"""Ciclo de andar com as duas pernas se mexendo (Dogge, Soldado, Gadigago, Ninja, Tank, Dog King, Troll Face e Poseidon).

Nos quadros originais deles uma perna quase não sai do lugar. Aqui o
tronco vem de um walk original e a perna é recortada dele e usada duas vezes:
de perto e de longe (mais escura), meio ciclo atrasada.
Saída: assets/sprites-v2-extra/<personagem>/stride_0..stride_9.png.
Uso: python3 tools/art/stride.py [--force] [personagem ...]
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import binary_dilation, distance_transform_edt, label

from extra_frames import warp
from rig import Rig
from rig_data import DOGKING_WALK, RIGS

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "assets/sprites-v2"
OUT = ROOT / "assets/sprites-v2-extra"
FRAMES = 10
OUTLINE = (14, 9, 6, 255)


def mask_of(shape, polygon):
    image = Image.new("1", (shape[1], shape[0]))
    ImageDraw.Draw(image).polygon(polygon, fill=1)
    return np.array(image) & True


def cut(img, mask):
    out = np.zeros_like(img)
    out[mask] = img[mask]
    groups, count = label(out[..., 3] > 0, structure=np.ones((3, 3)))
    if count:
        sizes = np.bincount(groups.ravel())
        out[(sizes[groups] < 60) & (groups > 0)] = 0
    return out


def palette_of(img):
    return np.unique(img[img[..., 3] > 250][:, :3], axis=0).astype(float)


def tint(layer, palette, factor):
    """Clareia ou escurece uma perna usando só cores que o sprite já tem."""
    out = layer.copy()
    solid = out[..., 3] > 0
    wanted = out[solid][:, :3] * np.array(factor)
    nearest = ((wanted[:, None, :] - palette[None, :, :]) ** 2).sum(2).argmin(1)
    out[solid, :3] = palette[nearest]
    return out


def place(layer, pivot, target, angle):
    """Leva o ponto pivot até target, girando angle radianos (nearest, sem cor nova)."""
    c, s = np.cos(angle), np.sin(angle)
    move = np.array([[1, 0, target[0]], [0, 1, target[1]], [0, 0, 1.0]])
    turn = np.array([[c, -s, 0], [s, c, 0], [0, 0, 1.0]])
    back = np.array([[1, 0, -pivot[0]], [0, 1, -pivot[1]], [0, 0, 1.0]])
    inverse = np.linalg.inv(move @ turn @ back)
    image = Image.fromarray(layer, "RGBA")
    return image.transform(image.size, Image.Transform.AFFINE, tuple(inverse[:2].ravel()), Image.Resampling.NEAREST)


def outlined(layers, hip):
    """Junta a perna e fecha o contorno, menos junto do quadril, onde ela se funde ao tronco."""
    leg = Image.new("RGBA", layers[0].size)
    for layer in layers:
        leg.alpha_composite(layer)
    out = np.array(leg)
    solid = out[..., 3] > 100
    edge = solid & binary_dilation(~solid, iterations=2) & (out[..., :3].astype(int).sum(2) > 200)
    ys, xs = np.mgrid[0:out.shape[0], 0:out.shape[1]]
    edge &= (ys > hip[1] + 5) | (xs < hip[0] - 14)
    out[edge] = OUTLINE
    return Image.fromarray(out, "RGBA")


def merge_hip(canvas, leg, hip, radius=27):
    """Cola a perna no tronco sem deixar riscos de contorno soltos dentro da bacia."""
    under, over = np.array(canvas), np.array(leg)
    ys, xs = np.mgrid[0:over.shape[0], 0:over.shape[1]]
    near = (xs - hip[0]) ** 2 + (ys - hip[1]) ** 2 < radius ** 2
    stray = near & (over[..., 3] > 0) & (over[..., :3].astype(int).sum(2) < 200)
    over[stray & (under[..., 3] > 250) & (under[..., :3].astype(int).sum(2) > 200)] = 0
    canvas.alpha_composite(Image.fromarray(over, "RGBA"))


def close_outline(canvas):
    """Contorno de 1 px onde o recorte deixou cor clara encostada no fundo."""
    out = np.array(canvas)
    solid = out[..., 3] > 100
    out[solid & binary_dilation(~solid) & (out[..., :3].astype(int).sum(2) > 200)] = OUTLINE
    return Image.fromarray(out, "RGBA")


def direction(vector):
    return np.arctan2(vector[1], vector[0])


def leg_layers(cfg, parts, hip, ankle, toe_tilt):
    """Cinemática inversa: o joelho sempre dobra para a frente."""
    thigh = np.subtract(cfg["thigh_knee"], cfg["hip"])
    shin = np.subtract(cfg["shin_ankle"], cfg["shin_knee"])
    thigh_len, shin_len = np.linalg.norm(thigh), np.linalg.norm(shin)
    reach = ankle - hip
    dist = min(np.linalg.norm(reach), thigh_len + shin_len - 0.5)
    bend = np.arccos(np.clip((thigh_len ** 2 + dist ** 2 - shin_len ** 2) / (2 * thigh_len * dist), -1, 1))
    a = direction(reach) - bend
    knee = hip + thigh_len * np.array((np.cos(a), np.sin(a)))
    foot_at = hip + reach / np.linalg.norm(reach) * dist
    return [
        place(parts["thigh"], cfg["hip"], hip, a - direction(thigh)),
        place(parts["shin"], cfg["shin_knee"], knee, direction(foot_at - knee) - direction(shin)),
        place(parts["foot"], cfg["foot_ankle"], foot_at, toe_tilt),
    ]


def stretch(layer, pivot, end, target, target_end, width):
    """Gira e estica a perna inteira para ligar o quadril ao tornozelo (perna curta, sem joelho)."""
    base, wanted = np.subtract(end, pivot), np.subtract(target_end, target)
    turn = lambda a: np.array([[np.cos(a), -np.sin(a), 0], [np.sin(a), np.cos(a), 0], [0, 0, 1.0]])
    matrix = np.array([[1, 0, target[0]], [0, 1, target[1]], [0, 0, 1.0]]) @ turn(direction(wanted)) \
        @ np.diag((np.linalg.norm(wanted) / np.linalg.norm(base), width, 1.0)) @ turn(-direction(base)) \
        @ np.array([[1, 0, -pivot[0]], [0, 1, -pivot[1]], [0, 0, 1.0]])
    inverse = np.linalg.inv(matrix)
    image = Image.fromarray(layer, "RGBA")
    return image.transform(image.size, Image.Transform.AFFINE, tuple(inverse[:2].ravel()), Image.Resampling.NEAREST)


def stubby_layers(cfg, parts, hip, ankle, toe_tilt):
    return [
        stretch(parts["leg"], cfg["hip"], cfg["leg_ankle"], hip, ankle, cfg.get("thickness", 1.0)),
        place(parts["foot"], cfg["foot_ankle"], ankle, toe_tilt),
    ]


def ankle_at(cfg, phase, hip_x):
    """Metade do ciclo apoiada indo para trás; metade no ar voltando para a frente."""
    stride, ground = cfg["stride"], cfg["ground"]
    if phase < 0.5:
        return np.array((hip_x + stride - 4 * stride * phase, ground)), 0.0
    swing = (phase - 0.5) / 0.5
    tilt = np.radians(16) * np.sin(2 * np.pi * swing)
    return np.array((hip_x - stride + 2 * stride * swing, ground - cfg["lift"] * np.sin(np.pi * swing))), tilt


# ---------------------------------------------------------------- Dogge (walk2.png)
def dogge_torso(img, phase):
    """Tudo acima do quadril mais a bacia, com um leve balanço dos braços."""
    keep = mask_of(img.shape, [(40, 136), (88, 134), (82, 144), (66, 150), (50, 147), (42, 142)])
    keep[:140] = True
    swing = 5.0 * np.cos(2 * np.pi * phase)
    return warp(cut(img, keep), [(20, 126, -swing, 0), (14, 108, -swing * 0.6, 0), (124, 114, swing, 0), (122, 100, swing * 0.6, 0)],
                [(75, 25), (95, 45), (70, 90), (60, 135), (85, 125)])


DOGGE = {
    "source": "walk2",
    "hip": (60.0, 139.0),
    "thigh_knee": (82.0, 164.0), "shin_knee": (82.0, 164.0), "shin_ankle": (89.0, 186.0), "foot_ankle": (89.0, 186.0),
    "thigh": [(43, 127), (64, 126), (78, 141), (91, 154), (98, 168), (90, 173), (75, 173), (64, 164), (50, 155), (41, 141)],
    "shin": [(72, 157), (95, 157), (97, 172), (98, 184), (98, 191), (92, 197), (80, 197), (73, 182), (67, 168), (68, 161)],
    "foot": [(82, 182), (97, 182), (102, 177), (112, 177), (118, 184), (116, 193), (101, 197), (84, 200), (80, 192)],
    "torso": dogge_torso,
    "far_hip": (-6.0, -2.0),
    "near_tint": None,
    "far_tint": {"thigh": (0.8, 0.7, 0.6), "shin": (0.8, 0.7, 0.6), "foot": (0.8, 0.7, 0.6)},
    "center": 4.0, "ground": 183.0, "stride": 32.0, "lift": 11.0, "bob": 4.0, "arm_top": 0,
}


# ---------------------------------------------------------------- Soldado (walk2.png)
def soldier_torso(img, phase):
    """Tronco, braços e capa do original; a saia vermelha é completada onde a coxa passava."""
    keep = mask_of(img.shape, [(168, 100), (197, 100), (197, 127), (168, 127)])
    keep[:118] = True
    upper = cut(img, keep)
    skirt = Image.new("RGBA", (img.shape[1], img.shape[0]))
    draw = ImageDraw.Draw(skirt)
    sway = int(round(3 * np.sin(4 * np.pi * phase)))
    dark, light = tuple(img[138, 160]), tuple(img[126, 170])
    draw.polygon([(134, 115), (172, 116), (180 + sway, 141), (168 + sway, 147), (158, 142), (148 - sway, 152),
                  (136 - sway, 146), (128 - sway, 134)], fill=dark, outline=OUTLINE)
    draw.polygon([(160, 118), (170, 118), (176 + sway, 140), (166 + sway, 143)], fill=light)
    skirt.alpha_composite(Image.fromarray(upper, "RGBA"))
    return np.array(skirt)


SOLDIER = {
    "source": "walk2",
    "hip": (146.0, 124.0),
    "thigh_knee": (125.0, 147.0), "shin_knee": (180.0, 146.0), "shin_ankle": (179.0, 169.0), "foot_ankle": (178.0, 171.0),
    "thigh": [(120, 126), (134, 116), (152, 119), (152, 132), (143, 143), (133, 152), (119, 149), (117, 136)],
    "shin": [(166, 136), (185, 134), (197, 141), (198, 155), (191, 160), (191, 172), (170, 172), (169, 158), (165, 148)],
    "foot": [(163, 167), (191, 165), (193, 174), (208, 178), (208, 193), (163, 193)],
    "torso": soldier_torso,
    "far_hip": (5.0, -1.0),
    # Canela e bota foram recortadas da perna de longe: clareiam na de perto.
    "near_tint": {"shin": (1.5, 1.5, 1.35), "foot": (1.25, 1.25, 1.2)},
    "far_tint": {"thigh": (0.55, 0.6, 0.78), "shin": (0.8, 0.8, 0.88), "foot": (0.8, 0.8, 0.85)},
    # Pedaços da saia que vieram junto no recorte da coxa.
    "drop_red": ("thigh", "shin"),
    "center": -6.0, "ground": 171.0, "stride": 31.0, "lift": 14.0, "bob": 3.0, "arm_top": 124,
    "shadow": 196,
}

# ---------------------------------------------------------------- Gadigago (walk3.png, tênis do walk4)
def gadigago_torso(img, phase):
    """O nugget inteiro com os punhos, que balançam ao contrário das pernas."""
    keep = mask_of(img.shape, [(42, 139), (94, 139), (90, 147), (81, 153), (68, 157), (58, 155), (48, 148)])
    keep |= mask_of(img.shape, [(18, 100), (64, 100), (66, 140), (58, 147), (42, 147), (24, 141)])
    keep |= mask_of(img.shape, [(92, 139), (124, 139), (119, 146), (97, 147)])
    keep[:140] = True
    swing = 5.0 * np.cos(2 * np.pi * phase)
    return warp(cut(img, keep), [(34, 130, swing, 0), (48, 134, swing, 0), (114, 132, -swing * 0.8, 0)],
                [(75, 50), (90, 90), (80, 125), (60, 70), (72, 148)])


GADIGAGO = {
    "source": "walk3",
    "hip": (74.0, 148.0),
    "leg_ankle": (96.0, 178.0),
    "leg": [(62, 147), (78, 143), (91, 148), (99, 157), (103, 166), (104, 173), (100, 178), (91, 183), (85, 180),
            (77, 168), (66, 161), (60, 153)],
    # O tênis do walk3 está empinado; o do walk4 já vem reto.
    "foot_from": "walk4",
    "foot": [(160, 174), (164, 170), (171, 171), (177, 170), (180, 165), (187, 167), (191, 171), (198, 174),
             (202, 181), (198, 186), (185, 185), (175, 183), (161, 181)],
    "foot_ankle": (174.0, 171.0),
    "layers": stubby_layers,
    "thickness": 1.15, "hip_radius": 12,
    "torso": gadigago_torso,
    "far_hip": (-7.0, -2.0),
    "near_tint": None,
    "far_tint": {"leg": (0.82, 0.55, 0.45), "foot": (0.74, 0.74, 0.74)},
    "center": -5.0, "ground": 179.0, "stride": 25.0, "lift": 13.0, "bob": 4.0, "arm_top": 0,
    "shadow": 193, "oval_shadow": True,
    # O quadro pronto ocupa a mesma moldura do walk2, que dá o apoio no jogo.
    "canvas": "walk2", "shift": 78,
}

# ---------------------------------------------------------------- Tank (walk1.png)
def tank_torso(img, phase):
    """Tudo acima do quadril mais a bacia com a faixa laranja; os punhos balançam."""
    keep = mask_of(img.shape, [(46, 137), (114, 137), (106, 146), (94, 153), (74, 156), (62, 153), (50, 144)])
    keep[:138] = True
    swing = 5.0 * np.cos(2 * np.pi * phase)
    return warp(cut(img, keep), [(22, 108, swing, 0), (40, 100, swing * 0.6, 0), (155, 110, -swing, 0), (146, 100, -swing * 0.6, 0)],
                [(105, 45), (125, 90), (70, 80), (95, 125), (80, 150)])


TANK = {
    "source": "walk1",
    "hip": (95.0, 145.0),
    "thigh_knee": (118.0, 158.0), "shin_knee": (118.0, 158.0), "shin_ankle": (108.0, 183.0), "foot_ankle": (108.0, 183.0),
    "thigh": [(84, 141), (102, 136), (116, 140), (130, 150), (134, 160), (126, 168), (114, 168), (100, 160), (86, 152)],
    "shin": [(104, 154), (128, 154), (132, 164), (126, 172), (124, 184), (100, 186), (98, 178), (104, 170)],
    "foot": [(94, 179), (122, 178), (128, 182), (140, 186), (140, 199), (90, 199), (90, 188)],
    "torso": tank_torso,
    "far_hip": (-8.0, -2.0),
    "near_tint": None,
    "far_tint": {"thigh": (0.74, 0.7, 0.7), "shin": (0.74, 0.7, 0.7), "foot": (0.74, 0.7, 0.7)},
    "center": 2.0, "ground": 183.0, "stride": 29.0, "lift": 12.0, "bob": 3.0, "arm_top": 0,
    # Moldura larga o bastante para o apoio ficar no mesmo lugar do walk2.
    "width": 292,
}

# ---------------------------------------------------------------- Troll Face (walk5.png)
def troll_torso(img, phase):
    """Cabeça, braços e espinha do original; as mãos balançam ao contrário das pernas."""
    keep = mask_of(img.shape, [(54, 138), (76, 138), (70, 146), (62, 148)])
    keep[:139] = True
    swing = 6.0 * np.cos(2 * np.pi * phase)
    return warp(cut(img, keep), [(38, 108, swing, 0), (52, 96, swing * 0.5, 0), (106, 112, -swing, 0), (96, 118, -swing * 0.5, 0)],
                [(85, 30), (80, 90), (68, 125), (65, 140)])


TROLL_FACE = {
    "source": "walk5",
    "hip": (67.0, 140.0),
    "thigh_knee": (93.0, 163.0), "shin_knee": (93.0, 163.0), "shin_ankle": (102.0, 182.0), "foot_ankle": (102.0, 182.0),
    "thigh": [(58, 138), (72, 132), (80, 142), (100, 156), (104, 166), (92, 172), (80, 162), (66, 152)],
    "shin": [(86, 156), (102, 160), (108, 174), (112, 184), (100, 190), (92, 188), (86, 170)],
    "foot": [(92, 180), (104, 176), (110, 170), (122, 170), (123, 184), (112, 197), (96, 199), (90, 192)],
    "torso": troll_torso,
    "far_hip": (-4.0, -1.0), "hip_radius": 9,
    "near_tint": None,
    "far_tint": {"thigh": (0.62, 0.62, 0.62), "shin": (0.62, 0.62, 0.62), "foot": (0.62, 0.62, 0.62)},
    "center": -2.0, "ground": 182.0, "stride": 32.0, "lift": 14.0, "bob": 4.0, "arm_top": 0,
    # O walk2, que dá o apoio no jogo, tem o desenho mais à direita da moldura.
    "canvas": "walk2", "shift": 80,
}

# ---------------------------------------------------------------- Cara Tranquilo (walk2.png)
def cara_torso(img, phase):
    """Cabeça, moletom e braços; o quadril de calça é completado onde a coxa passava."""
    keep = mask_of(img.shape, [(28, 117), (142, 117), (142, 134), (108, 134), (104, 137), (92, 138), (80, 136),
                               (70, 129), (60, 120), (55, 126), (50, 135), (38, 137), (28, 126)])
    keep[:118] = True
    hips = [(58, 117), (103, 117), (102, 136), (94, 143), (82, 146), (70, 142), (61, 134)]
    pelvis = Image.new("RGBA", (img.shape[1], img.shape[0]))
    ImageDraw.Draw(pelvis).polygon(hips, fill=tuple(img[146, 70]), outline=OUTLINE)
    # Por cima do preenchimento entra o jeans original, para o quadril manter a textura do desenho.
    pelvis.alpha_composite(Image.fromarray(cut(img, mask_of(img.shape, hips)), "RGBA"))
    pelvis.alpha_composite(Image.fromarray(cut(img, keep), "RGBA"))
    swing = 5.0 * np.cos(2 * np.pi * phase)
    return warp(np.array(pelvis), [(40, 126, -swing, 0), (34, 114, -swing * 0.6, 0), (130, 115, swing, 0),
                                   (118, 120, swing * 0.6, 0)],
                [(90, 30), (90, 65), (85, 100), (65, 140), (95, 140)])


CARA_TRANQUILO = {
    "source": "walk2", "foot_from": "flash",
    "hip": (82.0, 132.0),
    "thigh_knee": (101.0, 156.0), "shin_knee": (101.0, 156.0), "shin_ankle": (103.0, 175.0), "foot_ankle": (103.0, 175.0),
    "thigh": [(72, 137), (80, 132), (94, 134), (104, 140), (112, 152), (114, 158), (106, 165), (94, 166), (88, 158),
              (80, 150), (73, 146)],
    "shin": [(90, 150), (111, 148), (116, 156), (117, 163), (113, 170), (104, 177), (95, 176), (91, 169), (89, 158)],
    "foot": [(92, 180), (97, 176), (108, 172), (112, 171), (117, 173), (127, 176), (132, 180), (132, 191), (93, 191),
             (92, 186)],
    "torso": cara_torso,
    "far_hip": (-8.0, -2.0),
    "near_tint": None,
    "far_tint": {"thigh": (0.72, 0.72, 0.78), "shin": (0.72, 0.72, 0.78), "foot": (0.76, 0.76, 0.8)},
    "center": -1.0, "ground": 175.0, "stride": 26.0, "lift": 12.0, "bob": 3.0, "arm_top": 0,
    "shadow": 189, "oval_shadow": True,
}


# ---------------------------------------------------------------- Sahur (walk2.png)
def sahur_torso(img, phase):
    """Corpo e braços do original, com a base do tronco fechada onde a coxa passava."""
    keep = np.zeros(img.shape[:2], dtype=bool)
    keep[:121] = True
    pelvis = Image.new("RGBA", (img.shape[1], img.shape[0]))
    draw = ImageDraw.Draw(pelvis)
    body, shade = tuple(img[110, 70]), tuple(img[120, 49])
    draw.polygon([(44, 116), (86, 116), (84, 128), (77, 139), (66, 144), (54, 143), (46, 134)], fill=body,
                 outline=OUTLINE)
    draw.polygon([(45, 116), (54, 116), (51, 130), (58, 141), (50, 137), (46, 130)], fill=shade)
    pelvis.alpha_composite(Image.fromarray(cut(img, keep), "RGBA"))
    swing = 6.0 * np.cos(2 * np.pi * phase)
    return warp(np.array(pelvis), [(22, 108, -swing, 0), (30, 92, -swing * 0.5, 0), (133, 102, swing, 0),
                                   (112, 108, swing * 0.5, 0)],
                [(85, 30), (80, 65), (68, 100), (60, 125), (78, 125)])


SAHUR = {
    "source": "walk2",
    "hip": (71.0, 133.0),
    "thigh_knee": (91.0, 153.0), "shin_knee": (91.0, 153.0), "shin_ankle": (93.0, 175.0), "foot_ankle": (93.0, 175.0),
    "thigh": [(62, 133), (66, 128), (72, 126), (79, 128), (87, 133), (101, 142), (104, 150), (100, 157), (90, 156),
              (80, 150), (69, 144), (63, 138)],
    "shin": [(84, 146), (104, 144), (103, 158), (102, 170), (100, 176), (85, 178), (84, 162), (83, 154)],
    "foot": [(84, 170), (100, 168), (104, 171), (112, 169), (124, 170), (127, 177), (119, 186), (104, 190), (88, 192),
             (81, 185), (82, 176)],
    "torso": sahur_torso,
    "far_hip": (-7.0, -2.0),
    "near_tint": None,
    "far_tint": {"thigh": (0.8, 0.68, 0.65), "shin": (0.8, 0.68, 0.65), "foot": (0.8, 0.68, 0.65)},
    "center": -3.0, "ground": 175.0, "stride": 26.0, "lift": 12.0, "bob": 5.0, "arm_top": 0,
}

# ------------------------------------------------- Sahur God e Sahur Evil (walk2.png)
def winged_torso(img, phase, rows, extras, hips, body, shade, shade_poly, hands, pins, darkest=110):
    """Tronco, asas e braços do original, com o quadril fechado onde a coxa passava."""
    keep = np.zeros(img.shape[:2], dtype=bool)
    keep[:rows] = True
    for polygon in extras:
        keep |= mask_of(img.shape, polygon)
    pelvis = Image.new("RGBA", (img.shape[1], img.shape[0]))
    draw = ImageDraw.Draw(pelvis)
    draw.polygon(hips, fill=tuple(img[body[1], body[0]]), outline=OUTLINE)
    draw.polygon(shade_poly, fill=tuple(img[shade[1], shade[0]]))
    # O sombreado do original por cima, sem os traços da perna que passava ali.
    painted = mask_of(img.shape, hips) & (img[..., 3] > 0) & (img[..., :3].astype(int).sum(2) > darkest)
    pelvis.alpha_composite(Image.fromarray(cut(img, painted), "RGBA"))
    ImageDraw.Draw(pelvis).line(hips + [hips[0]], fill=OUTLINE)
    pelvis.alpha_composite(Image.fromarray(cut(img, keep), "RGBA"))
    swing = 5.0 * np.cos(2 * np.pi * phase)
    return warp(np.array(pelvis), [(x, y, swing * amount, 0) for x, y, amount in hands], pins)


def god_torso(img, phase):
    extras = [[(48, 116), (68, 116), (74, 127), (73, 138), (66, 144), (56, 143), (48, 134)],
              [(22, 112), (50, 112), (52, 133), (34, 141), (24, 134)],
              [(94, 110), (132, 110), (130, 127), (96, 128)]]
    return winged_torso(img, phase, 118, extras,
                        [(62, 108), (86, 110), (87, 127), (84, 137), (76, 142), (66, 140), (60, 128)],
                        (75, 110), (66, 116), [(63, 112), (68, 112), (66, 130), (72, 139), (65, 137), (61, 128)],
                        [(60, 134, -1.0), (50, 112, -0.5), (118, 110, 1.0), (104, 112, 0.5)],
                        [(88, 40), (88, 75), (80, 100), (30, 80), (76, 128)], darkest=640)


def evil_torso(img, phase):
    return winged_torso(img, phase, 121, [],
                        [(63, 116), (87, 116), (86, 128), (80, 138), (72, 142), (63, 140), (56, 131), (57, 122)],
                        (72, 114), (62, 120), [(63, 118), (68, 118), (62, 130), (68, 139), (62, 138), (57, 130)],
                        [(138, 105, 1.0), (115, 112, 0.5)],
                        [(90, 40), (90, 75), (80, 105), (40, 75), (72, 130)])


SAHUR_GOD = {
    "source": "walk2",
    "hip": (80.0, 128.0),
    "thigh_knee": (99.0, 149.0), "shin_knee": (99.0, 149.0), "shin_ankle": (99.0, 171.0), "foot_ankle": (99.0, 171.0),
    "thigh": [(76, 133), (81, 128), (87, 126), (92, 129), (103, 138), (109, 145), (109, 152), (100, 156), (93, 150),
              (84, 142), (78, 139)],
    "shin": [(91, 146), (109, 143), (108, 160), (108, 170), (104, 175), (92, 175), (90, 162), (90, 152)],
    "foot": [(90, 168), (94, 165), (108, 165), (112, 168), (122, 168), (129, 173), (127, 181), (116, 186), (90, 186),
             (87, 178), (89, 172)],
    "torso": god_torso,
    "far_hip": (-7.0, -2.0),
    "near_tint": None,
    "far_tint": {"thigh": (0.8, 0.76, 0.78), "shin": (0.8, 0.76, 0.78), "foot": (0.8, 0.76, 0.78)},
    "center": -6.0, "ground": 171.0, "stride": 24.0, "lift": 11.0, "bob": 4.0, "arm_top": 0,
    "shadow": 190, "oval_shadow": True,
}

SAHUR_EVIL = {
    "source": "walk2",
    "hip": (79.0, 133.0),
    "thigh_knee": (102.0, 150.0), "shin_knee": (102.0, 150.0), "shin_ankle": (96.0, 176.0), "foot_ankle": (96.0, 176.0),
    "thigh": [(74, 137), (79, 132), (85, 130), (92, 134), (104, 140), (112, 146), (111, 154), (102, 158), (94, 151),
              (84, 145), (77, 143)],
    "shin": [(96, 148), (111, 145), (111, 158), (107, 167), (104, 177), (96, 180), (90, 178), (91, 166), (97, 157)],
    "foot": [(86, 174), (92, 171), (103, 171), (108, 175), (117, 176), (127, 182), (128, 189), (118, 192), (104, 191),
             (84, 189), (81, 182), (83, 176)],
    "torso": evil_torso,
    "far_hip": (-7.0, -2.0),
    "near_tint": None,
    "far_tint": {"thigh": (0.68, 0.6, 0.62), "shin": (0.68, 0.6, 0.62), "foot": (0.68, 0.6, 0.62)},
    "center": -6.0, "ground": 176.0, "stride": 28.0, "lift": 12.0, "bob": 5.0, "arm_top": 0,
    "shadow": 192, "oval_shadow": True,
}

CHARACTERS = {"dogge": DOGGE, "soldier": SOLDIER, "gadigago": GADIGAGO, "tank": TANK, "troll_face": TROLL_FACE,
              "cara_tranquilo": CARA_TRANQUILO, "sahur": SAHUR,
              "sahur_god": SAHUR_GOD, "sahur_evil": SAHUR_EVIL}

# O Ninja anda agachado, com os pés afastados: cada perna dá o seu passo sem cruzar com a outra.
# Usa o mesmo boneco de recorte do pulo (rig_data.NINJA), tirado da guarda.
# O Dog King tem as pernas quase todas sob a capa: só os pés deslizam e a capa balança.
RIG_WALKS = {"ninja": {"stride": 12.0, "lift": 12.0, "arm": 7.0},
             "dogking": {"rig": DOGKING_WALK, "stride": 9.0, "lift": 8.0, "cape": 4.0}}


# ---------------------------------------------------------------- Poseidon (idle.png)
# Os quatro walks originais desenham o Poseidon menor e mais baixo que o parado. O ciclo novo sai
# do idle: cada pata dá o seu passo, o corpo quica e os punhos balançam ao contrário.
POSEIDON = {
    "source": "idle",
    "pad": 16,
    "near": {"thigh": [(108, 160), (124, 155), (139, 165), (141, 184), (128, 191), (112, 188), (103, 177)],
             "shin": [(101, 179), (115, 174), (129, 181), (129, 196), (121, 206), (113, 216), (88, 217), (72, 214),
                      (84, 199), (97, 190)],
             "foot": [(66, 210), (84, 208), (114, 209), (114, 223), (105, 230), (84, 230), (70, 227), (62, 222)],
             "hip": (125, 165), "knee": (115, 187), "ankle": (96, 214), "home": 102, "stride": 16.0, "lift": 13.0},
    "far": {"thigh": [(162, 160), (177, 158), (192, 172), (193, 186), (180, 187), (167, 177)],
            "shin": [(178, 176), (193, 173), (201, 186), (199, 192), (207, 200), (207, 214), (182, 216), (175, 208),
                     (174, 192), (182, 188)],
            "foot": [(172, 209), (192, 207), (208, 209), (226, 215), (226, 225), (205, 225), (190, 219), (172, 222)],
            "hip": (171, 165), "knee": (188, 183), "ankle": (192, 213), "home": 186, "stride": 15.0, "lift": 12.0},
    "fist": [(72, 139), (96, 141), (105, 153), (102, 169), (108, 177), (101, 188), (83, 190), (73, 178), (76, 162),
             (69, 150)],
    # Atrás das peças recortadas fica a sombra escura do próprio corpo.
    "behind": [[(104, 150), (146, 150), (142, 176), (126, 184), (104, 178), (100, 164)],
               [(150, 150), (178, 150), (186, 168), (172, 180), (156, 174)],
               [(62, 130), (112, 126), (112, 182), (80, 190), (62, 180)]],
}


def two_bones(leg, hip, ankle):
    """Cinemática inversa com o joelho para a frente; a perna estica um pouco se precisar."""
    upper = np.linalg.norm(np.subtract(leg["knee"], leg["hip"]))
    lower = np.linalg.norm(np.subtract(leg["ankle"], leg["knee"]))
    reach = ankle - hip
    dist = np.linalg.norm(reach)
    scale = max(1.0, dist / (upper + lower - 0.5))
    upper, lower = upper * scale, lower * scale
    bend = np.arccos(np.clip((upper ** 2 + dist ** 2 - lower ** 2) / (2 * upper * dist), -1, 1))
    angle = direction(reach) - bend
    return hip + upper * np.array((np.cos(angle), np.sin(angle)))


def beast_leg(leg, parts, phase, bob, pad, size):
    """Uma pata num ponto do ciclo: metade apoiada indo para trás, metade no ar voltando."""
    forward, lift = step(leg, phase)
    offset = np.array((pad, pad))
    hip = np.array(leg["hip"], float) + offset + bob
    ankle = np.array((leg["home"] + forward, leg["ankle"][1] - lift), float) + offset
    knee = two_bones(leg, hip, ankle)
    move = lambda point: tuple(np.add(point, offset))
    tilt = np.radians(12) * np.sin(2 * np.pi * (phase - 0.5) / 0.5) if phase >= 0.5 else 0.0
    canvas = Image.new("RGBA", size)
    for layer in (stretch(parts["thigh"], move(leg["hip"]), move(leg["knee"]), hip, knee, 1.0),
                  stretch(parts["shin"], move(leg["knee"]), move(leg["ankle"]), knee, ankle, 1.0),
                  place(parts["foot"], move(leg["ankle"]), ankle, tilt)):
        canvas.alpha_composite(layer)
    return canvas


def build_beast_walk(char, force):
    cfg = POSEIDON
    pad = cfg["pad"]
    source = np.array(Image.open(SRC / char / f"{cfg['source']}.png").convert("RGBA"))
    img = np.pad(source, ((pad, pad), (pad, pad), (0, 0)))
    shape = lambda polygon: mask_of(img.shape, [(x + pad, y + pad) for x, y in polygon])
    fist_mask = shape(cfg["fist"])
    fist = cut(img, fist_mask)
    taken = fist_mask.copy()
    legs = {}
    for side in ("near", "far"):
        legs[side] = {}
        for name in ("thigh", "shin", "foot"):
            mask = shape(cfg[side][name])
            taken |= mask
            legs[side][name] = cut(img, mask & ~fist_mask)
    torso = cut(img, ~taken & (img[..., 3] > 0))
    # A cor escura mais usada do sprite, fora o preto do contorno, fecha o fundo das peças.
    values, counts = np.unique(img[img[..., 3] > 250][:, :3], axis=0, return_counts=True)
    dark = (values.sum(1) > 40) & (values.sum(1) < 130)
    shade = (*values[dark][counts[dark].argmax()], 255)
    back = np.zeros_like(img)
    for polygon in cfg["behind"]:
        back[shape(polygon) & (torso[..., 3] < 100) & (img[..., 3] > 100)] = shade
    size = (img.shape[1], img.shape[0])
    folder = OUT / char
    folder.mkdir(parents=True, exist_ok=True)
    at = lambda x, y, dx, dy: (x + pad, y + pad, dx, dy)
    for index in range(FRAMES):
        path = folder / f"stride_{index}.png"
        if path.exists() and not force:
            continue
        phase = index / FRAMES
        turn = 2 * np.pi * phase
        bob = np.array((0.0, -round(4.0 * abs(np.sin(turn)))))
        swing = np.cos(turn)
        upper = warp(torso, [at(208, 158, 7 * swing, -2 * abs(swing)), at(12, 178, 0, 4 * np.sin(2 * turn)),
                             at(60, 145, 0, 2 * np.sin(2 * turn - 1)), at(180, 40, 1.5 * np.sin(2 * turn), 0)],
                     [(x + pad, y + pad) for x, y in ((135, 90), (130, 140), (170, 120), (90, 125), (150, 170))])
        # Fundo escuro, pata de longe, corpo, pata de perto e o punho na frente de tudo.
        canvas = place(back, (0, 0), bob, 0.0)
        canvas.alpha_composite(beast_leg(cfg["far"], legs["far"], (phase + 0.5) % 1.0, bob, pad, size))
        canvas.alpha_composite(place(upper, (0, 0), bob, 0.0))
        canvas.alpha_composite(beast_leg(cfg["near"], legs["near"], phase, bob, pad, size))
        canvas.alpha_composite(place(fist, (0, 0), bob + np.array((round(-7 * swing), round(-3 * abs(swing)))), 0.0))
        # A folga fica só em cima: o jogo apoia no chão a última linha da imagem.
        close_outline(canvas).crop((0, 0, size[0], pad + source.shape[0])).save(path, optimize=True)


def step(cfg, phase):
    """Quanto o pé anda e sobe: metade do ciclo no chão indo para trás, metade no ar."""
    if phase < 0.5:
        return cfg["stride"] * (1.0 - 4.0 * phase), 0.0
    swing = (phase - 0.5) / 0.5
    return cfg["stride"] * (2.0 * swing - 1.0), cfg["lift"] * np.sin(np.pi * swing)


def build_rig_walk(char, force):
    cfg = RIG_WALKS[char]
    spec = cfg.get("rig", RIGS[char])
    rig = Rig(np.array(Image.open(SRC / char / f"{spec['source']}.png").convert("RGBA")), spec)
    folder = OUT / char
    folder.mkdir(parents=True, exist_ok=True)
    for index in range(FRAMES):
        path = folder / f"stride_{index}.png"
        if path.exists() and not force:
            continue
        phase = index / FRAMES
        frame = {"torso": (0, 0, -2.0 * abs(np.sin(2 * np.pi * phase))),
                 "front_arm": (cfg.get("arm", 0.0) * np.cos(2 * np.pi * phase), 0, 0)}
        if "cape" in cfg:
            sway, turn = cfg["cape"], 2 * np.pi * phase
            frame["warp"] = [(20, 140, sway * np.sin(turn), sway * np.cos(turn)),
                             (24, 172, sway * np.sin(turn - 1), sway * np.cos(turn - 1)),
                             (60, 110, sway * 0.4 * np.sin(turn + 1), sway * 0.4 * np.cos(turn + 1))]
        for side, offset in (("front", 0.0), ("back", 0.5)):
            x, lift = step(cfg, (phase + offset) % 1.0)
            # Agachado, a perna desliza inteira: girar um apoio tão aberto faria o corpo pular.
            frame[f"leg_{side}"] = (0, round(x), -round(lift))
        Image.fromarray(rig.pose(frame), "RGBA").save(path, optimize=True)


def ground_shadow(cfg, img, ankles):
    """Sombra sob cada pé, na cor da sombra desenhada no original."""
    layer = Image.new("RGBA", (img.shape[1], img.shape[0]))
    if "shadow" not in cfg:
        return layer
    row = cfg["shadow"]
    solid = np.nonzero(img[row:, :, 3] > 200)
    color = tuple(img[row + solid[0][0], solid[1][0]])
    draw = ImageDraw.Draw(layer)
    for ankle in ankles:
        x = int(round(ankle[0]))
        if cfg.get("oval_shadow"):
            draw.ellipse([x - 18, row - 1, x + 28, row + 5], fill=color)
        else:
            draw.rectangle([x - 14, row, x + 26, row + 2], fill=color)
    return layer


def build(char, force):
    if char == "poseidon":
        build_beast_walk(char, force)
        return
    if char in RIG_WALKS:
        build_rig_walk(char, force)
        return
    cfg = CHARACTERS[char]
    img = np.array(Image.open(SRC / char / f"{cfg['source']}.png").convert("RGBA"))
    colors = palette_of(img)
    layers = cfg.get("layers", leg_layers)
    parts = {name: cut(img, mask_of(img.shape, cfg[name])) for name in ("thigh", "shin", "leg") if name in cfg}
    feet = img
    if "foot_from" in cfg:
        feet = np.array(Image.open(SRC / char / f"{cfg['foot_from']}.png").convert("RGBA"))
        feet = np.array(Image.fromarray(feet).crop((0, 0, img.shape[1], img.shape[0])))
    parts["foot"] = cut(feet, mask_of(feet.shape, cfg["foot"]))
    for name in cfg.get("drop_red", ()):
        rgb = parts[name][..., :3].astype(int)
        red = (rgb[..., 0] > 80) & (rgb[..., 0] > 2 * rgb[..., 1]) & (parts[name][..., 3] > 0)
        good = (parts[name][..., 3] > 250) & ~red & (rgb.sum(2) > 200)
        _, (iy, ix) = distance_transform_edt(~good, return_indices=True)
        parts[name][red] = parts[name][iy[red], ix[red]]
    near = dict(parts)
    for name, factor in (cfg["near_tint"] or {}).items():
        near[name] = tint(parts[name], colors, factor)
    far = dict(parts)
    for name, factor in cfg["far_tint"].items():
        far[name] = tint(parts[name], colors, factor)
    folder = OUT / char
    folder.mkdir(parents=True, exist_ok=True)
    hip = np.array(cfg["hip"])
    for index in range(FRAMES):
        path = folder / f"stride_{index}.png"
        if path.exists() and not force:
            continue
        phase = index / FRAMES
        bob = np.array((0.0, -cfg["bob"] * abs(np.sin(2 * np.pi * phase))))
        upper = cfg["torso"](img, phase)
        near_hip = hip + bob
        far_hip = hip + np.array(cfg["far_hip"]) + bob
        far_ankle, far_tilt = ankle_at(cfg, (phase + 0.5) % 1.0, hip[0] + cfg["center"])
        near_ankle, near_tilt = ankle_at(cfg, phase, hip[0] + cfg["center"])
        canvas = ground_shadow(cfg, img, (far_ankle, near_ankle))
        canvas.alpha_composite(outlined(layers(cfg, far, far_hip, far_ankle, far_tilt), far_hip))
        canvas.alpha_composite(place(upper, (0, 0), bob, 0.0))
        merge_hip(canvas, outlined(layers(cfg, near, near_hip, near_ankle, near_tilt), near_hip), near_hip,
                  cfg.get("hip_radius", 27))
        if cfg["arm_top"]:
            # O braço de perto continua na frente da coxa.
            arm = np.array(place(upper, (0, 0), bob, 0.0))
            arm[cfg["arm_top"]:] = 0
            arm[:, :int(hip[0])] = 0
            canvas.alpha_composite(Image.fromarray(arm, "RGBA"))
        frame = close_outline(canvas)
        if "canvas" in cfg:
            with Image.open(SRC / char / f"{cfg['canvas']}.png") as sized:
                moved = Image.new("RGBA", sized.size)
            moved.alpha_composite(frame.crop((0, 0, min(frame.width, moved.width - cfg["shift"]), frame.height)),
                                  (cfg["shift"], 0))
            frame = moved
        if "width" in cfg:
            wide = Image.new("RGBA", (cfg["width"], frame.height))
            wide.paste(frame, (0, 0))
            frame = wide
        frame.save(path, optimize=True)


if __name__ == "__main__":
    for name in [a for a in sys.argv[1:] if a != "--force"] or [*CHARACTERS, *RIG_WALKS, "poseidon"]:
        build(name, "--force" in sys.argv)
        print(name, "ok")
