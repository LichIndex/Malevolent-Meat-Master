"""2.5D shading engine for Malevolent Meat Master art (v3).

An asset is a list of Layer objects drawn back to front, each an SVG fragment in
the asset's own frame coordinates (1 unit = 1 source pixel of the game frame),
plus a material. The engine renders masks with headless Chromium, then shades
every layer with numpy: a rounded height field from the mask's distance
transform, Lambert light from the upper left, hue-shifted ramps (cool shadows,
warm highlights), contact shadows from upper layers onto lower ones, and
outlines. One set of drawings renders in several styles (see STYLES).
"""
import colorsys, io, math
import numpy as np
from PIL import Image
from scipy import ndimage
import cv2

OUTLINE = np.array([26, 16, 18], float) / 255.0          # #1a1012
LIGHT = np.array([-0.55, -0.70, 0.62]); LIGHT /= np.linalg.norm(LIGHT)
VIEW = np.array([0.0, 0.0, 1.0])

# ----------------------------------------------------------------- materials
def _hex(h):
    h = h.lstrip('#'); return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], float) / 255.0

def _shift(rgb, dh, ds, dv, toward=None, amt=0.0):
    h, s, v = colorsys.rgb_to_hsv(*rgb)
    if toward is not None:
        # rotate hue toward a target by fraction amt along the short way
        d = ((toward - h + 0.5) % 1.0) - 0.5
        h = (h + d * amt) % 1.0
    h = (h + dh) % 1.0
    return np.array(colorsys.hsv_to_rgb(h, min(1, max(0, s + ds)), min(1, max(0, v + dv))))

class Material:
    def __init__(self, base, kind="round", spec=0.0, rough=24, sat_shadow=0.10, glow=None):
        self.base = _hex(base)
        self.kind = kind            # round | flat | metal | glass | goo | emissive | cloth | ink | paint
        self.spec = spec            # specular strength
        self.rough = rough          # specular exponent
        self.glow = _hex(glow) if glow else None
        b = self.base
        self.shadow = _shift(b, 0, sat_shadow, -0.30, toward=0.72, amt=0.22)   # cooler, darker
        self.deep = _shift(b, 0, sat_shadow + 0.05, -0.48, toward=0.74, amt=0.32)
        self.light = _shift(b, 0, -0.06, 0.13, toward=0.13, amt=0.18)          # warmer, lighter
        self.hilite = _shift(b, 0, -0.22, 0.28, toward=0.14, amt=0.30)

    def ramp(self, t):
        """Continuous colour for light level t in [0,1] (array)."""
        stops = [(0.0, self.deep), (0.30, self.shadow), (0.58, self.base), (0.82, self.light), (1.0, self.hilite)]
        out = np.zeros(t.shape + (3,))
        for (t0, c0), (t1, c1) in zip(stops[:-1], stops[1:]):
            m = (t >= t0) & (t <= t1)
            f = ((t - t0) / (t1 - t0))[..., None]
            out[m] = (c0 * (1 - f) + c1 * f)[m]
        return out

    def tones(self, n):
        """n discrete tones, dark to light, for pixel styles (deep is kept for sel-out lines)."""
        if n <= 3:
            return [self.shadow, self.base, self.light]
        if n == 4:
            return [self.shadow, self.base, self.light, self.hilite]
        mid = (self.shadow + self.base) / 2
        return [self.shadow, mid, self.base, self.light, self.hilite]


class Layer:
    def __init__(self, svg, mat, kind=None, dome=None, cast=True, lines=True, z=0.0):
        self.svg = svg              # SVG fragment; shapes get fill/stroke from a white group
        self.mat = mat              # Material
        self.kind = kind or mat.kind
        self.dome = dome            # roundness radius in units (None = auto from shape)
        self.cast = cast            # casts contact shadow on layers below
        self.lines = lines          # draws inner edge line
        self.z = z                  # extra height offset (for contact shadow depth)


