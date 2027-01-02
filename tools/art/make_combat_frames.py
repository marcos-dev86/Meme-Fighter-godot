#!/usr/bin/env python3
"""Gera os quadros de agachamento, chute baixo e arranque/frenagem do dash de todos os lutadores.

Parte sempre do idle original: a cabeça fica intacta, o tronco inclina e as pernas dobram.
Onde o boneco de recortes (rig_data) separa a perna, o chute usa a perna do próprio lutador
e o dash abre as pernas de verdade; nos demais, o gesto é feito pela silhueta.
Saída: assets/sprites-v2-extra/<lutador>/. Uso (na raiz do projeto): python3 tools/art/make_combat_frames.py
"""
import math
import os
import sys

import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)
sys.dont_write_bytecode = True
from rig import PAD_SIDE, PAD_TOP, Rig  # noqa: E402
from rig_data import RIGS  # noqa: E402
from dash_effects import decorate  # noqa: E402

# Chefes do modo história não são lutadores jogáveis: não recebem estes quadros.
STORY_BOSSES = ("green_dragon", "ice_dragon", "shadow_dragon", "sea_beast")

PAD = 110  # folga lateral (igual dos dois lados, para o apoio dos pés continuar no mesmo lugar)


def load(fighter, pose):
    return np.array(Image.open(os.path.join(ROOT, "assets", "sprites-v2", fighter, pose + ".png")).convert("RGBA"))


def bbox(a):
    ys, xs = np.nonzero(a[..., 3] > 100)
    return xs.min(), ys.min(), xs.max() + 1, ys.max() + 1


def pad(img):
    return np.pad(img, ((0, 0), (PAD, PAD), (0, 0)))


def warp(img, k, lean=10.0, bulge=0.22, neck=0.34, hip=0.68, step=0.0, lift=0.0):
    """Agacha (k de 0 a 1) e inclina (lean, em px; negativo joga para trás).

    step desloca as pernas em sentidos opostos (passada); lift levanta o pé da frente.
    """
    x0, y0, x1, y1 = bbox(img)
    tall = y1 - y0
    src = pad(img)
    out = np.zeros_like(src)
    ny, hy, floor = y0 + neck * tall, y0 + hip * tall, y1
    drop_torso = (hy - ny) * 0.32 * k
    drop_legs = (floor - hy) * 0.64 * k
    total = drop_torso + drop_legs
    nny, nhy = ny + total, hy + drop_legs
    cx = (x0 + x1) / 2 + PAD
    h, w = src.shape[:2]
    xs = np.arange(w)
    front = xs > cx
    for y in range(h):
        if y >= floor:
            out[y] = src[y]
            continue
        rows = np.full(w, -1.0)
        if y >= nhy:  # pernas
            t = (y - nhy) / max(1.0, floor - nhy)
            sy = hy + t * (floor - hy)
            spread = 1 + bulge * max(k, 0) * math.sin(math.pi * min(1.0, t * 0.9 + 0.1))
            shift = lean * 0.5 * math.sin(math.pi * t) + np.where(front, step, -step) * t
            sx = cx + (xs - cx - shift) / spread
            rows = np.where(front, sy + lift * t, sy)
        elif y >= nny:  # tronco
            t = (y - nny) / max(1.0, nhy - nny)
            sx = cx + (xs - lean * (1 - t) - cx) / (1 + 0.06 * max(k, 0))
            rows[:] = ny + t * (hy - ny)
        else:  # cabeça
            sx = xs - lean
            rows[:] = y - total
        iy = np.rint(rows).astype(int)
        ix = np.rint(sx).astype(int)
        ok = (ix >= 0) & (ix < w) & (iy >= 0) & (iy < h)
        out[y, ok] = src[iy[ok], ix[ok]]
    return out


def sweep(img, amount):
    """Varredura rasteira para quem não tem perna separável: a base da silhueta avança."""
    x0, y0, x1, y1 = bbox(img)
    out = img.copy()
    top = int(y1 - (y1 - y0) * 0.30)
    cx = int((x0 + x1) / 2)
    w = img.shape[1]
    xs = np.arange(cx, w)
    for y in range(top, y1):
        depth = math.sin(math.pi * 0.5 * min(1.0, (y - top) / max(1, y1 - top) * 1.6))
        sx = np.rint(cx + (xs - cx) / (1 + amount * depth)).astype(int)
        out[y, xs] = img[y, sx]
    return out


