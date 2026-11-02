"""Background scenes for the v3 art pass (source units = game source pixels)."""


def wasteland_svg(w=427, h=240, soft=False):
    """Battlefield: dusk sky, sun, ruined skyline, dusty ground, the pig's camp on the left.
    Horizon at y = 124. `soft` adds haze filters for the painted style."""
    haze = 'filter="url(#haze)"' if soft else ''
    haze2 = 'filter="url(#haze2)"' if soft else ''
    bld = []
    # far skyline: blocky towers with broken tops
    x = 0
    import random
    rnd = random.Random(11)
    while x < w:
        bw = rnd.randint(10, 24); bh = rnd.randint(14, 46)
        top = 124 - bh
        if rnd.random() < 0.35:
            bld.append(f'<path d="M{x} 124 L {x} {top + 6} L {x + bw * 0.4} {top} L {x + bw * 0.6} {top + 9} L {x + bw} {top + 4} L {x + bw} 124 Z"/>')
        else:
            bld.append(f'<rect x="{x}" y="{top}" width="{bw}" height="{bh}"/>')
        x += bw + rnd.randint(-2, 4)
    far = "".join(bld)
    wins = []
    rnd2 = random.Random(5)
    for _ in range(46):
        wx = rnd2.randint(2, w - 4); wy = rnd2.randint(86, 120)
        wins.append(f'<rect x="{wx}" y="{wy}" width="1.4" height="1.6"/>')
    near = []
    x = -6
    rnd3 = random.Random(23)
    while x < w:
        bw = rnd3.randint(16, 34); bh = rnd3.randint(8, 28)
        if 150 < x < 250:
            x += bw; continue
        top = 124 - bh
        near.append(f'<path d="M{x} 124 L {x} {top} L {x + bw * 0.3} {top} L {x + bw * 0.45} {top + 5} L {x + bw * 0.7} {top + 2} L {x + bw} {top + 7} L {x + bw} 124 Z"/>')
        x += bw + rnd3.randint(4, 12)
    streaks = []
    rnd4 = random.Random(3)
    for _ in range(26):
        sx = rnd4.randint(0, w); sy = rnd4.randint(132, 236); sl = rnd4.randint(14, 60)
        streaks.append(f'<ellipse cx="{sx}" cy="{sy}" rx="{sl}" ry="{rnd4.uniform(0.8, 2.2):.1f}"/>')
    pebbles = []
    for _ in range(70):
        px = rnd4.randint(0, w); py = rnd4.randint(130, 238)
        pebbles.append(f'<ellipse cx="{px}" cy="{py}" rx="{rnd4.uniform(0.6, 1.8):.1f}" ry="{rnd4.uniform(0.4, 1.0):.1f}"/>')
    return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}">
<defs>
 <linearGradient id="sky" x1="0" y1="0" x2="0" y2="1">
  <stop offset="0" stop-color="#24142c"/><stop offset="0.28" stop-color="#4c2240"/>
  <stop offset="0.55" stop-color="#8e3434"/><stop offset="0.78" stop-color="#d0682f"/><stop offset="1" stop-color="#f3b459"/>
 </linearGradient>
 <radialGradient id="sunglow"><stop offset="0" stop-color="#ffe7a6" stop-opacity="0.85"/><stop offset="0.45" stop-color="#ffb35a" stop-opacity="0.35"/><stop offset="1" stop-color="#ff8a3a" stop-opacity="0"/></radialGradient>
 <radialGradient id="sun"><stop offset="0" stop-color="#fff6d6"/><stop offset="0.8" stop-color="#ffe2a0"/><stop offset="1" stop-color="#f6c070"/></radialGradient>
 <linearGradient id="ground" x1="0" y1="0" x2="0" y2="1">
  <stop offset="0" stop-color="#b07446"/><stop offset="0.08" stop-color="#8a5a38"/><stop offset="0.6" stop-color="#6a4229"/><stop offset="1" stop-color="#4e2f1f"/>
 </linearGradient>
 <radialGradient id="goo"><stop offset="0" stop-color="#e8ffb0"/><stop offset="0.5" stop-color="#9cff4f"/><stop offset="1" stop-color="#4fbf2a"/></radialGradient>
 <radialGradient id="googlow"><stop offset="0" stop-color="#9cff4f" stop-opacity="0.55"/><stop offset="1" stop-color="#9cff4f" stop-opacity="0"/></radialGradient>
 <radialGradient id="stoveglow"><stop offset="0" stop-color="#ffb43b" stop-opacity="0.6"/><stop offset="1" stop-color="#ff6a2a" stop-opacity="0"/></radialGradient>
 <filter id="haze"><feGaussianBlur stdDeviation="0.9"/></filter>
 <filter id="haze2"><feGaussianBlur stdDeviation="0.45"/></filter>
