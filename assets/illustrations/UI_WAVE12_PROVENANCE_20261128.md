# Wave 12 UI, Lying Tile & Top HUD Craftsmanship Asset Provenance (2026-11-28)

All Wave 12 visual assets were generated via `gpt-image-2` (`https://api.686888666.xyz/v1`) and post-processed (magenta chroma-key with despill, symmetry mirroring, hollow perimeter masking) from `build/qa/art_candidates_wave12_20261128/`.

| Asset | Dimensions | Purpose | SHA-256 |
| --- | --- | --- | --- |
| `assets/illustrations/tile_lying_bevel_glaze_gpt.png` | `384x512` RGBA | Hollow studio porcelain specular bevel & chamfer glaze specifically tuned for lying river, meld, and settlement mahjong tiles | `b6e55076a37363c2e9745b2ba89450716e4c7abe6532551242537965b12fe3fc` |
| `assets/illustrations/top_hud_brass_trim_gpt.png` | `1024x64` RGBA | Slender Song/Ming brushed antique-brass lower cornice molding rail with `如意` end-caps mounted along the bottom edge of `TopHud3DShell` | `63d44d32662465635753f8a7ebce7779f7956c0138a77fb28d381bfc94480bc2` |
| `assets/illustrations/menu_title_ornament_rule_gpt.png` | `512x64` RGBA | Brushed imperial-gold & pale celadon-jade calligraphic title underline ornament beneath `MenuTitleLabel` | `5e4f7a905fff0d54cf3c5ca39f3b0fd31172080ef7281fbaceeaa4a0d4f520a7` |

- Contact sheet review: `build/qa/ui_review/art_wave12_20261128/wave12_assets_contact.jpg`
- Manifest: `build/qa/art_candidates_wave12_20261128/manifest.json`
- Constraints upheld: Zero programmatic UI drawing, pure 2D untinted `assets/tiles/*.png`, version locked at `1.0.180`.
