"""Builds App Store screenshots (1320x2868, iPhone 6.9") from raw simulator captures.

Usage: python3 store/render_screenshots.py
Reads store/raw/*.png, writes store/screenshots/*.png using headless Chrome.
"""

import pathlib
import subprocess
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent
RAW = ROOT / "raw"
OUT = ROOT / "screenshots"
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
W, H = 1320, 2868

# (output name, raw capture, headline, subline, crop_bottom_fraction)
FRAMES = [
    ("01_braindump", "01_braindump", "Empty your head", "Type every thought, in any order.", 1.0),
    ("02_plan", "02_plan", "Get a plan in seconds", "Your thoughts become small, doable tasks.", 1.0),
    ("03_today", "03_today", "Just the next step", "A short list. Tap Start and go.", 1.0),
    ("04_focus", "04_focus", "One task. One timer.", "Full-screen focus that keeps running.", 1.0),
    ("05_routines", "05_routines", "Routines in one tap", "Load your morning routine into today.", 1.0),
    ("06_reminder", "06_reminder", "Gentle daily reminders", "A calm nudge at the time you choose.", 1.0),
]

TEMPLATE = """<!doctype html>
<html><head><meta charset="utf-8">
<style>
  html, body {{ margin: 0; width: {w}px; height: {h}px; overflow: hidden; }}
  body {{
    font-family: -apple-system, "SF Pro Display", system-ui, sans-serif;
    background: linear-gradient(180deg, #2f8cff 0%, #4363f5 55%, #5a46f0 100%);
    color: #fff; position: relative;
  }}
  .glow {{ position: absolute; inset: 0;
    background: radial-gradient(900px 600px at 50% 18%, rgba(255,255,255,.22), transparent 70%); }}
  .text {{ position: absolute; top: 190px; left: 0; right: 0; text-align: center; padding: 0 90px; }}
  h1 {{ font-size: 128px; line-height: 1.02; font-weight: 800; letter-spacing: -3px; margin: 0; }}
  p  {{ font-size: 56px; line-height: 1.25; font-weight: 500; margin: 36px 0 0; opacity: .92; }}
  .phone {{
    position: absolute; left: 50%; top: 760px; transform: translateX(-50%);
    width: 1010px; height: {ph}px; border-radius: 150px; background: #0b0f1a;
    padding: 26px; box-sizing: border-box;
    box-shadow: 0 60px 140px rgba(8, 20, 60, .45), inset 0 0 0 4px #2a3142;
    overflow: hidden;
  }}
  .screen {{ width: 100%; height: 100%; border-radius: 124px; overflow: hidden; background: #f4f7fb; }}
  .screen img {{ width: 100%; display: block; }}
</style></head>
<body><div class="glow"></div>
  <div class="text"><h1>{title}</h1><p>{sub}</p></div>
  <div class="phone"><div class="screen"><img src="{img}"></div></div>
</body></html>"""


def main() -> None:
    OUT.mkdir(exist_ok=True)
    screen_w = 1010 - 2 * 26
    full_h = round(screen_w * 2868 / 1320) + 2 * 26
    with tempfile.TemporaryDirectory() as tmp:
        for name, raw, title, sub, crop in FRAMES:
            src = RAW / f"{raw}.png"
            if not src.exists():
                print(f"skip {name}: missing {src.name}")
                continue
            # A cropped frame shows only the top of the screen (e.g. to hide the keyboard);
            # the phone then runs off the bottom edge of the image.
            phone_h = full_h if crop >= 1 else round(full_h * crop) + 600
            html = pathlib.Path(tmp) / f"{name}.html"
            html.write_text(TEMPLATE.format(w=W, h=H, ph=phone_h, title=title, sub=sub, img=src.as_uri()))
            out = OUT / f"{name}.png"
            subprocess.run(
                [CHROME, "--headless=new", "--disable-gpu", "--hide-scrollbars",
                 "--force-device-scale-factor=1", "--allow-file-access-from-files",
                 f"--window-size={W},{H}", f"--screenshot={out}", html.as_uri()],
                check=True, capture_output=True,
            )
            print(f"wrote {out.relative_to(ROOT.parent)}")


if __name__ == "__main__":
    main()
