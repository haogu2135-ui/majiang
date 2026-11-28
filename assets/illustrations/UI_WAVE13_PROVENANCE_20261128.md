# Wave 13 UI, Active Focus & Lifted Tile Shadow Asset Provenance (2026-11-28)

All Wave 13 visual assets were generated via `gpt-image-2` (`https://api.686888666.xyz/v1`) and post-processed (white-backdrop shadow extraction / magenta chroma-key with despill, 4-way symmetry mirroring, hollow perimeter masking) from `build/qa/art_candidates_wave13_20261128/`.

| Asset | Dimensions | Purpose | SHA-256 |
| --- | --- | --- | --- |
| `assets/illustrations/tile_lifted_cast_shadow_gpt.png` | `384x512` RGBA | Soft hovering drop shadow cast underneath lifted/selected/hovered standing mahjong tiles | `5eb3f875c9cca71db40fb1905200ee3ee504097a18c103237b4afefbd1ef0c22` |
| `assets/illustrations/seat_active_gold_crest_gpt.png` | `512x256` RGBA | Hollow sculpted imperial-gold `如意` corner crest active-turn border for `SeatPanel_%d` | `9e88c96a4ed6073feb42d3637612e3e794842245c17bf35b858e25bec4a9685e` |
| `assets/illustrations/center_wind_active_seal_gpt.png` | `256x256` RGBA | Hollow carved Song imperial-gold chamfered octagonal wind compass seal framing active wind (`东/南/西/北`) in `CenterConsole3DShell` | `c05e10bd275928454ed48f3c1d5fe35a8937bc1bc3df7e08118856f477ec548d` |

- Contact sheet review: `build/qa/ui_review/art_wave13_20261128/wave13_assets_contact.jpg`
- Manifest: `build/qa/art_candidates_wave13_20261128/manifest.json`
- Constraints upheld: Zero programmatic UI drawing, pure 2D untinted `assets/tiles/*.png`, version locked at `1.0.180`.
