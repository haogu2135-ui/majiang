# Wave 22 Flagship Tile Domed Glaze, Battle Prompt Alignment & Full-Site Polish Asset Provenance (2026-12-01)

All Wave 22 visual assets were generated via `gpt-image-2` (configured via `.gateway.env`) and post-processed (magenta chroma-key with despill, white/black luminance-to-alpha sheen/bevel extraction, strict 0-alpha center glyph protection, mipmapped Godot import with `mipmaps/generate=true` and unique Godot-assigned UIDs, wired with `TEXTURE_FILTER_LINEAR` to preserve fast 1920x1080 software-render performance) from `build/qa/art_candidates_wave22_20261201/`.

## Wave 22 (`overall`) — Carved Song Treasury Currency Plaques, Shop Stock Pills, Rules Encyclopedia Showcase & Stats/Toast Polish (1 asset)

| Asset | Dimensions | Purpose | SHA-256 |
| --- | --- | --- | --- |
| `assets/illustrations/overall_currency_jade_pill_gpt.png` | `512x128` RGBA | Carved Song rosewood-lacquer & antique-gold treasury currency pill plaque with symmetrical pale-jade ruyi end-clasps and luminous warm ivory interior (`lum=235.7`, WCAG AAA `>11:1` vs dark ink), wired via `apply_guofeng_currency_pill_plate` (`TEXTURE_FILTER_LINEAR`, non-HC) onto `ShopCurrencyPlate_coins` & `ShopCurrencyPlate_gems` in `07_shop` | `cd585da0c1bc5232f9128322f6950d1e822d7aba02ecb649697711877ef11937` |

- Wave 22 overall non-battle page refinements (`scripts/main_base.gd`, `scripts/main_src/screens.gd.part`, non-HC gated, `TEXTURE_FILTER_LINEAR`; HC & 960/1280/1920 preserved):
  - Shop (`07_shop`): upgraded `ShopCurrencyPlate_coins` & `ShopCurrencyPlate_gems` to `overall_currency_jade_pill_gpt` with icon/label offsets clearing the ruyi end-clasps; added celadon/parchment `ShopItemStockPill` (`overall_chat_bubble_silk_gpt`) behind `ShopItemStockText` inside `ShopItemCountBadge_%s`.
  - Rules Encyclopedia (`04_rules`): upgraded desktop `RuleGoalHandShowcase` (`RuleGoalHandExampleFrame` in `RuleSection_0`, `>=1200px` too) to Song silk card + `RuleGoalHandRosewoodRim` + soft shadow; upgraded active chapter tabs (`RulesGuideStepActivePlate_%d`) to carved `overall_featured_card_jade_gpt` with bright ivory-gold active ink vs ivory-rosewood inactive tabs.
  - Stats (`05_stats`): added alternating Song ledger row cadence on `StatsRowGptPlate`, delicate antique-bronze vertical pin dividers (`StatsRowDivider_%s`, reusing `top_hud_vertical_divider_gpt`) between metric names and context notes, and deep imperial cinnabar `Color(0.50, 0.10, 0.08)` (`luma=0.183 <= 0.24`) on negative `StatsRowValueLabel_累计净分`.
  - Home (`01_menu`) & Toast (`12_toast`): switched `MenuFooterDivider_%d` and `ToastGptFacePlate` edges (`show_toast` & `reflow_active_toast`) to `TEXTURE_FILTER_LINEAR`; set `VERTICAL_ALIGNMENT_CENTER` on `ToastMessageLabel` & `ToastPendingLabel` inside `overall_toast_scroll_plaque_gpt`.
- Wave 22 overall scripts, manifest & preview: `build/qa/art_candidates_wave22_20261201/gen_overall_wave22.py`, `build/qa/art_candidates_wave22_20261201/postprocess_overall_wave22.py`, `build/qa/art_candidates_wave22_20261201/processed/manifest_overall.json`, `build/qa/art_candidates_wave22_20261201/w22_overall_preview.jpg`
- Constraints upheld: Zero programmatic UI drawing (`ColorRect` / `StyleBoxFlat` / `Image.fill`), pure 2D untinted `assets/tiles/*.png`, zero added trilinear filters, high-contrast mode preserved, version locked at `1.0.180`.


## Wave 22 (`tiles-2`) — Convex Bone-Porcelain Domed Glaze, Sculpted Standing Chamfer/Flanks & 4-Wall Top Jade Gloss (3 assets)

