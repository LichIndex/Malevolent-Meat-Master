"""Reads data/art_manifest.gd so the art tools share the game's own spec.

Each sprite entry becomes a dict with: id, path (relative to the project),
size (canvas w, h), hframes, vframes, scale, origin, points {name: (x, y)},
margin, hotspot. Only the SPRITES table is parsed; it is plain data.
"""
import os
import re

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
MANIFEST = os.path.join(ROOT, "data", "art_manifest.gd")

_VEC = r"Vector2\(\s*(-?[\d.]+)\s*,\s*(-?[\d.]+)\s*\)"


def _num(s):
    f = float(s)
    return int(f) if f.is_integer() else f


def _vec(m):
    return (_num(m.group(1)), _num(m.group(2)))


def _sprite_block(text):
    start = text.index("const SPRITES := {")
    depth = 0
    for i in range(start, len(text)):
        if text[i] == "{":
            depth += 1
        elif text[i] == "}":
            depth -= 1
            if depth == 0:
                return start, i + 1
    raise ValueError("unterminated SPRITES table")


def entry_spans(text):
    """Yields (id, start, end) for every top-level entry in SPRITES."""
    s0, s1 = _sprite_block(text)
    i = text.index("{", s0) + 1
    while i < s1:
        m = re.compile(r'"([a-z0-9_]+)"\s*:\s*\{').search(text, i, s1)
        if not m:
            break
        depth = 0
        j = m.end() - 1
        while j < s1:
            if text[j] == "{":
                depth += 1
            elif text[j] == "}":
                depth -= 1
                if depth == 0:
                    break
            j += 1
        yield m.group(1), m.start(), j + 1
        i = j + 1


def scale_constant(text):
    m = re.search(r"const S := ([\d.]+)", text)
    return float(m.group(1)) if m else 1.0


def parse(text=None):
    if text is None:
        with open(MANIFEST, encoding="utf-8") as f:
            text = f.read()
    S = scale_constant(text)
    out = {}
    for sid, a, b in entry_spans(text):
        body = text[a:b]
        e = {"id": sid}
        m = re.search(r'"path"\s*:\s*"res://([^"]+)"', body)
        e["path"] = m.group(1) if m else ""
        m = re.search(r'"size"\s*:\s*' + _VEC, body)
        e["size"] = _vec(m) if m else None
        m = re.search(r'"hframes"\s*:\s*(\d+)', body)
        e["hframes"] = int(m.group(1)) if m else 1
        m = re.search(r'"vframes"\s*:\s*(\d+)', body)
        e["vframes"] = int(m.group(1)) if m else 1
        m = re.search(r'"scale"\s*:\s*([\d.]+|S)', body)
        e["scale"] = (S if m.group(1) == "S" else float(m.group(1))) if m else 1.0
        e["scale_token"] = m.group(1) if m else None
        m = re.search(r'"origin"\s*:\s*' + _VEC, body)
        e["origin"] = _vec(m) if m else None
        m = re.search(r'"margin"\s*:\s*(\d+)', body)
        e["margin"] = int(m.group(1)) if m else None
        m = re.search(r'"hotspot"\s*:\s*' + _VEC, body)
        e["hotspot"] = _vec(m) if m else None
        e["points"] = {}
        pm = re.search(r'"points"\s*:\s*\{([^}]*)\}', body)
        if pm:
            for name, x, y in re.findall(r'"([a-z0-9_]+)"\s*:\s*' + _VEC, pm.group(1)):
                e["points"][name] = (_num(x), _num(y))
        out[sid] = e
    return out


def frame_size(e):
    w, h = e["size"]
    return (w // e["hframes"], h // e["vframes"])


def upscale_to_manifest(verbose=True):
    """Nearest-neighbour upscales any PNG that is an exact fraction of its
    manifest size (the low-res placeholder generator draws at 1/3 scale)."""
    from PIL import Image
    done = 0
    for e in parse().values():
        path = os.path.join(ROOT, e["path"])
        if not e["size"] or not os.path.exists(path):
            continue
        im = Image.open(path)
        tw, th = e["size"]
        if im.size == (tw, th):
            continue
        if tw % im.width == 0 and th % im.height == 0 and tw // im.width == th // im.height:
            k = tw // im.width
            im.resize((tw, th), Image.NEAREST).save(path)
            done += 1
            if verbose:
                print("  upscaled %s x%d -> %dx%d" % (e["id"], k, tw, th))
        elif verbose:
            print("  WARNING %s is %dx%d, manifest expects %dx%d" % (e["id"], im.width, im.height, tw, th))
    return done
