# Wave 15 & Wave 16 Battle-Chrome, Tile Material & HUD Asset Provenance (2026-11-30)

All Wave 15 and Wave 16 visual assets were generated via `gpt-image-2` (`https://api.686888666.xyz/v1`) and post-processed (magenta chroma-key with despill, white/black luminance-to-alpha lighting/occlusion extraction, rounded tile silhouette masking, tight cropping, edge feathering, and mipmapped Godot import) from `build/qa/art_candidates_wave15_20261130/` and `build/qa/art_candidates_wave16_20261130/`.

## Wave 15 — Tile Materiality, Seat Plaques, Felt Lighting, Claim/HUD Buttons & Settlement Frame (14 assets)

| Asset | Dimensions | Purpose | SHA-256 |
| --- | --- | --- | --- |
| `assets/illustrations/tile_back_jade_ivory_gpt.png` | `400x560` RGBA | Global concealed mahjong tile back (imperial jade lacquer with gold hairline, ruyi corners, and warm ivory bone rim) for opponent hands and walls | `02aa32e831c4ce197bb21af57f182e5f671617659763044c42824624cc6928a5` |
| `assets/illustrations/tile_face_gloss_sheen_gpt.png` | `400x560` RGBA | Light-only porcelain glaze specular highlight overlay (`TileFaceGlossSheen`) over untinted 2D tile faces | `284778901ee0d8a62697232b230da4b27595cf0a791ec06783088fa7c90cbb6d` |
| `assets/illustrations/tile_face_inner_ao_gpt.png` | `400x560` RGBA | Shadow-only inner edge ambient occlusion map (`TileFaceInnerOcclusion`) giving tactile bevel depth over untinted 2D tile faces | `f33086709749f790b45b703317a52552e833fe40554b68db98050eff17a57841` |
| `assets/illustrations/tile_body_ivory_block_gpt.png` | `400x563` RGBA | Blank ivory bone tile block underlay (`OpponentHandIvoryBody_*` / `WallTileLowerStack`) giving concealed opponent backs and walls solid side-wall thickness on green felt | `5135fe19ba4728a189f1928be89d4f2019933316a40c0211a2b3f290055ce5e4` |
| `assets/illustrations/tile_lying_body_ivory_jade_gpt.png` | `400x565` RGBA | Ivory-over-jade lying tile body underlay giving river discard and meld tiles a visible ~19% side-wall thickness band | `186e1d2cd0f2bc0e1dbe5722187ef90e8d9c864b3d3906278ea6ef29c60c36ca` |
| `assets/illustrations/seat_plaque_jade_lacquer_gpt.png` | `960x320` RGBA | Nine-sliced dark jade-green silk-brocade lacquer seat plaque (`SeatPanel_N`) with beveled dark-rosewood & antique-gold ruyi rim | `b42256343b02401754802b24bb49449c52c002f7f528c85aec2151a6eaa17d6c` |
| `assets/illustrations/table_felt_ambient_vignette_gpt.png` | `1280x720` RGBA | Soft overhead lamp pool ambient shadow vignette (`BattleFeltAmbientVignette`) spanning the full table felt inside the wooden rim | `623e6649b0b22c1772dabee8a52e5e4e078ef74e72f061c646b28624e9e1344b` |
| `assets/illustrations/claim_btn_cinnabar_lacquer_gpt.png` | `512x259` RGBA | Nine-sliced cinnabar vermilion lacquer tablet with carved rim and gold ruyi corners for pending-claim 胡 action and win focus state | `d2b850aaf6e51232500f790ebd31b902082c8f6012fa67a2765647a7f89a715d` |
| `assets/illustrations/claim_btn_ochre_lacquer_gpt.png` | `512x265` RGBA | Nine-sliced burnt-ochre amber lacquer tablet with rosewood/gold bezel for pending-claim 杠 action (paired with ivory text) | `1b46d513dccb8a7ac5f09ce726573d92ce964c6c942995182ae9800495cacef9` |
| `assets/illustrations/claim_btn_jade_lacquer_gpt.png` | `512x248` RGBA | Nine-sliced imperial jade lacquer tablet with rosewood/gold bezel for pending-claim 碰, claim/HUD keyboard focus plate, and 牌桌记录「历史」button | `7527aed020c564dd9ee8db7e20d43fa29a13650615e3db4f6dd617cb7adb595e` |
| `assets/illustrations/claim_btn_celadon_lacquer_gpt.png` | `512x239` RGBA | Nine-sliced pale celadon porcelain-lacquer tablet with rosewood/gold bezel for pending-claim 吃 combinations (paired with dark-ink text) | `58c17eb003dd86fe9adc031b2ef45e666364bca32429d49c886fae6351aae77e` |
| `assets/illustrations/claim_btn_ink_slate_gpt.png` | `512x259` RGBA | Nine-sliced satin ink-slate stone tablet with rosewood/gold bezel for pending-claim 过 action | `6c8eb8d44300bdf595675ec0d14d2cad5009797b8f36336c3446c07d3b49784e` |
| `assets/illustrations/hud_btn_ivory_rosewood_gpt.png` | `512x247` RGBA | Nine-sliced warm ivory bone-porcelain tablet in carved dark-rosewood & gold bezel for top HUD 设置 / 返回 / 更多 buttons | `facc990ffaa141b342543825dde0d99ac96e6afc4101a725d7ef3e4566733354` |
| `assets/illustrations/settlement_frame_walnut_gold_gpt.png` | `336x187` RGBA | Hollow nine-sliced dark-walnut & antique-gold ruyi-corner frame (`RoundSummaryGoldFrame` and ended `ActionDockBrassFrame`) | `3ea4a5fd1c962195a8b58e96b4f0d646f6f0a3b47ceeadebcc5fa515610d1896` |

