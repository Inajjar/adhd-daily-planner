"""Builds the App Store screenshots (1320x2868, iPhone 6.9") from raw captures.

Usage: python3 -I store/render_screenshots.py
Reads store/raw/*.png (from store/capture_screenshots.sh), writes store/screenshots/*.png.

The six images are rendered as ONE panorama and then cut, so the background
gradient and the white thread run continuously across the App Store gallery:
the thread starts as the tangle from the app icon, calms down panel by panel
and ends in the check mark.
"""

import math
import pathlib
import random
import subprocess
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent
RAW = ROOT / "raw"
OUT = ROOT / "screenshots"
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
W, H = 1320, 2868

# (output name, raw capture, headline lines, subline)
FRAMES = [
    ("01_braindump", "01_braindump", ("Too much in", "your head?"), "Dump every thought. Any order."),
    ("02_plan", "02_plan", ("Get a short", "plan back"), "Small tasks, each with a time."),
    ("03_today", "03_today", ("Know what", "to do first"), "Your top tasks for today, picked by AI."),
    ("04_overwhelmed", "04_overwhelmed", ("Stuck? Start", "really small"), "One task and one tiny first step."),
    ("05_focus", "05_focus", ("One task.", "One timer."), "Full screen, until it’s done."),
    ("06_routines", "06_routines", ("Routines", "in one tap"), "Load your whole morning into Today."),
]

SKY, VIOLET = "#2F8CFF", "#5A46F0"
BAND_Y = 615          # height of the thread between subline and phone
PHONE_W, PHONE_TOP, BEZEL = 1060, 712, 20


def tangle_points(cx, cy, radius, turns, seed):
    """Same yarn-ball scribble as the app icon (icon_concepts/make_tangle.py)."""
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
        pts.append((cx + ox + r * math.cos(t), cy + oy + r * math.sin(t + tilt) * 0.92))
    return pts


def catmull_rom(pts):
    d = f"M {pts[0][0]:.1f} {pts[0][1]:.1f} "
    for i in range(len(pts) - 1):
        p0, p1, p2 = pts[max(i - 1, 0)], pts[i], pts[i + 1]
        p3 = pts[min(i + 2, len(pts) - 1)]
        c1 = (p1[0] + (p2[0] - p0[0]) / 6, p1[1] + (p2[1] - p0[1]) / 6)
        c2 = (p2[0] - (p3[0] - p1[0]) / 6, p2[1] - (p3[1] - p1[1]) / 6)
        d += f"C {c1[0]:.1f} {c1[1]:.1f}, {c2[0]:.1f} {c2[1]:.1f}, {p2[0]:.1f} {p2[1]:.1f} "
    return d


def thread_path(check_x):
    """Tangle in panel 1 -> loosening loops -> calm waves -> straight -> check."""
    pts = tangle_points(1120, 300, 165, 9, 7)
    # Leave the ball downwards to the thread band.
    pts += [(1265, 440), (1340, BAND_Y - 10)]
    loops = [1.75 * W, 1.93 * W]   # two loose leftover loops in panel 2,
    x = 1420.0                     # right of its (short) subline
    while x < check_x - 150:
        u = (x - W) / (check_x - W)            # 0 at panel 2, 1 at the check
        calm = max(0.0, 1 - u * 1.35)          # flat for the last third
        amp = 46 * calm
        y = BAND_Y + amp * math.sin(x / 150)
        pts.append((x, y))
        if loops and x >= loops[0]:
            loops.pop(0)
            for k in range(1, 12):
                a = k / 12 * 2 * math.pi
                pts.append((x + 58 * math.sin(a), y - 58 + 58 * math.cos(a)))
        x += 66
    pts.append((check_x - 100, BAND_Y))
    return catmull_rom(pts)


