"""Recortes e poses do boneco. Coordenadas em pixels do idle.png original.

Ângulo positivo gira no sentido horário. Cada pose: parte -> (graus, dx, dy).
"""


def part(parent, pivot, poly, **extra):
    return {"parent": parent, "pivot": pivot, "poly": poly, **extra}


DOGGE = {
    "base": (138, 198),
    "hip": (135, 145),
    "parts": {
        "rear_arm": part("torso", (90, 80), [
            (80, 62), (97, 72), (110, 86), (113, 92), (102, 101), (102, 112), (111, 128), (114, 144), (108, 158),
            (97, 164), (80, 164), (67, 153), (56, 137), (48, 117), (49, 95), (61, 78), (69, 67)], joint=22),
        "front_arm": part("torso", (174, 108), [
            (166, 100), (178, 92), (192, 99), (202, 105), (210, 115), (210, 137), (199, 146), (181, 148),
            (167, 140), (163, 126), (165, 111)], joint=14),
        "thigh_back": part("hips", (128, 148), [
            (112, 138), (142, 142), (142, 160), (130, 172), (120, 176), (102, 170), (100, 158), (106, 148)],
            exclusive=False, cut_outline=False),
        "shin_back": part("thigh_back", (112, 170), [
            (104, 164), (122, 168), (116, 184), (109, 190), (110, 200), (76, 200), (76, 188), (90, 168)],
            exclusive=False, cut_outline=False),
        "thigh_front": part("hips", (156, 148), [
            (138, 142), (170, 138), (184, 158), (184, 172), (156, 176), (150, 166), (138, 156)],
            exclusive=False, cut_outline=False),
        "shin_front": part("thigh_front", (168, 170), [
            (155, 164), (183, 164), (183, 184), (192, 190), (192, 200), (154, 200), (152, 182), (153, 170)],
            exclusive=False, cut_outline=False),
    },
    # O tronco termina no quadril; abaixo disso só as pernas (e a virilha).
    "legs_below": 153,
    "crotch": [(126, 150), (156, 150), (148, 160), (134, 162)],
    "fill": [[(92, 68), (118, 74), (121, 105), (118, 132), (112, 150), (102, 142), (99, 110), (88, 88)],
             [(156, 96), (176, 94), (181, 100), (178, 108), (170, 113), (170, 138), (158, 146), (154, 120)]],
    "order": ["shin_back", "thigh_back", "shin_front", "thigh_front", "torso", "rear_arm", "front_arm"],
}

GADIGAGO = {
    "base": (75, 193),
    "hip": (75, 142),
    "shadow_from": 178,
    "parts": {
        "rear_arm": part("torso", (50, 107), [
            (40, 98), (52, 99), (57, 107), (55, 118), (52, 125), (56, 136), (50, 145), (38, 146), (26, 141),
            (22, 130), (26, 116), (32, 105)], joint=13),
        "front_arm": part("torso", (110, 117), [
            (110, 112), (113, 101), (122, 96), (134, 99), (139, 110), (137, 119), (128, 123), (118, 123), (108, 127)],
            joint=10),
        "leg_back": part("hips", (60, 148), [
            (42, 142), (74, 150), (71, 166), (63, 180), (31, 181), (31, 163), (39, 150)],
            exclusive=False, cut_outline=False),
        "foot_back": part("leg_back", (48, 177), [
            (32, 172), (62, 172), (62, 196), (26, 196), (26, 182)], exclusive=False, cut_outline=False),
        "leg_front": part("hips", (95, 148), [
            (80, 148), (108, 136), (115, 160), (112, 181), (77, 181), (76, 162)],
            exclusive=False, cut_outline=False),
        "foot_front": part("leg_front", (95, 178), [
            (78, 172), (118, 172), (120, 196), (76, 196)], exclusive=False, cut_outline=False),
    },
    "legs_below": 153,
    "crotch": [(62, 150), (90, 150), (82, 160), (70, 161)],
    "fill": [[(44, 98), (62, 100), (66, 130), (62, 146), (48, 148), (44, 130), (42, 110)]],
    "order": ["leg_back", "foot_back", "leg_front", "foot_front", "torso", "rear_arm", "front_arm"],
}


ORC = {
    "base": (140, 198),
    "hip": (140, 140),
    "parts": {
        "rear_arm": part("torso", (112, 96), [
            (94, 95), (116, 92), (122, 104), (118, 114), (112, 120), (118, 130), (125, 140), (124, 150), (114, 156),
            (102, 154), (96, 150), (94, 156), (80, 156), (80, 122), (86, 114), (88, 102)], joint=12),
        "front_arm": part("torso", (168, 118), [
            (160, 118), (176, 118), (185, 122), (199, 126), (199, 150), (180, 154), (170, 141), (159, 131)], joint=8),
        "leg_back": part("hips", (125, 146), [
            (110, 148), (134, 150), (130, 165), (116, 179), (96, 176), (95, 166), (104, 157)],
            exclusive=False, cut_outline=False),
        "foot_back": part("leg_back", (106, 172), [
            (88, 166), (114, 169), (118, 184), (116, 200), (80, 200), (82, 186)], exclusive=False, cut_outline=False),
        "leg_front": part("hips", (162, 150), [
            (158, 148), (176, 150), (184, 162), (180, 177), (162, 177), (158, 164)],
            exclusive=False, cut_outline=False),
        "foot_front": part("leg_front", (170, 174), [
            (148, 173), (178, 172), (192, 188), (192, 200), (148, 200)], exclusive=False, cut_outline=False),
    },
    "legs_below": 156,
    "crotch": [(130, 150), (162, 150), (166, 179), (132, 179)],
    "fill": [[(158, 118), (170, 118), (168, 138), (158, 136)]],
    "order": ["leg_back", "foot_back", "leg_front", "foot_front", "torso", "front_arm", "rear_arm"],
}

