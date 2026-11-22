#!/usr/bin/env python3
"""v0.9.87: the radiance cascades' light against a plain march of the same scene.

The fire probe saves the scene the cascades trace (RGB = light given off, A = solid) and cascade 0 as raw floats:
  xvfb-run -a godot --path . --fixed-fps 60 res://dev/fire_cone_probe.tscn -- q=3 mobs=5 rc=1 rcdump=/tmp/rc/dump
  python3 tools/fire/rc_check.py /tmp/rc/dump
This marches DIRS rays from every fourth cell through that scene, every half cell out to the cascades' reach, with
the same rules (the air's fade, a body's solidity, a ray that starts inside a body), and compares the light.
"""
import glob
import sys

import numpy as np
from scipy.ndimage import map_coordinates

T0, CASCADES, FADE, SHADOW = 1.5, 4, 40.0, 0.85
DIRS, STEP, EVERY = 256, 0.5, 4


def load(prefix: str, name: str):
    f = glob.glob(f"{prefix}_{name}_*.f32")[0]
    w, h = [int(x) for x in f.rsplit("_", 1)[1].split(".")[0].split("x")]
    return np.fromfile(f, dtype=np.float32).reshape(h, w, 4).astype(np.float64)


def main(prefix: str) -> None:
    scene = load(prefix, "scene")
    c0 = load(prefix, "c0")
    h, w, _ = scene.shape
    rc = (c0[:h, :w, :3] + c0[:h, w:, :3] + c0[h:, :w, :3] + c0[h:, w:, :3]) * 0.25
    reach = T0 * (4 ** CASCADES - 1) / 3.0
    skip_to = T0 * (4 ** 2 - 1) / 3.0                 # a ray that starts in a body is not stopped on the two lowest cascades
    ys, xs = np.mgrid[EVERY // 2:h:EVERY, EVERY // 2:w:EVERY]
    ox, oy = xs.ravel() + 0.5, ys.ravel() + 0.5        # cell centres, in cells

    def tex(ch, x, y):                                 # as the shader reads it: between cell centres, clamped at the edge
        return map_coordinates(scene[:, :, ch], [np.clip(y - 0.5, 0, h - 1), np.clip(x - 0.5, 0, w - 1)], order=1, mode="nearest")

    inside = np.clip((tex(3, ox, oy) - 0.2) / 0.4, 0.0, 1.0)
    inside = inside * inside * (3.0 - 2.0 * inside)
    ref = np.zeros((len(ox), 3))
    air = np.exp(-STEP / FADE)
    for k in range(DIRS):
        a = (k + 0.5) / DIRS * 2 * np.pi
        dx, dy = np.cos(a), np.sin(a)
        thr = np.ones(len(ox))
        t = STEP * 0.5
        while t < reach:
            x, y = ox + dx * t, oy + dy * t
            on = (x >= 0) & (y >= 0) & (x <= w) & (y <= h)
            thr = thr * on
            if not thr.any():
                break
            for ch in range(3):
                ref[:, ch] += tex(ch, x, y) * thr * STEP
            solid = SHADOW * (1.0 - inside) if t < skip_to else SHADOW
            thr = thr * air * np.power(np.clip(1.0 - tex(3, x, y) * solid, 0.0, 1.0), STEP / 1.5)
            t += STEP
    ref /= DIRS
    got = rc[ys.ravel(), xs.ravel(), :]
    lit = ref.sum(axis=1) > 0.02 * ref.sum(axis=1).max()
    err = got[lit] - ref[lit]
    rel = np.sqrt((err ** 2).mean()) / np.sqrt((ref[lit] ** 2).mean())
    cor = np.corrcoef(got[lit].ravel(), ref[lit].ravel())[0, 1]
    print("%d of %d probes lit; the cascades against the march: off by %.1f%% (rms, of the rms light); correlation %.4f; "
          "the cascades' light is %.3f of the march's in total" % (lit.sum(), len(lit), 100 * rel, cor, got[lit].sum() / ref[lit].sum()))
    solid_cells = tex(3, ox, oy) > 0.5
    print("in the bodies (%d probes): cascades %.3f of the march" % (solid_cells.sum(), got[solid_cells].sum() / max(1e-9, ref[solid_cells].sum())))
    # the shadows: probes the march finds at least a third darker than they would be with no bodies
    return


if __name__ == "__main__":
    main(sys.argv[1])
