#!/usr/bin/env python3
"""Puts each design page beside the app's own screenshot.

    python3 tool/compare.py DESIGN_PAGES_DIR

DESIGN_PAGES_DIR holds screens_01.png … and themes_01.png …, the PDF pages
rendered to images. Output: docs/comparison/*.jpg, design left, app right.
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw

SRC, OUT, SHOTS = Path(sys.argv[1]), Path('docs/comparison'), Path('docs/screens')
SCREENS = {
    2: 'welcome_0', 3: 'welcome_1', 4: 'welcome_2', 5: 'welcome_3', 6: 'welcome_4', 7: 'welcome_5', 8: 'welcome_6',
    9: 'quest_new', 10: 'quests_view_thesis_40once', 11: 'calendar', 12: 'calendar_view_week', 13: 'calendar_view_month', 14: 'google',
    15: 'prayer_qibla', 16: 'prayer_reminders', 17: 'water', 18: 'training', 19: 'habits', 20: 'focus', 21: 'hero_character',
    22: 'hero_skills', 23: 'hero_inventory', 24: 'hero_achievements', 25: 'level_up', 26: 'rank_up_from_C_to_B', 27: 'summary',
    28: 'hero_weekly', 29: 'journal', 30: 'reflection', 31: 'notifications', 32: 'settings', 33: 'theme', 34: 'widgets',
    36: 'quests_empty', 38: 'sync_error', 39: 'reminders_off',
}
pairs = [(f'screens_{n:02}', SHOTS / 'en' / f'{s}.png') for n, s in SCREENS.items()]
for i, t in enumerate(['cloud', 'night', 'garden', 'summit', 'pastel']):
    for j, p in enumerate(['home', 'quests', 'prayer', 'collection', 'hero']):
        pairs.append((f'themes_{i * 5 + j + 1:02}', SHOTS / 'themes' / f'{t}_{p}.png'))

OUT.mkdir(parents=True, exist_ok=True)
H, W, PER = 844, 390, 4
missing = []
for k in range(0, len(pairs), PER):
    part = pairs[k:k + PER]
    sheet = Image.new('RGB', (PER * (2 * W + 36), H + 30), 'white')
    d = ImageDraw.Draw(sheet)
    for c, (design, shot) in enumerate(part):
        x = c * (2 * W + 36)
        d.text((x + 4, 8), f'{design}   design | app', fill='black')
        for dx, f in ((0, SRC / f'{design}.png'), (W + 8, shot)):
            if f.exists():
                sheet.paste(Image.open(f).convert('RGB').resize((W, H)), (x + dx, 30))
            else:
                missing.append(str(f))
    sheet.save(OUT / f'{part[0][0]}-{part[-1][0]}.jpg', quality=82)
print(len(pairs), 'pairs;', 'missing: ' + ', '.join(missing) if missing else 'none missing')