# ----------------------------------------------------------------- masks
def render_masks(renderer, layers, w, h, res):
    """Render every layer's mask at `res` px per unit in one screenshot."""
    W, H = int(round(w * res)), int(round(h * res))
    rows = []
    for i, L in enumerate(layers):
        rows.append(f'<g transform="translate(0,{i * h})" fill="#fff" stroke="#fff" stroke-width="0">'
                    f'<svg x="0" y="0" width="{w}" height="{h}" viewBox="0 0 {w} {h}" overflow="hidden">'
                    f'<g fill="#fff">{L.svg}</g></svg></g>')
    svg = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H * len(layers)}" '
           f'viewBox="0 0 {w} {h * len(layers)}">' + "".join(rows) + '</svg>')
    path = '/tmp/_mmm_masks.png'
    renderer.render(svg, W, H * len(layers), path)
    img = np.asarray(Image.open(path).convert('RGBA')).astype(float) / 255.0
    masks = [img[i * H:(i + 1) * H, :, 3] for i in range(len(layers))]
    return masks


# ----------------------------------------------------------------- shading
RIM = np.array([0.75, 0.35, 0.35]); RIM /= np.linalg.norm(RIM)


def normals_for(mask, res, kind, dome):
    m = mask > 0.5
    dist = ndimage.distance_transform_edt(m) / res
    r = 0.7 if kind in ("flat", "paint", "ink", "emissive") else (dome if dome is not None else max(0.8, min(dist.max() * 1.05, 14.0)))
    x = np.clip(dist / r, 0, 1)
    hgt = r * np.sqrt(np.clip(1 - (1 - x) ** 2, 0, 1))
    hgt = ndimage.gaussian_filter(hgt, sigma=max(0.6, res * 0.35))
    gy, gx = np.gradient(hgt)
    n = np.dstack([-gx, -gy, np.ones_like(hgt) / res])
    n /= np.linalg.norm(n, axis=2, keepdims=True)
    return n, dist


def light_level(mask, res, kind, dome, mat):
    """Light level t in [0,1] per pixel for one layer mask at `res` px/unit."""
    m = mask > 0.5
    if not m.any():
        return np.zeros_like(mask)
    dist = ndimage.distance_transform_edt(m) / res
    if kind in ("flat", "paint", "ink", "emissive"):
        r = 0.7
    elif dome is not None:
        r = dome
    else:
        r = max(0.8, min(dist.max() * 1.05, 14.0))
    x = np.clip(dist / r, 0, 1)
    hgt = r * np.sqrt(np.clip(1 - (1 - x) ** 2, 0, 1))
    hgt = ndimage.gaussian_filter(hgt, sigma=max(0.6, res * 0.35))
    gy, gx = np.gradient(hgt * res)
    gx /= res; gy /= res
    n = np.dstack([-gx * res, -gy * res, np.ones_like(hgt)])
    n /= np.linalg.norm(n, axis=2, keepdims=True)
    lam = np.clip(n @ LIGHT, 0, 1)
    # top-lit bias: slightly darker toward the bottom of the shape
    ys = np.nonzero(m)[0]
    y0, y1 = ys.min(), ys.max() + 1
    yy = (np.arange(mask.shape[0])[:, None] - y0) / max(1, (y1 - y0))
    lam = lam * (1.0 - 0.12 * np.clip(yy, 0, 1))
    t = np.clip((lam - 0.05) / 0.85, 0, 1)
    if kind == "metal":
        t = np.clip(t * 1.15 - 0.05, 0, 1)
    if kind == "cloth":
        t = 0.5 + (t - 0.5) * 0.8
    if mat.spec > 0:
        refl = 2 * (n @ LIGHT)[..., None] * n - LIGHT
        sp = np.clip(refl @ VIEW, 0, 1) ** mat.rough * mat.spec
        t = np.clip(t + sp, 0, 1.0)
    if kind in ("flat", "paint"):
        t = 0.45 + 0.25 * t
    return t


