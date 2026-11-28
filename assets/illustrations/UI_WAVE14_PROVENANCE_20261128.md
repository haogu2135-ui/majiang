# Wave 14 UI, Tile Seating & River Focus Asset Provenance (2026-11-28)

All Wave 14 visual assets were generated via `gpt-image-2` (`https://api.686888666.xyz/v1`) and post-processed (white-backdrop shadow extraction / magenta chroma-key with despill, 4-way symmetry mirroring, hollow/edge alpha feathering) from `build/qa/art_candidates_wave14_20261128/`.

| Asset | Dimensions | Purpose | SHA-256 |
| --- | --- | --- | --- |
| `assets/illustrations/tile_hand_bottom_occlusion_gpt.png` | `384x128` RGBA | Curved dark-mahogany rack-slot ambient occlusion cradle grounding standing hand tiles into `HandTrayRailGroove` | `a5e612439be3b9fe380476fe504110a04798f6ef6d28aa0e003b6a4b79eda807` |
| `assets/illustrations/river_last_discard_ring_gpt.png` | `256x256` RGBA | Hollow radiant imperial-gold 4-corner Song focus ring engineered for `NinePatchRect` (`patch_margin=7`) on `LastDiscardGoldFocusRing` | `264124d1b57c8b097d73da1988fce39064084a05bf30eaa11f591c3152759f04` |
| `assets/illustrations/loading_emblem_halo_gpt.png` | `512x192` RGBA | Low-contrast Song pale-celadon & antique-gold brocade display mat showcasing the 5 mahjong tiles on `LoadingCenterPanel` | `4ab3072b735b7a1b291df88404dd01be107773080e79bae60d3a9345e06acebf` |

- Contact sheet review: `build/qa/ui_review/art_wave14_20261128/wave14_assets_contact.jpg`
- Manifest: `build/qa/art_candidates_wave14_20261128/manifest.json`
- Constraints upheld: Zero programmatic UI drawing, pure 2D untinted `assets/tiles/*.png`, version locked at `1.0.180`.