SOLDIER = {
    "base": (75, 193),
    "hip": (85, 108),
    "shadow_from": 193,
    "parts": {
        "rear_arm": part("torso", (60, 70), [
            (44, 60), (64, 56), (76, 66), (74, 76), (60, 83), (58, 92), (61, 106), (67, 115), (67, 128), (48, 131),
            (37, 123), (33, 108), (29, 95), (33, 86), (40, 78)], joint=12),
        "front_arm": part("torso", (110, 82), [
            (107, 80), (118, 88), (123, 98), (134, 106), (134, 123), (117, 124), (110, 112), (108, 98), (105, 87)], joint=8),
        "leg_back": part("hips", (90, 112), [
            (82, 105), (99, 108), (93, 130), (80, 146), (66, 158), (54, 175), (29, 171), (33, 157), (44, 144),
            (58, 135), (72, 121)], joint=16, cut_outline=False),
        "foot_back": part("leg_back", (40, 172), [
            (26, 168), (57, 170), (57, 196), (18, 196), (18, 182)], exclusive=False, cut_outline=False),
        "leg_front": part("hips", (105, 140), [
            (94, 144), (124, 143), (125, 160), (117, 173), (95, 173), (93, 158)], exclusive=False, cut_outline=False),
        "foot_front": part("leg_front", (105, 171), [
            (89, 168), (119, 169), (133, 182), (133, 196), (89, 196)], exclusive=False, cut_outline=False),
    },
    "legs_below": 150,
    "fill": [[(70, 112), (100, 106), (98, 138), (80, 147), (62, 140)]],
    # A coxa de perto passa por cima da saia.
    "order": ["leg_front", "foot_front", "torso", "leg_back", "foot_back", "front_arm", "rear_arm"],
}


# Ninja: o pulo e o gancho saem da guarda (o idle é uma capa fechada, sem pernas).
NINJA_SHADOW = {"top": 174, "hard": 186, "colors": [(27, 22, 38), (33, 29, 43), (20, 18, 27)], "oval": (177, 198),
                "line": 3}
NINJA_ARM = [(134, 122), (144, 114), (150, 122), (158, 130), (170, 134), (178, 142), (177, 152), (168, 158),
             (154, 158), (146, 150), (146, 140), (138, 134)]
NINJA = {
    "source": "guard",
    "base": (90, 184),
    "hip": (95, 140),
    "ground_shadow": NINJA_SHADOW,
    "parts": {
        "front_arm": part("torso", (140, 122), NINJA_ARM, joint=9),
        "leg_back": part("hips", (76, 142), [
            (44, 146), (56, 140), (80, 140), (74, 154), (62, 166), (58, 176), (62, 184), (20, 184), (20, 160),
            (32, 152)], joint=16, cut_outline=False),
        "foot_back": part("leg_back", (40, 166), [(18, 162), (58, 160), (64, 188), (18, 188)],
                          exclusive=False, cut_outline=False),
        "leg_front": part("hips", (112, 140), [
            (100, 140), (132, 136), (142, 148), (143, 164), (136, 174), (145, 177), (145, 184), (110, 184),
            (112, 170), (104, 160), (98, 150)], joint=12, cut_outline=False),
        "foot_front": part("leg_front", (124, 168), [(108, 170), (146, 170), (148, 183), (110, 183)],
                           exclusive=False, cut_outline=False),
    },
    "legs_below": 142,
    "crotch": [(74, 136), (106, 136), (112, 150), (106, 168), (82, 168), (72, 150)],
    "order": ["leg_back", "foot_back", "torso", "leg_front", "foot_front", "front_arm"],
}

# Mystic: túnica inteira, numa peça só; a capa solta balança por deformação.
MYSTIC_SHADOW = {"top": 188, "hard": 195, "colors": [(26, 19, 50), (35, 23, 58), (40, 27, 71), (20, 11, 40)],
                 "oval": (190, 198)}
MYSTIC = {
    "base": (90, 194),
    "hip": (92, 150),
    "ground_shadow": MYSTIC_SHADOW,
    "parts": {},
    "legs_below": 200,
    "still": [(90, 60), (115, 40), (100, 100), (100, 150), (92, 185), (70, 190), (110, 190), (130, 130), (75, 110)],
    "order": ["torso"],
}


# Tank: idle de frente; o gancho sai do strong, que já é de lado.
TANK = {
    "base": (130, 198),
    "hip": (137, 125),
    "parts": {
        "rear_arm": part("torso", (110, 60), [
            (74, 44), (98, 40), (114, 46), (122, 60), (120, 74), (108, 86), (102, 92), (104, 128), (90, 130),
            (72, 128), (70, 82), (72, 60)], joint=12),
        "front_arm": part("torso", (166, 62), [
            (164, 48), (178, 50), (190, 62), (192, 80), (184, 88), (192, 100), (193, 128), (168, 129), (164, 112),
            (168, 86), (162, 70)], joint=10),
        "leg_back": part("hips", (114, 136), [
            (102, 134), (128, 138), (122, 160), (116, 180), (112, 184), (84, 184), (84, 170), (92, 160), (96, 142)],
            exclusive=False, cut_outline=False),
        "foot_back": part("leg_back", (100, 178), [(82, 176), (116, 176), (114, 200), (70, 200), (72, 186)],
                          exclusive=False, cut_outline=False),
        "leg_front": part("hips", (152, 136), [
            (140, 138), (166, 132), (172, 158), (176, 184), (142, 184), (142, 170), (140, 152)],
            exclusive=False, cut_outline=False),
        "foot_front": part("leg_front", (160, 178), [(140, 176), (180, 176), (190, 188), (190, 200), (140, 200)],
                           exclusive=False, cut_outline=False),
    },
    "legs_below": 137,
    "crotch": [(116, 134), (164, 134), (150, 144), (130, 144)],
    "order": ["leg_back", "foot_back", "leg_front", "foot_front", "torso", "rear_arm", "front_arm"],
}

# Dog King: capa inteira numa peça só, como o Mystic.
DOGKING_SHADOW = {"top": 180, "hard": 190, "colors": [(34, 21, 45), (29, 22, 34)], "oval": (182, 198), "line": 0}
DOGKING = {
    "base": (80, 188),
    "hip": (80, 150),
    "ground_shadow": DOGKING_SHADOW,
    "parts": {},
    "legs_below": 200,
    "still": [(80, 50), (80, 15), (80, 100), (80, 140), (68, 182), (96, 182), (80, 196)],
    "order": ["torso"],
}
# A caminhada sai do walk1, o único em que os dois pés aparecem.
DOGKING_WALK = {
    "source": "walk1",
    "base": (95, 188),
    "hip": (95, 150),
    "ground_shadow": dict(DOGKING_SHADOW, colors=[(35, 22, 48), (29, 20, 40)]),
    "parts": {
        # O pé desliza inteiro; a canela também fica no tronco, para não abrir buraco sob a capa.
        "leg_back": part("hips", (70, 150), [
            (54, 162), (72, 158), (84, 160), (82, 168), (76, 176), (78, 190), (40, 190), (40, 174), (52, 168)],
            exclusive=False, cut_outline=False),
        "leg_front": part("hips", (110, 150), [
            (100, 162), (116, 158), (126, 164), (120, 172), (136, 178), (140, 190), (96, 190), (102, 174), (98, 168)],
            exclusive=False, cut_outline=False),
    },
    "legs_below": 200,
    "erase": [[(40, 173), (52, 170), (78, 172), (80, 192), (40, 192)], [(96, 173), (122, 171), (142, 178), (142, 192),
                                                                        (96, 192)]],
    "still": [(120, 30), (120, 60), (110, 100), (100, 140), (60, 185), (115, 185), (135, 130), (80, 90)],
    "trim_below": 168,
    "order": ["leg_back", "torso", "leg_front"],
}