def _down(img, f):
    if f == 1:
        return img
    h, w = img.shape[:2]
    return cv2.resize(img, (w // f, h // f), interpolation=cv2.INTER_AREA)


# ----------------------------------------------------------------- smooth styles
def render_smooth(renderer, layers, w, h, out_res, style):
    """Cel or painterly render at out_res px/unit. Returns RGBA uint8 array."""
    ss = 2
    res = out_res * ss
    masks = render_masks(renderer, layers, w, h, res)
    H, W = masks[0].shape
    col = np.zeros((H, W, 3)); alpha = np.zeros((H, W))
    rng = np.random.default_rng(7)
    for L, m in zip(layers, masks):
        if not m.any():
            continue
        if L.kind == "ink":
            c = np.broadcast_to(OUTLINE * 1.4, (H, W, 3))
        elif L.kind == "paint":
            c = np.broadcast_to(L.mat.base, (H, W, 3))
        elif L.kind == "emissive":
            t = light_level(m, res, "round", L.dome, L.mat)
            c = L.mat.ramp(0.62 + 0.38 * t)
        else:
            t = light_level(m, res, L.kind, L.dome, L.mat)
            if style["bands"]:
                lv = style["bands"]
                tq = np.floor(t * lv) / (lv - 1)
                tq = np.clip(tq, 0, 1) * 0.86 + 0.08
                c = L.mat.ramp(tq)
            else:
                c = L.mat.ramp(t)
                if style.get("rim", 0) > 0:
                    n, dist = normals_for(m, res, L.kind, L.dome)
                    rim = np.clip(n @ RIM, 0, 1) ** 2.5 * np.clip(1.2 - dist / 2.0, 0, 1)
                    c = c + np.array([0.55, 0.62, 0.85]) * (rim * style["rim"])[..., None]
                if style.get("texture", 0) > 0:
                    nz = ndimage.gaussian_filter(rng.standard_normal((H, W)), sigma=(res * 0.25, res * 1.1))
                    nz2 = ndimage.gaussian_filter(rng.standard_normal((H, W)), sigma=res * 1.8)
                    nz = nz / (nz.std() + 1e-6) * 0.65 + nz2 / (nz2.std() + 1e-6) * 0.35
                    c = c * (1 + style["texture"] * nz[..., None])
        # contact shadow from this layer onto what is below
        if L.cast and alpha.any() and L.kind not in ("ink", "paint"):
            sh = ndimage.shift(ndimage.gaussian_filter(m, sigma=res * style["shadow_blur"]),
                               (res * 0.9, res * 0.7), order=1)
            k = style["shadow"] * sh * (1 - m)
            col = col * (1 - k[..., None] * 0.85) + np.array([0.18, 0.08, 0.20]) * (k[..., None] * 0.85) * alpha[..., None]
        # inner edge line of this layer (drawn under the layers above it)
        a = m[..., None]
        col = col * (1 - a) + c * a
        if L.lines and style["inner"] > 0 and L.kind not in ("ink", "paint", "emissive"):
            er = ndimage.grey_erosion(m, size=(max(1, int(res * style["inner"])),) * 2)
            edge = np.clip(m - er, 0, 1)
            lc = OUTLINE if style["ink"] else L.mat.deep * 0.75
            col = col * (1 - edge[..., None] * style["inner_alpha"]) + lc * edge[..., None] * style["inner_alpha"]
        alpha = np.maximum(alpha, m)
        if L.kind == "emissive" and style.get("glow", 0) > 0:
            g = ndimage.gaussian_filter(m, sigma=res * 1.6) * style["glow"]
            gc = L.mat.glow if L.mat.glow is not None else L.mat.light
            col = col + gc * g[..., None] * (1 - m)[..., None] * alpha[..., None]
    # silhouette outline
    if style["outline"] > 0:
        A = alpha > 0.5
        dil = ndimage.binary_dilation(A, iterations=max(1, int(res * style["outline"])))
        ring = dil & ~A
        ringf = ndimage.gaussian_filter(ring.astype(float), 0.6)
        oc = OUTLINE if style["ink"] else OUTLINE * 1.6
        col = col * alpha[..., None] + oc * ringf[..., None] * (1 - alpha[..., None])
        alpha = np.maximum(alpha, ringf)
    rgba = np.dstack([np.clip(col, 0, 1), np.clip(alpha, 0, 1)])
    rgba = _down(rgba.astype(np.float32), ss)
    # un-premultiply-ish cleanup
    a = rgba[..., 3:4]
    rgba[..., :3] = np.where(a > 0.01, rgba[..., :3] / np.maximum(a, 0.01) * np.minimum(a * 1.0, 1), 0)
    rgba[..., :3] = np.clip(rgba[..., :3] / np.maximum(a, 1e-3), 0, 1) * (a > 0.01)
    return (np.clip(rgba, 0, 1) * 255).astype(np.uint8)


# ----------------------------------------------------------------- pixel styles
_BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0

def render_pixel(renderer, layers, w, h, px, style):
    """Pixel-art render: px pixels per unit, hard edges, discrete hue-shifted tones."""
    ss = max(2, 8 // px)
    res = px * ss
    masks = render_masks(renderer, layers, w, h, res)
    H, W = int(round(h * px)), int(round(w * px))
    ids = -np.ones((H, W), int)
    tl = np.zeros((H, W))
    ntones = style["tones"]
    small = []
    for i, (L, m) in enumerate(zip(layers, masks)):
        cov = cv2.resize(m.astype(np.float32), (W, H), interpolation=cv2.INTER_AREA)
        thr = 0.32 if L.kind == "ink" else 0.5
        on = cov > thr
        if L.kind in ("ink", "paint", "emissive"):
            t = np.full((H, W), 0.6)
            if L.kind == "emissive":
                tf = light_level(m, res, "round", L.dome, L.mat)
                t = 0.55 + 0.45 * cv2.resize(tf.astype(np.float32), (W, H), interpolation=cv2.INTER_AREA)
        else:
            tf = light_level(m, res, L.kind, L.dome, L.mat)
            num = cv2.resize((tf * m).astype(np.float32), (W, H), interpolation=cv2.INTER_AREA)
            t = num / np.maximum(cov, 1e-3)
        ids[on] = i
        tl[on] = t[on]
        small.append(on)
    out = np.zeros((H, W, 4))
    # contact shadow: pixels of a lower layer just below/right of an upper layer's edge drop a tone
    shade_drop = np.zeros((H, W), int)
    for i, L in enumerate(layers):
        if not L.cast or L.kind in ("ink", "paint"):
            continue
        on = small[i]
        sh = np.zeros_like(on)
        sh[1:, 1:] = on[:-1, :-1]
        sh2 = np.zeros_like(on); sh2[1:, :] = on[:-1, :]
        lower = (ids >= 0) & (ids < i)
        shade_drop[(sh | sh2) & lower & ~on] = 1
    for y in range(H):
        for x in range(W):
            i = ids[y, x]
            if i < 0:
                continue
            L = layers[i]
            if L.kind == "ink":
                out[y, x] = [*OUTLINE, 1]; continue
            if L.kind == "paint":
                out[y, x] = [*L.mat.base, 1]; continue
            tones = L.mat.tones(ntones)
            t = tl[y, x]
            if style["dither"]:
                t = t + (_BAYER[y % 4, x % 4] - 0.5) * (1.0 / ntones) * 0.9
            k = int(np.clip(np.floor(t * ntones), 0, ntones - 1))
            k = max(0, k - shade_drop[y, x])
            out[y, x] = [*tones[k], 1]
    # inner sel-out lines: a pixel bordering a LOWER layer (or empty) below/left/right uses its darkest tone
    if style["selout"]:
        res_out = out.copy()
        for y in range(H):
            for x in range(W):
                i = ids[y, x]
                if i < 0 or layers[i].kind in ("ink", "paint", "emissive") or not layers[i].lines:
                    continue
                for dy, dx in ((1, 0), (0, 1), (0, -1), (-1, 0)):
                    yy, xx = y + dy, x + dx
                    if 0 <= yy < H and 0 <= xx < W and 0 <= ids[yy, xx] < i and layers[ids[yy, xx]].kind not in ("ink",):
                        res_out[y, x, :3] = layers[i].mat.deep
                        break
        out = res_out
    # 1px silhouette outline
    A = ids >= 0
    ring = ndimage.binary_dilation(A, structure=np.array([[0, 1, 0], [1, 1, 1], [0, 1, 0]])) & ~A
    out[ring] = [*OUTLINE, 1]
    return (np.clip(out, 0, 1) * 255).astype(np.uint8)


STYLES = {
    "pixel": {"type": "pixel", "px": 1, "tones": 4, "dither": False, "selout": True},
    "hdpixel": {"type": "pixel", "px": 2, "tones": 5, "dither": True, "selout": True},
    "cel": {"type": "smooth", "res": 4, "bands": 3, "outline": 0.85, "inner": 0.32, "inner_alpha": 0.9,
            "ink": True, "shadow": 0.38, "shadow_blur": 0.25, "glow": 0.6},
    "paint": {"type": "smooth", "res": 4, "bands": 0, "outline": 0.0, "inner": 0.3, "inner_alpha": 0.28,
              "ink": False, "shadow": 0.85, "shadow_blur": 0.9, "texture": 0.11, "rim": 0.35, "glow": 1.0},
}


def render_asset(renderer, layers, w, h, style_name):
    st = STYLES[style_name]
    if st["type"] == "pixel":
        return render_pixel(renderer, layers, w, h, st["px"], st)
    return render_smooth(renderer, layers, w, h, st["res"], st)
