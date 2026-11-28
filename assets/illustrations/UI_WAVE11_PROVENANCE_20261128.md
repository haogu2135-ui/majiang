# Wave 11 UI, Tile & Settlement Material Asset Provenance (2026-11-28)

All Wave 11 visual assets were generated via `gpt-image-2` (`https://api.686888666.xyz/v1`) and post-processed (magenta chroma-key with despill, symmetry mirroring, hollow perimeter masking) from `build/qa/art_candidates_wave11_20261128/`.

| Asset | Dimensions | Purpose | SHA-256 |
| --- | --- | --- | --- |
| `assets/illustrations/tile_studio_rim_sheen_gpt.png` | `384x512` RGBA | Directional warm skylight studio porcelain shoulder sheen & chamfered rim overlay (hollow center) for standing hand tiles | `3efb497758488091f8984cec619cd63c3ac2cf9d22f9bd4779790efb0a51e7db` |
| `assets/illustrations/action_dock_brass_frame_gpt.png` | `1024x256` RGBA | Hollow Ming/Song brushed antique-brass `云雷纹` horizontal border framing dark emerald-lacquer `ActionButtonDock` | `870217f94a84936e50f549f03478ce16857e8c3b8577c5dbcb3c313577c8de1a` |
| `assets/illustrations/settlement_win_tile_frame_gpt.png` | `512x512` RGBA | Hollow chiseled imperial-gold & pale celadon-jade reliquary frame (`和牌金玉托框`) showcasing `WinDetailTile` on `RoundSummaryPanel` | `60be9b6decd948112760316b3c397812949b61d1b6798d772bb336e1508f3e58` |

- Contact sheet review: `build/qa/ui_review/art_wave11_20261128/wave11_assets_contact.jpg`
- Manifest: `build/qa/art_candidates_wave11_20261128/manifest.json`
- Constraints upheld: Zero programmatic UI drawing, pure 2D untinted `assets/tiles/*.png`, version locked at `1.0.180`.
