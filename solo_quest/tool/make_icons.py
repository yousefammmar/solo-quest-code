"""Draws the launcher icons from the supplied Personal companion pose."""
import json
from pathlib import Path
from PIL import Image

SKY = (191, 228, 255, 255)
pose = Image.open("assets/companions/personal/happy.png").convert("RGBA")
pose = pose.crop(pose.getbbox())
head = pose.crop((0, 0, pose.width, int(pose.height * 0.62)))


def icon(size, scale, bg=SKY):
    im = Image.new("RGBA", (size, size), bg)
    h = head.copy()
    h.thumbnail((int(size * scale), int(size * scale)), Image.LANCZOS)
    im.alpha_composite(h, ((size - h.width) // 2, (size - h.height) // 2))
    return im


res = Path("android/app/src/main/res")
for d, k in dict(mdpi=1, hdpi=1.5, xhdpi=2, xxhdpi=3, xxxhdpi=4).items():
    (res / f"mipmap-{d}").mkdir(exist_ok=True)
    icon(int(48 * k), 0.86).save(res / f"mipmap-{d}/ic_launcher.png")
    # Only the middle 66 of 108 dp is always visible.
    icon(int(108 * k), 0.6, (0, 0, 0, 0)).save(res / f"mipmap-{d}/ic_launcher_foreground.png")
ios = Path("ios/Runner/Assets.xcassets/AppIcon.appiconset")
for i in json.loads((ios / "Contents.json").read_text())["images"]:
    s = round(float(i["size"].split("x")[0]) * int(i["scale"][0]))
    icon(s, 0.84).convert("RGB").save(ios / i["filename"])
icon(192, 0.84).save("web/favicon.png")
icon(180, 0.84).convert("RGB").save("web/icon-180.png")
icon(512, 0.84).convert("RGB").save("web/icon-512.png")
