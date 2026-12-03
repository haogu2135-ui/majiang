# UI Wave 31 Provenance — 2026-12-03

Commercial Guofeng Fine-Craft pass (settlement celebration scroll crest, app-wide recessed Song Xuan-paper calligraphy input wells, sculpted live battle ledger plaque, unified dark-jade/gold danger-discard dock, crisp Top HUD vertical dividers, and single-frame silk card polish across Shop / Achievements / Online Lobby).

## 1. Bespoke GPT Assets (Generated Serially via `gpt-image-2`)

- **API Endpoint**: `https://api.686888666.xyz/v1/images/generations` (`model="gpt-image-2"`, `size="1536x1024"`)
- **Generation Script**: `build/qa/art_candidates_wave31_20261203/gen_wave31.py` (strictly serial — 1 request at a time)
- **Postprocess Script**: `build/qa/art_candidates_wave31_20261203/postprocess_wave31.py` (pure-PIL corner floodfill chroma-key from `#FF00FF` + 3-pass edge despill + LANCZOS target resize, zero programmatic painting)
- **Visual Audit Preview**: `build/qa/art_candidates_wave31_20261203/w31_assets_preview.jpg`

| Asset | Dimensions | Size (bytes) | SHA-256 | Quality & Contrast Checks | Helper (`scripts/main_base.gd`) |
| --- | --- | ---: | --- | --- | --- |
| `assets/illustrations/overall_input_parchment_well_gpt.png` | `512x128` RGBA | `58005` | `28b3f57592e8410272e2bc54425995914e4f2b4e627a944e78e4341bc87dad0b` | `mag_px=0`, center `mean_lum=247.97`, `min_lum=247.05`, `mean_rgb=(253.7,247.7,234.3)` (WCAG AAA dark-ink safe), `.import` `mipmaps/generate=true`, NO `uid=` | `guofeng_overall_input_parchment_well_texture()` |
| `assets/illustrations/settlement_victory_crest_banner_gpt.png` | `1024x160` RGBA | `184780` | `688d1fb8e88296f4601e2a3910530d6c37ffde3eccbc29464ac9a34de190a1f9` | `mag_px=0`, center `mean_lum=239.91`, `min_lum=229.88`, `mean_rgb=(250.9,239.2,214.6)` (WCAG AAA dark-ink safe), `.import` `mipmaps/generate=true`, NO `uid=` | `guofeng_settlement_victory_crest_banner_texture()` |

## 2. Code Wiring Summary

### `table-2` (`scripts/main_base.gd`, `scripts/main_src/render.gd.part`)
1. **`13_round_summary` & `16_win_detail` (`draw_round_summary`)**:
   - Mounted `settlement_victory_crest_banner_gpt.png` (`1024x160`, 9-slice `L/R=152, T/B=28`, `TEXTURE_FILTER_LINEAR`) behind `本局结算` / `全场结算` / `荒庄结算` on `RoundSummaryHeaderCrest` (fallback `settlement_header_scroll_crest_gpt.png`) + added `RoundSummaryHeaderRule` (`overall_section_rule_gold_gpt`).
   - Lifted `RoundSummaryColumnDivider` (`top_hud_vertical_divider_gpt`) alpha to `0.78`.
   - Framed the right-side 4-player score table inside a warm Song silk ledger card (`RoundSummaryRankCard` + non-stretching `RoundSummaryRankCardDepth` + hollow `RoundSummaryRankCardRim` `card_frame_rosewood_gold_gpt`).
   - Anchored `RoundSummaryNextDealer` with `RoundSummaryFooterRule` (`alpha=0.80`) + subtle warm silk footer plaque (`RoundSummaryNextCard` + hollow `RoundSummaryNextRim`).
2. **Live `TableLogLedgerPanel` (`draw_table_log`)**:
   - Elevated `TableLogWarmSilkInset` to full warm Xuan-silk fill (`Color(1.0, 0.95, 0.85, 0.94)`).
   - Raised hollow carved `TableLogRim` (`card_frame_rosewood_gold_gpt`, `draw_center=false`, `TEXTURE_FILTER_LINEAR`) to top child so the border crisply frames the silk plaque instead of being buried under child 0.
   - Brightened `TableLogHeaderDivider` (`alpha=0.86`) and upgraded `TableLogArchiveButton` (`历史`) to carved `mini_jade_plaque_btn_gpt` (`margin=34, scale=0.34`, lifted gold sheen + `TableLogHistoryDepth`).
3. **`14_danger_discard` dock harmony + `03_battle` Top HUD vertical dividers (`draw_action_dock`, `draw_game_top_hud`)**:
   - Added `danger_confirm_mode` to `use_lacquer_dock` so `14_danger_discard`'s `ActionButtonDock` renders on carved dark-jade/gold lacquer (`battle_dock_carved_lacquer_v2_gpt`), unifying `DangerDiscardConfirmationArt` and its action buttons into one dialog.
   - Centered `TopHudVerticalDividerLeft` (`0.274` offline / `0.286` online) and `TopHudVerticalDividerRight` (`0.590` offline / `0.658` online) cleanly inside the open Xuan-paper gutters with crisp bronze visibility (`vdiv_half_w = 8.0 / 6.0`, `alpha=0.88`, `TEXTURE_FILTER_LINEAR`).

### `overall-2` (`scripts/main_src/screens.gd.part`)
- Wired shared `guofeng_overall_input_parchment_well_texture()` (`_apply_wave31_parchment_input_well()`) onto all `LineEdit` wells across Online Lobby, Replay Import/Archive Search, and Chat Panel.
- Stripped double rosewood rims across Online Lobby, Shop (`07_shop`, preserving `ui_guofeng_shop_smoke_test.gd:64`), and Achievements (`06_achievements`), standardized `TEXTURE_FILTER_LINEAR`, `NinePatchRect(draw_center=false)` shadows, and full-width `overall_section_rule_gold_gpt` hairlines.
