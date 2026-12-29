# Artwork, fonts and sounds

| What | Source | Notes |
|---|---|---|
| 285 companion poses | The 8 companions in the supplied kit (152 poses) and the 7 sheets supplied afterwards, kept in `tool/extra_sheets` (133 poses), all cut by `tool/import_assets.py` | 15 companions × 19 poses, 448×448 RGBA. Nothing was redrawn. `tool/holes.json` lists the background areas enclosed by a figure that were cleared by hand-checked position. |
| Launcher icons | `personal/happy` pose, `tool/make_icons.py` | |
| Scenery, icons, bottle, compass | Drawn in code | Original |
| Fredoka, Nunito, Cairo | Google Fonts | SIL Open Font License, texts in `assets/fonts/OFL-*.txt` and in the app's licence page |
| Chime, rain, night | Synthesised by `tool/make_sounds.py` | No recordings. The app contains no Adhan recording; people can pick their own file for playback inside the app. |

The source PDFs and sheets are not in the app; `test/assets_test.dart` checks this.

## Rights review needed before any public release

- Luffy, Goku, Vegeta, Zoro, Sung Jinwoo, Ace, Garou, Mimosa, Asta, Yor, Loid, Anya, Mikasa and Eren are characters owned by third parties. The artwork came with no licence for them. On 29 December 2026 the owner decided to keep them in the public version. No permission has been obtained, so the download can be removed after a complaint, and a store may refuse it. Before sharing it or submitting it to a store, get permission or remove them from `Companion` in `lib/companion/resolver.dart`.
- The Personal character wears a cap with lettering that may be a band or brand logo. Check it as well.

## Not in the kit

The designs show bust stickers (laughing, heart hands, flexing and others) that no sheet contains. The app uses the 19 supplied poses in their place.

## Import again

```bash
python3 -m venv .venv && .venv/bin/pip install -r tool/requirements.txt
```

```bash
.venv/bin/python tool/import_assets.py --kit .. --contact docs/contact
```