</defs>
<rect width="{w}" height="125" fill="url(#sky)"/>
<circle cx="322" cy="66" r="78" fill="url(#sunglow)"/>
<circle cx="322" cy="66" r="31" fill="url(#sun)"/>
<path d="M300 58 L 345 58 M296 66 L 349 66 M301 74 L 344 74" stroke="#f0b868" stroke-width="1.4" opacity="0.55"/>
<g fill="#5a2a35" {haze}><path d="M0 124 L 0 104 L 30 98 L 60 103 L 92 96 L 130 101 L 170 97 L 210 102 L 260 95 L 300 100 L 340 94 L 390 99 L {w} 96 L {w} 124 Z"/></g>
<g fill="#3e1e2c" {haze2}>{far}</g>
<g fill="#f2b25a" opacity="0.75">{"".join(wins)}</g>
<g fill="#28141e">{"".join(near)}
 <path d="M178 124 L 214 52 L 222 55 L 190 124 Z"/><path d="M206 66 l 18 8 l -2 4 l -18 -8 Z"/>
 <rect x="372" y="88" width="2.5" height="36"/><rect x="392" y="88" width="2.5" height="36"/><path d="M372 104 L 394 96 M372 96 L 394 104" stroke="#28141e" stroke-width="1.2"/>
 <path d="M366 66 C 366 58, 400 58, 400 66 L 400 86 C 400 90, 366 90, 366 86 Z"/><path d="M362 64 L 383 52 L 404 64 Z"/>
</g>
<rect y="124" width="{w}" height="{h - 124}" fill="url(#ground)"/>
<rect y="124" width="{w}" height="3" fill="#c9895a" opacity="0.55"/>
<g fill="#5a3722" opacity="0.55">{"".join(streaks)}</g>
<g fill="#3c2418" opacity="0.6">{"".join(pebbles)}</g>
<ellipse cx="186" cy="214" rx="26" ry="10" fill="url(#googlow)"/>
<ellipse cx="186" cy="214" rx="13" ry="3.6" fill="url(#goo)"/>
<g fill="#1f1716"><ellipse cx="120" cy="226" rx="8" ry="3.2"/><ellipse cx="300" cy="218" rx="7" ry="2.8"/><ellipse cx="404" cy="230" rx="9" ry="3.4"/></g>
<g fill="#5a4a44"><ellipse cx="120" cy="225" rx="4.6" ry="1.6"/><ellipse cx="300" cy="217" rx="4" ry="1.4"/><ellipse cx="404" cy="229" rx="5.2" ry="1.7"/></g>
<g fill="#e9dcc0"><path d="M246 206 c 0 -3, 5 -3, 5 0 l 0 1.6 l -1 0.8 l -3 0 l -1 -0.8 Z"/><path d="M352 196 c 0 -2.6, 4.4 -2.6, 4.4 0 l 0 1.4 l -0.8 0.7 l -2.8 0 l -0.8 -0.7 Z"/></g>
<g fill="#2a1a18"><circle cx="247.8" cy="206" r="0.7"/><circle cx="249.6" cy="206" r="0.7"/><circle cx="353.6" cy="196" r="0.6"/><circle cx="355.1" cy="196" r="0.6"/></g>
<!-- camp -->
<circle cx="18" cy="168" r="24" fill="url(#stoveglow)"/>
<path d="M14 120 L 14 150 L 20 150 L 20 120 Z" fill="#2e2a30"/>
<path d="M6 150 C 6 147, 30 147, 30 150 L 30 192 C 30 195, 6 195, 6 192 Z" fill="#3a3640"/>
<path d="M6 156 L 30 156 M6 186 L 30 186" stroke="#2a262e" stroke-width="1.6"/>
<rect x="11" y="164" width="14" height="9" rx="1" fill="#ff8a2a"/><rect x="13" y="166" width="10" height="5" fill="#ffd27a"/>
<g fill="#a08a5c"><ellipse cx="6" cy="206" rx="9" ry="4.6"/><ellipse cx="22" cy="207" rx="9" ry="4.6"/><ellipse cx="38" cy="208" rx="9" ry="4.6"/><ellipse cx="14" cy="199" rx="9" ry="4.6"/><ellipse cx="30" cy="200" rx="9" ry="4.6"/><ellipse cx="22" cy="192" rx="9" ry="4.6"/></g>
<g fill="#7d6a44"><ellipse cx="6" cy="208" rx="9" ry="2"/><ellipse cx="22" cy="209" rx="9" ry="2"/><ellipse cx="38" cy="210" rx="9" ry="2"/></g>
<rect x="50" y="168" width="2.4" height="30" fill="#4e3020"/>
<path d="M40 164 L 64 162 L 65 174 L 41 176 Z" fill="#8a5a36"/>
<path d="M43 166 l 0 7 l 2 -4 l 2 4 l 0 -7 M50 166 l 0 7 l 4 0 M50 169.5 l 3 0 M50 166 l 4 0 M56 166 l 2 7 l 2 -7 M57 170 l 2 0 M61 166 l 3 0 M62.5 166 l 0 7" stroke="#b8322a" stroke-width="1.1" fill="none"/>
</svg>'''
