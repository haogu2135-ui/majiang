# Wave 21 Flagship Tile Sculpting, Battle Details & All-State UI Craftsmanship Asset Provenance (2026-12-01)

All Wave 21 visual assets were generated via `gpt-image-2` (configured via `.gateway.env`) and post-processed (white/black luminance-to-alpha bevel/sheen/shadow extraction, strict 0-alpha center glyph protection, rounded tile silhouette masking, edge feathering, and mipmapped Godot import with `mipmaps/generate=true` and unique Godot-assigned UIDs, wired with `TEXTURE_FILTER_LINEAR` to preserve 1920x1080 software-render performance) from `build/qa/art_candidates_wave21_20261201/`.

## Wave 21 (`tiles-2`) — Hand Porcelain Chamfer Bevel, Lying Tile Overhead Sheen & Interlocking Meld Joint Crease (3 assets)

| Asset | Dimensions | Purpose | SHA-256 |
| --- | --- | --- | --- |
| `assets/illustrations/tile_hand_porcelain_bevel_gpt.png` | `400x560` RGBA | Hand-polished standing porcelain chamfer bevel reflection (`TileHandJadeGlaze` in `make_tile_view`, replacing `tile_hand_jade_glaze_gpt` in-place with 0 extra nodes, `TEXTURE_FILTER_LINEAR`, strictly 0% alpha over inner 82% glyph zone) adding pearl-ivory top shoulder & left chamfer luster plus warm rosewood-groove bottom bounce | `53813f1662ed72de0be700b087cc4f1ca8064211dd8045892b0654df1b835816` |
| `assets/illustrations/tile_lying_porcelain_sheen_gpt.png` | `400x560` RGBA | Crisp overhead studio porcelain glaze sheen (`TileFaceGlossSheen` on lying river & meld tiles in `make_tile_view`, replacing `tile_face_gloss_sheen_gpt` in-place with 0 extra nodes, `TEXTURE_FILTER_LINEAR`, 0% center alpha) | `d016742ede62ea78de7a68de3e31816242b51f054defcd29aa63260177fd4d1d` |
| `assets/illustrations/tile_meld_joint_ao_gpt.png` | `400x80` RGBA | Tight interlocking inter-tile contact seam shadow (`TileMeldJointCrease`, `TEXTURE_FILTER_LINEAR`, placed after `tile_view` in `make_meld_group_view` preserving `holder.get_child(0) == tile_view`) between adjacent meld tiles alongside tightened full-capacity vertical side-meld body insets (`0.048` / `0.135`) | `3563ea7df487ec60f00c413423f551fa50c55530d20bac5a01e6d5382284257d` |

- Wave 21 tiles scripts, manifest & review crops: `build/qa/art_candidates_wave21_20261201/gen_wave21.py`, `build/qa/art_candidates_wave21_20261201/postprocess_wave21.py`, `build/qa/art_candidates_wave21_20261201/processed/manifest.json`, `build/qa/ui_review/wave21_20261201/w21_candidates_preview.jpg`
- Constraints upheld: Zero programmatic UI drawing (`ColorRect` / `StyleBoxFlat` / `Image.fill`), pure 2D untinted `assets/tiles/*.png`, zero trilinear/overdraw perf regression, high-contrast mode preserved, version locked at `1.0.180`.


## Wave 21 (`table`) — Compass Well Cloud-Scroll Medallion, Imperial Settlement Handscroll Crest & Top-Seat Bronze Dividers (2 assets)