def page(images):
    total_w = W * len(FRAMES)
    check_x = (len(FRAMES) - 1) * W + 1110
    screen_w = PHONE_W - 2 * BEZEL
    screen_h = round(screen_w * 2868 / 1320)
    panels = []
    for i, ((_, _, lines, sub), img) in enumerate(zip(FRAMES, images)):
        left = i * W
        panels.append(f"""
  <div class="text" style="left:{left + 110}px"><h1>{lines[0]}<br>{lines[1]}</h1><p>{sub}</p></div>
  <div class="phone" style="left:{left + (W - PHONE_W) // 2}px">
    <div class="screen"><img src="{img}"></div></div>""")
    return f"""<!doctype html>
<html><head><meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Gabarito:wght@500;800&display=block" rel="stylesheet">
<style>
  html, body {{ margin: 0; width: {total_w}px; height: {H}px; overflow: hidden; }}
  body {{ position: relative; font-family: "Gabarito", sans-serif; color: #fff;
    background: linear-gradient(90deg, {SKY} 0%, #4363F5 50%, {VIOLET} 100%); }}
  .depth {{ position: absolute; inset: 0;
    background: linear-gradient(180deg, rgba(255,255,255,.10) 0%, rgba(255,255,255,0) 30%,
      rgba(20,16,80,.28) 100%); }}
  svg {{ position: absolute; left: 0; top: 0; }}
  .text {{ position: absolute; top: 150px; width: 1100px; }}
  h1 {{ font-size: 138px; line-height: .98; font-weight: 800; letter-spacing: -3.5px; margin: 0; }}
  p {{ font-size: 52px; line-height: 1.2; font-weight: 500; margin: 34px 0 0; color: #E9E7FF; }}
  .phone {{ position: absolute; top: {PHONE_TOP}px; width: {PHONE_W}px; height: {screen_h + 2 * BEZEL}px;
    box-sizing: border-box; padding: {BEZEL}px; border-radius: 150px; background: #12142E;
    box-shadow: 0 70px 140px rgba(18, 14, 80, .45), inset 0 0 0 5px #343864; }}
  .screen {{ width: 100%; height: 100%; border-radius: 130px; overflow: hidden; background: #fff; }}
  .screen img {{ width: 100%; display: block; }}
</style></head>
<body><div class="depth"></div>
  <svg width="{total_w}" height="{H}" viewBox="0 0 {total_w} {H}">
    <path d="{thread_path(check_x)}" fill="none" stroke="#fff" stroke-width="15"
          stroke-linecap="round" stroke-linejoin="round" opacity=".95"/>
    <circle cx="{check_x}" cy="{BAND_Y}" r="92" fill="#fff"/>
    <path d="M {check_x - 44} {BAND_Y + 3} L {check_x - 14} {BAND_Y + 33} L {check_x + 44} {BAND_Y - 31}"
          fill="none" stroke="{VIOLET}" stroke-width="30" stroke-linecap="round" stroke-linejoin="round"/>
  </svg>
  {''.join(panels)}
</body></html>"""


def main() -> None:
    missing = [raw for _, raw, _, _ in FRAMES if not (RAW / f"{raw}.png").exists()]
    if missing:
        raise SystemExit(f"missing raw captures: {', '.join(missing)}")
    OUT.mkdir(exist_ok=True)
    total_w = W * len(FRAMES)
    with tempfile.TemporaryDirectory(dir=ROOT, prefix=".render_") as tmp:
        html = pathlib.Path(tmp) / "panorama.html"
        html.write_text(page([(RAW / f"{raw}.png").as_uri() for _, raw, _, _ in FRAMES]))
        pano = pathlib.Path(tmp) / "panorama.png"
        subprocess.run(
            [CHROME, "--headless=new", "--disable-gpu", "--hide-scrollbars",
             "--force-device-scale-factor=1", "--allow-file-access-from-files",
             "--virtual-time-budget=8000", f"--user-data-dir={tmp}/chrome",
             f"--window-size={total_w},{H}",
             f"--screenshot={pano}", html.as_uri()],
            check=True, capture_output=True,
        )
        for old in OUT.glob("*.png"):
            old.unlink()
        for i, (name, _, _, _) in enumerate(FRAMES):
            out = OUT / f"{name}.png"
            subprocess.run(["magick", str(pano), "-crop", f"{W}x{H}+{i * W}+0", "+repage",
                            "-alpha", "off", str(out)], check=True)
            print(f"wrote {out.relative_to(ROOT.parent)}")


if __name__ == "__main__":
    main()