## Wave 16 — Center Compass, Carved Hand Tray & Xuan-Paper Top HUD (8 assets)

| Asset | Dimensions | Purpose | SHA-256 |
| --- | --- | --- | --- |
| `assets/illustrations/center_compass_jade_bronze_gpt.png` | `512x512` RGBA | Full-bleed veined imperial jade-green lacquer center compass plaque (`CenterBronzeInlay`) with carved walnut-rosewood/gilt-ruyi outer rim and warm-lit recessed circular bronze well | `bcd7f8abd4daafec49339d7c84a3d05d98ffde1c59b33c5d1b3fce6ea29da2c7` |
| `assets/illustrations/center_compass_dial_brass_gpt.png` | `512x512` RGBA | Transparent antique-brass octagonal/circular double compass dial ring (`CenterCompassBrassDial`) with radial tick marks and cardinal cloud accents framing the recessed well | `7a46538c166b29d88fe20db39745c5d6e5b9f22a3457f97d362bc506e6008e86` |
| `assets/illustrations/center_wind_active_seal_carved_gpt.png` | `256x256` RGBA | Carved 8-sided antique-gold octagonal medallion seal with recessed dark imperial-jade center (`CenterActiveWindRing_*`) highlighting the active seat wind | `cea389f92a2323f8ea8365d5e668c77193dfa452e82d134f84d321932b0d9907` |
| `assets/illustrations/hand_rail_carved_rosewood_gpt.png` | `1024x175` RGBA | Nine-sliced carved dark walnut-rosewood & antique-brass inlaid mahjong tile rack (`HandTrayWoodDeck`) with beveled top/bottom rails, brass corner brackets, and recessed interior | `b9adf61262fa1060efdd969ee9e39338420121f0678d613f4851f809d9f688e4` |
| `assets/illustrations/hand_rail_groove_carved_gpt.png` | `1024x128` RGBA | Horizontally feathered dark-velvet & walnut recessed tile-tray groove channel (`HandTrayRailGroove`) deepening the inner rack trough | `19e75e9c7ec3600996092c55388ef57e1f8d30972850aaf68a4f1ce302944d06` |
| `assets/illustrations/top_hud_scroll_header_gpt.png` | `1536x256` RGBA | Full-bleed warm Xuan-paper silk scroll header (`TopHudScrollBackdrop`) with airy Jiangnan ink-wash pavilion/bamboo margins, high-contrast ivory reading center, and slim top rosewood/gold trim | `85ee7f63528aab5589e22eb498d0b90ac2b79397c53b4e6ca38255709645ec55` |
| `assets/illustrations/top_hud_rosewood_moulding_gpt.png` | `1024x36` RGBA | Slim carved dark-rosewood & burnished antique-brass architectural bottom moulding bar (`TopHudBrassCornice`) with gilded ruyi finials | `07e3e219bef2d0f8518e7267b6851ecd1e22e0b50fb8225f1142dd57e53770a1` |
| `assets/illustrations/top_hud_phase_cartouche_gpt.png` | `288x49` RGBA | Nine-sliced warm ivory-celadon notched scroll cartouche (`TopHudPhaseSilkRibbon`) with dark-rosewood & double antique-gold hairline border framing the battle phase label | `5acb4dc8b8a92aa6817fe96457e49e7b3ea3855a79f728b3488815de6309baba` |

- Wave 15 manifests & contact sheets: `build/qa/art_candidates_wave15_20261130/processed/manifest.json`, `build/qa/art_candidates_wave15_20261130/table_processed_contact.jpg`, `build/qa/art_candidates_wave15_20261130/table_r3_contact.jpg`
- Wave 16 manifest & preview: `build/qa/art_candidates_wave16_20261130/processed/manifest.json`, `build/qa/art_candidates_wave16_20261130/w16_processed_preview.jpg`
- Constraints upheld: Zero programmatic UI drawing (`ColorRect` / `StyleBoxFlat` / `Image.fill`), pure 2D untinted `assets/tiles/*.png`, high-contrast mode preserves readable legacy surfaces, version locked at `1.0.180`.
