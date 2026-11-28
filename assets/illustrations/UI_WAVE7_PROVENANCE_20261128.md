# Commercial Jiangnan Wave 7 Tile Craft & Elevation Shadow Bitmaps · 2026-11-28

Generated serially with `gpt-image-2` through the repository's configured `.gateway.env` endpoint (credentials not recorded). Zero programmatic texture painting, zero edits to `assets/tiles/`, version remains `1.0.180`. Post-processing limited strictly to `#FF00FF` magenta chroma-key removal with despill / `#FFFFFF` white-backdrop luminance shadow extraction, quadrant/horizontal symmetry alignment, tight alpha bounding-box crop, hollow interior guarantee on `tile_porcelain_glaze_rim_gpt.png`, and Lanczos resize to target dimensions.

Prompts, raw API outputs, and cleaned candidates are retained under `build/qa/art_candidates_wave7_20261128/`; compressed visual contact sheets are under `build/qa/ui_review/art_wave7_20261128/`.

| Asset (`assets/illustrations/`) | Size / Mode | Usage & Notes |
| --- | --- | --- |
| `tile_jade_body_bevel_gpt.png` | `400×560` RGBA | ART-W7-01: Sculpted Song celadon-emerald jade mahjong tile body block (`5:7` exact 2× match to `assets/tiles`); standing hand top jade crest & lying tile thick jade base + double-stack wall lower tier |
| `tile_porcelain_glaze_rim_gpt.png` | `400×560` RGBA | ART-W7-02: Hollow bone-ivory porcelain bevel glaze rim overlay (`alpha=0` across inner 80% glyph window so `assets/tiles` faces remain 100% pure & untinted) |
| `tile_soft_shadow_gpt.png` | `400×560` RGBA | ART-W7-03: Feathered dark-jade studio ambient occlusion & contact drop shadow for mahjong tiles & wall stacks (`edgeMaxA=0`) |
| `ui_soft_elevation_shadow_gpt.png` | `256×256` RGBA | ART-W7-04: 4-way symmetric deeply feathered 9-slice ambient elevation shadow (`edgeMaxA=0`) for battle plaques, HUD, hand rail, menu cards, and Xuan-paper modal sheets |
