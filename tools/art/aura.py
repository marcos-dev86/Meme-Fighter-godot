#!/usr/bin/env python3
"""Animação de carregar aura do Orc, do Soldado, do Ninja, do Mystic, do Tank, do Dog King,
do Poseidon, do Troll Face, do Cara Tranquilo e do Sahur.

Orc e Soldado partem das artes-chave do autor, reduzidas em tools/art/aura/<personagem>.png.
Os demais partem do próprio charge.png original, que não é alterado. Saem seis quadros em
assets/sprites-v2-extra/<personagem>/charge_a..charge_f.png: o corpo quase parado
(respira e balança cabelo e capa), as chamas subindo, as fagulhas, as pedras
flutuando e o disco no chão.

Uso: python3 tools/art/aura.py [--force] [personagem ...]
     python3 tools/art/aura.py --import <arte.png> <personagem>   (refaz a arte reduzida)
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import binary_dilation, binary_fill_holes, distance_transform_edt, label

from extra_frames import warp

ROOT = Path(__file__).resolve().parents[2]
BASES = ROOT / "tools/art/aura"
SOURCES = ROOT / "assets/sprites-v2"
OUT = ROOT / "assets/sprites-v2-extra"
FRAMES = "abcdef"
STRETCH = (1.0, 1.035, 1.06, 1.045, 1.01, 0.975)
BREATH = (0, 0, 1, 2, 1, 0)
# Margem abaixo dos pés, igual à dos sprites originais.
UNDER_FEET = 6
TOP_ROOM = 20

CHARACTERS = {
    "orc": {
        # Altura do corpo na arte-chave e no idle do jogo: define a redução.
        "scale": 172 / 475,
        "feet": (135, 289),
        "waist": 225,
        # Contorno folgado do corpo, em pixels da arte reduzida.
        "body": [(114, 137), (124, 122), (140, 116), (162, 119), (178, 136), (180, 150), (189, 160), (189, 178),
                 (180, 180), (179, 190), (173, 196), (168, 200), (174, 208), (184, 209), (195, 218), (194, 230),
                 (184, 235), (178, 235), (172, 228), (168, 232), (180, 244), (180, 260), (181, 268), (191, 280),
                 (192, 289), (152, 290), (151, 260), (146, 259), (139, 270), (131, 264), (128, 246), (122, 258),
                 (111, 268), (109, 290), (78, 290), (77, 276), (86, 262), (86, 254), (96, 240), (108, 232),
                 (98, 238), (85, 229), (74, 220), (69, 218), (69, 208), (76, 198), (83, 190), (90, 174),
                 (92, 166), (110, 152), (112, 148), (128, 150), (134, 146), (126, 146), (114, 139)],
        "flutter": [((118, 138), (-3, 1)), ((150, 124), (-1, -1)), ((138, 265), (1, 0))],
        "still": [(160, 160), (140, 200), (90, 210), (180, 220), (95, 280), (175, 280), (140, 240)],
    },
    "soldier": {
        "scale": 195 / 510,
        "feet": (160, 297),
        "waist": 230,
        "body": [(109, 119), (130, 112), (144, 103), (162, 100), (178, 106), (179, 113), (198, 116), (206, 128),
                 (208, 138), (210, 150), (202, 156), (202, 160), (210, 166), (209, 184), (200, 188), (200, 196),
                 (216, 198), (226, 208), (225, 220), (214, 228), (202, 224), (194, 218), (210, 242), (202, 248),
                 (210, 248), (216, 258), (214, 274), (208, 276), (210, 280), (224, 284), (226, 297), (179, 297),
                 (178, 272), (184, 258), (182, 250), (162, 250), (154, 256), (144, 268), (134, 274), (126, 280),
                 (124, 297), (95, 297), (96, 284), (106, 270), (116, 260), (118, 252), (126, 244), (128, 240),
                 (116, 238), (96, 248), (82, 240), (82, 224), (98, 208), (114, 200), (116, 190), (98, 194),
                 (76, 190), (76, 180), (96, 160), (110, 156), (130, 152), (144, 148), (154, 138), (150, 130),
                 (144, 138), (128, 140), (110, 126)],
        "flutter": [((82, 186), (-3, -2)), ((88, 240), (-3, 1)), ((112, 120), (-3, 1))],
        "still": [(170, 130), (170, 200), (150, 180), (210, 215), (110, 285), (200, 285), (170, 240)],
    },
    "ninja": {
        "original": True,
        "wave": 0.6,
        "feet": (111, 182),
        "under": 18,
        "waist": 150,
        "body": [(84, 98), (90, 88), (98, 80), (108, 74), (128, 74), (140, 82), (146, 92), (146, 104), (138, 112),
                 (132, 118), (136, 128), (146, 130), (164, 130), (170, 146), (164, 154), (150, 154), (144, 148),
                 (152, 160), (162, 168), (168, 186), (140, 190), (132, 166), (120, 164), (122, 174), (118, 182),
                 (102, 180), (100, 166), (90, 172), (82, 176), (80, 188), (56, 190), (58, 176), (66, 162),
                 (54, 164), (48, 170), (50, 150), (58, 142), (56, 124), (66, 116), (80, 108)],
        "flutter": [((64, 130), (-3, 1)), ((52, 164), (-2, -1))],
        "still": [(115, 100), (130, 150), (100, 130), (68, 185), (150, 185), (110, 175)],
        "rocks": [[(40, 70), (64, 70), (64, 102), (40, 102)], [(22, 112), (52, 112), (52, 152), (22, 152)],
                  [(86, 38), (104, 38), (104, 62), (86, 62)], [(135, 50), (148, 50), (148, 65), (135, 65)],
                  [(158, 86), (184, 86), (184, 122), (158, 122)], [(173, 118), (202, 118), (202, 154), (173, 154)],
                  [(168, 155), (196, 155), (196, 186), (168, 186)], [(3, 152), (28, 152), (28, 182), (3, 182)],
                  [(195, 166), (219, 166), (219, 184), (195, 184)]],
    },
    "mystic": {
        "original": True,
        "wave": 0.6,
        "feet": (122, 184),
        "under": 16,
        "waist": 128,
        "body": [(74, 22), (84, 24), (120, 28), (152, 38), (160, 52), (164, 74), (177, 80), (171, 85), (158, 86),
                 (162, 96), (168, 112), (178, 124), (194, 128), (200, 140), (194, 152), (178, 150), (170, 142),
                 (168, 150), (174, 160), (184, 178), (176, 188), (170, 186), (166, 194), (80, 194), (60, 190),
                 (50, 180), (62, 166), (82, 148), (80, 144), (64, 150), (58, 136), (60, 128), (50, 128),
                 (52, 114), (62, 111), (76, 110), (86, 90), (84, 80), (96, 76), (92, 66), (102, 52), (90, 40),
                 (78, 30)],
        "flutter": [((86, 40), (-2, 1)), ((64, 172), (-3, -1)), ((176, 172), (3, -1))],
        "still": [(130, 60), (130, 100), (130, 150), (100, 188), (150, 188), (65, 125), (185, 138)],
        "rocks": [[(34, 85), (58, 85), (58, 124), (34, 124)], [(22, 132), (54, 132), (54, 169), (22, 169)],
                  [(22, 165), (48, 165), (48, 193), (22, 193)], [(188, 86), (214, 86), (214, 122), (188, 122)],
                  [(196, 138), (227, 138), (227, 174), (196, 174)], [(190, 172), (216, 172), (216, 194), (190, 194)]],
    },
    "tank": {
        "original": True,
        "wave": 0.6,
        "feet": (106, 193),
        "under": 7,
        "waist": 150,
        "body": [(92, 72), (112, 66), (132, 68), (146, 80), (142, 100), (156, 104), (160, 122), (148, 130), (150, 142),
                 (144, 146), (152, 156), (158, 176), (162, 193), (122, 195), (118, 182), (122, 164), (106, 166),
                 (92, 180), (80, 195), (46, 195), (48, 180), (64, 166), (72, 150), (82, 140), (74, 132), (64, 124),
                 (66, 102), (86, 96), (86, 82)],
        "flutter": [((98, 76), (-2, 1)), ((128, 72), (2, 0))],
        "still": [(115, 100), (110, 130), (115, 160), (65, 188), (145, 188), (75, 115), (152, 115)],
        "rocks": [[(28, 108), (60, 108), (60, 147), (28, 147)], [(26, 146), (46, 146), (46, 167), (26, 167)],
                  [(20, 166), (39, 166), (39, 186), (20, 186)], [(165, 111), (189, 111), (189, 142), (165, 142)],
                  [(178, 133), (198, 133), (198, 156), (178, 156)], [(156, 143), (178, 143), (178, 167), (156, 167)],
                  [(167, 162), (184, 162), (184, 182), (167, 182)]],
    },
    "dogking": {
        "original": True,
        "open_gaps": True,
        "wave": 0.6,
        "feet": (106, 190),
        "under": 10,
        "waist": 150,
        "body": [(96, 37), (112, 37), (118, 56), (138, 58), (143, 44), (156, 46), (154, 72), (148, 90), (148, 104),
                 (152, 116), (158, 140), (158, 160), (164, 190), (130, 192), (105, 192), (50, 190), (47, 172),
                 (56, 150), (66, 128), (76, 108), (96, 96), (106, 90), (106, 70), (98, 60)],
        "flutter": [((66, 140), (-3, 1)), ((54, 176), (-2, -1))],
        "still": [(122, 60), (122, 95), (115, 130), (110, 170), (80, 188), (140, 188), (150, 130)],
        "rocks": [[(24, 126), (48, 126), (48, 165), (24, 165)], [(28, 166), (50, 166), (50, 186), (28, 186)],
                  [(154, 116), (183, 116), (183, 152), (154, 152)], [(161, 156), (184, 156), (184, 180), (161, 180)]],
    },
    "poseidon": {
        "original": True,
        "wave": 0.6,
        "feet": (155, 212),
        "under": 17,
        "waist": 170,
        "body": [(150, 75), (163, 48), (172, 48), (180, 62), (196, 66), (202, 90), (228, 105), (220, 122), (206, 128),
                 (196, 136), (216, 136), (234, 146), (232, 162), (214, 168), (202, 164), (208, 184), (232, 200),
                 (234, 212), (192, 214), (186, 198), (170, 188), (150, 196), (146, 214), (100, 214), (104, 196),
                 (88, 196), (76, 200), (68, 182), (84, 156), (104, 136), (122, 126), (96, 142), (90, 130),
                 (108, 114), (130, 98), (140, 78)],
        "flutter": [((170, 52), (-1, 1)), ((76, 196), (-3, -1)), ((108, 116), (-3, 0))],
        "still": [(175, 100), (165, 140), (150, 175), (120, 210), (215, 210), (210, 150), (130, 150)],
    },
    "troll_face": {
        "original": True,
        "wave": 0.5,
        "feet": (108, 187),
        "under": 13,
        "waist": 148,
        "body": [(78, 74), (90, 57), (115, 52), (138, 60), (149, 80), (149, 102), (136, 115), (124, 118), (137, 130),
                 (156, 132), (160, 144), (148, 152), (134, 146), (122, 130), (119, 142), (132, 162), (140, 174),
                 (151, 180), (151, 190), (124, 190), (120, 176), (108, 156), (97, 172), (88, 190), (62, 190),
                 (64, 178), (80, 170), (98, 146), (101, 130), (86, 140), (74, 152), (63, 146), (65, 130),
                 (80, 128), (102, 114), (86, 104)],
        "flutter": [((112, 56), (0, 0))],
        "rock_max": 175,
        "still": [(112, 85), (112, 125), (112, 145), (74, 182), (136, 182), (72, 140), (150, 140)],
        "rocks": [[(40, 96), (72, 96), (72, 135), (40, 135)], [(38, 142), (72, 142), (72, 176), (38, 176)],
                  [(155, 96), (188, 96), (188, 135), (155, 135)], [(162, 140), (197, 140), (197, 178), (162, 178)]],
    },
    "cara_tranquilo": {
        "original": True,
        "wave": 0.6,
        "feet": (104, 192),
        "under": 8,
        "waist": 148,
        "body": [(84, 52), (98, 50), (102, 66), (104, 52), (118, 51), (121, 66), (140, 70), (159, 70), (168, 81),
                 (168, 100), (160, 108), (128, 110), (134, 118), (142, 128), (142, 142), (134, 150), (130, 158),
                 (137, 176), (146, 182), (146, 193), (114, 193), (112, 178), (104, 162), (96, 176), (90, 193),
                 (62, 193), (62, 182), (70, 172), (76, 158), (78, 148), (66, 146), (61, 130), (64, 114), (80, 102),
                 (88, 100), (86, 84), (90, 70), (84, 62)],
        "flutter": [((92, 54), (-2, 1)), ((111, 53), (2, 1))],
        "still": [(110, 88), (100, 125), (100, 150), (75, 188), (130, 188), (70, 132), (136, 132)],
        "rocks": [[(46, 86), (70, 86), (70, 112), (46, 112)], [(33, 140), (51, 140), (51, 161), (33, 161)],
                  [(151, 126), (178, 126), (178, 156), (151, 156)], [(160, 159), (179, 159), (179, 177), (160, 177)]],
    },
    "sahur": {
        "original": True,
        "wave": 0.6,
        "feet": (114, 195),
        "under": 5,
        "waist": 150,
        "body": [(104, 58), (118, 50), (146, 50), (158, 60), (161, 80), (155, 104), (151, 116), (160, 118),
                 (168, 114), (180, 120), (182, 136), (174, 145), (158, 145), (142, 143), (139, 150), (157, 156),
                 (162, 168), (156, 182), (169, 186), (173, 197), (123, 198), (120, 188), (132, 170), (122, 163),
                 (108, 164), (96, 174), (90, 186), (95, 195), (56, 198), (56, 188), (70, 174), (80, 160),
                 (90, 150), (92, 142), (80, 142), (65, 140), (60, 128), (61, 112), (74, 106), (88, 110),
                 (96, 116), (98, 100), (100, 80), (100, 66)],
        "flutter": [((70, 122), (-2, -2)), ((172, 128), (2, -2))],
        "still": [(130, 62), (128, 92), (118, 140), (76, 190), (148, 190)],
        "rocks": [[(38, 78), (58, 78), (58, 100), (38, 100)], [(33, 135), (58, 135), (58, 165), (33, 165)],
                  [(183, 78), (202, 78), (202, 100), (183, 100)], [(182, 137), (206, 137), (206, 166), (182, 166)]],
    },
    "sahur_god": {
        "original": True,
        "wave": 0.6,
        "fill_min_g": 215,
        "clean_band": 6,
        "feet": (117, 188),
        "under": 12,
        "waist": 150,
        "body": [(112, 46), (138, 44), (158, 49), (165, 57), (158, 66), (150, 69), (159, 76), (160, 90), (170, 80),
                 (186, 67), (191, 73), (190, 88), (187, 106), (182, 122), (171, 131), (156, 136), (164, 141),
                 (171, 150), (170, 160), (160, 163), (152, 160), (153, 170), (171, 178), (173, 190), (160, 193),
                 (130, 192), (126, 182), (131, 170), (122, 162), (124, 174), (122, 189), (97, 190), (96, 180),
                 (99, 172), (90, 177), (89, 191), (57, 191), (56, 180), (64, 169), (80, 163), (90, 157),
                 (76, 160), (71, 148), (77, 138), (86, 130), (72, 126), (64, 112), (55, 98), (49, 84), (49, 65),
                 (60, 65), (80, 78), (97, 84), (105, 93), (114, 90), (115, 76), (120, 68), (110, 60), (108, 52)],
        "flutter": [((58, 72), (-2, -2)), ((186, 74), (2, -2))],
        "still": [(135, 56), (135, 92), (120, 135), (85, 150), (160, 150), (70, 186), (150, 188)],
        "rocks": [[(31, 111), (57, 111), (57, 139), (31, 139)], [(25, 141), (45, 141), (45, 163), (25, 163)],
                  [(39, 168), (53, 168), (53, 182), (39, 182)], [(183, 112), (208, 112), (208, 141), (183, 141)],
                  [(188, 144), (215, 144), (215, 171), (188, 171)]],
    },
    "sahur_evil": {
        "original": True,
        "wave": 0.6,
        "rock_max": 110,
        "clean_band": 8,
        "keep": [[(98, 78), (120, 78), (120, 102), (98, 102)]],
        "feet": (128, 190),
        "under": 10,
        "waist": 150,
        "body": [(108, 45), (126, 43), (134, 57), (146, 58), (150, 45), (163, 49), (169, 66), (165, 82), (168, 100),
                 (180, 72), (190, 70), (209, 90), (215, 113), (202, 110), (196, 122), (180, 123), (172, 128),
                 (185, 131), (191, 144), (185, 153), (170, 155), (158, 141), (150, 136), (153, 150), (165, 164),
                 (169, 180), (181, 184), (181, 193), (140, 193), (137, 180), (133, 166), (126, 160), (116, 171),
                 (110, 182), (108, 193), (73, 193), (73, 182), (89, 171), (100, 159), (114, 146), (120, 134),
                 (110, 137), (104, 150), (90, 156), (77, 149), (77, 132), (88, 123), (68, 128), (64, 113),
                 (49, 113), (47, 101), (28, 93), (33, 82), (59, 69), (80, 65), (97, 72), (105, 92), (118, 89),
                 (113, 76), (107, 60)],
        "flutter": [((34, 90), (-2, -2)), ((210, 108), (2, -2))],
        "still": [(132, 62), (138, 90), (132, 130), (90, 140), (172, 140), (90, 188), (160, 188)],
        "rocks": [[(28, 109), (57, 109), (57, 151), (28, 151)], [(61, 145), (78, 145), (78, 168), (61, 168)],
                  [(29, 161), (53, 161), (53, 189), (29, 189)], [(204, 111), (229, 111), (229, 143), (204, 143)],
                  [(188, 146), (205, 146), (205, 168), (188, 168)], [(193, 165), (215, 165), (215, 189), (193, 189)]],
    },
}


def flame_colored(char, rgb):
    r, g, b = (rgb[..., i].astype(int) for i in range(3))
    if char == "sahur_god":
        # Fogo amarelo e branco; os contornos laranja das asas e da auréola seguram o corpo.
        return g > 165
    if char == "sahur_evil":
        # Corpo e fogo são vermelhos: o que separa os dois é o contorno quase preto.
        return r > 75
    if char == "orc":
        return (g > 170) | ((g > 80) & (r < 40))
    if char == "ninja":
        return r + g + b > 270
    if char == "mystic":
        return (r > 110) & (b > 130)
    if char == "tank":
        return ((r > 235) & (g > 150)) | ((r > 150) & (g < 60)) | ((r > 60) & (g < 30) & (b < 30))
    if char == "dogking":
        return (r > 90) & (b > 120)
    if char == "troll_face":
        return r > 62
    if char == "cara_tranquilo":
        # As chamas azuis e brancas; a calça também é azul, mas fica presa no contorno.
        return ((b > 150) & (b > r + 60)) | ((r > 180) & (g > 220))
    if char == "sahur":
        # Só o amarelo claro em volta do corpo: o laranja do personagem é igual ao do fogo.
        return g > 170
    return (b > 215) & (b >= r)


def import_art(source, char):
    """Reduz a arte pegando, em cada bloco, a cor mais frequente (mantém o contorno nítido)."""
    image = Image.open(source).convert("RGBA")
    image = image.crop(image.getbbox())
    scale = CHARACTERS[char]["scale"]
    width, height = round(image.width * scale), round(image.height * scale)
    pixels = np.array(image)
    reduced = Image.fromarray(pixels[..., :3]).quantize(160, method=Image.Quantize.MAXCOVERAGE, kmeans=4,
                                                        dither=Image.Dither.NONE)
    palette = np.array(reduced.getpalette()[:160 * 3]).reshape(-1, 3)
    index = np.array(reduced).astype(int)
    index[pixels[..., 3] < 128] = 160
    ys = (np.arange(height + 1) * image.height / height).round().astype(int)
    xs = (np.arange(width + 1) * image.width / width).round().astype(int)
    out = np.zeros((height, width, 4), np.uint8)
    for y in range(height):
        for x in range(width):
            block = index[ys[y]:ys[y + 1], xs[x]:xs[x + 1]].ravel()
            counts = np.bincount(block, minlength=161)
            if counts[160] * 2 <= block.size:
                counts[160] = 0
                out[y, x] = (*palette[counts.argmax()], 255)
    BASES.mkdir(parents=True, exist_ok=True)
    Image.fromarray(out).save(BASES / f"{char}.png", optimize=True)


def body_mask(char, img):
    """Dentro do contorno folgado, tira o que é chama e se liga com o lado de fora."""
    shape = Image.new("1", (img.shape[1], img.shape[0]))
    ImageDraw.Draw(shape).polygon(CHARACTERS[char]["body"], fill=1)
    inside = binary_dilation(np.array(shape) > 0, iterations=4) & (img[..., 3] > 0)
    passable = ~inside | flame_colored(char, img)
    groups, _ = label(passable)
    outside = np.unique(groups[~inside & passable])
    mask = inside & ~np.isin(groups, outside)
    parts, count = label(mask, structure=np.ones((3, 3)))
    if count:
        sizes = np.bincount(parts.ravel())
        mask &= sizes[parts] >= 40
    return mask


def cut_rocks(char, art, offset):
    """Separa as pedras que flutuam dentro da aura, para elas subirem e descerem."""
    rocks = []
    dark = ~flame_colored(char, art) & (art[..., 3] > 0)
    # Pedra cinza sobre fogo branco (Troll Face): a face dela também conta, não só o contorno.
    if "rock_max" in CHARACTERS[char]:
        dark = (art[..., 0] <= CHARACTERS[char]["rock_max"]) & (art[..., 3] > 0)
    for polygon in CHARACTERS[char].get("rocks", ()):
        shape = Image.new("1", (art.shape[1], art.shape[0]))
        ImageDraw.Draw(shape).polygon([(x + offset[0], y + offset[1]) for x, y in polygon], fill=1)
        groups, count = label(dark & (np.array(shape) > 0))
        if not count:
            continue
        sizes = np.bincount(groups.ravel())
        sizes[0] = 0
        mask = binary_fill_holes(groups == sizes.argmax()) & (art[..., 3] > 0)
        rocks.append((mask, np.where(mask[..., None], art, 0).astype(np.uint8)))
    return rocks


def split_shards(flames, ground):
    """Separa as fagulhas soltas das labaredas para elas poderem subir."""
    solid = flames[..., 3] > 0
    groups, count = label(solid, structure=np.ones((3, 3)))
    shards = []
    for number in range(1, count + 1):
        ys, xs = np.nonzero(groups == number)
        if ys.size < 90 and ys.max() < ground - 15:
            piece = np.zeros_like(flames)
            piece[ys, xs] = flames[ys, xs]
            flames[ys, xs] = 0
            if ys.size >= 8:
                shards.append((ys.min(), piece))
    return flames, [piece for _, piece in sorted(shards, key=lambda item: item[0])]


def flicker(flames, step, ground, center, strength=1.0):
    """Labaredas subindo: ondas que andam para cima e um pulso de altura."""
    height, width = flames.shape[:2]
    ys, xs = np.mgrid[0:height, 0:width].astype(float)
    reach = np.clip((ground - ys) / 90.0, 0.0, 1.0)
    side = np.where(xs < center, 0.0, 0.5)
    turn = step / len(FRAMES)
    wave_y = np.sin(2 * np.pi * (ys / 24.0 + turn + side)) * 3.4 + np.sin(2 * np.pi * (xs / 33.0 - turn)) * 2.2
    wave_x = np.sin(2 * np.pi * (ys / 17.0 + turn * 2 + side)) * 1.6
    source_y = ground - (ground - ys) / STRETCH[step] + wave_y * reach * strength
    source_x = xs + wave_x * reach * strength
    iy = np.rint(source_y).astype(int)
    ix = np.rint(source_x).astype(int)
    valid = (iy >= 0) & (iy < height) & (ix >= 0) & (ix < width)
    out = np.zeros_like(flames)
    out[valid] = flames[iy[valid], ix[valid]]
    return out


def shifted(layer, dx, dy):
    moved = Image.new("RGBA", (layer.shape[1], layer.shape[0]))
    image = Image.fromarray(layer, "RGBA")
    moved.paste(image, (int(dx), int(dy)), image)
    return moved


def sparks(canvas, step, ground, center, colors):
    """Fagulhas pequenas que nascem no chão e sobem pelos lados."""
    draw = ImageDraw.Draw(canvas)
    for number, offset in enumerate((-96, -70, -48, 52, 76, 100)):
        age = (step + number * 2) % len(FRAMES)
        x = center + offset + (1 if age % 2 else -1)
        y = ground - 14 - age * 13 - (number % 3) * 9
        length = 7 - age
        draw.line([(x, y), (x, y + length)], fill=colors[0])
        draw.line([(x + 1, y + 1), (x + 1, y + max(1, length - 1))], fill=colors[1])


def build(char, force):
    cfg = CHARACTERS[char]
    path = SOURCES / char / "charge.png" if cfg.get("original") else BASES / f"{char}.png"
    img = np.array(Image.open(path).convert("RGBA"))
    feet_x, feet_y = cfg["feet"]
    under = cfg.get("under", UNDER_FEET)
    half = max(feet_x, img.shape[1] - feet_x) + 6
    height = TOP_ROOM + feet_y + under
    # Disco do chão ajustado para a margem que há abaixo dos pés.
    below = Image.fromarray(img[feet_y:]).resize((img.shape[1], under), Image.Resampling.NEAREST)
    art = np.zeros((height, half * 2, 4), np.uint8)
    left = half - feet_x
    art[TOP_ROOM:TOP_ROOM + feet_y, left:left + img.shape[1]] = img[:feet_y]
    art[TOP_ROOM + feet_y:, left:left + img.shape[1]] = np.array(below)
    mask = np.zeros(art.shape[:2], bool)
    mask[TOP_ROOM:TOP_ROOM + feet_y, left:left + img.shape[1]] = body_mask(char, img)[:feet_y]
    if "keep" in cfg:
        # Pedaço do corpo com a mesma cor do fogo e sem contorno fechado.
        inside = Image.new("1", (art.shape[1], art.shape[0]))
        for polygon in cfg["keep"]:
            ImageDraw.Draw(inside).polygon([(x + left, y + TOP_ROOM) for x, y in polygon], fill=1)
        mask |= (np.array(inside) > 0) & (art[..., 3] > 0) & binary_dilation(mask, iterations=12)
    body = np.where(mask[..., None], art, 0).astype(np.uint8)
    # Atrás do corpo continua a chama, para não abrir buraco quando ele se mexe.
    flames = art.copy()
    rocks = cut_rocks(char, art, (left, TOP_ROOM))
    loose = np.zeros_like(mask)
    for rock, _ in rocks:
        loose |= rock & ~mask
    holes = mask | loose
    if "clean_band" in cfg:
        # Restos de contorno em volta do corpo viravam riscos no fogo quando ele se mexia.
        dim = art[..., :3].astype(int).sum(2) < 330
        for rock, _ in rocks:
            dim &= ~rock
        band = binary_dilation(holes, iterations=cfg["clean_band"])
        band[TOP_ROOM + feet_y - 6:] = False
        holes |= band & dim & (art[..., 3] > 0)
    known = ~mask & ~holes & (art[..., 3] > 0)
    if rocks:
        # Em volta da pedra fica o contorno escuro: o buraco é preenchido só com chama.
        known &= ~binary_dilation(holes, iterations=2) & flame_colored(char, art)
    if "fill_min_g" in cfg:
        # Só o fogo claro tapa o buraco: o laranja das bordas deixava manchas.
        known &= ~binary_dilation(holes, iterations=6) & (art[..., 1] >= cfg["fill_min_g"])
    _, (iy, ix) = distance_transform_edt(~known, return_indices=True)
    flames[holes] = art[iy[holes], ix[holes]]
    if cfg.get("open_gaps"):
        # Vão transparente entre as pernas: sem chama por trás, para não ganhar borda clara.
        inside = Image.new("1", (art.shape[1], art.shape[0]))
        ImageDraw.Draw(inside).polygon([(x + left, y + TOP_ROOM) for x, y in cfg["body"]], fill=1)
        gap = (art[..., 3] == 0) & (np.array(inside) > 0)
        flames[holes & binary_dilation(gap, iterations=4)] = 0
    ground = TOP_ROOM + feet_y
    disc = flames.copy()
    disc[:ground - 6] = 0
    flames, shards = split_shards(flames, ground)
    opaque = art[art[..., 3] > 0][:, :3].astype(int)
    bright = tuple(opaque[opaque.sum(1).argmax()]) + (255,)
    mids = opaque[(opaque.sum(1) > 250) & (opaque.sum(1) < 450)]
    main = 1 if char == "orc" else 2
    mid = tuple(mids[mids[:, main].argmax()]) + (255,)
    if cfg.get("original"):
        # A cor do meio mais usada, para a fagulha não destoar da aura.
        values, counts = np.unique(mids, axis=0, return_counts=True)
        mid = tuple(values[counts.argmax()]) + (255,)
    move = lambda p: (p[0] + left, p[1] + TOP_ROOM)
    folder = OUT / char
    folder.mkdir(parents=True, exist_ok=True)
    for step, letter in enumerate(FRAMES):
        path = folder / f"charge_{letter}.png"
        if path.exists() and not force:
            continue
        turn = 2 * np.pi * step / len(FRAMES)
        canvas = Image.fromarray(flicker(flames, step, ground, half, cfg.get("wave", 1.0)), "RGBA")
        for number, piece in enumerate(shards):
            age = (step + number * 2) % len(FRAMES)
            rising = piece.copy()
            if age == len(FRAMES) - 1:
                top = np.nonzero(rising[..., 3].any(1))[0]
                rising[top[len(top) // 2]:] = 0
            canvas.alpha_composite(shifted(rising, 0, 6 - age * 4))
        sparks(canvas, step, ground, half, (bright, mid))
        # Anel de energia no chão pulsando.
        grow = 1.0 + 0.04 * np.sin(turn)
        ring = Image.fromarray(disc, "RGBA")
        ring = ring.resize((int(round(ring.width * grow)), ring.height), Image.Resampling.NEAREST)
        canvas.alpha_composite(ring.crop(((ring.width - half * 2) // 2, 0, (ring.width - half * 2) // 2 + half * 2, height)))
        moves = []
        for index, (point, (dx, dy)) in enumerate(cfg["flutter"]):
            swing = np.sin(turn + index * 1.7)
            x, y = move(point)
            moves.append((x, y, dx * swing, dy * swing))
        for number, (_, piece) in enumerate(rocks):
            phase = turn + number * 1.9
            canvas.alpha_composite(shifted(piece, round(1.2 * np.cos(phase)), round(4 * np.sin(phase))))
        figure = warp(body, moves, [move(p) for p in cfg["still"]])
        # Respiração: só o tronco sobe; os pés ficam no chão.
        waist = cfg["waist"] + TOP_ROOM
        breath = BREATH[step]
        if breath:
            lifted = figure.copy()
            lifted[:waist - breath] = figure[breath:waist]
            figure = lifted
        canvas.alpha_composite(Image.fromarray(figure, "RGBA"))
        canvas.save(path, optimize=True)


if __name__ == "__main__":
    args = sys.argv[1:]
    if args[:1] == ["--import"]:
        import_art(args[1], args[2])
    else:
        for name in [a for a in args if a != "--force"] or CHARACTERS:
            build(name, "--force" in args)
            print(name, "ok")
