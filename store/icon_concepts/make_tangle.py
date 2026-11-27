"""Generates the 'tangle -> check' icon concept (A) as SVG + PNG variants.

Usage: python3 store/icon_concepts/make_tangle.py
"""

import math
import pathlib
import random
import subprocess

HERE = pathlib.Path(__file__).resolve().parent
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"


def tangle_points(cx, cy, radius, turns, seed):
    """A yarn-ball scribble: loops whose size, centre and tilt drift around."""
    rnd = random.Random(seed)
    pts = []
    steps = turns * 14
    phase = rnd.random() * 6.28
    for i in range(steps + 1):
        t = i / 14 * 2 * math.pi
        r = radius * (0.55 + 0.4 * math.sin(0.37 * t + phase) + rnd.uniform(-0.05, 0.05))
        ox = radius * 0.28 * math.sin(0.23 * t + 1.3)
        oy = radius * 0.24 * math.cos(0.31 * t + 0.4)
        tilt = 0.6 * math.sin(0.17 * t)
        x = cx + ox + r * math.cos(t) * 1.0
        y = cy + oy + r * math.sin(t + tilt) * 0.92
        pts.append((x, y))
    return pts


def catmull_rom(pts):
    d = f"M {pts[0][0]:.1f} {pts[0][1]:.1f} "
    for i in range(len(pts) - 1):
        p0 = pts[max(i - 1, 0)]
        p1, p2 = pts[i], pts[i + 1]
        p3 = pts[min(i + 2, len(pts) - 1)]
        c1 = (p1[0] + (p2[0] - p0[0]) / 6, p1[1] + (p2[1] - p0[1]) / 6)
        c2 = (p2[0] - (p3[0] - p1[0]) / 6, p2[1] - (p3[1] - p1[1]) / 6)
        d += f"C {c1[0]:.1f} {c1[1]:.1f}, {c2[0]:.1f} {c2[1]:.1f}, {p2[0]:.1f} {p2[1]:.1f} "
    return d


def svg(variant):
    cx, cy, radius = variant["cx"], 512, variant["radius"]
    pts = tangle_points(cx, cy, radius, variant["turns"], variant["seed"])
    # Leave the ball on the right and run straight into the check.
    last = pts[-1]
    exit_pts = [(cx + radius * 0.95, cy + 10), (cx + radius * 1.35, cy)]
    path = catmull_rom(pts + exit_pts) + f"L {variant['line_end']} {cy}"
    check_cx = variant["check_cx"]
    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024">
  <defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="1">
    <stop offset="0" stop-color="{variant['c1']}"/><stop offset="1" stop-color="{variant['c2']}"/></linearGradient></defs>
  <rect width="1024" height="1024" fill="url(#g)"/>
  <g transform="translate(512 512) scale(1.14) translate(-512 -512)">
  <path d="{path}" fill="none" stroke="#fff" stroke-width="{variant['stroke']}" stroke-linecap="round" stroke-linejoin="round"/>
  <circle cx="{check_cx}" cy="{cy}" r="118" fill="#fff"/>
  <path d="M {check_cx-56} {cy+4} L {check_cx-18} {cy+42} L {check_cx+56} {cy-40}" fill="none"
        stroke="{variant['c2']}" stroke-width="42" stroke-linecap="round" stroke-linejoin="round"/>
  </g>
</svg>"""


VARIANTS = {
    "a1_matassa": dict(cx=345, radius=200, turns=9, seed=7, stroke=26, line_end=650, check_cx=775,
                       c1="#2f8cff", c2="#5a46f0"),
    "a2_matassa": dict(cx=345, radius=205, turns=12, seed=3, stroke=20, line_end=650, check_cx=775,
                       c1="#2f8cff", c2="#5a46f0"),
    "a3_matassa": dict(cx=345, radius=200, turns=9, seed=11, stroke=26, line_end=650, check_cx=775,
                       c1="#ff9a3c", c2="#f2545b"),
}


def main():
    for name, v in VARIANTS.items():
        src = HERE / f"{name}.svg"
        src.write_text(svg(v))
        out = HERE / f"{name}.png"
        subprocess.run([CHROME, "--headless=new", "--disable-gpu", "--hide-scrollbars",
                        "--force-device-scale-factor=1", "--window-size=1024,1024",
                        f"--screenshot={out}", src.as_uri()], check=True, capture_output=True)
        print("wrote", out.name)


if __name__ == "__main__":
    main()