| Asset | Dimensions | Purpose | SHA-256 |
| --- | --- | --- | --- |
| `assets/illustrations/center_compass_well_medallion_gpt.png` | `512x512` RGBA | Low-contrast Song antique-gold lotus & ruyi cloud-scroll wreath (`core_max_a=0`) mounted as `CenterWellCrest` (`rect_full(0.270, 0.270, 0.730, 0.730)`, alpha `0.46`, `TEXTURE_FILTER_LINEAR`, non-HC) cradling the remaining-wall count inside `CenterConsole3DShell`, paired with widened & softened `CenterCompassBrassDial` (`0.186..0.814`, alpha `0.40`, `TEXTURE_FILTER_LINEAR`) for balanced breathing room around `牌墙充足` / `64` / `上·北` and all four winds | `075e150084f0c75ed5e42054563eaa2fb81cfe07917e1c613e9ae2aa7af194c0` |
| `assets/illustrations/settlement_header_scroll_crest_gpt.png` | `1024x112` RGBA | Luminous Xuan-paper silk & antique-gold imperial handscroll with carved rosewood scroll rollers & ruyi clasps (WCAG AAA `12.90:1` vs dark forest ink), mounted as `RoundSummaryHeaderCrest` (`HeaderCrestNinePatch`, uniformly aspect-scaled `NinePatchRect` with `84/84/24/24` margins, `TEXTURE_FILTER_LINEAR`, non-HC) behind centered `RoundSummaryTitle` (`本局结算` / `荒庄结算` / `全场结算`) in `draw_round_summary` | `5d0e6174beef1addaf1c6954f7362d49e909980e2740925373438b0f1a98b639` |

- Wave 21 battle-chrome refinement (`scripts/main_src/render.gd.part`, non-HC gated; HC & 960/1280/1920 preserved):
  - `SeatTopDivider_0`, `SeatTopDivider_1` (`draw_seat`): subtle antique-bronze vertical divider pins (reusing `top_hud_vertical_divider_gpt`, alpha `0.52`, `TEXTURE_FILTER_LINEAR`) echoing `TopHud` between name/dealer, hand-flower-discard metadata, and score inside `SeatPanel_2` across both `single_line_top` (`960x540` / `1280x720`) and `centered_two_line` (`1920x1080`) layouts.
- Wave 21 table scripts & preview sheet: `build/qa/art_candidates_wave21_20261201/gen_table_wave21.py`, `build/qa/art_candidates_wave21_20261201/postprocess_table_wave21.py`, `build/qa/art_candidates_wave21_20261201/w21_table_preview.jpg`


## Wave 21 (`overall`) — Carved Imperial-Jade Medallion Pedestals, Cinnabar Alert Folios & All-State Unification (2 assets)

| Asset | Dimensions | Purpose | SHA-256 |
| --- | --- | --- | --- |
| `assets/illustrations/overall_medallion_pedestal_gpt.png` | `256x256` RGBA | Carved Song octagonal dark-rosewood & burnished antique-gold lotus-ruyi filigree bezel cradling a deep imperial-jade dish (`guofeng_overall_medallion_pedestal_texture()`), mounted (`TEXTURE_FILTER_LINEAR`, `show_behind_parent`, non-HC) behind all 17 achievement medals (`AchievementMedalSetting_%s` on `06_achievements`) and current/Day-7 milestone reward emblems (`DailyRewardSetting_%d` on `09_daily_login`) | `e99747478b6873ded821cacb647deefaeb7a2493bfecbcbbe341098789734166` |
| `assets/illustrations/overall_warning_card_cinnabar_gpt.png` | `512x256` RGBA | Luminous warm blush-ivory Xuan-paper alert folio (`lum=239.4`) framed in slim carved cinnabar-lacquer, antique-gold hairline, and gilded cinnabar ruyi corner brackets (`apply_guofeng_warning_card_plate`, `TEXTURE_FILTER_LINEAR`, non-HC), wired to `OnlineRecoveryAlertFrame` (`24_online_lobby_disconnect_recovery`) and armed `SettingsRowCardFrame_本地进度` (`19_reset_progress`, reverting to warm silk when disarmed) | `387bfd997aaefeb7386993e56a518f3e526a01a0fb0976772d3cfe9266a20b10` |