def limbs(torso, rear, front, back_leg, front_leg, **extra):
    """Poses para quem tem perna + pé (Gadigago, Orc, Soldado)."""
    return {"torso": torso, "rear_arm": rear, "front_arm": front,
            "leg_back": (back_leg[0], 0, 0), "foot_back": (back_leg[1], 0, 0),
            "leg_front": (front_leg[0], 0, 0), "foot_front": (front_leg[1], 0, 0), **extra}


def dogge(torso, rear, front, back_leg, front_leg, **extra):
    return {"torso": torso, "rear_arm": rear, "front_arm": front,
            "thigh_back": (back_leg[0], 0, 0), "shin_back": (back_leg[1], 0, 0),
            "thigh_front": (front_leg[0], 0, 0), "shin_front": (front_leg[1], 0, 0), **extra}


def ninja(torso, arm, back_leg, front_leg, **extra):
    return {"torso": torso, "front_arm": (arm, 0, 0), "leg_back": (back_leg[0], 0, 0), "foot_back": (back_leg[1], 0, 0),
            "leg_front": (front_leg[0], 0, 0), "foot_front": (front_leg[1], 0, 0), **extra}


def mystic(torso, cape, **extra):
    """cape: (dx, dy) da ponta da capa; positivo em dy desce."""
    dx, dy = cape
    moves = [(8, 95, dx, dy), (45, 55, dx * 0.5, dy * 0.5), (8, 165, dx, dy), (30, 130, dx * 0.6, dy * 0.6),
             (145, 165, -dx * 0.3, dy * 0.5)]
    return {"torso": torso, "warp": moves, **extra}


def dogking(torso, cape, **extra):
    """cape: (dx, dy) das pontas da capa, que abre para os dois lados; positivo em dy desce."""
    dx, dy = cape
    moves = [(14, 162, -dx, dy), (120, 162, dx, dy), (38, 115, -dx * 0.6, dy * 0.6), (108, 112, dx * 0.6, dy * 0.6)]
    return {"torso": torso, "warp": moves, **extra}


def tank(torso, arms, legs=(0, 0), lift=0, **extra):
    """arms e legs: graus abrindo para fora; lift sobe os pés recolhidos."""
    (arm, raise_y), (leg, _) = arms, legs
    return {"torso": torso, "rear_arm": (arm, 0, raise_y), "front_arm": (-arm, 0, raise_y),
            "leg_back": (leg, 0, -lift), "foot_back": (-leg, 0, 0),
            "leg_front": (-leg, 0, -lift), "foot_front": (leg, 0, 0), **extra}


# Poseidon: agachado sobre as quatro patas; a lâmina das costas vai junto com o tronco.
POSEIDON = {
    "base": (140, 222),
    "hip": (135, 190),
    "widen": 12,
    "parts": {
        "front_arm": part("torso", (184, 148), [
            (181, 140), (196, 136), (214, 140), (228, 150), (227, 170), (214, 178), (198, 178), (188, 172),
            (181, 160)], joint=10),
        "leg_front": part("hips", (166, 168), [
            (158, 168), (178, 164), (190, 176), (202, 188), (204, 204), (224, 212), (224, 224), (174, 224),
            (172, 204), (162, 188)], cut_outline=False),
        "foot_back": part("hips", (100, 200), [
            (58, 200), (118, 200), (118, 212), (112, 229), (62, 229), (54, 214)], cut_outline=False),
    },
    "legs_below": 229,
    "order": ["foot_back", "leg_front", "torso", "front_arm"],
}


def beast(torso, arm, front, back, **extra):
    return {"torso": torso, "front_arm": arm, "leg_front": front, "foot_back": back, **extra}


# Troll Face: boneco de palito de frente, como o idle.
TROLL_FACE = {
    "base": (40, 196),
    "hip": (40, 138),
    "widen": 30,
    "parts": {
        "rear_arm": part("torso", (37, 82), [
            (34, 76), (43, 82), (33, 98), (26, 116), (28, 140), (6, 142), (2, 124), (12, 108), (22, 94), (28, 80)],
            joint=7, cut_outline=False),
        "front_arm": part("torso", (47, 82), [
            (45, 82), (52, 76), (62, 94), (68, 110), (80, 122), (80, 140), (60, 142), (55, 126), (52, 112),
            (46, 98)], joint=7, cut_outline=False),
        "leg_back": part("hips", (36, 138), [
            (28, 136), (40, 136), (40, 150), (30, 174), (24, 186), (8, 186), (16, 164)], cut_outline=False),
        "foot_back": part("leg_back", (18, 182), [(0, 178), (32, 178), (34, 200), (0, 200)], cut_outline=False),
        "leg_front": part("hips", (45, 138), [
            (40, 136), (52, 136), (64, 160), (70, 184), (54, 188), (46, 164), (40, 150)], cut_outline=False),
        "foot_front": part("leg_front", (60, 182), [(48, 180), (82, 180), (82, 200), (46, 200)], cut_outline=False),
    },
    "legs_below": 140,
    "crotch": [(30, 132), (50, 132), (45, 146), (35, 146)],
    "order": ["leg_back", "foot_back", "leg_front", "foot_front", "torso", "rear_arm", "front_arm"],
}