def speed_lines(img, x, y, length):
    canvas = Image.fromarray(img)
    draw = ImageDraw.Draw(canvas)
    for i, dy in enumerate((-13, -2, 9)):
        draw.line([(x - length + i * 4, y + dy), (x - 6 - i * 3, y + dy)], fill=(255, 255, 255, 215), width=2)
    return np.array(canvas)


class Puppet:
    """Recortes do idle de um lutador, quando o rig separa a perna da frente."""

    def __init__(self, fighter, idle):
        spec = RIGS.get(fighter, {})
        parts = spec.get("parts", {})
        self.upper = next((n for n in ("thigh_front", "leg_front") if n in parts), None)
        self.lower = next((n for n in ("shin_front", "foot_front") if n in parts), None)
        self.rig = None
        if self.upper is None:
            return
        grafts = {p["graft"][0]: load(fighter, p["graft"][0]) for p in parts.values() if "graft" in p}
        self.rig = Rig(idle, spec, grafts)
        self.spec = spec
        self.idle = idle

    def pose(self, moves, width, height):
        """Quadro do boneco, recentrado no canvas pedido e apoiado no mesmo chão do idle."""
        frame = Image.fromarray(self.rig.pose(moves))
        floor = bbox(self.idle)[3]
        fx0, _, fx1, fy1 = bbox(np.array(frame))
        ix0, _, ix1, _ = bbox(self.idle)
        out = Image.new("RGBA", (width, height))
        out.paste(frame, (int(width / 2 - self.idle.shape[1] / 2 + (ix0 + ix1) / 2 - (fx0 + fx1) / 2), int(floor - fy1)))
        return np.array(out)

    def leg(self):
        """Perna da frente inteira e a sua articulação, em coordenadas do idle."""
        layers = [self.rig.parts[n] for n in (self.upper, self.lower) if n and n in self.rig.parts]
        base = Image.new("RGBA", (layers[0].shape[1], layers[0].shape[0]))
        for layer in layers:
            base.alpha_composite(Image.fromarray(layer).crop((0, 0, base.width, base.height)))
        img = np.array(base)
        mask = img[PAD_TOP:PAD_TOP + self.idle.shape[0], PAD_SIDE:PAD_SIDE + self.idle.shape[1], 3] > 100
        leg = self.idle.copy()
        leg[~mask] = 0
        return leg, self.spec["parts"][self.upper]["pivot"]


def kick_frame(body_without_leg, leg, pivot, extend, floor, tall):
    """Cola a perna girada para a frente sobre o corpo agachado."""
    ys, xs = np.nonzero(leg[..., 3] > 100)
    tip = ys > ys.max() - 12
    foot_x, foot_y = xs[tip].mean(), ys[tip].mean()
    now = math.degrees(math.atan2(foot_y - pivot[1], foot_x - pivot[0]))  # 90 = para baixo
    goal = 90 - 82 * extend
    length = math.hypot(foot_x - pivot[0], foot_y - pivot[1])
    big = Image.new("RGBA", (body_without_leg.shape[1] + 200, body_without_leg.shape[0]))
    origin = (PAD + pivot[0], pivot[1])
    piece = Image.new("RGBA", big.size)
    piece.paste(Image.fromarray(leg), (PAD, 0))
    piece = piece.rotate(now - goal, resample=Image.NEAREST, center=origin)
    # A articulação desce até a altura em que o pé estendido fica rente ao chão.
    hip_y = floor - 14 - math.sin(math.radians(goal)) * length * 1.05
    hip_x = origin[0] + 10 * extend
    moved = Image.new("RGBA", big.size)
    moved.paste(piece, (int(hip_x - origin[0]), int(hip_y - origin[1])))
    big.paste(Image.fromarray(body_without_leg), (0, 0))
    big.alpha_composite(moved)
    out = np.array(big)[:, :body_without_leg.shape[1] + 0]
    if extend >= 1.0:
        out = speed_lines(out, int(hip_x + length * 0.85), int(floor - 26), int(tall * 0.34))
    return out