- Wave 21 overall state-page refinements (`scripts/main_base.gd`, `scripts/main_src/screens.gd.part`, non-HC gated, `TEXTURE_FILTER_LINEAR`; HC & 960/1280/1920 preserved):
  - `23_online_lobby_connected`: upgraded `OnlineLobbyRosterRowPlate_*` via `apply_guofeng_silk_card_plate` (ready celadon / occupied warm ivory / empty muted silk) and added `LobbyRosterStatePill` (`overall_chat_bubble_silk_gpt`) with crisp semantic ink on `OnlineLobbyRosterState_*`.
  - `36_menu_tutorial_progress`: upgraded `MenuTutorialEntryBanner` from legacy `guofeng_card_frame_gpt` to `apply_guofeng_silk_card_plate(..., keep_plate_texture=true)` + `MenuTutorialDivider` (`top_hud_vertical_divider_gpt`).
  - `11_exit_confirm`: added `ExitConfirmHeaderRule` (`overall_section_rule_gold_gpt`) + `ExitConfirmBodyFolio` (`overall_inner_card_silk_gpt`) framing the confirmation copy and auto-save assurance.
  - `02_menu_settings` & `19_reset_progress`: subtle celadon-silk tint on active toggle `SettingsRowCardFrame_*` and cinnabar warning folio on armed `本地进度`, preserving all 13 native `SettingRowButton_*` contracts in `ui_guofeng_home_smoke_test.gd`.
- Wave 21 overall scripts, manifest & preview: `build/qa/art_candidates_wave21_20261201/gen_overall_wave21.py`, `build/qa/art_candidates_wave21_20261201/postprocess_overall_wave21.py`, `build/qa/art_candidates_wave21_20261201/processed/manifest_overall.json`, `build/qa/art_candidates_wave21_20261201/w21_overall_preview.jpg`
- Constraints upheld: Zero programmatic UI drawing (`ColorRect` / `StyleBoxFlat` / `Image.fill`), pure 2D untinted `assets/tiles/*.png`, zero trilinear/overdraw perf regression, high-contrast mode preserved, version locked at `1.0.180`.


## Wave 21 (`table-2`) — Pre-Composited Tabletop Bitmap Overdraw Reduction (1 offline-composited asset)

| Asset | Dimensions | Purpose | SHA-256 |
| --- | --- | --- | --- |
| `assets/illustrations/table_scholar_jade_composed_gpt.png` | `1672x941` RGB | Pure lossless offline PIL composite (`table_scholar_archive_composed` in `scripts/main_base.gd`, bound to `OfflineBattleBrightGPTTable` when `not high_contrast_enabled` with `TABLE_CINEMATIC_LIGHTING_SHADER` + `cinematic_lighting_shader=true`, skipping the 4 separate runtime overlay nodes while preserving `table_scholar_jade_gpt_20261015.png` for HC and keeping all 4 source PNGs intact) combining exactly 5 existing approved GPT bitmaps: `table_scholar_jade_gpt_20261015.png`, `table_felt_ambient_vignette_gpt.png` (`0.015,0.025,0.985,0.975`, `a=0.50`), `table_felt_brocade_aura_gpt.png` (`0.025,0.040,0.975,0.960`, tint `1.0,0.98,0.90`, `a=0.36`), `table_rim_inner_shadow_gpt.png` (`0.0155,0.0275,0.9845,0.9725`, `a=0.78`), and 9-sliced `table_corner_brass_inlay_gpt.png` (`margin=84`, `scale=0.62`, `draw_center=false`, `0.004,0.006,0.996,0.994`, tint `1.06,1.00,0.88`, `a=0.92`) | `19d533fbf60b6464b2e30b96530486d7d3447e9690e8b8992eab6d2975e0a7c0` |

- Wave 21 tabletop overdraw-reduction script & chrome cleanup:
  - Compositing script: `build/qa/art_candidates_wave21_20261201/compose_tabletop_wave21.py` (pure bitmap compositing only, zero programmatic painting).
  - `draw_battle_table_chrome` (`scripts/main_src/render.gd.part`): replaced the two invisible (`alpha=0.004` / `0.005`) 1.02×-screen depth textures (`OfflineTable3DFloorShadow`, `OfflineTable3DCastShadow`) with zero-overdraw `Control.new()` anchor nodes preserving exact names, `apply_rect`, `MOUSE_FILTER_IGNORE`, `table_chrome_render_signature`, and retention contracts.
- Constraints upheld: Zero programmatic UI drawing (`ColorRect` / `StyleBoxFlat` / `Image.fill`), pure 2D untinted `assets/tiles/*.png`, high-contrast mode preserved, version locked at `1.0.180`.