# Cara Tranquilo e Sahur: idle de frente, com os braços soltos ao lado do corpo.
CARA_TRANQUILO = {
    "base": (60, 195),
    "hip": (60, 135),
    "widen": 14,
    "parts": {
        "rear_arm": part("torso", (36, 94), [
            (30, 88), (41, 92), (43, 104), (40, 112), (45, 122), (44, 129), (36, 131), (24, 128), (15, 118),
            (14, 102), (20, 92)], joint=8),
        "front_arm": part("torso", (89, 94), [
            (85, 90), (95, 92), (101, 104), (102, 118), (97, 129), (89, 129), (88, 120), (89, 104)], joint=8),
        "leg_back": part("hips", (44, 138), [(29, 132), (60, 134), (59, 176), (26, 176), (27, 150)],
                         cut_outline=False),
        "foot_back": part("leg_back", (42, 176), [(16, 175), (58, 175), (58, 201), (16, 201)], cut_outline=False),
        "leg_front": part("hips", (74, 138), [(61, 134), (91, 132), (92, 176), (60, 176)], cut_outline=False),
        "foot_front": part("leg_front", (76, 176), [(60, 175), (102, 175), (102, 201), (60, 201)],
                           cut_outline=False),
    },
    "legs_below": 134,
    "crotch": [(42, 130), (78, 130), (68, 140), (52, 140)],
    "order": ["leg_back", "foot_back", "leg_front", "foot_front", "torso", "rear_arm", "front_arm"],
}

SAHUR = {
    "base": (56, 196),
    "hip": (56, 134),
    "widen": 28,
    "parts": {
        "rear_arm": part("torso", (38, 82), [
            (32, 75), (41, 77), (43, 86), (34, 96), (28, 108), (25, 119), (31, 126), (31, 134), (27, 143),
            (16, 145), (7, 140), (3, 130), (5, 121), (12, 116), (14, 100), (22, 86)], joint=7),
        "front_arm": part("torso", (80, 90), [
            (79, 84), (86, 90), (90, 104), (93, 116), (101, 124), (102, 134), (96, 144), (83, 145), (79, 136),
            (78, 124), (79, 112), (78, 98)], joint=7),
        "leg_back": part("hips", (40, 136), [(32, 134), (48, 134), (44, 160), (37, 180), (17, 180), (22, 166),
                                             (28, 152)], cut_outline=False),
        "foot_back": part("leg_back", (28, 180), [(1, 179), (45, 179), (45, 201), (1, 201)], cut_outline=False),
        "leg_front": part("hips", (65, 136), [(58, 134), (71, 134), (79, 150), (81, 180), (62, 180), (61, 160),
                                              (58, 146)], cut_outline=False),
        "foot_front": part("leg_front", (70, 180), [(55, 179), (110, 179), (110, 201), (55, 201)], cut_outline=False),
    },
    "legs_below": 137,
    "crotch": [(42, 128), (68, 128), (62, 138), (48, 138)],
    "erase": [[(21, 99), (34, 92), (33, 132), (27, 130), (22, 122)]],
    "order": ["leg_back", "foot_back", "leg_front", "foot_front", "torso", "rear_arm", "front_arm"],
}


# Sahur God e Sahur Evil: as asas ficam no tronco; os braços passam por cima delas.
SAHUR_GOD = {
    "base": (78, 196),
    "hip": (78, 138),
    "widen": 24,
    "parts": {
        "rear_arm": part("torso", (68, 90), [
            (66, 82), (75, 86), (69, 98), (64, 110), (61, 122), (60, 130), (62, 140), (56, 147), (46, 148),
            (40, 138), (41, 127), (45, 122), (49, 108), (54, 96), (60, 87)], joint=10),
        "front_arm": part("torso", (91, 90), [
            (90, 82), (98, 90), (102, 104), (108, 118), (116, 126), (119, 134), (117, 144), (108, 149), (100, 142),
            (98, 130), (101, 122), (96, 110), (93, 98), (90, 90)], joint=10),
        "leg_back": part("hips", (68, 140), [(62, 141), (76, 141), (72, 150), (68, 165), (66, 180), (48, 180),
                                             (52, 170), (58, 155)], cut_outline=False),
        "foot_back": part("leg_back", (57, 180), [(32, 178), (69, 178), (69, 198), (32, 198)], cut_outline=False),
        "leg_front": part("hips", (87, 140), [(80, 141), (93, 141), (95, 160), (97, 180), (80, 180), (80, 160)],
                          cut_outline=False),
        "foot_front": part("leg_front", (88, 180), [(72, 179), (122, 179), (122, 198), (72, 198)],
                           cut_outline=False),
    },
    "legs_below": 142,
    "fill": [[(66, 84), (75, 84), (71, 99), (64, 99)], [(87, 84), (94, 90), (95, 100), (87, 100)]],
    "crotch": [(68, 133), (92, 133), (87, 144), (73, 144)],
    "order": ["leg_back", "foot_back", "leg_front", "foot_front", "torso", "rear_arm", "front_arm"],
}

SAHUR_EVIL = {
    "base": (119, 196),
    "hip": (119, 138),
    "widen": 24,
    "parts": {
        "rear_arm": part("torso", (108, 92), [
            (104, 86), (114, 92), (108, 102), (101, 112), (97, 124), (98, 132), (100, 140), (97, 146), (95, 153),
            (81, 152), (76, 142), (77, 132), (82, 128), (83, 114), (90, 103), (99, 92)], joint=10),
        "front_arm": part("torso", (136, 94), [
            (134, 87), (141, 94), (146, 106), (151, 118), (154, 128), (160, 134), (160, 146), (155, 154),
            (145, 154), (141, 146), (144, 132), (140, 122), (136, 110), (133, 98)], joint=10),
        "leg_back": part("hips", (111, 140), [(102, 141), (116, 141), (112, 152), (108, 165), (105, 182),
                                              (89, 182), (92, 170), (98, 155)], cut_outline=False),
        "foot_back": part("leg_back", (97, 182), [(66, 180), (111, 180), (111, 199), (66, 199)],
                          cut_outline=False),
        "leg_front": part("hips", (127, 140), [(122, 141), (135, 141), (138, 160), (141, 182), (124, 182),
                                               (123, 165)], cut_outline=False),
        "foot_front": part("leg_front", (132, 182), [(118, 180), (168, 180), (168, 199), (118, 199)],
                           cut_outline=False),
    },
    "legs_below": 142,
    "fill": [[(106, 86), (116, 90), (110, 104), (103, 102)], [(131, 88), (140, 92), (141, 104), (131, 102)]],
    "crotch": [(108, 133), (134, 133), (128, 144), (114, 144)],
    "order": ["leg_back", "foot_back", "leg_front", "foot_front", "torso", "rear_arm", "front_arm"],
}


