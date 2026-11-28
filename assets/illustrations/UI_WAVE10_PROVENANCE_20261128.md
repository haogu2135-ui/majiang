# Wave 10 UI & Battle Material Asset Provenance (2026-11-28)

All Wave 10 visual assets were generated via `gpt-image-2` (`https://api.686888666.xyz/v1`) and post-processed (magenta chroma-key with despill, symmetry mirroring, hollow/radial/edge alpha feathering) from `build/qa/art_candidates_wave10_20261128/`.

| Asset | Dimensions | Purpose | SHA-256 |
| --- | --- | --- | --- |
| `assets/illustrations/table_corner_brass_inlay_gpt.png` | `512x512` RGBA | Hollow Ming/Song antique-brass cloud-scroll corner mounts (`包角`) framing `OfflineBattleBrightGPTTable` | `0a330d128e8ff80a47d48291cf5f4bbb22ec239d63d1e70772c0477b90ce3877` |
| `assets/illustrations/hand_rail_groove_shadow_gpt.png` | `1024x128` RGBA | Recessed dark-rosewood horizontal tile slot groove inside `HandTrayWoodDeck` seating standing hand tiles | `5af6ddb5b6a9b3842c3f7bec774dd0543e556c26dde0a6381ea07c502b48f5d4` |
| `assets/illustrations/center_table_felt_medallion_gpt.png` | `512x512` RGBA | Restrained Song woven emerald silk damask medallion with hairline gold fretwork behind `CenterConsole3DShell` | `84a899770a343649ffbdcfa0b7debe82e7128b0b628dbedd9ab3d47cd4dd78c2` |
| `assets/illustrations/modal_header_divider_gold_gpt.png` | `1024x96` RGBA | Brushed antique-gold & celadon-jade `如意` horizontal divider rule for secondary pages and modals | `6024f7a09668d6c22a8c0880cd65356f870a27f87ea0fc405daa8feabc44f82a` |

- Contact sheet review: `build/qa/ui_review/art_wave10_20261128/wave10_assets_contact.jpg`
- Manifest: `build/qa/art_candidates_wave10_20261128/manifest.json`
- Constraints upheld: Zero programmatic UI drawing, pure 2D untinted `assets/tiles/*.png`, version locked at `1.0.180`.