| Asset | Dimensions | Purpose | SHA-256 |
| --- | --- | --- | --- |
| `assets/illustrations/tile_lying_porcelain_domed_v2_gpt.png` | `400x560` RGBA | Gently convex bone-porcelain dome curvature reflection (`TileFaceGlossSheen` on lying river, meld, and paper tiles via `guofeng_tile_lying_porcelain_sheen_texture()`, in-place upgrade with 0 extra nodes, `TEXTURE_FILTER_LINEAR`, strictly 0% alpha over inner 82% glyph area) | `0bbdb141bfb3a60271f536f494991702ec881fa8b73176ca4b0c80ec1d7ec9c4` |
| `assets/illustrations/tile_hand_micro_sculpt_v2_gpt.png` | `400x560` RGBA | Shadow-only sculpted convex side-flank & bottom rosewood chamfer AO (`TileHandMicroSculpt` via `guofeng_tile_hand_face_micro_sculpt_texture()`, in-place upgrade with 0 extra nodes, `TEXTURE_FILTER_LINEAR`, 0% center alpha) | `aacb2a64d4bfa533b04651c6e79796629576ea8b9379a53c3154ddae06473ecc` |
| `assets/illustrations/tile_hand_porcelain_bevel_v2_gpt.png` | `400x560` RGBA | Hand-buffed pearl-ivory top shoulder & left chamfer catchlight + warm champagne-gold lower chamfer reflection (`TileHandJadeGlaze` via `guofeng_tile_hand_jade_glaze_texture()`, in-place upgrade with 0 extra nodes, `TEXTURE_FILTER_LINEAR`, 0% center alpha, heightened on drawn tile alongside refined `TileDrawnEdgeShimmer`) | `d9c97ef256e133efa0cc5ab2d69571f3463cc399f7061a017c5429576372010c` |

- Wave 22 4-wall gloss consistency (`scripts/ui/wall_back_strip.gd`, `scripts/main_base.gd`): wired existing `tile_opp_top_jade_sheen_gpt.png` into `WallTopGlossHost` (non-`TextureRect` `Control` placed last, `TEXTURE_FILTER_LINEAR`, alpha `0.44`, non-HC, preserving all direct `WallTileBack_*` smoke contracts) so all 4 walls match `OpponentHand_2`'s glossy imperial jade finish.
- Wave 22 tiles scripts, manifest & review crops: `build/qa/art_candidates_wave22_20261201/gen_wave22.py`, `build/qa/art_candidates_wave22_20261201/postprocess_wave22.py`, `build/qa/art_candidates_wave22_20261201/processed/manifest.json`, `build/qa/ui_review/wave22_20261201/w22_candidates_preview.jpg`


## Wave 22 (`table-2`) — Hand-Tray Prompt Alignment Fix, Sculpted Pending-Claim Countdown Gauge & Settlement Dividers (1 asset)

| Asset | Dimensions | Purpose | SHA-256 |
| --- | --- | --- | --- |
| `assets/illustrations/claim_timer_cinnabar_fill_gpt.png` | `512x64` RGBA | Carved Song cinnabar-vermilion & burnished antique-gold lacquer countdown fill capsule (`guofeng_claim_timer_cinnabar_fill_texture()` in `scripts/main_base.gd`, `TEXTURE_FILTER_LINEAR`, non-HC) paired with carved antique-bronze trough (`overall_meter_bronze_rail_gpt.png`) and emerald jade fill (`overall_meter_jade_fill_gpt.png`, calm >55%) inside `PendingClaimTimeTrack` / `PendingClaimTimeBar` (`PendingClaimTimeLacquer` `NinePatchRect`, `draw_pending_claim_timer_art` on `15_pending_claim_full` & `28_online_game_pending`) | `543c986c47bd998ff2125112f9e54e3ad2476f89e6d2e1ee88261fbb1d9df2f9` |

- Wave 22 battle-chrome alignment & ritual refinements (`scripts/main_src/render.gd.part`, `scripts/main_base.gd`, non-HC gated; HC & 960/1280/1920 preserved):
  - `HandTrayPromptBackdrop` (`draw_hand`): pixel-calibrated vertical offsets (`offset_top = 1.5`, `offset_bottom = 1.0` wide / `-1.5` standard / `-2.5` compact) verified across `960x540` (`gap_top=5px, gap_bot=4px`), `1280x720` (`gap_top=4px, gap_bot=5px`), and `1920x1080` (`gap_top=6px, gap_bot=6px`) with clean green felt clearance above standing tiles.
  - `draw_round_summary` / `draw_round_summary_rank_header` / `draw_round_summary_rank_row` (`13_round_summary`, `16_win_detail`): upgraded `RoundSummaryColumnDivider` to antique-bronze `top_hud_vertical_divider_gpt`, `RoundSummaryRankDivider` to antique-gold `overall_section_rule_gold_gpt`, `RoundSummaryWinnerHighlight_%d` to warm champagne-silk `overall_inner_card_silk_gpt` inside `daily_milestone_gold_frame_gpt`, and added `RoundSummaryFooterRule` (`overall_section_rule_gold_gpt`) cleanly separating Row 4 from `RoundSummaryNextDealer`.
- Wave 22 table scripts & preview sheet: `build/qa/art_candidates_wave22_20261201/gen_table_wave22.py`, `build/qa/art_candidates_wave22_20261201/postprocess_table_wave22.py`, `build/qa/art_candidates_wave22_20261201/w22_table_preview.jpg`
- Constraints upheld: Zero programmatic UI drawing (`ColorRect` / `StyleBoxFlat` / `Image.fill`), pure 2D untinted `assets/tiles/*.png`, pre-composited `table_scholar_jade_composed_gpt.png` intact, `TEXTURE_FILTER_LINEAR` on all battle chrome, high-contrast mode preserved, version locked at `1.0.180`.