# jump1 agacha, jump2 decola, jump3 topo, jump4 cai, jump5 aterrissa.
FRAMES = {
    "sahur_god": {
        "jump1": tank((0, 0, 9), (22, 0), (14, 0), squash=(1.05, 0.93)),
        "jump2": tank((0, 0, -4), (-8, 0), (-7, 0), squash=(0.95, 1.07), airborne=True),
        "jump3": tank((0, 0, -2), (52, 0), (20, 0), lift=14, airborne=True),
        "jump4": tank((0, 0, 0), (70, 0), (8, 0), lift=4, airborne=True),
        "jump5": tank((0, 0, 11), (34, 0), (14, 0), squash=(1.08, 0.9)),
    },
    "sahur_evil": {
        "jump1": tank((0, 0, 9), (22, 0), (14, 0), squash=(1.05, 0.93)),
        "jump2": tank((0, 0, -4), (-8, 0), (-7, 0), squash=(0.95, 1.07), airborne=True),
        "jump3": tank((0, 0, -2), (52, 0), (20, 0), lift=14, airborne=True),
        "jump4": tank((0, 0, 0), (70, 0), (8, 0), lift=4, airborne=True),
        "jump5": tank((0, 0, 11), (34, 0), (14, 0), squash=(1.08, 0.9)),
    },
    "cara_tranquilo": {
        # As mãos ficam no bolso: os braços abrem pouco.
        "jump1": tank((0, 0, 8), (8, 0), (10, 0), squash=(1.05, 0.93)),
        "jump2": tank((0, 0, -4), (-3, 0), (-4, 0), squash=(0.95, 1.06), airborne=True),
        "jump3": tank((0, 0, -2), (18, -1), (20, 0), lift=12, airborne=True),
        "jump4": tank((0, 0, 0), (26, -1), (10, 0), lift=4, airborne=True),
        "jump5": tank((0, 0, 10), (12, 0), (12, 0), squash=(1.08, 0.9)),
    },
    "sahur": {
        "jump1": tank((0, 0, 9), (22, 0), (14, 0), squash=(1.05, 0.93)),
        "jump2": tank((0, 0, -4), (-8, 0), (-7, 0), squash=(0.95, 1.07), airborne=True),
        "jump3": tank((0, 0, -2), (84, 0), (20, 0), lift=14, airborne=True),
        "jump4": tank((0, 0, 0), (108, 0), (8, 0), lift=4, airborne=True),
        "jump5": tank((0, 0, 11), (34, 0), (14, 0), squash=(1.08, 0.9)),
    },
    "poseidon": {
        "jump1": beast((4, 0, 6), (8, 0, 2), (-12, 0, 0), (0, -4, 0), squash=(1.05, 0.92)),
        "jump2": beast((-12, 0, -6), (-22, 2, -4), (14, 0, 0), (26, 0, 0), squash=(0.96, 1.05), airborne=True),
        "jump3": beast((-4, 0, -4), (-10, 0, -2), (-30, -2, -4), (-18, 4, -6), airborne=True),
        "jump4": beast((8, 0, 0), (16, 0, 0), (-12, 0, -2), (12, 2, -2), airborne=True),
        "jump5": beast((5, 0, 8), (10, 0, 4), (-14, 2, 0), (0, -6, 0), squash=(1.08, 0.9)),
        "flash_a": beast((-6, -10, 4), (26, -12, 0), (-8, 0, 0), (0, 0, 0)),
    },
    "troll_face": {
        "jump1": tank((0, 0, 10), (24, 0), (20, 0), squash=(1.05, 0.93)),
        "jump2": tank((0, 0, -4), (-6, 0), (-6, 0), squash=(0.95, 1.07), airborne=True),
        "jump3": tank((0, 0, -2), (70, -2), (30, 0), lift=14, airborne=True),
        "jump4": tank((0, 0, 0), (100, -2), (12, 0), lift=4, airborne=True),
        "jump5": tank((0, 0, 12), (36, 0), (22, 0), squash=(1.08, 0.9)),
    },
    "dogge": {
        "jump1": dogge((7, 0, 0), (20, 0, 0), (16, 0, 2), (-34, 66), (-26, 46)),
        "jump2": dogge((-3, 0, -5), (-12, 0, -2), (-45, -1, -3), (8, 10), (-6, -4), airborne=True),
        "jump3": dogge((5, 0, -2), (24, -2, -3), (-30, 0, -2), (-38, 72), (-40, 52), airborne=True),
        "jump4": dogge((-2, 0, 0), (34, -2, -5), (-48, 0, -3), (6, 16), (-18, 22), airborne=True),
        "jump5": dogge((10, 0, 0), (-8, 0, -2), (24, 0, 2), (-42, 78), (-34, 56), squash=(1.04, 0.96)),
        "flash_a": dogge((-5, -4, 0), (0, 0, 0), (30, -14, -2), (-10, 18), (-8, 12)),
    },
    "gadigago": {
        "jump1": limbs((6, 0, 10), (24, 0, 0), (20, 0, 0), (24, -26), (-24, 28), squash=(1.05, 0.94)),
        "jump2": limbs((-3, 0, -5), (-20, 0, -2), (-26, 3, -1), (4, 14), (-8, -8), squash=(0.96, 1.05), airborne=True),
        "jump3": limbs((5, 0, -2), (40, 0, -3), (-22, 3, -1), (-28, 38), (-32, 34), airborne=True),
        "jump4": limbs((-2, 0, 0), (62, 0, -4), (-30, 4, -2), (10, 12), (-20, 20), airborne=True),
        "jump5": limbs((8, 0, 13), (-12, 0, -1), (32, 0, 1), (32, -38), (-32, 40), squash=(1.08, 0.91)),
        "flash_a": limbs((-6, -3, 1), (-8, 0, 0), (25, -12, -1), (0, 0), (0, 0)),
    },
    "orc": {
        "jump1": limbs((6, 0, 9), (20, 0, 0), (20, 0, 0), (26, -28), (-24, 28), squash=(1.05, 0.94)),
        "jump2": limbs((-3, 0, -5), (-22, 0, -2), (-30, 1, -1), (6, 12), (-8, -8), squash=(0.96, 1.05), airborne=True),
        "jump3": limbs((5, 0, -2), (28, 0, -3), (-34, 1, -1), (30, 36), (-52, 58), airborne=True),
        "jump4": limbs((-2, 0, 0), (40, 0, -4), (-44, 2, -2), (4, 22), (-30, 28), airborne=True),
        "jump5": limbs((8, 0, 11), (-10, 0, -1), (30, 0, 1), (32, -38), (-30, 38), squash=(1.07, 0.92)),
        "flash_a": limbs((-6, -3, 1), (30, -4, 0), (-20, 0, 0), (0, 0), (0, 0)),
    },
    "soldier": {
        "jump1": limbs((6, 0, 10), (22, 0, 0), (20, 0, 0), (16, -22), (-20, 24), squash=(1.04, 0.94)),
        "jump2": limbs((-3, 0, -5), (-20, 0, -2), (-30, 0, -1), (-8, 8), (-10, -6), squash=(0.97, 1.04), airborne=True),
        "jump3": limbs((5, 0, -2), (32, 0, -3), (-35, 0, -1), (26, 38), (-52, 56), airborne=True),
        "jump4": limbs((-2, 0, 0), (48, 0, -4), (-46, 0, -2), (4, 22), (-30, 28), airborne=True),
        "jump5": limbs((8, 0, 12), (-10, 0, -1), (30, 0, 1), (22, -30), (-26, 34), squash=(1.06, 0.92)),
        "flash_a": limbs((-6, -4, 1), (34, -4, 0), (-18, 0, 0), (0, 0), (0, 0)),
    },
    "ninja": {
        "jump1": ninja((6, 0, 9), 20, (14, -14), (-16, 18), squash=(1.05, 0.94)),
        "jump2": ninja((-3, 0, -5), -30, (8, 4), (-8, -4), squash=(0.96, 1.05), airborne=True),
        "jump3": ninja((5, 0, -2), -28, (-12, 14), (-24, 22), airborne=True),
        "jump4": ninja((-2, 0, 0), -40, (4, 8), (-14, 12), airborne=True),
        "jump5": ninja((8, 0, 11), 26, (16, -18), (-18, 22), squash=(1.07, 0.92)),
        "flash_a": ninja((-6, -3, 1), 36, (0, 0), (0, 0)),
    },
    "tank": {
        "jump1": tank((0, 0, 9), (14, 0), (9, 0), squash=(1.06, 0.93)),
        "jump2": tank((0, 0, -5), (6, -2), squash=(0.95, 1.06), airborne=True),
        "jump3": tank((0, 0, -2), (46, -3), (14, 0), lift=12, airborne=True),
        "jump4": tank((0, 0, 0), (60, -4), (6, 0), lift=4, airborne=True),
        "jump5": tank((0, 0, 11), (20, 0), (11, 0), squash=(1.08, 0.91)),
        "flash_a": {"torso": (-4, -4, 1), "rear_arm": (22, 0, 0), "front_arm": (-10, -4, -2)},
    },
    "dogking": {
        "jump1": dogking((0, 0, 7), (3, 2), squash=(1.08, 0.89)),
        "jump2": dogking((-3, 0, -6), (-6, 10), squash=(0.93, 1.08), airborne=True),
        "jump3": dogking((3, 0, -4), (7, -10), airborne=True),
        "jump4": dogking((-2, 0, 0), (10, -18), squash=(0.97, 1.03), airborne=True),
        "jump5": dogking((6, 0, 6), (6, -4), squash=(1.1, 0.88)),
        "flash_a": dogking((-6, -3, 1), (-4, 2)),
    },
    "mystic": {
        "jump1": mystic((7, 0, 8), (-2, 3), squash=(1.07, 0.9)),
        "jump2": mystic((-4, 0, -6), (4, 14), squash=(0.93, 1.08), airborne=True),
        "jump3": mystic((4, 0, -4), (-5, -8), airborne=True),
        "jump4": mystic((-2, 0, 0), (2, -18), squash=(0.97, 1.03), airborne=True),
        "jump5": mystic((8, 0, 6), (-6, -4), squash=(1.1, 0.88)),
        "flash_a": mystic((-6, -3, 1), (5, 2)),
    },
}