def frames_for(fighter):
    idle = load(fighter, "idle")
    height, width = idle.shape[0], idle.shape[1] + PAD * 2
    x0, y0, x1, floor = bbox(idle)
    tall = floor - y0
    unit = tall / 190.0
    low = warp(idle, 1.0, 10 * unit)
    out = {
        "crouch_0": warp(idle, 0.25, 3 * unit),
        "crouch_1": warp(idle, 0.6, 7 * unit),
        "crouch_2": low,
        "crouch_2b": warp(idle, 0.93, 10 * unit),
        "cwalk_1": warp(idle, 1.0, 12 * unit, step=16 * unit),
        "cwalk_2": warp(idle, 0.92, 10 * unit, lift=12 * unit, step=5 * unit),
        "cwalk_3": warp(idle, 1.0, 9 * unit, step=-16 * unit),
        "cwalk_4": warp(idle, 0.92, 10 * unit, step=-5 * unit, lift=4 * unit),
    }
    puppet = Puppet(fighter, idle)
    if puppet.rig is not None:
        leg, pivot = puppet.leg()
        body = idle.copy()
        # Só tira do corpo o que está claramente na perna (o quadril continua).
        cut = (leg[..., 3] > 100) & (np.arange(idle.shape[0])[:, None] > pivot[1] + 8)
        body[cut] = 0
        crouched = warp(body, 1.0, 2 * unit)
        out["ckick_1"] = kick_frame(crouched, leg, pivot, 0.55, floor, tall)
        out["ckick_2"] = kick_frame(crouched, leg, pivot, 1.0, floor, tall)
        out["ckick_3"] = kick_frame(crouched, leg, pivot, 0.75, floor, tall)
        legs = {}
        for name in puppet.spec["parts"]:
            if name in ("thigh_front", "leg_front"):
                legs["front"] = name
            if name in ("thigh_back", "leg_back"):
                legs["back"] = name

        def lunge(torso, front, back, k):
            moves = {"torso": (torso, 0, int(12 * k))}
            if "front" in legs:
                moves[legs["front"]] = (front, 0, 0)
            if "back" in legs:
                moves[legs["back"]] = (back, 0, 0)
            return puppet.pose(moves, width, height)

        out["dash_in1"] = lunge(9, -14, 12, 0.5)
        out["dash_in2"] = lunge(20, -30, 28, 1.0)
        out["dash_out1"] = lunge(-9, -34, 6, 1.0)
        out["dash_out2"] = lunge(-3, -14, 4, 0.4)
    else:
        out["ckick_1"] = sweep(warp(idle, 1.0, 2 * unit), 0.25)
        out["ckick_2"] = speed_lines(sweep(warp(idle, 1.0, 16 * unit), 0.75), int(bbox(sweep(warp(idle, 1.0, 16 * unit), 0.75))[2]), int(floor - 24), int(tall * 0.34))
        out["ckick_3"] = sweep(warp(idle, 1.0, 8 * unit), 0.45)
        out["dash_in1"] = warp(idle, 0.18, 12 * unit)
        out["dash_in2"] = warp(idle, 0.34, 28 * unit, step=10 * unit)
        out["dash_out1"] = warp(idle, 0.30, -16 * unit, step=8 * unit)
        out["dash_out2"] = warp(idle, 0.10, -6 * unit)
    out["dash_out3"] = pad(idle)
    # Dash aéreo (só Versus): pernas recolhidas, corpo inclinado, sem poeira de chão.
    for index, (k, lean) in enumerate(((0.45, 22), (0.55, 26)), 1):
        name = "airdash_%d" % index
        out[name] = decorate(fighter, warp(idle, k, lean * unit), name, bbox(warp(idle, k, lean * unit)))
    # Entrada com poeira e energia; saída com tudo se espalhando.
    for name in [n for n in out if n.startswith("dash_")]:
        out[name] = decorate(fighter, out[name], name, bbox(out[name]))
    return out


def main():
    fighters = sorted(os.listdir(os.path.join(ROOT, "assets", "sprites-v2")))
    for fighter in fighters:
        if fighter in STORY_BOSSES:
            continue
        if not os.path.exists(os.path.join(ROOT, "assets", "sprites-v2", fighter, "idle.png")):
            continue
        folder = os.path.join(ROOT, "assets", "sprites-v2-extra", fighter)
        os.makedirs(folder, exist_ok=True)
        for name, array in frames_for(fighter).items():
            Image.fromarray(array).save(os.path.join(folder, name + ".png"), optimize=True)
        print(fighter)


if __name__ == "__main__":
    main()