RIGS = {"sahur_god": SAHUR_GOD, "sahur_evil": SAHUR_EVIL, "cara_tranquilo": CARA_TRANQUILO, "sahur": SAHUR, "poseidon": POSEIDON, "troll_face": TROLL_FACE, "tank": TANK, "dogking": DOGKING, "dogge": DOGGE, "gadigago": GADIGAGO, "orc": ORC, "soldier": SOLDIER, "ninja": NINJA, "mystic": MYSTIC}

# ---------------------------------------------------------------- Gancho (golpe forte)
# Recortado do strong.png: o braço do soco gira de baixo para cima.
UPPERCUTS = {
    # O efeito do soco (explosão ou orbe) sobe junto com o punho.
    "sahur_god": {
        "base": (110, 192),
        "hip": (110, 140),
        "widen": 16,
        "parts": {
            "arm": part("torso", (124, 108), [
                (116, 100), (130, 99), (170, 101), (188, 101), (194, 95), (206, 93), (212, 88), (225, 74),
                (240, 64), (258, 56), (279, 54), (279, 150), (250, 152), (222, 148), (212, 130), (208, 122),
                (196, 122), (186, 117), (160, 115), (130, 118), (117, 114)], joint=9),
        },
        "legs_below": 200,
        "fill": [[(110, 99), (128, 100), (128, 117), (112, 118)]],
        "order": ["torso", "arm"],
    },
    "sahur_evil": {
        "base": (180, 192),
        "hip": (180, 138),
        "widen": 16,
        "parts": {
            "arm": part("torso", (197, 109), [
                (188, 102), (204, 101), (218, 112), (238, 115), (246, 108), (251, 100), (256, 86), (270, 68),
                (292, 62), (325, 68), (325, 154), (292, 160), (262, 152), (254, 136), (242, 133), (228, 131),
                (210, 130), (196, 123), (187, 114)], joint=9),
        },
        "legs_below": 200,
        "fill": [[(182, 100), (200, 101), (200, 122), (183, 122)]],
        "order": ["torso", "arm"],
    },
    "cara_tranquilo": {
        "base": (70, 193),
        "hip": (72, 135),
        "widen": 16,
        "parts": {
            "arm": part("torso", (88, 106), [
                (80, 98), (96, 94), (147, 92), (152, 89), (170, 87), (180, 96), (180, 110), (170, 117), (150, 115),
                (100, 117), (86, 116), (80, 110)], joint=10),
        },
        "legs_below": 200,
        # O risco escuro da axila sai e o moletom é completado por baixo.
        "erase": [[(74, 99), (83, 99), (83, 114), (74, 114)]],
        "fill": [[(72, 96), (100, 95), (105, 112), (96, 118), (74, 118)]],
        "order": ["torso", "arm"],
    },
    "sahur": {
        "base": (70, 192),
        "hip": (68, 138),
        "widen": 16,
        "parts": {
            "arm": part("torso", (87, 100), [
                (80, 93), (96, 90), (120, 89), (140, 87), (150, 80), (173, 79), (186, 88), (186, 106), (171, 113),
                (155, 111), (140, 104), (118, 109), (90, 109), (82, 104)], joint=9),
        },
        "legs_below": 200,
        "fill": [[(80, 91), (95, 92), (95, 110), (80, 110)]],
        "order": ["torso", "arm"],
    },
    # Poseidon: o corpo empina e o punho da frente sobe junto.
    "poseidon": {
        "source": "idle",
        "base": (140, 222),
        "hip": (120, 196),
        "widen": 34,
        "parts": {
            "arm": part("torso", (182, 148), [
                (181, 140), (196, 136), (214, 140), (228, 150), (227, 170), (214, 178), (198, 178), (188, 172),
                (181, 160)], joint=10),
        },
        "legs_below": 229,
        "order": ["torso", "arm"],
    },
    # Troll Face: o braço que segura a esfera no strong sobe de baixo para cima.
    "troll_face": {
        "base": (90, 194),
        "hip": (95, 140),
        "widen": 10,
        "parts": {
            "arm": part("torso", (146, 116), [
                (141, 106), (188, 106), (198, 98), (210, 88), (222, 76), (262, 76), (273, 98), (273, 134),
                (258, 156), (224, 156), (210, 138), (198, 134), (141, 130)], joint=12),
        },
        "legs_below": 200,
        "order": ["torso", "arm"],
    },
    "tank": {
        "base": (80, 196),
        "hip": (100, 140),
        "parts": {
            "arm": part("torso", (162, 104), [
                (157, 92), (170, 92), (188, 94), (196, 90), (204, 79), (234, 79), (236, 108), (232, 118), (210, 119),
                (192, 121), (176, 120), (157, 120)], joint=9),
        },
        "legs_below": 200,
        "order": ["torso", "arm"],
    },
    "dogking": {
        "base": (140, 188),
        "hip": (145, 150),
        "ground_shadow": {"top": 182, "hard": 190, "colors": [(28, 18, 36), (37, 25, 45)], "oval": (182, 198),
                          "line": 0},
        "widen": 24,
        "parts": {
            "arm": part("torso", (178, 111), [
                (175, 103), (200, 103), (219, 101), (222, 90), (232, 66), (303, 66), (303, 140), (236, 140),
                (222, 123), (200, 120), (175, 118)], joint=9),
        },
        "legs_below": 200,
        "order": ["torso", "arm"],
    },
    "dogge": {
        "base": (75, 193),
        "hip": (80, 145),
        "parts": {
            "arm": part("torso", (116, 92), [
                (108, 78), (126, 74), (150, 74), (160, 68), (180, 68), (189, 80), (188, 96), (178, 103), (158, 102),
                (140, 106), (124, 110), (108, 106)], exclusive=False, cut_outline=False),
        },
        "legs_below": 200,
        "erase": [[(127, 66), (195, 62), (195, 112), (127, 112)]],
        "order": ["torso", "arm"],
    },
    "gadigago": {
        "base": (125, 193),
        "hip": (130, 145),
        "shadow_from": 178,
        "parts": {
            "arm": part("torso", (165, 118), [
                (163, 106), (188, 102), (195, 93), (216, 91), (229, 97), (229, 123), (206, 127), (192, 122),
                (178, 125), (162, 132)], joint=10),
        },
        "legs_below": 200,
        "fill": [[(150, 100), (167, 104), (165, 134), (150, 140)]],
        "order": ["torso", "arm"],
    },
    # Orc e Soldado: corpo parado do idle com o braço esticado do soco do strong.
    "orc": {
        "source": "idle",
        "base": (140, 198),
        "hip": (140, 140),
        "parts": {
            "arm": part("torso", (152, 112), [
                (128, 96), (150, 92), (165, 100), (197, 101), (205, 103), (216, 108), (216, 124), (205, 130),
                (190, 126), (163, 124), (140, 122), (128, 112)], graft=("strong", 12, 4)),
        },
        "legs_below": 200,
        "erase": [[(160, 118), (176, 118), (185, 122), (199, 126), (199, 152), (180, 155), (170, 141), (159, 131)]],
        "order": ["torso", "arm"],
    },
    "soldier": {
        "source": "idle",
        "base": (75, 193),
        "hip": (85, 108),
        "shadow_from": 193,
        "parts": {
            "arm": part("torso", (106, 82), [
                (80, 80), (100, 79), (120, 80), (126, 73), (142, 73), (152, 82), (150, 92), (140, 99), (122, 101),
                (100, 101), (80, 99)], graft=("strong", 26, -7)),
        },
        "legs_below": 200,
        "erase": [[(108, 82), (118, 88), (123, 98), (134, 106), (134, 123), (117, 124), (110, 112), (108, 98)]],
        "order": ["torso", "arm"],
    },
    # Ninja: corpo da guarda (sem o punho parado) com o braço do soco do strong.
    "ninja": {
        "source": "guard",
        "base": (90, 184),
        "hip": (95, 140),
        "ground_shadow": NINJA_SHADOW,
        "widen": 34,
        "parts": {
            "arm": part("torso", (142, 114), [
                (204, 112), (216, 108), (232, 116), (244, 110), (250, 96), (260, 86), (270, 80), (282, 88),
                (298, 92), (314, 104), (315, 152), (300, 162), (262, 164), (246, 152), (242, 140), (228, 138),
                (206, 132)], graft=("strong", -68, -8)),
        },
        "legs_below": 200,
        "erase": [NINJA_ARM],
        "order": ["torso", "arm"],
    },
    "mystic": {
        "source": "idle",
        "base": (90, 194),
        "hip": (92, 150),
        "ground_shadow": MYSTIC_SHADOW,
        # A moldura do idle é estreita para o braço esticado.
        "widen": 34,
        "parts": {
            "arm": part("torso", (110, 82), [
                (190, 90), (215, 90), (234, 88), (246, 80), (252, 70), (264, 66), (292, 66), (304, 82), (304, 112),
                (290, 128), (262, 130), (248, 118), (238, 114), (222, 112), (204, 106), (190, 104)],
                graft=("strong", -79, -17)),
        },
        "legs_below": 200,
        "order": ["torso", "arm"],
    },
}


def upper(torso, arm, squash=(1.0, 1.0), behind=False):
    frame = {"torso": torso, "arm": arm, "squash": squash}
    if behind:
        # Braço atrás do corpo: a raiz fica escondida e o rosto nunca é coberto.
        frame["order"] = ["arm", "torso"]
    return frame


# 1 agacha, 2 sobe, 3 topo (golpe), 4 passa do ponto, 5 volta.
UPPERCUT_FRAMES = {
    "sahur_god": [
        upper((8, -3, 4), (20, -4, 2), (1.06, 0.9)),
        upper((3, 0, 2), (8, 0, 2), (1.02, 0.96)),
        upper((-5, 2, -3), (-22, 12, 4), (0.96, 1.06)),
        upper((-7, 0, -4), (-28, 14, 2), (0.96, 1.05)),
        upper((-2, 0, 0), (-9, 4, 0)),
    ],
    "sahur_evil": [
        upper((8, -3, 4), (20, -4, 2), (1.06, 0.9)),
        upper((3, 0, 2), (8, 0, 2), (1.02, 0.96)),
        upper((-5, 2, -3), (-22, 12, 4), (0.96, 1.06)),
        upper((-7, 0, -4), (-28, 14, 2), (0.96, 1.05)),
        upper((-2, 0, 0), (-9, 4, 0)),
    ],
    # Cabeças grandes: o braço sobe pela frente, afastado do rosto.
    "cara_tranquilo": [
        upper((8, -3, 4), (58, -4, 4), (1.06, 0.9)),
        upper((3, 0, 2), (28, 0, 2), (1.02, 0.96)),
        upper((-5, 2, -3), (-36, 10, -4), (0.96, 1.06)),
        upper((-7, 0, -4), (-46, 12, -8), (0.96, 1.05)),
        upper((-2, 0, 0), (-16, 4, -2)),
    ],
    "sahur": [
        upper((8, -3, 4), (60, -4, 4), (1.06, 0.9)),
        upper((3, 0, 2), (28, 0, 2), (1.02, 0.96)),
        upper((-5, 2, -3), (-38, 12, -2), (0.96, 1.06)),
        upper((-7, 0, -4), (-48, 14, -6), (0.96, 1.05)),
        upper((-2, 0, 0), (-16, 4, -2)),
    ],
    "poseidon": [
        upper((8, -3, 6), (24, -4, 2), (1.06, 0.9)),
        upper((0, 0, 0), (0, 4, 0), (1.01, 0.98)),
        upper((-18, 4, -4), (-58, 14, -16), (0.96, 1.05)),
        upper((-22, 2, -6), (-68, 14, -22), (0.97, 1.04)),
        upper((-7, 0, -2), (-20, 4, -4)),
    ],
    "troll_face": [
        upper((8, -3, 4), (14, -4, 0), (1.06, 0.9)),
        upper((3, 0, 2), (2, 0, 0), (1.02, 0.96)),
        upper((-6, 2, -3), (-42, 4, -4), (0.95, 1.07), behind=True),
        upper((-9, 0, -4), (-54, 6, -8), (0.96, 1.05), behind=True),
        upper((-2, 0, 0), (-16, 2, -2)),
    ],
    "tank": [
        upper((9, -3, 4), (58, -2, 2), (1.06, 0.9)),
        upper((4, 0, 2), (28, 0, 2), (1.02, 0.96)),
        upper((-7, 2, -3), (-50, 8, -2), (0.95, 1.08), behind=True),
        upper((-10, 0, -4), (-64, 10, -6), (0.96, 1.06), behind=True),
        upper((-2, 0, 0), (-18, 4, -2)),
    ],
    # A esfera é grande: o braço desce pouco, senão ela encosta no chão e levanta o corpo.
    "dogking": [
        upper((8, -3, 4), (22, -4, 4), (1.07, 0.9)),
        upper((3, 0, 2), (10, 0, 2), (1.02, 0.96)),
        upper((-6, 2, -3), (-40, 8, 0), (0.95, 1.07), behind=True),
        upper((-9, 0, -4), (-50, 10, -2), (0.96, 1.05), behind=True),
        upper((-2, 0, 0), (-18, 4, -2)),
    ],
    "dogge": [
        upper((10, -4, 4), (82, -8, 8), (1.06, 0.9)),
        upper((4, 0, 2), (30, 4, 4), (1.02, 0.96)),
        upper((-8, 2, -3), (-55, 8, 2), (0.95, 1.08), behind=True),
        upper((-11, 0, -4), (-66, 10, -4), (0.96, 1.06), behind=True),
        upper((-2, 0, 0), (-22, 6, -2)),
    ],
    "gadigago": [
        upper((10, -3, 4), (66, 2, 0), (1.08, 0.88), behind=True),
        upper((4, 0, 2), (30, 2, 0), (1.02, 0.96), behind=True),
        upper((-7, 2, -3), (-55, 4, 0), (0.93, 1.1), behind=True),
        upper((-10, 0, -4), (-66, 6, -4), (0.95, 1.07), behind=True),
        upper((-2, 0, 0), (-24, 0, -2), behind=True),
    ],
    "orc": [
        upper((10, -3, 4), (62, -4, 4), (1.07, 0.89)),
        upper((4, 0, 2), (28, 0, 2), (1.02, 0.96)),
        upper((-7, 2, -3), (-52, 14, -2), (0.94, 1.09), behind=True),
        upper((-10, 0, -4), (-68, 16, -6), (0.96, 1.06), behind=True),
        upper((-2, 0, 0), (-18, 4, -2)),
    ],
    "ninja": [
        upper((9, -3, 4), (60, -4, 4), (1.06, 0.9)),
        upper((4, 0, 2), (28, 0, 2), (1.02, 0.96)),
        upper((-7, 2, -3), (-52, 8, -2), (0.95, 1.08), behind=True),
        upper((-10, 0, -4), (-66, 10, -6), (0.96, 1.06), behind=True),
        upper((-2, 0, 0), (-18, 4, -2)),
    ],
    "mystic": [
        upper((8, -3, 4), (60, -4, 4), (1.07, 0.9)),
        upper((3, 0, 2), (28, 0, 2), (1.02, 0.96)),
        upper((-6, 2, -3), (-38, 8, 0), (0.95, 1.07), behind=True),
        upper((-9, 0, -4), (-44, 10, -2), (0.96, 1.05), behind=True),
        upper((-2, 0, 0), (-16, 4, -2)),
    ],
    "soldier": [
        upper((5, -2, 4), (62, -4, 4), (1.05, 0.92)),
        upper((2, 0, 2), (28, 0, 2), (1.02, 0.97)),
        upper((-4, 2, -2), (-58, 4, -2), (0.96, 1.06)),
        upper((-6, 0, -3), (-74, 6, -6), (0.97, 1.04)),
        upper((-1, 0, 0), (-20, 2, -2)),
    ],
}
