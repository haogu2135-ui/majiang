extends Control

const WallBackStrip := preload("res://scripts/ui/wall_back_strip.gd")
const BattleTableDepth := preload("res://scripts/ui/battle_table_depth.gd")
const Commercial3DStage := preload("res://scripts/ui/commercial_3d_stage.gd")
const TABLE_CINEMATIC_LIGHTING_SHADER := preload("res://shaders/table_cinematic_lighting.gdshader")
const DEFAULT_HOST := "127.0.0.1"
const DEFAULT_PORT := 23333
const ONLINE_NAME_MAX_LENGTH := 24
const ONLINE_HOST_MAX_LENGTH := 253
const ONLINE_ROOM_CODE_MAX_LENGTH := 32
const ONLINE_LOG_HISTORY_LIMIT := 14
const ONLINE_LOG_ENTRY_MAX_LENGTH := 240
const UI_MIN_TOUCH_TARGET := 44.0
const AUDIO_HEALTH_CHECK_INTERVAL_MSEC := 5000
const GPT_PLATE_ATLAS_CACHE_LIMIT := 64
const GPT_CENTER_CROP_CACHE_LIMIT := 64
const ONLINE_CHAT_COOLDOWN_MSEC := 650
const ONLINE_CHAT_PENDING_REQUEST_LIMIT := 16
const ONLINE_VOICE_PACKET_MAX_BYTES := 16384
const ONLINE_VOICE_MIN_SAMPLE_RATE := 8000
const ONLINE_VOICE_MAX_SAMPLE_RATE := 48000
const ONLINE_REMOTE_VOICE_PLAYER_LIMIT := 4
const ONLINE_SEEN_EVENT_LIMIT := 128
const ONLINE_PROTOCOL_VERSION := 1
const CHAT_MESSAGE_MAX_LENGTH := 64
const CHAT_QUICK_MESSAGES := ["准备好了", "收到", "过牌"]
const GAME_KEYBOARD_REPEAT_GUARD_MSEC := 90
const ONLINE_SLOW_NOTICE_MSEC := 1800
const PENDING_CLAIM_TIMEOUT_MSEC := 12000
const ONLINE_ACTION_TIMEOUT_MSEC := 12000
const ONLINE_TCP_READ_CHUNK_BYTES := 64 * 1024
const ONLINE_MESSAGE_MAX_BYTES := 256 * 1024
const ONLINE_MAX_FRAMES_PER_POLL := 8
const ONLINE_MALFORMED_NOTICE_INTERVAL_MSEC := 1500
const ONLINE_PLAYER_INDEX_TOKEN_KEY := "_online_player_index_token"
const ONLINE_MESSAGE_TEXT_KEYS := ["message", "text", "detail", "reason", "error"]
const ONLINE_LOG_TEXT_KEYS := ["text", "message", "content"]
const ONLINE_TILE_VALUE_KEYS := ["tile", "code", "id"]
const ONLINE_ROOM_CODE_KEYS := ["roomCode", "room_code", "code"]
const ONLINE_SEAT_KEYS := ["seat", "index", "position"]
const ONLINE_NAME_KEYS := ["name", "nickname", "userName"]
const ONLINE_HAND_KEYS := ["hand", "tiles"]
const ONLINE_DISCARD_KEYS := ["discards", "discarded", "river"]
const ONLINE_MELD_KEYS := ["melds", "openMelds", "sets"]
const ONLINE_CLAIM_KEYS := ["options", "claims", "actions"]
const ONLINE_PHASE_KEYS := ["phase", "state", "status"]
const ONLINE_MESSAGE_KIND_KEYS := ["type", "event", "kind", "messageType"]
const ONLINE_ACTION_TYPE_KEYS := {"createRoom": true, "joinRoom": true, "startGame": true, "discard": true, "claim": true, "chat": true, "voiceState": true, "voiceMessage": true}
const ONLINE_CLAIM_ACTION_KEYS := {"chi": true, "peng": true, "gang": true, "hu": true, "pass": true}
const TILE_CODE_NORMALIZATION_CACHE_LIMIT := 128
const TILE_SEMANTIC_CACHE_LIMIT := 128
const ONLINE_NORMALIZATION_CACHE_LIMIT := 96
const RUNTIME_DELAY_TIMER_POOL_LIMIT := 8
const ONE_SHOT_SFX_POOL_LIMIT := 8
const TELEMETRY_SAVE_DEBOUNCE_MSEC := 750
const APP_VERSION := "1.0.180-godot"
const UPDATE_APPROVED_TARGET_VERSION := APP_VERSION
const UPDATE_MANIFEST_URL := "http://127.0.0.1:18081/YunzhuoMahjongGodot-update.json"
const UPDATE_URL := "http://127.0.0.1:18081/YunzhuoMahjongGodot-v1.0.180-godot.apk"
const UPDATE_FILE_PATH := "user://updates/YunzhuoMahjongGodot-v1.0.180-godot.apk"
const SETTINGS_PATH := "user://settings.cfg"
const PROGRESS_PATH := "user://offline_progress.cfg"
const OFFLINE_PROGRESS_SCHEMA_VERSION := 2
const OFFLINE_PROGRESS_AUTOSAVE_INTERVAL_MSEC := 1500
const OFFLINE_PROGRESS_MAX_BYTES := 512 * 1024
const STATS_PATH := "user://game_stats.cfg"
const HISTORY_PATH := "user://round_history.cfg"
const REPLAY_ARCHIVE_PATH := "user://replay_archive.cfg"
const REPLAY_ARCHIVE_SCHEMA_VERSION := 1
const REPLAY_ARCHIVE_LIMIT := 60
const TUTORIAL_PATH := "user://tutorial.cfg"
const TUTORIAL_SCHEMA_VERSION := 2
const TUTORIAL_STEP_NEW := 0
const TUTORIAL_STEP_DISCARD := 1
const TUTORIAL_STEP_RESPONSE := 2
const TUTORIAL_STEP_CLAIM := 3
const TUTORIAL_STEP_WIN := 4
const TUTORIAL_STEP_COMPLETE := -1
const TUTORIAL_STEP_SKIPPED := -2
const ACHIEVEMENTS_PATH := "user://achievements.cfg"
const LOGIN_PATH := "user://login.cfg"
const TELEMETRY_PATH := "user://telemetry.cfg"
const TELEMETRY_SCHEMA_VERSION := 1
const TELEMETRY_OUTBOX_LIMIT := 128
const TELEMETRY_EVENT_MAX_BYTES := 1024
const TELEMETRY_UPLOAD_URL := ""
const TELEMETRY_ALLOWED_EVENT_NAMES := [
	"app_started",
	"consent_granted",
	"consent_revoked",
	"round_started",
	"round_completed",
	"round_abandoned",
	"replay_imported",
	"replay_exported",
	"online_connection",
	"online_disconnection",
]
const AUDIO_DEFAULTS_VERSION := "1.0.159-godot"
const BGM_STREAM_PATH := "res://assets/audio/mobile/bgm_guofeng2.mp3"
const UI_CJK_FONT_PATH := "res://assets/fonts/DroidSansFallbackFull.ttf"
const UI_HEADING_FONT_PATH := "res://assets/fonts/NotoSerifSC-Display.ttf"
const ANIMATION_ASSET_PATHS := {
	"coin_spin": "res://assets/animations/coin_spin.json",
	"victory_sparkle": "res://assets/animations/victory_sparkle.json",
	"claim_response_orbit": "res://assets/animations/claim_response_orbit.json",
	"discard_ink_splash": "res://assets/animations/discard_ink_splash.json",
	"tile_draw_fly": "res://assets/animations/tile_draw_fly.json",
	"tile_discard_fly": "res://assets/animations/tile_discard_fly.json",
	"kong_reveal_burst": "res://assets/animations/kong_reveal_burst.json",
}
const ILLUSTRATION_ASSET_PATHS := {}
const GPT_ILLUSTRATION_ASSET_PATHS := {
	# Preserve the previous authored assets in the registry for archive/provenance checks.
	"menu_ink_ornate_archive": "res://assets/illustrations/menu_jade_ink_gpt_20261015.png",
	"table_scholar_archive": "res://assets/illustrations/table_scholar_jade_gpt_20261015.png",
	"table_scholar_archive_composed": "res://assets/illustrations/table_scholar_jade_composed_gpt.png",
	"quiet_gold_accent": "res://assets/illustrations/gold_paper_gpt_20261109.png",
	"menu_guofeng_moonlit": "res://assets/illustrations/menu_jiangnan_ink_gpt_20261023.png",
	"menu_entry_offline_gpt": "res://assets/illustrations/menu_offline_jiangnan_20261023.png",
	"achievement_medallions_20261112": "res://assets/illustrations/achievement_medallions_gpt_20261112.png",
	"battle_ink_plaque_20261112": "res://assets/illustrations/battle_ink_plaque_gpt_20261112.png",
	"menu_ink_primary": "res://assets/illustrations/reading_ink_quiet_gpt_20261109.png",
	"menu_entry_online_gpt": "res://assets/illustrations/menu_entry_online_gpt_20261021.png",
	"menu_entry_shop_gpt": "res://assets/illustrations/menu_entry_shop_gpt_20261021.png",
	"menu_hero_gpt_backdrop": "res://assets/illustrations/menu_hero_gpt_backdrop.png",
	"menu_hero_gpt_backdrop_warm": "res://assets/illustrations/menu_hero_gpt_backdrop_warm_v390.png",
	"menu_lobby_gpt_scene": "res://assets/illustrations/menu_lobby_gpt_scene.png",
	"menu_lobby_ui_overlay": "res://assets/illustrations/menu_lobby_ui_overlay.png",
	"menu_primary_3d_stage_overlay": "res://assets/illustrations/menu_primary_3d_stage_overlay.png",
	"menu_primary_3d_stage_overlay_warm": "res://assets/illustrations/menu_primary_3d_stage_overlay_warm_v390.png",
	"menu_primary_3d_stage_overlay_bright": "res://assets/illustrations/menu_primary_3d_stage_overlay_bright_gpt_r185.png",
	"menu_card_readable_gpt": "res://assets/illustrations/menu_card_readable_gpt_20261006.png",
	"menu_nav_rules_jiangnan_gpt": "res://assets/illustrations/menu_nav_rules_jiangnan_20261025.tres",
	"menu_nav_stats_jiangnan_gpt": "res://assets/illustrations/menu_nav_stats_jiangnan_20261025.tres",
	"menu_nav_achievements_jiangnan_gpt": "res://assets/illustrations/menu_nav_achievements_jiangnan_20261025.tres",
	"menu_nav_daily_login_jiangnan_gpt": "res://assets/illustrations/menu_nav_daily_login_jiangnan_20261025.tres",
	"menu_nav_replay_jiangnan_gpt": "res://assets/illustrations/menu_nav_replay_jiangnan_20261025.tres",
	"button_face_jiangnan_gpt": "res://assets/illustrations/menu_nav_button_face_jiangnan_20261025.tres",
	"button_face_danger_cinnabar_gpt": "res://assets/illustrations/button_face_danger_cinnabar_gpt.png",
	"button_face_jiangnan_active_gpt": "res://assets/illustrations/button_face_jiangnan_active_gpt.png",
	"guofeng_card_frame_gpt": "res://assets/illustrations/guofeng_card_frame_gpt.png",
	"input_field_paper_normal_gpt": "res://assets/illustrations/input_field_paper_normal_gpt.png",
	"input_field_paper_focus_gpt": "res://assets/illustrations/input_field_paper_focus_gpt.png",
	"table_tile_back_celadon_gpt": "res://assets/illustrations/table_tile_back_celadon_gpt.png",
	"toast_scroll_banner_gpt": "res://assets/illustrations/toast_scroll_banner_gpt.png",
	"focus_ring_gold_gpt": "res://assets/illustrations/focus_ring_gold_gpt.png",
	"icon_coin_bronze_gpt": "res://assets/illustrations/icon_coin_bronze_gpt.png",
	"icon_jade_token_gpt": "res://assets/illustrations/icon_jade_token_gpt.png",
	"icon_mic_ink_gpt": "res://assets/illustrations/icon_mic_ink_gpt.png",
	"icon_dock_rules_gpt": "res://assets/illustrations/icon_dock_rules_gpt.png",
	"icon_dock_stats_gpt": "res://assets/illustrations/icon_dock_stats_gpt.png",
	"icon_dock_achievements_gpt": "res://assets/illustrations/icon_dock_achievements_gpt.png",
	"icon_dock_daily_gpt": "res://assets/illustrations/icon_dock_daily_gpt.png",
	"icon_dock_replay_gpt": "res://assets/illustrations/icon_dock_replay_gpt.png",
	"table_compass_plate_gpt": "res://assets/illustrations/table_compass_plate_gpt.png",
	"hand_rail_rosewood_gpt": "res://assets/illustrations/hand_rail_rosewood_gpt.png",
	"table_log_dark_jade_gpt": "res://assets/illustrations/table_log_dark_jade_gpt.png",
	"seal_cinnabar_cap_gpt": "res://assets/illustrations/seal_cinnabar_cap_gpt.png",
	"seal_cinnabar_done_gpt": "res://assets/illustrations/seal_cinnabar_done_gpt.png",
	"seal_cinnabar_claimed_gpt": "res://assets/illustrations/seal_cinnabar_claimed_gpt.png",
	"seal_cinnabar_dealer_gpt": "res://assets/illustrations/dealer_seal_cinnabar_carved_gpt.png",
	"menu_hero_frame_gold_gpt": "res://assets/illustrations/menu_hero_frame_gold_gpt.png",
	"empty_parlor_ink_gpt": "res://assets/illustrations/empty_parlor_ink_gpt.png",
	"empty_scroll_ink_gpt": "res://assets/illustrations/empty_scroll_ink_gpt.png",
	"menu_hero_play_vignette_gpt": "res://assets/illustrations/menu_hero_play_vignette_gpt.png",
	"ui_meter_guofeng_rail_gpt": "res://assets/illustrations/ui_meter_guofeng_rail_gpt.png",
	"ui_meter_guofeng_fill_jade_gpt": "res://assets/illustrations/ui_meter_guofeng_fill_jade_gpt.png",
	"ui_scrollbar_guofeng_thumb_gpt": "res://assets/illustrations/ui_scrollbar_guofeng_thumb_gpt.png",
	"daily_milestone_gold_frame_gpt": "res://assets/illustrations/daily_milestone_gold_frame_gpt.png",
	"chat_bubble_guofeng_gpt": "res://assets/illustrations/chat_bubble_guofeng_gpt.png",
	"yaku_chip_plaque_gpt": "res://assets/illustrations/yaku_chip_plaque_gpt.png",
	"battle_dock_lacquer_gpt": "res://assets/illustrations/battle_dock_lacquer_gpt.png",
	"tile_jade_body_bevel_gpt": "res://assets/illustrations/tile_jade_body_bevel_gpt.png",
	"tile_porcelain_glaze_rim_gpt": "res://assets/illustrations/tile_porcelain_glaze_rim_gpt.png",
	"tile_soft_shadow_gpt": "res://assets/illustrations/tile_soft_shadow_gpt.png",
	"ui_soft_elevation_shadow_gpt": "res://assets/illustrations/ui_soft_elevation_shadow_gpt.png",
	"tile_standing_jade_shell_gpt": "res://assets/illustrations/tile_standing_jade_shell_gpt.png",
	"tile_lying_jade_block_gpt": "res://assets/illustrations/tile_lying_jade_block_gpt.png",
	"seat_plaque_carved_frame_gpt": "res://assets/illustrations/seat_plaque_carved_frame_gpt.png",
	"battle_river_inlay_mat_gpt": "res://assets/illustrations/battle_river_inlay_mat_gpt.png",
	"tile_specular_glaze_gpt": "res://assets/illustrations/tile_specular_glaze_gpt.png",
	"tile_select_gold_aura_gpt": "res://assets/illustrations/tile_select_gold_aura_gpt.png",
	"center_compass_dial_ring_gpt": "res://assets/illustrations/center_compass_dial_ring_gpt.png",
	"top_hud_phase_ribbon_gpt": "res://assets/illustrations/top_hud_phase_ribbon_gpt.png",
	"table_corner_brass_inlay_gpt": "res://assets/illustrations/table_corner_brass_inlay_gpt.png",
	"hand_rail_groove_shadow_gpt": "res://assets/illustrations/hand_rail_groove_shadow_gpt.png",
	"center_table_felt_medallion_gpt": "res://assets/illustrations/center_table_felt_medallion_gpt.png",
	"modal_header_divider_gold_gpt": "res://assets/illustrations/modal_header_divider_gold_gpt.png",
	"tile_studio_rim_sheen_gpt": "res://assets/illustrations/tile_studio_rim_sheen_gpt.png",
	"action_dock_brass_frame_gpt": "res://assets/illustrations/action_dock_brass_frame_gpt.png",
	"settlement_win_tile_frame_gpt": "res://assets/illustrations/settlement_win_tile_frame_gpt.png",
	"tile_lying_bevel_glaze_gpt": "res://assets/illustrations/tile_lying_bevel_glaze_gpt.png",
	"top_hud_brass_trim_gpt": "res://assets/illustrations/top_hud_brass_trim_gpt.png",
	"menu_title_ornament_rule_gpt": "res://assets/illustrations/menu_title_ornament_rule_gpt.png",
	"tile_lifted_cast_shadow_gpt": "res://assets/illustrations/tile_lifted_cast_shadow_gpt.png",
	"seat_active_gold_crest_gpt": "res://assets/illustrations/seat_active_gold_crest_gpt.png",
	"center_wind_active_seal_gpt": "res://assets/illustrations/center_wind_active_seal_gpt.png",
	"tile_hand_bottom_occlusion_gpt": "res://assets/illustrations/tile_hand_bottom_occlusion_gpt.png",
	"tile_back_jade_ivory_gpt": "res://assets/illustrations/tile_back_jade_ivory_gpt.png",
	"tile_face_gloss_sheen_gpt": "res://assets/illustrations/tile_face_gloss_sheen_gpt.png",
	"tile_face_inner_ao_gpt": "res://assets/illustrations/tile_face_inner_ao_gpt.png",
	"tile_body_ivory_block_gpt": "res://assets/illustrations/tile_body_ivory_block_gpt.png",
	"tile_lying_body_ivory_jade_gpt": "res://assets/illustrations/tile_lying_body_ivory_jade_gpt.png",
	"tile_standing_jade_shell_v2_gpt": "res://assets/illustrations/tile_standing_jade_shell_v2_gpt.png",
	"tile_lying_felt_shadow_gpt": "res://assets/illustrations/tile_lying_felt_shadow_gpt.png",
	"tile_lifted_cast_shadow_v2_gpt": "res://assets/illustrations/tile_lifted_cast_shadow_v2_gpt.png",
	"tile_select_aura_v2_gpt": "res://assets/illustrations/tile_select_aura_v2_gpt.png",
	"tile_status_jewel_bar_gpt": "res://assets/illustrations/tile_status_jewel_bar_gpt.png",
	"tile_wall_double_stack_gpt": "res://assets/illustrations/tile_wall_double_stack_gpt.png",
	"tile_concealed_seam_ao_gpt": "res://assets/illustrations/tile_concealed_seam_ao_gpt.png",
	"tile_hand_face_micro_sculpt_gpt": "res://assets/illustrations/tile_hand_face_micro_sculpt_gpt.png",
	"tile_meld_side_body_gpt": "res://assets/illustrations/tile_meld_side_body_gpt.png",
	"tile_meld_side_shadow_gpt": "res://assets/illustrations/tile_meld_side_shadow_gpt.png",
	"tile_wall_continuous_shadow_gpt": "res://assets/illustrations/tile_wall_continuous_shadow_gpt.png",
	"tile_last_discard_liuli_halo_gpt": "res://assets/illustrations/tile_last_discard_liuli_halo_gpt.png",
	"tile_hand_jade_glaze_gpt": "res://assets/illustrations/tile_hand_jade_glaze_gpt.png",
	"tile_paper_contact_shadow_gpt": "res://assets/illustrations/tile_paper_contact_shadow_gpt.png",
	"tile_lying_bottom_lip_crease_gpt": "res://assets/illustrations/tile_lying_bottom_lip_crease_gpt.png",
	"tile_opp_top_jade_sheen_gpt": "res://assets/illustrations/tile_opp_top_jade_sheen_gpt.png",
	"tile_lifted_groove_void_gpt": "res://assets/illustrations/tile_lifted_groove_void_gpt.png",
	"tile_hand_porcelain_bevel_gpt": "res://assets/illustrations/tile_hand_porcelain_bevel_gpt.png",
	"tile_lying_porcelain_sheen_gpt": "res://assets/illustrations/tile_lying_porcelain_sheen_gpt.png",
	"tile_meld_joint_ao_gpt": "res://assets/illustrations/tile_meld_joint_ao_gpt.png",
	"tile_lying_porcelain_domed_v2_gpt": "res://assets/illustrations/tile_lying_porcelain_domed_v2_gpt.png",
	"tile_hand_micro_sculpt_v2_gpt": "res://assets/illustrations/tile_hand_micro_sculpt_v2_gpt.png",
	"tile_hand_porcelain_bevel_v2_gpt": "res://assets/illustrations/tile_hand_porcelain_bevel_v2_gpt.png",
	"tile_lying_body_ivory_jade_v2_gpt": "res://assets/illustrations/tile_lying_body_ivory_jade_v2_gpt.png",
	"tile_meld_side_body_v2_gpt": "res://assets/illustrations/tile_meld_side_body_v2_gpt.png",
	"tile_hand_bottom_occlusion_v2_gpt": "res://assets/illustrations/tile_hand_bottom_occlusion_v2_gpt.png",
	"tile_back_jade_ivory_v2_gpt": "res://assets/illustrations/tile_back_jade_ivory_v2_gpt.png",
	"tile_wall_double_stack_v2_gpt": "res://assets/illustrations/tile_wall_double_stack_v2_gpt.png",
	"tile_standing_jade_shell_v3_gpt": "res://assets/illustrations/tile_standing_jade_shell_v3_gpt.png",
	"tile_hand_porcelain_bevel_v3_gpt": "res://assets/illustrations/tile_hand_porcelain_bevel_v3_gpt.png",
	"seat_plaque_jade_lacquer_gpt": "res://assets/illustrations/seat_plaque_jade_lacquer_gpt.png",
	"table_felt_ambient_vignette_gpt": "res://assets/illustrations/table_felt_ambient_vignette_gpt.png",
	"claim_btn_cinnabar_lacquer_gpt": "res://assets/illustrations/claim_btn_cinnabar_lacquer_gpt.png",
	"claim_btn_ochre_lacquer_gpt": "res://assets/illustrations/claim_btn_ochre_lacquer_gpt.png",
	"claim_btn_jade_lacquer_gpt": "res://assets/illustrations/claim_btn_jade_lacquer_gpt.png",
	"claim_btn_celadon_lacquer_gpt": "res://assets/illustrations/claim_btn_celadon_lacquer_gpt.png",
	"claim_btn_ink_slate_gpt": "res://assets/illustrations/claim_btn_ink_slate_gpt.png",
	"hud_btn_ivory_rosewood_gpt": "res://assets/illustrations/hud_btn_ivory_rosewood_gpt.png",
	"settlement_frame_walnut_gold_gpt": "res://assets/illustrations/settlement_frame_walnut_gold_gpt.png",
	"center_compass_jade_bronze_gpt": "res://assets/illustrations/center_compass_jade_bronze_gpt.png",
	"center_compass_dial_brass_gpt": "res://assets/illustrations/center_compass_dial_brass_gpt.png",
	"center_wind_active_seal_carved_gpt": "res://assets/illustrations/center_wind_active_seal_carved_gpt.png",
	"hand_rail_carved_rosewood_gpt": "res://assets/illustrations/hand_rail_carved_rosewood_gpt.png",
	"hand_rail_groove_carved_gpt": "res://assets/illustrations/hand_rail_groove_carved_gpt.png",
	"top_hud_scroll_header_gpt": "res://assets/illustrations/top_hud_scroll_header_gpt.png",
	"top_hud_rosewood_moulding_gpt": "res://assets/illustrations/top_hud_rosewood_moulding_gpt.png",
	"top_hud_phase_cartouche_gpt": "res://assets/illustrations/top_hud_phase_cartouche_gpt.png",
	"card_frame_rosewood_gold_gpt": "res://assets/illustrations/card_frame_rosewood_gold_gpt.png",
	"battle_dock_carved_lacquer_gpt": "res://assets/illustrations/battle_dock_carved_lacquer_gpt.png",
	"battle_dock_carved_lacquer_v2_gpt": "res://assets/illustrations/battle_dock_carved_lacquer_v2_gpt.png",
	"mini_jade_plaque_btn_gpt": "res://assets/illustrations/mini_jade_plaque_btn_gpt.png",
	"battle_river_inlay_mat_w17_gpt": "res://assets/illustrations/battle_river_inlay_mat_w17_gpt.png",
	"overall_page_frame_walnut_gold_gpt": "res://assets/illustrations/overall_page_frame_walnut_gold_gpt.png",
	"overall_page_header_scroll_gpt": "res://assets/illustrations/overall_page_header_scroll_gpt.png",
	"overall_toast_scroll_plaque_gpt": "res://assets/illustrations/overall_toast_scroll_plaque_gpt.png",
	"overall_menu_footer_rosewood_gpt": "res://assets/illustrations/overall_menu_footer_rosewood_gpt.png",
	"overall_inner_card_silk_gpt": "res://assets/illustrations/overall_inner_card_silk_gpt.png",
	"overall_featured_card_jade_gpt": "res://assets/illustrations/overall_featured_card_jade_gpt.png",
	"overall_section_rule_gold_gpt": "res://assets/illustrations/overall_section_rule_gold_gpt.png",
	"overall_input_field_rosewood_gpt": "res://assets/illustrations/overall_input_field_rosewood_gpt.png",
	"overall_input_parchment_well_gpt": "res://assets/illustrations/overall_input_parchment_well_gpt.png",
	"overall_chat_bubble_silk_gpt": "res://assets/illustrations/overall_chat_bubble_silk_gpt.png",
	"overall_loading_medallion_tray_gpt": "res://assets/illustrations/overall_loading_medallion_tray_gpt.png",
	"overall_meter_bronze_rail_gpt": "res://assets/illustrations/overall_meter_bronze_rail_gpt.png",
	"overall_meter_jade_fill_gpt": "res://assets/illustrations/overall_meter_jade_fill_gpt.png",
	"overall_scrollbar_jade_thumb_gpt": "res://assets/illustrations/overall_scrollbar_jade_thumb_gpt.png",
	"overall_medallion_pedestal_gpt": "res://assets/illustrations/overall_medallion_pedestal_gpt.png",
	"overall_warning_card_cinnabar_gpt": "res://assets/illustrations/overall_warning_card_cinnabar_gpt.png",
	"overall_currency_jade_pill_gpt": "res://assets/illustrations/overall_currency_jade_pill_gpt.png",
	"overall_daily_day7_gold_card_gpt": "res://assets/illustrations/overall_daily_day7_gold_card_gpt.png",
	"overall_scrollbar_bronze_track_gpt": "res://assets/illustrations/overall_scrollbar_bronze_track_gpt.png",
	"overall_focus_ring_carved_gpt": "res://assets/illustrations/overall_focus_ring_carved_gpt.png",
	"overall_loading_tile_tray_gpt": "res://assets/illustrations/overall_loading_tile_tray_gpt.png",
	"overall_daily_reward_altar_gpt": "res://assets/illustrations/overall_daily_reward_altar_gpt.png",
	"seat_active_jade_gold_glow_gpt": "res://assets/illustrations/seat_active_jade_gold_glow_gpt.png",
	"hand_prompt_jade_ribbon_gpt": "res://assets/illustrations/hand_prompt_jade_ribbon_gpt.png",
	"meld_inlay_feathered_mat_gpt": "res://assets/illustrations/meld_inlay_feathered_mat_gpt.png",
	"dealer_seal_cinnabar_carved_gpt": "res://assets/illustrations/dealer_seal_cinnabar_carved_gpt.png",
	"top_hud_vertical_divider_gpt": "res://assets/illustrations/top_hud_vertical_divider_gpt.png",
	"table_felt_brocade_aura_gpt": "res://assets/illustrations/table_felt_brocade_aura_gpt.png",
	"table_rim_inner_shadow_gpt": "res://assets/illustrations/table_rim_inner_shadow_gpt.png",
	"yaku_chip_carved_jade_gpt": "res://assets/illustrations/yaku_chip_carved_jade_gpt.png",
	"yaku_chip_carved_jade_v2_gpt": "res://assets/illustrations/yaku_chip_carved_jade_v2_gpt.png",
	"center_compass_well_medallion_gpt": "res://assets/illustrations/center_compass_well_medallion_gpt.png",
	"settlement_header_scroll_crest_gpt": "res://assets/illustrations/settlement_header_scroll_crest_gpt.png",
	"settlement_victory_crest_banner_gpt": "res://assets/illustrations/settlement_victory_crest_banner_gpt.png",
	"claim_timer_cinnabar_fill_gpt": "res://assets/illustrations/claim_timer_cinnabar_fill_gpt.png",
	"battle_action_call_seal_gpt": "res://assets/illustrations/battle_action_call_seal_gpt.png",
	"table_battle_alert_plaque_gpt": "res://assets/illustrations/table_battle_alert_plaque_gpt.png",
	"river_last_discard_ring_gpt": "res://assets/illustrations/river_last_discard_ring_gpt.png",
	"ui_progress_guofeng_jade_gold_gpt": "res://assets/illustrations/ui_progress_guofeng_jade_gold_gpt.png",
	"fx_call_peng_rgba_gpt": "res://assets/illustrations/fx_call_peng_rgba_gpt.png",
	"fx_call_hu_rgba_gpt": "res://assets/illustrations/fx_call_hu_rgba_gpt.png",
	"fx_call_zimo_rgba_gpt": "res://assets/illustrations/fx_call_zimo_rgba_gpt.png",
	"settlement_crest_ron_gpt": "res://assets/illustrations/settlement_crest_ron_gpt.png",
	"settlement_crest_zimo_gpt": "res://assets/illustrations/settlement_crest_zimo_gpt.png",
	"settlement_crest_draw_gpt": "res://assets/illustrations/settlement_crest_draw_gpt.png",
	"loading_emblem_halo_gpt": "res://assets/illustrations/loading_emblem_halo_gpt.png",
	"loading_scene_gpt_backdrop": "res://assets/illustrations/loading_scene_gpt_backdrop.png",
	"daily_login_gpt_calendar": "res://assets/illustrations/daily_login_gpt_calendar.png",
	"daily_login_gpt_calendar_warm": "res://assets/illustrations/daily_login_gpt_calendar_warm_v392.png",
	"shop_gpt_vault": "res://assets/illustrations/shop_gpt_vault.png",
	"shop_gpt_vault_warm": "res://assets/illustrations/shop_gpt_vault_warm_v392.png",
	"claim_response_trail": "res://assets/illustrations/claim_response_trail.png",
	"discard_splash_wash": "res://assets/illustrations/discard_splash_wash.png",
	"win_result_stage": "res://assets/illustrations/win_result_stage.png",
	"round_summary_score_flow_bus": "res://assets/illustrations/round_summary_score_flow_bus.png",
	"rules_gpt_scroll": "res://assets/illustrations/rules_gpt_scroll.png",
	"rules_gpt_scroll_warm": "res://assets/illustrations/rules_gpt_scroll_warm_v391.png",
	"stats_gpt_dashboard": "res://assets/illustrations/stats_gpt_dashboard.png",
	"stats_gpt_dashboard_warm": "res://assets/illustrations/stats_gpt_dashboard_warm_v392.png",
	"achievement_gpt_gallery": "res://assets/illustrations/achievement_gpt_gallery.png",
	"achievement_gpt_gallery_warm": "res://assets/illustrations/achievement_gpt_gallery_warm_v391.png",
	"online_gpt_lobby": "res://assets/illustrations/online_gpt_lobby_sub2api_gpt2_20260814.png",
	"online_lobby_panel_frame": "res://assets/illustrations/online_lobby_panel_frame_warm_v392.png",
	"online_lobby_group_plate": "res://assets/illustrations/online_lobby_group_plate_v1.png",
	"settings_gpt_panel": "res://assets/illustrations/settings_gpt_panel.png",
	"settings_gpt_panel_v2": "res://assets/illustrations/settings_gpt_panel_v2_sub2api_gpt2_20260814.png",
	"settings_gpt_panel_warm": "res://assets/illustrations/settings_gpt_panel_warm_v391.png",
	"settings_readable_gpt": "res://assets/illustrations/settings_readable_gpt_20261006.png",
	"battle_hud_jiangnan_gpt": "res://assets/illustrations/battle_hud_jiangnan_crop_20261023.tres",
	"battle_actions_jiangnan_gpt": "res://assets/illustrations/battle_actions_jiangnan_20261023.png",
	"hand_tray_jiangnan_gpt": "res://assets/illustrations/hand_tray_jiangnan_20261023.png",
	"table_gpt_backdrop": "res://assets/illustrations/table_gpt_backdrop_v4.png",
	"table_gpt_backdrop_bright": "res://assets/illustrations/table_jade_quiet_gpt_20261109.png",
	"gpt_jade_felt": "res://assets/table/table_felt_3d_gpt.png",
	"table_gpt_backdrop_warm": "res://assets/illustrations/table_gpt_backdrop_warm_v391.png",
	"offline_table_3d_overlay": "res://assets/illustrations/offline_table_3d_overlay.png",
	"hand_gpt_tray": "res://assets/illustrations/hand_gpt_tray_v4.png",
	"hand_gpt_tray_bright": "res://assets/illustrations/hand_gpt_tray_bright_r432.png",
	"hand_completion_gpt_bus": "res://assets/illustrations/hand_completion_gpt_bus.png",
	"action_gpt_dock": "res://assets/illustrations/action_gpt_dock_v6.png",
	"action_gpt_dock_banner_r433": "res://assets/illustrations/action_gpt_dock_banner_r433.png",
	"action_gpt_dock_banner_r436": "res://assets/illustrations/action_gpt_dock_banner_r436.png",
	"action_gpt_dock_banner_bright": "res://assets/illustrations/action_gpt_dock_banner_bright_gpt_r185.png",
	"action_gpt_dock_bright": "res://assets/illustrations/action_gpt_dock_v7.png",
	"action_gpt_dock_bright_legacy": "res://assets/illustrations/action_gpt_dock_bright_r431.png",
	"action_gpt_dock_warm": "res://assets/illustrations/action_gpt_dock_warm_v391.png",
	"pending_claim_action_dock": "res://assets/illustrations/action_gpt_dock_v6.png",
	"pending_claim_status_strip": "res://assets/illustrations/pending_claim_status_strip.png",
	"wall_live_feedback_kit": "res://assets/illustrations/wall_live_feedback_kit.png",
	"action_button_panel": "res://assets/illustrations/action_button_panel.png",
	"intent_panel_plate": "res://assets/illustrations/intent_panel_plate.png",
	"rules_guide_panel": "res://assets/illustrations/rules_guide_panel.png",
	"rules_reading_progress_panel": "res://assets/illustrations/rules_reading_progress_panel.png",
	"action_dock_track_panel": "res://assets/illustrations/action_dock_track_panel.png",
	"settings_overview_panel": "res://assets/illustrations/settings_overview_panel.png",
	"settings_section_signal_panel": "res://assets/illustrations/settings_section_signal_panel.png",
	"shop_currency_meter_panel": "res://assets/illustrations/shop_currency_meter_panel.png",
	"table_log_gpt_scroll": "res://assets/illustrations/table_log_gpt_scroll.png",
	"advisor_gpt_panel": "res://assets/illustrations/advisor_gpt_panel.png",
	"top_hud_gpt_banner": "res://assets/illustrations/top_hud_gpt_banner_r434.png",
	"top_hud_gpt_banner_warm": "res://assets/illustrations/top_hud_gpt_banner_warm_v392.png",
	"top_hud_gpt_banner_v5": "res://assets/illustrations/top_hud_gpt_banner_v5.png",
	"seat_gpt_brocade": "res://assets/illustrations/seat_gpt_brocade_v4.png",
	"seat_gpt_brocade_bright": "res://assets/illustrations/seat_gpt_brocade_v8.png",
	"seat_gpt_brocade_light": "res://assets/illustrations/seat_gpt_brocade_v7.png",
	"seat_gpt_plaque_warm": "res://assets/illustrations/seat_gpt_plaque_warm_r429.png",
	"exit_gpt_confirm": "res://assets/illustrations/exit_gpt_confirm.png",
	"exit_gpt_confirm_warm": "res://assets/illustrations/exit_gpt_confirm_warm_v392.png",
	"chat_gpt_panel": "res://assets/illustrations/chat_gpt_panel.png",
	"update_gpt_dialog": "res://assets/illustrations/update_gpt_dialog.png",
	"diagnostic_gpt_panel": "res://assets/illustrations/diagnostic_gpt_panel.png",
	"toast_gpt_banner": "res://assets/illustrations/toast_gpt_banner.png",
	"ui_title_backplate": "res://assets/illustrations/ui_title_backplate.png",
	"ui_soft_flash": "res://assets/illustrations/ui_soft_flash.png",
	"ui_dark_scrim": "res://assets/illustrations/ui_dark_scrim.png",
	"ui_river_soft_wash": "res://assets/illustrations/ui_river_soft_wash.png",  # r180: warm ivory GPT wash (no green flood)
	"ui_jade_ink_strip": "res://assets/illustrations/ui_jade_ink_strip.png",
	"ui_jade_reading_plate": "res://assets/illustrations/ui_jade_reading_plate.png",
	"ui_meld_pad": "res://assets/illustrations/ui_meld_pad.png",
	"ui_progress_signal_strip": "res://assets/illustrations/ui_progress_signal_strip.png",
	"ui_meter_rail_plate": "res://assets/illustrations/ui_meter_rail_plate.png",
	"ui_action_role_rail": "res://assets/illustrations/ui_action_role_rail.png",
	"ui_seat_info_plate": "res://assets/illustrations/ui_seat_info_plate.png",
	"ui_hand_tray_state_chip": "res://assets/illustrations/ui_hand_tray_state_chip.png",
	"ui_button_face_plate": "res://assets/illustrations/ui_button_face_plate.png",
	"ui_shop_row_plate": "res://assets/illustrations/ui_shop_row_plate.png",
	"ui_chat_lane_plate": "res://assets/illustrations/ui_chat_lane_plate.png",
	"ui_confirm_sheet_plate": "res://assets/illustrations/ui_confirm_sheet_plate.png",
	"ui_loading_progress_plate": "res://assets/illustrations/ui_loading_progress_plate.png",
	"ui_settings_section_plate": "res://assets/illustrations/ui_settings_section_plate.png",
	"ui_menu_card_face": "res://assets/illustrations/ui_menu_card_face.png",
	"ui_online_form_field": "res://assets/illustrations/ui_online_form_field.png",
	"ui_ornament_tick_strip": "res://assets/illustrations/ui_ornament_tick_strip.png",
	"ui_meter_fill_plate": "res://assets/illustrations/ui_meter_fill_plate.png",
	"ui_route_rail_plate": "res://assets/illustrations/ui_route_rail_plate.png",
	"reset_gpt_warning": "res://assets/illustrations/reset_gpt_warning.png",
	"win_detail_gpt_scroll": "res://assets/illustrations/win_detail_gpt_scroll.png",
	"win_celebration_gpt_burst": "res://assets/illustrations/win_celebration_gpt_burst.png",
	"voice_gpt_channel": "res://assets/illustrations/voice_gpt_channel.png",
	"online_feedback_gpt_strip": "res://assets/illustrations/online_feedback_gpt_strip_v2.png",
	"table_turn_gpt_flow": "res://assets/illustrations/table_turn_gpt_flow.png",
	"center_wind_gpt_compass": "res://assets/illustrations/center_wind_gpt_compass_v2.png",
	"danger_gpt_discard": "res://assets/illustrations/danger_gpt_discard.png",
	"menu_tutorial_gpt_hint": "res://assets/illustrations/menu_tutorial_gpt_hint.png",
	"hand_tutorial_gpt_hint": "res://assets/illustrations/hand_tutorial_gpt_hint.png",
	"flower_gpt_bloom": "res://assets/illustrations/flower_gpt_bloom.png",
	"seat_discard_gpt_preview": "res://assets/illustrations/seat_discard_gpt_preview.png",
	"seat_flower_gpt_strip": "res://assets/illustrations/seat_flower_gpt_strip.png",
	"center_wall_gpt_warning": "res://assets/illustrations/center_wall_gpt_warning.png",
	"top_hud_wall_gpt_warning": "res://assets/illustrations/top_hud_wall_gpt_warning.png",
	"lobby_room_gate_token": "res://assets/illustrations/lobby_room_gate_token.png",
	"exit_save_scroll": "res://assets/illustrations/exit_save_scroll.png",
	"stats_winrate_scroll": "res://assets/illustrations/stats_winrate_scroll.png",
	"rules_pattern_quads": "res://assets/illustrations/rules_pattern_quads.png",
	"diagnostic_wave_hero": "res://assets/illustrations/diagnostic_wave_hero.png",
	"center_wind_pointer": "res://assets/illustrations/center_wind_pointer.png",
	"seat_avatar_scenic_frame": "res://assets/illustrations/seat_avatar_scenic_frame.png",
	"wall_strip_landscape": "res://assets/illustrations/wall_strip_landscape_v2.png",
	"win_cover_self_draw": "res://assets/illustrations/win_cover_self_draw.png",
	"win_cover_deal_in": "res://assets/illustrations/win_cover_deal_in.png",
	"win_cover_draw_game": "res://assets/illustrations/win_cover_draw_game.png",
	"gang_closeup_concealed": "res://assets/illustrations/gang_closeup_concealed.png",
	"gang_closeup_open": "res://assets/illustrations/gang_closeup_open.png",
	"gang_closeup_added": "res://assets/illustrations/gang_closeup_added.png",
	"petals_spring": "res://assets/illustrations/petals_spring.png",
	"petals_summer": "res://assets/illustrations/petals_summer.png",
	"petals_autumn": "res://assets/illustrations/petals_autumn.png",
	"petals_winter": "res://assets/illustrations/petals_winter.png",
	"dealer_seal": "res://assets/illustrations/dealer_seal.png",
	"dealer_seal_carved_gpt": "res://assets/illustrations/dealer_seal_carved_gpt.png",
	"dealer_repeat_ring": "res://assets/illustrations/dealer_repeat_ring.png",
	"center_active_bloom": "res://assets/illustrations/center_active_bloom.png",
	"guide_pointing_finger": "res://assets/illustrations/guide_pointing_finger.png",
	"fly_transition_flip": "res://assets/illustrations/fly_transition_flip.png",
	"shop_charm_huan": "res://assets/illustrations/shop_item_swap_gpt_20261015.png",
	"shop_charm_kan": "res://assets/illustrations/shop_item_peek_gpt_20261015.png",
	"shop_charm_yun": "res://assets/illustrations/shop_item_lucky_gpt_20261015.png",
	"shop_charm_bei": "res://assets/illustrations/shop_item_double_gpt_20261015.png",
	"achievement_medal_bronze": "res://assets/illustrations/achievement_medal_bronze.png",
	"achievement_medal_jade": "res://assets/illustrations/achievement_medal_jade.png",
	"achievement_medal_gold": "res://assets/illustrations/achievement_medal_gold.png",
	"rank_ribbon_gold": "res://assets/illustrations/rank_ribbon_gold.png",
	"rank_ribbon_silver": "res://assets/illustrations/rank_ribbon_silver.png",
	"rank_ribbon_bronze": "res://assets/illustrations/rank_ribbon_bronze.png",
	"season_trophy_loop": "res://assets/illustrations/season_trophy_loop.png",
	"update_verify_stamp": "res://assets/illustrations/update_verify_stamp.png",
	"chat_send_seal": "res://assets/illustrations/chat_send_seal.png",
	"rules_section_goal_panel": "res://assets/illustrations/rules_section_goal_panel.png",
	"rules_section_meld_panel": "res://assets/illustrations/rules_section_meld_panel.png",
	"rules_section_special_panel": "res://assets/illustrations/rules_section_special_panel.png",
	"rules_section_action_panel": "res://assets/illustrations/rules_section_action_panel.png",
	# Commercial Guofeng Upgrade — Round 1 Track A
	"avatar_seat_east_gpt": "res://assets/illustrations/avatar_seat_east_gpt.png",
	"avatar_seat_south_gpt": "res://assets/illustrations/avatar_seat_south_gpt.png",
	"avatar_seat_west_gpt": "res://assets/illustrations/avatar_seat_west_gpt.png",
	"avatar_seat_north_gpt": "res://assets/illustrations/avatar_seat_north_gpt.png",
	"top_hud_dark_jade_lacquer_gpt": "res://assets/illustrations/top_hud_dark_jade_lacquer_gpt.png",
	"battle_dark_jade_plaque_gpt": "res://assets/illustrations/battle_dark_jade_plaque_gpt.png",
	"table_lantern_spotlight_gpt": "res://assets/illustrations/table_lantern_spotlight_gpt.png",
	"settlement_victory_crest_gpt": "res://assets/illustrations/settlement_victory_crest_gpt.png",
	"settlement_tile_showcase_tray_gpt": "res://assets/illustrations/settlement_tile_showcase_tray_gpt.png",
	"yaku_chip_cinnabar_gold_gpt": "res://assets/illustrations/yaku_chip_cinnabar_gold_gpt.png",
	"shop_antique_niche_gpt": "res://assets/illustrations/shop_antique_niche_gpt.png",
	"toggle_jade_on_gpt": "res://assets/illustrations/toggle_jade_on_gpt.png",
	"toggle_lacquer_off_gpt": "res://assets/illustrations/toggle_lacquer_off_gpt.png",
	"brand_chop_seal_gpt": "res://assets/illustrations/brand_chop_seal_gpt.png",
	"badge_cinnabar_dot_gpt": "res://assets/illustrations/badge_cinnabar_dot_gpt.png",
	"focus_ring_gold_hd_gpt": "res://assets/illustrations/focus_ring_gold_hd_gpt.png",
	"fx_blossom_petal_rgba_gpt": "res://assets/illustrations/fx_blossom_petal_rgba_gpt.png",
	"fx_kong_gold_burst_rgba_gpt": "res://assets/illustrations/fx_kong_gold_burst_rgba_gpt.png",
	# Pass 8 Commercial AAA Polish — Track A RGBA assets
	"ui_keycap_pill_ivory_gold_gpt": "res://assets/illustrations/ui_keycap_pill_ivory_gold_gpt.png",
	"stats_ledger_row_plaque_gpt": "res://assets/illustrations/stats_ledger_row_plaque_gpt.png",
	"battle_tenpai_badge_gpt": "res://assets/illustrations/battle_tenpai_badge_gpt.png",
}
# v1.0.159: 默认BGM改为《胡笳十八拍》，支持多个BGM切换
const BGM_TRACKS := [
	{"name": "胡笳十八拍", "path": "res://assets/audio/mobile/bgm_guofeng2.mp3"},
	{"name": "梅花三弄", "path": "res://assets/audio/mobile/bgm_guofeng1.mp3"},
	{"name": "汉宫秋月", "path": "res://assets/audio/mobile/bgm_guofeng3.mp3"},
	{"name": "原版", "path": "res://assets/audio/bgm_loop.mp3"}
]
const PLAYER_AI_ASSIST_ENABLED := false
const TILE_TEXT_OVERLAYS_ENABLED := false
const SEAT_NAMES := ["你", "青竹道人", "南山客", "扶摇散人"]
const SEAT_COLORS := [
	Color(0.24, 0.40, 0.54),
	Color(0.26, 0.45, 0.37),
	Color(0.44, 0.36, 0.52),
	Color(0.56, 0.38, 0.30),
]
const SEAT_ACCENT_COLORS := [
	Color(0.20, 0.28, 0.36),
	Color(0.22, 0.34, 0.28),
	Color(0.34, 0.28, 0.38),
	Color(0.38, 0.28, 0.20),
]
const SEAT_NAME_BADGE_COLORS := [
	Color(0.24, 0.32, 0.42),
	Color(0.26, 0.42, 0.34),
	Color(0.42, 0.34, 0.48),
	Color(0.48, 0.34, 0.26),
]
const SEAT_HEADER_COLORS := [
	Color(0.10, 0.13, 0.16),
	Color(0.10, 0.15, 0.13),
	Color(0.13, 0.12, 0.15),
	Color(0.15, 0.12, 0.10),
]
const SEAT_AVATAR_BORDER_COLORS := [
	Color(0.20, 0.32, 0.44),
	Color(0.22, 0.38, 0.32),
	Color(0.38, 0.30, 0.46),
	Color(0.44, 0.32, 0.26),
]
const SEAT_AVATAR_BAND_COLORS := [
	Color(0.16, 0.26, 0.40),
	Color(0.18, 0.34, 0.26),
	Color(0.30, 0.22, 0.38),
	Color(0.38, 0.22, 0.18),
]
const AI_DIFFICULTY_EASY := 0
const AI_DIFFICULTY_NORMAL := 1
const AI_DIFFICULTY_HARD := 2
const AI_DIFFICULTY_LABELS := ["简单", "标准", "困难"]
const AI_DANGER_RISK_SOFT := 18.0
const AI_DANGER_RISK_HIGH := 31.0
const AI_DANGER_FEED_SOFT := 14.0
# Quiet all-bot benchmarks fully score only the strongest three fast-ranked
# candidates. Acute pressure keeps one additional slot so attack and fold can
# be compared together. Interactive play never uses either cap.
const AI_FAST_EVAL_TOP_K := 3
const AI_FAST_EVAL_PRESSURE_TOP_K := 4
const AI_PROFILES := [
	{
		"label": "均衡",
		"short": "均",
		"attack": 1.0,
		"defense": 1.0,
		"claim": 1.0,
		"risk": 1.0,
		"route": 1.0,
		"gang": 1.0,
		"wait": 1.0,
		"pressure": 1.0,
	},
	{
		"label": "防守型",
		"short": "守",
		"attack": 0.92,
		"defense": 1.32,
		"claim": 0.78,
		"risk": 1.42,
		"route": 1.08,
		"gang": 0.82,
		"wait": 1.12,
		"pressure": 0.88,
	},
	{
		"label": "进攻型",
		"short": "攻",
		"attack": 1.28,
		"defense": 0.88,
		"claim": 1.38,
		"risk": 0.82,
		"route": 0.96,
		"gang": 1.24,
		"wait": 1.02,
		"pressure": 1.32,
	},
	{
		"label": "大牌型",
		"short": "大",
		"attack": 1.08,
		"defense": 1.02,
		"claim": 1.12,
		"risk": 1.08,
		"route": 1.48,
		"gang": 1.18,
		"wait": 1.38,
		"pressure": 1.14,
	},
]
const TILE_CODES := [
	"1W", "2W", "3W", "4W", "5W", "6W", "7W", "8W", "9W",
	"1T", "2T", "3T", "4T", "5T", "6T", "7T", "8T", "9T",
	"1B", "2B", "3B", "4B", "5B", "6B", "7B", "8B", "9B",
	"E", "S", "N", "R", "Z", "F", "P"
]
const EMPTY_TILE_COUNTS_TEMPLATE := [
	0, 0, 0, 0, 0, 0, 0, 0, 0,
	0, 0, 0, 0, 0, 0, 0, 0, 0,
	0, 0, 0, 0, 0, 0, 0, 0, 0,
	0, 0, 0, 0, 0, 0, 0
]
const EMPTY_SUIT_RANK_MASKS := [0, 0, 0]
const FLOWER_CODES := ["H1", "H2", "H3", "H4", "H5", "H6", "H7", "H8"]
const TILE_RANK_SPEECH_LABELS := ["一", "二", "三", "四", "五", "六", "七", "八", "九"]
const FLOWER_LABELS := ["春", "夏", "秋", "冬", "梅", "兰", "竹", "菊"]
const THIRTEEN_ORPHANS_CODES := ["1W", "9W", "1T", "9T", "1B", "9B", "E", "S", "N", "R", "Z", "F", "P"]
const WIND_CODES := ["E", "S", "N", "R"]
const DRAGON_CODES := ["Z", "F", "P"]
const RULE_VARIANT_GUANGDONG := "guangdong"
const RULE_VARIANT_SICHUAN := "sichuan"
const RULE_VARIANT_NANJING := "nanjing"
const RULE_VARIANT_YANGZHOU := "yangzhou"
const RULE_VARIANT_ORDER := [RULE_VARIANT_GUANGDONG, RULE_VARIANT_SICHUAN, RULE_VARIANT_NANJING, RULE_VARIANT_YANGZHOU]
const RULE_VARIANT_PROFILES := {
	RULE_VARIANT_GUANGDONG: {
		"label": "广东麻将",
		"short_label": "广东",
		"include_honors": true,
		"include_flowers": false,
		"allow_chi": true,
		"min_fan": 3,
		"limit_fan": 8,
		"package_liability": false,
		"summary": "136张牌，无花牌；允许吃，和牌至少3番，8番封顶。",
	},
	RULE_VARIANT_SICHUAN: {
		"label": "四川麻将",
		"short_label": "四川",
		"include_honors": false,
		"include_flowers": false,
		"allow_chi": false,
		"min_fan": 1,
		"limit_fan": 8,
		"package_liability": false,
		"summary": "108张牌，去除字牌和花牌；不允许吃，1番起和，8番封顶。",
	},
	RULE_VARIANT_NANJING: {
		"label": "南京麻将",
		"short_label": "南京",
		"include_honors": true,
		"include_flowers": true,
		"allow_chi": true,
		"min_fan": 1,
		"limit_fan": 8,
		"package_liability": false,
		"summary": "144张牌，含字牌与花牌；允许吃，1番起和，8番封顶。",
	},
	RULE_VARIANT_YANGZHOU: {
		"label": "扬州麻将",
		"short_label": "扬州",
		"include_honors": true,
		"include_flowers": true,
		"allow_chi": true,
		"min_fan": 1,
		"limit_fan": 8,
		"package_liability": true,
		"summary": "144张牌，含字牌与花牌；允许吃，1番起和，8番封顶，启用包三搭。",
	},
}
const RISK_BADGE_TEXT := {
	"安": "安",
	"现": "现",
	"熟": "熟",
	"筋": "筋",
	"壁": "壁",
	"高": "高危",
	"中": "中",
	"低": "低",
}
const RISK_BADGE_COLORS := {
	"安": Color(0.14, 0.72, 0.52, 0.96),
	"现": Color(0.12, 0.68, 0.60, 0.96),
	"熟": Color(0.18, 0.62, 0.72, 0.94),
	"筋": Color(0.24, 0.58, 0.82, 0.94),
	"壁": Color(0.22, 0.66, 0.76, 0.94),
	"高": Color(0.92, 0.22, 0.18, 0.98),
	"中": Color(0.96, 0.66, 0.22, 0.96),
	"低": Color(0.20, 0.68, 0.42, 0.92),
}
const DEFAULT_RISK_BADGE_COLOR := Color(0.65, 0.58, 0.40, 0.92)
const HINT_BADGE_COLORS := {
	"荐": Color(1.0, 0.86, 0.32, 0.98),
	"确认": Color(0.96, 0.38, 0.28, 0.98),
}
const DEFAULT_HINT_BADGE_COLOR := Color(0.96, 0.82, 0.38, 0.96)
const MATCH_START_SCORE := 25000
const MATCH_MAX_HANDS := 8
const VOICE_BUS_NAME := "VoiceCapture"
const VOICE_CHUNK_FRAMES := 2048
const AI_DRAW_DELAY_SECONDS := 0.35
const AI_DISCARD_DELAY_SECONDS := 0.35
const AI_ACTION_GAP_SECONDS := 0.35
const HUMAN_DISCARD_RESPONSE_GAP_SECONDS := 0.01
const AI_RETURN_TO_HUMAN_GAP_SECONDS := 0.08
const HUMAN_DRAW_DELAY_SECONDS := 0.006
const SCORE_LIMIT_FAN := 8
const WALL_DRAW_NOTEN_BA := 1000  # 荒庄未听罚符：每家未听支付总额，由听牌者均分
const RULES_SECTION_COUNT := 6
const RULES_SECTION_NAMES := ["和牌与响应", "结算与支付", "计番项目", "牌型介绍", "特殊牌型", "游戏操作"]
const RULES_GUIDE_TARGET_SECTIONS := [0, 1, 2, 3, 4, 5]
const SHOP_ITEM_ICON_MAP := {"swap_card": "refresh-cw", "peek_card": "info", "lucky_charm": "leaf", "double_coins": "coin"}
const SHOP_ITEM_COLOR_MAP := {
	"swap_card": Color(0.22, 0.48, 0.72),
	"peek_card": Color(0.62, 0.38, 0.72),
	"lucky_charm": Color(0.78, 0.56, 0.28),
	"double_coins": Color(0.72, 0.52, 0.22),
}
const SCORE_TABLE := {
	1: 200,
	2: 400,
	3: 800,
	4: 1600,
	5: 3200,
	6: 6400,
	7: 12800,
	8: 25600,
}
const SEASON_RANKS := ["青铜", "白银", "黄金", "铂金", "钻石", "大师"]
const SEASON_RANK_POINTS := [0, 100, 300, 600, 1000, 1500]
const SEASON_PATH := "user://season.cfg"
const TASKS_PATH := "user://tasks.cfg"
const INVENTORY_PATH := "user://inventory.cfg"
const CURRENCY_PATH := "user://currency.cfg"
const DAILY_TASKS := [
	{"id": "win_3", "desc": "胡牌3次", "target": 3, "reward_coins": 50},
	{"id": "peng_3", "desc": "使用碰3次", "target": 3, "reward_coins": 30},
	{"id": "gang_1", "desc": "使用杠1次", "target": 1, "reward_coins": 40},
	{"id": "play_5", "desc": "完成5局游戏", "target": 5, "reward_coins": 60},
	{"id": "score_plus", "desc": "单局正分", "target": 1, "reward_coins": 25},
]
const TASK_SCHEMA_VERSION := 2
const ROUND_HISTORY_LIMIT := 20
const ROUND_EVENT_HISTORY_LIMIT := 180
const RESULT_TRANSACTION_HISTORY_LIMIT := 64
const STATS_SCHEMA_VERSION := 3
const REPLAY_SCHEMA_VERSION := 2
const REPLAY_SHARE_MAX_BYTES := 96 * 1024
const HISTORY_SAVE_DEBOUNCE_MSEC := 250
const ECONOMY_PATH := "user://economy.cfg"
const ECONOMY_SCHEMA_VERSION := 2
const ECONOMY_TRANSACTION_LIMIT := 24
const ECONOMY_INTEGRITY_ALGORITHM := "sha256"
const TILE_ASSET_BATCH_SIZE := 8
const ONLINE_HEARTBEAT_INTERVAL_MSEC := 10000
const ONLINE_RECONNECT_BASE_DELAY_MSEC := 800
const ONLINE_RECONNECT_MAX_DELAY_MSEC := 12000
const ONLINE_VOICE_SILENCE_THRESHOLD := 0.018
const ONLINE_LOG_OVERLAP_WINDOW := 16
const ITEM_TYPES := {
	"swap_card": {"name": "换牌卡", "desc": "单机替换本回合摸牌，换出牌放回牌墙", "icon": "🔄", "cost_gems": 5},
	"peek_card": {"name": "偷看卡", "desc": "单机查看下家一张手牌", "icon": "👁", "cost_gems": 8},
	"lucky_charm": {"name": "幸运符", "desc": "单机祈福签，不改变摸牌与胜率", "icon": "🍀", "cost_gems": 10},
	"double_coins": {"name": "双倍铜钱卡", "desc": "下次结算自动消耗，铜钱奖励翻倍", "icon": "💰", "cost_gems": 15},
}

var tile_textures: Dictionary = {}
var tile_decal_textures: Dictionary = {}
var missing_tile_texture_codes: Dictionary = {}
var shanten_hand_counts_cache: Dictionary = {}
var shanten_hand_counts_cache_order: Array[String] = []
var shanten_hand_counts_lru_prev: Dictionary = {}
var shanten_hand_counts_lru_next: Dictionary = {}
var shanten_hand_counts_lru_head := ""
var shanten_hand_counts_lru_tail := ""
var tile_assets_ready := false
var tile_assets_validation_complete := false
var tile_assets_load_in_progress := false
var tile_asset_load_cursor := 0
var tile_asset_errors: Array = []
var icon_textures: Dictionary = {}
var animation_specs: Dictionary = {}
var tile_back: Texture2D
# Wave 15: set only around battle-felt make_tile_view calls (hand/river/melds)
# so the displaced cast shadow never smudges tiles on paper panels.
var tile_view_felt_cast_shadow := false
# Wave 19: set around rotated meld tiles whose unrotated holder owns the unified
# screen-down thickness body & top-left-lit felt cast shadow.
var tile_view_external_body_shadow := false
# Legacy helper aliases retained for smoke-test and extension compatibility.
# The active table renderer uses Commercial3DStage textures directly.
var felt_texture: Texture2D
var wood_texture: Texture2D
var illustration_textures: Dictionary = {}
var optional_gpt_illustration_textures: Dictionary = {}
var gpt_plate_atlas_cache: Dictionary = {}
var gpt_plate_atlas_lru: Dictionary = {}
var gpt_plate_atlas_cache_order: Array[String] = []  # legacy diagnostics
var gpt_center_crop_cache: Dictionary = {}
var gpt_center_crop_lru: Dictionary = {}
var gpt_center_crop_cache_order: Array[String] = []  # legacy diagnostics
var loaded_texture_cache: Dictionary = {}
var failed_texture_cache: Dictionary = {}
var shader_materials: Dictionary = {}
const SHADER_PATHS := {
	"ink_wash_bg": "res://shaders/ink_wash_bg.gdshader",
	"glow_bloom": "res://shaders/glow_bloom.gdshader",
	"water_ripple": "res://shaders/water_ripple.gdshader",
	"brush_stroke": "res://shaders/brush_stroke.gdshader",
	"gold_foil_shimmer": "res://shaders/gold_foil_shimmer.gdshader",
	"ink_dissolve_transition": "res://shaders/ink_dissolve_transition.gdshader",
	"lucide_tint": "res://shaders/lucide_tint.gdshader",
}
var audio_streams: Dictionary = {}
var voice_streams: Dictionary = {}
var voice_assets_loaded := false
var remote_voice_stream_cache: Dictionary = {}
var remote_voice_stream_lru: Dictionary = {}
var remote_voice_stream_cache_order: Array[String] = []  # legacy diagnostics
const ACTION_SFX_NAMES := {"peng": true, "gang": true, "win": true}
var audio_layer: Node
var bgm_player: AudioStreamPlayer
var sfx_player: AudioStreamPlayer
var action_sfx_player: AudioStreamPlayer
var one_shot_sfx_pool: Array[AudioStreamPlayer] = []
var one_shot_sfx_pool_hits := 0
var one_shot_sfx_pool_misses := 0
var android_tts
var android_tts_requested = false
var android_tts_requested_msec = 0
var android_tts_started_msec = 0
var android_tts_retry_after_msec = 0
var android_tts_language_configured = false
var tts_voice_id = ""
var tts_utterance_id = 1
var next_bgm_retry_msec = 0
var audio_touch_unlocked = false
var audio_wake_pending := false
var audio_wake_generation := 0
var audio_backend_ready := false
var bgm_start_in_flight := false
var bgm_start_generation := 0
var next_audio_health_check_msec = 0
var last_bgm_health_check = 0
var last_audio_health_full_check_msec := 0
var resize_refresh_pending = false
var resize_refresh_revision := 0
var safe_area_layout_signature := ""
var safe_area_layout_revision := 0
var ui_qa_marker_last := ""
var ui_qa_page_ready_pending: Dictionary = {}
var diagnostic_dialog_open := false
var menu_parallax_last_normalized := Vector2(9.0, 9.0)
var menu_parallax_last_viewport := Vector2.ZERO
var speech_queue: Array = []
var speech_queue_active = false
var speech_queue_generation = 0
var speech_delay_timer: Timer
var music_enabled = true
var sfx_enabled = true
var tts_enabled = true
var fast_mode_enabled = true
var large_text_enabled := false
var high_contrast_enabled := false
var reduce_motion_enabled := false
var ai_difficulty := AI_DIFFICULTY_NORMAL
var ai_benchmark_base_difficulty := -1
var ai_benchmark_probe_seat := -1
var ai_benchmark_probe_difficulty := -1
var fx_enabled = true
var graphics_quality = Commercial3DStage.QUALITY_AUTO
var ai_assist_enabled = false  # 出牌辅助（推荐/危险提示），玩家可在设置中开启
var current_bgm_index = 0  # v1.0.157: 当前BGM索引
var settings_panel_open = false
var settings_local_row_controls: Dictionary = {}
var settings_focus_restore_name := ""
var settings_active_section := "声音"
var settings_overlay_generation := 0
var menu_focus_restore_name := ""
var shop_scroll_restore_value := -1.0
var shop_scroll_restore_progress := -1.0
var shop_focus_restore_name := ""
var shop_exchange_confirm_until_msec := 0
const SHOP_EXCHANGE_COINS := 500
const SHOP_EXCHANGE_GEMS := 5
var telemetry_sheet_focus_restore_name := ""
var telemetry_sheet_focus_restore_id := 0
var diagnostic_focus_restore_name := ""
var diagnostic_focus_restore_id := 0
var diagnostic_layout_retry_timer: Timer = null
var diagnostic_layout_retry_generation := -1
var diagnostic_layout_retry_scroll_id := 0
var diagnostic_layout_retry_list_id := 0
var replay_archive_focus_restore_id := ""
var menu_parallax_pending_position := Vector2.ZERO
var menu_parallax_update_pending := false
var touch_drag_marker_last_msec := 0
var achievement_focused_index := -1
var ui_optimization_ids: Array[String] = []
var stats_selected_rule := ""
var reset_progress_confirming = false
var reset_progress_confirm_deadline_msec := 0
var offline_restart_confirming := false
var offline_restart_confirm_deadline_msec := 0
var exit_confirm_panel: Control = null
var exit_confirm_focus_restore_id := 0
var exit_confirm_decision_locked := false
var update_dialog_focus_restore_id := 0
var chat_focus_restore_id := 0
var chat_focus_restore_name := ""
var chat_focus_restore_hand_index := -1
var advisor_focus_restore_id := 0
var advisor_focus_restore_name := ""
var advisor_focus_restore_hand_index := -1
var daily_login_view_state: Dictionary = {}
var loading_screen_active := false
var loading_view_state: Dictionary = {}
var loading_started_msec := 0
var discard_window_start_by_seat: Dictionary = {}
var tutorial_step = TUTORIAL_STEP_NEW  # 新手教程步骤；负值表示已完成或已跳过
var tutorial_panel: Control = null
var tutorial_checkpoint_round_id := ""
var tutorial_checkpoint_phase := ""
var tutorial_checkpoint_reason := ""
var tutorial_last_saved_unix := 0
var show_hand_hint = true  # 是否显示手牌操作提示
var interactive_guide_active = false  # 交互式引导是否激活
var interactive_guide_type = ""  # 当前引导类型：discard/claim/self_win
var interactive_guide_target_index := -1  # 教学目标绑定到具体手牌实例
var interactive_guide_target_invalid_token := ""
var game_stats = {
	"games_played": 0,
	"games_won": 0,
	"total_score": 0,
	"best_score": 0,
	"win_rate": 0.0,
	"total_hands": 0,
	"best_fan": 0,
	"total_fan": 0,
	"self_draws": 0,
	"wall_draws": 0,
	"deal_ins": 0,
	"last_result_kind": "",
	"by_rule": {},
}
var achievements = {
	"first_win": false,  # 首次胡牌
	"seven_pairs": false,  # 七对
	"thirteen_orphans": false,  # 十三幺
	"pure_one_suit": false,  # 清一色
	"mixed_one_suit": false,  # 混一色
	"big_three_dragons": false,  # 大三元
	"small_three_dragons": false,  # 小三元
	"big_four_winds": false,  # 大四喜
	"small_four_winds": false,  # 小四喜
	"all_honors": false,  # 字一色
	"all_triplets": false,  # 碰碰胡
	"full_straight": false,  # 一条龙
	"concealed_hand": false,  # 门清胡牌
	"self_draw": false,  # 自摸胡牌
	"rob_gang": false,  # 抢杠胡
	"five_wins": false,  # 累计5胜
	"ten_wins": false,  # 累计10胜
}
var last_login_date = ""  # 上次登录日期 YYYY-MM-DD
var consecutive_login_days = 0  # 连续登录天数
var login_reward_claimed_date = ""  # 最近一次领取签到奖励的日期 YYYY-MM-DD
# 赛季系统
var season_data = {
	"season_id": "",
	"points": 0,
	"highest_rank": 0,
	"wins": 0,
	"games": 0,
	"win_streak": 0,
	"best_win_streak": 0,
}
# 任务系统
var daily_tasks = []  # 当日任务列表
var task_progress = {}  # 任务进度
var task_claimed = {}  # 当日任务奖励是否已领取
var last_task_reset_date = ""  # 上次任务重置日期
var round_history: Array = []  # 最近对局战报，最多保留 ROUND_HISTORY_LIMIT 条
var round_history_id_index: Dictionary = {}
var round_history_save_pending := false
var round_history_save_due_msec := 0
var replay_archive: Array = []  # 可检索、可收藏的本地回放归档
var replay_archive_id_index: Dictionary = {}
var replay_search_query := ""
var replay_archive_generation := 0
var replay_search_cache_generation := -1
var replay_search_cache_query := ""
var replay_search_cache_results: Array = []
var replay_archive_row_pool: Dictionary = {}
var replay_archive_render_token := ""
var replay_archive_view_revision := 0
var replay_archive_view_flush_queued := false
var replay_archive_view_scroll_value := -1.0
var replay_archive_view_focus_name := ""
var replay_archive_view_generation := -1
var replay_search_pending_query := ""
var replay_search_request_revision := 0
var replay_search_flush_queued := false
var replay_delete_target_id := ""
var replay_delete_confirming := false
var round_event_history: Array = []  # 当前牌局结构化事件，用于战报复盘
var replay_import_payload: Dictionary = {}
var replay_import_code_draft := ""
var replay_import_input: LineEdit
var replay_timeline_selected_index := -1
var replay_timeline_visible_cache_key := ""
var replay_timeline_visible_cache: Array[Dictionary] = []
var replay_timeline_render_key := ""
var replay_timeline_height_index_signature := ""
var round_event_sequence := 0
var active_round_id := ""
var replay_view_cache_round_id := ""
var replay_view_cache_sequence := -1
var replay_view_cache: Dictionary = {}
var telemetry_consent := false
var telemetry_consent_decided := false
var telemetry_outbox: Array = []
var telemetry_event_sequence := 0
var telemetry_save_pending := false
var telemetry_save_due_msec := 0
var telemetry_upload_status := "本地队列"
var telemetry_export_status := "未导出"
var telemetry_last_action := "尚未操作"
var telemetry_sheet_open := false
var telemetry_clear_confirming := false
var telemetry_clear_confirm_deadline_msec := 0
var telemetry_mutation_revision := 0
var telemetry_mutation_in_flight := false
var telemetry_consent_sync_revision := 0
var telemetry_queue_sync_revision := 0
var telemetry_export_sync_revision := 0
var telemetry_recent_action_sync_revision := 0
var applied_result_transactions: Dictionary = {}
var applied_result_transaction_lru: Dictionary = {}
var applied_result_transaction_order: Array[String] = []  # legacy diagnostics
var offline_hand_seed := 0
var last_match_summary: Dictionary = {}
var offline_progress_loaded_state := false
var offline_progress_dirty := false
var offline_progress_last_save_msec := 0
var offline_progress_last_save_ok := false
var offline_progress_state_revision := 0
var offline_progress_snapshot_key := ""
var offline_progress_snapshot: Dictionary = {}
var offline_progress_snapshot_validation_key := ""
var offline_progress_snapshot_validation_error := ""
var offline_progress_snapshot_validation_state: Dictionary = {}
# 道具系统
var inventory = {}  # 道具库存 {"swap_card": 2, "peek_card": 1, ...}
# 虚拟货币
var currency = {
	"coins": 0,
	"gems": 0,
}
var mode = "menu"
var screen_layer: Control
var root_layer: Control
var status_label: Label
var last_status_text := ""
var status_last_updated_msec := 0
var logs_label: RichTextLabel
var action_bar: Container
var update_request: HTTPRequest
var update_dialog: Control
var update_status_label: Label
var update_progress_label: Label
var update_progress: ProgressBar
var update_progress_tween: Tween
var update_art_fill: Control
var update_art_status_light: Control
var update_release_notes_art: Control
var update_release_notes_label: Label
var update_primary_button: Button
var update_secondary_button: Button
var update_state = "idle"
var update_request_mode = "idle"
var update_message = ""
var update_download_url = UPDATE_URL
var update_remote_version = APP_VERSION
var update_release_notes = ""
var update_remote_sha256 = ""
var update_remote_size = 0
var update_file_path = UPDATE_FILE_PATH
var update_downloaded_bytes = 0
var update_total_bytes = 0
var update_release_notes_layout_sync_revision := 0
var update_release_notes_layout_sync_queued := false
var players: Array = []
var wall: Array[String] = []
var current_seat = 0
var dealer_seat = 0
var offline_hand_number = 1
var offline_last_winner = -1
var offline_dealer_repeat = false
var last_discard = ""
var last_discard_seat = -1
var table_logs: Array[String] = []
var offline_phase = "idle"
var offline_turn_needs_draw = false
var offline_pending_claim: Dictionary = {}
var offline_pending_claim_deadline_msec := 0
var offline_claim_counts: Dictionary = {}
var offline_package_liability: Dictionary = {}
var offline_passed_win_tiles: Dictionary = {}  # seat -> {tile: true} 同张过水
var offline_claim_discard_bans: Dictionary = {}  # seat -> {tile: true} 吃碰后本回合食替禁打
var offline_peeked_tiles: Array[String] = []  # 本局已通过偷看卡查看过的下家手牌
var offline_concealed_gang_tiles: Dictionary = {}  # seat -> {tile: true} 保留暗杠门清来源
var offline_last_draw: Dictionary = {}
var offline_self_draw_ready: Dictionary = {}  # 当前回合可自摸的真实摸牌；空值只兼容旧局状态
var offline_ai_active = false
var offline_ai_run_queued = false
var offline_ai_run_generation := 0
var offline_ai_queued_callback := Callable()
var offline_human_discard_sequence := 0
var offline_human_discard_callback := Callable()
var offline_claim_sequence := 0
var offline_danger_confirmation_sequence := 0
var offline_ai_assistance_queued = false
var offline_all_bot_mode := false
var offline_sim_quiet := false
var offline_skip_ai_profile_reshuffle := false
var rule_variant := RULE_VARIANT_YANGZHOU
var offline_active_rule_variant := ""
## seat -> AI_PROFILES index; reshuffled by difficulty for variety
var ai_profile_seat_map: Array = [0, 1, 2, 3]
var ai_sim_stats: Dictionary = {}
var ai_sim_trace_enabled := false  # 仅基准诊断：记录紧凑弃牌链路，不进入正常对局
var round_summary = ""
var round_result_kind := "playing"  # playing / win / wall_draw
var last_score_deltas: Array[int] = []
var last_score_deltas_revision := 0
var last_score_deltas_have_change := false
var last_score_delta_max_abs := 1
var last_win_score: Dictionary = {}  # 保存上次胡牌得分详情
var current_human_advice: Array = []
var current_seat_threat_reports: Dictionary = {}
var ai_render_report_snapshot: Array = []
var ai_render_report_snapshot_ready := false
var ai_advice_hand_signature := ""
var ai_assistance_revision := -1
var ai_threat_assistance_revision := -1
var ai_state_revision := 0
var ai_claim_ban_revision := 0
var ai_package_liability_revision := 0
var ai_rob_threat_cache: Dictionary = {}
var ai_rob_threat_lru_prev: Dictionary = {}
var ai_rob_threat_lru_next: Dictionary = {}
var ai_rob_threat_lru_head := ""
var ai_rob_threat_lru_tail := ""
var score_rank_cache_key := ""
var score_rank_cache: Array = []
var score_context_cache_key := ""
var score_context_cache: Dictionary = {}
var visible_tile_counts_cache_key := ""
var visible_tile_counts_cache: Array = []
var exposed_meld_count_cache: Dictionary = {}
var opponent_runtime_state_cache_key := ""
var opponent_runtime_state_cache: Dictionary = {}
var threat_table_state_input_cache_key := ""
var threat_table_state_cached_value := ""
var human_readiness_cache_key := ""
var human_readiness_cache_value := 0.0
var advisor_detail_open := false
var table_log_archive_open := false
var table_log_chat_restore_pending := false
var table_log_chat_draft := ""
var diagnostic_copy_feedback := ""
var diagnostic_copy_feedback_short := "未复制"
var pending_claim_auto_pass_feedback := ""
var pending_claim_auto_pass_feedback_until_msec := 0
var tile_order: Dictionary = {}
var tile_sort_order: Dictionary = {}
var tile_metadata_ready = false
var tile_suit_cache: Dictionary = {}
var tile_number_cache: Dictionary = {}
var tile_flower_cache: Dictionary = {}
var tile_honor_cache: Dictionary = {}
var tile_terminal_or_honor_cache: Dictionary = {}
var tile_simple_number_cache: Dictionary = {}
var tile_thirteen_orphans_cache: Dictionary = {}
var thirteen_orphans_indices: Array[int] = []
var tile_label_cache: Dictionary = {}
var tile_speech_label_cache: Dictionary = {}
var tile_face_main_cache: Dictionary = {}
var tile_face_sub_cache: Dictionary = {}
var tile_corner_cache: Dictionary = {}
var tile_accent_cache: Dictionary = {}
var tile_index_cache: Dictionary = {}
var tile_index_normalized_cache: Dictionary = {}
var tile_path_cache: Dictionary = {}
var tile_sort_index_cache: Dictionary = {}
var suit_code_cache: Dictionary = {}
var suit_label_cache: Dictionary = {}
var tile_face_font_size_cache: Dictionary = {}
var chinese_rank_cache: Dictionary = {}
var hand_group_index_cache: Dictionary = {}
var hand_group_label_cache: Dictionary = {}
var pending_claim_source_badge_cache: Dictionary = {}
var pending_claim_priority_cache: Dictionary = {}
var pending_claim_shortcut_cache: Dictionary = {}
var claim_options_text_cache: Dictionary = {}
var compact_tile_run_label_cache: Dictionary = {}
var compact_chi_choice_label_cache: Dictionary = {}
var claim_label_cache: Dictionary = {}
var claim_color_cache: Dictionary = {}
var fan_badge_color_cache: Dictionary = {}
var shanten_label_cache: Dictionary = {}
var risk_label_cache: Dictionary = {}
var seat_wind_label_cache: Dictionary = {}
var wall_state_text_cache: Dictionary = {}
var center_phase_label_cache: Dictionary = {}
var center_phase_color_cache: Dictionary = {}
var normalized_tile_array_cache: Dictionary = {}
var normalized_tile_array_cache_lru: Dictionary = {}
var normalized_claim_options_cache: Dictionary = {}
var normalized_claim_options_cache_lru: Dictionary = {}
var normalized_online_chi_choices_cache: Dictionary = {}
var normalized_online_chi_choices_cache_lru: Dictionary = {}
var normalized_online_melds_cache: Dictionary = {}
var normalized_online_melds_cache_lru: Dictionary = {}
var normalized_online_players_cache: Dictionary = {}
var normalized_online_players_cache_lru: Dictionary = {}
var counts_compact_key_scratch := PackedByteArray()
var tile_code_normalization_cache: Dictionary = {}
var tile_code_normalization_lru: Dictionary = {}
var tile_code_normalization_cache_order: Array[String] = []
var rule_profile_cache: Dictionary = {}
var rule_tile_codes_cache: Dictionary = {}
var rule_flower_codes_cache: Dictionary = {}
var rule_tile_membership_cache: Dictionary = {}
var rule_wall_size_cache: Dictionary = {}
var active_rule_variant_cache_key := ""
var active_rule_variant_cache_value := ""
var style_cache: Dictionary = {}
var style_cache_lru: Dictionary = {}
var style_cache_order: Array[String] = []  # legacy diagnostics
var button_style_set_cache: Dictionary = {}
var button_style_set_lru: Dictionary = {}
var button_style_set_cache_order: Array[String] = []  # legacy diagnostics
var input_style_set_cache: Dictionary = {}
var input_style_set_lru: Dictionary = {}
var input_style_set_cache_order: Array[String] = []  # legacy diagnostics
var shanten_cache: Dictionary = {}
var shanten_lru_prev: Dictionary = {}
var shanten_lru_next: Dictionary = {}
var shanten_lru_head := ""
var shanten_lru_tail := ""
var shanten_cache_hits = 0
var shanten_cache_misses = 0
var shanten_standard_lower_bound_hits = 0
var ai_report_cache: Dictionary = {}
var ai_report_cache_order: Array[String] = []
var ai_report_cache_access: Dictionary = {}
var ai_report_cache_clock := 0
var ai_report_lru_prev: Dictionary = {}
var ai_report_lru_next: Dictionary = {}
var ai_report_lru_head := ""
var ai_report_lru_tail := ""
var ai_report_key_cache: Dictionary = {}
var ai_report_cache_hits = 0
var ai_report_cache_misses = 0
var ai_profile_value_cache: Dictionary = {}
var threat_report_cache: Dictionary = {}
var threat_report_cache_hits := 0
var threat_report_cache_misses := 0
var threat_report_lru_prev: Dictionary = {}
var threat_report_lru_next: Dictionary = {}
var threat_report_lru_head := ""
var threat_report_lru_tail := ""
var effective_tiles_cache: Dictionary = {}
var effective_tiles_cache_order: Array[String] = []
var effective_tiles_cache_access: Dictionary = {}
var effective_tiles_cache_clock := 0
var effective_tiles_lru_prev: Dictionary = {}
var effective_tiles_lru_next: Dictionary = {}
var effective_tiles_lru_head := ""
var effective_tiles_lru_tail := ""
var effective_tiles_cache_hits = 0
var effective_tiles_cache_misses = 0
var perf_render_count = 0
var perf_render_total_ms = 0.0
var perf_ai_decision_count = 0
var perf_ai_decision_total_ms = 0.0
var pending_danger_discard_index = -1
var pending_danger_discard_tile = ""
var pending_danger_discard_report: Dictionary = {}
var hand_keyboard_selection := -1
var hand_hovered_selection := -1
var last_game_keyboard_input_msec := 0
var selected_room = ""
var online_connection_host := DEFAULT_HOST
var online_player_name := "云桌道友"
var online_host_edit: LineEdit
var online_room_edit: LineEdit
var online_name_edit: LineEdit
var tcp = StreamPeerTCP.new()
var tcp_status = StreamPeerTCP.STATUS_NONE
var tcp_buffer := PackedByteArray()
var online_room: Dictionary = {}
var online_game: Dictionary = {}
var online_log_seen_count := 0
var online_log_total_count := 0
var online_log_initialized := false
var online_log_at_latest := false
var stats_focus_restore_name := ""
var stats_scroll_restore_value := -1.0
var stats_scroll_restore_progress := -1.0
var ui_page_generation := 0
var next_ui_deadline_poll_msec := 0
var next_save_flush_poll_msec := 0
var online_feedback = ""
var online_waiting_for_server = false
var online_last_sent_action = ""
var online_last_sent_type = ""
var online_last_sent_msec = 0
var online_last_sent_payload: Dictionary = {}
var online_slow_notice_shown := false
var online_retry_available := false
var online_action_sequence := 0
var online_session_id := 0
var online_room_revision := -1
var online_game_revision := -1
var online_game_snapshot_token := 0
var online_hand_identity_index: Dictionary = {}
var online_hand_identity_index_token := -1
var online_resume_context: Dictionary = {}
var online_resume_pending := false
var online_resume_join_sent := false
var online_seen_message_ids: Dictionary = {}
var online_seen_message_id_order: Array[String] = []
var online_seen_message_id_order_head := 0
var online_seen_voice_sequences: Dictionary = {}
var remote_voice_players: Array[AudioStreamPlayer] = []
var online_last_chat_sent_msec := 0
var online_pending_chat_requests: Dictionary = {}
var online_last_receive_msec := 0
var online_last_heartbeat_msec := 0
var online_reconnect_attempts := 0
var online_next_reconnect_msec := 0
var online_recovery_controls_root_id := 0
var online_recovery_state_label: Label = null
var online_recovery_button: Button = null
var online_recovery_live_token := ""
var online_recovery_focus_root_id := 0
var online_recovery_focus_pending := false
var online_recovery_reason_code := "connection_lost"
var online_last_malformed_notice_msec := 0
var online_messages_received := 0
var online_messages_rejected := 0
var online_last_snapshot_fingerprint := ""
var online_last_room_snapshot_fingerprint := ""
var online_rule_code_set_cache: Dictionary = {}
var online_lobby_render_revision := 0
var online_lobby_refresh_queued := false
var online_last_lobby_render_revision := -1
var online_lobby_action_controls: Dictionary = {}
var online_lobby_roster_controls: Array[Dictionary] = []
var online_lobby_focus_signature := ""
var online_lobby_refresh_domain_tokens: Dictionary = {}
var online_log_render_fingerprint := ""
var online_log_rendered_source_count := -1
var online_log_revision := 0
var online_log_fingerprint_revision := -1
var online_log_cached_fingerprint := ""
var online_log_cached_lines: Array[String] = []
var online_log_retained_count_cache_revision := -1
var online_log_retained_count_cache_size := -1
var online_log_retained_count_cache_value := 0
var online_log_range_cache_key := ""
var online_log_range_cache_value := ""
var action_intent_text_cache_key := ""
var action_intent_text_cache_value := ""
var action_intent_icon_cache_key := ""
var action_intent_icon_cache_value := ""
var action_intent_fallback_cache_key := ""
var action_intent_fallback_cache_value := ""
var action_intent_color_cache_key := ""
var action_intent_color_cache_value := Color(0.66, 0.58, 0.38)
var action_button_tooltip_cache: Dictionary = {}
var online_connection_status_cache_key := ""
var online_connection_status_cache_value := ""
var update_stage_index_cache_key := ""
var update_stage_index_cache_value := 3
var update_state_color_cache_key := ""
var update_state_color_cache_value := Color(0.60, 0.66, 0.58, 1.0)
var update_progress_text_cache_key := ""
var update_progress_text_cache_value := ""
var manifest_notes_cache: Dictionary = {}
var version_numbers_cache: Dictionary = {}
var safe_filename_part_cache: Dictionary = {}
var online_log_scroll_request_revision := 0
var online_log_scroll_request_queued := false
var online_log_scroll_request_follow_latest := false
var online_log_scroll_request_value := 0
var online_log_follow_latest_pending_frames := 0
var online_log_navigation_root_id := 0
var online_log_navigation_controls: Dictionary = {}
var online_log_navigation_token := ""
var wall_total_snapshot := 0
var wall_total_snapshot_mode := ""
var wall_total_snapshot_rule := ""
var wall_total_snapshot_online_revision := -2
var wall_low_threshold_snapshot := 0
var wall_critical_threshold_snapshot := 0
var online_players_by_seat: Dictionary = {}
var online_player_index_token := 0
var online_announced_discard_key = ""
var online_pending_local_discard_identity = ""
var online_pending_local_discard_index := -1
var online_pending_local_discard_serial := ""
var online_pending_local_discard_count := -1
var meld_window_start_by_seat: Dictionary = {}
var meld_pager_focus_restore_seat := -1
var sent_hello = false
var voice_capture_effect: AudioEffectCapture
var voice_mic_player: AudioStreamPlayer
var remote_voice_player_meta: Dictionary = {}
var online_seen_voice_sequence_order: Array[String] = []
var online_seen_voice_sequence_order_head := 0
var speech_queue_head := 0
var online_rule_model_cache: Dictionary = {}
var online_message_kind_cache: Dictionary = {}
var online_message_kind_cache_lru: Dictionary = {}
var online_phase_cache: Dictionary = {}
var online_phase_cache_lru: Dictionary = {}
var online_last_discard_tile_cache: Dictionary = {}
var online_last_discard_tile_cache_lru: Dictionary = {}
var online_voice_rejection_count := 0
var voice_enabled = false
var voice_sequence = 0
var voice_peak = 0.0
var game_render_queued = false
var game_render_dirty_flags := 0
var game_render_priority := 0
var last_game_render_msec = 0
var game_render_request_revision := 0
var runtime_shutdown_requested = false
var runtime_delay_timers: Array[Timer] = []
var runtime_delay_timer_pool: Array[Timer] = []
var runtime_delay_timer_pool_hits := 0
var runtime_delay_timer_pool_misses := 0
var next_online_poll_msec = 0
var next_voice_capture_msec := 0
var next_update_progress_msec = 0
var safe_area_margins := Vector4(0.0, 0.0, 0.0, 0.0)
var safe_area_test_margins_override := Vector4(-1.0, -1.0, -1.0, -1.0)
var effective_viewport_cached_size := Vector2.ZERO
var effective_viewport_cached_frame := -1
var safe_content_cached_viewport := Vector2.ZERO
var safe_content_cached_margins := Vector4(-1.0, -1.0, -1.0, -1.0)
var safe_content_cached_size := Vector2.ZERO
var game_table_cached_viewport := Vector2.ZERO
var game_table_cached_margins := Vector4(-1.0, -1.0, -1.0, -1.0)
var game_table_cached_size := Vector2.ZERO
var fx_layer: Control
var fx_turn_pulse: Control
var fx_turn_glow: Control
var fx_turn_pulse_tween: Tween
var fx_burst_root: Control
var fx_burst_label: Label
var fx_burst_rings: Array[Control] = []
var fx_burst_flash: Control
var fx_burst_tween: Tween
var fx_ripple_root: Control
var fx_ripple_rings: Array[Control] = []
var fx_ripple_tween: Tween
var transition_overlay: Control
var transition_tween: Tween
var transition_pending_callback: Callable
var transition_active := false
var screen_tweens: Array[Tween] = []
var screen_tween_generations: Dictionary = {}
var screen_tweens_by_id: Dictionary = {}
var screen_tween_owner_index: Dictionary = {}
var screen_tween_indices: Dictionary = {}
var focus_registry_cache: Dictionary = {}
var focus_registry_lru: Dictionary = {}
var focus_registry_generation := -1
var battle_hud_control_index: Dictionary = {}
var battle_hud_control_root_id := 0
var last_hand_render_signature := ""
var last_hand_render_state_signature := ""
var retained_battle_hand_tray: Control = null
var retained_battle_hand_signature := ""
var retained_battle_hand_state_signature := ""
var hand_render_snapshot_signature := ""
var hand_render_snapshot_state_signature := ""
var hand_render_snapshot_valid := false
var retained_battle_center: Control = null
var retained_battle_center_signature := ""
var retained_battle_atmosphere: Control = null
var retained_battle_atmosphere_signature := ""
var retained_battle_table_chrome: Dictionary = {}
var retained_battle_table_chrome_signature := ""
var retained_battle_table_surface: Control = null
var retained_battle_table_surface_signature := ""
var retained_battle_chat_action_button: Button = null
var retained_battle_chat_action_button_signature := ""
var retained_battle_round_summary_shield: Control = null
var retained_battle_round_summary_panel: Control = null
var retained_battle_round_summary_signature := ""
var retained_battle_wall_feedback_art: Control = null
var retained_battle_wall_feedback_art_signature := ""
var retained_battle_wall_remaining_badge: Control = null
var retained_battle_wall_remaining_badge_signature := ""
var retained_battle_advisor_panel: Control = null
var retained_battle_advisor_panel_signature := ""
var retained_battle_top_hud: Control = null
var retained_battle_top_hud_signature := ""
var retained_battle_action_dock: Control = null
var retained_battle_action_dock_signature := ""
var retained_battle_action_intent: Control = null
var retained_battle_action_intent_signature := ""
var retained_battle_action_bar: Container = null
var retained_battle_action_bar_signature := ""
var retained_battle_action_bar_state_signature := ""
var retained_battle_living_illustration: Control = null
var retained_battle_living_illustration_signature := ""
var retained_battle_seats: Dictionary = {}
var retained_battle_meld_lanes: Dictionary = {}
var retained_battle_wall_strips: Dictionary = {}
var retained_battle_table_log: Control = null
var retained_battle_table_log_signature := ""
var retained_battle_last_discard_marker: Control = null
var retained_battle_last_discard_marker_signature := ""
var seat_threat_fingerprint := ""
var seat_threat_root_generation := -1
var seat_threat_revisions: Dictionary = {}
var seat_threat_display_cache: Dictionary = {}
var seat_threat_display_cache_lru: Dictionary = {}
var seat_threat_display_cache_order: Array[String] = []
var ai_advisor_fingerprint := ""
var ai_advisor_root_generation := -1
var pending_claim_live_root_id := 0
var pending_claim_timer_label: Label = null
var pending_claim_warning_labels: Array[Label] = []
var pending_claim_last_timer_text := ""
var pending_claim_last_warning_text := ""
var pending_claim_display_cache_key := ""
var pending_claim_display_cache: Dictionary = {}
var hud_view_token := ""
var hud_lane_refresh_count := 0
var center_wall_view_cache: Dictionary = {}
var center_wall_view_lru: Dictionary = {}
var center_last_discard_view_cache: Dictionary = {}
var center_last_discard_view_lru: Dictionary = {}
var discard_river_foreground_layer: Control = null
var retained_battle_discard_river_art: Dictionary = {}
var retained_battle_discard_owner_overlays: Dictionary = {}
var retained_battle_discard_archive_buttons: Dictionary = {}
var retained_battle_discard_archive_focus_seat := -1
var retained_battle_discard_grids: Dictionary = {}
var discard_river_history_summary_cache: Dictionary = {}
var discard_river_history_summary_lru: Dictionary = {}
var discard_river_history_summary_cache_order: Array[String] = []
var discard_river_semantics_cache: Dictionary = {}
var discard_river_semantics_lru: Dictionary = {}
var seat_river_summary_cache: Dictionary = {}
var seat_river_summary_lru: Dictionary = {}
var tile_semantic_cache: Dictionary = {}
var tile_semantic_lru: Dictionary = {}
var tile_semantic_cache_order: Array[String] = []
var tile_array_key_cache: Dictionary = {}
var tile_array_key_cache_lru: Dictionary = {}
var hand_ban_snapshot_token := ""
var hand_ban_snapshot: Dictionary = {}
var offline_furiten_cache_key := ""
var offline_furiten_cache_value := false
var rules_section_controls: Array[Control] = []
var rules_focus_controls_cache: Array[Control] = []
var wrapped_text_layout_cache: Dictionary = {}
var wrapped_text_layout_lru: Dictionary = {}
var wrapped_text_layout_cache_order: Array[String] = []
var fitted_label_font_cache: Dictionary = {}
var fitted_label_font_lru: Dictionary = {}
var fitted_label_font_cache_order: Array[String] = []
var player_info_cache: Dictionary = {}
var player_info_cache_token := ""
var package_preview_cache: Dictionary = {}
var package_preview_cache_token := ""
var achievement_medallion_cache: Dictionary = {}
var shop_item_ids_cache: Array[String] = []
var shop_item_index_cache: Dictionary = {}
var action_dock_status_label: Label = null
var hand_tile_button_registry: Dictionary = {}
var hand_tile_button_registry_root_id := 0
var table_log_focus_generation := 0
var online_lobby_control_cache_root_id := 0
var rules_layout_revision := 0
var rules_layout_flush_generation := -1
var _ui_cjk_font: Font = null
var _ui_heading_font: Font = null
var toast_container: Control
var toast_tween: Tween
var toast_current: Control
var toast_pending_label: Label = null
var toast_mode := ""
var toast_queue: Array = []
var toast_queue_text_index: Dictionary = {}
var toast_queue_pending_count := 0
var toast_queue_pending_bytes := 0
var toast_active_minimum_dwell_msec := 0
var toast_detail_panel: Control = null
var toast_detail_focus_restore_id := 0
var game_render_delay_timer: Timer = null
var game_render_delay_mode := ""
var game_render_delay_page_generation := -1
var game_render_delay_request_revision := -1
var fx_generation := 0
var ai_shape_metrics_cache: Dictionary = {}
var ai_shape_metrics_lru_prev: Dictionary = {}
var ai_shape_metrics_lru_next: Dictionary = {}
var ai_shape_metrics_lru_head := ""
var ai_shape_metrics_lru_tail := ""
var hand_plan_features_cache: Dictionary = {}
var hand_plan_features_lru_prev: Dictionary = {}
var hand_plan_features_lru_next: Dictionary = {}
var hand_plan_features_lru_head := ""
var hand_plan_features_lru_tail := ""
var hand_plan_features_cache_hits := 0
var hand_plan_features_cache_misses := 0
var economy_load_attempted := false
var economy_file_loaded := false
var economy_transactions: Array = []
var economy_transaction_serial := 0
var economy_integrity_recovered := false

# 牌面动画系统变量 / Tile Animation System Variables
var tile_flip_animations: Dictionary = {}  # 进行中的翻转动画
var tile_flip_animation_tokens: Dictionary = {}
var tile_fly_animations: Array = []         # 进行中的飞行动画
var shared_empty_tile_stylebox: StyleBoxEmpty = null
var offline_draw_serial := 0
var fx_last_animated_draw_serial := -1

# 环境氛围动画变量 / Environmental Animation Variables
var ambient_layer: Control
var ambient_petals: Array[Control] = []
var ambient_clouds: Array[Control] = []
var ambient_particles: Array[Control] = []
var ambient_tween: Tween

# 主菜单视差与粒子闪烁变量 / Menu Parallax & Shimmer Variables
var menu_hero_art: Control
var menu_realtime_3d_stage: Control
var menu_parallax_enabled := false

const TILE_FACE_LABELS := ["E", "S", "N", "R", "Z", "F", "P"]
const NUMBER_SUIT_STARTS := [0, 9, 18]
const TILE_BASE_VALUES := [
	4.0, 6.0, 8.0, 8.0, 8.0, 8.0, 8.0, 6.0, 4.0,
	4.0, 6.0, 8.0, 8.0, 8.0, 8.0, 8.0, 6.0, 4.0,
	4.0, 6.0, 8.0, 8.0, 8.0, 8.0, 8.0, 6.0, 4.0,
	5.0, 5.0, 5.0, 5.0, 5.0, 5.0, 5.0,
]
const EMPTY_WAIT_VALUE_METRICS_TEMPLATE := {
	"discard_furiten": false,
	"score": 0.0,
	"best_tile": "",
	"best_fan": 0,
	"best_points": 0,
	"average_points": 0.0,
	"total_remaining": 0,
	"adjusted_remaining": 0.0,
	"self_discarded": [],
	"quality_penalty": 0.0,
	"quality_text": "",
}
const SHAPE_NEIGHBOR_DELTAS := [-2, -1, 1, 2]
const WALL_BACK_TILE_SIZE := Vector2(14, 19)
const WALL_VISUAL_FULL_COUNT := 92
const DISCARD_TILE_MAX_SIZE := Vector2(88, 116)  # r452 denser bottom/side porcelain cap
const DISCARD_TILE_MIN_SIZE := Vector2(34, 46)  # r451 denser floor
const DISCARD_TILE_ASPECT := 52.0 / 38.0
const DISCARD_GRID_SEPARATION := 3  # r771 reserve a stable pixel gutter between river faces
const WALL_LAYOUTS := [
	[Vector2(0.255, 0.050), Vector2(0.745, 0.095), 16, true],
	[Vector2(0.255, 0.850), Vector2(0.745, 0.895), 16, true],
	[Vector2(0.046, 0.165), Vector2(0.094, 0.795), 12, false],
	[Vector2(0.906, 0.165), Vector2(0.954, 0.795), 12, false],
]
const DISCARD_ZONES := [
		# Each river owns the inner side of its seat lane. Keep a measurable gap
		# between seat, meld, and river so visual z-order can never hide a nameplate
		# or turn an adjacent lane into a surprising click target.
	[0, Rect2(Vector2(0.320, 0.655), Vector2(0.636, 0.875)), 8],
	[2, Rect2(Vector2(0.285, 0.210), Vector2(0.715, 0.300)), 8],
		# Side rivers stop before the dedicated bottom action channel. The gap is
		# intentional: response controls must never sit on the last discard row.
	[3, Rect2(Vector2(0.235, 0.300), Vector2(0.380, 0.530)), 3],
	[1, Rect2(Vector2(0.620, 0.300), Vector2(0.765, 0.530)), 3],
]
const MELD_LAYOUTS := [
	# Bottom melds use a short horizontal lane above the bottom river. Keeping
	# the lane left of the center console leaves a real gap from both surfaces.
	[0, Rect2(Vector2(0.230, 0.545), Vector2(0.345, 0.615))],
	# Keep the vertical lanes beside the seat plaques. Their lower edge leaves a
	# separate bottom action channel while pagination preserves full meld access.
	[1, Rect2(Vector2(0.815, 0.240), Vector2(0.875, 0.600))],
	# Top melds occupy the clear upper-right lane beside the centered dark hand,
	# keeping >=12px clearance from right-seat melds and upper-right wall.
	[2, Rect2(Vector2(0.668, 0.136), Vector2(0.908, 0.203))],
	[3, Rect2(Vector2(0.125, 0.240), Vector2(0.185, 0.600))],
]
const CENTER_WIND_LABELS := ["东", "南", "西", "北"]
const CENTER_PANEL_RECT := Rect2(Vector2(0.405, 0.300), Vector2(0.595, 0.635))
const CENTER_INNER_RECT := Rect2(Vector2(0.17, 0.14), Vector2(0.83, 0.78))
const CENTER_PHASE_RIBBON_RECT := Rect2(Vector2(0.20, 0.040), Vector2(0.80, 0.125))
const CENTER_STATUS_RECT := Rect2(Vector2(0.15, 0.13), Vector2(0.85, 0.27))
const CENTER_WALL_LABEL_RECT := Rect2(Vector2(0.34, 0.255), Vector2(0.66, 0.345))
const CENTER_WALL_COUNT_RECT := Rect2(Vector2(0.33, 0.350), Vector2(0.67, 0.500))
const CENTER_LAST_LABEL_RECT := Rect2(Vector2(0.34, 0.545), Vector2(0.66, 0.635))
const CENTER_LAST_TILE_RECT := Rect2(Vector2(0.405, 0.640), Vector2(0.595, 0.900))
const CENTER_LAST_TILE_SIZE := Vector2(44, 60)
const CENTER_WIND_RECTS := [
	Rect2(Vector2(0.43, 0.778), Vector2(0.57, 0.894)),
	Rect2(Vector2(0.755, 0.415), Vector2(0.882, 0.565)),
	Rect2(Vector2(0.43, 0.110), Vector2(0.57, 0.230)),
	Rect2(Vector2(0.118, 0.415), Vector2(0.245, 0.565)),
]
const CENTER_DICE_DOT_POINTS := [
	Vector2(0.35, 0.32),
	Vector2(0.65, 0.32),
	Vector2(0.35, 0.60),
	Vector2(0.65, 0.60),
]
const CENTER_DICE_DOT_RECTS := [
	Rect2(Vector2(0.332, 0.302), Vector2(0.368, 0.338)),
	Rect2(Vector2(0.632, 0.302), Vector2(0.668, 0.338)),
	Rect2(Vector2(0.332, 0.582), Vector2(0.368, 0.618)),
	Rect2(Vector2(0.632, 0.582), Vector2(0.668, 0.618)),
]
const CENTER_INNER_FILL := Color(0.082, 0.104, 0.088, 0.800)
const CENTER_INNER_BORDER := Color(0.72, 0.62, 0.38, 0.26)
const CENTER_WALL_COUNT_COLOR := Color(0.86, 0.88, 0.72, 0.88)
const CENTER_ACTIVE_WIND_COLOR := Color(0.92, 0.76, 0.36, 0.88)
const CENTER_IDLE_WIND_COLOR := Color(0.68, 0.64, 0.46, 0.68)
const CENTER_DICE_DOT_RADIUS := 0.018
const CENTER_DICE_DOT_FILL := Color(0.60, 0.56, 0.42, 0.62)
const CENTER_DICE_DOT_BORDER := Color(0.76, 0.72, 0.58, 0.26)
# Latest-discard locators use z=50; the settlement must cover the whole table.
const ROUND_SUMMARY_SHIELD_Z_INDEX := 51
const ROUND_SUMMARY_PANEL_Z_INDEX := 52
const ROUND_SUMMARY_ACTION_Z_INDEX := 53
const TABLE_OUTER_RECT := Rect2(Vector2(0.135, 0.115), Vector2(0.865, 0.790))
const TABLE_OUTER_TEXTURE_RECT := Rect2(Vector2(0.008, 0.012), Vector2(0.992, 0.988))
const TABLE_INNER_RECT := Rect2(Vector2(0.035, 0.045), Vector2(0.965, 0.955))
const TABLE_INNER_TEXTURE_RECT := Rect2(Vector2(0.012, 0.016), Vector2(0.988, 0.984))
const SEAT_LAYOUTS := [
	[2, Rect2(Vector2(0.720, 0.134), Vector2(0.930, 0.209)), "top"],
	[3, Rect2(Vector2(0.020, 0.335), Vector2(0.115, 0.505)), "left"],
	[1, Rect2(Vector2(0.885, 0.335), Vector2(0.980, 0.505)), "right"],
	[0, Rect2(Vector2(0.020, 0.745), Vector2(0.174, 0.950)), "bottom"],
]
const TABLE_ORNAMENT_EDGES := [
	[Rect2(Vector2(0.055, 0.040), Vector2(0.945, 0.060)), Color(0.50, 0.42, 0.24, 0.36), Color(0.82, 0.76, 0.56, 0.12)],
	[Rect2(Vector2(0.055, 0.940), Vector2(0.945, 0.960)), Color(0.48, 0.40, 0.22, 0.32), Color(0.82, 0.76, 0.56, 0.12)],
	[Rect2(Vector2(0.030, 0.090), Vector2(0.048, 0.910)), Color(0.48, 0.40, 0.22, 0.28), Color(0.82, 0.76, 0.56, 0.10)],
	[Rect2(Vector2(0.952, 0.090), Vector2(0.970, 0.910)), Color(0.48, 0.40, 0.22, 0.28), Color(0.82, 0.76, 0.56, 0.10)],
]
const TABLE_CORNER_FILL := Color(0.22, 0.20, 0.15, 0.40)
const TABLE_CORNER_BORDER := Color(0.40, 0.38, 0.30, 0.10)
const TABLE_CORNER_VERTICAL_FILL := Color(0.22, 0.20, 0.15, 0.36)
const TABLE_CORNER_VERTICAL_BORDER := Color(0.40, 0.38, 0.30, 0.09)
const TABLE_CORNER_RECTS := [
	[Rect2(Vector2(0.045, 0.070), Vector2(0.100, 0.088)), Rect2(Vector2(0.045, 0.070), Vector2(0.059, 0.142))],
	[Rect2(Vector2(0.905, 0.070), Vector2(0.960, 0.088)), Rect2(Vector2(0.950, 0.070), Vector2(0.964, 0.142))],
	[Rect2(Vector2(0.045, 0.875), Vector2(0.100, 0.893)), Rect2(Vector2(0.045, 0.875), Vector2(0.059, 0.947))],
	[Rect2(Vector2(0.905, 0.875), Vector2(0.960, 0.893)), Rect2(Vector2(0.950, 0.875), Vector2(0.964, 0.947))],
]
const HAND_TILE_MAX_WIDTH := 68.0
const HAND_TILE_MIN_TOUCH_WIDTH := 46.0
const HAND_TILE_ASPECT := 1.36
const HAND_MIN_GROUP_GAP := 8.0
const HAND_DRAWN_TILE_GAP := 14.0
const HAND_TRAY_RECT := Rect2(Vector2(0.185, 0.815), Vector2(0.985, 0.985))
# Smoke-locked HAND_TRAY_RECT stays 0.185..0.985; inset the visual rosewood deck right edge cleanly to root ~0.980.
const HAND_TRAY_WOOD_DECK_RIGHT := 0.994
const HAND_TRAY_TOP_RAIL_RECT := Rect2(Vector2(0.012, 0.055), Vector2(0.988, 0.135))
const HAND_TRAY_DIVIDER_RECT := Rect2(Vector2(0.012, 0.190), Vector2(0.988, 0.218))
const HAND_TRAY_TEXT_RECT := Rect2(Vector2(0.030, 0.040), Vector2(0.760, 0.145))
const HAND_TRAY_STATE_BADGE_RECT := Rect2(Vector2(0.760, 0.040), Vector2(0.970, 0.145))
# Keep a dedicated top prompt lane above the clickable tile row while moving the
# row upward enough to preserve the minimum touch width at the compact gate.
const HAND_TRAY_TILES_RECT := Rect2(Vector2(0.015, 0.270), Vector2(0.985, 0.982))
const HAND_LAYOUT_CANDIDATES := [
	[8.0, 2],
	[6.0, 4],
	[4.0, 4],
	[3.0, 3],
	[4.0, 3],
]
const ACTION_BUTTON_MAX_WIDTH := 148.0
const ACTION_BUTTON_MEDIUM_MAX_WIDTH := 124.0
const ACTION_BUTTON_COMPACT_MAX_WIDTH := 88.0
const ACTION_BUTTON_MIN_TOUCH_WIDTH := 50.0
# Compact response choices need a finger-sized label lane while still fitting
# the two-row response budget at 960x540.
const PENDING_CLAIM_BUTTON_MIN_WIDTH := 52.0
const ACTION_BUTTON_HEIGHT := 44.0
const ACTION_BAR_DOCK_RECT := Rect2(Vector2(0.615, 0.688), Vector2(0.972, 0.792))
const ACTION_BAR_RECT := Rect2(Vector2(0.625, 0.698), Vector2(0.960, 0.782))
const PENDING_CLAIM_ACTION_BAR_DOCK_RECT := Rect2(Vector2(0.632, 0.588), Vector2(0.972, 0.790))
const PENDING_CLAIM_ACTION_BAR_RECT := Rect2(Vector2(0.640, 0.598), Vector2(0.964, 0.778))
const PENDING_CLAIM_ACTION_BAR_COMPACT_DOCK_RECT := Rect2(Vector2(0.615, 0.558), Vector2(0.972, 0.790))
const PENDING_CLAIM_ACTION_BAR_COMPACT_RECT := Rect2(Vector2(0.625, 0.568), Vector2(0.964, 0.778))
const DANGER_ACTION_BAR_DOCK_RECT := Rect2(Vector2(0.528, 0.700), Vector2(0.972, 0.792))
const DANGER_ACTION_BAR_RECT := Rect2(Vector2(0.640, 0.710), Vector2(0.960, 0.782))
# Keep the warning in the clear channel between the center surface and the
# right-seat meld lane. The full-width CTA remains below it, above the hand.
const DANGER_DISCARD_CONFIRMATION_RECT := Rect2(Vector2(0.595, 0.510), Vector2(0.770, 0.660))
const CHAT_ACTION_BUTTON_RECT := Rect2(Vector2(0.420, 0.698), Vector2(0.508, 0.782))
const TOP_HUD_BUTTON_SIZE := Vector2(56, 44)
const TOP_HUD_MODE_BADGE_RECT := Rect2(Vector2(0.018, 0.14), Vector2(0.100, 0.44))
const SAFE_CONTENT_MIN_MARGIN := Vector4(12.0, 8.0, 12.0, 10.0)
const SAFE_CONTENT_MAX_SIDE_FRACTION := 0.16
const SAFE_CONTENT_MAX_TOP_FRACTION := 0.16
const SAFE_CONTENT_MAX_BOTTOM_FRACTION := 0.18
const TOP_HUD_RECT := Rect2(Vector2(0.014, 0.014), Vector2(0.986, 0.105))
const TOP_HUD_TITLE_RECT := Rect2(Vector2(0.106, 0.10), Vector2(0.300, 0.88))
const TOP_HUD_STATUS_RECT := Rect2(Vector2(0.310, 0.10), Vector2(0.432, 0.50))
const TOP_HUD_HAND_PROGRESS_RECT := Rect2(Vector2(0.106, 0.600), Vector2(0.272, 0.975))
const TOP_HUD_SCORE_STRIP_RECT := Rect2(Vector2(0.438, 0.15), Vector2(0.686, 0.85))
const TOP_HUD_WALL_RECT := Rect2(Vector2(0.696, 0.14), Vector2(0.778, 0.86))
const TOP_HUD_SETTINGS_BUTTON_RECT := Rect2(Vector2(0.790, 0.06), Vector2(0.850, 0.94))
const TOP_HUD_BACK_BUTTON_RECT := Rect2(Vector2(0.858, 0.06), Vector2(0.916, 0.94))
const TOP_HUD_UPDATE_BUTTON_RECT := Rect2(Vector2(0.924, 0.06), Vector2(0.984, 0.94))
const SCORE_STRIP_CHIP_RECTS := [
	Rect2(Vector2(0.006, 0.0), Vector2(0.244, 1.0)),
	Rect2(Vector2(0.256, 0.0), Vector2(0.494, 1.0)),
	Rect2(Vector2(0.506, 0.0), Vector2(0.744, 1.0)),
	Rect2(Vector2(0.756, 0.0), Vector2(0.994, 1.0)),
]
const SCORE_STRIP_ACCENT_RECT := Rect2(Vector2(0.0, 0.0), Vector2(0.035, 1.0))
const SCORE_STRIP_NAME_RECT := Rect2(Vector2(0.065, 0.12), Vector2(0.405, 0.48))
const SCORE_STRIP_SCORE_RECT := Rect2(Vector2(0.430, 0.06), Vector2(0.970, 0.50))
const SCORE_STRIP_DELTA_RECT := Rect2(Vector2(0.065, 0.56), Vector2(0.970, 0.94))
# Narrow chips show the stable seat identity instead of a clipped player name.
# The compact score lane still fits a signed value such as -2.6万 at 960px.
const SCORE_STRIP_NARROW_NAME_RECT := Rect2(Vector2(0.110, 0.11), Vector2(0.350, 0.45))
const SCORE_STRIP_NARROW_SCORE_RECT := Rect2(Vector2(0.380, 0.05), Vector2(0.985, 0.48))
const SCORE_STRIP_NARROW_DELTA_RECT := Rect2(Vector2(0.065, 0.56), Vector2(0.985, 0.94))
const SEAT_STAT_RECTS := [
	Rect2(Vector2(0.39, 0.38), Vector2(0.535, 0.505)),
	Rect2(Vector2(0.550, 0.38), Vector2(0.695, 0.505)),
	Rect2(Vector2(0.39, 0.520), Vector2(0.960, 0.600)),
]
const BGM_VOLUME_DB := 0.0
const SFX_VOLUME_BOOST_DB := 2.5
const VOICE_VOLUME_DB := -2.0
const UI_RENDER_MIN_INTERVAL_MSEC := 16
const ONLINE_POLL_INTERVAL_MSEC := 33
const VOICE_CAPTURE_POLL_INTERVAL_MSEC := 50
const SAVE_FLUSH_POLL_INTERVAL_MSEC := 100
const UPDATE_PROGRESS_INTERVAL_MSEC := 120
const ANDROID_TTS_WARMUP_MSEC := 900
const ANDROID_TTS_FALLBACK_MSEC := 4200
const UPDATE_NOTES_PREVIEW_CHARS := 28
const ANDROID_TTS_RETRY_MSEC := 1400
const SPEECH_READY_RETRY_SECONDS := 0.16
const SPEECH_TILE_DELAY_SECONDS := 0.12
const SPEECH_ACTION_DELAY_SECONDS := 0.10
const SPEECH_MAX_READY_WAIT_MSEC := 7200
const SPEECH_CLIP_GAP_SECONDS := 0.34
const SPEECH_CLIP_TAIL_SECONDS := 0.12
const SHANTEN_CACHE_LIMIT := 4096
const AI_REPORT_CACHE_LIMIT := 256
const THREAT_REPORT_CACHE_LIMIT := 192
const EFFECTIVE_TILES_CACHE_LIMIT := 512
const AI_SHAPE_METRICS_CACHE_LIMIT := 64
const HAND_PLAN_FEATURES_CACHE_LIMIT := 128
const STYLE_CACHE_LIMIT := 256
const BUTTON_STYLE_SET_CACHE_LIMIT := 96
const INPUT_STYLE_SET_CACHE_LIMIT := 32
const UI_GOLD := Color(0.74, 0.56, 0.26, 0.26)
const UI_GOLD_SOFT := Color(0.68, 0.50, 0.24, 0.15)
const UI_DARK := Color(0.028, 0.074, 0.054, 0.970)
const UI_DARK_SOFT := Color(0.058, 0.150, 0.104, 0.900)
const UI_FELT := Color(0.090, 0.165, 0.122, 0.955)
const UI_FELT_LINE := Color(0.72, 0.61, 0.36, 0.12)
const UI_TEXT_MAIN := Color(0.96, 0.92, 0.80, 1.0)
const UI_TEXT_SUB := Color(0.90, 0.88, 0.76, 0.98)
const UI_TEXT_MUTED := Color(0.78, 0.76, 0.64, 0.94)
const UI_PANEL_FILL := Color(0.100, 0.205, 0.150, 0.925)
const UI_PANEL_BORDER := Color(0.64, 0.48, 0.24, 0.24)
const UI_PANEL_SHADOW := Color(0.010, 0.032, 0.022, 0.20)
const TOP_HUD_FILL := Color(0.080, 0.180, 0.128, 0.920)
const TOP_HUD_BORDER := Color(0.70, 0.52, 0.28, 0.28)
const SCORE_STRIP_FILL := Color(0.082, 0.170, 0.118, 0.860)
const SCORE_STRIP_BORDER := Color(0.60, 0.48, 0.26, 0.20)
const SCORE_STRIP_NAME_FILL := Color(0.92, 0.84, 0.62, 0.90)
const SETTINGS_PANEL_FILL := Color(0.082, 0.190, 0.132, 0.940)
const SETTINGS_PANEL_BORDER := Color(0.68, 0.56, 0.34, 0.32)
const SETTINGS_PANEL_RECT := Rect2(Vector2(0.145, 0.055), Vector2(0.855, 0.955))
const SETTINGS_TITLE_RECT := Rect2(Vector2(0.040, 0.045), Vector2(0.375, 0.155))
const SETTINGS_CLOSE_RECT := Rect2(Vector2(0.830, 0.045), Vector2(0.965, 0.135))
const SETTINGS_AUDIO_SECTION_RECT := Rect2(Vector2(0.040, 0.240), Vector2(0.488, 0.805))
const SETTINGS_PLAY_SECTION_RECT := Rect2(Vector2(0.512, 0.240), Vector2(0.960, 0.805))
const SETTINGS_MAINT_SECTION_RECT := Rect2(Vector2(0.040, 0.805), Vector2(0.960, 0.955))
const SETTINGS_SECTION_TITLE_RECT := Rect2(Vector2(0.035, 0.018), Vector2(0.300, 0.100))
const SETTINGS_SECTION_GRID_RECT := Rect2(Vector2(0.035, 0.120), Vector2(0.965, 0.985))
const SETTINGS_ROW_STATUS_RECT := Rect2(Vector2(0.045, 0.145), Vector2(0.510, 0.855))
const SETTINGS_ROW_BUTTON_RECT := Rect2(Vector2(0.595, 0.020), Vector2(0.975, 0.980))
const UI_BACKGROUND_TINT := Color(0.082, 0.180, 0.120, 0.800)

# ============================================================
# 国风雅韵主题色彩系统 / Guofeng Theme Color System
# ============================================================

# 水墨色系 / Ink Wash Colors
const INK_BLACK := Color(0.030, 0.035, 0.032, 1.0)        # 墨黑
const INK_DARK := Color(0.080, 0.095, 0.086, 1.0)         # 浓墨
const INK_MEDIUM := Color(0.145, 0.155, 0.135, 1.0)       # 淡墨
const INK_LIGHT := Color(0.28, 0.27, 0.23, 1.0)           # 极淡墨
const INK_WASH := Color(0.35, 0.32, 0.36, 0.85)           # 水墨晕染

# 朱红系 / Cinnabar Red System
const CINNABAR := Color(0.82, 0.18, 0.12, 1.0)            # 朱砂红
const VERMILION := Color(0.88, 0.28, 0.18, 1.0)           # 朱红
const ROUGE := Color(0.72, 0.22, 0.24, 1.0)               # 胭脂
const SCARLET_GLOW := Color(0.94, 0.42, 0.32, 0.92)       # 丹霞光

# 金色系 / Gold System
const GOLD_DARK := Color(0.62, 0.48, 0.18, 1.0)           # 暗金
const GOLD_PRIMARY := Color(0.88, 0.72, 0.28, 1.0)        # 正金
const GOLD_BRIGHT := Color(0.96, 0.84, 0.42, 1.0)         # 明金
const GOLD_LIGHT := Color(0.98, 0.92, 0.68, 1.0)          # 淡金
const GOLD_GLOW := Color(1.0, 0.90, 0.55, 0.85)           # 金辉

# 玉色系 / Jade System
const JADE_DARK := Color(0.12, 0.32, 0.28, 1.0)           # 墨玉
const JADE_PRIMARY := Color(0.28, 0.56, 0.48, 1.0)        # 青玉
const JADE_LIGHT := Color(0.42, 0.72, 0.62, 1.0)          # 白玉
const JADE_GLOW := Color(0.52, 0.82, 0.72, 0.88)          # 玉润

# 青花系 / Blue & White Porcelain
const PORCELAIN := Color(0.96, 0.98, 0.98, 1.0)           # 瓷白
const CELADON := Color(0.72, 0.84, 0.80, 1.0)             # 青瓷
const AZURE := Color(0.22, 0.48, 0.72, 1.0)               # 青花蓝
const AZURE_LIGHT := Color(0.42, 0.64, 0.88, 1.0)         # 淡青

# 宣纸系 / Rice Paper System
const PAPER_WARM := Color(0.98, 0.96, 0.90, 1.0)          # 宣纸暖
const PAPER_COOL := Color(0.95, 0.96, 0.94, 1.0)          # 宣纸冷
const PAPER_AGED := Color(0.94, 0.90, 0.82, 1.0)          # 古宣纸

# 祥云装饰色 / Auspicious Cloud Colors
const CLOUD_WHITE := Color(1.0, 1.0, 1.0, 0.72)           # 白云
const CLOUD_GOLD := Color(0.96, 0.88, 0.52, 0.62)         # 金云
const CLOUD_MIST := Color(0.88, 0.90, 0.92, 0.42)         # 烟云

# 国风主题面板色 / Guofeng Theme Panel Colors
const GUOFENG_PANEL_FILL := Color(0.128, 0.104, 0.074, 0.900)
const GUOFENG_PANEL_BORDER := Color(0.66, 0.48, 0.24, 0.34)
const GUOFENG_PANEL_GOLD_LINE := Color(0.86, 0.62, 0.28, 0.38)

# 国风扩展色 - 插画与氛围专用 / Guofeng Extended - Illustration & Atmosphere
const GUOFENG_PANEL_HIGHLIGHT := Color(0.158, 0.128, 0.088, 0.900)
const GUOFENG_ACCENT_JADE := Color(0.22, 0.52, 0.44, 0.88)
const GUOFENG_ACCENT_CINNABAR := Color(0.78, 0.22, 0.16, 0.88)
const GUOFENG_ACCENT_AZURE := Color(0.28, 0.48, 0.72, 0.88)
const GUOFENG_INK_WASH_LIGHT := Color(0.48, 0.44, 0.50, 0.52)
const GUOFENG_WATER_DEEP := Color(0.04, 0.08, 0.10, 0.62)
const GUOFENG_WATER_SURFACE := Color(0.08, 0.14, 0.16, 0.38)
const GUOFENG_MOON_GLOW := Color(1.0, 0.96, 0.82, 0.32)
const GUOFENG_LANTERN_WARM := Color(1.0, 0.88, 0.52, 0.22)

# 雨丝与远风景色 / Rain & Distant Scenery
const RAIN_MIST := Color(0.72, 0.78, 0.82, 0.18)
const RAIN_DROP := Color(0.88, 0.92, 0.96, 0.42)
const DISTANT_MIST := Color(0.58, 0.62, 0.68, 0.28)

# 动画 / 特效层参数。特效节点全部挂在持久化的 fx_layer 上，整桌每次 render_game
# 调用 clear_screen 时 fx_layer 不被释放，因此补间动画可以跨整桌重绘连续播放。
const FX_WIN_BURST_DURATION_MSEC := 1400
const FX_DISCARD_RIPPLE_DURATION_MSEC := 460
const FX_TURN_PULSE_PERIOD_MSEC := 1700
const FX_WIN_RING_COUNT := 3
const FX_BURST_LABEL_FONT_SIZE := 58
const FX_LAYER_Z_INDEX := 16
# Modal decisions must sit above board tiles, action docks, and transient FX.
const UI_MODAL_Z_INDEX := 70
# Toasts (and their detail sheet) must float above modal backdrops without lifting fx_layer particles.
const UI_TOAST_Z_INDEX := 85
const TRANSITION_DURATION_MSEC := 280
const HAND_SLIDE_IN_DURATION_MSEC := 220
const TOAST_DEFAULT_DURATION_MSEC := 1800
const TOAST_SLIDE_DURATION_MSEC := 220
const TOAST_MIN_DURATION_MSEC := 700
const TOAST_MAX_DURATION_MSEC := 12000
const TOAST_MAX_TEXT_LENGTH := 160
const TOAST_QUEUE_MAX_ENTRIES := 24
const TOAST_QUEUE_MAX_BYTES := 4096
const TOAST_QUEUE_MAX_REPEAT_COUNT := 999
const FX_TILE_FLIP_DURATION_MSEC := 180
const FX_SCORE_CHANGE_DURATION_MSEC := 320
const FX_CLAIM_FLY_DURATION_MSEC := 280

# 牌面动画参数 / Tile Animation Parameters
const FX_TILE_FLY_CURVE := Tween.TRANS_QUAD
const FX_TILE_FLY_EASE := Tween.EASE_OUT
const FX_TILE_CLAIM_BURST_DURATION_MSEC := 280

# 增强胜利特效参数 / Enhanced Victory Effect Parameters
const FX_WIN_PARTICLE_COUNT := 48
const FX_WIN_SPARK_COUNT := 24
const FX_WIN_DURATION_ENHANCED_MSEC := 2200
const FX_WIN_SHAKE_AMPLITUDE := 4.0
const FX_WIN_SHAKE_FREQUENCY := 12.0

# 进局发牌级联动画参数 / Deal Cascade Animation Parameters
const FX_DEAL_CASCADE_TILE_COUNT := 8
const FX_DEAL_CASCADE_DURATION_MSEC := 680
const FX_TURN_SWITCH_SLIDE_MSEC := 280

# Runtime contracts for short-lived UI work. These keep a burst of page or
# battle feedback from accumulating unbounded tweens while preserving the
# authored visual assets and completion callbacks.
const SCREEN_TWEEN_ACTIVE_BUDGET := 96
const UI_DEADLINE_POLL_INTERVAL_MSEC := 100
const GAME_RENDER_DIRTY_STATE := 1
const GAME_RENDER_DIRTY_PENDING := 2
const GAME_RENDER_DIRTY_PRIORITY := 4
const GAME_RENDER_DIRTY_HUD := 8

# 界面过渡动画参数 / Interface Transition Parameters
const TRANSITION_SLIDE_DURATION_MSEC := 350
const TRANSITION_CARD_FLIP_DURATION_MSEC := 280
const TRANSITION_STAGGER_DELAY_MSEC := 40
const TRANSITION_INK_WIPE_DURATION_MSEC := 420
const TRANSITION_DISSOLVE_DURATION_MSEC := 380

# 环境氛围动画参数 / Ambient Animation Parameters
const AMBIENT_PETAL_COUNT := 16
const AMBIENT_LEAF_COUNT := 14
const AMBIENT_CLOUD_COUNT := 5
const AMBIENT_FIREFLY_COUNT := 18
const AMBIENT_SNOWFLAKE_COUNT := 20
const AMBIENT_RAINDROP_COUNT := 28
const AMBIENT_FIREWORK_COUNT := 6

# ===== Shared UI helpers =====
func refresh_score_delta_cache() -> void:
	last_score_deltas_revision += 1
	last_score_deltas_have_change = false
	last_score_delta_max_abs = 1
	for delta in last_score_deltas:
		var value := int(delta)
		last_score_delta_max_abs = maxi(last_score_delta_max_abs, abs(value))
		if value != 0:
			last_score_deltas_have_change = true

func create_screen_tween(preserve_timing: bool = false) -> Tween:
	# Keep the registry bounded before creating the next animation. Decorative
	# work is allowed to evict the oldest active tween; the caller still receives
	# a normal Tween so completion paths remain valid.
	while screen_tweens.size() >= SCREEN_TWEEN_ACTIVE_BUDGET:
		var oldest := screen_tweens[0] as Tween
		if oldest == null or not is_instance_valid(oldest):
			screen_tweens.remove_at(0)
			continue
		oldest.kill()
		_forget_screen_tween(oldest)
	var tween := create_tween()
	var tween_id := tween.get_instance_id()
	screen_tweens.append(tween)
	screen_tweens_by_id[tween_id] = tween
	screen_tween_indices[tween_id] = screen_tweens.size() - 1
	screen_tween_generations[tween_id] = ui_page_generation
	# Reduced motion keeps the feedback node and its completion callback, but
	# resolves the visual transition immediately instead of hiding the event.
	if reduce_motion_enabled and not preserve_timing:
		tween.set_speed_scale(1000.0)
	tween.finished.connect(Callable(self, "_forget_screen_tween").bind(tween))
	return tween

func create_screen_tween_for_owner(owner: Node, preserve_timing: bool = false) -> Tween:
	var tween := create_screen_tween(preserve_timing)
	if owner != null and is_instance_valid(owner):
		var owner_id := owner.get_instance_id()
		tween.set_meta("screen_tween_owner_id", owner_id)
		var owned_ids: Array = screen_tween_owner_index.get(owner_id, [])
		owned_ids.append(tween.get_instance_id())
		screen_tween_owner_index[owner_id] = owned_ids
	return tween

func empty_tile_stylebox() -> StyleBoxEmpty:
	if shared_empty_tile_stylebox == null or not is_instance_valid(shared_empty_tile_stylebox):
		shared_empty_tile_stylebox = StyleBoxEmpty.new()
	return shared_empty_tile_stylebox

func kill_screen_tweens_for_subtree(owner: Node) -> void:
	if owner == null or not is_instance_valid(owner):
		return
	var tween_ids: Array[int] = []
	# The reverse owner registry is bounded by active tweens. Walking its owners
	# avoids a second full subtree traversal during hand/page teardown.
	for owner_id_variant in screen_tween_owner_index.keys():
		var owner_id := int(owner_id_variant)
		var registered_owner := instance_from_id(owner_id) as Node
		if registered_owner == null or not is_instance_valid(registered_owner):
			continue
		if registered_owner != owner and not owner.is_ancestor_of(registered_owner):
			continue
		for tween_id in screen_tween_owner_index.get(owner_id, []):
			tween_ids.append(int(tween_id))
	for tween_id in tween_ids:
		var tween := screen_tweens_by_id.get(tween_id, null) as Tween
		if tween == null or not is_instance_valid(tween):
			screen_tweens_by_id.erase(tween_id)
			continue
		tween.kill()
		_forget_screen_tween(tween)

func _forget_screen_tween(tween: Tween) -> void:
	if tween == null:
		return
	var tween_id := tween.get_instance_id()
	var index := int(screen_tween_indices.get(tween_id, -1))
	if index >= 0 and index < screen_tweens.size():
		var last_index := screen_tweens.size() - 1
		var last_tween := screen_tweens[last_index] as Tween
		if index != last_index:
			screen_tweens[index] = last_tween
			if last_tween != null:
				screen_tween_indices[last_tween.get_instance_id()] = index
		screen_tweens.pop_back()
	screen_tween_indices.erase(tween_id)
	screen_tweens_by_id.erase(tween_id)
	screen_tween_generations.erase(tween_id)
	var owner_id := int(tween.get_meta("screen_tween_owner_id", 0))
	if owner_id != 0:
		var owned_ids: Array = screen_tween_owner_index.get(owner_id, [])
		owned_ids.erase(tween_id)
		if owned_ids.is_empty():
			screen_tween_owner_index.erase(owner_id)
		else:
			screen_tween_owner_index[owner_id] = owned_ids

func clear_screen_tweens() -> void:
	for tween in screen_tweens:
		if tween != null and is_instance_valid(tween):
			tween.kill()
	screen_tweens.clear()
	screen_tweens_by_id.clear()
	screen_tween_indices.clear()
	screen_tween_owner_index.clear()
	screen_tween_generations.clear()

func ui_cjk_font() -> Font:
	if _ui_cjk_font != null:
		return _ui_cjk_font
	var font_file := FontFile.new()
	if font_file.load_dynamic_font(UI_CJK_FONT_PATH) != OK:
		return null
	_ui_cjk_font = font_file
	return _ui_cjk_font

func ui_heading_font() -> Font:
	if _ui_heading_font != null:
		return _ui_heading_font
	var font_file := FontFile.new()
	if font_file.load_dynamic_font(UI_HEADING_FONT_PATH) != OK:
		return ui_cjk_font()
	# A licensed serif face gives display text its Chinese book typography.
	# Dynamic names and future characters retain complete CJK coverage.
	font_file.fallbacks = [ui_cjk_font()]
	_ui_heading_font = font_file
	return _ui_heading_font

func add_background(parent: Control) -> void:
	# Utility pages own their reading surface. Keep this shared authored wash quiet
	# so a page panel does not become a second opaque full-screen scrim.
	var base = add_optional_gpt_illustration_texture(parent, "ui_soft_flash", rect_full(0.0, 0.0, 1.0, 1.0), 0.028, false)
	if base == null:
		base = make_layout_host(rect_full(0.0, 0.0, 1.0, 1.0))
		parent.add_child(base)
	base.name = "UtilityPageLowFrequencyBackdrop"

func add_menu_background(parent: Control) -> void:
	var moonlit = add_optional_gpt_illustration_texture(parent, "menu_guofeng_moonlit", rect_full(0.0, 0.0, 1.0, 1.0), 1.0, false)
	if moonlit != null:
		moonlit.name = "MenuGuofengBackdrop"
		moonlit.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		moonlit.set_meta("visual_contract", "one_authored_moonlit_garden_without_decorative_overlays")
		return
	# The bright GPT stage already contains the Chinese frame, lanterns and paper
	# center. Keep it as the sole full-screen menu scene so the reading area stays
	# light instead of being buried under a second dark felt layer.
	var bright_key := "menu_primary_3d_stage_overlay_bright"
	var bright = add_optional_gpt_illustration_texture(parent, bright_key, rect_full(0.0, 0.0, 1.0, 1.0), 0.98, false)
	if bright != null:
		bright.name = "MenuBackgroundBrightGPTStage"
		bright.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		return
	var backdrop_key := "gpt_jade_felt" if optional_gpt_illustration_texture("gpt_jade_felt") != null else "table_gpt_backdrop"
	var backdrop = make_gpt_center_crop_plate_rect(rect_full(0.0, 0.0, 1.0, 1.0), Color(0.66, 0.86, 0.66, 0.86), backdrop_key, 0.82)
	backdrop.name = "MenuBackgroundGuofengBackdrop"
	backdrop.modulate.a = 0.72
	parent.add_child(backdrop)
	var frame_key := "menu_lobby_ui_overlay" if optional_gpt_illustration_texture("menu_lobby_ui_overlay") != null else backdrop_key
	var frame = add_optional_gpt_illustration_texture(parent, frame_key, rect_full(0.0, 0.0, 1.0, 1.0), 0.05, false)
	if frame != null:
		frame.name = "MenuBackgroundReadabilityScrim"
		frame.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED

func add_rules_background(parent: Control) -> void:
	# The codex panel owns the reading frame; the page-level layer remains a quiet
	# authored wash instead of another full-screen dark bitmap.
	var codex = add_optional_gpt_illustration_texture(parent, "ui_soft_flash", rect_full(0.0, 0.0, 1.0, 1.0), 0.028, false)
	if codex == null:
		codex = make_layout_host(rect_full(0.0, 0.0, 1.0, 1.0))
		parent.add_child(codex)
	codex.name = "RulesBackgroundLowFrequencyBackdrop"

func add_battle_background(parent: Control) -> void:
	# Keep the authored wooden rim in frame even when the viewport is wider than
	# the artwork. The interior remains a quiet, continuous surface under play.
	var use_composed_table := false
	var table: TextureRect = null
	if not high_contrast_enabled:
		table = add_optional_gpt_illustration_texture(parent, "table_scholar_archive_composed", rect_full(0.0, 0.0, 1.0, 1.0), 1.0, false)
		use_composed_table = table != null
	if table == null:
		table = add_optional_gpt_illustration_texture(parent, "table_scholar_archive", rect_full(0.0, 0.0, 1.0, 1.0), 1.0, false)
	if table == null:
		table = add_optional_gpt_illustration_texture(parent, "table_gpt_backdrop_bright", rect_full(0.0, 0.0, 1.0, 1.0), 1.0, false)
	if table != null:
		table.name = "OfflineBattleBrightGPTTable"
		if TABLE_CINEMATIC_LIGHTING_SHADER != null and not high_contrast_enabled:
			var table_mat := ShaderMaterial.new()
			table_mat.shader = TABLE_CINEMATIC_LIGHTING_SHADER
			table_mat.set_shader_parameter("exposure", 1.05)
			table_mat.set_shader_parameter("center_lift", 0.14)
			table_mat.set_shader_parameter("edge_falloff", 0.16)
			table_mat.set_shader_parameter("key_light_pos", Vector2(0.50, 0.40))
			table_mat.set_shader_parameter("key_light_radius", 0.58)
			table_mat.set_shader_parameter("key_tint", Vector3(1.0, 0.95, 0.84))
			table_mat.set_shader_parameter("felt_saturation", 1.07)
			table_mat.set_shader_parameter("shadow_tint", Vector3(0.015, 0.045, 0.035))
			table.material = table_mat
			table.set_meta("cinematic_lighting_shader", true)
		if use_composed_table:
			# Wave 21 perf: table_scholar_jade_composed_gpt.png pre-composites the 4 static
			# GPT tabletop overlays offline, removing ~4x screen software overdraw per frame.
			return
		var felt_vignette_tex := guofeng_table_felt_ambient_vignette_texture()
		if felt_vignette_tex != null and not high_contrast_enabled:
			# Wave 15 / Wave 20 perf: GPT overhead-lamp falloff over the felt perimeter
			# using NinePatchRect(draw_center=false) at exact 0-alpha interior margins
			# so the bright center felt skips software overdraw at 1920x1080.
			var felt_vignette := NinePatchRect.new()
			felt_vignette.name = "BattleFeltAmbientVignette"
			felt_vignette.texture = felt_vignette_tex
			felt_vignette.draw_center = false
			felt_vignette.patch_margin_left = 380
			felt_vignette.patch_margin_right = 380
			felt_vignette.patch_margin_top = 225
			felt_vignette.patch_margin_bottom = 225
			felt_vignette.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			felt_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
			felt_vignette.modulate = Color(1.0, 1.0, 1.0, 0.50)
			apply_rect(felt_vignette, rect_full(0.015, 0.025, 0.985, 0.975))
			parent.add_child(felt_vignette)
		var felt_brocade_tex := guofeng_table_felt_brocade_aura_texture()
		if felt_brocade_tex != null and not high_contrast_enabled:
			# Wave 19: whisper-subtle Song cloud-water brocade silk watermark woven across
			# the emerald felt so the tabletop feels hand-crafted without lowering tile contrast.
			var felt_brocade := TextureRect.new()
			felt_brocade.name = "BattleFeltBrocadeOverlay"
			felt_brocade.texture = felt_brocade_tex
			felt_brocade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			felt_brocade.stretch_mode = TextureRect.STRETCH_SCALE
			felt_brocade.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			felt_brocade.mouse_filter = Control.MOUSE_FILTER_IGNORE
			felt_brocade.modulate = Color(1.0, 0.98, 0.90, 0.36)
			apply_rect(felt_brocade, rect_full(0.025, 0.040, 0.975, 0.960))
			parent.add_child(felt_brocade)
		var rim_shadow_tex := guofeng_table_rim_inner_shadow_texture()
		if rim_shadow_tex != null and not high_contrast_enabled:
			# Wave 20: hollow GPT inner-recess cast shadow hugging the exact inner bevel
			# of the carved rosewood rim; NinePatchRect(draw_center=false) skips the >84%
			# pure-zero interior so 1920x1080 software raster stays fast with 0 visual diff.
			var rim_shadow := NinePatchRect.new()
			rim_shadow.name = "BattleTableRimInnerShadow"
			rim_shadow.texture = rim_shadow_tex
			rim_shadow.draw_center = false
			rim_shadow.patch_margin_left = 64
			rim_shadow.patch_margin_right = 52
			rim_shadow.patch_margin_top = 64
			rim_shadow.patch_margin_bottom = 42
			rim_shadow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			rim_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
			rim_shadow.modulate = Color(1.0, 1.0, 1.0, 0.78)
			apply_rect(rim_shadow, rect_full(0.0155, 0.0275, 0.9845, 0.9725))
			parent.add_child(rim_shadow)
		var brass_tex := guofeng_table_corner_brass_texture()
		if brass_tex != null and not high_contrast_enabled:
			var brass_host := TextureRect.new()
			brass_host.name = "TableCornerBrassMounts"
			brass_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
			apply_rect(brass_host, rect_full(0.004, 0.006, 0.996, 0.994))
			parent.add_child(brass_host)
			configure_guofeng_button_slice(brass_host, true, 84, 0.62, brass_tex, false)
			var brass_edges := brass_host.get_node_or_null("AuthoredBitmapEdges") as NinePatchRect
			if brass_edges != null:
				brass_edges.draw_center = false
				brass_edges.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
				brass_edges.self_modulate = Color(1.06, 1.00, 0.88, 0.92)
		return
	var battle_key := "gpt_jade_felt" if optional_gpt_illustration_texture("gpt_jade_felt") != null else "table_gpt_backdrop"
	var battle_scene = make_gpt_center_crop_plate_rect(rect_full(0.0, 0.0, 1.0, 1.0), Color(0.62, 0.82, 0.62, 0.84), battle_key, 0.82)
	battle_scene.name = "OfflineBattleGuofengBackdrop"
	battle_scene.modulate.a = 0.22
	parent.add_child(battle_scene)
	var frame_key := "table_gpt_backdrop" if optional_gpt_illustration_texture("table_gpt_backdrop") != null else battle_key
	var frame = add_optional_gpt_illustration_texture(parent, frame_key, rect_full(0.0, 0.0, 1.0, 1.0), 0.05, false)
	if frame != null:
		frame.name = "OfflineBattleGuofengFrame"
		frame.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED

func add_texture(parent: Control, texture: Texture2D, rect: Rect2, alpha: float) -> TextureRect:
	var tex = TextureRect.new()
	tex.texture = texture
	tex.modulate = Color(1, 1, 1, alpha)
	tex.stretch_mode = TextureRect.STRETCH_SCALE
	tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	apply_rect(tex, rect)
	parent.add_child(tex)
	return tex

func illustration_texture(name: String) -> Texture2D:
	return illustration_textures.get(name, null)

func optional_gpt_illustration_texture(name: String) -> Texture2D:
	return optional_gpt_illustration_textures.get(name, null)

func load_illustration_texture(path: String) -> Texture2D:
	if path.strip_edges() == "":
		return null
	if loaded_texture_cache.has(path):
		return loaded_texture_cache[path] as Texture2D
	if failed_texture_cache.has(path):
		return null
	if not imported_texture_artifact_ready(path):
		failed_texture_cache[path] = true
		return null
	var imported = ResourceLoader.load(path, "Texture2D")
	var texture := imported as Texture2D if imported is Texture2D else null
	if texture != null:
		loaded_texture_cache[path] = texture
		failed_texture_cache.erase(path)
	else:
		failed_texture_cache[path] = true
	return texture

func imported_texture_artifact_ready(path: String) -> bool:
	if not ResourceLoader.exists(path):
		return FileAccess.file_exists(ProjectSettings.globalize_path(path))
	var import_path := path + ".import"
	if not FileAccess.file_exists(import_path):
		# Exported PCK resources are remapped internally and do not expose .import.
		return true
	var import_cfg := ConfigFile.new()
	if import_cfg.load(import_path) != OK:
		return false
	for remap_key in ["path", "path.etc2", "path.astc", "path.s3tc", "path.bptc"]:
		var imported_path := str(import_cfg.get_value("remap", remap_key, ""))
		if imported_path != "" and FileAccess.file_exists(ProjectSettings.globalize_path(imported_path)):
			return true
	return false

func add_illustration_texture(parent: Control, name: String, rect: Rect2, alpha: float = 1.0, keep_aspect: bool = false) -> TextureRect:
	var texture = illustration_texture(name)
	if texture == null:
		return null
	var tex = TextureRect.new()
	tex.name = "IllustrationTexture_%s" % name
	tex.texture = texture
	tex.modulate = Color(1.0, 1.0, 1.0, alpha)
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED if keep_aspect else TextureRect.STRETCH_SCALE
	tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	apply_rect(tex, rect)
	parent.add_child(tex)
	return tex

func _guofeng_modal_side_trim_atlas(is_right: bool) -> Texture2D:
	var frame_tex: Texture2D = optional_gpt_illustration_texture("guofeng_card_frame_gpt")
	if frame_tex == null:
		return null
	var src_size: Vector2 = frame_tex.get_size()
	if src_size.x < 32.0 or src_size.y < 320.0:
		return null
	var cache_key: String = "%s|modal_side_trim_%s" % [str(frame_tex.get_instance_id()), "r" if is_right else "l"]
	if gpt_center_crop_cache.has(cache_key):
		touch_cache_key(gpt_center_crop_lru, cache_key)
		return gpt_center_crop_cache[cache_key] as Texture2D
	var atlas := AtlasTexture.new()
	atlas.atlas = frame_tex
	var x_pos: float = maxf(0.0, src_size.x - 6.0) if is_right else 2.0
	atlas.region = Rect2(Vector2(x_pos, 160.0), Vector2(5.0, maxf(64.0, src_size.y - 320.0)))
	gpt_center_crop_cache[cache_key] = atlas
	touch_cache_key(gpt_center_crop_lru, cache_key)
	while gpt_center_crop_cache.size() > GPT_CENTER_CROP_CACHE_LIMIT:
		evict_cache_key(gpt_center_crop_lru, gpt_center_crop_cache)
	return atlas


func apply_guofeng_modal_side_trim(paper: TextureRect) -> void:
	if paper == null or not is_instance_valid(paper):
		return
	var left_tex: Texture2D = _guofeng_modal_side_trim_atlas(false)
	var right_tex: Texture2D = _guofeng_modal_side_trim_atlas(true)
	if left_tex == null or right_tex == null:
		return
	var trim_w: float = 4.0 if is_wide_desktop_viewport() else 3.0
	var trim_alpha: float = 0.92 if high_contrast_enabled else 0.72
	for side_idx in range(2):
		var is_right: bool = side_idx == 1
		var trim_name: String = "GuofengSideTrimRight" if is_right else "GuofengSideTrimLeft"
		var trim: TextureRect = paper.get_node_or_null(trim_name) as TextureRect
		if trim == null:
			trim = TextureRect.new()
			trim.name = trim_name
			trim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			trim.stretch_mode = TextureRect.STRETCH_SCALE
			trim.mouse_filter = Control.MOUSE_FILTER_IGNORE
			paper.add_child(trim)
		trim.texture = right_tex if is_right else left_tex
		trim.modulate = Color(1.0, 1.0, 1.0, trim_alpha)
		trim.anchor_left = 1.0 if is_right else 0.0
		trim.anchor_right = 1.0 if is_right else 0.0
		trim.anchor_top = 0.0
		trim.anchor_bottom = 1.0
		trim.offset_left = -trim_w if is_right else 0.0
		trim.offset_right = 0.0 if is_right else trim_w
		trim.offset_top = 4.0
		trim.offset_bottom = -4.0
		trim.visible = true


func add_optional_gpt_illustration_texture(parent: Control, name: String, rect: Rect2, alpha: float = 1.0, keep_aspect: bool = false) -> TextureRect:
	var texture = optional_gpt_illustration_texture(name)
	if texture == null:
		return null
	var tex = TextureRect.new()
	tex.name = "OptionalGPTIllustrationTexture_%s" % name
	tex.texture = texture
	tex.modulate = Color(1.0, 1.0, 1.0, alpha)
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED if keep_aspect else TextureRect.STRETCH_SCALE
	tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	apply_rect(tex, rect)
	parent.add_child(tex)
	if name == "settings_readable_gpt" and absf(rect.size.x - rect.position.x) >= 0.25 and absf(rect.size.y - rect.position.y) >= 0.20:
		apply_guofeng_modal_side_trim(tex)
	return tex

func add_optional_gpt_atlas_texture(parent: Control, name: String, region: Rect2, rect: Rect2, alpha: float = 1.0, keep_aspect: bool = false) -> TextureRect:
	var source_texture = optional_gpt_illustration_texture(name)
	if source_texture == null:
		return null
	var atlas := AtlasTexture.new()
	atlas.atlas = source_texture
	atlas.region = region
	var tex = TextureRect.new()
	tex.name = "OptionalGPTAtlasTexture_%s" % name
	tex.texture = atlas
	tex.modulate = Color(1.0, 1.0, 1.0, alpha)
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED if keep_aspect else TextureRect.STRETCH_SCALE
	tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	apply_rect(tex, rect)
	parent.add_child(tex)
	return tex


func _gpt_quiet_chrome_source(texture: Texture2D, plate_key: String) -> Texture2D:
	# Small controls should borrow a center crop from one authored GPT plate. This
	# preserves bitmap provenance while preventing a full decorative frame from
	# repeating across every button, rail, and status chip.
	if texture == null:
		return null
	var quiet_keys := [
		"ui_dark_scrim",
		"ui_jade_reading_plate",
		"ui_seat_info_plate",
		"ui_button_face_plate",
		"ui_confirm_sheet_plate",
		"ui_menu_card_face",
		"ui_shop_row_plate",
		"ui_settings_section_plate",
		"ui_online_form_field",
		"ui_meld_pad",
		"ui_route_rail_plate",
		"ui_meter_rail_plate",
		"ui_meter_fill_plate",
		"ui_progress_signal_strip",
		"ui_action_role_rail",
		"ui_ornament_tick_strip",
		"ui_hand_tray_state_chip",
	]
	if not quiet_keys.has(plate_key):
		return texture
	var quiet_source := optional_gpt_illustration_texture("ui_dark_scrim")
	if quiet_source == null:
		return texture
	return gpt_center_crop_texture(quiet_source, "ui_dark_scrim_quiet", 0.14)


func make_layout_host(rect: Rect2) -> Control:
	# Invisible layout host — never paints program ColorRect slabs.
	var host = Control.new()
	host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	apply_rect(host, rect)
	return host


func _gpt_plate_texture_for_rect(texture: Texture2D, plate_key: String, rect: Rect2) -> Texture2D:
	# Wide information surfaces need a quiet center from the authored bitmap;
	# stretching the decorative border into every small card makes text noisy.
	# Narrow rails and seals keep their full artwork so their edge language remains.
	var width := absf(rect.size.x - rect.position.x)
	var height := absf(rect.size.y - rect.position.y)
	if texture == null or width <= 0.0 or height <= 0.0:
		return texture
	var aspect := width / height
	var quiet_plate_keys := [
		"ui_dark_scrim",
		"ui_jade_reading_plate",
		"ui_seat_info_plate",
		"ui_button_face_plate",
		"ui_confirm_sheet_plate",
		"ui_menu_card_face",
		"ui_shop_row_plate",
		"ui_settings_section_plate",
		"ui_online_form_field",
		"ui_meld_pad",
	]
	if not quiet_plate_keys.has(plate_key) or aspect < 0.58 or aspect > 2.85 or maxf(width, height) < 0.16:
		return texture
	var crop_fraction := 0.16 if plate_key == "ui_dark_scrim" else 0.22
	var source_size := texture.get_size()
	if source_size.x <= 1.0 or source_size.y <= 1.0:
		return texture
	var cache_key: String = "%s|%s|%.3f" % [str(texture.get_instance_id()), plate_key, crop_fraction]
	if gpt_plate_atlas_cache.has(cache_key):
		touch_cache_key(gpt_plate_atlas_lru, cache_key)
		return gpt_plate_atlas_cache[cache_key] as Texture2D
	var crop_size := source_size * crop_fraction
	var atlas := AtlasTexture.new()
	atlas.atlas = texture
	atlas.region = Rect2((source_size - crop_size) * 0.5, crop_size)
	gpt_plate_atlas_cache[cache_key] = atlas
	touch_cache_key(gpt_plate_atlas_lru, cache_key)
	while gpt_plate_atlas_cache.size() > GPT_PLATE_ATLAS_CACHE_LIMIT:
		evict_cache_key(gpt_plate_atlas_lru, gpt_plate_atlas_cache)
	return atlas


func make_gpt_plate_rect(rect: Rect2, color: Color, plate_key: String = "") -> Control:
	# GPT plate (or invisible host). Never program ColorRect paint for chrome.
	if plate_key == "":
		plate_key = _gpt_plate_key_for_rect_color(rect, color)
	var texture: Texture2D = optional_gpt_illustration_texture(plate_key)
	if texture == null and plate_key != "ui_title_backplate":
		texture = optional_gpt_illustration_texture("ui_title_backplate")
	if texture == null and plate_key != "ui_jade_reading_plate":
		texture = optional_gpt_illustration_texture("ui_jade_reading_plate")
	if texture == null:
		var host = Control.new()
		host.mouse_filter = Control.MOUSE_FILTER_IGNORE
		host.set_meta("shadowless_visual_host", true)
		host.set_meta("visual_asset_contract", "authored_gpt_plate_or_layout_host")
		apply_rect(host, rect)
		return host
	var resolved_texture := _gpt_quiet_chrome_source(texture, plate_key)
	var resolved_plate_key := "ui_dark_scrim_quiet" if resolved_texture != texture else plate_key
	var tex = TextureRect.new()
	tex.set_meta("shadowless_visual_host", true)
	tex.set_meta("visual_asset_contract", "authored_gpt_plate_texture")
	tex.texture = _gpt_plate_texture_for_rect(resolved_texture, resolved_plate_key, rect)
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_SCALE
	tex.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Honor intentional alpha=0 (suppressed overlays). Only default when alpha is unset-ish negative.
	var tint_a = 0.0 if color.a <= 0.0 else clampf(color.a, 0.02, 1.0)
	tex.modulate = Color(1.0, 1.0, 1.0, 1.0)
	tex.self_modulate = Color(
		clampf(0.50 + color.r * 0.60, 0.20, 1.20),
		clampf(0.50 + color.g * 0.60, 0.20, 1.20),
		clampf(0.50 + color.b * 0.60, 0.20, 1.20),
		tint_a
	)
	apply_rect(tex, rect)
	return tex


func gpt_center_crop_texture(source: Texture2D, plate_key: String, crop_fraction: float) -> Texture2D:
	if source == null:
		return null
	var fraction := clampf(crop_fraction, 0.10, 1.0)
	var source_size := source.get_size()
	if source_size.x <= 1.0 or source_size.y <= 1.0:
		return source
	var cache_key := "%s|%s|%.3f" % [str(source.get_instance_id()), plate_key, fraction]
	if gpt_center_crop_cache.has(cache_key):
		touch_cache_key(gpt_center_crop_lru, cache_key)
		return gpt_center_crop_cache[cache_key] as Texture2D
	var crop_size := source_size * fraction
	var atlas := AtlasTexture.new()
	atlas.atlas = source
	atlas.region = Rect2((source_size - crop_size) * 0.5, crop_size)
	gpt_center_crop_cache[cache_key] = atlas
	touch_cache_key(gpt_center_crop_lru, cache_key)
	while gpt_center_crop_cache.size() > GPT_CENTER_CROP_CACHE_LIMIT:
		evict_cache_key(gpt_center_crop_lru, gpt_center_crop_cache)
	return atlas


func gpt_aspect_crop_texture(source: Texture2D, plate_key: String, target_aspect: float, crop_fraction: float = 1.0) -> Texture2D:
	if source == null:
		return null
	var fraction := clampf(crop_fraction, 0.10, 1.0)
	var source_size := source.get_size()
	if source_size.x <= 1.0 or source_size.y <= 1.0:
		return source
	if target_aspect <= 0.05:
		return gpt_center_crop_texture(source, plate_key, fraction)
	var cache_key := "%s|%s|aspect_%.3f|%.3f" % [str(source.get_instance_id()), plate_key, target_aspect, fraction]
	if gpt_center_crop_cache.has(cache_key):
		touch_cache_key(gpt_center_crop_lru, cache_key)
		return gpt_center_crop_cache[cache_key] as Texture2D
	var source_aspect := source_size.x / source_size.y
	var crop_size := Vector2.ZERO
	if target_aspect >= source_aspect:
		var w := source_size.x * fraction
		var h := w / target_aspect
		if h > source_size.y:
			h = source_size.y
			w = h * target_aspect
		crop_size = Vector2(w, h)
	else:
		var h := source_size.y * fraction
		var w := h * target_aspect
		if w > source_size.x:
			w = source_size.x
			h = w / target_aspect
		crop_size = Vector2(w, h)
	var atlas := AtlasTexture.new()
	atlas.atlas = source
	atlas.region = Rect2((source_size - crop_size) * 0.5, crop_size)
	gpt_center_crop_cache[cache_key] = atlas
	touch_cache_key(gpt_center_crop_lru, cache_key)
	while gpt_center_crop_cache.size() > GPT_CENTER_CROP_CACHE_LIMIT:
		evict_cache_key(gpt_center_crop_lru, gpt_center_crop_cache)
	return atlas


func make_gpt_center_crop_plate_rect(rect: Rect2, color: Color, plate_key: String, crop_fraction: float = 0.30) -> Control:
	var source: Texture2D = optional_gpt_illustration_texture(plate_key)
	if source == null:
		return make_layout_host(rect)
	var atlas := gpt_center_crop_texture(source, plate_key, crop_fraction)
	var tex := TextureRect.new()
	tex.texture = atlas
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_SCALE
	tex.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tex.self_modulate = Color(
		clampf(0.50 + color.r * 0.60, 0.20, 1.20),
		clampf(0.50 + color.g * 0.60, 0.20, 1.20),
		clampf(0.50 + color.b * 0.60, 0.20, 1.20),
		clampf(color.a, 0.02, 1.0)
	)
	apply_rect(tex, rect)
	if plate_key == "settings_readable_gpt" and crop_fraction >= 0.85 and absf(rect.size.x - rect.position.x) >= 0.25 and absf(rect.size.y - rect.position.y) >= 0.20:
		apply_guofeng_modal_side_trim(tex)
	return tex


func make_fullrect_overlay(color: Color, plate_key: String = "ui_dark_scrim") -> Control:
	# Full-screen overlay host; animate via modulate.a (not ColorRect.color).
	var resolved_key := plate_key
	if resolved_key == "ui_soft_flash" and optional_gpt_illustration_texture("loading_emblem_halo_gpt") != null:
		resolved_key = "loading_emblem_halo_gpt"
	var texture: Texture2D = optional_gpt_illustration_texture(resolved_key)
	if texture == null and plate_key == "ui_soft_flash":
		texture = optional_gpt_illustration_texture("ui_title_backplate")
	if texture == null and plate_key == "ui_dark_scrim":
		texture = optional_gpt_illustration_texture("ui_title_backplate")
	if texture == null:
		texture = optional_gpt_illustration_texture("ui_jade_reading_plate")
	# Full-frame generated borders are not useful as modal scrims. Use a quiet
	# center crop whenever the overlay is based on the shared dark plate.
	if resolved_key == "ui_dark_scrim" and texture != null:
		texture = gpt_center_crop_texture(texture, "ui_dark_scrim_quiet_overlay", 0.13)
	var node: Control
	if texture != null:
		var tex = TextureRect.new()
		tex.texture = texture
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_SCALE
		tex.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		node = tex
	else:
		node = Control.new()
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.set_anchors_preset(Control.PRESET_FULL_RECT)
	var a = clampf(color.a if color.a > 0.0 else 0.0, 0.0, 1.0)
	node.modulate = Color(
		clampf(color.r * 0.95 + 0.14, 0.06, 1.10),
		clampf(color.g * 0.95 + 0.14, 0.06, 1.10),
		clampf(color.b * 0.95 + 0.14, 0.06, 1.10),
		a
	)
	return node


func set_overlay_alpha(node: Control, alpha: float) -> void:
	if node == null or not is_instance_valid(node):
		return
	node.modulate.a = clampf(alpha, 0.0, 1.0)


func _gpt_plate_key_for_rect_color(rect: Rect2, color: Color) -> String:
	# Pick an existing GPT illustration plate by chrome shape / luminance.
	# Prefer dedicated denser ornaments for thin rails / fills / ticks (no program slabs).
	var w = maxf(absf(rect.size.x), 0.0001)
	var h = maxf(absf(rect.size.y), 0.0001)
	var aspect = w / h
	var lum = color.r * 0.299 + color.g * 0.587 + color.b * 0.114
	var warm_gold = color.r > 0.70 and color.g > 0.45 and color.b < 0.55 and lum >= 0.45
	var porcelain = lum >= 0.72 and color.b > 0.45 and absf(color.r - color.g) < 0.18
	if color.a <= 0.18 and lum < 0.22:
		return "ui_dark_scrim"
	# Compact gold seals / coins / medallions
	if warm_gold and aspect >= 0.75 and aspect <= 1.35 and maxf(w, h) <= 0.55:
		if optional_gpt_illustration_texture("dealer_seal") != null:
			return "dealer_seal"
		return "ui_hand_tray_state_chip"
	# Porcelain tile-like faces in animation previews
	if porcelain and aspect >= 0.55 and aspect <= 0.95:
		if optional_gpt_illustration_texture("ui_button_face_plate") != null:
			return "ui_button_face_plate"
	# Thin horizontal routes / fills / meter chrome
	if aspect >= 4.0 and h <= 0.16:
		if lum <= 0.22:
			return "ui_route_rail_plate"
		if lum >= 0.28:
			return "ui_meter_fill_plate"
		return "ui_meter_rail_plate"
	if aspect >= 5.5:
		return "ui_meter_rail_plate" if h < 0.08 else "ui_progress_signal_strip"
	if aspect >= 3.2 and aspect < 5.5:
		if h < 0.12:
			return "ui_chat_lane_plate"
		return "ui_shop_row_plate" if w >= 0.55 else "ui_button_face_plate"
	if aspect >= 1.6 and aspect < 3.2:
		return "ui_button_face_plate" if lum > 0.25 else "ui_confirm_sheet_plate"
	if aspect >= 0.70 and aspect < 1.05 and h >= 0.18:
		return "ui_menu_card_face"
	# Thin vertical ticks / rails → dedicated ornament or role rail
	if aspect <= 0.40:
		if w <= 0.05 or h <= 0.55:
			return "ui_ornament_tick_strip"
		return "ui_action_role_rail"
	# Compact gate/seal-like chrome
	if aspect >= 0.45 and aspect <= 1.35 and maxf(w, h) <= 0.12:
		return "ui_hand_tray_state_chip"
	# Soft wash / glow blobs
	if color.a <= 0.20 and aspect >= 0.8 and aspect <= 2.2:
		return "ui_soft_flash"
	if lum >= 0.62:
		return "ui_river_soft_wash"
	if lum <= 0.20:
		return "ui_jade_reading_plate"
	if lum <= 0.38:
		return "ui_seat_info_plate"
	return "ui_title_backplate"


func make_gpt_route_rail(rect: Rect2, color: Color = Color(0.006, 0.016, 0.018, 0.46)) -> Control:
	# Dedicated dark GPT trough for HUD routes / meter tracks.
	var key := "ui_route_rail_plate"
	if optional_gpt_illustration_texture(key) == null:
		key = "ui_meter_rail_plate"
	return make_gpt_plate_rect(rect, color, key)


func make_gpt_meter_fill(rect: Rect2, color: Color) -> Control:
	# Dedicated warm GPT fill bar (tint via modulate).
	var key := "ui_meter_fill_plate"
	if optional_gpt_illustration_texture(key) == null:
		key = "ui_progress_signal_strip"
	return make_gpt_plate_rect(rect, color, key)


func make_gpt_tick_strip(rect: Rect2, color: Color) -> Control:
	# One GPT ornament strip instead of multi tick ColorRect stacks.
	var key := "ui_ornament_tick_strip"
	if optional_gpt_illustration_texture(key) == null:
		key = "ui_progress_signal_strip"
	return make_gpt_plate_rect(rect, color, key)


func add_gpt_tick_strip(parent: Control, rect: Rect2, color: Color, node_name: String = "GptTickStrip") -> Control:
	var node = make_gpt_tick_strip(rect, color)
	node.name = node_name
	if parent != null and is_instance_valid(parent):
		parent.add_child(node)
	return node


func make_gpt_gate(rect: Rect2, color: Color) -> Control:
	# Compact GPT gate/seal host (roundish chrome).
	var key := "ui_hand_tray_state_chip"
	if optional_gpt_illustration_texture(key) == null:
		key = "ui_button_face_plate"
	return make_gpt_plate_rect(rect, color, key)


func make_gpt_ribbon(rect: Rect2, color: Color) -> Control:
	# Thin GPT ribbon / accent lane (horizontal).
	var key := "ui_progress_signal_strip"
	if optional_gpt_illustration_texture("ui_ornament_tick_strip") != null and absf(rect.size.y) < 0.08:
		key = "ui_ornament_tick_strip"
	return make_gpt_plate_rect(rect, color, key)


func make_gpt_edge_rail(rect: Rect2, color: Color) -> Control:
	# Vertical edge accent rail.
	var key := "ui_action_role_rail"
	if optional_gpt_illustration_texture(key) == null:
		key = "ui_ornament_tick_strip"
	return make_gpt_plate_rect(rect, color, key)


func make_panel(parent: Control, rect: Rect2, color: Color, radius: int, border: Color, shadow_size: int = 6, plate_key: String = "") -> Panel:
	# Panel is a layout host only; visual fill comes from GPT plates, not StyleBox paint.
	var panel = Panel.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	apply_rect(panel, rect)
	# Keep StyleBoxFlat for theme/luma probes (scrollbar QA), but alpha=0 so GPT plate is the only paint.
	var fill_probe = soften_panel_color(color)
	var box := StyleBoxFlat.new()
	box.bg_color = Color(fill_probe.r, fill_probe.g, fill_probe.b, 0.0)
	var rad := 8 if radius >= 900 else maxi(0, radius)
	box.set_corner_radius_all(rad)
	box.set_border_width_all(0)
	box.border_color = Color(border.r, border.g, border.b, 0.0)
	box.shadow_size = 0
	panel.add_theme_stylebox_override("panel", box)
	if plate_key == "":
		plate_key = _gpt_plate_key_for_rect_color(rect, color)
	var texture: Texture2D = optional_gpt_illustration_texture(plate_key)
	if texture == null and plate_key != "ui_title_backplate":
		texture = optional_gpt_illustration_texture("ui_title_backplate")
	if texture == null:
		texture = optional_gpt_illustration_texture("ui_jade_reading_plate")
	if texture != null:
		var resolved_texture := _gpt_quiet_chrome_source(texture, plate_key)
		var resolved_plate_key := "ui_dark_scrim_quiet" if resolved_texture != texture else plate_key
		var tex = TextureRect.new()
		tex.name = "GptPanelPlate"
		tex.texture = _gpt_plate_texture_for_rect(resolved_texture, resolved_plate_key, rect)
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_SCALE
		tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var fill_color = soften_panel_color(color)
		var tint_a = clampf(fill_color.a if fill_color.a > 0.001 else 0.55, 0.08, 1.0)
		# Keep a whisper of border warmth via slight gold lift on modulate.
		var border_lift = clampf(border.a * 0.18, 0.0, 0.18)
		tex.modulate = Color(
			clampf(0.42 + fill_color.r * 0.70 + border.r * border_lift, 0.16, 1.25),
			clampf(0.42 + fill_color.g * 0.70 + border.g * border_lift, 0.16, 1.25),
			clampf(0.42 + fill_color.b * 0.70 + border.b * border_lift, 0.16, 1.25),
			tint_a
		)
		panel.add_child(tex)
	parent.add_child(panel)
	return panel


func tint_panel_gpt_plate(panel: Control, color: Color, plate_key: String = "") -> void:
	# Re-tint existing GptPanelPlate (or attach one) without StyleBox paint.
	if panel == null or not is_instance_valid(panel):
		return
	if panel is Panel:
		var fill_probe = soften_panel_color(color)
		var box := StyleBoxFlat.new()
		box.bg_color = Color(fill_probe.r, fill_probe.g, fill_probe.b, 0.0)
		box.set_corner_radius_all(8)
		box.set_border_width_all(0)
		box.border_color = Color(0, 0, 0, 0)
		box.shadow_size = 0
		(panel as Panel).add_theme_stylebox_override("panel", box)
	var tex = panel.get_node_or_null("GptPanelPlate") as TextureRect
	if tex == null:
		var key := plate_key if plate_key != "" else "ui_hand_tray_state_chip"
		var texture: Texture2D = optional_gpt_illustration_texture(key)
		if texture == null:
			texture = optional_gpt_illustration_texture("ui_hand_tray_state_chip")
		if texture == null:
			texture = optional_gpt_illustration_texture("ui_button_face_plate")
		if texture == null:
			texture = optional_gpt_illustration_texture("ui_title_backplate")
		if texture == null:
			return
		texture = _gpt_quiet_chrome_source(texture, key)
		tex = TextureRect.new()
		tex.name = "GptPanelPlate"
		tex.texture = texture
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_SCALE
		tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		panel.add_child(tex)
		panel.move_child(tex, 0)
	var fill_color = soften_panel_color(color)
	var tint_a = clampf(fill_color.a if fill_color.a > 0.001 else 0.40, 0.08, 1.0)
	tex.modulate = Color(
		clampf(0.42 + fill_color.r * 0.70, 0.16, 1.25),
		clampf(0.42 + fill_color.g * 0.70, 0.16, 1.25),
		clampf(0.42 + fill_color.b * 0.70, 0.16, 1.25),
		tint_a
	)



func ensure_fx_ring_gpt_plate(ring: Control, color: Color, alpha: float = 0.40) -> void:
	# FX expanding rings: authored TextureRect or empty StyleBox host + GPT soft-flash plate (no border paint).
	if ring == null or not is_instance_valid(ring):
		return
	var a = clampf(alpha, 0.05, 1.0)
	var tinted := Color(
		clampf(0.45 + color.r * 0.70, 0.18, 1.25),
		clampf(0.45 + color.g * 0.70, 0.18, 1.25),
		clampf(0.45 + color.b * 0.70, 0.18, 1.25),
		a
	)
	if ring is TextureRect:
		var ring_tr := ring as TextureRect
		if ring_tr.texture == null:
			var fallback_tex: Texture2D = optional_gpt_illustration_texture("ui_soft_flash")
			if fallback_tex == null:
				fallback_tex = optional_gpt_illustration_texture("ui_hand_tray_state_chip")
			ring_tr.texture = fallback_tex
		ring_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ring_tr.stretch_mode = TextureRect.STRETCH_SCALE
		ring_tr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		ring_tr.self_modulate = tinted
		return
	if ring is Panel:
		(ring as Panel).add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	var tex = ring.get_node_or_null("GptPanelPlate") as TextureRect
	if tex == null:
		var texture: Texture2D = optional_gpt_illustration_texture("ui_soft_flash")
		if texture == null:
			texture = optional_gpt_illustration_texture("ui_hand_tray_state_chip")
		if texture == null:
			return
		tex = TextureRect.new()
		tex.name = "GptPanelPlate"
		tex.texture = texture
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_SCALE
		tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		ring.add_child(tex)
		ring.move_child(tex, 0)
	tex.modulate = tinted



func make_gpt_spark(size: Vector2, color: Color, plate_key: String = "ui_soft_flash") -> Control:
	# Alpha-clean RGBA soft glow spark host (eliminates opaque RGB square artifacts).
	var resolved_key := plate_key
	var using_rgba_halo := false
	if resolved_key == "ui_soft_flash" and optional_gpt_illustration_texture("loading_emblem_halo_gpt") != null:
		resolved_key = "loading_emblem_halo_gpt"
		using_rgba_halo = true
	var spark := make_gpt_plate_rect(Rect2(Vector2.ZERO, size), color, resolved_key)
	spark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spark.custom_minimum_size = size
	spark.pivot_offset = size * 0.5
	if using_rgba_halo and spark is TextureRect:
		var spark_tr := spark as TextureRect
		spark_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		spark_tr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		var spark_a: float = 0.0 if color.a <= 0.0 else clampf(color.a, 0.04, 1.0)
		spark_tr.self_modulate = Color(
			clampf(color.r * 0.92 + 0.12, 0.10, 1.18),
			clampf(color.g * 0.92 + 0.12, 0.10, 1.18),
			clampf(color.b * 0.92 + 0.12, 0.10, 1.18),
			spark_a
		)
	return spark


func configure_passive_container(container: Control) -> void:
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE

func touch_cache_key(lru, key: String) -> void:
	# Every bounded cache uses the same MRU policy without scanning its key list.
	if key == "":
		return
	if typeof(lru) == TYPE_ARRAY:
		# Keep the original helper contract for diagnostics and extensions.
		(lru as Array).erase(key)
		(lru as Array).append(key)
		return
	if typeof(lru) != TYPE_DICTIONARY:
		return
	var previous_map: Dictionary = lru.get("prev", {})
	var next_map: Dictionary = lru.get("next", {})
	var head := str(lru.get("head", ""))
	var tail := str(lru.get("tail", ""))
	if head == key:
		return
	if previous_map.has(key) or next_map.has(key) or tail == key:
		var previous := str(previous_map.get(key, ""))
		var next := str(next_map.get(key, ""))
		if previous != "":
			next_map[previous] = next
		else:
			head = next
		if next != "":
			previous_map[next] = previous
		else:
			tail = previous
	previous_map[key] = ""
	next_map[key] = head
	if head != "":
		previous_map[head] = key
	else:
		tail = key
	head = key
	lru["prev"] = previous_map
	lru["next"] = next_map
	lru["head"] = head
	lru["tail"] = tail

func evict_cache_key(lru: Dictionary, cache: Dictionary) -> void:
	var key := str(lru.get("tail", ""))
	if key == "":
		return
	var previous_map: Dictionary = lru.get("prev", {})
	var next_map: Dictionary = lru.get("next", {})
	var previous := str(previous_map.get(key, ""))
	var next := str(next_map.get(key, ""))
	if previous != "":
		next_map[previous] = next
	else:
		lru["head"] = next
	if next != "":
		previous_map[next] = previous
	else:
		lru["tail"] = previous
	previous_map.erase(key)
	next_map.erase(key)
	lru["prev"] = previous_map
	lru["next"] = next_map
	cache.erase(key)

func clear_cache_lru(lru: Dictionary) -> void:
	lru.clear()

func make_label(parent: Control, text: String, font_size: int, color: Color, bold: bool) -> Label:
	var label = Label.new()
	label.text = text
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", ui_cjk_font())
	label.add_theme_font_size_override("font_size", accessibility_font_size(font_size))
	label.add_theme_color_override("font_color", accessible_text_color(color))
	if bold:
		label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
		label.add_theme_constant_override("shadow_offset_x", 1)
		label.add_theme_constant_override("shadow_offset_y", 1)
	parent.add_child(label)
	if text.strip_edges() != "":
		label.set_meta("accessible_name", text.strip_edges())
		label.set_meta("ui_full_text", text.strip_edges())
	# Labels share one truncation policy so dynamic status, currency, and page copy
	# never silently lose their only identifying suffix.
	configure_clipped_label(label)
	return label

func make_heading(parent: Control, text: String, font_size: int, color: Color, bold: bool = true) -> Label:
	var label := make_label(parent, text, font_size, color, bold)
	label.add_theme_font_override("font", ui_heading_font())
	label.set_meta("typography_role", "display_heading")
	return label

func make_badge(parent: Control, rect: Rect2, text: String, font_size: int, fill: Color, border: Color, text_color: Color, plate_key: String = "") -> Control:
	# plate_key 留空时按 rect/color 自动推断；窄徽章会被判成竖导轨纹理，读数场景应显式传安静底板。
	var badge = make_panel(parent, rect, fill, 9, border, 0, plate_key)
	var label = make_label(badge, text, font_size, text_color, true)
	apply_rect(label, rect_full(0.08, 0.04, 0.92, 0.96))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	configure_clipped_label(label)
	return badge

func configure_clipped_label(label: Label) -> void:
	if label == null or not is_instance_valid(label):
		return
	label.clip_text = true
	var wrapped_line_limit := int(label.get_meta("native_wrapped_line_limit", 0))
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrapped_line_limit > 0 else TextServer.AUTOWRAP_OFF
	if wrapped_line_limit > 0:
		label.max_lines_visible = wrapped_line_limit
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	if label.tooltip_text == "" and label.text.strip_edges() != "":
		label.tooltip_text = label.text

func node_from_instance_id(node_id: int) -> Node:
	if node_id == 0:
		return null
	var object = instance_from_id(node_id)
	if object == null or not is_instance_valid(object) or not object is Node:
		return null
	return object as Node

func queue_free_node_by_id(node_id: int) -> void:
	var node = node_from_instance_id(node_id)
	if node != null:
		node.queue_free()

func queue_free_nodes_by_ids(node_ids: Array) -> void:
	for node_id in node_ids:
		queue_free_node_by_id(int(node_id))

func queue_free_named_children_by_prefix(parent_id: int, prefix: String) -> void:
	var parent = node_from_instance_id(parent_id)
	if parent == null:
		return
	for child in parent.get_children():
		if str(child.name).begins_with(prefix):
			child.queue_free()

func set_label_text_by_id(label_id: int, text: String) -> void:
	var label = node_from_instance_id(label_id) as Label
	if label != null:
		set_dynamic_label_text(label, text)

func set_dynamic_label_text(label: Label, text: String, detail: String = "") -> void:
	if label == null or not is_instance_valid(label):
		return
	var resolved_detail := detail.strip_edges() if detail.strip_edges() != "" else text.strip_edges()
	if label.text == text and str(label.get_meta("ui_full_text", "")) == resolved_detail:
		return
	label.text = text
	# Dynamic body labels must keep their wrapped policy when their state changes.
	# Reapplying the compact badge policy here used to turn a readable scrollable
	# paragraph into a single ellipsized line after the first refresh.
	if bool(label.get_meta("dynamic_wrapped_label", false)):
		label.clip_text = false
		label.clip_contents = false
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
		label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		call_deferred("refresh_wrapped_label_height", label, float(label.get_meta("wrapped_minimum_height", 0.0)), float(label.get_meta("wrapped_line_gap", 4.0)))
	else:
		configure_clipped_label(label)
	label.tooltip_text = resolved_detail
	label.set_meta("ui_full_text", resolved_detail)
	label.set_meta("accessible_name", resolved_detail)

func set_ui_full_text(control: Control, detail: String, accessible_name: String = "") -> void:
	if control == null or not is_instance_valid(control):
		return
	var resolved_detail := detail.strip_edges()
	var resolved_name := accessible_name.strip_edges()
	if resolved_detail == str(control.get_meta("ui_full_text", "")) and (resolved_name == "" or resolved_name == str(control.get_meta("accessible_name", ""))):
		return
	if resolved_detail != "":
		control.tooltip_text = resolved_detail
		control.set_meta("ui_full_text", resolved_detail)
	if resolved_name != "":
		control.set_meta("accessible_name", resolved_name)
	elif not control.has_meta("accessible_name") and resolved_detail != "":
		control.set_meta("accessible_name", resolved_detail)

func configure_ui_status(control: Control, short_text: String, detail: String, accessible_name: String, finding_id: String) -> void:
	# Dynamic status surfaces keep a compact first-frame value while retaining the
	# complete explanation for focus, touch, and assistive technology.
	if control == null or not is_instance_valid(control):
		return
	var visible_text := short_text.strip_edges()
	if control is Label or control is Button:
		if visible_text != "":
			control.text = visible_text
	set_ui_full_text(control, detail, accessible_name)
	control.set_meta("ui_short_text", visible_text)
	control.set_meta("ui_detail_available", detail.strip_edges() != "")
	mark_ui_optimization(control, finding_id)

func estimate_wrapped_text_height(text: String, available_width: float, font_size: int, line_gap: float = 4.0) -> float:
	var width := maxf(1.0, available_width)
	var glyph_width := maxf(8.0, float(font_size) * 0.98)
	var chars_per_line := maxi(1, int(floor(width / glyph_width)))
	var layout := wrapped_text_layout(text, width, font_size, line_gap, chars_per_line)
	return float(layout.get("height", 0.0))


func wrapped_text_layout(text: String, available_width: float, font_size: int, line_gap: float = 4.0, chars_per_line: int = -1) -> Dictionary:
	var width := maxf(1.0, available_width)
	var resolved_chars_per_line := chars_per_line
	if resolved_chars_per_line <= 0:
		var glyph_width := maxf(8.0, float(font_size) * 0.98)
		resolved_chars_per_line = maxi(1, int(floor(width / glyph_width)))
	var cache_key := "%d|%d|%d|%d|%d" % [text.hash(), text.length(), int(round(width)), font_size, int(round(line_gap * 100.0))]
	var cached: Variant = wrapped_text_layout_cache.get(cache_key, null)
	if cached != null:
		touch_cache_key(wrapped_text_layout_lru, cache_key)
		return cached
	var line_count := 0
	for paragraph in text.replace("\r", "").split("\n", true):
		line_count += maxi(1, int(ceil(float(str(paragraph).length()) / float(resolved_chars_per_line))))
	var line_height := maxf(18.0, float(font_size) * 1.42)
	var result := {
		"line_count": line_count,
		"height": float(line_count) * line_height + float(maxi(0, line_count - 1)) * line_gap + 4.0,
	}
	if wrapped_text_layout_cache.is_empty():
		clear_cache_lru(wrapped_text_layout_lru)
	wrapped_text_layout_cache[cache_key] = result
	touch_cache_key(wrapped_text_layout_lru, cache_key)
	while wrapped_text_layout_cache.size() > 128:
		evict_cache_key(wrapped_text_layout_lru, wrapped_text_layout_cache)
	return result

func configure_wrapped_label(label: Label, available_width: float = 0.0, minimum_height: float = 0.0, line_gap: float = 4.0) -> void:
	if label == null or not is_instance_valid(label):
		return
	label.clip_text = false
	label.clip_contents = false
	label.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	label.set_meta("dynamic_wrapped_label", true)
	label.set_meta("wrapped_minimum_height", minimum_height)
	label.set_meta("wrapped_line_gap", line_gap)
	label.set_meta("wrapped_text_length", label.text.length())
	if label.tooltip_text == "" and label.text.strip_edges() != "":
		label.tooltip_text = label.text
	var width := available_width
	if width <= 1.0:
		width = label.size.x
	if width > 1.0:
		var font_size := label.get_theme_font_size("font_size")
		label.custom_minimum_size.y = maxf(minimum_height, estimate_wrapped_text_height(label.text, width, font_size, line_gap))
	else:
		label.custom_minimum_size.y = maxf(label.custom_minimum_size.y, minimum_height)
		call_deferred("refresh_wrapped_label_height", label, minimum_height, line_gap)

func refresh_wrapped_label_height(label: Label, minimum_height: float = 0.0, line_gap: float = 4.0) -> void:
	if label == null or not is_instance_valid(label) or not bool(label.get_meta("dynamic_wrapped_label", false)):
		return
	if bool(label.get_meta("native_wrapped_height", false)):
		return
	var width := label.size.x
	if width <= 1.0 and label.get_parent() is Control:
		width = (label.get_parent() as Control).size.x
	if width <= 1.0:
		return
	var font_size := label.get_theme_font_size("font_size")
	var glyph_width := maxf(8.0, float(font_size) * 0.98)
	var chars_per_line := maxi(1, int(floor(width / glyph_width)))
	var layout := wrapped_text_layout(label.text, width, font_size, line_gap, chars_per_line)
	var next_height := maxf(minimum_height, float(layout.get("height", 0.0)))
	if not is_equal_approx(label.custom_minimum_size.y, next_height):
		label.custom_minimum_size.y = next_height
	label.set_meta("wrapped_line_count", int(layout.get("line_count", 0)))

func make_body_label(parent: Control, text: String, font_size: int, color: Color, bold: bool, available_width: float = 0.0, minimum_height: float = 0.0, line_gap: float = 4.0) -> Label:
	# Long-form copy has an explicit, measurable layout contract. Callers can pass
	# zero width when the parent is container-managed; the deferred refresh then
	# measures the final width after anchors have resolved.
	var label := make_label(parent, text, font_size, color, bold)
	configure_wrapped_label(label, available_width, minimum_height, line_gap)
	return label

func fit_label_font_size(label: Label, available_width: float, preferred_size: int, minimum_size: int = 10) -> int:
	if label == null or not is_instance_valid(label):
		return preferred_size
	var resolved := maxi(minimum_size, preferred_size)
	var width := maxf(1.0, available_width)
	var font := label.get_theme_font("font")
	var text := label.text.strip_edges()
	var cache_key := "%d|%d|%d|%d|%d" % [text.hash(), text.length(), int(round(width)), preferred_size, minimum_size]
	if fitted_label_font_cache.has(cache_key):
		var cached_size := int(fitted_label_font_cache[cache_key])
		touch_cache_key(fitted_label_font_lru, cache_key)
		if int(label.get_meta("fitted_font_size", -1)) != cached_size:
			label.add_theme_font_size_override("font_size", cached_size)
			label.set_meta("fitted_font_size", cached_size)
		return cached_size
	var measured_width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, resolved).x if font != null else float(text.length()) * float(resolved) * 0.98
	while measured_width + 8.0 > width and resolved > minimum_size:
		resolved -= 1
		measured_width = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, resolved).x if font != null else float(text.length()) * float(resolved) * 0.98
	if fitted_label_font_cache.is_empty():
		clear_cache_lru(fitted_label_font_lru)
	fitted_label_font_cache[cache_key] = resolved
	touch_cache_key(fitted_label_font_lru, cache_key)
	while fitted_label_font_cache.size() > 128:
		evict_cache_key(fitted_label_font_lru, fitted_label_font_cache)
	if int(label.get_meta("fitted_font_size", -1)) != resolved:
		label.add_theme_font_size_override("font_size", resolved)
		label.set_meta("fitted_font_size", resolved)
	return resolved

func configure_line_edit_input(edit: LineEdit, field_label: String = "", max_length: int = -1, keyboard_type: int = LineEdit.KEYBOARD_TYPE_DEFAULT) -> void:
	if edit == null or not is_instance_valid(edit):
		return
	edit.focus_mode = Control.FOCUS_ALL
	edit.virtual_keyboard_type = keyboard_type
	edit.clear_button_enabled = not bool(edit.get_meta("native_clear_proxy", false))
	edit.select_all_on_focus = false
	edit.context_menu_enabled = true
	if max_length > 0:
		edit.max_length = max_length
	if edit.tooltip_text == "" and field_label != "":
		edit.tooltip_text = "编辑%s" % field_label
	edit.set_meta("ui_input_field", field_label)
	if field_label != "":
		edit.set_meta("accessible_name", field_label)
		edit.set_meta("ui_full_text", edit.text)
		edit.set_meta("ui_input_caption", field_label)
		edit.set_meta("ui_value_length", edit.text.length())
	edit.set_meta("ui_min_touch_target", UI_MIN_TOUCH_TARGET)
	if edit.custom_minimum_size.y < UI_MIN_TOUCH_TARGET:
		edit.custom_minimum_size.y = UI_MIN_TOUCH_TARGET
	if not bool(edit.get_meta("ui_input_metrics_connected", false)):
		edit.text_changed.connect(func(value: String) -> void:
			if not is_instance_valid(edit):
				return
			edit.set_meta("ui_value_length", value.length())
			edit.set_meta("ui_value_has_text", not value.strip_edges().is_empty())
		)
		edit.set_meta("ui_input_metrics_connected", true)
	mark_ui_optimization(edit, "F-385")

func add_line_edit_clear_proxy(parent: Control, edit: LineEdit, proxy_name: String, clear_callback: Callable = Callable()) -> Button:
	if parent == null or edit == null or not is_instance_valid(parent) or not is_instance_valid(edit):
		return null
	# Native clear glyphs do not provide a stable touch rect across themes. The
	# proxy owns the full target while the LineEdit keeps text selection/focus.
	edit.clear_button_enabled = false
	edit.set_meta("native_clear_proxy", true)
	var clear_ink := Color(0.24, 0.34, 0.28, 0.88)
	var proxy := make_icon_button("x", clear_ink, 15)
	proxy.name = proxy_name
	proxy.flat = true
	var clear_face := proxy.get_node_or_null("GptButtonFacePlate")
	if clear_face != null:
		proxy.remove_child(clear_face)
		clear_face.queue_free()
	var clear_empty := StyleBoxEmpty.new()
	for style_key in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		proxy.add_theme_stylebox_override(style_key, clear_empty)
	proxy.set_meta("guofeng_button_font_color", clear_ink)
	proxy.add_theme_color_override("font_color", clear_ink)
	proxy.add_theme_color_override("font_hover_color", Color(0.58, 0.16, 0.13, 1.0))
	proxy.add_theme_color_override("font_pressed_color", Color(0.46, 0.12, 0.10, 1.0))
	proxy.add_theme_color_override("font_focus_color", Color(0.11, 0.23, 0.18, 1.0))
	proxy.add_theme_color_override("font_disabled_color", Color(0.42, 0.46, 0.43, 0.55))
	proxy.add_theme_constant_override("outline_size", 0)
	proxy.add_theme_constant_override("shadow_offset_x", 0)
	proxy.add_theme_constant_override("shadow_offset_y", 0)
	proxy.custom_minimum_size = Vector2(UI_MIN_TOUCH_TARGET, UI_MIN_TOUCH_TARGET)
	proxy.tooltip_text = "清空%s" % str(edit.get_meta("ui_input_field", "输入内容"))
	set_ui_full_text(proxy, proxy.tooltip_text, proxy.tooltip_text)
	proxy.set_meta("clear_proxy_for", edit.name)
	proxy.set_meta("ui_min_touch_target", UI_MIN_TOUCH_TARGET)
	proxy.set_meta("clear_proxy_contract", "44px_sibling_target_restore_focus")
	proxy.focus_mode = Control.FOCUS_ALL
	parent.add_child(proxy)
	proxy.pressed.connect(func() -> void:
		if not is_instance_valid(edit):
			return
		edit.clear()
		edit.grab_focus()
		if clear_callback.is_valid():
			clear_callback.call()
	)
	var sync_proxy := func() -> void:
		if not is_instance_valid(proxy) or not is_instance_valid(edit):
			return
		var height := maxf(float(UI_MIN_TOUCH_TARGET), edit.size.y)
		proxy.position = edit.position + Vector2(maxf(0.0, edit.size.x - UI_MIN_TOUCH_TARGET), maxf(0.0, (height - UI_MIN_TOUCH_TARGET) * 0.5))
		proxy.size = Vector2(UI_MIN_TOUCH_TARGET, UI_MIN_TOUCH_TARGET)
		proxy.visible = not edit.text.strip_edges().is_empty()
		proxy.disabled = not proxy.visible
	edit.resized.connect(sync_proxy)
	parent.resized.connect(sync_proxy)
	edit.text_changed.connect(func(_value: String) -> void: sync_proxy.call())
	sync_proxy.call_deferred()
	mark_ui_optimization(proxy, "F-168")
	return proxy

func find_ui_contract_control(root: Control, node_name: String) -> Control:
	if root == null or not is_instance_valid(root) or node_name.strip_edges() == "":
		return null
	# Reuse the revision-aware object index built by the render contract pass.
	# Read its metadata directly here because the base part is parsed before the
	# render part; callers before the contract pass still use the tree fallback.
	var indexed_root_id := int(root.get_meta("ui_contract_index_root_id", 0))
	var indexed_direct_child_count := int(root.get_meta("ui_contract_index_direct_child_count", -1))
	var indexed_structure_revision := int(root.get_meta("ui_contract_index_structure_revision", -1))
	var current_structure_revision := int(root.get_meta("ui_contract_structure_revision", 0))
	var index_is_current := root.has_meta("ui_contract_control_list") and indexed_root_id == root.get_instance_id() \
		and indexed_direct_child_count == root.get_child_count() and indexed_structure_revision == current_structure_revision
	var indexed_variant = root.get_meta("ui_contract_name_index", {}) if index_is_current else {}
	var indexed_index: Dictionary = indexed_variant as Dictionary if typeof(indexed_variant) == TYPE_DICTIONARY else {}
	var indexed_control_variant = indexed_index.get(node_name, null)
	# A page refresh can queue an indexed control before the deferred delete runs.
	# Validate the object before casting it, otherwise a stale ObjectDB entry raises
	# a script error instead of falling back to the live tree search.
	if indexed_control_variant != null and is_instance_valid(indexed_control_variant):
		var indexed := indexed_control_variant as Control
		if indexed != null and (indexed == root or root.is_ancestor_of(indexed)):
			return indexed
	var found := root.find_child(node_name, true, false) as Control
	if found != null:
		var name_index: Dictionary = root.get_meta("ui_contract_name_index", {})
		name_index[node_name] = found
		root.set_meta("ui_contract_name_index", name_index)
	return found

func _make_guofeng_scrollbar_style(texture: Texture2D, tint: Color, is_vertical: bool, inset: float, is_grabber: bool, cross_half: float = 4.0, grabber_min_half: float = 16.0, authored_vertical_thumb: bool = false) -> StyleBox:
	if texture == null:
		var fallback := StyleBoxEmpty.new()
		if is_vertical:
			fallback.content_margin_left = cross_half
			fallback.content_margin_right = cross_half
			if is_grabber:
				fallback.content_margin_top = grabber_min_half
				fallback.content_margin_bottom = grabber_min_half
		else:
			fallback.content_margin_top = cross_half
			fallback.content_margin_bottom = cross_half
			if is_grabber:
				fallback.content_margin_left = grabber_min_half
				fallback.content_margin_right = grabber_min_half
		return fallback
	var box := StyleBoxTexture.new()
	box.texture = texture
	box.modulate_color = tint
	if authored_vertical_thumb and is_vertical:
		box.texture_margin_left = 0.0
		box.texture_margin_right = 0.0
		box.texture_margin_top = 14.0
		box.texture_margin_bottom = 14.0
	else:
		box.texture_margin_left = 2.0
		box.texture_margin_right = 2.0
		box.texture_margin_top = 2.0
		box.texture_margin_bottom = 2.0
	if is_vertical:
		box.expand_margin_left = -inset
		box.expand_margin_right = -inset
		box.content_margin_left = cross_half
		box.content_margin_right = cross_half
		box.content_margin_top = grabber_min_half if is_grabber else 0.0
		box.content_margin_bottom = grabber_min_half if is_grabber else 0.0
	else:
		box.expand_margin_top = -inset
		box.expand_margin_bottom = -inset
		box.content_margin_top = cross_half
		box.content_margin_bottom = cross_half
		box.content_margin_left = grabber_min_half if is_grabber else 0.0
		box.content_margin_right = grabber_min_half if is_grabber else 0.0
	return box


func style_guofeng_scrollbar(scroll_bar: ScrollBar) -> void:
	if scroll_bar == null or not is_instance_valid(scroll_bar):
		return
	var is_vertical: bool = scroll_bar is VScrollBar
	var wide_bar: bool = is_wide_desktop_viewport()
	var authored_thumb: Texture2D = guofeng_scrollbar_thumb_texture() if is_vertical else null
	var authored_track: Texture2D = guofeng_scrollbar_track_texture() if is_vertical else null
	var use_authored_thumb: bool = authored_thumb != null
	var use_authored_track: bool = authored_track != null
	var thumb_visual_w: float = (13.0 if wide_bar else 11.0) if use_authored_track else (13.0 if wide_bar else 10.0)
	var track_visual_w: float = (16.0 if wide_bar else 14.0) if use_authored_track else (8.0 if wide_bar else 6.0)
	var cross_half: float = (8.0 if wide_bar else 7.0) if use_authored_track else (6.5 if wide_bar else 5.0)
	var grabber_min_half: float = 24.0 if wide_bar else 20.0
	var width: float = maxf(scroll_bar.custom_minimum_size.x if is_vertical else scroll_bar.custom_minimum_size.y, 44.0 if scroll_bar.has_meta("ui_min_touch_target") else 0.0)
	var effective_width: float = maxf(width, maxf(thumb_visual_w, track_visual_w))
	var inset: float = maxf(0.0, (effective_width - thumb_visual_w) * 0.5)
	var track_inset: float = maxf(0.0, (effective_width - track_visual_w) * 0.5)
	var track_raw: Texture2D = optional_gpt_illustration_texture("battle_ink_plaque_20261112")
	var track_tex: Texture2D = gpt_center_crop_texture(track_raw, "scrollbar_track_quiet", 0.42) if track_raw != null else null
	var grabber_style: StyleBox
	var grabber_hl: StyleBox
	var grabber_pressed: StyleBox
	if use_authored_thumb:
		grabber_style = _make_guofeng_scrollbar_style(authored_thumb, Color(1.06, 1.08, 1.02, 1.0), is_vertical, inset, true, cross_half, grabber_min_half, true)
		grabber_hl = _make_guofeng_scrollbar_style(authored_thumb, Color(1.12, 1.12, 1.06, 1.0), is_vertical, inset, true, cross_half, grabber_min_half, true)
		grabber_pressed = _make_guofeng_scrollbar_style(authored_thumb, Color(0.94, 0.99, 0.93, 1.0), is_vertical, inset, true, cross_half, grabber_min_half, true)
	else:
		var grabber_raw: Texture2D = optional_gpt_illustration_texture("menu_ink_primary")
		var grabber_active_raw: Texture2D = optional_gpt_illustration_texture("table_gpt_backdrop_bright")
		if grabber_active_raw == null:
			grabber_active_raw = grabber_raw
		var grabber_tex: Texture2D = gpt_center_crop_texture(grabber_raw, "scrollbar_grabber_quiet", 0.42) if grabber_raw != null else null
		var grabber_active_tex: Texture2D = gpt_center_crop_texture(grabber_active_raw, "scrollbar_grabber_active_quiet", 0.42) if grabber_active_raw != null else grabber_tex
		grabber_style = _make_guofeng_scrollbar_style(grabber_tex, Color(0.92, 0.96, 0.92, 0.78), is_vertical, inset, true, cross_half, grabber_min_half, false)
		grabber_hl = _make_guofeng_scrollbar_style(grabber_active_tex, Color(1.0, 1.0, 1.0, 0.92), is_vertical, inset, true, cross_half, grabber_min_half, false)
		grabber_pressed = _make_guofeng_scrollbar_style(grabber_active_tex, Color(0.90, 0.96, 0.88, 0.98), is_vertical, inset, true, cross_half, grabber_min_half, false)
	var track_style: StyleBox
	if use_authored_track:
		track_style = _make_guofeng_scrollbar_style(authored_track, Color(1.0, 1.0, 1.0, 0.94), is_vertical, track_inset, false, cross_half, grabber_min_half, true)
	else:
		track_style = _make_guofeng_scrollbar_style(track_tex, Color(0.88, 0.92, 0.88, 0.20), is_vertical, track_inset, false, cross_half, grabber_min_half, false)
	scroll_bar.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	scroll_bar.add_theme_stylebox_override("grabber", grabber_style)
	scroll_bar.add_theme_stylebox_override("grabber_highlight", grabber_hl)
	scroll_bar.add_theme_stylebox_override("grabber_pressed", grabber_pressed)
	scroll_bar.add_theme_stylebox_override("scroll", track_style)
	scroll_bar.add_theme_stylebox_override("scroll_focus", track_style)


func configure_scroll_container(scroll: ScrollContainer, scroll_label: String = "") -> void:
	if scroll == null or not is_instance_valid(scroll):
		return
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.scroll_deadzone = max(6, int(UI_MIN_TOUCH_TARGET * 0.16))
	scroll.clip_contents = true
	scroll.focus_mode = Control.FOCUS_ALL
	if scroll_label != "":
		scroll.tooltip_text = scroll_label
	elif scroll.tooltip_text == "":
		scroll.tooltip_text = "上下滚动查看更多内容"
	scroll.set_meta("ui_scroll_view", scroll_label)
	scroll.set_meta("ui_scroll_boundary", "top")
	scroll.set_meta("ui_page_generation", ui_page_generation)
	mark_ui_optimization(scroll, "F-386")
	# Screens can refresh in place. Keep the shared keyboard route idempotent so a
	# second configuration does not multiply PageUp/PageDown handling.
	if not bool(scroll.get_meta("ui_scroll_keyboard_route_connected", false)):
		scroll.gui_input.connect(func(event: InputEvent) -> void:
			handle_scroll_container_keyboard_input(event, scroll)
		)
		scroll.set_meta("ui_scroll_keyboard_route_connected", true)
	var scroll_bar := scroll.get_v_scroll_bar()
	if scroll_bar != null:
		style_guofeng_scrollbar(scroll_bar)
	if scroll_bar != null and not bool(scroll.get_meta("ui_scroll_metrics_connected", false)):
		scroll_bar.value_changed.connect(func(value: float) -> void:
			if not is_instance_valid(scroll):
				return
			var range_value := maxf(0.0, scroll_bar.max_value - scroll_bar.page)
			scroll.set_meta("ui_scroll_position", int(round(value)))
			scroll.set_meta("ui_scroll_range", int(round(range_value)))
			scroll.set_meta("ui_scroll_boundary", "top" if value <= 0.5 else ("bottom" if value >= range_value - 0.5 else "middle"))
		)
		scroll.set_meta("ui_scroll_metrics_connected", true)
	scroll.set_meta("ui_scroll_keyboard_commands", "PageUp/PageDown/Home/End")

func mark_ui_optimization(control: Control, finding_id: String) -> void:
	if control == null or not is_instance_valid(control) or finding_id.strip_edges() == "":
		return
	var ids: Array = control.get_meta("ui_optimization_ids", [])
	if not ids.has(finding_id):
		ids.append(finding_id)
		control.set_meta("ui_optimization_ids", ids)
	if not ui_optimization_ids.has(finding_id):
		ui_optimization_ids.append(finding_id)

func handle_scroll_container_keyboard_input(event: InputEvent, scroll: ScrollContainer) -> void:
	if scroll == null or not is_instance_valid(scroll) or not event is InputEventKey:
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return
	var keycode: int = key_event.keycode if key_event.keycode != 0 else key_event.physical_keycode
	var scrollbar := scroll.get_v_scroll_bar()
	if scrollbar == null:
		return
	var scroll_range := maxf(0.0, scrollbar.max_value - scrollbar.page)
	var target := scrollbar.value
	var handled := true
	match keycode:
		KEY_UP:
			target -= maxf(1.0, float(UI_MIN_TOUCH_TARGET))
		KEY_DOWN:
			target += maxf(1.0, float(UI_MIN_TOUCH_TARGET))
		KEY_PAGEUP:
			target -= maxf(1.0, scrollbar.page)
		KEY_PAGEDOWN:
			target += maxf(1.0, scrollbar.page)
		KEY_HOME:
			target = 0.0
		KEY_END:
			target = scroll_range
		_:
			handled = false
	if not handled:
		return
	target = clampf(target, 0.0, scroll_range)
	if not is_equal_approx(target, scrollbar.value):
		scrollbar.value = target
		scroll.scroll_vertical = int(round(target))
	scroll.set_meta("ui_scroll_position", int(round(target)))
	scroll.set_meta("ui_scroll_range", int(round(scroll_range)))
	scroll.set_meta("ui_scroll_boundary", "top" if target <= 0.0 else ("bottom" if target >= scroll_range else "middle"))
	scroll.grab_focus()
	scroll.accept_event()

func make_small_button(text: String, color: Color, callback: Callable) -> Button:
	var button = make_base_button(text, callback)
	button.custom_minimum_size = Vector2(104, 44)
	button.add_theme_font_size_override("font_size", accessibility_font_size(18))
	button.set_meta("ui_button_role", "secondary_action")
	apply_button_style(button, color, 12, 2, 4)
	return button

func top_hud_button_tooltip(text: String) -> String:
	match text.strip_edges():
		"设置":
			return "打开牌局设置、音频和操作辅助"
		"返回":
			return "离开当前牌桌并返回上一层 · Esc"
		"更新":
			return "检查并下载可用更新"
	return text.strip_edges()

func style_guofeng_label(label: Label, ink_face: bool = false) -> void:
	var paper_ink := Color(0.03, 0.08, 0.05) if high_contrast_enabled else Color(0.11, 0.23, 0.18)
	var ink_text := Color(1.0, 0.98, 0.88) if high_contrast_enabled else Color(0.97, 0.93, 0.78)
	label.add_theme_color_override("font_color", ink_text if ink_face else paper_ink)
	label.add_theme_constant_override("outline_size", 0)
	label.add_theme_constant_override("shadow_offset_x", 0)
	label.add_theme_constant_override("shadow_offset_y", 0)
	label.set_meta("guofeng_text_surface", "ink" if ink_face else "paper")


func elevate_toast_container_layer(container: Control) -> void:
	if container == null or not is_instance_valid(container):
		return
	container.z_as_relative = false
	container.z_index = UI_TOAST_Z_INDEX


func position_button_focus_marker(button: Button, marker: Label) -> void:
	if button == null or marker == null or not is_instance_valid(button) or not is_instance_valid(marker):
		return
	marker.anchor_left = 0.0
	marker.anchor_right = 0.0
	var clean_text := button.text.strip_edges()
	if clean_text == "" or button.size.x <= 1.0:
		marker.offset_left = 8.0
		marker.offset_right = 20.0
		return
	var font := button.get_theme_font("font")
	var font_size := button.get_theme_font_size("font_size")
	var text_width := font.get_string_size(clean_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x if font != null else 0.0
	var text_left := (button.size.x - text_width) * 0.5
	var left := clampf(text_left - 16.0, 6.0, maxf(6.0, button.size.x - 18.0))
	marker.offset_left = left
	marker.offset_right = left + 12.0


func position_button_focus_marker_by_id(button_id: int, marker_id: int) -> void:
	var button := node_from_instance_id(button_id) as Button
	var marker := node_from_instance_id(marker_id) as Label
	if button != null and marker != null:
		position_button_focus_marker(button, marker)


func sync_guofeng_button_slice(plate_id: int) -> void:
	var plate := node_from_instance_id(plate_id) as TextureRect
	if plate == null:
		return
	var edges := plate.get_node_or_null("AuthoredBitmapEdges") as NinePatchRect
	if edges == null or not is_finite(edges.scale.x) or not is_finite(edges.scale.y) or edges.scale.x <= 0.0001 or edges.scale.y <= 0.0001:
		return
	var plate_size := plate.size
	if not is_finite(plate_size.x) or not is_finite(plate_size.y):
		return
	# Pass 7 (B5.4): snap scaled NinePatchRect inner target to exact parent bounds
	# (ceil/floor guarded) so thin outer right/bottom hairlines never clip off by 0.5px.
	var target_size := Vector2(
		floorf(maxf(0.0, plate_size.x) / edges.scale.x),
		floorf(maxf(0.0, plate_size.y) / edges.scale.y)
	)
	if is_finite(target_size.x) and is_finite(target_size.y):
		edges.size = target_size


func configure_guofeng_button_slice(plate: TextureRect, preserve_edges: bool, source_margin: int = 96, bitmap_scale: float = 0.125, slice_texture_override: Texture2D = null, keep_plate_texture: bool = false) -> void:
	var edges := plate.get_node_or_null("AuthoredBitmapEdges") as NinePatchRect
	if not preserve_edges:
		if edges != null:
			edges.visible = false
		plate.self_modulate = Color.WHITE
		return
	var source := slice_texture_override if slice_texture_override != null else plate.texture
	if source == null:
		return
	var resolved_margin: int = source_margin
	var resolved_scale: float = bitmap_scale
	var active_chamfer_tex: Texture2D = optional_gpt_illustration_texture("button_face_jiangnan_active_gpt")
	var danger_chamfer_tex: Texture2D = optional_gpt_illustration_texture("button_face_danger_cinnabar_gpt")
	var card_frame_tex: Texture2D = optional_gpt_illustration_texture("guofeng_card_frame_gpt")
	if (source == active_chamfer_tex or source == danger_chamfer_tex) and source_margin == 96 and is_equal_approx(bitmap_scale, 0.125):
		var unified: Dictionary = _guofeng_chamfer_slice_params(source)
		resolved_margin = int(unified.get("margin", 100))
		resolved_scale = float(unified.get("scale", 0.155))
	elif source == card_frame_tex and resolved_scale < 0.165:
		# Pass 7 (B5.4): guofeng_card_frame_gpt has a 6px dark outer rim; keeping
		# scale >= 0.165 guarantees a closed >=1px hairline on all 4 sides including right edge.
		resolved_scale = 0.165
	var safe_scale := maxf(0.01, resolved_scale if is_finite(resolved_scale) else 0.125)
	if edges == null:
		edges = NinePatchRect.new()
		edges.name = "AuthoredBitmapEdges"
		edges.mouse_filter = Control.MOUSE_FILTER_IGNORE
		edges.scale = Vector2(safe_scale, safe_scale)
		plate.add_child(edges)
		plate.resized.connect(Callable(self, "sync_guofeng_button_slice").bind(plate.get_instance_id()))
	else:
		edges.scale = Vector2(safe_scale, safe_scale)
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		edges.set_patch_margin(side, resolved_margin)
	edges.texture = source
	edges.region_rect = Rect2(Vector2.ZERO, source.get_size())
	edges.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	edges.visible = true
	for trim_name in ["GuofengSideTrimLeft", "GuofengSideTrimRight"]:
		var trim_node: CanvasItem = plate.get_node_or_null(str(trim_name)) as CanvasItem
		if trim_node != null:
			trim_node.visible = false
	# The existing atlas supplies every pixel. Uniform scaling keeps its frame
	# near 1px; native nine-slice stretches only the quiet center and straight edges.
	if keep_plate_texture:
		plate.self_modulate = Color(1.0, 1.0, 1.0, 0.0)
	else:
		plate.texture = null
		plate.self_modulate = Color.WHITE
	sync_guofeng_button_slice(plate.get_instance_id())


func _guofeng_chamfer_slice_params(texture: Texture2D, target_corner_px: float = 15.5) -> Dictionary:
	var source_dim := minf(texture.get_size().x, texture.get_size().y) if texture != null else 490.0
	var margin := clampi(int(round(source_dim * 0.195)), 24, 240)
	var scale := clampf(target_corner_px / maxf(1.0, float(margin)), 0.05, 0.50)
	return {"margin": margin, "scale": scale}


func _guofeng_button_tier_shadow_alpha(tier: String, ink_face: bool, is_danger: bool, hovered: bool, disabled: bool) -> float:
	if disabled:
		return 0.04 if tier in ["tab", "nav"] else 0.08
	match tier:
		"primary":
			return 0.50 if hovered else 0.42
		"tab":
			if ink_face:
				return 0.34 if hovered else 0.26
			return 0.16 if hovered else 0.08
		"nav":
			return 0.22 if hovered else 0.14
	if ink_face or is_danger:
		return 0.44 if hovered else 0.36
	return 0.32 if hovered else 0.24


func style_guofeng_primary_action(button: Button, ink_face: bool = true) -> void:
	if button == null or not is_instance_valid(button):
		return
	button.set_meta("guofeng_button_tier", "primary")
	apply_guofeng_button_face(button, ink_face)


func sync_guofeng_button_face_state(button: Button) -> void:
	if button == null or not is_instance_valid(button):
		return
	var face := button.get_node_or_null("GptButtonFacePlate") as TextureRect
	if face == null:
		return
	var action_role := str(button.get_meta("action_role", ""))
	if action_role in ["chi", "peng", "gang", "win", "pass", "safe", "advice", "voice", "menu", "next", "replay", "refresh", "action"]:
		face.modulate = Color.WHITE
		if button.has_meta("action_button_hovered"):
			button.set_meta("action_button_hovered", false)
		return
	var base_modulate: Color = button.get_meta("guofeng_button_base_modulate", Color.WHITE)
	var ink_face: bool = str(button.get_meta("guofeng_button_face_key", "")) == "menu_ink_primary" or bool(button.get_meta("guofeng_chamfer_focus_ink", false))
	var tier: String = str(button.get_meta("guofeng_button_tier", ""))
	var is_danger: bool = bool(button.get_meta("ui_danger_action", false))
	var drop_shadow := button.get_node_or_null("GuofengButtonDropShadow") as CanvasItem
	if button.disabled:
		if high_contrast_enabled:
			face.modulate = Color(
				base_modulate.r * (0.90 if ink_face else 0.96),
				base_modulate.g * (0.92 if ink_face else 0.94),
				base_modulate.b * (0.90 if ink_face else 0.90),
				0.96
			)
		elif ink_face:
			# Pass 8: cool desaturated slate-jade disabled face (unmistakably distinct from enabled jade).
			face.modulate = Color(base_modulate.r * 0.74, base_modulate.g * 0.78, base_modulate.b * 0.76, 0.84)
		else:
			# Pass 8: opaque-muted ivory disabled face so dark backdrops never bleed through text contrast.
			face.modulate = Color(base_modulate.r * 0.88, base_modulate.g * 0.86, base_modulate.b * 0.81, 0.88)
		if drop_shadow != null and not high_contrast_enabled:
			drop_shadow.modulate.a = _guofeng_button_tier_shadow_alpha(tier, ink_face, is_danger, false, true)
	else:
		face.modulate = base_modulate
		if drop_shadow != null and not high_contrast_enabled:
			drop_shadow.modulate.a = _guofeng_button_tier_shadow_alpha(tier, ink_face, is_danger, false, false)
	if button.has_meta("guofeng_chamfer_focus_enabled") and bool(button.get_meta("guofeng_chamfer_focus_enabled")):
		sync_guofeng_button_focus_visual(button, button.has_focus())


func sync_guofeng_button_hover_visual(button: Button, hovered: bool) -> void:
	if button == null or not is_instance_valid(button):
		return
	var is_top_hud: bool = button.has_meta("layout_role") and str(button.get_meta("layout_role")) == "top_hud_action"
	if button.disabled or not hovered:
		sync_guofeng_button_face_state(button)
		if is_top_hud:
			var hud_char := button.find_child("TopHudButtonCharLabel", true, false) as Label
			if hud_char != null and not button.has_focus():
				style_guofeng_label(hud_char, false)
		return
	var face := button.get_node_or_null("GptButtonFacePlate") as TextureRect
	if face == null:
		return
	var action_role := str(button.get_meta("action_role", ""))
	if action_role in ["chi", "peng", "gang", "win", "pass", "safe", "advice", "voice", "menu", "next", "replay", "refresh", "action"]:
		# Pass 7 (B6): tactile warm-gold hover luminance lift on battle/settlement action buttons.
		face.modulate = Color(1.06, 1.04, 0.99, 1.0)
		return
	var base_modulate: Color = button.get_meta("guofeng_button_base_modulate", Color.WHITE)
	var ink_face: bool = str(button.get_meta("guofeng_button_face_key", "")) == "menu_ink_primary" or bool(button.get_meta("guofeng_chamfer_focus_ink", false))
	var tier: String = str(button.get_meta("guofeng_button_tier", ""))
	var is_danger: bool = bool(button.get_meta("ui_danger_action", false))
	var lift: Color
	if tier == "primary":
		lift = Color(1.09, 1.07, 1.01, 1.0)
	elif tier == "tab" and not ink_face:
		lift = Color(1.03, 1.02, 0.99, 1.0)
	elif tier == "nav":
		lift = Color(1.04, 1.03, 0.98, 1.0)
	else:
		lift = Color(1.07, 1.06, 1.02, 1.0) if ink_face else Color(1.04, 1.03, 0.99, 1.0)
	face.modulate = Color(
		clampf(base_modulate.r * lift.r, 0.0, 1.20),
		clampf(base_modulate.g * lift.g, 0.0, 1.20),
		clampf(base_modulate.b * lift.b, 0.0, 1.18),
		base_modulate.a
	)
	if is_top_hud and not button.has_focus():
		var hud_char := button.find_child("TopHudButtonCharLabel", true, false) as Label
		if hud_char != null:
			hud_char.add_theme_color_override("font_color", Color(0.05, 0.16, 0.11, 1.0) if not high_contrast_enabled else Color(0.01, 0.05, 0.03, 1.0))
	var drop_shadow := button.get_node_or_null("GuofengButtonDropShadow") as CanvasItem
	if drop_shadow != null and not high_contrast_enabled:
		drop_shadow.modulate.a = _guofeng_button_tier_shadow_alpha(tier, ink_face, is_danger, true, false)


func mark_guofeng_danger_button(button: Button, filled_cinnabar: bool = false) -> void:
	if button == null or not is_instance_valid(button):
		return
	button.set_meta("ui_danger_action", true)
	apply_guofeng_button_face(button, filled_cinnabar)


func _make_guofeng_focus_ring_style(left_aligned: bool = false, ink_face: bool = false) -> StyleBox:
	var carved_tex := guofeng_focus_ring_carved_texture()
	if carved_tex != null:
		var carved_ring := StyleBoxTexture.new()
		carved_ring.texture = carved_tex
		carved_ring.draw_center = false
		carved_ring.modulate_color = Color(1.04, 1.01, 0.94, 1.0) if ink_face else Color(0.95, 0.87, 0.68, 1.0)
		var carved_margin: float = 18.0
		carved_ring.texture_margin_left = carved_margin
		carved_ring.texture_margin_top = carved_margin
		carved_ring.texture_margin_right = carved_margin
		carved_ring.texture_margin_bottom = carved_margin
		carved_ring.expand_margin_left = 0.0
		carved_ring.expand_margin_top = 0.0
		carved_ring.expand_margin_right = 0.0
		carved_ring.expand_margin_bottom = 0.0
		carved_ring.content_margin_left = 14.0 if left_aligned else 0.0
		carved_ring.content_margin_right = 12.0 if left_aligned else 0.0
		carved_ring.content_margin_top = 0.0
		carved_ring.content_margin_bottom = 0.0
		return carved_ring
	var focus_tex := optional_gpt_illustration_texture("focus_ring_gold_gpt")
	var use_authored_ring := focus_tex != null and minf(focus_tex.get_size().x, focus_tex.get_size().y) <= 160.0
	var border_tex := focus_tex if use_authored_ring else optional_gpt_illustration_texture("quiet_gold_accent")
	if border_tex == null:
		var fallback_empty := StyleBoxEmpty.new()
		if left_aligned:
			fallback_empty.content_margin_left = 14.0
			fallback_empty.content_margin_right = 12.0
		return fallback_empty
	var ring := StyleBoxTexture.new()
	ring.texture = border_tex
	ring.draw_center = false
	var border_px: float
	if use_authored_ring:
		var min_dim := minf(border_tex.get_size().x, border_tex.get_size().y)
		border_px = clampf(min_dim * 0.125, 8.0, 12.0)
		if high_contrast_enabled:
			ring.modulate_color = Color(1.18, 1.06, 0.80, 1.0) if ink_face else Color(1.14, 0.88, 0.34, 1.0)
		else:
			ring.modulate_color = Color.WHITE
	else:
		var tex_size := border_tex.get_size()
		if tex_size.x >= 384.0 and tex_size.y >= 384.0:
			ring.region_rect = Rect2(Vector2(64.0, 64.0), Vector2(256.0, 256.0))
		border_px = 4.0 if high_contrast_enabled else 3.0
		if high_contrast_enabled:
			ring.modulate_color = Color(1.0, 0.90, 0.36, 1.0) if ink_face else Color(0.92, 0.56, 0.06, 1.0)
		else:
			ring.modulate_color = Color(1.0, 0.84, 0.34, 0.98) if ink_face else Color(0.78, 0.42, 0.10, 0.98)
	ring.texture_margin_left = border_px
	ring.texture_margin_top = border_px
	ring.texture_margin_right = border_px
	ring.texture_margin_bottom = border_px
	ring.expand_margin_left = 0.0
	ring.expand_margin_top = 0.0
	ring.expand_margin_right = 0.0
	ring.expand_margin_bottom = 0.0
	ring.content_margin_left = 14.0 if left_aligned else 0.0
	ring.content_margin_right = 12.0 if left_aligned else 0.0
	ring.content_margin_top = 0.0
	ring.content_margin_bottom = 0.0
	return ring


func _make_guofeng_high_contrast_border_style(left_aligned: bool = false, ink_face: bool = false) -> StyleBox:
	var border_tex: Texture2D = optional_gpt_illustration_texture("quiet_gold_accent")
	if border_tex == null:
		var fallback_empty := StyleBoxEmpty.new()
		if left_aligned:
			fallback_empty.content_margin_left = 14.0
			fallback_empty.content_margin_right = 12.0
		return fallback_empty
	var border := StyleBoxTexture.new()
	border.texture = border_tex
	border.draw_center = false
	var tex_size: Vector2 = border_tex.get_size()
	if tex_size.x >= 384.0 and tex_size.y >= 384.0:
		border.region_rect = Rect2(Vector2(64.0, 64.0), Vector2(256.0, 256.0))
	border.modulate_color = Color(0.98, 0.88, 0.44, 0.94) if ink_face else Color(0.06, 0.14, 0.10, 0.96)
	border.texture_margin_left = 2.0
	border.texture_margin_top = 2.0
	border.texture_margin_right = 2.0
	border.texture_margin_bottom = 2.0
	border.expand_margin_left = 0.0
	border.expand_margin_top = 0.0
	border.expand_margin_right = 0.0
	border.expand_margin_bottom = 0.0
	border.content_margin_left = 14.0 if left_aligned else 0.0
	border.content_margin_right = 12.0 if left_aligned else 0.0
	border.content_margin_top = 0.0
	border.content_margin_bottom = 0.0
	return border


func sync_guofeng_button_focus_visual(button: Button, focused: bool) -> bool:
	if button == null or not is_instance_valid(button):
		return false
	if not button.has_meta("guofeng_chamfer_focus_enabled") or not bool(button.get_meta("guofeng_chamfer_focus_enabled")):
		return false
	var focus_plate: CanvasItem = button.get_node_or_null("ButtonFocusPlate") as CanvasItem
	var face: TextureRect = button.get_node_or_null("GptButtonFacePlate") as TextureRect
	if focus_plate != null and face != null and focus_plate.get_index() > face.get_index():
		button.move_child(focus_plate, face.get_index())
	var is_dark_face: bool = button.has_meta("guofeng_chamfer_focus_ink") and bool(button.get_meta("guofeng_chamfer_focus_ink"))
	var pad: float = 0.0
	if focus_plate != null:
		if focused:
			if high_contrast_enabled:
				# Luminous imperial amber-gold / bright-gold chamfer halo:
				# outer dark-bronze bevel clears cream parchment (>=8:1) while
				# luminous inner band clears dark button/jade rims (>=3.2:1).
				focus_plate.modulate = Color(1.25, 1.04, 0.28, 1.0) if is_dark_face else Color(1.18, 0.66, 0.06, 1.0)
				pad = 4.0
			else:
				# Pass 8: tighter 1.5px chamfer inset with warm imperial-gold glow (avoids bezel jump).
				focus_plate.modulate = Color(1.06, 0.86, 0.34, 1.0) if is_dark_face else Color(0.96, 0.68, 0.18, 1.0)
				pad = 1.5
		elif high_contrast_enabled:
			# Chamfer-matched high-contrast idle border (eliminates 90-deg corner spikes).
			if button.disabled:
				focus_plate.modulate = Color(0.86, 0.78, 0.44, 0.70) if is_dark_face else Color(0.20, 0.26, 0.22, 0.72)
				pad = 1.5
			else:
				focus_plate.modulate = Color(1.12, 0.94, 0.36, 1.0) if is_dark_face else Color(0.06, 0.12, 0.08, 1.0)
				pad = 2.0
		else:
			focus_plate.modulate = Color(1.0, 0.82, 0.34, 0.0)
			pad = 0.0
	if face != null:
		face.offset_left = pad
		face.offset_top = pad
		face.offset_right = -pad
		face.offset_bottom = -pad
		sync_guofeng_button_slice(face.get_instance_id())
	return true


func apply_guofeng_button_face(button: Button, ink_face: bool = false) -> void:
	var face_key := "menu_ink_primary" if ink_face else "button_face_jiangnan_gpt"
	var action_role := str(button.get_meta("action_role", "")) if button != null else ""
	var clean_text := button.text.strip_edges() if button != null else ""
	var is_danger_action := button != null and (action_role == "danger_confirm" or bool(button.get_meta("ui_danger_action", false)) or clean_text == "确认清空")
	var is_battle_action_role := action_role in ["chi", "peng", "gang", "win", "pass", "safe", "advice", "voice", "menu", "next", "replay", "refresh", "action"]
	var is_lobby_connect := button != null and button.name == "OnlineLobbyConnectButton"
	var is_menu_quick := button != null and button.name.begins_with("MenuQuick")
	var is_raw_ink_contract := button != null and not is_danger_action and (button.name.begins_with("SettingRowButton_") or clean_text == "重置")
	var use_w17_lacquer_tablet := button != null and not high_contrast_enabled and not is_battle_action_role and not is_menu_quick and not (button.has_meta("layout_role") and str(button.get_meta("layout_role")) == "top_hud_action")
	var use_framed_ink_slice := ink_face and button != null and (use_w17_lacquer_tablet or not is_raw_ink_contract) and not is_battle_action_role
	var use_paper_nine_slice := not ink_face and button != null and not is_battle_action_role and not is_menu_quick
	var w17_cinnabar_tex := optional_gpt_illustration_texture("claim_btn_cinnabar_lacquer_gpt") if (is_danger_action and use_w17_lacquer_tablet) else null
	var danger_cinnabar_tex := w17_cinnabar_tex if w17_cinnabar_tex != null else (optional_gpt_illustration_texture("button_face_danger_cinnabar_gpt") if is_danger_action else null)
	var filled_danger_visual := is_danger_action and (ink_face or danger_cinnabar_tex != null)
	var paper_ink_color := Color(0.03, 0.08, 0.05) if high_contrast_enabled else Color(0.11, 0.23, 0.18)
	var ink_text_color := Color(1.0, 0.98, 0.88) if high_contrast_enabled else Color(0.97, 0.93, 0.78)
	var danger_ivory_color := Color(1.0, 0.97, 0.88) if high_contrast_enabled else Color(0.99, 0.94, 0.84)
	var danger_paper_color := Color(0.52, 0.09, 0.07) if high_contrast_enabled else Color(0.60, 0.14, 0.11)
	var text_color := danger_ivory_color if filled_danger_visual else (danger_paper_color if is_danger_action else (ink_text_color if ink_face else paper_ink_color))
	var hover_text_color := Color(1.0, 0.99, 0.92) if filled_danger_visual else (Color(0.42, 0.06, 0.05) if is_danger_action else (Color(1.0, 0.99, 0.90) if ink_face else Color(0.05, 0.16, 0.11)))
	var disabled_ink_color := Color(0.86, 0.85, 0.76) if high_contrast_enabled else Color(0.70, 0.72, 0.66)
	var disabled_paper_color := Color(0.14, 0.20, 0.16) if high_contrast_enabled else Color(0.34, 0.38, 0.35)
	var disabled_text_color := disabled_ink_color if (ink_face or filled_danger_visual) else (Color(0.50, 0.26, 0.23) if is_danger_action else disabled_paper_color)
	var base_face_modulate := Color.WHITE
	if is_danger_action and danger_cinnabar_tex == null:
		base_face_modulate = Color(0.68, 0.21, 0.18, 1.0) if ink_face else Color(1.0, 0.91, 0.88, 1.0)
	var w17_jade_tex := optional_gpt_illustration_texture("claim_btn_jade_lacquer_gpt") if (use_framed_ink_slice and use_w17_lacquer_tablet) else null
	var w17_ivory_tex := optional_gpt_illustration_texture("hud_btn_ivory_rosewood_gpt") if (use_paper_nine_slice and use_w17_lacquer_tablet) else null
	var active_ink_tex := w17_jade_tex if w17_jade_tex != null else (optional_gpt_illustration_texture("button_face_jiangnan_active_gpt") if use_framed_ink_slice else null)
	var plaque_texture := active_ink_tex if active_ink_tex != null else (optional_gpt_illustration_texture("battle_ink_plaque_20261112") if use_framed_ink_slice else null)
	var plaque_slice := {"margin": 56, "scale": 0.20} if w17_jade_tex != null else (_guofeng_chamfer_slice_params(active_ink_tex) if active_ink_tex != null else {"margin": 32, "scale": 0.25})
	var face := button.get_node_or_null("GptButtonFacePlate") as TextureRect
	if face == null:
		face = add_optional_gpt_illustration_texture(button, face_key, rect_full(0.0, 0.0, 1.0, 1.0), 1.0, false)
		if face != null:
			face.name = "GptButtonFacePlate"
			face.mouse_filter = Control.MOUSE_FILTER_IGNORE
			face.show_behind_parent = true
	if face != null:
		var raw_texture := optional_gpt_illustration_texture(face_key)
		if is_danger_action:
			if danger_cinnabar_tex != null:
				var danger_slice := {"margin": 56, "scale": 0.20} if w17_cinnabar_tex != null else _guofeng_chamfer_slice_params(danger_cinnabar_tex)
				face.texture = raw_texture if is_lobby_connect else danger_cinnabar_tex
				configure_guofeng_button_slice(face, true, int(danger_slice["margin"]), float(danger_slice["scale"]), danger_cinnabar_tex, is_lobby_connect)
			else:
				var paper_source := optional_gpt_illustration_texture("button_face_jiangnan_gpt")
				face.texture = raw_texture if is_lobby_connect else paper_source
				configure_guofeng_button_slice(face, paper_source != null, 96, 0.125, paper_source, is_lobby_connect)
		elif plaque_texture != null:
			face.texture = raw_texture if is_lobby_connect else plaque_texture
			configure_guofeng_button_slice(face, true, int(plaque_slice["margin"]), float(plaque_slice["scale"]), plaque_texture, is_lobby_connect)
		elif w17_ivory_tex != null:
			face.texture = raw_texture if is_lobby_connect else w17_ivory_tex
			configure_guofeng_button_slice(face, true, 56, 0.20, w17_ivory_tex, is_lobby_connect)
		else:
			if raw_texture != null:
				if not ink_face or is_raw_ink_contract or is_lobby_connect:
					face.texture = raw_texture
				else:
					face.texture = gpt_center_crop_texture(raw_texture, face_key, 0.65)
			else:
				face.texture = null
			configure_guofeng_button_slice(face, use_paper_nine_slice, 96, 0.125, raw_texture, is_lobby_connect and use_paper_nine_slice)
		var face_edges := face.get_node_or_null("AuthoredBitmapEdges") as NinePatchRect
		if face_edges != null:
			face_edges.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		face.modulate = base_face_modulate
		if not is_lobby_connect:
			face.self_modulate = Color.WHITE
		if button != null and not is_menu_quick and button.get_node_or_null("GuofengButtonDropShadow") == null:
			var btn_tier: String = str(button.get_meta("guofeng_button_tier", ""))
			var btn_shadow_alpha: float = _guofeng_button_tier_shadow_alpha(btn_tier, ink_face, filled_danger_visual, false, button.disabled)
			attach_guofeng_elevation_shadow(button, "GuofengButtonDropShadow", Vector4(10.0, 5.0, 11.0, 13.0), btn_shadow_alpha, null, false, true)
	button.set_meta("guofeng_button_base_modulate", base_face_modulate)
	button.set_meta("guofeng_button_font_color", text_color)
	button.set_meta("guofeng_button_face_key", face_key)
	sync_guofeng_button_face_state(button)
	if button != null and not is_battle_action_role and not bool(button.get_meta("guofeng_hover_visual_connected", false)):
		button.set_meta("guofeng_hover_visual_connected", true)
		var hover_btn_id := button.get_instance_id()
		button.mouse_entered.connect(func() -> void:
			var b := node_from_instance_id(hover_btn_id) as Button
			if b != null:
				sync_guofeng_button_hover_visual(b, true)
		)
		button.mouse_exited.connect(func() -> void:
			var b := node_from_instance_id(hover_btn_id) as Button
			if b != null:
				sync_guofeng_button_hover_visual(b, false)
		)
	var left_aligned := button != null and button.alignment == HORIZONTAL_ALIGNMENT_LEFT
	var empty_style := StyleBoxEmpty.new()
	if left_aligned:
		empty_style.content_margin_left = 14.0
		empty_style.content_margin_right = 12.0
	var focus_plate := button.get_node_or_null("ButtonFocusPlate") as TextureRect
	var is_top_hud_action: bool = button != null and button.has_meta("layout_role") and str(button.get_meta("layout_role")) == "top_hud_action"
	var paper_chamfer_tex: Texture2D = optional_gpt_illustration_texture("button_face_jiangnan_gpt")
	var use_chamfer_focus_halo: bool = button != null and not is_battle_action_role and not is_menu_quick and not is_top_hud_action and focus_plate != null and face != null and paper_chamfer_tex != null and not (ink_face and is_raw_ink_contract)
	var focus_style: StyleBox = empty_style if (is_battle_action_role or use_chamfer_focus_halo) else _make_guofeng_focus_ring_style(left_aligned, ink_face or filled_danger_visual)
	var use_hc_border: bool = high_contrast_enabled and not is_battle_action_role and not is_menu_quick and not use_chamfer_focus_halo and not is_top_hud_action
	var idle_style: StyleBox = _make_guofeng_high_contrast_border_style(left_aligned, ink_face or filled_danger_visual) if use_hc_border else empty_style
	for state in ["normal", "hover", "pressed", "hover_pressed"]:
		button.add_theme_stylebox_override(state, idle_style)
	button.add_theme_stylebox_override("disabled", empty_style)
	button.add_theme_stylebox_override("focus", focus_style)
	button.add_theme_color_override("font_color", text_color)
	button.add_theme_color_override("font_focus_color", text_color)
	button.add_theme_color_override("font_hover_color", hover_text_color)
	button.add_theme_color_override("font_hover_focus_color", hover_text_color)
	button.add_theme_color_override("font_pressed_color", hover_text_color)
	button.add_theme_color_override("font_hover_pressed_color", hover_text_color)
	button.add_theme_color_override("font_disabled_color", disabled_text_color)
	button.add_theme_constant_override("outline_size", 0)
	button.add_theme_constant_override("shadow_offset_x", 0)
	button.add_theme_constant_override("shadow_offset_y", 0)
	button.add_theme_constant_override("h_separation", 6)
	button.set_meta("guofeng_chamfer_focus_enabled", use_chamfer_focus_halo)
	button.set_meta("guofeng_chamfer_focus_ink", ink_face or filled_danger_visual)
	if focus_plate != null:
		if use_chamfer_focus_halo:
			if face != null and focus_plate.get_index() > face.get_index():
				button.move_child(focus_plate, face.get_index())
			focus_plate.texture = paper_chamfer_tex
			configure_guofeng_button_slice(focus_plate, true, 96, 0.125, paper_chamfer_tex, false)
			sync_guofeng_button_focus_visual(button, button.has_focus())
		elif is_danger_action:
			if danger_cinnabar_tex != null:
				var danger_focus_slice := _guofeng_chamfer_slice_params(danger_cinnabar_tex)
				focus_plate.texture = danger_cinnabar_tex
				configure_guofeng_button_slice(focus_plate, true, int(danger_focus_slice["margin"]), float(danger_focus_slice["scale"]))
			else:
				var danger_paper := optional_gpt_illustration_texture("button_face_jiangnan_gpt")
				focus_plate.texture = danger_paper
				configure_guofeng_button_slice(focus_plate, danger_paper != null, 96, 0.125)
		elif plaque_texture != null:
			focus_plate.texture = plaque_texture
			configure_guofeng_button_slice(focus_plate, true, int(plaque_slice["margin"]), float(plaque_slice["scale"]))
		else:
			var raw_focus := optional_gpt_illustration_texture(face_key)
			if raw_focus != null:
				if not ink_face or is_raw_ink_contract or is_lobby_connect:
					focus_plate.texture = raw_focus
				else:
					focus_plate.texture = gpt_center_crop_texture(raw_focus, face_key, 0.65)
			else:
				focus_plate.texture = null
			configure_guofeng_button_slice(focus_plate, use_paper_nine_slice)
	var press_sheen := button.get_node_or_null("ButtonPressSheen") as Control
	if press_sheen != null:
		button.remove_child(press_sheen)
		press_sheen.queue_free()


func make_top_hud_button(text: String, color: Color, callback: Callable) -> Button:
	var button = make_base_button(text, callback)
	button.tooltip_text = top_hud_button_tooltip(text)
	button.set_meta("accessible_name", text)
	button.set_meta("ui_action_name", text)
	button.text = ""
	button.custom_minimum_size = TOP_HUD_BUTTON_SIZE
	button.set_meta("ui_min_touch_target", TOP_HUD_BUTTON_SIZE)
	button.set_meta("layout_role", "top_hud_action")
	button.set_meta("visual_hit_rect_contract", "single_rect_56x44")
	button.clip_text = true
	button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	button.add_theme_font_size_override("font_size", 1)
	apply_button_style(button, color, 10, 1, 1)
	ensure_button_gpt_face_plate(button, Color.WHITE, "menu_card_readable_gpt")
	apply_guofeng_button_face(button)
	var hud_face := button.get_node_or_null("GptButtonFacePlate") as TextureRect
	if hud_face != null:
		var hud_tablet := optional_gpt_illustration_texture("hud_btn_ivory_rosewood_gpt") if not high_contrast_enabled else null
		if hud_tablet != null:
			# Wave-15: ivory bone tablet in a rosewood + gold-hairline bezel so the HUD
			# actions read as raised objects instead of paper melting into the paper bar.
			hud_face.texture = hud_tablet
			hud_face.self_modulate = Color.WHITE
			configure_guofeng_button_slice(hud_face, true, 56, 0.20, hud_tablet, true)
			var hud_edges := hud_face.get_node_or_null("AuthoredBitmapEdges") as NinePatchRect
			if hud_edges != null:
				hud_edges.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			button.set_meta("guofeng_button_face_key", "hud_btn_ivory_rosewood_gpt")
		else:
			hud_face.texture = optional_gpt_illustration_texture("button_face_jiangnan_gpt")
			hud_face.self_modulate = Color.WHITE
			configure_guofeng_button_slice(hud_face, true, 96, 0.125)
	draw_top_hud_button_art(button, text, color)
	return button

func draw_top_hud_button_art(button: Button, text: String, _color: Color) -> Control:
	var art := make_layout_host(rect_full(0.0, 0.0, 1.0, 1.0))
	art.name = "TopHudButtonArt_%s" % text
	art.z_index = 7
	button.add_child(art)
	var char_label := make_label(art, text.strip_edges(), 18, Color(0.11, 0.23, 0.18), true)
	char_label.name = "TopHudButtonCharLabel"
	char_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	char_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	char_label.add_theme_font_override("font", ui_heading_font())
	char_label.add_theme_font_size_override("font_size", accessibility_font_size(18))
	apply_rect(char_label, rect_full(0.040, 0.140, 0.960, 0.960))
	style_guofeng_label(char_label, false)
	var icon_name := icon_name_for_button_text(text)
	var icon: TextureRect = null
	if icon_name != "":
		icon = add_lucide_icon(art, icon_name, rect_full(0.280, 0.220, 0.790, 0.780), Color(0.11, 0.23, 0.18))
		if icon != null:
			icon.visible = false
	# HUD actions deliberately use an ink focus face with paired ivory artwork.
	var hud_focus_plate := button.get_node_or_null("ButtonFocusPlate") as TextureRect
	if hud_focus_plate != null:
		var jade_focus_source := optional_gpt_illustration_texture("claim_btn_jade_lacquer_gpt") if not high_contrast_enabled else null
		var plaque_source := optional_gpt_illustration_texture("battle_ink_plaque_20261112")
		if jade_focus_source != null:
			hud_focus_plate.texture = jade_focus_source
			configure_guofeng_button_slice(hud_focus_plate, true, 56, 0.20, jade_focus_source, true)
			var hud_focus_edges := hud_focus_plate.get_node_or_null("AuthoredBitmapEdges") as NinePatchRect
			if hud_focus_edges != null:
				hud_focus_edges.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		elif plaque_source != null:
			hud_focus_plate.texture = plaque_source
			configure_guofeng_button_slice(hud_focus_plate, true, 32, 0.25)
		else:
			var ink_source := optional_gpt_illustration_texture("menu_ink_primary")
			hud_focus_plate.texture = gpt_center_crop_texture(ink_source, "menu_ink_primary", 0.65) if ink_source != null else null
			configure_guofeng_button_slice(hud_focus_plate, false)
	var marker := make_label(art, "•", 8, Color(0.82, 0.24, 0.18), false)
	marker.name = "TopHudButtonFocusMarker"
	style_guofeng_label(marker, true)
	apply_rect(marker, rect_full(0.400, 0.0, 0.600, 0.200))
	var sync_focus := func(focused: bool) -> void:
		marker.visible = focused
		var tint := Color(0.97, 0.93, 0.78) if focused else Color(0.11, 0.23, 0.18)
		if icon != null:
			if icon.material is ShaderMaterial:
				(icon.material as ShaderMaterial).set_shader_parameter("icon_color", tint)
			else:
				icon.modulate = tint
		if hud_focus_plate != null:
			hud_focus_plate.modulate = Color(1.0, 1.0, 1.0, 1.0 if focused else 0.0)
		style_guofeng_label(char_label, focused)
	button.focus_entered.connect(sync_focus.bind(true))
	button.focus_exited.connect(sync_focus.bind(false))
	sync_focus.call(button.has_focus())
	return art


func make_base_button(text: String, callback: Callable) -> Button:
	var button = Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(UI_MIN_TOUCH_TARGET, UI_MIN_TOUCH_TARGET)
	button.clip_text = true
	button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	button.tooltip_text = text
	button.set_meta("accessible_name", text)
	button.set_meta("ui_full_text", text)
	button.set_meta("ui_action_name", text)
	button.set_meta("ui_min_touch_target", UI_MIN_TOUCH_TARGET)
	configure_touch_button(button)
	button.add_theme_font_override("font", ui_cjk_font())
	button.add_theme_color_override("font_color", accessible_text_color(Color(0.95, 0.93, 0.82)))
	button.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.50))
	button.add_theme_color_override("font_hover_color", Color(1.0, 0.98, 0.92))
	button.add_theme_constant_override("shadow_offset_x", 1)
	button.add_theme_constant_override("shadow_offset_y", 2)
	add_button_press_sheen(button)
	if callback.is_valid():
		connect_immediate_button_action(button, callback)
	return button

func add_button_press_sheen(button: Button) -> Control:
	var sheen_key := "loading_emblem_halo_gpt" if optional_gpt_illustration_texture("loading_emblem_halo_gpt") != null else "ui_soft_flash"
	var sheen = make_gpt_plate_rect(rect_full(0.06, 0.10, 0.94, 0.22), Color(1.0, 0.92, 0.58, 0.0), sheen_key)
	sheen.name = "ButtonPressSheen"
	button.add_child(sheen)
	button.button_down.connect(Callable(self, "play_button_press_sheen_by_id").bind(button.get_instance_id(), sheen.get_instance_id()))
	return sheen

func play_button_press_sheen_by_id(button_id: int, sheen_id: int) -> void:
	var button = node_from_instance_id(button_id) as Button
	var sheen = node_from_instance_id(sheen_id) as Control
	if button == null or sheen == null:
		return
	var previous_tween: Tween = null
	if button.has_meta("button_press_sheen_tween"):
		previous_tween = button.get_meta("button_press_sheen_tween") as Tween
	if previous_tween != null and is_instance_valid(previous_tween):
		previous_tween.kill()
	var tw := button.create_tween()
	button.set_meta("button_press_sheen_tween", tw)
	tw.tween_property(sheen, "modulate:a", 0.28, 0.06).from(0.0)
	tw.tween_property(sheen, "modulate:a", 0.0, 0.16)

func configure_touch_button(button: Button) -> void:
	# Touch controls also need a usable keyboard/gamepad path. The authored
	# focus plate below supplies the visual state that the transparent button
	# style hosts intentionally do not provide.
	button.focus_mode = Control.FOCUS_ALL
	button.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	button.set_meta("hit_rect_stable", true)
	button.set_meta("focus_visual_gutter_px", 4.0)
	button.add_theme_color_override("font_focus_color", Color(1.0, 0.98, 0.78, 1.0))
	button.add_theme_color_override("font_hover_focus_color", Color(1.0, 1.0, 0.92, 1.0))
	button.add_theme_color_override("font_pressed_color", Color(1.0, 0.90, 0.58, 1.0))
	button.add_theme_color_override("font_hover_pressed_color", Color(1.0, 0.94, 0.70, 1.0))
	add_button_focus_feedback(button)
	# 增强的触摸反馈动画 - 加内发光 border flash
	var button_id := button.get_instance_id()
	button.button_down.connect(Callable(self, "play_touch_button_down_by_id").bind(button_id))
	button.button_up.connect(Callable(self, "play_touch_button_up_by_id").bind(button_id))

func add_button_focus_feedback(button: Button) -> void:
	if button == null or not is_instance_valid(button):
		return
	var focus_plate = add_optional_gpt_illustration_texture(button, "ui_button_face_plate", rect_full(0.0, 0.0, 1.0, 1.0), 0.0, false)
	if focus_plate != null:
		focus_plate.name = "ButtonFocusPlate"
		focus_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
		focus_plate.show_behind_parent = true
		var focus_source := optional_gpt_illustration_texture("ui_dark_scrim")
		if focus_source != null:
			focus_plate.texture = gpt_center_crop_texture(focus_source, "ui_dark_scrim_focus_quiet", 0.14)
		focus_plate.modulate = Color(1.0, 0.82, 0.34, 0.0)
	else:
		# The authored plate is optional in headless/exported or not-yet-imported
		# builds. Keep focus visible through a bitmap-backed StyleBoxTexture
		# without adding any program-painted StyleBoxFlat.
		button.add_theme_stylebox_override("focus", _make_guofeng_focus_ring_style(false, true))
		var focus_contract := Control.new()
		focus_contract.name = "ButtonFocusPlate"
		focus_contract.mouse_filter = Control.MOUSE_FILTER_IGNORE
		focus_contract.set_anchors_preset(Control.PRESET_FULL_RECT)
		focus_contract.modulate = Color(1.0, 1.0, 1.0, 0.0)
		focus_contract.set_meta("focus_visual_fallback", "native_button_focus_style")
		button.add_child(focus_contract)
	var button_id := button.get_instance_id()
	button.focus_entered.connect(Callable(self, "set_button_focus_feedback_by_id").bind(button_id, true))
	button.focus_exited.connect(Callable(self, "set_button_focus_feedback_by_id").bind(button_id, false))

func set_button_focus_feedback_by_id(button_id: int, focused: bool) -> void:
	var button = node_from_instance_id(button_id) as Button
	if button == null or not is_instance_valid(button):
		return
	if not sync_guofeng_button_focus_visual(button, focused):
		var focus_plate: CanvasItem = button.get_node_or_null("ButtonFocusPlate") as CanvasItem
		if focus_plate != null:
			# Quick-nav buttons render their focus ring via StyleBoxTexture; avoid double-painting a solid yellow wash behind them.
			var suppress_plate_wash: bool = button.name.begins_with("MenuQuick") and button.get_theme_stylebox("focus") is StyleBoxTexture
			focus_plate.modulate = Color(1.0, 0.82, 0.34, 0.0 if suppress_plate_wash else (0.82 if focused else 0.0))
	# Text color remains a reliable focus signal even when the optional authored
	# focus plate is unavailable or failed to import.
	if bool(button.get_meta("menu_native_label_hidden", false)):
		button.add_theme_color_override("font_color", Color(0.0, 0.0, 0.0, 0.0))
	elif button.has_meta("guofeng_button_font_color"):
		button.add_theme_color_override("font_color", button.get_meta("guofeng_button_font_color"))
	else:
		button.add_theme_color_override("font_color", Color(1.0, 0.94, 0.62) if focused else accessible_text_color(Color(0.95, 0.93, 0.82)))

func focus_button_neighbor(button: Button, focusable: Array[Button], direction: Vector2) -> Button:
	if button == null or focusable.is_empty():
		return button
	var origin_rect := button.get_global_rect()
	var origin := origin_rect.position + origin_rect.size * 0.5
	var best: Button = null
	var best_score := INF
	for candidate in focusable:
		if candidate == null or candidate == button:
			continue
		var candidate_rect := candidate.get_global_rect()
		var delta := candidate_rect.position + candidate_rect.size * 0.5 - origin
		var forward := delta.dot(direction)
		if forward <= 1.0:
			continue
		var cross_distance := absf(delta.x if absf(direction.y) > 0.5 else delta.y)
		var score := forward + cross_distance * 1.8
		if score < best_score:
			best_score = score
			best = candidate
	return best if best != null else button


func focus_control_neighbor(control: Control, focusable: Array[Control], direction: Vector2) -> Control:
	if control == null or focusable.is_empty():
		return control
	var origin_rect := control.get_global_rect()
	var origin := origin_rect.position + origin_rect.size * 0.5
	var best: Control = null
	var best_score := INF
	for candidate in focusable:
		if candidate == null or candidate == control:
			continue
		var candidate_rect := candidate.get_global_rect()
		var delta := candidate_rect.position + candidate_rect.size * 0.5 - origin
		var forward := delta.dot(direction)
		if forward <= 1.0:
			continue
		var cross_distance := absf(delta.x if absf(direction.y) > 0.5 else delta.y)
		var score := forward + cross_distance * 1.8
		if score < best_score:
			best_score = score
			best = candidate
	return best if best != null else control


func focus_navigation_signature(root: Control, controls: Array, default_focus_name: String) -> String:
	var parts: Array[String] = []
	for candidate in controls:
		var control := candidate as Control
		if control == null or not is_instance_valid(control):
			parts.append("missing")
			continue
		var rect: Rect2 = control.get_global_rect()
		var disabled := control is BaseButton and (control as BaseButton).disabled
		parts.append("%d:%d:%d:%d:%d:%d:%d:%d:%d" % [
			control.get_instance_id(),
			int(control.visible),
			int(control.is_visible_in_tree()),
			int(control.focus_mode),
			int(disabled),
			int(round(rect.position.x)),
			int(round(rect.position.y)),
			int(round(rect.size.x)),
			int(round(rect.size.y)),
		])
	return "%d|%d|%s|%s" % [root.get_instance_id(), ui_page_generation, default_focus_name, "|".join(parts)]


func configure_ordered_focus_navigation(root: Control, controls: Array, default_focus_name: String = "", grab_default_focus: bool = true) -> void:
	if root == null or not is_instance_valid(root):
		return
	var focus_signature := focus_navigation_signature(root, controls, default_focus_name)
	if str(root.get_meta("ordered_focus_navigation_signature", "")) == focus_signature:
		if not grab_default_focus:
			return
		var requested_cached: Control = null
		if default_focus_name != "":
			requested_cached = find_ui_contract_control(root, default_focus_name)
		var cached_focusable: Array = root.get_meta("ordered_focusable_controls", [])
		if requested_cached == null or not requested_cached.is_visible_in_tree() or requested_cached.focus_mode == Control.FOCUS_NONE or (requested_cached is BaseButton and (requested_cached as BaseButton).disabled):
			for candidate in cached_focusable:
				var cached_control := candidate as Control
				if cached_control != null and is_instance_valid(cached_control) and cached_control.is_visible_in_tree() and cached_control.focus_mode != Control.FOCUS_NONE and not (cached_control is BaseButton and (cached_control as BaseButton).disabled):
					requested_cached = cached_control
					break
		if requested_cached != null and requested_cached.is_inside_tree():
			requested_cached.grab_focus()
		return
	root.set_meta("ordered_focus_navigation_signature", focus_signature)
	root.set_meta("focus_registry_revision", int(root.get_meta("focus_registry_revision", 0)) + 1)
	var focusable: Array[Control] = []
	var seen_control_ids: Dictionary = {}
	for candidate in controls:
		var control := candidate as Control
		if control == null or not is_instance_valid(control):
			continue
		if not control.is_inside_tree() or not control.is_visible_in_tree() or control.focus_mode == Control.FOCUS_NONE:
			# A control can leave the tree while its parent screen is retained. Clear
			# its old explicit links so a later visible route cannot point at stale UI.
			control.focus_previous = NodePath("")
			control.focus_next = NodePath("")
			control.focus_neighbor_left = NodePath("")
			control.focus_neighbor_right = NodePath("")
			control.focus_neighbor_top = NodePath("")
			control.focus_neighbor_bottom = NodePath("")
			continue
		var control_id := control.get_instance_id()
		if seen_control_ids.has(control_id):
			continue
		seen_control_ids[control_id] = true
		if control is BaseButton and (control as BaseButton).disabled:
			continue
		control.focus_mode = Control.FOCUS_ALL
		focusable.append(control)
	if focusable.is_empty():
		root.set_meta("ordered_focusable_controls", [])
		return
	root.set_meta("ordered_focusable_controls", focusable.duplicate())
	for index in range(focusable.size()):
		var control := focusable[index]
		var previous := focusable[(index - 1 + focusable.size()) % focusable.size()]
		var next := focusable[(index + 1) % focusable.size()]
		var left := focus_control_neighbor(control, focusable, Vector2.LEFT)
		var right := focus_control_neighbor(control, focusable, Vector2.RIGHT)
		var top := focus_control_neighbor(control, focusable, Vector2.UP)
		var bottom := focus_control_neighbor(control, focusable, Vector2.DOWN)
		control.focus_previous = previous.get_path()
		control.focus_next = next.get_path()
		# A linear fallback keeps arrow navigation usable at the ends of a
		# mixed-control route when no geometric neighbor exists.
		control.focus_neighbor_left = (left if left != control else previous).get_path()
		control.focus_neighbor_right = (right if right != control else next).get_path()
		control.focus_neighbor_top = (top if top != control else previous).get_path()
		control.focus_neighbor_bottom = (bottom if bottom != control else next).get_path()
		control.set_meta("ui_focus_navigation_order", index)
		control.set_meta("ui_focus_navigation_group", root.get_path())
	if not grab_default_focus:
		return
	var requested: Control = null
	if default_focus_name != "":
		requested = find_ui_contract_control(root, default_focus_name)
	if requested == null or not requested.is_visible_in_tree() or requested.focus_mode == Control.FOCUS_NONE or (requested is BaseButton and (requested as BaseButton).disabled):
		requested = focusable[0]
	if requested.is_inside_tree():
		requested.grab_focus()


func configure_button_focus_navigation(root: Control, default_focus_name: String = "", grab_default_focus: bool = true) -> void:
	if root == null or not is_instance_valid(root):
		return
	var structure_revision := int(root.get_meta("ui_contract_structure_revision", 0))
	var cached_revision := int(root.get_meta("button_focus_controls_revision", -1))
	var button_controls: Array = root.get_meta("button_focus_controls", [])
	if cached_revision != structure_revision or not root.has_meta("button_focus_controls"):
		button_controls = []
		var seen_button_ids: Dictionary = {}
		for node in root.find_children("*", "Button", true, false):
			var button := node as Button
			if button == null:
				continue
			var button_id := button.get_instance_id()
			if seen_button_ids.has(button_id):
				continue
			seen_button_ids[button_id] = true
			button_controls.append(button)
		root.set_meta("button_focus_controls", button_controls)
		root.set_meta("button_focus_controls_revision", structure_revision)
	var controls: Array = []
	for candidate in button_controls:
		if not is_instance_valid(candidate):
			continue
		var button := candidate as Button
		if button != null and root.is_ancestor_of(button):
			controls.append(button)
	configure_ordered_focus_navigation(root, controls, default_focus_name, grab_default_focus)
	if mode == "menu":
		apply_wide_menu_scale(root)

func center_touch_button_pivot_by_id(button_id: int) -> void:
	var button = node_from_instance_id(button_id) as Button
	if button != null:
		button.pivot_offset = button.size * 0.5

func play_touch_button_down_by_id(button_id: int) -> void:
	var button = node_from_instance_id(button_id) as Button
	if button == null:
		return
	center_touch_button_pivot_by_id(button_id)
	if OS.has_feature("mobile") and fx_enabled:
		Input.vibrate_handheld(18, 0.22)
	var previous_tween: Tween = null
	if button.has_meta("touch_press_tween"):
		previous_tween = button.get_meta("touch_press_tween") as Tween
	if previous_tween != null and is_instance_valid(previous_tween):
		previous_tween.kill()
	if not ui_motion_enabled():
		button.scale = Vector2.ONE
		button.modulate = Color.WHITE
		return
	var tw := button.create_tween()
	button.set_meta("touch_press_tween", tw)
	tw.set_parallel(true)
	tw.tween_property(button, "scale", Vector2(0.96, 0.96), 0.08).from(Vector2(1.0, 1.0)).set_ease(Tween.EASE_OUT)
	# Pass 8: modulate GptButtonFacePlate instead of whole button.modulate so label text stays crisp.
	var press_face := button.get_node_or_null("GptButtonFacePlate") as TextureRect
	if press_face != null:
		var press_base: Color = press_face.modulate
		tw.tween_property(press_face, "modulate", Color(press_base.r * 0.92, press_base.g * 0.91, press_base.b * 0.88, press_base.a), 0.08)
	else:
		tw.tween_property(button, "modulate", Color(0.92, 0.92, 0.92, 1.0), 0.08).from(Color(1, 1, 1, 1))
	var flash = make_fullrect_overlay(Color(GOLD_GLOW.r, GOLD_GLOW.g, GOLD_GLOW.b, 0.22), "ui_soft_flash")
	flash.name = "TouchButtonGptFlash"
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	button.add_child(flash)
	var fl_tw := button.create_tween()
	fl_tw.bind_node(flash)
	fl_tw.set_parallel(true)
	fl_tw.tween_property(flash, "modulate:a", 0.0, 0.16).from(0.22)
	fl_tw.tween_callback(Callable(self, "queue_free_node_by_id").bind(flash.get_instance_id())).set_delay(0.18)

func sync_guofeng_button_hover_by_id(button_id: int) -> void:
	var button := node_from_instance_id(button_id) as Button
	if button != null and is_instance_valid(button):
		sync_guofeng_button_hover_visual(button, button.is_hovered())


func play_touch_button_up_by_id(button_id: int) -> void:
	var button = node_from_instance_id(button_id) as Button
	if button == null:
		return
	var previous_tween: Tween = null
	if button.has_meta("touch_press_tween"):
		previous_tween = button.get_meta("touch_press_tween") as Tween
	if previous_tween != null and is_instance_valid(previous_tween):
		previous_tween.kill()
	button.set_meta("touch_press_tween", null)
	if not ui_motion_enabled():
		button.scale = Vector2.ONE
		button.modulate = Color.WHITE
		sync_guofeng_button_hover_visual(button, button.is_hovered())
		return
	var tw := button.create_tween()
	button.set_meta("touch_press_tween", tw)
	tw.set_parallel(true)
	tw.tween_property(button, "scale", Vector2(1.0, 1.0), 0.12).from(Vector2(0.96, 0.96)).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	var release_face := button.get_node_or_null("GptButtonFacePlate") as TextureRect
	if release_face != null:
		tw.tween_callback(Callable(self, "sync_guofeng_button_hover_by_id").bind(button_id)).set_delay(0.02)
	else:
		tw.tween_property(button, "modulate", Color(1, 1, 1, 1), 0.12).from(Color(0.92, 0.92, 0.92, 1.0))

func connect_immediate_button_action(button: Button, callback: Callable) -> void:
	if button == null or not callback.is_valid():
		return
	# `pressed` is the native activation signal for mouse, touch, and keyboard.
	# Keep the button in BUTTON_PRESS mode so activation remains immediate while
	# allowing release-based input paths to reach the production callback.
	button.pressed.connect(callback)

func ensure_button_gpt_face_plate(button: Button, color: Color, plate_key_override: String = "") -> void:
	if button == null or not is_instance_valid(button):
		return
	var requested_plate_key := plate_key_override.strip_edges()
	var primary_plate_key := requested_plate_key if requested_plate_key != "" and optional_gpt_illustration_texture(requested_plate_key) != null else ("ui_dark_scrim" if color.a <= 0.45 else "ui_button_face_plate")
	var old_plate := button.get_node_or_null("GptButtonFacePlate") as TextureRect
	if old_plate != null and is_instance_valid(old_plate) and str(button.get_meta("gpt_face_plate_key", "")) == primary_plate_key:
		var existing_fill := soften_button_color(color)
		var existing_tint_a := clampf(existing_fill.a if existing_fill.a > 0.001 else 0.88, 0.35, 1.0)
		old_plate.modulate = Color(
			clampf(0.40 + existing_fill.r * 0.75, 0.18, 1.25),
			clampf(0.40 + existing_fill.g * 0.75, 0.18, 1.25),
			clampf(0.40 + existing_fill.b * 0.75, 0.18, 1.25),
			existing_tint_a
		)
		return
	if old_plate != null and is_instance_valid(old_plate):
		button.remove_child(old_plate)
		old_plate.queue_free()
	var plate_keys := [
		primary_plate_key,
		"action_button_panel",
		"ui_seat_info_plate",
		"ui_title_backplate",
		"ui_jade_reading_plate",
	]
	var texture: Texture2D = null
	for key in plate_keys:
		texture = optional_gpt_illustration_texture(str(key))
		if texture != null:
			break
	if texture == null:
		return
	# All ordinary buttons use the quiet center of an authored GPT plate. The
	# button's semantic icon and label provide identity; the image supplies only
	# restrained material and contrast.
	# Colored controls use the authored jade/cinnabar button plate; only truly
	# muted utility controls fall back to the dark scrim.
	var quiet_button_key := "" if requested_plate_key != "" else ("gpt_jade_felt" if color.a >= 0.30 else "ui_dark_scrim")
	var quiet_button_source := optional_gpt_illustration_texture(quiet_button_key)
	var face_texture: Texture2D = texture
	if quiet_button_source != null:
		face_texture = gpt_center_crop_texture(quiet_button_source, quiet_button_key + "_button_quiet", 0.18)
	elif requested_plate_key != "":
			# Bright controls use the quiet paper center of the authored banner.
			# This keeps the gold/jade edge language without stretching dark corners
			# into small square buttons.
			var override_crop := 0.34 if primary_plate_key == "action_gpt_dock_banner_bright" else (0.30 if primary_plate_key == "menu_primary_3d_stage_overlay_bright" else 0.56)
			face_texture = gpt_center_crop_texture(texture, primary_plate_key + "_button_light_crop", override_crop)
	var tex = TextureRect.new()
	tex.name = "GptButtonFacePlate"
	tex.texture = face_texture
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_SCALE
	tex.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var fill = soften_button_color(color)
	var tint_a = clampf(fill.a if fill.a > 0.001 else 0.88, 0.35, 1.0)
	tex.modulate = Color(
		clampf(0.40 + fill.r * 0.75, 0.18, 1.25),
		clampf(0.40 + fill.g * 0.75, 0.18, 1.25),
		clampf(0.40 + fill.b * 0.75, 0.18, 1.25),
		tint_a
	)
	# Button draws its native text before normal child CanvasItems.  Keep the
	# generated face behind the parent so it cannot cover labels such as 返回、
	# 设置 and the menu quick actions while icons/press feedback remain children.
	tex.show_behind_parent = true
	button.add_child(tex)
	button.move_child(tex, 0)
	button.set_meta("gpt_face_plate_key", primary_plate_key)
	if requested_plate_key != "":
		# Explicit light plates are used on the new bright menu surfaces. Ink text
		# preserves contrast while hover/press states retain the same visual role.
		button.add_theme_color_override("font_color", Color(0.10, 0.15, 0.12, 1.0))
		button.add_theme_color_override("font_hover_color", Color(0.34, 0.12, 0.06, 1.0))
		button.add_theme_color_override("font_pressed_color", Color(0.60, 0.18, 0.08, 1.0))
		button.add_theme_color_override("font_outline_color", Color(1.0, 0.92, 0.72, 0.88))
		button.add_theme_constant_override("outline_size", 2)


func apply_button_style(button: Button, color: Color, radius: int, border_width: int = 2, shadow_size: int = 8) -> void:
	# Transparent style hosts keep hit-testing; visual face is GPT plate (no StyleBoxFlat paint).
	var pad := maxi(6, int(round(float(radius) * 0.35)))
	var empty_normal := StyleBoxEmpty.new()
	empty_normal.set_content_margin_all(pad)
	var empty_hover := StyleBoxEmpty.new()
	empty_hover.set_content_margin_all(pad)
	var empty_pressed := StyleBoxEmpty.new()
	empty_pressed.set_content_margin_all(maxi(4, pad - 1))
	button.add_theme_stylebox_override("normal", empty_normal)
	button.add_theme_stylebox_override("hover", empty_hover)
	button.add_theme_stylebox_override("pressed", empty_pressed)
	ensure_button_gpt_face_plate(button, color)

func icon_name_for_button_text(text: String) -> String:
	match text:
		"设置":
			return "settings"
		"返回":
			return "chevron-left"
		"更新":
			return "refresh-cw"
		"关闭":
			return "x"
		"试音":
			return "volume-2"
	return ""

func button_style_set(color: Color, radius: int, border_width: int = 2, shadow_size: int = 8) -> Dictionary:
	# Cache still returns StyleBoxFlat hosts, but alpha=0 — GPT button face paints the chrome.
	if button_style_set_cache.is_empty():
		clear_cache_lru(button_style_set_lru)
	var key = button_style_set_cache_key(color, radius, border_width, shadow_size)
	if button_style_set_cache.has(key):
		touch_cache_key(button_style_set_lru, key)
		return button_style_set_cache[key]
	var fill = soften_button_color(color)
	var cached_set = {
		"normal": style(Color(fill.r, fill.g, fill.b, 0.0), radius, Color(0, 0, 0, 0.0), 0, 0),
		"hover": style(Color(fill.r, fill.g, fill.b, 0.0), radius, Color(0, 0, 0, 0.0), 0, 0),
		"pressed": style(Color(fill.r, fill.g, fill.b, 0.0), radius, Color(0, 0, 0, 0.0), 0, 0),
	}
	store_button_style_set_cache(key, cached_set)
	return cached_set

func input_style_set() -> Dictionary:
	# r180: transparent StyleBoxFlat hosts with horizontal text breathing room
	# (0 vertical margins so LineEdit min height stays untouched).
	if input_style_set_cache.is_empty():
		clear_cache_lru(input_style_set_lru)
	var key = "default"
	if input_style_set_cache.has(key):
		touch_cache_key(input_style_set_lru, key)
		return input_style_set_cache[key]
	var normal := style(Color(0.120, 0.134, 0.112, 0.0), 10, Color(0.62, 0.54, 0.34, 0.0), 0, 0).duplicate() as StyleBoxFlat
	var focus := style(Color(0.145, 0.160, 0.130, 0.0), 10, Color(0.82, 0.68, 0.34, 0.0), 0, 0).duplicate() as StyleBoxFlat
	var read_only := style(Color(0.092, 0.104, 0.090, 0.0), 10, Color(0.40, 0.36, 0.24, 0.0), 0, 0).duplicate() as StyleBoxFlat
	for box in [normal, focus, read_only]:
		box.content_margin_left = 10.0
		box.content_margin_right = 10.0
		box.content_margin_top = 0.0
		box.content_margin_bottom = 0.0
	var cached_set = {
		"normal": normal,
		"focus": focus,
		"read_only": read_only,
	}
	store_input_style_set_cache(key, cached_set)
	return cached_set

func button_style_set_cache_key(color: Color, radius: int, border_width: int = 2, shadow_size: int = 8) -> String:
	return "%s:%d:%d:%d" % [color.to_html(true), radius, border_width, shadow_size]

func store_button_style_set_cache(key: String, cached_set: Dictionary) -> void:
	if key == "" or cached_set.is_empty():
		return
	button_style_set_cache[key] = cached_set
	touch_cache_key(button_style_set_lru, key)
	while button_style_set_cache.size() > BUTTON_STYLE_SET_CACHE_LIMIT:
		evict_cache_key(button_style_set_lru, button_style_set_cache)

func store_input_style_set_cache(key: String, cached_set: Dictionary) -> void:
	if key == "" or cached_set.is_empty():
		return
	input_style_set_cache[key] = cached_set
	touch_cache_key(input_style_set_lru, key)
	while input_style_set_cache.size() > INPUT_STYLE_SET_CACHE_LIMIT:
		evict_cache_key(input_style_set_lru, input_style_set_cache)

func style(color: Color, radius: int, border: Color, border_width: int, shadow_size: int = 8) -> StyleBoxFlat:
	# Host-only StyleBox: always transparent. GPT plates paint the chrome.
	if style_cache.is_empty():
		clear_cache_lru(style_cache_lru)
	var safe_color = Color(color.r, color.g, color.b, 0.0)
	var safe_border = Color(border.r, border.g, border.b, 0.0)
	var key = style_cache_key(safe_color, radius, safe_border, 0, 0)
	if style_cache.has(key):
		touch_cache_key(style_cache_lru, key)
		return style_cache[key]
	var box = StyleBoxFlat.new()
	box.bg_color = safe_color
	box.set_corner_radius_all(radius)
	box.set_border_width_all(0)
	box.border_color = safe_border
	box.shadow_color = Color(UI_PANEL_SHADOW.r, UI_PANEL_SHADOW.g, UI_PANEL_SHADOW.b, 0.0)
	box.shadow_size = 0
	store_style_cache(key, box)
	return box

func soften_panel_color(color: Color) -> Color:
	return Color(
		color.r * 0.42 + UI_PANEL_FILL.r * 0.58,
		color.g * 0.42 + UI_PANEL_FILL.g * 0.58,
		color.b * 0.42 + UI_PANEL_FILL.b * 0.58,
		min(1.0, color.a)
	)

func soften_button_color(color: Color) -> Color:
	return Color(
		color.r * 0.46 + UI_PANEL_FILL.r * 0.54,
		color.g * 0.46 + UI_PANEL_FILL.g * 0.54,
		color.b * 0.46 + UI_PANEL_FILL.b * 0.54,
		min(1.0, color.a)
	)

func soften_menu_color(color: Color) -> Color:
	return Color(
		color.r * 0.36 + UI_PANEL_FILL.r * 0.64,
		color.g * 0.36 + UI_PANEL_FILL.g * 0.64,
		color.b * 0.36 + UI_PANEL_FILL.b * 0.64,
		min(1.0, color.a)
	)

func style_cache_key(color: Color, radius: int, border: Color, border_width: int, shadow_size: int = 8) -> String:
	return "%s:%d:%s:%d:%d" % [color.to_html(true), radius, border.to_html(true), border_width, shadow_size]

func store_style_cache(key: String, box: StyleBoxFlat) -> void:
	if key == "" or box == null:
		return
	style_cache[key] = box
	touch_cache_key(style_cache_lru, key)
	while style_cache.size() > STYLE_CACHE_LIMIT:
		evict_cache_key(style_cache_lru, style_cache)

func rect_full(left: float, top: float, right: float, bottom: float) -> Rect2:
	return Rect2(Vector2(left, top), Vector2(right, bottom))

func apply_rect(control: Control, rect: Rect2) -> void:
	control.anchor_left = rect.position.x
	control.anchor_top = rect.position.y
	control.anchor_right = rect.size.x
	control.anchor_bottom = rect.size.y
	control.offset_left = 0
	control.offset_top = 0
	control.offset_right = 0
	control.offset_bottom = 0

func apply_centered_rect(control: Control, center: Vector2, size: Vector2) -> void:
	control.anchor_left = center.x
	control.anchor_top = center.y
	control.anchor_right = center.x
	control.anchor_bottom = center.y
	control.offset_left = -size.x * 0.5
	control.offset_top = -size.y * 0.5
	control.offset_right = size.x * 0.5
	control.offset_bottom = size.y * 0.5

func set_status(text: String) -> void:
	if text == last_status_text:
		return
	last_status_text = text
	status_last_updated_msec = Time.get_ticks_msec()
	if status_label != null and is_instance_valid(status_label):
		# The shared status bus is refreshed by many screens. Keep its compact
		# display and its full semantic value in sync on every update.
		set_dynamic_label_text(status_label, text, "状态：" + text.strip_edges())
		status_label.set_meta("ui_state_source", "status_bus")


# ============================================================
# 图标系统 / Icon System
# ============================================================

const ICON_CODES := {
	# Navigation
	"menu": "☰",
	"back": "←",
	"forward": "→",
	"up": "↑",
	"down": "↓",

	# Actions
	"play": "▶",
	"pause": "❚❚",
	"stop": "■",
	"refresh": "↻",
	"settings": "⚙",

	# Game specific
	"coin": "●",
	"gem": "◆",
	"star": "★",
	"heart": "♥",
	"trophy": "🏆",
	"fire": "🔥",

	# Status
	"check": "✓",
	"cross": "✗",
	"warning": "⚠",
	"info": "ℹ",
	"help": "?",

	# Chinese style decorations
	"cloud": "☁",
	"sun": "☀",
	"moon": "☾",
	"bamboo": "🎋",
	"flower": "❀",
	"dragon": "🐉",
}

func make_icon_label(parent: Control, icon_name: String, size: int, color: Color) -> Label:
	"""创建图标Label"""
	var icon_code = ICON_CODES.get(icon_name, "")
	var label = make_label(parent, icon_code, size, color, true)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return label

func make_icon_button(icon_name: String, color: Color, size: int = 24, callback: Callable = Callable()) -> Button:
	"""创建图标按钮"""
	var button = Button.new()
	button.text = ICON_CODES.get(icon_name, icon_button_fallback_glyph(icon_name))
	var touch_size := maxf(UI_MIN_TOUCH_TARGET, float(size) * 1.8)
	button.custom_minimum_size = Vector2(touch_size, touch_size)
	button.tooltip_text = icon_button_action_label(icon_name)
	button.set_meta("accessible_name", icon_button_action_label(icon_name))
	button.set_meta("ui_action_name", icon_button_action_label(icon_name))
	button.set_meta("ui_icon_name", icon_name)
	configure_touch_button(button)
	button.add_theme_font_override("font", ui_cjk_font())
	button.add_theme_font_size_override("font_size", size)
	button.add_theme_color_override("font_color", color)
	button.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.4))

	apply_button_style(button, Color(0.02, 0.03, 0.04, 0.90), max(8, int(size * 0.4)), 1, 0)

	if callback.is_valid():
		connect_immediate_button_action(button, callback)

	return button

func icon_button_action_label(icon_name: String) -> String:
	match icon_name.strip_edges().to_lower():
		"x", "cross":
			return "关闭"
		"chevron-left", "arrow-left":
			return "返回上一页"
		"chevron-right", "arrow-right":
			return "进入下一页"
		"book-open":
			return "打开记录"
		"info":
			return "查看详情"
		"refresh-cw", "rotate-ccw":
			return "重新加载"
	return icon_name.strip_edges()

func icon_button_fallback_glyph(icon_name: String) -> String:
	match icon_name.strip_edges().to_lower():
		"x", "cross":
			return "×"
		"chevron-left", "arrow-left":
			return "‹"
		"chevron-right", "arrow-right":
			return "›"
		"book-open":
			return "▤"
		"info":
			return "i"
		"refresh-cw", "rotate-ccw":
			return "↻"
	return "?"

func make_icon_badge(parent: Control, rect: Rect2, icon_name: String, bg_color: Color, icon_color: Color) -> Control:
	"""创建图标徽章"""
	var badge = make_panel(parent, rect, bg_color, 10, bg_color.lightened(0.2), 0)
	var icon = make_icon_label(badge, icon_name, max(12, int(rect.size.y * 0.5)), icon_color)
	apply_rect(icon, rect_full(0.1, 0.1, 0.9, 0.9))
	return badge

func draw_icon_in_panel(parent: Control, icon_name: String, rect: Rect2, color: Color) -> void:
	"""在面板中绘制图标"""
	var container = Control.new()
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	apply_rect(container, rect)

	var icon_code = ICON_CODES.get(icon_name, "")
	var label = make_label(container, icon_code, int(min(rect.size.x, rect.size.y) * 0.6), color, true)
	label.set_anchors_preset(Control.PRESET_FULL_RECT)

	parent.add_child(container)

func lucide_icon_path(icon_name: String) -> String:
	return "res://assets/icons/lucide/%s.svg" % icon_name

func lucide_icon_texture(icon_name: String) -> Texture2D:
	if icon_name == "":
		return null
	if icon_textures.has(icon_name):
		return icon_textures[icon_name]
	var path = lucide_icon_path(icon_name)
	if not ResourceLoader.exists(path):
		icon_textures[icon_name] = null
		return null
	var texture = load(path) as Texture2D
	icon_textures[icon_name] = texture
	return texture

func add_lucide_icon(parent: Control, icon_name: String, rect: Rect2, tint: Color = Color.WHITE) -> TextureRect:
	var texture = lucide_icon_texture(icon_name)
	if texture == null:
		return null
	var icon = TextureRect.new()
	icon.name = "Icon_%s" % icon_name
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.texture = texture
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	# Lucide SVGs use currentColor, which Godot imports as black. Rebuild the
	# visible pixels from alpha so the caller's tint remains effective.
	var tint_material = get_shader_material("lucide_tint")
	if tint_material != null:
		tint_material.set_shader_parameter("icon_color", tint)
		icon.material = tint_material
	else:
		icon.modulate = tint
	apply_rect(icon, rect)
	parent.add_child(icon)
	return icon

# ===== Shared data and animation helpers =====
func numeric_count(value, fallback: int = 0) -> int:
	if value == null:
		return fallback
	if typeof(value) == TYPE_ARRAY:
		return value.size()
	return int(value)

func fx_enabled_effective() -> bool:
	if offline_sim_quiet:
		return false
	if not fx_enabled:
		return false
	# Animation entry points are also exercised independently by smoke fixtures.
	# Lazily restore the persistent layer so the first effect is not silently lost
	# when a fixture or a screen teardown has cleared it.
	if fx_layer == null or not is_instance_valid(fx_layer):
		if has_method("ensure_fx_layer"):
			call("ensure_fx_layer")
	return fx_layer != null and is_instance_valid(fx_layer)

func ui_motion_enabled() -> bool:
	return fx_enabled_effective() and not reduce_motion_enabled

func accessibility_profile_label() -> String:
	if large_text_enabled and high_contrast_enabled and reduce_motion_enabled:
		return "专注"
	if large_text_enabled and high_contrast_enabled:
		return "清晰"
	if large_text_enabled:
		return "大字"
	if high_contrast_enabled:
		return "高对比"
	if reduce_motion_enabled:
		return "减动效"
	return "标准"

func accessibility_font_size(font_size: int) -> int:
	return font_size + (4 if large_text_enabled else 0)

func accessible_text_color(color: Color) -> Color:
	if not high_contrast_enabled:
		return color
	return Color(
		clampf(color.r * 0.35 + 0.65, 0.0, 1.0),
		clampf(color.g * 0.35 + 0.65, 0.0, 1.0),
		clampf(color.b * 0.35 + 0.65, 0.0, 1.0),
		color.a
	)


func guofeng_card_title_font_size(base_size: int = 16) -> int:
	return accessibility_font_size(maxi(base_size, 16))


func guofeng_high_contrast_card_tint() -> Color:
	return Color(0.84, 0.78, 0.64, 1.0) if high_contrast_enabled else Color.WHITE


func is_wide_desktop_viewport() -> bool:
	var vp: Vector2 = Vector2.ZERO
	if has_method("effective_viewport_size"):
		var raw_vp: Variant = call("effective_viewport_size")
		if raw_vp is Vector2:
			vp = raw_vp as Vector2
	elif get_viewport() != null:
		vp = get_viewport().get_visible_rect().size
	return vp.x >= 1600.0 and vp.y >= 900.0


func guofeng_1080p_modal_scale(viewport_snapshot: Vector2 = Vector2.ZERO) -> float:
	var vp: Vector2 = viewport_snapshot
	if vp.x <= 1.0 or vp.y <= 1.0:
		if has_method("effective_viewport_size"):
			var raw_vp: Variant = call("effective_viewport_size")
			if raw_vp is Vector2:
				vp = raw_vp as Vector2
		elif get_viewport() != null:
			vp = get_viewport().get_visible_rect().size
	if vp.x < 1600.0 or vp.y < 900.0:
		return 1.0
	return clampf(minf(vp.x / 1280.0, vp.y / 720.0), 1.0, 1.35)


func guofeng_modal_font_size(base_size: int, viewport_snapshot: Vector2 = Vector2.ZERO, max_scale: float = 1.28, include_accessibility: bool = true) -> int:
	var accessible_base: int = accessibility_font_size(base_size) if include_accessibility else base_size
	var modal_scale: float = minf(guofeng_1080p_modal_scale(viewport_snapshot), maxf(1.0, max_scale))
	if modal_scale <= 1.001:
		return accessible_base
	return maxi(accessible_base, int(round(float(accessible_base) * modal_scale)))


func menu_wide_font_size(base_size: int, wide_delta: int = 0) -> int:
	if not is_wide_desktop_viewport():
		return base_size
	return base_size + wide_delta


func menu_quick_dock_metrics() -> Dictionary:
	var vp: Vector2 = Vector2(1280.0, 720.0)
	if has_method("effective_viewport_size"):
		var raw_vp: Variant = call("effective_viewport_size")
		if raw_vp is Vector2:
			vp = raw_vp as Vector2
	var compact: bool = vp.y <= 560.0 or vp.x <= 960.0
	var wide: bool = vp.x >= 1600.0 and vp.y >= 900.0
	if wide:
		return {
			"icon_left": -52.0,
			"icon_right": -6.0,
			"icon_top": -23.0,
			"icon_bottom": 23.0,
			"claim_left": -28.0,
			"claim_right": -12.0,
			"claim_top": 10.0,
			"claim_bottom": 26.0,
			"claim_min_size": Vector2(16.0, 16.0),
			"claim_font_size": 10,
			"label_left": 4.0,
			"label_right": 64.0,
			"label_font_size": 22,
		}
	if compact:
		return {
			"icon_left": -36.0,
			"icon_right": -10.0,
			"icon_top": -13.0,
			"icon_bottom": 13.0,
			"claim_left": -11.0,
			"claim_right": 2.0,
			"claim_top": -17.0,
			"claim_bottom": -4.0,
			"claim_min_size": Vector2(13.0, 13.0),
			"claim_font_size": 8,
			"label_left": -4.0,
			"label_right": 42.0,
			"label_font_size": 16,
		}
	return {
		"icon_left": -35.0,
		"icon_right": -3.0,
		"icon_top": -16.0,
		"icon_bottom": 16.0,
		"claim_left": -10.0,
		"claim_right": 3.0,
		"claim_top": -20.0,
		"claim_bottom": -7.0,
		"claim_min_size": Vector2(13.0, 13.0),
		"claim_font_size": 8,
		"label_left": 2.0,
		"label_right": 48.0,
		"label_font_size": 16,
	}


func menu_hero_grid_bounds(content_size: Vector2) -> Dictionary:
	var wide_menu: bool = content_size.x >= 1600.0
	var card_gap: int = 32 if wide_menu else 28
	var available_w: float = maxf(720.0, content_size.x * 0.83)
	var card_w: float = clampf(floor((available_w - float(card_gap * 2)) / 3.0), 220.0, 470.0 if wide_menu else 338.0)
	var row_w: float = card_w * 3.0 + float(card_gap * 2)
	var left_px: float = maxf(0.0, (content_size.x - row_w) * 0.5)
	var safe_w: float = maxf(1.0, content_size.x)
	return {
		"left_px": left_px,
		"right_px": left_px + row_w,
		"row_width": row_w,
		"card_width": card_w,
		"card_gap": card_gap,
		"left_ratio": clampf(left_px / safe_w, 0.04, 0.20),
		"right_ratio": clampf((left_px + row_w) / safe_w, 0.80, 0.96),
	}


func apply_wide_menu_scale(menu_root: Control) -> void:
	if menu_root == null or not is_instance_valid(menu_root) or not is_wide_desktop_viewport():
		return
	var quick_rail: Control = menu_root.find_child("MenuQuickActionRail", false, false) as Control
	if quick_rail == null or bool(quick_rail.get_meta("wide_menu_scale_applied", false)):
		return
	quick_rail.set_meta("wide_menu_scale_applied", true)
	var content_size: Vector2 = Vector2(1872.0, 1032.0)
	if has_method("safe_content_pixel_size"):
		var raw_cs: Variant = call("safe_content_pixel_size")
		if raw_cs is Vector2 and (raw_cs as Vector2).x > 1.0:
			content_size = raw_cs as Vector2
	var hero_grid: Dictionary = menu_hero_grid_bounds(content_size)
	var hero_left: float = float(hero_grid.get("left_ratio", 0.106))
	var hero_right: float = float(hero_grid.get("right_ratio", 0.894))
	# 1. Header rule subtitle proportional scale + flush left alignment with hero grid.
	var header: Control = menu_root.find_child("MenuTitleTextLayer", false, false) as Control
	var title_rule: Label = menu_root.find_child("MenuTitleRule", true, false) as Label
	if header != null:
		header.anchor_left = hero_left
		header.anchor_right = minf(0.440, hero_left + 0.335)
	if header != null and title_rule != null:
		var old_header_bottom: float = header.offset_bottom
		title_rule.add_theme_font_size_override("font_size", accessibility_font_size(22))
		if title_rule.autowrap_mode != TextServer.AUTOWRAP_OFF:
			configure_wrapped_label(title_rule, content_size.x * 0.335 * 0.93, 0.0, 3.0)
		var rule_h: float = ceilf(title_rule.get_combined_minimum_size().y)
		title_rule.offset_bottom = title_rule.offset_top + rule_h
		header.offset_bottom = title_rule.offset_bottom + 8.0
		var delta_h: float = header.offset_bottom - old_header_bottom
		if delta_h > 0.5:
			var tutorial_banner: Control = menu_root.find_child("MenuTutorialEntryBanner", false, false) as Control
			if tutorial_banner != null:
				tutorial_banner.offset_top += delta_h
				tutorial_banner.offset_bottom += delta_h
	# 2. Corner action buttons (新手教学 flush right with 商店; slimmer 设置 flush right).
	var tutorial_btn: Button = menu_root.find_child("MenuTutorialButton", false, false) as Button
	if tutorial_btn != null:
		tutorial_btn.anchor_left = maxf(0.760, hero_right - 0.114)
		tutorial_btn.anchor_right = hero_right
		tutorial_btn.add_theme_font_size_override("font_size", accessibility_font_size(22))
	var footer: Control = menu_root.find_child("MenuFooterTextLayer", false, false) as Control
	if footer != null:
		footer.anchor_left = hero_left
		footer.anchor_right = hero_right
		var footer_back: Control = footer.find_child("MenuFooterBackplate", false, false) as Control
		if footer_back != null and not high_contrast_enabled:
			footer_back.anchor_left = 0.000
			footer_back.anchor_right = 0.812
	var settings_btn: Button = menu_root.find_child("MenuSettingsButton", true, false) as Button
	if settings_btn != null:
		settings_btn.anchor_left = 0.856 if high_contrast_enabled else 0.860
		settings_btn.anchor_right = 0.992 if high_contrast_enabled else 1.000
		settings_btn.anchor_top = 0.210
		settings_btn.anchor_bottom = 0.820
		settings_btn.add_theme_font_size_override("font_size", accessibility_font_size(22))
	# 3. Three hero entry cards (入席开局 / 联机房间 / 商店).
	for card_name in ["MenuPrimaryOfflineCard", "MenuPrimaryOnlineCard", "MenuPrimaryShopCard"]:
		var card: Button = menu_root.find_child(str(card_name), true, false) as Button
		if card == null:
			continue
		var card_w: float = maxf(card.size.x, card.custom_minimum_size.x)
		var lane_w: float = maxf(180.0, card_w * 0.58 - 8.0)
		var card_title: Label = card.find_child("MenuCardTitleLabel", true, false) as Label
		if card_title != null:
			fit_label_font_size(card_title, lane_w, 38 if not large_text_enabled else 36, 24)
		var card_sub: Label = card.find_child("MenuCardSubtitleLabel", true, false) as Label
		if card_sub != null:
			var sub_target: int = 21 if not large_text_enabled else 23
			fit_label_font_size(card_sub, lane_w, sub_target, 16)
			if card_sub.autowrap_mode != TextServer.AUTOWRAP_OFF:
				configure_wrapped_label(card_sub, lane_w, 0.0, 2.0)
	# 4. Quick action dock icons, labels, and daily seal badge.
	var metrics: Dictionary = menu_quick_dock_metrics()
	var icon_left: float = float(metrics.get("icon_left", -56.0))
	var icon_right: float = float(metrics.get("icon_right", -10.0))
	var icon_top: float = float(metrics.get("icon_top", -23.0))
	var icon_bottom: float = float(metrics.get("icon_bottom", 23.0))
	var label_left: float = float(metrics.get("label_left", 0.0))
	var label_right: float = float(metrics.get("label_right", 68.0))
	var label_size: int = accessibility_font_size(int(metrics.get("label_font_size", 22)))
	for suffix in ["Rules", "Stats", "Achievements", "DailyLogin", "Replay"]:
		var q_icon: Control = quick_rail.find_child("MenuQuick%sIcon" % str(suffix), true, false) as Control
		if q_icon != null:
			q_icon.offset_left = icon_left
			q_icon.offset_right = icon_right
			q_icon.offset_top = icon_top
			q_icon.offset_bottom = icon_bottom
		var q_label: Label = quick_rail.find_child("MenuQuick%sLabel" % str(suffix), true, false) as Label
		if q_label != null:
			q_label.offset_left = label_left
			q_label.offset_right = label_right
			q_label.add_theme_font_size_override("font_size", label_size)
	var claim_dot: Control = quick_rail.find_child("MenuQuickDailyClaimDot", true, false) as Control
	if claim_dot != null:
		var claim_min: Vector2 = metrics.get("claim_min_size", Vector2(16.0, 16.0)) as Vector2
		claim_dot.custom_minimum_size = claim_min
		claim_dot.anchor_left = 1.0
		claim_dot.anchor_right = 1.0
		claim_dot.anchor_top = 0.0
		claim_dot.anchor_bottom = 0.0
		claim_dot.offset_left = float(metrics.get("claim_left", -28.0))
		claim_dot.offset_right = float(metrics.get("claim_right", -12.0))
		claim_dot.offset_top = float(metrics.get("claim_top", 10.0))
		claim_dot.offset_bottom = float(metrics.get("claim_bottom", 26.0))
		var claim_glyph: Label = claim_dot.find_child("MenuQuickDailyClaimGlyph", true, false) as Label
		if claim_glyph != null:
			claim_glyph.add_theme_font_size_override("font_size", int(metrics.get("claim_font_size", 10)))
	# 5. Bottom status bar chips evenly distributed inside hero-aligned footer.
	var footer_w: float = float(hero_grid.get("row_width", content_size.x * 0.788))
	var footer_chips: Array = [
		["version", "MenuVersionBadge", 0.016, 0.194],
		["currency", "MenuCurrencyBadge", 0.206, 0.456],
		["rank", "MenuRankBadge", 0.468, 0.634],
		["stats", "MenuStatsBadge", 0.646, 0.806],
	]
	if footer != null and not high_contrast_enabled:
		var wide_div_xs: Array[float] = [0.200, 0.462, 0.640]
		for d_idx in range(wide_div_xs.size()):
			var div_node: Control = footer.get_node_or_null("MenuFooterDivider_%d" % d_idx) as Control
			if div_node != null:
				div_node.anchor_left = wide_div_xs[d_idx]
				div_node.anchor_right = wide_div_xs[d_idx]
				div_node.offset_left = -8.0
				div_node.offset_right = 8.0
	for entry in footer_chips:
		var chip_id: String = str(entry[0])
		var badge_name: String = str(entry[1])
		var chip_left: float = float(entry[2])
		var chip_right: float = float(entry[3])
		var chip: Control = menu_root.find_child("MenuFooterStatusChip_%s" % chip_id, true, false) as Control
		if chip != null:
			chip.anchor_left = chip_left
			chip.anchor_right = chip_right
		var badge_lbl: Label = menu_root.find_child(badge_name, true, false) as Label
		if badge_lbl != null:
			var chip_span: float = maxf(0.10, chip_right - chip_left)
			var lbl_span: float = (badge_lbl.anchor_right - badge_lbl.anchor_left) if badge_lbl.anchor_right > badge_lbl.anchor_left + 0.01 else 0.88
			var offset_reserve: float = maxf(0.0, badge_lbl.offset_left - badge_lbl.offset_right)
			var avail_w: float = maxf(96.0, footer_w * chip_span * lbl_span - offset_reserve - 6.0)
			if badge_lbl.size.x > 40.0:
				avail_w = minf(avail_w, badge_lbl.size.x - 4.0)
			fit_label_font_size(badge_lbl, avail_w, accessibility_font_size(20), 15)
		if chip_id == "currency" and chip != null:
			for sub_node in chip.find_children("*", "", true, false):
				if sub_node is Label and sub_node != badge_lbl:
					(sub_node as Label).add_theme_font_size_override("font_size", accessibility_font_size(20))
				elif sub_node is TextureRect:
					var icon_tr: TextureRect = sub_node as TextureRect
					if icon_tr.custom_minimum_size.x > 0.0 and icon_tr.custom_minimum_size.x <= 20.0:
						icon_tr.custom_minimum_size = Vector2(24.0, 24.0)


func guofeng_dock_icon_texture(quick_id: String) -> Texture2D:
	var dock_key: String = ""
	match quick_id:
		"rules":
			dock_key = "icon_dock_rules_gpt"
		"stats":
			dock_key = "icon_dock_stats_gpt"
		"achievements":
			dock_key = "icon_dock_achievements_gpt"
		"daily_login":
			dock_key = "icon_dock_daily_gpt"
		"replay":
			dock_key = "icon_dock_replay_gpt"
	if dock_key != "":
		var authored: Texture2D = optional_gpt_illustration_texture(dock_key)
		if authored != null:
			return authored
	return optional_gpt_illustration_texture("menu_nav_" + quick_id + "_jiangnan_gpt")


func guofeng_cinnabar_seal_texture(seal_role: String) -> Texture2D:
	var key: String = ""
	match seal_role:
		"cap":
			key = "seal_cinnabar_cap_gpt"
		"done":
			key = "seal_cinnabar_done_gpt"
		"claimed":
			key = "seal_cinnabar_claimed_gpt"
		"dealer":
			key = "seal_cinnabar_dealer_gpt"
	if key != "":
		var seal_tex: Texture2D = optional_gpt_illustration_texture(key)
		if seal_tex != null:
			return seal_tex
	if seal_role == "dealer":
		return optional_gpt_illustration_texture("dealer_seal_carved_gpt")
	return null


func guofeng_empty_state_ink_texture(kind: String) -> Texture2D:
	if kind == "parlor":
		return optional_gpt_illustration_texture("empty_parlor_ink_gpt")
	if kind == "scroll":
		return optional_gpt_illustration_texture("empty_scroll_ink_gpt")
	return null


func guofeng_compass_plate_texture() -> Texture2D:
	return optional_gpt_illustration_texture("table_compass_plate_gpt")


func guofeng_hand_rail_texture() -> Texture2D:
	return optional_gpt_illustration_texture("hand_rail_rosewood_gpt")


func guofeng_table_log_texture() -> Texture2D:
	return optional_gpt_illustration_texture("table_log_dark_jade_gpt")


func guofeng_menu_hero_frame_texture() -> Texture2D:
	return optional_gpt_illustration_texture("menu_hero_frame_gold_gpt")


func guofeng_menu_hero_play_vignette_texture() -> Texture2D:
	return optional_gpt_illustration_texture("menu_hero_play_vignette_gpt")


func guofeng_meter_rail_texture() -> Texture2D:
	if not high_contrast_enabled:
		var w20_rail := optional_gpt_illustration_texture("overall_meter_bronze_rail_gpt")
		if w20_rail != null:
			return w20_rail
	return optional_gpt_illustration_texture("ui_meter_guofeng_rail_gpt")


func guofeng_meter_fill_jade_key() -> String:
	if not high_contrast_enabled:
		if optional_gpt_illustration_texture("ui_progress_guofeng_jade_gold_gpt") != null:
			return "ui_progress_guofeng_jade_gold_gpt"
		if optional_gpt_illustration_texture("overall_meter_jade_fill_gpt") != null:
			return "overall_meter_jade_fill_gpt"
	return "ui_meter_guofeng_fill_jade_gpt"


func guofeng_meter_fill_jade_texture() -> Texture2D:
	if not high_contrast_enabled:
		var p7_fill := optional_gpt_illustration_texture("ui_progress_guofeng_jade_gold_gpt")
		if p7_fill != null:
			return p7_fill
		var w20_fill := optional_gpt_illustration_texture("overall_meter_jade_fill_gpt")
		if w20_fill != null:
			return w20_fill
	return optional_gpt_illustration_texture("ui_meter_guofeng_fill_jade_gpt")


func guofeng_scrollbar_thumb_texture() -> Texture2D:
	if not high_contrast_enabled:
		var w20_thumb := optional_gpt_illustration_texture("overall_scrollbar_jade_thumb_gpt")
		if w20_thumb != null:
			return w20_thumb
	return optional_gpt_illustration_texture("ui_scrollbar_guofeng_thumb_gpt")


# Wave 24: GPT-authored sculpted antique-bronze recessed vertical scrollbar track.
func guofeng_scrollbar_track_texture() -> Texture2D:
	if not high_contrast_enabled:
		return optional_gpt_illustration_texture("overall_scrollbar_bronze_track_gpt")
	return null


# Wave 25: GPT-authored hollow Song 24k antique-gold ruyi corner focus ring.
func guofeng_focus_ring_carved_texture() -> Texture2D:
	if not high_contrast_enabled:
		return optional_gpt_illustration_texture("overall_focus_ring_carved_gpt")
	return null


func apply_guofeng_scrollbar_track_plate(plate: TextureRect, tint: Color = Color(1.0, 1.0, 1.0, 0.94), keep_plate_texture: bool = false) -> bool:
	if plate == null or high_contrast_enabled:
		return false
	var track_tex := guofeng_scrollbar_track_texture()
	if track_tex == null:
		return false
	configure_guofeng_button_slice(plate, true, 10, 0.35, track_tex, keep_plate_texture)
	if not keep_plate_texture:
		plate.modulate = Color.WHITE
		plate.self_modulate = Color.WHITE
	var edges := plate.get_node_or_null("AuthoredBitmapEdges") as NinePatchRect
	if edges != null:
		edges.patch_margin_left = 10
		edges.patch_margin_right = 10
		edges.patch_margin_top = 20
		edges.patch_margin_bottom = 20
		edges.draw_center = true
		edges.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		edges.self_modulate = tint
	return true


func guofeng_daily_milestone_frame_texture() -> Texture2D:
	return optional_gpt_illustration_texture("daily_milestone_gold_frame_gpt")


func guofeng_chat_bubble_texture() -> Texture2D:
	if not high_contrast_enabled:
		var silk_bubble := optional_gpt_illustration_texture("overall_chat_bubble_silk_gpt")
		if silk_bubble != null:
			return silk_bubble
	return optional_gpt_illustration_texture("chat_bubble_guofeng_gpt")


func guofeng_yaku_chip_plaque_texture() -> Texture2D:
	return optional_gpt_illustration_texture("yaku_chip_plaque_gpt")


func guofeng_battle_dock_lacquer_texture() -> Texture2D:
	return optional_gpt_illustration_texture("battle_dock_lacquer_gpt")


func guofeng_tile_jade_body_texture() -> Texture2D:
	var tex := optional_gpt_illustration_texture("tile_jade_body_bevel_gpt")
	return tex if tex != null else optional_gpt_illustration_texture("table_tile_back_celadon_gpt")


func guofeng_tile_standing_shell_texture() -> Texture2D:
	var tex_v3 := optional_gpt_illustration_texture("tile_standing_jade_shell_v3_gpt")
	if tex_v3 != null:
		return tex_v3
	var tex_v2 := optional_gpt_illustration_texture("tile_standing_jade_shell_v2_gpt")
	if tex_v2 != null:
		return tex_v2
	var tex := optional_gpt_illustration_texture("tile_standing_jade_shell_gpt")
	return tex if tex != null else guofeng_tile_jade_body_texture()


func guofeng_tile_lying_block_texture() -> Texture2D:
	var tex := optional_gpt_illustration_texture("tile_lying_jade_block_gpt")
	return tex if tex != null else guofeng_tile_jade_body_texture()


func guofeng_seat_carved_frame_texture() -> Texture2D:
	return optional_gpt_illustration_texture("seat_plaque_carved_frame_gpt")


func guofeng_river_inlay_mat_texture() -> Texture2D:
	return optional_gpt_illustration_texture("battle_river_inlay_mat_gpt")


func guofeng_tile_porcelain_rim_texture() -> Texture2D:
	var tex := optional_gpt_illustration_texture("tile_specular_glaze_gpt")
	return tex if tex != null else optional_gpt_illustration_texture("tile_porcelain_glaze_rim_gpt")


func guofeng_tile_select_gold_aura_texture() -> Texture2D:
	var tex_v2 := optional_gpt_illustration_texture("tile_select_aura_v2_gpt")
	if tex_v2 != null:
		return tex_v2
	return optional_gpt_illustration_texture("tile_select_gold_aura_gpt")


func guofeng_center_compass_dial_texture() -> Texture2D:
	return optional_gpt_illustration_texture("center_compass_dial_ring_gpt")


func guofeng_top_hud_phase_ribbon_texture() -> Texture2D:
	return optional_gpt_illustration_texture("top_hud_phase_ribbon_gpt")


func guofeng_table_corner_brass_texture() -> Texture2D:
	return optional_gpt_illustration_texture("table_corner_brass_inlay_gpt")


func guofeng_hand_rail_groove_texture() -> Texture2D:
	return optional_gpt_illustration_texture("hand_rail_groove_shadow_gpt")


func guofeng_center_felt_medallion_texture() -> Texture2D:
	return optional_gpt_illustration_texture("center_table_felt_medallion_gpt")


func guofeng_modal_header_divider_texture() -> Texture2D:
	return optional_gpt_illustration_texture("modal_header_divider_gold_gpt")


func guofeng_tile_studio_rim_sheen_texture() -> Texture2D:
	return optional_gpt_illustration_texture("tile_studio_rim_sheen_gpt")


func guofeng_action_dock_brass_frame_texture() -> Texture2D:
	return optional_gpt_illustration_texture("action_dock_brass_frame_gpt")


func guofeng_settlement_win_tile_frame_texture() -> Texture2D:
	return optional_gpt_illustration_texture("settlement_win_tile_frame_gpt")


func guofeng_tile_lying_bevel_glaze_texture() -> Texture2D:
	return optional_gpt_illustration_texture("tile_lying_bevel_glaze_gpt")


func guofeng_top_hud_brass_trim_texture() -> Texture2D:
	return optional_gpt_illustration_texture("top_hud_brass_trim_gpt")


func guofeng_menu_title_ornament_rule_texture() -> Texture2D:
	return optional_gpt_illustration_texture("menu_title_ornament_rule_gpt")


func guofeng_tile_lifted_cast_shadow_texture() -> Texture2D:
	var tex_v2 := optional_gpt_illustration_texture("tile_lifted_cast_shadow_v2_gpt")
	if tex_v2 != null:
		return tex_v2
	return optional_gpt_illustration_texture("tile_lifted_cast_shadow_gpt")


func guofeng_seat_active_gold_crest_texture() -> Texture2D:
	return optional_gpt_illustration_texture("seat_active_gold_crest_gpt")


func guofeng_center_wind_active_seal_texture() -> Texture2D:
	return optional_gpt_illustration_texture("center_wind_active_seal_gpt")


func guofeng_tile_hand_bottom_occlusion_texture() -> Texture2D:
	var v2 := optional_gpt_illustration_texture("tile_hand_bottom_occlusion_v2_gpt")
	if v2 != null:
		return v2
	return optional_gpt_illustration_texture("tile_hand_bottom_occlusion_gpt")


func guofeng_river_last_discard_ring_texture() -> Texture2D:
	return optional_gpt_illustration_texture("river_last_discard_ring_gpt")


func guofeng_loading_emblem_halo_texture() -> Texture2D:
	if not high_contrast_enabled:
		var w28_tray := optional_gpt_illustration_texture("overall_loading_tile_tray_gpt")
		if w28_tray != null:
			return w28_tray
		var tray_tex := optional_gpt_illustration_texture("overall_loading_medallion_tray_gpt")
		if tray_tex != null:
			return tray_tex
	return optional_gpt_illustration_texture("loading_emblem_halo_gpt")


# Wave 15: GPT-authored tile glaze / occlusion overlays, concealed jade-ivory
# back, lacquer seat plaque and felt ambient vignette (bitmap-only layers).
func guofeng_tile_face_gloss_sheen_texture() -> Texture2D:
	return optional_gpt_illustration_texture("tile_face_gloss_sheen_gpt")


func guofeng_tile_face_inner_ao_texture() -> Texture2D:
	return optional_gpt_illustration_texture("tile_face_inner_ao_gpt")


# Wave 15 r2: GPT blank tile bodies whose bottom ~13-15% is the visible front
# side wall (ivory for concealed backs; ivory-over-jade for face-up tiles).
func guofeng_tile_concealed_body_texture() -> Texture2D:
	return optional_gpt_illustration_texture("tile_body_ivory_block_gpt")


func guofeng_tile_lying_body_texture() -> Texture2D:
	var v2 := optional_gpt_illustration_texture("tile_lying_body_ivory_jade_v2_gpt")
	if v2 != null:
		return v2
	return optional_gpt_illustration_texture("tile_lying_body_ivory_jade_gpt")


# Wave 17: GPT felt-grounded lying shadow (river/melds only) & carved status jewel bar.
func guofeng_tile_lying_felt_shadow_texture() -> Texture2D:
	return optional_gpt_illustration_texture("tile_lying_felt_shadow_gpt")


func guofeng_tile_status_jewel_bar_texture() -> Texture2D:
	return optional_gpt_illustration_texture("tile_status_jewel_bar_gpt")


# Wave 18 + Wave 24: GPT double-tier wall stack (v2 unifies luminous imperial jade stratum
# with Wave-23 river/meld walls), concealed inter-tile crevice AO, and standing tile micro-sculpt.
func guofeng_tile_back_jade_ivory_texture() -> Texture2D:
	var v2 := optional_gpt_illustration_texture("tile_back_jade_ivory_v2_gpt")
	if v2 != null:
		return v2
	return optional_gpt_illustration_texture("tile_back_jade_ivory_gpt")


func guofeng_tile_wall_double_stack_texture() -> Texture2D:
	var v2 := optional_gpt_illustration_texture("tile_wall_double_stack_v2_gpt")
	if v2 != null:
		return v2
	return optional_gpt_illustration_texture("tile_wall_double_stack_gpt")


func guofeng_tile_concealed_seam_ao_texture() -> Texture2D:
	return optional_gpt_illustration_texture("tile_concealed_seam_ao_gpt")


func guofeng_tile_hand_face_micro_sculpt_texture() -> Texture2D:
	var v2 := optional_gpt_illustration_texture("tile_hand_micro_sculpt_v2_gpt")
	if v2 != null:
		return v2
	return optional_gpt_illustration_texture("tile_hand_face_micro_sculpt_gpt")


# Wave 19: unified screen-down rotated meld body/shadow, continuous wall rampart shadow,
# warm amber-gold liuli last-discard corona, and standing tile porcelain shoulder glaze.
func guofeng_tile_meld_side_body_texture() -> Texture2D:
	var v2 := optional_gpt_illustration_texture("tile_meld_side_body_v2_gpt")
	if v2 != null:
		return v2
	return optional_gpt_illustration_texture("tile_meld_side_body_gpt")


func guofeng_tile_meld_side_shadow_texture() -> Texture2D:
	return optional_gpt_illustration_texture("tile_meld_side_shadow_gpt")


func guofeng_tile_wall_continuous_shadow_texture() -> Texture2D:
	return optional_gpt_illustration_texture("tile_wall_continuous_shadow_gpt")


func guofeng_tile_last_discard_liuli_halo_texture() -> Texture2D:
	return optional_gpt_illustration_texture("tile_last_discard_liuli_halo_gpt")


func guofeng_tile_hand_jade_glaze_texture() -> Texture2D:
	# Wave 22 + Wave 26: dual-shoulder tumbled bone-porcelain specular bevel & lower-chamfer
	# catchlight replaces previous glaze in-place (zero extra nodes/overdraw, 0% center alpha).
	var bevel_v3 := optional_gpt_illustration_texture("tile_hand_porcelain_bevel_v3_gpt")
	if bevel_v3 != null:
		return bevel_v3
	var bevel_v2 := optional_gpt_illustration_texture("tile_hand_porcelain_bevel_v2_gpt")
	if bevel_v2 != null:
		return bevel_v2
	var bevel := optional_gpt_illustration_texture("tile_hand_porcelain_bevel_gpt")
	if bevel != null:
		return bevel
	return optional_gpt_illustration_texture("tile_hand_jade_glaze_gpt")


# Wave 21–22: convex bone-porcelain domed sheen for lying river/meld tiles & interlocking meld joint crease.
func guofeng_tile_lying_porcelain_sheen_texture() -> Texture2D:
	var domed_v2 := optional_gpt_illustration_texture("tile_lying_porcelain_domed_v2_gpt")
	if domed_v2 != null:
		return domed_v2
	return optional_gpt_illustration_texture("tile_lying_porcelain_sheen_gpt")


func guofeng_tile_meld_joint_ao_texture() -> Texture2D:
	return optional_gpt_illustration_texture("tile_meld_joint_ao_gpt")


# Wave 20: warm sandalwood Xuan-paper contact shadow, river bottom lip crease,
# top opponent curved jade sheen, and lifted hand rosewood groove void shadow.
func guofeng_tile_paper_contact_shadow_texture() -> Texture2D:
	return optional_gpt_illustration_texture("tile_paper_contact_shadow_gpt")


func guofeng_tile_lying_bottom_lip_crease_texture() -> Texture2D:
	return optional_gpt_illustration_texture("tile_lying_bottom_lip_crease_gpt")


func guofeng_tile_opp_top_jade_sheen_texture() -> Texture2D:
	return optional_gpt_illustration_texture("tile_opp_top_jade_sheen_gpt")


func guofeng_tile_lifted_groove_void_texture() -> Texture2D:
	return optional_gpt_illustration_texture("tile_lifted_groove_void_gpt")


func guofeng_seat_jade_lacquer_plaque_texture() -> Texture2D:
	return optional_gpt_illustration_texture("seat_plaque_jade_lacquer_gpt")


func guofeng_table_felt_ambient_vignette_texture() -> Texture2D:
	return optional_gpt_illustration_texture("table_felt_ambient_vignette_gpt")


# Wave 16: GPT-authored center compass, carved rosewood hand tray, and Xuan-paper top HUD chrome.
func guofeng_center_compass_jade_bronze_texture() -> Texture2D:
	return optional_gpt_illustration_texture("center_compass_jade_bronze_gpt")


func guofeng_center_compass_dial_brass_texture() -> Texture2D:
	return optional_gpt_illustration_texture("center_compass_dial_brass_gpt")


func guofeng_center_wind_active_seal_carved_texture() -> Texture2D:
	return optional_gpt_illustration_texture("center_wind_active_seal_carved_gpt")


func guofeng_hand_rail_carved_rosewood_texture() -> Texture2D:
	return optional_gpt_illustration_texture("hand_rail_carved_rosewood_gpt")


func guofeng_hand_rail_groove_carved_texture() -> Texture2D:
	return optional_gpt_illustration_texture("hand_rail_groove_carved_gpt")


func guofeng_top_hud_scroll_header_texture() -> Texture2D:
	return optional_gpt_illustration_texture("top_hud_scroll_header_gpt")


func guofeng_top_hud_rosewood_moulding_texture() -> Texture2D:
	return optional_gpt_illustration_texture("top_hud_rosewood_moulding_gpt")


func guofeng_top_hud_phase_cartouche_texture() -> Texture2D:
	return optional_gpt_illustration_texture("top_hud_phase_cartouche_gpt")


# Wave 17: GPT-authored battle-chrome polish (compact card rosewood frame, carved
# lacquer action dock, miniature jade-lacquer archive plaques, refined river brocade mat).
func guofeng_card_frame_rosewood_gold_texture() -> Texture2D:
	return optional_gpt_illustration_texture("card_frame_rosewood_gold_gpt")


func guofeng_battle_dock_carved_lacquer_texture() -> Texture2D:
	var v2_tex := optional_gpt_illustration_texture("battle_dock_carved_lacquer_v2_gpt")
	if v2_tex != null:
		return v2_tex
	return optional_gpt_illustration_texture("battle_dock_carved_lacquer_gpt")


func guofeng_mini_jade_plaque_button_texture() -> Texture2D:
	return optional_gpt_illustration_texture("mini_jade_plaque_btn_gpt")


func guofeng_river_inlay_mat_w17_texture() -> Texture2D:
	return optional_gpt_illustration_texture("battle_river_inlay_mat_w17_gpt")


# Wave 18: GPT-authored battle-chrome polish (inset active-seat jade gold glow,
# restrained hand-prompt jade inscription ribbon, feathered airy Song meld mat).
func guofeng_seat_active_jade_gold_glow_texture() -> Texture2D:
	return optional_gpt_illustration_texture("seat_active_jade_gold_glow_gpt")


func guofeng_hand_prompt_jade_ribbon_texture() -> Texture2D:
	return optional_gpt_illustration_texture("hand_prompt_jade_ribbon_gpt")


func guofeng_meld_inlay_feathered_mat_texture() -> Texture2D:
	return optional_gpt_illustration_texture("meld_inlay_feathered_mat_gpt")


# Wave 19: GPT-authored final battle polish (carved cinnabar dealer square seal,
# top HUD vertical bronze ruyi dividers, whisper-subtle felt Song brocade watermark).
func guofeng_dealer_seal_cinnabar_carved_texture() -> Texture2D:
	return optional_gpt_illustration_texture("dealer_seal_cinnabar_carved_gpt")


func guofeng_top_hud_vertical_divider_texture() -> Texture2D:
	return optional_gpt_illustration_texture("top_hud_vertical_divider_gpt")


func guofeng_table_felt_brocade_aura_texture() -> Texture2D:
	return optional_gpt_illustration_texture("table_felt_brocade_aura_gpt")


# Wave 20: GPT hollow inner-recess shadow under wooden table rim + carved porcelain-jade yaku chip.
func guofeng_table_rim_inner_shadow_texture() -> Texture2D:
	return optional_gpt_illustration_texture("table_rim_inner_shadow_gpt")


func guofeng_yaku_chip_carved_jade_texture() -> Texture2D:
	var v2_tex := optional_gpt_illustration_texture("yaku_chip_carved_jade_v2_gpt")
	if v2_tex != null:
		return v2_tex
	return optional_gpt_illustration_texture("yaku_chip_carved_jade_gpt")


# Wave 21: GPT Song cloud-scroll compass inner-well medallion + imperial Xuan-paper settlement header scroll crest.
func guofeng_center_compass_well_medallion_texture() -> Texture2D:
	return optional_gpt_illustration_texture("center_compass_well_medallion_gpt")


# Wave 30: GPT carved dark-lacquer & 24k gold Song battle alert cartouche (danger discard + online disconnect).
func guofeng_battle_alert_plaque_texture() -> Texture2D:
	return optional_gpt_illustration_texture("table_battle_alert_plaque_gpt")


func guofeng_settlement_header_scroll_crest_texture() -> Texture2D:
	return optional_gpt_illustration_texture("settlement_header_scroll_crest_gpt")


# Wave 31: GPT luminous warm Song champagne-ivory & 24k gold celebratory settlement header scroll crest.
func guofeng_settlement_victory_crest_banner_texture() -> Texture2D:
	return optional_gpt_illustration_texture("settlement_victory_crest_banner_gpt")


# Wave 31: GPT recessed warm Song Xuan-paper calligraphy input well with slender antique-gold rim (shared with screens.gd.part).
func guofeng_overall_input_parchment_well_texture() -> Texture2D:
	return optional_gpt_illustration_texture("overall_input_parchment_well_gpt")


# Wave 22: GPT Song cinnabar-vermilion & antique-gold enamel fill bar for pending-claim countdowns.
func guofeng_claim_timer_cinnabar_fill_texture() -> Texture2D:
	return optional_gpt_illustration_texture("claim_timer_cinnabar_fill_gpt")


# Wave 25: GPT Song imperial cinnabar-lacquer & antique-gold ruyi scholar seal medallion for action stamps & warning crests.
func guofeng_battle_action_call_seal_texture() -> Texture2D:
	return optional_gpt_illustration_texture("battle_action_call_seal_gpt")


# Wave 17: GPT-authored overall-UI chrome (secondary page walnut-gold frame,
# Xuan-paper scroll header band, toast scroll plaque, home menu rosewood bar).
func guofeng_overall_page_frame_texture() -> Texture2D:
	return optional_gpt_illustration_texture("overall_page_frame_walnut_gold_gpt")


func guofeng_overall_page_header_scroll_texture() -> Texture2D:
	return optional_gpt_illustration_texture("overall_page_header_scroll_gpt")


func guofeng_overall_toast_scroll_plaque_texture() -> Texture2D:
	return optional_gpt_illustration_texture("overall_toast_scroll_plaque_gpt")


# Pass 8 Commercial AAA Polish — Track A RGBA texture accessors.
func guofeng_keycap_pill_ivory_gold_texture() -> Texture2D:
	return optional_gpt_illustration_texture("ui_keycap_pill_ivory_gold_gpt")


func guofeng_stats_ledger_row_plaque_texture() -> Texture2D:
	return optional_gpt_illustration_texture("stats_ledger_row_plaque_gpt")


func guofeng_battle_tenpai_badge_texture() -> Texture2D:
	return optional_gpt_illustration_texture("battle_tenpai_badge_gpt")


func guofeng_overall_menu_footer_rosewood_texture() -> Texture2D:
	return optional_gpt_illustration_texture("overall_menu_footer_rosewood_gpt")


# Wave 18: GPT-authored overall inner-card silk plate, carved imperial-jade
# featured card/keycap, and antique-gold section rule divider.
func guofeng_overall_inner_card_silk_texture() -> Texture2D:
	return optional_gpt_illustration_texture("overall_inner_card_silk_gpt")


func guofeng_overall_featured_card_jade_texture() -> Texture2D:
	return optional_gpt_illustration_texture("overall_featured_card_jade_gpt")


func guofeng_overall_section_rule_gold_texture() -> Texture2D:
	return optional_gpt_illustration_texture("overall_section_rule_gold_gpt")


# Wave 19: GPT-authored recessed Song Xuan-paper & rosewood input field cartouche.
func guofeng_overall_input_field_rosewood_texture() -> Texture2D:
	return optional_gpt_illustration_texture("overall_input_field_rosewood_gpt")


# Wave 21: GPT-authored carved imperial-jade medallion pedestal & cinnabar alert folio.
func guofeng_overall_medallion_pedestal_texture() -> Texture2D:
	return optional_gpt_illustration_texture("overall_medallion_pedestal_gpt")


func guofeng_overall_warning_card_cinnabar_texture() -> Texture2D:
	return optional_gpt_illustration_texture("overall_warning_card_cinnabar_gpt")


# Wave 22: GPT-authored carved Song treasury currency pill plaque.
func guofeng_overall_currency_jade_pill_texture() -> Texture2D:
	return optional_gpt_illustration_texture("overall_currency_jade_pill_gpt")


# Wave 23: GPT-authored Song imperial spun-gold Day-7 grand-prize milestone plaque.
func guofeng_overall_daily_day7_gold_card_texture() -> Texture2D:
	return optional_gpt_illustration_texture("overall_daily_day7_gold_card_gpt")


# Wave 29: GPT-authored luminous Song brocade-silk ceremonial reward altar cartouche for 09_daily_login.
func guofeng_overall_daily_reward_altar_texture() -> Texture2D:
	return optional_gpt_illustration_texture("overall_daily_reward_altar_gpt")


func apply_guofeng_daily_day7_gold_plate(plate: TextureRect, tint: Color = Color.WHITE) -> bool:
	if plate == null or high_contrast_enabled:
		return false
	var gold_tex := guofeng_overall_daily_day7_gold_card_texture()
	if gold_tex == null:
		return false
	var old_edges := plate.get_node_or_null("AuthoredBitmapEdges") as Control
	if old_edges != null:
		old_edges.visible = false
	plate.texture = gold_tex
	plate.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	plate.stretch_mode = TextureRect.STRETCH_SCALE
	plate.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	plate.self_modulate = tint
	return true


func apply_guofeng_currency_pill_plate(plate: TextureRect, slice_scale: float = 0.28, tint: Color = Color.WHITE) -> bool:
	if plate == null or high_contrast_enabled:
		return false
	var pill_tex := guofeng_overall_currency_jade_pill_texture()
	if pill_tex == null:
		return false
	configure_guofeng_button_slice(plate, true, 48, slice_scale, pill_tex, false)
	var edges := plate.get_node_or_null("AuthoredBitmapEdges") as NinePatchRect
	if edges != null:
		edges.patch_margin_left = 48
		edges.patch_margin_right = 48
		edges.patch_margin_top = 22
		edges.patch_margin_bottom = 22
		edges.draw_center = true
		edges.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		edges.self_modulate = tint
	return true


func apply_guofeng_warning_card_plate(plate: TextureRect, slice_scale: float = 0.28, tint: Color = Color.WHITE, keep_plate_texture: bool = false) -> bool:
	if plate == null or high_contrast_enabled:
		return false
	var warn_tex := guofeng_overall_warning_card_cinnabar_texture()
	if warn_tex == null:
		return false
	configure_guofeng_button_slice(plate, true, 36, slice_scale, warn_tex, keep_plate_texture)
	var edges := plate.get_node_or_null("AuthoredBitmapEdges") as NinePatchRect
	if edges != null:
		edges.draw_center = true
		edges.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		edges.self_modulate = tint
	return true


func apply_guofeng_input_field_plate(plate: TextureRect, focused: bool = false, keep_plate_texture: bool = true) -> bool:
	if plate == null or high_contrast_enabled:
		return false
	var field_tex := guofeng_overall_input_field_rosewood_texture()
	if field_tex == null:
		return false
	configure_guofeng_button_slice(plate, true, 24, 0.38, field_tex, keep_plate_texture)
	var edges := plate.get_node_or_null("AuthoredBitmapEdges") as NinePatchRect
	if edges != null:
		edges.draw_center = true
		edges.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		edges.self_modulate = Color(1.03, 1.00, 0.93, 1.0) if focused else Color(0.99, 0.98, 0.95, 1.0)
	return true


func apply_guofeng_silk_card_plate(plate: TextureRect, slice_scale: float = 0.36, tint: Color = Color.WHITE, keep_plate_texture: bool = false, preserve_plate_modulate: bool = false) -> bool:
	if plate == null or high_contrast_enabled:
		return false
	var silk_tex := guofeng_overall_inner_card_silk_texture()
	if silk_tex == null:
		return false
	configure_guofeng_button_slice(plate, true, 52, slice_scale, silk_tex, keep_plate_texture)
	if preserve_plate_modulate:
		plate.self_modulate = Color.WHITE
	var edges := plate.get_node_or_null("AuthoredBitmapEdges") as NinePatchRect
	if edges != null:
		edges.draw_center = true
		edges.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		edges.self_modulate = tint
	return true


func apply_guofeng_featured_jade_plate(plate: TextureRect, slice_scale: float = 0.34, tint: Color = Color.WHITE) -> bool:
	if plate == null or high_contrast_enabled:
		return false
	var jade_tex := guofeng_overall_featured_card_jade_texture()
	if jade_tex == null:
		return false
	configure_guofeng_button_slice(plate, true, 56, slice_scale, jade_tex, false)
	var edges := plate.get_node_or_null("AuthoredBitmapEdges") as NinePatchRect
	if edges != null:
		edges.patch_margin_top = 42
		edges.patch_margin_bottom = 42
		edges.draw_center = true
		edges.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		edges.self_modulate = tint
	return true


func add_guofeng_section_rule(parent: Control, rule_name: String, rect: Rect2, alpha: float = 0.90, flush_stretch: bool = true) -> TextureRect:
	if parent == null or high_contrast_enabled:
		return null
	var existing := parent.get_node_or_null(rule_name) as TextureRect
	if existing != null:
		return existing
	var rule_tex := guofeng_overall_section_rule_gold_texture()
	if rule_tex == null:
		rule_tex = guofeng_modal_header_divider_texture()
	if rule_tex == null:
		return null
	var rule := TextureRect.new()
	rule.name = rule_name
	rule.texture = rule_tex
	rule.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	# Pass 8.1 (P1-4): full-width flush stretch + >=18px visual height keeps 1536x96 9px antique-gold
	# rails crisp across 720p/1080p instead of shrinking to a centered stub or washing out at 8px.
	rule.stretch_mode = TextureRect.STRETCH_SCALE if flush_stretch else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rule.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rule.modulate = Color(1.0, 1.0, 1.0, alpha)
	apply_rect(rule, rect)
	var span_y: float = rect.size.y - rect.position.y
	if flush_stretch and span_y > 0.0001 and span_y < 0.022:
		rule.offset_top = -3.0
		rule.offset_bottom = 3.0
	parent.add_child(rule)
	return rule


func attach_guofeng_walnut_frame(panel: Control, frame_name: String, slice_scale: float = 0.60, z_ord: int = 2) -> TextureRect:
	if panel == null or high_contrast_enabled:
		return null
	var existing := panel.get_node_or_null(frame_name) as TextureRect
	if existing != null:
		return existing
	var frame_tex := guofeng_overall_page_frame_texture()
	var margin := 44
	if frame_tex == null:
		frame_tex = optional_gpt_illustration_texture("settlement_frame_walnut_gold_gpt")
		if frame_tex != null:
			var fallback_scale: float = clampf(336.0 / maxf(1.0, frame_tex.get_size().x), 0.125, 1.0)
			margin = int(round(24.0 / fallback_scale))
			slice_scale = fallback_scale
	if frame_tex == null:
		return null
	var host := TextureRect.new()
	host.name = frame_name
	host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.z_index = z_ord
	apply_rect(host, rect_full(0.0, 0.0, 1.0, 1.0))
	panel.add_child(host)
	configure_guofeng_button_slice(host, true, margin, slice_scale, frame_tex, false)
	var edges := host.get_node_or_null("AuthoredBitmapEdges") as NinePatchRect
	if edges != null:
		edges.draw_center = false
		edges.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		edges.self_modulate = Color.WHITE
	return host


func attach_guofeng_header_scroll_band(panel: Control, band_name: String, bottom_anchor: float = 0.116, insert_after_node: Control = null) -> TextureRect:
	if panel == null or high_contrast_enabled or bottom_anchor <= 0.01:
		return null
	var existing := panel.get_node_or_null(band_name) as TextureRect
	if existing != null:
		existing.anchor_bottom = bottom_anchor
		return existing
	var band_tex := guofeng_overall_page_header_scroll_texture()
	if band_tex == null:
		return null
	var band := TextureRect.new()
	band.name = band_name
	band.texture = band_tex
	band.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	band.stretch_mode = TextureRect.STRETCH_SCALE
	band.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	band.self_modulate = Color(1.0, 1.0, 1.0, 0.96)
	apply_rect(band, rect_full(0.0, 0.0, 1.0, bottom_anchor))
	panel.add_child(band)
	if insert_after_node != null and insert_after_node.get_parent() == panel:
		panel.move_child(band, mini(panel.get_child_count() - 1, insert_after_node.get_index() + 1))
	else:
		panel.move_child(band, 0)
	return band


func attach_guofeng_scaled_nine_patch(
	parent: Control,
	node_name: String,
	tex: Texture2D,
	ref_width: float,
	logical_margin: int,
	tint: Color = Color.WHITE,
	draw_center: bool = false,
	behind_parent: bool = false
) -> Control:
	if parent == null or tex == null:
		return null
	var tex_size: Vector2 = tex.get_size()
	var tex_scale: float = clampf(maxf(1.0, ref_width) / maxf(1.0, tex_size.x), 0.125, 1.0)
	var max_safe_margin: int = maxi(1, int(floor(minf(tex_size.x, tex_size.y) * 0.45)))
	var scaled_margin: int = mini(max_safe_margin, int(round(float(maxi(1, logical_margin)) / tex_scale)))
	var host: TextureRect = parent.get_node_or_null(node_name) as TextureRect
	if host == null:
		host = TextureRect.new()
		host.name = node_name
		host.mouse_filter = Control.MOUSE_FILTER_IGNORE
		host.show_behind_parent = behind_parent
		apply_rect(host, rect_full(0.0, 0.0, 1.0, 1.0))
		parent.add_child(host)
	else:
		host.show_behind_parent = behind_parent
	configure_guofeng_button_slice(host, true, scaled_margin, tex_scale, tex, false)
	var edges: NinePatchRect = host.get_node_or_null("AuthoredBitmapEdges") as NinePatchRect
	if edges != null:
		edges.draw_center = draw_center
		edges.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		edges.self_modulate = tint
	return host


func attach_guofeng_card_rosewood_rim(target: Control, rim_name: String, margin: int = 16, alpha: float = 0.92) -> Control:
	if target == null or high_contrast_enabled:
		return null
	var existing: Control = target.get_node_or_null(rim_name) as Control
	if existing != null:
		return existing
	var rim_tex: Texture2D = guofeng_card_frame_rosewood_gold_texture()
	if rim_tex == null:
		return null
	return attach_guofeng_scaled_nine_patch(target, rim_name, rim_tex, 320.0, margin, Color(1.0, 1.0, 1.0, alpha), false, false)


func add_guofeng_header_divider(parent: Control, divider_name: String, rect: Rect2, alpha: float = 0.86) -> TextureRect:
	if parent == null:
		return null
	var divider_tex := guofeng_modal_header_divider_texture()
	if divider_tex == null:
		return null
	var divider := TextureRect.new()
	divider.name = divider_name
	divider.texture = divider_tex
	divider.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	divider.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	divider.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	divider.modulate = Color(1.0, 1.0, 1.0, alpha)
	apply_rect(divider, rect)
	parent.add_child(divider)
	return divider


func guofeng_tile_soft_shadow_texture() -> Texture2D:
	var tex := optional_gpt_illustration_texture("tile_soft_shadow_gpt")
	return tex if tex != null else optional_gpt_illustration_texture("table_tile_back_celadon_gpt")


func guofeng_soft_elevation_shadow_texture() -> Texture2D:
	return optional_gpt_illustration_texture("ui_soft_elevation_shadow_gpt")


func _sync_guofeng_elevation_shadow_margins_by_id(shadow_id: int) -> void:
	var nine_shadow := node_from_instance_id(shadow_id) as NinePatchRect
	if nine_shadow == null or not is_instance_valid(nine_shadow):
		return
	var sz: Vector2 = nine_shadow.size
	if not is_finite(sz.x) or not is_finite(sz.y) or sz.x <= 1.0 or sz.y <= 1.0:
		return
	# Pass 7 (B5.2): clamp 72px NinePatch margins proportionally on compact targets (<144px)
	# so Godot never expands the shadow minimum size past ActionDock/TopHud/HandTray/SeatPanel.
	var mx: int = clampi(int(floorf(sz.x * 0.44)), 8, 72)
	var my: int = clampi(int(floorf(sz.y * 0.44)), 8, 72)
	nine_shadow.patch_margin_left = mx
	nine_shadow.patch_margin_right = mx
	nine_shadow.patch_margin_top = my
	nine_shadow.patch_margin_bottom = my


func attach_guofeng_elevation_shadow(target: Control, shadow_name: String, spread_ltrb: Vector4 = Vector4(12.0, 8.0, 14.0, 18.0), alpha: float = 0.54, host_parent: Control = null, insert_before_target: bool = false, compact_stretch: bool = false) -> Control:
	if target == null:
		return null
	var shadow_tex := guofeng_soft_elevation_shadow_texture()
	if shadow_tex == null:
		return null
	var shadow: Control
	var nine_shadow: NinePatchRect = null
	if compact_stretch:
		var tex_shadow := TextureRect.new()
		tex_shadow.texture = shadow_tex
		tex_shadow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex_shadow.stretch_mode = TextureRect.STRETCH_SCALE
		tex_shadow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		shadow = tex_shadow
	else:
		nine_shadow = NinePatchRect.new()
		nine_shadow.texture = shadow_tex
		nine_shadow.draw_center = false
		nine_shadow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		# Start with safe compact margins so NinePatchRect never enforces a 144x144 min-size
		# before the first layout pass; resized callback upgrades cleanly up to 72px.
		nine_shadow.patch_margin_left = 18
		nine_shadow.patch_margin_right = 18
		nine_shadow.patch_margin_top = 18
		nine_shadow.patch_margin_bottom = 18
		shadow = nine_shadow
	shadow.name = shadow_name
	shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shadow.modulate = Color(1.0, 1.0, 1.0, alpha)
	if host_parent != null:
		shadow.anchor_left = target.anchor_left
		shadow.anchor_top = target.anchor_top
		shadow.anchor_right = target.anchor_right
		shadow.anchor_bottom = target.anchor_bottom
		shadow.offset_left = target.offset_left - spread_ltrb.x
		shadow.offset_top = target.offset_top - spread_ltrb.y
		shadow.offset_right = target.offset_right + spread_ltrb.z
		shadow.offset_bottom = target.offset_bottom + spread_ltrb.w
		host_parent.add_child(shadow)
		if insert_before_target and target.get_parent() == host_parent:
			host_parent.move_child(shadow, maxi(0, target.get_index()))
	else:
		shadow.show_behind_parent = true
		shadow.set_anchors_preset(Control.PRESET_FULL_RECT)
		shadow.offset_left = -spread_ltrb.x
		shadow.offset_top = -spread_ltrb.y
		shadow.offset_right = spread_ltrb.z
		shadow.offset_bottom = spread_ltrb.w
		target.add_child(shadow)
		target.move_child(shadow, 0)
	if nine_shadow != null:
		var shadow_id: int = nine_shadow.get_instance_id()
		nine_shadow.resized.connect(Callable(self, "_sync_guofeng_elevation_shadow_margins_by_id").bind(shadow_id))
		call_deferred("_sync_guofeng_elevation_shadow_margins_by_id", shadow_id)
	return shadow


func table_tile_back_texture() -> Texture2D:
	var jade_ivory_back := guofeng_tile_back_jade_ivory_texture()
	if jade_ivory_back != null:
		return jade_ivory_back
	var celadon_back := optional_gpt_illustration_texture("table_tile_back_celadon_gpt")
	if celadon_back != null:
		return celadon_back
	return tile_back

func get_shader_material(shader_name: String) -> ShaderMaterial:
	var base_mat = shader_materials.get(shader_name, null)
	if base_mat == null:
		return null
	return base_mat.duplicate() as ShaderMaterial

func apply_shader_to_control(control: Control, shader_name: String, params: Dictionary = {}) -> ShaderMaterial:
	var mat = get_shader_material(shader_name)
	if mat == null:
		return null
	for key in params.keys():
		mat.set_shader_parameter(key, params[key])
	control.material = mat
	return mat

func apply_ink_wash_shader(control: Control, grain: float = 0.04, vignette: float = 0.35, warmth: float = 0.06) -> ShaderMaterial:
	return apply_shader_to_control(control, "ink_wash_bg", {
		"grain_intensity": grain,
		"vignette_strength": vignette,
		"warmth": warmth,
		"brush_streak_intensity": 0.02,
		"time_scale": 0.0,
	})

func apply_glow_shader(control: Control, color: Color = Color(1.0, 0.88, 0.55, 1.0), intensity: float = 1.0, pulse_speed: float = 2.0) -> ShaderMaterial:
	return apply_shader_to_control(control, "glow_bloom", {
		"glow_color": color,
		"intensity": intensity,
		"pulse_speed": pulse_speed,
		"falloff_power": 3.0,
	})

func apply_water_ripple_shader(control: Control, color: Color = Color(0.72, 0.54, 0.28, 0.12), speed: float = 1.5) -> ShaderMaterial:  # r449 warm, no teal
	return apply_shader_to_control(control, "water_ripple", {
		"water_color": color,
		"ripple_speed": speed,
		"wave_frequency": 12.0,
		"wave_amplitude": 0.02,
		"wave_count": 4,
	})

func apply_gold_foil_shader(control: Control, speed: float = 0.8, sparkle: float = 0.4) -> ShaderMaterial:
	return apply_shader_to_control(control, "gold_foil_shimmer", {
		"shimmer_speed": speed,
		"shimmer_width": 0.15,
		"grain_intensity": 0.06,
		"sparkle_density": sparkle,
	})

func apply_brush_stroke_shader(control: Control, color: Color = Color(0.12, 0.16, 0.20, 1.0)) -> ShaderMaterial:
	return apply_shader_to_control(control, "brush_stroke", {
		"ink_color": color,
		"ink_bleed": 0.015,
		"dry_brush_intensity": 0.3,
	})

func animation_asset_spec(animation_name: String) -> Dictionary:
	if animation_name == "":
		return {}
	if animation_specs.has(animation_name):
		return animation_specs[animation_name]
	var path = str(ANIMATION_ASSET_PATHS.get(animation_name, ""))
	if path == "" or not FileAccess.file_exists(path):
		animation_specs[animation_name] = {}
		return {}
	var file = FileAccess.open(path, FileAccess.READ)
	if file == null:
		animation_specs[animation_name] = {}
		return {}
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		animation_specs[animation_name] = {}
		return {}
	var source: Dictionary = parsed
	var spec := {
		"name": str(source.get("nm", animation_name)),
		"frame_rate": int(source.get("fr", 60)),
		"in_point": int(source.get("ip", 0)),
		"out_point": int(source.get("op", 0)),
		"width": int(source.get("w", 0)),
		"height": int(source.get("h", 0)),
		"layer_count": numeric_count(source.get("layers", []), 0),
	}
	animation_specs[animation_name] = spec
	return spec

func animation_duration_seconds(animation_name: String) -> float:
	var spec = animation_asset_spec(animation_name)
	var frame_rate = max(1, int(spec.get("frame_rate", 60)))
	var frame_count = max(1, int(spec.get("out_point", 0)) - int(spec.get("in_point", 0)))
	return float(frame_count) / float(frame_rate)

func draw_animation_preview(parent: Control, rect: Rect2, animation_name: String) -> Control:
	var spec = animation_asset_spec(animation_name)
	if spec.is_empty():
		return null
	var preview = Control.new()
	preview.name = "AnimationPreview_%s" % animation_name
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	apply_rect(preview, rect)
	parent.add_child(preview)
	match animation_name:
		"coin_spin":
			draw_coin_spin_preview(preview)
		"victory_sparkle":
			draw_victory_sparkle_preview(preview)
		"claim_response_orbit":
			draw_claim_response_orbit_preview(preview)
		"discard_ink_splash":
			draw_discard_ink_splash_preview(preview)
		"tile_draw_fly":
			draw_tile_draw_fly_preview(preview)
		"tile_discard_fly":
			draw_tile_discard_fly_preview(preview)
		"kong_reveal_burst":
			draw_kong_reveal_burst_preview(preview)
		_:
			make_icon_badge(preview, rect_full(0.08, 0.08, 0.92, 0.92), "star", Color(0.20, 0.24, 0.24, 0.72), GOLD_LIGHT)
	draw_animation_preview_timeline(preview, animation_name, spec)
	animate_animation_preview(preview, animation_name)
	return preview

func draw_animation_preview_timeline(parent: Control, animation_name: String, spec: Dictionary) -> Control:
	var timeline = Control.new()
	timeline.name = "AnimationPreviewTimeline_%s" % animation_name
	timeline.mouse_filter = Control.MOUSE_FILTER_IGNORE
	timeline.set_anchors_preset(Control.PRESET_FULL_RECT)
	parent.add_child(timeline)
	var frame_rate = max(1, int(spec.get("frame_rate", 60)))
	var frame_count = max(1, int(spec.get("out_point", 0)) - int(spec.get("in_point", 0)))
	var duration_ratio = clamp(float(frame_count) / float(frame_rate) / 2.4, 0.18, 1.0)
	var accent = animation_preview_accent(animation_name)
	var rail = make_gpt_route_rail(rect_full(0.120, 0.820, 0.880, 0.895), Color(0.006, 0.016, 0.018, 0.46))
	rail.name = "AnimationPreviewTimelineRail_%s" % animation_name
	timeline.add_child(rail)
	var fill = make_gpt_meter_fill(rect_full(0.030, 0.250, 0.030 + 0.900 * duration_ratio, 0.750), Color(accent.r, accent.g, accent.b, 0.30))
	fill.name = "AnimationPreviewTimelineFill_%s" % animation_name
	rail.add_child(fill)
	var gate = make_gpt_gate(rect_full(0.820, 0.700, 0.890, 0.930), Color(0.42, 0.74, 0.60, 0.24))
	gate.name = "AnimationPreviewPlayGate_%s" % animation_name
	timeline.add_child(gate)
	for i in range(3):
		var left = 0.270 + float(i) * 0.185
		var key = make_gpt_plate_rect(rect_full(left, 0.720, left + 0.034, 0.850), Color(accent.r, accent.g, accent.b, 0.26 - float(i) * 0.035))
		key.name = "AnimationPreviewKeyframe_%s_%d" % [animation_name, i]
		timeline.add_child(key)
	var tick = add_gpt_tick_strip(timeline, rect_full(0.645, 0.160, (0.645) + float(1) * (0.060) + (0.024), 0.310), Color(accent.r, accent.g, accent.b, 0.24), "AnimationPreviewTempoTick_%s_0" % [animation_name])
	return timeline

func draw_coin_spin_preview(parent: Control) -> void:
	var glow = make_panel(parent, rect_full(0.04, 0.04, 0.96, 0.96), Color(0.34, 0.26, 0.08, 0.36), 999, Color(0.96, 0.78, 0.32, 0.30), 0)
	glow.name = "CoinSpinGlow"
	var coin = make_panel(parent, rect_full(0.18, 0.18, 0.82, 0.82), Color(0.88, 0.68, 0.18, 0.94), 999, Color(1.0, 0.90, 0.48, 0.82), 0)
	coin.name = "CoinSpinCoin"
	add_lucide_icon(coin, "coin", rect_full(0.20, 0.20, 0.80, 0.80), Color(0.22, 0.13, 0.04, 0.72))

func draw_victory_sparkle_preview(parent: Control) -> void:
	var ring = make_panel(parent, rect_full(0.14, 0.14, 0.86, 0.86), Color(0, 0, 0, 0), 999, Color(0.96, 0.76, 0.28, 0.55), 0)
	ring.name = "VictorySparkleRing"
	var left = make_label(parent, "✦", 18, GOLD_BRIGHT, true)
	left.name = "VictorySparkleStar"
	apply_rect(left, rect_full(0.02, 0.18, 0.42, 0.60))
	var right = make_label(parent, "✧", 14, SCARLET_GLOW, true)
	right.name = "VictorySparkleStar"
	apply_rect(right, rect_full(0.58, 0.08, 0.98, 0.50))
	add_lucide_icon(parent, "sparkles", rect_full(0.28, 0.28, 0.72, 0.72), Color(0.96, 0.86, 0.42, 0.88))

func draw_claim_response_orbit_preview(parent: Control) -> void:
	var rail = make_panel(parent, rect_full(0.08, 0.42, 0.92, 0.58), Color(0.012, 0.026, 0.030, 0.70), 999, Color(0.88, 0.68, 0.32, 0.24), 0)
	rail.name = "ClaimResponseOrbitRail"
	var fill = make_gpt_meter_fill(rect_full(0.055, 0.320, 0.780, 0.680), Color(0.88, 0.68, 0.32, 0.34))
	fill.name = "ClaimResponseOrbitFill"
	rail.add_child(fill)
	var source = make_panel(parent, rect_full(0.030, 0.300, 0.250, 0.700), Color(0.20, 0.44, 0.40, 0.42), 999, Color(0.86, 0.76, 0.42, 0.18), 0)
	source.name = "ClaimResponseOrbitSource"
	var gate = make_panel(parent, rect_full(0.740, 0.230, 0.970, 0.770), Color(0.86, 0.66, 0.28, 0.34), 999, Color(1.0, 0.90, 0.52, 0.24), 0)
	gate.name = "ClaimResponseOrbitGate"
	add_lucide_icon(gate, "zap", rect_full(0.24, 0.24, 0.76, 0.76), Color(0.98, 0.88, 0.48, 0.86))
	var tick = add_gpt_tick_strip(parent, rect_full(0.335, 0.270, (0.335) + float(2) * (0.125) + (0.032), 0.730), Color(0.92, 0.76, 0.38, 0.28), "ClaimResponseOrbitTick_0")

func draw_discard_ink_splash_preview(parent: Control) -> void:
	var wake = make_panel(parent, rect_full(0.18, 0.18, 0.82, 0.82), Color(0, 0, 0, 0), 999, Color(0.86, 0.68, 0.34, 0.36), 0)  # r449 warm
	wake.name = "DiscardInkSplashWake"
	var ink = make_panel(parent, rect_full(0.310, 0.310, 0.690, 0.690), Color(0.06, 0.12, 0.13, 0.74), 999, Color(0.92, 0.76, 0.38, 0.22), 0)
	ink.name = "DiscardInkSplashCore"
	for i in range(6):
		var angle = float(i) * TAU / 6.0
		var cx = 0.50 + cos(angle) * (0.255 + float(i % 2) * 0.045)
		var cy = 0.50 + sin(angle) * (0.235 + float((i + 1) % 2) * 0.035)
		var dot = make_panel(parent, rect_full(cx - 0.035, cy - 0.035, cx + 0.035, cy + 0.035), Color(0.08, 0.16, 0.16, 0.54), 999, Color(0.86, 0.68, 0.34, 0.10), 0)  # r449 warm
		dot.name = "DiscardInkSplashDrop_%d" % i
	add_lucide_icon(parent, "sparkles", rect_full(0.345, 0.155, 0.655, 0.465), Color(0.96, 0.80, 0.36, 0.62))

func draw_tile_draw_fly_preview(parent: Control) -> void:
	var source = make_panel(parent, rect_full(0.045, 0.290, 0.230, 0.740), Color(0.34, 0.52, 0.42, 0.44), 8, Color(0.86, 0.72, 0.36, 0.28), 0)
	source.name = "TileDrawFlyWallSource"
	var route = make_panel(parent, rect_full(0.170, 0.475, 0.820, 0.545), Color(0.006, 0.016, 0.018, 0.46), 999, Color(0.42, 0.78, 0.62, 0.10), 0)
	route.name = "TileDrawFlyRoute"
	var fill = make_panel(route, rect_full(0.030, 0.250, 0.820, 0.750), Color(0.42, 0.78, 0.62, 0.32), 999, Color(0.96, 0.86, 0.50, 0.08), 0)
	fill.name = "TileDrawFlyRouteFill"
	var tile = make_panel(parent, rect_full(0.705, 0.235, 0.880, 0.735), Color(0.92, 0.88, 0.70, 0.94), 8, Color(0.24, 0.18, 0.10, 0.62), 0, "ui_button_face_plate")
	tile.name = "TileDrawFlyTile"
	var gate = make_panel(parent, rect_full(0.835, 0.365, 0.970, 0.655), Color(0.92, 0.74, 0.36, 0.20), 999, Color(1.0, 0.88, 0.52, 0.10), 0)
	gate.name = "TileDrawFlyHandGate"
	var tick = add_gpt_tick_strip(parent, rect_full(0.305, 0.390, (0.305) + float(2) * (0.135) + (0.028), 0.610), Color(0.42, 0.78, 0.62, 0.25), "TileDrawFlyTick_0")

func draw_tile_discard_fly_preview(parent: Control) -> void:
	var source = make_panel(parent, rect_full(0.060, 0.650, 0.285, 0.745), Color(0.34, 0.62, 0.54, 0.36), 999, Color(0.70, 0.90, 0.72, 0.10), 0)
	source.name = "TileDiscardFlyHandSource"
	var arc = make_panel(parent, rect_full(0.165, 0.145, 0.860, 0.765), Color(0, 0, 0, 0), 999, Color(0.92, 0.74, 0.36, 0.34), 0)
	arc.name = "TileDiscardFlyArc"
	var tile = make_panel(parent, rect_full(0.660, 0.130, 0.835, 0.630), Color(0.94, 0.90, 0.76, 0.94), 8, Color(0.28, 0.18, 0.10, 0.62), 0, "ui_button_face_plate")
	tile.name = "TileDiscardFlyTile"
	var river = make_panel(parent, rect_full(0.755, 0.660, 0.970, 0.745), Color(0.10, 0.20, 0.20, 0.42), 999, Color(0.56, 0.82, 0.72, 0.12), 0)
	river.name = "TileDiscardFlyRiverGate"
	var tick = add_gpt_tick_strip(parent, rect_full(0.275, 0.430, (0.275) + float(2) * (0.150) + (0.026), 0.620), Color(0.92, 0.74, 0.36, 0.25), "TileDiscardFlyTick_0")

func draw_kong_reveal_burst_preview(parent: Control) -> void:
	var burst = make_panel(parent, rect_full(0.115, 0.095, 0.885, 0.895), Color(0, 0, 0, 0), 999, Color(0.96, 0.78, 0.32, 0.32), 0)
	burst.name = "KongRevealBurstHalo"
	for i in range(4):
		var left = 0.190 + float(i) * 0.155
		var tile = make_panel(parent, rect_full(left, 0.330, left + 0.118, 0.700), Color(0.92, 0.88, 0.72, 0.95), 7, Color(0.28, 0.18, 0.10, 0.60), 0)
		tile.name = "KongRevealBurstTile_%d" % i
	var seal = make_panel(parent, rect_full(0.705, 0.120, 0.895, 0.355), Color(0.72, 0.18, 0.12, 0.60), 8, Color(1.0, 0.86, 0.46, 0.18), 0)
	seal.name = "KongRevealBurstSeal"
	var glyph = make_label(seal, "杠", 13, Color(0.98, 0.90, 0.62, 0.86), true)
	glyph.name = "KongRevealBurstGlyph"
	apply_rect(glyph, rect_full(0.0, 0.0, 1.0, 1.0))
	for i in range(4):
		var angle = -PI * 0.75 + float(i) * PI * 0.50
		var cx = 0.500 + cos(angle) * 0.325
		var cy = 0.505 + sin(angle) * 0.300
		var spark = make_panel(parent, rect_full(cx - 0.018, cy - 0.030, cx + 0.018, cy + 0.030), Color(0.96, 0.78, 0.32, 0.34 - float(i) * 0.035), 999, Color(1.0, 0.88, 0.52, 0.08), 0)
		spark.name = "KongRevealBurstSpark_%d" % i

func animation_preview_accent(animation_name: String) -> Color:
	match animation_name:
		"coin_spin":
			return GOLD_BRIGHT
		"victory_sparkle":
			return SCARLET_GLOW
		"claim_response_orbit":
			return JADE_LIGHT
		"discard_ink_splash":
			return Color(0.52, 0.74, 0.68, 1.0)
		"tile_draw_fly":
			return Color(0.42, 0.78, 0.62, 1.0)
		"tile_discard_fly":
			return Color(0.92, 0.74, 0.36, 1.0)
		"kong_reveal_burst":
			return Color(0.84, 0.48, 0.76, 1.0)
		_:
			return GOLD_LIGHT

func animate_animation_preview(preview: Control, animation_name: String) -> void:
	if not ui_motion_enabled() or DisplayServer.get_name().to_lower() == "headless":
		return
	var duration = clamp(animation_duration_seconds(animation_name), 0.6, 2.4)
	# Keep preview animation under the same owner registry as the rest of the
	# screen feedback so retained panels can stop it before being remounted.
	var tw := create_screen_tween_for_owner(preview)
	match animation_name:
		"coin_spin":
			tw.tween_property(preview, "rotation", TAU * 0.35, duration * 0.7).from(0.0).set_trans(Tween.TRANS_LINEAR)
			tw.parallel().tween_property(preview, "scale", Vector2(1.05, 1.05), duration * 0.35).from(Vector2.ONE).set_ease(Tween.EASE_OUT)
			tw.tween_property(preview, "scale", Vector2.ONE, duration * 0.35).set_ease(Tween.EASE_IN)
		"victory_sparkle":
			tw.tween_property(preview, "modulate:a", 0.76, duration * 0.30).from(1.0)
			tw.tween_property(preview, "modulate:a", 1.0, duration * 0.30).from(0.76)
			tw.parallel().tween_property(preview, "rotation", 0.08, duration * 0.4).from(-0.08)
			tw.tween_property(preview, "rotation", 0.0, duration * 0.3).from(0.08)
		"claim_response_orbit":
			var gate = preview.find_child("ClaimResponseOrbitGate", true, false)
			if gate != null:
				tw.tween_property(gate, "scale", Vector2(1.10, 1.10), duration * 0.25).from(Vector2(0.86, 0.86)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				tw.tween_property(gate, "scale", Vector2.ONE, duration * 0.25).set_ease(Tween.EASE_IN_OUT)
			else:
				tw.tween_property(preview, "modulate:a", 0.78, duration * 0.35).from(1.0)
		"discard_ink_splash":
			var wake = preview.find_child("DiscardInkSplashWake", true, false)
			if wake != null:
				tw.tween_property(wake, "scale", Vector2(1.18, 1.18), duration * 0.35).from(Vector2(0.78, 0.78)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				tw.parallel().tween_property(wake, "modulate:a", 0.25, duration * 0.35).from(0.86)
				tw.tween_property(wake, "scale", Vector2.ONE, duration * 0.25).set_ease(Tween.EASE_IN_OUT)
			else:
				tw.tween_property(preview, "scale", Vector2(1.06, 1.06), duration * 0.35).from(Vector2.ONE)
		"tile_draw_fly":
			var tile = preview.find_child("TileDrawFlyTile", true, false)
			if tile != null:
				tw.tween_property(tile, "position:x", 10.0, duration * 0.40).from(-10.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				tw.parallel().tween_property(tile, "scale", Vector2(1.08, 1.08), duration * 0.30).from(Vector2(0.88, 0.88)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		"tile_discard_fly":
			var tile = preview.find_child("TileDiscardFlyTile", true, false)
			if tile != null:
				tw.tween_property(tile, "rotation", -0.10, duration * 0.40).from(0.10).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
				tw.parallel().tween_property(tile, "position:y", -8.0, duration * 0.30).from(8.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		"kong_reveal_burst":
			var halo = preview.find_child("KongRevealBurstHalo", true, false)
			if halo != null:
				tw.tween_property(halo, "scale", Vector2(1.12, 1.12), duration * 0.28).from(Vector2(0.78, 0.78)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				tw.parallel().tween_property(halo, "modulate:a", 0.42, duration * 0.28).from(0.94)

# ===== Shared persistence helpers =====
func load_settings() -> void:
	var config = ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return
	music_enabled = bool(config.get_value("audio", "music_enabled", music_enabled))
	sfx_enabled = bool(config.get_value("audio", "sfx_enabled", sfx_enabled))
	tts_enabled = bool(config.get_value("audio", "tts_enabled", tts_enabled))
	fast_mode_enabled = bool(config.get_value("gameplay", "fast_mode_enabled", fast_mode_enabled))
	large_text_enabled = bool(config.get_value("accessibility", "large_text_enabled", large_text_enabled))
	high_contrast_enabled = bool(config.get_value("accessibility", "high_contrast_enabled", high_contrast_enabled))
	reduce_motion_enabled = bool(config.get_value("accessibility", "reduce_motion_enabled", reduce_motion_enabled))
	fx_enabled = bool(config.get_value("gameplay", "fx_enabled", fx_enabled))
	graphics_quality = clampi(int(config.get_value("gameplay", "graphics_quality", graphics_quality)), Commercial3DStage.QUALITY_AUTO, Commercial3DStage.QUALITY_HIGH)
	ai_assist_enabled = bool(config.get_value("gameplay", "ai_assist_enabled", ai_assist_enabled))
	ai_difficulty = clampi(int(config.get_value("gameplay", "ai_difficulty", ai_difficulty)), AI_DIFFICULTY_EASY, AI_DIFFICULTY_HARD)
	telemetry_consent = bool(config.get_value("privacy", "telemetry_consent", telemetry_consent))
	telemetry_consent_decided = bool(config.get_value("privacy", "telemetry_consent_decided", telemetry_consent))
	var saved_rule_variant := str(config.get_value("gameplay", "rule_variant", rule_variant)).strip_edges().to_lower()
	rule_variant = saved_rule_variant if RULE_VARIANT_PROFILES.has(saved_rule_variant) else RULE_VARIANT_YANGZHOU
	var raw_bgm_index := int(config.get_value("gameplay", "current_bgm_index", 0))
	current_bgm_index = posmod(raw_bgm_index, BGM_TRACKS.size()) if not BGM_TRACKS.is_empty() else 0
	if str(config.get_value("audio", "defaults_version", "")) != AUDIO_DEFAULTS_VERSION:
		music_enabled = true
		sfx_enabled = true
		tts_enabled = true
		save_settings()

func save_settings() -> void:
	var config = ConfigFile.new()
	config.set_value("audio", "music_enabled", music_enabled)
	config.set_value("audio", "sfx_enabled", sfx_enabled)
	config.set_value("audio", "tts_enabled", tts_enabled)
	config.set_value("audio", "defaults_version", AUDIO_DEFAULTS_VERSION)
	config.set_value("gameplay", "fast_mode_enabled", fast_mode_enabled)
	config.set_value("accessibility", "large_text_enabled", large_text_enabled)
	config.set_value("accessibility", "high_contrast_enabled", high_contrast_enabled)
	config.set_value("accessibility", "reduce_motion_enabled", reduce_motion_enabled)
	config.set_value("gameplay", "fx_enabled", fx_enabled)
	config.set_value("gameplay", "graphics_quality", graphics_quality)
	config.set_value("gameplay", "ai_assist_enabled", ai_assist_enabled)
	config.set_value("gameplay", "ai_difficulty", ai_difficulty)
	var saved_rule_variant := rule_variant if RULE_VARIANT_PROFILES.has(rule_variant) else RULE_VARIANT_YANGZHOU
	config.set_value("gameplay", "rule_variant", saved_rule_variant)
	var saved_bgm_index := posmod(int(current_bgm_index), BGM_TRACKS.size()) if not BGM_TRACKS.is_empty() else 0
	config.set_value("gameplay", "current_bgm_index", saved_bgm_index)
	config.set_value("privacy", "telemetry_consent", telemetry_consent)
	config.set_value("privacy", "telemetry_consent_decided", telemetry_consent_decided)
	config.save(SETTINGS_PATH)

func load_game_stats() -> void:
	var config = ConfigFile.new()
	if config.load(STATS_PATH) != OK:
		game_stats = {
			"games_played": 0,
			"games_won": 0,
			"total_score": 0,
			"best_score": 0,
			"win_rate": 0.0,
			"total_hands": 0,
			"best_fan": 0,
			"total_fan": 0,
			"self_draws": 0,
			"wall_draws": 0,
			"deal_ins": 0,
			"last_result_kind": "",
			"by_rule": {},
		}
		load_round_history()
		return
	game_stats = {
		"games_played": int(config.get_value("stats", "games_played", 0)),
		"games_won": int(config.get_value("stats", "games_won", 0)),
		"total_score": int(config.get_value("stats", "total_score", 0)),
		"best_score": int(config.get_value("stats", "best_score", 0)),
		"win_rate": float(config.get_value("stats", "win_rate", 0.0)),
		"total_hands": int(config.get_value("stats", "total_hands", 0)),
		"best_fan": maxi(0, int(config.get_value("stats", "best_fan", 0))),
		"total_fan": maxi(0, int(config.get_value("stats", "total_fan", 0))),
		"self_draws": maxi(0, int(config.get_value("stats", "self_draws", 0))),
		"wall_draws": maxi(0, int(config.get_value("stats", "wall_draws", 0))),
		"deal_ins": maxi(0, int(config.get_value("stats", "deal_ins", 0))),
		"last_result_kind": str(config.get_value("stats", "last_result_kind", "")),
		"by_rule": config.get_value("stats", "by_rule", {}) if typeof(config.get_value("stats", "by_rule", {})) == TYPE_DICTIONARY else {},
	}
	normalize_game_stats()
	load_round_history()

func save_game_stats() -> void:
	normalize_game_stats()
	var config = ConfigFile.new()
	config.set_value("stats", "games_played", game_stats.get("games_played", 0))
	config.set_value("stats", "games_won", game_stats.get("games_won", 0))
	config.set_value("stats", "total_score", game_stats.get("total_score", 0))
	config.set_value("stats", "best_score", game_stats.get("best_score", 0))
	config.set_value("stats", "win_rate", game_stats.get("win_rate", 0.0))
	config.set_value("stats", "total_hands", game_stats.get("total_hands", 0))
	config.set_value("stats", "best_fan", game_stats.get("best_fan", 0))
	config.set_value("stats", "total_fan", game_stats.get("total_fan", 0))
	config.set_value("stats", "self_draws", game_stats.get("self_draws", 0))
	config.set_value("stats", "wall_draws", game_stats.get("wall_draws", 0))
	config.set_value("stats", "deal_ins", game_stats.get("deal_ins", 0))
	config.set_value("stats", "last_result_kind", game_stats.get("last_result_kind", ""))
	config.set_value("stats", "by_rule", game_stats.get("by_rule", {}))
	config.set_value("stats", "schema_version", STATS_SCHEMA_VERSION)
	config.save(STATS_PATH)
	save_round_history()

func normalize_game_stats() -> void:
	var defaults := {
		"games_played": 0,
		"games_won": 0,
		"total_score": 0,
		"best_score": 0,
		"win_rate": 0.0,
		"total_hands": 0,
		"best_fan": 0,
		"total_fan": 0,
		"self_draws": 0,
		"wall_draws": 0,
		"deal_ins": 0,
		"last_result_kind": "",
		"by_rule": {},
	}
	for key in defaults.keys():
		if not game_stats.has(key):
			game_stats[key] = defaults[key]
	game_stats["games_played"] = maxi(0, int(game_stats.get("games_played", 0)))
	game_stats["games_won"] = clampi(int(game_stats.get("games_won", 0)), 0, int(game_stats["games_played"]))
	game_stats["total_hands"] = maxi(0, int(game_stats.get("total_hands", 0)))
	game_stats["total_fan"] = maxi(0, int(game_stats.get("total_fan", 0)))
	game_stats["best_fan"] = maxi(0, int(game_stats.get("best_fan", 0)))
	game_stats["self_draws"] = clampi(int(game_stats.get("self_draws", 0)), 0, int(game_stats["games_played"]))
	game_stats["wall_draws"] = clampi(int(game_stats.get("wall_draws", 0)), 0, int(game_stats["games_played"]))
	game_stats["deal_ins"] = clampi(int(game_stats.get("deal_ins", 0)), 0, int(game_stats["games_played"]))
	game_stats["win_rate"] = float(game_stats.get("games_won", 0)) / float(maxi(1, int(game_stats["games_played"])))
	if typeof(game_stats.get("by_rule", {})) != TYPE_DICTIONARY:
		game_stats["by_rule"] = {}

func record_round_statistics(metrics: Dictionary) -> void:
	if metrics.is_empty():
		return
	normalize_game_stats()
	var rule_key := str(metrics.get("rule_variant", rule_variant)).strip_edges().to_lower()
	if not RULE_VARIANT_PROFILES.has(rule_key):
		rule_key = RULE_VARIANT_YANGZHOU
	var by_rule: Dictionary = game_stats.get("by_rule", {})
	var row: Dictionary = by_rule.get(rule_key, {}) if typeof(by_rule.get(rule_key, {})) == TYPE_DICTIONARY else {}
	row["games"] = maxi(0, int(row.get("games", 0))) + 1
	row["wins"] = maxi(0, int(row.get("wins", 0))) + (1 if bool(metrics.get("won", false)) else 0)
	row["score"] = int(row.get("score", 0)) + int(metrics.get("score", 0))
	row["fan_total"] = maxi(0, int(row.get("fan_total", 0))) + maxi(0, int(metrics.get("fan", 0)))
	row["self_draws"] = maxi(0, int(row.get("self_draws", 0))) + (1 if bool(metrics.get("self_draw", false)) else 0)
	row["wall_draws"] = maxi(0, int(row.get("wall_draws", 0))) + (1 if bool(metrics.get("wall_draw", false)) else 0)
	row["deal_ins"] = maxi(0, int(row.get("deal_ins", 0))) + (1 if bool(metrics.get("deal_in", false)) else 0)
	by_rule[rule_key] = row
	game_stats["by_rule"] = by_rule
	var fan := maxi(0, int(metrics.get("fan", 0)))
	game_stats["total_fan"] = int(game_stats.get("total_fan", 0)) + fan
	game_stats["best_fan"] = maxi(int(game_stats.get("best_fan", 0)), fan)
	if bool(metrics.get("self_draw", false)):
		game_stats["self_draws"] = int(game_stats.get("self_draws", 0)) + 1
	if bool(metrics.get("wall_draw", false)):
		game_stats["wall_draws"] = int(game_stats.get("wall_draws", 0)) + 1
	if bool(metrics.get("deal_in", false)):
		game_stats["deal_ins"] = int(game_stats.get("deal_ins", 0)) + 1
	game_stats["last_result_kind"] = str(metrics.get("result_kind", ""))
	save_game_stats()

func game_stats_insight() -> Dictionary:
	normalize_game_stats()
	var games := maxi(1, int(game_stats.get("games_played", 0)))
	return {
		"win_rate": float(game_stats.get("games_won", 0)) / float(games),
		"average_fan": float(game_stats.get("total_fan", 0)) / float(games),
		"self_draw_rate": float(game_stats.get("self_draws", 0)) / float(games),
		"wall_draw_rate": float(game_stats.get("wall_draws", 0)) / float(games),
		"deal_in_rate": float(game_stats.get("deal_ins", 0)) / float(games),
		"best_fan": int(game_stats.get("best_fan", 0)),
		"last_result_kind": str(game_stats.get("last_result_kind", "")),
	}

func load_round_history() -> void:
	var config = ConfigFile.new()
	round_history = []
	round_history_id_index.clear()
	round_history_save_pending = false
	round_history_save_due_msec = 0
	if config.load(HISTORY_PATH) != OK:
		return
	var stored = config.get_value("history", "entries", [])
	if typeof(stored) != TYPE_ARRAY:
		return
	for entry in (stored as Array):
		if typeof(entry) == TYPE_DICTIONARY:
			var normalized := (entry as Dictionary).duplicate(true)
			var round_id := str(normalized.get("round_id", normalized.get("roundId", ""))).strip_edges()
			if round_id != "" and round_history_id_index.has(round_id):
				continue
			round_history.append(normalized)
			if round_id != "":
				round_history_id_index[round_id] = int(normalized.get("saved_at", 0))
	trim_round_history_to_limit()

func trim_round_history_to_limit() -> void:
	if round_history.size() <= ROUND_HISTORY_LIMIT:
		return
	var trim_count := round_history.size() - ROUND_HISTORY_LIMIT
	for index in range(trim_count):
		var removed = round_history[index]
		if typeof(removed) == TYPE_DICTIONARY:
			var removed_id := str((removed as Dictionary).get("round_id", (removed as Dictionary).get("roundId", ""))).strip_edges()
			if removed_id != "":
				round_history_id_index.erase(removed_id)
	# Drop the whole expired prefix once; remove_at(0) would shift the retained
	# history for every overflowed entry.
	round_history = round_history.slice(trim_count)

func save_round_history() -> void:
	round_history_save_pending = false
	round_history_save_due_msec = 0
	var config = ConfigFile.new()
	config.set_value("history", "entries", round_history.slice(maxi(0, round_history.size() - ROUND_HISTORY_LIMIT)))
	config.save(HISTORY_PATH)

func record_round_history(entry: Dictionary) -> void:
	if entry.is_empty():
		return
	var normalized := entry.duplicate(true)
	var round_id := str(normalized.get("round_id", normalized.get("roundId", ""))).strip_edges()
	if round_id != "":
		if round_history_id_index.has(round_id):
			return
		normalized["round_id"] = round_id
	normalized["saved_at"] = int(Time.get_unix_time_from_system())
	round_history.append(normalized)
	if round_id != "":
		round_history_id_index[round_id] = int(normalized.get("saved_at", 0))
	trim_round_history_to_limit()
	round_history_save_pending = true
	round_history_save_due_msec = Time.get_ticks_msec() + HISTORY_SAVE_DEBOUNCE_MSEC

func latest_round_history(limit: int = 5) -> Array:
	var count := clampi(limit, 0, ROUND_HISTORY_LIMIT)
	return round_history.slice(maxi(0, round_history.size() - count)).duplicate(true)

func load_tutorial_state() -> void:
	var config = ConfigFile.new()
	if config.load(TUTORIAL_PATH) == OK:
		var stored_version := int(config.get_value("tutorial", "schema", 0))
		var stored_step := int(config.get_value("tutorial", "step", TUTORIAL_STEP_NEW))
		if stored_version < TUTORIAL_SCHEMA_VERSION:
			# v1 marked the rules screen as complete. Reading rules is useful,
			# but it is not proof that the interactive lesson was completed.
			tutorial_step = TUTORIAL_STEP_NEW if stored_step == TUTORIAL_STEP_COMPLETE else clampi(stored_step, TUTORIAL_STEP_NEW, TUTORIAL_STEP_CLAIM)
			tutorial_checkpoint_round_id = ""
			tutorial_checkpoint_phase = ""
			tutorial_checkpoint_reason = ""
		else:
			tutorial_step = normalized_tutorial_step(stored_step)
			tutorial_checkpoint_round_id = str(config.get_value("tutorial", "round_id", ""))
			tutorial_checkpoint_phase = str(config.get_value("tutorial", "phase", ""))
			tutorial_checkpoint_reason = str(config.get_value("tutorial", "reason", ""))
		tutorial_last_saved_unix = int(config.get_value("tutorial", "saved_at", 0))
	else:
		tutorial_step = TUTORIAL_STEP_NEW
		tutorial_checkpoint_round_id = ""
		tutorial_checkpoint_phase = ""
		tutorial_checkpoint_reason = ""
		tutorial_last_saved_unix = 0

func save_tutorial_state() -> void:
	var config = ConfigFile.new()
	config.set_value("tutorial", "schema", TUTORIAL_SCHEMA_VERSION)
	config.set_value("tutorial", "step", tutorial_step)
	config.set_value("tutorial", "round_id", tutorial_checkpoint_round_id)
	config.set_value("tutorial", "phase", tutorial_checkpoint_phase)
	config.set_value("tutorial", "reason", tutorial_checkpoint_reason)
	config.set_value("tutorial", "saved_at", tutorial_last_saved_unix)
	config.save(TUTORIAL_PATH)

func normalized_tutorial_step(step: int) -> int:
	if step == TUTORIAL_STEP_COMPLETE or step == TUTORIAL_STEP_SKIPPED:
		return step
	return clampi(step, TUTORIAL_STEP_NEW, TUTORIAL_STEP_WIN)

func set_tutorial_checkpoint(step: int, reason: String = "") -> void:
	tutorial_step = normalized_tutorial_step(step)
	tutorial_checkpoint_round_id = active_round_id
	tutorial_checkpoint_phase = offline_phase
	tutorial_checkpoint_reason = reason.strip_edges().left(80)
	tutorial_last_saved_unix = int(Time.get_unix_time_from_system())
	save_tutorial_state()

func tutorial_is_available() -> bool:
	return tutorial_step != TUTORIAL_STEP_COMPLETE and tutorial_step != TUTORIAL_STEP_SKIPPED

func tutorial_is_active() -> bool:
	return tutorial_step >= TUTORIAL_STEP_DISCARD and tutorial_step <= TUTORIAL_STEP_WIN

func tutorial_step_text() -> String:
	match tutorial_step:
		TUTORIAL_STEP_NEW:
			return "尚未开始"
		TUTORIAL_STEP_DISCARD:
			return "第1步/4 · 摸牌后出牌"
		TUTORIAL_STEP_RESPONSE:
			return "第2步/4 · 等待响应"
		TUTORIAL_STEP_CLAIM:
			return "第3步/4 · 吃碰杠胡"
		TUTORIAL_STEP_WIN:
			return "第4步/4 · 牌势与结算"
		TUTORIAL_STEP_COMPLETE:
			return "已完成"
		TUTORIAL_STEP_SKIPPED:
			return "已跳过"
	return "教学进度"

func tutorial_menu_button_text() -> String:
	if tutorial_step == TUTORIAL_STEP_DISCARD or tutorial_step == TUTORIAL_STEP_RESPONSE or tutorial_step == TUTORIAL_STEP_CLAIM or tutorial_step == TUTORIAL_STEP_WIN:
		return "继续教学"
	return "新手教学"

func tutorial_entry_detail_text() -> String:
	if tutorial_step == TUTORIAL_STEP_COMPLETE:
		return "已完成，可随时复习"
	if tutorial_step == TUTORIAL_STEP_SKIPPED:
		return "已跳过，可随时重新开始"
	if tutorial_step == TUTORIAL_STEP_NEW:
		return "学会摸切、响应与胡牌"
	return tutorial_step_text()

func tutorial_hand_hint_text() -> String:
	match tutorial_step:
		TUTORIAL_STEP_WIN:
			return "最后一步 · 观察牌势后出牌，或点击完成教学"
		TUTORIAL_STEP_RESPONSE:
			return "等待响应窗口 · 有吃碰杠胡时选择动作"
		_:
			return "第1步 · 点击一张手牌，将它打入牌河"

func load_achievements() -> void:
	var config = ConfigFile.new()
	if config.load(ACHIEVEMENTS_PATH) == OK:
		for key in achievements.keys():
			achievements[key] = bool(config.get_value("achievements", key, false))
	else:
		# 初始化默认成就状态
		for key in achievements.keys():
			achievements[key] = false

func save_achievements() -> void:
	var config = ConfigFile.new()
	for key in achievements.keys():
		config.set_value("achievements", key, achievements[key])
	config.save(ACHIEVEMENTS_PATH)

func achievement_display_name(key: String) -> String:
	var names := {
		"first_win": "首次胡牌",
		"seven_pairs": "七对",
		"thirteen_orphans": "十三幺",
		"pure_one_suit": "清一色",
		"mixed_one_suit": "混一色",
		"big_three_dragons": "大三元",
		"small_three_dragons": "小三元",
		"big_four_winds": "大四喜",
		"small_four_winds": "小四喜",
		"all_honors": "字一色",
		"all_triplets": "碰碰胡",
		"full_straight": "一条龙",
		"concealed_hand": "门清胡牌",
		"self_draw": "自摸胡牌",
		"rob_gang": "抢杠胡",
		"five_wins": "五胜达人",
		"ten_wins": "十胜名手",
	}
	return str(names.get(key, key))

func load_login_state() -> void:
	var config = ConfigFile.new()
	if config.load(LOGIN_PATH) == OK:
		last_login_date = str(config.get_value("login", "last_date", ""))
		consecutive_login_days = int(config.get_value("login", "consecutive_days", 0))
		login_reward_claimed_date = str(config.get_value("login", "reward_claimed_date", ""))
	else:
		last_login_date = ""
		consecutive_login_days = 0
		login_reward_claimed_date = ""

func save_login_state() -> void:
	var config = ConfigFile.new()
	config.set_value("login", "last_date", last_login_date)
	config.set_value("login", "consecutive_days", consecutive_login_days)
	config.set_value("login", "reward_claimed_date", login_reward_claimed_date)
	config.save(LOGIN_PATH)

func check_and_update_login() -> Dictionary:
	var today = Time.get_date_string_from_system()
	var result = {
		"is_first_login_today": false,
		"consecutive_days": consecutive_login_days,
		"show_reward": false,
		"claimed_today": login_reward_claimed_date == today,
	}

	if last_login_date != today:
		# 今天首次登录
		result.is_first_login_today = true
		var yesterday = Time.get_date_string_from_unix_time(Time.get_unix_time_from_system() - 86400)
		if last_login_date == yesterday:
			# 连续登录
			consecutive_login_days += 1
		else:
			# 中断了，重新计数
			consecutive_login_days = 1
		last_login_date = today
		login_reward_claimed_date = ""
		save_login_state()
		result.consecutive_days = consecutive_login_days
		# 重置每日任务
		reset_daily_tasks()
	result.claimed_today = login_reward_claimed_date == today
	result.show_reward = not result.claimed_today

	return result

func claim_daily_login_reward() -> Dictionary:
	var today = Time.get_date_string_from_system()
	if last_login_date != today:
		return {"claimed": false, "already_claimed": false, "reason": "签到状态已过期"}
	if login_reward_claimed_date == today:
		return {"claimed": false, "already_claimed": true, "reason": "今日奖励已领取"}

	var reward_day = posmod(consecutive_login_days - 1, 7) + 1
	var result := {
		"claimed": true,
		"already_claimed": false,
		"day": reward_day,
		"coins": 0,
		"item_id": "",
		"detail": "",
	}
	if reward_day == 7:
		if not commit_economy_change({}, {"double_coins": 1}, "reward"):
			return {"claimed": false, "already_claimed": false, "reason": "奖励保存失败，请重试"}
		result["item_id"] = "double_coins"
		result["detail"] = "双倍铜钱卡 ×1"
	else:
		if not commit_economy_change({"coins": 100}, {}, "reward"):
			return {"claimed": false, "already_claimed": false, "reason": "奖励保存失败，请重试"}
		result["coins"] = 100
		result["detail"] = "铜钱 +100"
	login_reward_claimed_date = today
	save_login_state()
	return result

# ============================================================
# 赛季系统
# ============================================================

func load_season_data() -> void:
	var config = ConfigFile.new()
	var current_season_id := Time.get_date_string_from_system().substr(0, 7)
	if config.load(SEASON_PATH) == OK:
		var stored_season_id := str(config.get_value("season", "season_id", "")).strip_edges()
		if stored_season_id != current_season_id:
			# 赛季按自然月切换；历史战报仍保留，当前赛季进度从青铜重新开始。
			season_data = {
				"season_id": current_season_id,
				"points": 0,
				"highest_rank": 0,
				"wins": 0,
				"games": 0,
				"win_streak": 0,
				"best_win_streak": 0,
			}
			save_season_data()
			return
		season_data = {
			"season_id": current_season_id,
			"points": maxi(0, int(config.get_value("season", "points", 0))),
			"highest_rank": maxi(0, int(config.get_value("season", "highest_rank", 0))),
			"wins": maxi(0, int(config.get_value("season", "wins", 0))),
			"games": maxi(0, int(config.get_value("season", "games", 0))),
			"win_streak": maxi(0, int(config.get_value("season", "win_streak", 0))),
			"best_win_streak": maxi(0, int(config.get_value("season", "best_win_streak", 0))),
		}
	else:
		season_data = {
			"season_id": current_season_id,
			"points": 0,
			"highest_rank": 0,
			"wins": 0,
			"games": 0,
			"win_streak": 0,
			"best_win_streak": 0,
		}

func save_season_data() -> void:
	var config = ConfigFile.new()
	config.set_value("season", "season_id", season_data.get("season_id", ""))
	config.set_value("season", "points", season_data.get("points", 0))
	config.set_value("season", "highest_rank", season_data.get("highest_rank", 0))
	config.set_value("season", "wins", season_data.get("wins", 0))
	config.set_value("season", "games", season_data.get("games", 0))
	config.set_value("season", "win_streak", season_data.get("win_streak", 0))
	config.set_value("season", "best_win_streak", season_data.get("best_win_streak", 0))
	config.save(SEASON_PATH)

func get_current_rank() -> int:
	var points = int(season_data.get("points", 0))
	for i in range(SEASON_RANK_POINTS.size() - 1, -1, -1):
		if points >= SEASON_RANK_POINTS[i]:
			return i
	return 0

func get_rank_name(rank: int = -1) -> String:
	var r = rank if rank >= 0 else get_current_rank()
	return SEASON_RANKS[r] if r >= 0 and r < SEASON_RANKS.size() else "青铜"

func add_season_points(points: int, won: bool) -> void:
	var previous_rank := get_current_rank()
	season_data["points"] = maxi(0, int(season_data.get("points", 0)) + points)
	season_data["games"] = int(season_data.get("games", 0)) + 1
	if won:
		season_data["wins"] = int(season_data.get("wins", 0)) + 1
		season_data["win_streak"] = int(season_data.get("win_streak", 0)) + 1
		season_data["best_win_streak"] = maxi(int(season_data.get("best_win_streak", 0)), int(season_data.get("win_streak", 0)))
	else:
		season_data["win_streak"] = 0
	var current = get_current_rank()
	if current > int(season_data.get("highest_rank", 0)):
		season_data["highest_rank"] = current
	save_season_data()
	if current > previous_rank and (mode != "offline" or not offline_sim_quiet):
		# UI feedback lives in the assembled child script; keep this base script
		# independently parsable for headless validation and lightweight tests.
		call("show_toast", "段位晋升：%s" % get_rank_name(current), 2600)

func season_points_for_result(won: bool, score_delta: int, wall_draw: bool = false) -> int:
	if wall_draw:
		return 4 if score_delta > 0 else 2
	var base := 12 if won else 3
	return clampi(base + int(round(float(score_delta) / 1200.0)), 1, 30)

func season_next_rank_progress() -> Dictionary:
	var rank := get_current_rank()
	if rank >= SEASON_RANK_POINTS.size() - 1:
		return {"rank": rank, "next_rank": rank, "current": int(season_data.get("points", 0)), "target": int(season_data.get("points", 0)), "remaining": 0, "complete": true}
	var current_points := int(season_data.get("points", 0))
	var target := int(SEASON_RANK_POINTS[rank + 1])
	return {"rank": rank, "next_rank": rank + 1, "current": current_points, "target": target, "remaining": maxi(0, target - current_points), "complete": false}

# ============================================================
# 任务系统
# ============================================================

func load_tasks() -> void:
	var config = ConfigFile.new()
	if config.load(TASKS_PATH) == OK:
		last_task_reset_date = str(config.get_value("tasks", "last_reset", ""))
		var progress = config.get_value("tasks", "progress", {})
		if typeof(progress) == TYPE_DICTIONARY:
			task_progress = progress.duplicate()
		var claimed = config.get_value("tasks", "claimed", {})
		if typeof(claimed) == TYPE_DICTIONARY:
			task_claimed = claimed.duplicate()
	else:
		task_progress = {}
		task_claimed = {}
		last_task_reset_date = ""
	for task in DAILY_TASKS:
		var task_id := str(task.get("id", ""))
		if task_id != "":
			task_progress[task_id] = maxi(0, int(task_progress.get(task_id, 0)))
			task_claimed[task_id] = bool(task_claimed.get(task_id, false))
	reset_daily_tasks()

func save_tasks() -> void:
	var config = ConfigFile.new()
	config.set_value("tasks", "last_reset", last_task_reset_date)
	config.set_value("tasks", "progress", task_progress)
	config.set_value("tasks", "claimed", task_claimed)
	config.set_value("tasks", "schema_version", TASK_SCHEMA_VERSION)
	config.save(TASKS_PATH)

func reset_daily_tasks() -> void:
	var today = Time.get_date_string_from_system()
	if last_task_reset_date != today:
		last_task_reset_date = today
		task_progress.clear()
		task_claimed.clear()
		for task in DAILY_TASKS:
			task_progress[task.id] = 0
			task_claimed[task.id] = false
		daily_tasks = DAILY_TASKS.duplicate()
		save_tasks()
	elif daily_tasks.is_empty():
		daily_tasks = DAILY_TASKS.duplicate()


func get_task_status(task_id: String) -> Dictionary:
	reset_daily_tasks()
	for task in DAILY_TASKS:
		if task.id == task_id:
			var progress = int(task_progress.get(task_id, 0))
			var target = int(task.get("target", 1))
			var claimed := bool(task_claimed.get(task_id, false))
			return {
				"desc": task.get("desc", ""),
				"progress": progress,
				"target": target,
				"reward": int(task.get("reward_coins", 0)),
				"completed": progress >= target,
				"claimed": claimed,
				"claimable": progress >= target and not claimed,
			}
	return {}

func daily_task_summary() -> Dictionary:
	reset_daily_tasks()
	var completed := 0
	var claimed := 0
	var claimable := 0
	for task in DAILY_TASKS:
		var status := get_task_status(str(task.get("id", "")))
		if bool(status.get("completed", false)):
			completed += 1
		if bool(status.get("claimed", false)):
			claimed += 1
		if bool(status.get("claimable", false)):
			claimable += 1
	return {"total": DAILY_TASKS.size(), "completed": completed, "claimed": claimed, "claimable": claimable}

func task_progress_text(task_id: String) -> String:
	var status := get_task_status(task_id)
	if status.is_empty():
		return ""
	var progress := mini(int(status.get("progress", 0)), int(status.get("target", 1)))
	var target := int(status.get("target", 1))
	if bool(status.get("claimed", false)):
		return "已领取 %d/%d" % [progress, target]
	if bool(status.get("claimable", false)):
		return "可领取 %d/%d" % [progress, target]
	return "%d/%d" % [progress, target]

# ============================================================
# 道具系统
# ============================================================

func load_inventory() -> void:
	load_economy_state()

func sanitize_inventory(value) -> Dictionary:
	var result: Dictionary = {}
	if typeof(value) != TYPE_DICTIONARY:
		return result
	for item_id in shop_item_ids_shared():
		var count := clampi(int((value as Dictionary).get(item_id, 0)), 0, 999999)
		if count > 0:
			result[item_id] = count
	return result

func save_inventory() -> void:
	save_economy_state()

func add_item(item_id: String, count: int = 1) -> bool:
	if not ITEM_TYPES.has(item_id) or count <= 0:
		return false
	inventory[item_id] = clampi(int(inventory.get(item_id, 0)) + count, 0, 999999)
	save_inventory()
	return true

func get_item_count(item_id: String) -> int:
	return clampi(int(inventory.get(item_id, 0)), 0, 999999)

func item_display_name(item_id: String) -> String:
	if ITEM_TYPES.has(item_id):
		return str((ITEM_TYPES[item_id] as Dictionary).get("name", item_id))
	return item_id

# ============================================================
# 虚拟货币系统
# ============================================================

func load_currency() -> void:
	load_economy_state()

func save_currency() -> void:
	save_economy_state()

func load_economy_state() -> void:
	if economy_load_attempted:
		return
	economy_load_attempted = true
	var shared_config := ConfigFile.new()
	if shared_config.load(ECONOMY_PATH) == OK:
		inventory = sanitize_inventory(shared_config.get_value("inventory", "items", {}))
		currency = {
			"coins": maxi(0, int(shared_config.get_value("currency", "coins", 0))),
			"gems": maxi(0, int(shared_config.get_value("currency", "gems", 0))),
		}
		economy_transactions = sanitize_economy_transactions(shared_config.get_value("economy", "transactions", []))
		economy_transaction_serial = economy_transactions.size()
		var stored_integrity := str(shared_config.get_value("economy", "integrity_sha256", "")).strip_edges().to_lower()
		if stored_integrity != "" and stored_integrity != economy_integrity_digest():
			# A damaged local economy file must never turn into a negative or
			# duplicated balance. Restore a safe zeroed state and rewrite it with
			# a fresh integrity record so the next launch is deterministic.
			economy_integrity_recovered = true
			inventory = {}
			currency = {"coins": 0, "gems": 0}
			economy_transactions = []
			economy_transaction_serial = 0
			save_economy_state()
			return
		economy_file_loaded = true
		if int(shared_config.get_value("economy", "schema_version", 1)) < ECONOMY_SCHEMA_VERSION or stored_integrity == "":
			save_economy_state()
		return
	# Migrate the two legacy files in one read pass, then consolidate future
	# writes into the shared economy file.
	var inventory_config := ConfigFile.new()
	if inventory_config.load(INVENTORY_PATH) == OK:
		inventory = sanitize_inventory(inventory_config.get_value("inventory", "items", {}))
	else:
		inventory = {}
	var currency_config := ConfigFile.new()
	if currency_config.load(CURRENCY_PATH) == OK:
		currency = {
			"coins": maxi(0, int(currency_config.get_value("currency", "coins", 0))),
			"gems": maxi(0, int(currency_config.get_value("currency", "gems", 0))),
		}
	else:
		currency = {"coins": 500, "gems": 10}  # 初始货币
	economy_transactions = []
	economy_transaction_serial = 0
	save_economy_state()

func sanitize_economy_transactions(value) -> Array:
	var result: Array = []
	if typeof(value) != TYPE_ARRAY:
		return result
	for raw_entry in value:
		if typeof(raw_entry) != TYPE_DICTIONARY:
			continue
		var entry := (raw_entry as Dictionary).duplicate(true)
		var kind := str(entry.get("kind", "")).strip_edges()
		if kind not in ["purchase", "exchange", "reward", "consume"]:
			continue
		entry["kind"] = kind
		entry["coins_delta"] = int(entry.get("coins_delta", 0))
		entry["gems_delta"] = int(entry.get("gems_delta", 0))
		entry["item_id"] = str(entry.get("item_id", ""))
		entry["timestamp_msec"] = maxi(0, int(entry.get("timestamp_msec", 0)))
		result.append(entry)
	if result.size() > ECONOMY_TRANSACTION_LIMIT:
		result = result.slice(result.size() - ECONOMY_TRANSACTION_LIMIT)
	return result

func append_economy_transaction(kind: String, item_id: String, coins_delta: int, gems_delta: int, inventory_delta: int) -> void:
	economy_transaction_serial += 1
	economy_transactions.append({
		"id": "economy-%d-%d" % [Time.get_ticks_msec(), economy_transaction_serial],
		"kind": kind,
		"item_id": item_id,
		"coins_delta": coins_delta,
		"gems_delta": gems_delta,
		"inventory_delta": inventory_delta,
		"timestamp_msec": Time.get_ticks_msec(),
	})
	if economy_transactions.size() > ECONOMY_TRANSACTION_LIMIT:
		economy_transactions.pop_front()

func commit_economy_change(currency_delta: Dictionary = {}, inventory_delta: Dictionary = {}, kind: String = "reward", item_id: String = "") -> bool:
	var previous_currency := currency.duplicate(true)
	var previous_inventory := inventory.duplicate(true)
	var previous_transactions := economy_transactions.duplicate(true)
	var coins_delta := int(currency_delta.get("coins", 0))
	var gems_delta := int(currency_delta.get("gems", 0))
	for currency_key in ["coins", "gems"]:
		var requested_delta := int(currency_delta.get(currency_key, 0))
		if requested_delta < 0 and int(currency.get(currency_key, 0)) + requested_delta < 0:
			return false
	for raw_item_id in inventory_delta.keys():
		var requested_item_delta := int(inventory_delta.get(raw_item_id, 0))
		var current_item_count := int(inventory.get(str(raw_item_id), 0))
		if (requested_item_delta < 0 and current_item_count + requested_item_delta < 0) or (requested_item_delta > 0 and current_item_count + requested_item_delta > 999999):
			return false
	for currency_key in ["coins", "gems"]:
		var delta := int(currency_delta.get(currency_key, 0))
		if delta != 0:
			currency[currency_key] = maxi(0, int(currency.get(currency_key, 0)) + delta)
	var transaction_item_id := item_id
	var transaction_inventory_delta := 0
	for raw_item_id in inventory_delta.keys():
		var current_item_id := str(raw_item_id)
		if not ITEM_TYPES.has(current_item_id):
			continue
		var delta := int(inventory_delta.get(raw_item_id, 0))
		if delta == 0:
			continue
		inventory[current_item_id] = clampi(int(inventory.get(current_item_id, 0)) + delta, 0, 999999)
		if transaction_item_id == "":
			transaction_item_id = current_item_id
		transaction_inventory_delta += delta
	if coins_delta == 0 and gems_delta == 0 and transaction_inventory_delta == 0:
		return false
	append_economy_transaction(kind, transaction_item_id, coins_delta, gems_delta, transaction_inventory_delta)
	save_economy_state()
	if economy_file_loaded:
		return true
	currency = previous_currency
	inventory = previous_inventory
	economy_transactions = previous_transactions
	return false

func latest_economy_transaction_text() -> String:
	if economy_transactions.is_empty():
		return "尚无交易记录"
	var latest := economy_transactions[economy_transactions.size() - 1] as Dictionary
	if str(latest.get("kind", "")) == "purchase":
		return "最近购买：%s · -%d玉符" % [item_display_name(str(latest.get("item_id", ""))), maxi(0, -int(latest.get("gems_delta", 0)))]
	if str(latest.get("kind", "")) == "consume":
		var consumed_item_id := str(latest.get("item_id", ""))
		return "最近使用：%s" % item_display_name(consumed_item_id) if consumed_item_id != "" else "最近消费：-%d玉符" % maxi(0, -int(latest.get("gems_delta", 0)))
	if str(latest.get("kind", "")) == "reward":
		if int(latest.get("coins_delta", 0)) > 0:
			return "最近奖励：+%d铜钱" % int(latest.get("coins_delta", 0))
		if int(latest.get("gems_delta", 0)) > 0:
			return "最近奖励：+%d玉符" % int(latest.get("gems_delta", 0))
		if int(latest.get("inventory_delta", 0)) > 0:
			return "最近奖励：%s ×%d" % [item_display_name(str(latest.get("item_id", ""))), int(latest.get("inventory_delta", 0))]
	return "最近兑换：-%d铜钱 · +%d玉符" % [maxi(0, -int(latest.get("coins_delta", 0))), maxi(0, int(latest.get("gems_delta", 0)))]

func economy_integrity_digest() -> String:
	var context := HashingContext.new()
	if context.start(HashingContext.HASH_SHA256) != OK:
		return ""
	var payload := {
		"inventory": sanitize_inventory(inventory),
		"currency": {
			"coins": maxi(0, int(currency.get("coins", 0))),
			"gems": maxi(0, int(currency.get("gems", 0))),
		},
		"transactions": sanitize_economy_transactions(economy_transactions),
	}
	context.update(JSON.stringify(canonicalize_economy_value(payload)).to_utf8_buffer())
	return context.finish().hex_encode()

func canonicalize_economy_value(value):
	if typeof(value) == TYPE_DICTIONARY:
		var source: Dictionary = value
		var keys: Array = source.keys()
		keys.sort()
		var ordered: Dictionary = {}
		for key in keys:
			ordered[str(key)] = canonicalize_economy_value(source[key])
		return ordered
	if typeof(value) == TYPE_ARRAY:
		var ordered_array: Array = []
		for item in value:
			ordered_array.append(canonicalize_economy_value(item))
		return ordered_array
	return value

func save_economy_state() -> void:
	economy_load_attempted = true
	inventory = sanitize_inventory(inventory)
	economy_transactions = sanitize_economy_transactions(economy_transactions)
	currency["coins"] = maxi(0, int(currency.get("coins", 0)))
	currency["gems"] = maxi(0, int(currency.get("gems", 0)))
	var config := ConfigFile.new()
	config.set_value("economy", "schema_version", ECONOMY_SCHEMA_VERSION)
	config.set_value("economy", "transactions", economy_transactions)
	config.set_value("economy", "integrity_algorithm", ECONOMY_INTEGRITY_ALGORITHM)
	config.set_value("economy", "integrity_sha256", economy_integrity_digest())
	config.set_value("inventory", "items", inventory)
	config.set_value("currency", "coins", currency.get("coins", 0))
	config.set_value("currency", "gems", currency.get("gems", 0))
	var pending_path := ECONOMY_PATH + ".pending"
	var saved := config.save(pending_path)
	if saved == OK:
		saved = DirAccess.rename_absolute(ProjectSettings.globalize_path(pending_path), ProjectSettings.globalize_path(ECONOMY_PATH))
	if saved != OK and FileAccess.file_exists(pending_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(pending_path))
	economy_file_loaded = saved == OK

# Persist both balances in one write; roll back the in-memory transaction if
# storage fails so the UI never reports a reward that cannot be restored.
func exchange_coins_for_gems() -> bool:
	if int(currency.get("coins", 0)) < SHOP_EXCHANGE_COINS:
		return false
	return commit_economy_change({"coins": -SHOP_EXCHANGE_COINS, "gems": SHOP_EXCHANGE_GEMS}, {}, "exchange")

func purchase_shop_item(item_id: String) -> bool:
	if not ITEM_TYPES.has(item_id):
		return false
	var cost := int(ITEM_TYPES[item_id].get("cost_gems", 0))
	if cost <= 0 or not can_afford_gems(cost) or get_item_count(item_id) >= 999999:
		return false
	return commit_economy_change({"gems": -cost}, {item_id: 1}, "purchase", item_id)

func can_afford_gems(amount: int) -> bool:
	return amount > 0 and int(currency.get("gems", 0)) >= amount

func spend_gems(amount: int) -> bool:
	if amount <= 0 or not can_afford_gems(amount):
		return false
	return commit_economy_change({"gems": -amount}, {}, "consume")

func record_game_result(won: bool, score: int, hands_played: int, result_key: String = "", metrics: Dictionary = {}) -> void:
	var transaction_key := result_key.strip_edges()
	if transaction_key != "":
		if applied_result_transactions.has(transaction_key):
			return
		if round_history_id_index.has(transaction_key):
			applied_result_transactions[transaction_key] = int(round_history_id_index.get(transaction_key, Time.get_unix_time_from_system()))
			touch_cache_key(applied_result_transaction_lru, transaction_key)
			return
		applied_result_transactions[transaction_key] = int(Time.get_unix_time_from_system())
		touch_cache_key(applied_result_transaction_lru, transaction_key)
		while applied_result_transactions.size() > RESULT_TRANSACTION_HISTORY_LIMIT:
			evict_cache_key(applied_result_transaction_lru, applied_result_transactions)
	game_stats["games_played"] = int(game_stats.get("games_played", 0)) + 1
	game_stats["total_hands"] = int(game_stats.get("total_hands", 0)) + maxi(0, hands_played)
	game_stats["total_score"] = int(game_stats.get("total_score", 0)) + score
	if won:
		game_stats["games_won"] = int(game_stats.get("games_won", 0)) + 1
	if score > int(game_stats.get("best_score", 0)):
		game_stats["best_score"] = score
	var played = int(game_stats.get("games_played", 0))
	game_stats["win_rate"] = float(game_stats.get("games_won", 0)) / float(max(1, played))
	if not offline_sim_quiet:
		# Every completed hand feeds the daily loop and season ladder exactly once.
		call("update_task_progress", "play_5", 1)
		if won:
			call("update_task_progress", "win_3", 1)
		if score > 0:
			call("update_task_progress", "score_plus", 1)
		add_season_points(season_points_for_result(won, score, bool(metrics.get("wall_draw", false))), won)
		grant_round_coins(won, score)
	if not offline_sim_quiet and not metrics.is_empty():
		var normalized_metrics := metrics.duplicate(true)
		normalized_metrics["won"] = won
		normalized_metrics["score"] = score
		record_round_statistics(normalized_metrics)
	else:
		save_game_stats()

func grant_round_coins(won: bool, score: int) -> int:
	var reward := 8 + (25 if won else 5) + maxi(0, int(score / 1200))
	var doubled := int(inventory.get("double_coins", 0)) > 0
	if doubled:
		reward *= 2
	var inventory_delta := {"double_coins": -1} if doubled else {}
	if not commit_economy_change({"coins": reward}, inventory_delta, "reward", "double_coins" if doubled else ""):
		call("show_toast", "本局奖励保存失败，未扣除双倍卡。", 2600)
		return 0
	call("show_toast", "本局奖励：+%d铜钱%s" % [reward, "（双倍卡已消耗）" if doubled else ""], 2200)
	return reward

func offline_progress_state_payload() -> Dictionary:
	var snapshot_key := str(offline_progress_state_revision)
	var live_pending_claim := typeof(offline_pending_claim) == TYPE_DICTIONARY and offline_pending_claim.has("deadline_msec")
	if not live_pending_claim and offline_progress_snapshot_key == snapshot_key and not offline_progress_snapshot.is_empty():
		return offline_progress_snapshot.duplicate(true)
	var snapshot_players: Array = []
	for i in range(mini(players.size(), 4)):
		var source: Dictionary = players[i] if typeof(players[i]) == TYPE_DICTIONARY else {}
		var serials_out: Array[int] = []
		var raw_serials = source.get("hand_instance_serials", [])
		if typeof(raw_serials) == TYPE_ARRAY:
			for raw_serial in raw_serials:
				serials_out.append(int(raw_serial))
		snapshot_players.append({
			"name": str(source.get("name", SEAT_NAMES[i])),
			"hand": (source.get("hand", []) as Array).duplicate(),
			"hand_instance_serials": serials_out,
			"discards": (source.get("discards", []) as Array).duplicate(),
			"melds": (source.get("melds", []) as Array).duplicate(true),
			"flowers": int(source.get("flowers", 0)),
			"flower_tiles": (source.get("flower_tiles", []) as Array).duplicate(),
			"score": int(source.get("score", MATCH_START_SCORE)),
			"bot": bool(source.get("bot", i != 0)),
		})
	var pending := offline_pending_claim.duplicate(true)
	if pending.has("deadline_msec"):
		pending["remaining_msec"] = maxi(0, int(pending.get("deadline_msec", 0)) - Time.get_ticks_msec())
		pending.erase("deadline_msec")
	var snapshot := {
		"schema_version": OFFLINE_PROGRESS_SCHEMA_VERSION,
		"state_revision": offline_progress_state_revision,
		"saved_at": int(Time.get_unix_time_from_system()),
		"dealer_seat": dealer_seat,
		"hand_number": offline_hand_number,
		"current_seat": current_seat,
		"offline_phase": offline_phase,
		"offline_turn_needs_draw": offline_turn_needs_draw,
		"offline_active_rule_variant": str(call("active_rule_variant")),
		"offline_hand_seed": offline_hand_seed,
		"active_round_id": active_round_id,
		"offline_draw_serial": offline_draw_serial,
		"offline_last_draw": offline_last_draw.duplicate(true),
		"offline_self_draw_ready": offline_self_draw_ready.duplicate(true),
		"offline_pending_claim": pending,
		"offline_claim_counts": offline_claim_counts.duplicate(true),
		"offline_package_liability": offline_package_liability.duplicate(true),
		"offline_passed_win_tiles": offline_passed_win_tiles.duplicate(true),
		"offline_claim_discard_bans": offline_claim_discard_bans.duplicate(true),
		"offline_concealed_gang_tiles": offline_concealed_gang_tiles.duplicate(true),
		"wall": wall.duplicate(),
		"players": snapshot_players,
		"last_discard": last_discard,
		"last_discard_seat": last_discard_seat,
		"round_summary": round_summary,
		"round_result_kind": round_result_kind,
		"last_score_deltas": last_score_deltas.duplicate(),
		"last_win_score": last_win_score.duplicate(true),
		"offline_last_winner": offline_last_winner,
		"offline_dealer_repeat": offline_dealer_repeat,
		"table_logs": table_logs.duplicate(),
		"round_event_history": round_event_history.duplicate(true),
		"round_event_sequence": round_event_sequence,
		"ai_profile_seat_map": ai_profile_seat_map.duplicate(),
	}
	offline_progress_snapshot_key = snapshot_key
	offline_progress_snapshot = snapshot
	offline_progress_snapshot_validation_key = ""
	offline_progress_snapshot_validation_error = ""
	return snapshot.duplicate(true)


func offline_progress_state_validation_error(state: Dictionary) -> String:
	var validation_key := str(state.get("state_revision", ""))
	if validation_key != "":
		validation_key += "|" + rule_variant
	if validation_key != "" and offline_progress_snapshot_validation_key == validation_key and offline_progress_snapshot_validation_state == state:
		return offline_progress_snapshot_validation_error
	var validation_error := _offline_progress_state_validation_error_uncached(state)
	if validation_key != "":
		offline_progress_snapshot_validation_key = validation_key
		offline_progress_snapshot_validation_error = validation_error
		offline_progress_snapshot_validation_state = state.duplicate(true)
	return validation_error


func _offline_progress_state_validation_error_uncached(state: Dictionary) -> String:
	if int(state.get("schema_version", 0)) != OFFLINE_PROGRESS_SCHEMA_VERSION:
		return "本地进度版本不兼容。"
	var loaded_dealer := int(state.get("dealer_seat", -1))
	var loaded_hand := int(state.get("hand_number", -1))
	if loaded_dealer < 0 or loaded_dealer >= 4 or loaded_hand < 1 or loaded_hand > MATCH_MAX_HANDS:
		return "本地进度的局数或庄位异常。"
	var loaded_current := int(state.get("current_seat", -1))
	if loaded_current < 0 or loaded_current >= 4:
		return "本地进度的行动座位异常。"
	var phase := str(state.get("offline_phase", ""))
	if not ["await_discard", "pending_claim", "resolving", "ended"].has(phase):
		return "本地进度的牌局阶段异常。"
	var variant: String = str(call("normalized_rule_variant", str(state.get("offline_active_rule_variant", rule_variant))))
	var allowed: Array = (call("rule_tile_codes", variant) as Array) + (call("rule_flower_codes", variant) as Array)
	var actual_counts: Dictionary = {}
	var check_tiles := func(value, label: String, max_count: int = 100) -> String:
		if typeof(value) != TYPE_ARRAY:
			return "%s格式异常。" % label
		if (value as Array).size() > max_count:
			return "%s数量异常。" % label
		for raw_tile in value:
			var tile := str(raw_tile)
			if not allowed.has(tile):
				return "%s包含未知牌。" % label
			actual_counts[tile] = int(actual_counts.get(tile, 0)) + 1
		return ""
	var wall_error: String = str(check_tiles.call(state.get("wall", []), "牌墙", int(call("rule_wall_size", variant))))
	if wall_error != "":
		return wall_error
	var players_value = state.get("players", [])
	if typeof(players_value) != TYPE_ARRAY or (players_value as Array).size() != 4:
		return "本地进度缺少四家玩家。"
	for i in range(4):
		if typeof((players_value as Array)[i]) != TYPE_DICTIONARY:
			return "玩家%d数据格式异常。" % i
		var player: Dictionary = (players_value as Array)[i]
		var hand_error: String = str(check_tiles.call(player.get("hand", []), "玩家%d手牌" % i, 14))
		if hand_error != "":
			return hand_error
		var discard_error: String = str(check_tiles.call(player.get("discards", []), "玩家%d弃牌" % i))
		if discard_error != "":
			return discard_error
		var flower_error: String = str(check_tiles.call(player.get("flower_tiles", []), "玩家%d花牌" % i, FLOWER_CODES.size()))
		if flower_error != "":
			return flower_error
		var melds = player.get("melds", [])
		if typeof(melds) != TYPE_ARRAY or (melds as Array).size() > 8:
			return "玩家%d副露数据异常。" % i
		for meld in melds:
			var meld_error: String = str(check_tiles.call(meld, "玩家%d副露" % i, 4))
			if meld_error != "":
				return meld_error
		var score := int(player.get("score", MATCH_START_SCORE))
		if score < -1000000 or score > 1000000:
			return "玩家%d分数异常。" % i
	var expected_counts: Dictionary = {}
	for tile in call("rule_tile_codes", variant):
		expected_counts[str(tile)] = 4
	for tile in call("rule_flower_codes", variant):
		expected_counts[str(tile)] = 1
	for tile in expected_counts:
		if int(actual_counts.get(tile, 0)) != int(expected_counts[tile]):
			return "本地进度牌账异常。"
	if phase == "resolving":
		var source_seat := int(state.get("last_discard_seat", -1))
		var source_tile := str(state.get("last_discard", ""))
		if source_seat < 0 or source_seat >= 4 or source_tile == "":
			return "本地进度待裁定舍张归属异常。"
		var source_player: Dictionary = state["players"][source_seat]
		var source_river: Array = source_player.get("discards", [])
		if source_river.is_empty() or str(source_river.back()) != source_tile:
			return "本地进度待裁定舍张来源不一致。"
	return ""


func restore_offline_progress_state(state: Dictionary) -> bool:
	var validation_error := offline_progress_state_validation_error(state)
	if validation_error != "":
		set_status("本地进度无法恢复：%s" % validation_error)
		return false
	call("cancel_offline_ai_run")
	offline_progress_state_revision = maxi(offline_progress_state_revision + 1, int(state.get("state_revision", 0)))
	offline_progress_snapshot_key = ""
	offline_progress_snapshot.clear()
	offline_progress_snapshot_validation_key = ""
	offline_progress_snapshot_validation_error = ""
	mode = "offline"
	dealer_seat = int(state.get("dealer_seat", 0))
	offline_hand_number = int(state.get("hand_number", 1))
	current_seat = int(state.get("current_seat", dealer_seat))
	offline_phase = str(state.get("offline_phase", "await_discard"))
	offline_turn_needs_draw = bool(state.get("offline_turn_needs_draw", false))
	offline_active_rule_variant = str(call("normalized_rule_variant", str(state.get("offline_active_rule_variant", rule_variant))))
	offline_hand_seed = int(state.get("offline_hand_seed", 0))
	active_round_id = str(state.get("active_round_id", ""))
	offline_draw_serial = int(state.get("offline_draw_serial", 0))
	offline_last_draw = {}
	if typeof(state.get("offline_last_draw", {})) == TYPE_DICTIONARY:
		offline_last_draw = (state.get("offline_last_draw", {}) as Dictionary).duplicate(true)
		if offline_last_draw.has("seat"):
			offline_last_draw["seat"] = int(offline_last_draw.get("seat", -1))
		if offline_last_draw.has("serial"):
			offline_last_draw["serial"] = int(offline_last_draw.get("serial", -1))
		if offline_last_draw.has("hand_index"):
			offline_last_draw["hand_index"] = int(offline_last_draw.get("hand_index", -1))
		if offline_last_draw.has("tile"):
			offline_last_draw["tile"] = str(offline_last_draw.get("tile", ""))
	offline_self_draw_ready = {}
	if typeof(state.get("offline_self_draw_ready", {})) == TYPE_DICTIONARY:
		offline_self_draw_ready = (state.get("offline_self_draw_ready", {}) as Dictionary).duplicate(true)
		if offline_self_draw_ready.has("seat"):
			offline_self_draw_ready["seat"] = int(offline_self_draw_ready.get("seat", -1))
		if offline_self_draw_ready.has("serial"):
			offline_self_draw_ready["serial"] = int(offline_self_draw_ready.get("serial", -1))
		if offline_self_draw_ready.has("hand_index"):
			offline_self_draw_ready["hand_index"] = int(offline_self_draw_ready.get("hand_index", -1))
		if offline_self_draw_ready.has("tile"):
			offline_self_draw_ready["tile"] = str(offline_self_draw_ready.get("tile", ""))
	offline_pending_claim = state.get("offline_pending_claim", {}).duplicate(true) if typeof(state.get("offline_pending_claim", {})) == TYPE_DICTIONARY else {}
	if offline_pending_claim.has("from_seat"):
		offline_pending_claim["from_seat"] = int(offline_pending_claim.get("from_seat", -1))
	if offline_pending_claim.has("remaining_msec"):
		offline_pending_claim["deadline_msec"] = Time.get_ticks_msec() + maxi(0, int(offline_pending_claim.get("remaining_msec", 0)))
		offline_pending_claim.erase("remaining_msec")
	if offline_phase == "pending_claim" and not offline_pending_claim.is_empty():
		offline_claim_sequence += 1
	offline_claim_counts = {}
	if typeof(state.get("offline_claim_counts", {})) == TYPE_DICTIONARY:
		var raw_claim_counts: Dictionary = state.get("offline_claim_counts", {})
		for raw_claim_key in raw_claim_counts.keys():
			offline_claim_counts[str(raw_claim_key)] = int(raw_claim_counts[raw_claim_key])
	offline_package_liability = {}
	if typeof(state.get("offline_package_liability", {})) == TYPE_DICTIONARY:
		var raw_pkg: Dictionary = state.get("offline_package_liability", {})
		for raw_winner in raw_pkg.keys():
			var winner_key_text := str(raw_winner).strip_edges()
			if winner_key_text.is_valid_int():
				var winner_seat := int(winner_key_text)
				var payer_seat := int(raw_pkg[raw_winner])
				if winner_seat >= 0 and winner_seat < 4 and payer_seat >= 0 and payer_seat < 4 and payer_seat != winner_seat:
					offline_package_liability[winner_seat] = payer_seat
	ai_package_liability_revision += 1
	var normalize_seat_tile_map := func(raw_value) -> Dictionary:
		var normalized: Dictionary = {}
		if typeof(raw_value) != TYPE_DICTIONARY:
			return normalized
		var raw_dict: Dictionary = raw_value
		for raw_seat in raw_dict.keys():
			var seat_text := str(raw_seat).strip_edges()
			if not seat_text.is_valid_int():
				continue
			var seat_index := int(seat_text)
			if seat_index < 0 or seat_index >= 4:
				continue
			var raw_tiles = raw_dict[raw_seat]
			if typeof(raw_tiles) != TYPE_DICTIONARY:
				continue
			var tile_map: Dictionary = {}
			for raw_tile in (raw_tiles as Dictionary).keys():
				if bool((raw_tiles as Dictionary)[raw_tile]):
					tile_map[str(raw_tile)] = true
			if not tile_map.is_empty():
				normalized[seat_index] = tile_map
		return normalized
	offline_passed_win_tiles = normalize_seat_tile_map.call(state.get("offline_passed_win_tiles", {}))
	offline_claim_discard_bans = normalize_seat_tile_map.call(state.get("offline_claim_discard_bans", {}))
	ai_claim_ban_revision += 1
	offline_concealed_gang_tiles = normalize_seat_tile_map.call(state.get("offline_concealed_gang_tiles", {}))
	offline_peeked_tiles.clear()
	wall = []
	for raw_tile in state.get("wall", []):
		wall.append(str(raw_tile))
	players = []
	var raw_players: Array = state.get("players", []) if typeof(state.get("players", [])) == TYPE_ARRAY else []
	var restored_draw_seat := int(offline_last_draw.get("seat", -1))
	var restored_draw_serial := int(offline_last_draw.get("serial", -1))
	var restored_draw_tile := str(offline_last_draw.get("tile", ""))
	var restored_draw_index := int(offline_last_draw.get("hand_index", -1))
	for seat_idx in range(mini(raw_players.size(), 4)):
		var raw_player: Dictionary = raw_players[seat_idx] if typeof(raw_players[seat_idx]) == TYPE_DICTIONARY else {}
		var restored_hand: Array = []
		for raw_tile in raw_player.get("hand", []):
			restored_hand.append(str(raw_tile))
		var restored_discards: Array = []
		for raw_tile in raw_player.get("discards", []):
			restored_discards.append(str(raw_tile))
		var restored_flowers: Array = []
		for raw_tile in raw_player.get("flower_tiles", []):
			restored_flowers.append(str(raw_tile))
		var restored_melds: Array = []
		for raw_meld in raw_player.get("melds", []):
			if typeof(raw_meld) == TYPE_ARRAY:
				var meld_copy: Array = []
				for meld_tile in raw_meld:
					meld_copy.append(str(meld_tile))
				restored_melds.append(meld_copy)
		var restored_serials: Array[int] = []
		var raw_serials = raw_player.get("hand_instance_serials", [])
		if typeof(raw_serials) == TYPE_ARRAY and (raw_serials as Array).size() == restored_hand.size():
			for raw_serial in raw_serials:
				restored_serials.append(int(raw_serial))
		else:
			for _h in range(restored_hand.size()):
				restored_serials.append(-1)
			if seat_idx == restored_draw_seat and restored_draw_serial > 0 and not restored_hand.is_empty():
				var fallback_idx := -1
				if restored_draw_index >= 0 and restored_draw_index < restored_hand.size() and (restored_draw_tile == "" or str(restored_hand[restored_draw_index]) == restored_draw_tile):
					fallback_idx = restored_draw_index
				elif restored_draw_tile != "":
					for scan_idx in range(restored_hand.size() - 1, -1, -1):
						if str(restored_hand[scan_idx]) == restored_draw_tile:
							fallback_idx = scan_idx
							break
				if fallback_idx >= 0:
					restored_serials[fallback_idx] = restored_draw_serial
		players.append({
			"name": str(raw_player.get("name", SEAT_NAMES[seat_idx])),
			"hand": restored_hand,
			"hand_instance_serials": restored_serials,
			"discards": restored_discards,
			"melds": restored_melds,
			"flowers": int(raw_player.get("flowers", restored_flowers.size())),
			"flower_tiles": restored_flowers,
			"score": int(raw_player.get("score", MATCH_START_SCORE)),
			"bot": bool(raw_player.get("bot", seat_idx != 0)),
		})
	last_discard = str(state.get("last_discard", ""))
	last_discard_seat = int(state.get("last_discard_seat", -1))
	round_summary = str(state.get("round_summary", ""))
	round_result_kind = str(state.get("round_result_kind", "playing"))
	last_score_deltas = []
	for delta in state.get("last_score_deltas", []):
		last_score_deltas.append(int(delta))
	refresh_score_delta_cache()
	last_win_score = state.get("last_win_score", {}).duplicate(true) if typeof(state.get("last_win_score", {})) == TYPE_DICTIONARY else {}
	offline_last_winner = int(state.get("offline_last_winner", -1))
	offline_dealer_repeat = bool(state.get("offline_dealer_repeat", false))
	table_logs = []
	for log_entry in state.get("table_logs", []):
		table_logs.append(str(log_entry))
	round_event_history = state.get("round_event_history", []).duplicate(true) if typeof(state.get("round_event_history", [])) == TYPE_ARRAY else []
	round_event_sequence = int(state.get("round_event_sequence", 0))
	ai_profile_seat_map = []
	var raw_profile_map = state.get("ai_profile_seat_map", [0, 1, 2, 3])
	if typeof(raw_profile_map) == TYPE_ARRAY and (raw_profile_map as Array).size() == 4:
		for profile_val in raw_profile_map:
			ai_profile_seat_map.append(int(profile_val))
	else:
		ai_profile_seat_map = [0, 1, 2, 3]
	if has_method("offline_tile_ledger_report"):
		var ledger: Dictionary = call("offline_tile_ledger_report") as Dictionary
		if not bool(ledger.get("ok", false)):
			set_status("本地进度牌账不完整，已创建新赛季")
			return false
	offline_progress_loaded_state = true
	offline_progress_dirty = false
	offline_progress_last_save_msec = Time.get_ticks_msec()
	if offline_phase == "resolving":
		call("queue_offline_discard_resolution", last_discard_seat, last_discard)
	return true


func load_offline_progress() -> bool:
	offline_progress_loaded_state = false
	var config = ConfigFile.new()
	if config.load(PROGRESS_PATH) != OK:
		return false
	if not config.has_section("progress"):
		set_status("本地进度缺少核心数据，已创建新赛季")
		return false
	var state_json := str(config.get_value("progress", "state_json", ""))
	if state_json != "":
		if state_json.to_utf8_buffer().size() > OFFLINE_PROGRESS_MAX_BYTES:
			set_status("本地进度文件过大，已创建新赛季")
			return false
		var parsed = JSON.parse_string(state_json)
		if typeof(parsed) == TYPE_DICTIONARY and restore_offline_progress_state(parsed as Dictionary):
			return true
		set_status("本地进度已损坏，已创建新赛季")
		return false
	# Backward-compatible migration for v1 files that only stored match scores.
	var loaded_dealer := int(config.get_value("progress", "dealer_seat", -1))
	var loaded_hand := int(config.get_value("progress", "hand_number", -1))
	if loaded_dealer < 0 or loaded_dealer >= 4 or loaded_hand < 1 or loaded_hand > MATCH_MAX_HANDS:
		set_status("本地进度已损坏，已创建新赛季")
		return false
	dealer_seat = loaded_dealer
	offline_hand_number = loaded_hand
	players.clear()
	for i in range(4):
		var section = "player_%d" % i
		if not config.has_section(section):
			set_status("本地进度缺少玩家数据，已创建新赛季")
			players.clear()
			return false
		var loaded_score := int(config.get_value(section, "score", MATCH_START_SCORE))
		if loaded_score < -1000000 or loaded_score > 1000000:
			set_status("本地进度分数异常，已创建新赛季")
			players.clear()
			return false
		players.append({
			"name": str(config.get_value(section, "name", SEAT_NAMES[i])),
			"hand": [],
			"hand_instance_serials": [],
			"discards": [],
			"melds": [],
			"flowers": 0,
			"flower_tiles": [],
			"score": loaded_score,
			"bot": i != 0,
		})
	return true


func save_offline_progress(announce: bool = true) -> void:
	offline_progress_last_save_ok = false
	if offline_sim_quiet or mode != "offline" or players.size() != 4:
		offline_progress_last_save_ok = mode != "offline"
		return
	var state := offline_progress_state_payload()
	var validation_error := offline_progress_state_validation_error(state)
	if validation_error != "":
		if announce:
			set_status("进度保存跳过：%s" % validation_error)
		return
	var config = ConfigFile.new()
	config.set_value("progress", "schema_version", OFFLINE_PROGRESS_SCHEMA_VERSION)
	config.set_value("progress", "dealer_seat", dealer_seat)
	config.set_value("progress", "hand_number", offline_hand_number)
	config.set_value("progress", "saved_time", Time.get_unix_time_from_system())
	config.set_value("progress", "state_json", JSON.stringify(state))
	for i in range(4):
		var section = "player_%d" % i
		config.set_value(section, "name", players[i].get("name", SEAT_NAMES[i]))
		config.set_value(section, "score", players[i].get("score", MATCH_START_SCORE))
	var save_error := config.save(PROGRESS_PATH)
	if save_error != OK:
		if announce:
			set_status("进度保存失败：%s" % error_string(save_error))
		return
	offline_progress_dirty = false
	offline_progress_last_save_msec = Time.get_ticks_msec()
	offline_progress_last_save_ok = true
	if announce:
		set_status("进度已保存 (第%d局)" % offline_hand_number)


func mark_offline_progress_dirty() -> void:
	if not offline_sim_quiet and mode == "offline":
		offline_progress_dirty = true
		offline_progress_state_revision += 1
		offline_progress_snapshot_key = ""
		offline_progress_snapshot_validation_key = ""
	offline_progress_snapshot_validation_error = ""


func flush_offline_progress_autosave(force: bool = false) -> void:
	if not offline_progress_dirty or offline_sim_quiet or mode != "offline":
		return
	var now := Time.get_ticks_msec()
	if not force and now - offline_progress_last_save_msec < OFFLINE_PROGRESS_AUTOSAVE_INTERVAL_MSEC:
		return
	save_offline_progress(false)


func offline_progress_status_text() -> String:
	if offline_progress_dirty:
		return "保存中"
	if offline_progress_last_save_msec <= 0:
		return "未保存"
	return "已保存"


func reset_offline_progress() -> void:
	var dir = DirAccess.open("user://")
	if dir != null and dir.file_exists("offline_progress.cfg"):
		dir.remove("offline_progress.cfg")
	reset_progress_confirming = false
	reset_progress_confirm_deadline_msec = 0
	offline_progress_loaded_state = false
	offline_progress_dirty = false
	offline_progress_last_save_msec = 0
	offline_progress_state_revision += 1
	offline_progress_snapshot_key = ""
	offline_progress_snapshot.clear()
	offline_progress_snapshot_validation_key = ""
	offline_progress_snapshot_validation_error = ""
	set_status("续局存档已清空，战绩已保留")

# ===== Shared startup assets and tile metadata =====
func setup_tile_order() -> void:
	if tile_metadata_ready:
		return
	tile_order.clear()
	tile_sort_order.clear()
	tile_suit_cache.clear()
	tile_number_cache.clear()
	tile_flower_cache.clear()
	tile_honor_cache.clear()
	tile_terminal_or_honor_cache.clear()
	tile_simple_number_cache.clear()
	tile_thirteen_orphans_cache.clear()
	thirteen_orphans_indices.clear()
	tile_label_cache.clear()
	tile_speech_label_cache.clear()
	tile_face_main_cache.clear()
	tile_face_sub_cache.clear()
	tile_corner_cache.clear()
	tile_accent_cache.clear()
	tile_semantic_cache.clear()
	clear_cache_lru(tile_semantic_lru)
	tile_semantic_cache_order.clear()
	var orphan_lookup: Dictionary = {}
	for orphan_code in THIRTEEN_ORPHANS_CODES:
		orphan_lookup[str(orphan_code)] = true
	for i in range(TILE_CODES.size()):
		var code = str(TILE_CODES[i])
		var is_orphan = orphan_lookup.has(code)
		tile_order[code] = i
		tile_sort_order[code] = i
		tile_flower_cache[code] = false
		tile_honor_cache[code] = i >= 27
		tile_thirteen_orphans_cache[code] = is_orphan
		if is_orphan:
			thirteen_orphans_indices.append(i)
		if i < 27:
			var suit = int(i / 9)
			var rank = i % 9 + 1
			var rank_text = str(rank)
			var suit_text = suit_label(suit_code(suit))
			tile_suit_cache[code] = suit
			tile_number_cache[code] = true
			tile_terminal_or_honor_cache[code] = rank == 1 or rank == 9
			tile_simple_number_cache[code] = rank >= 2 and rank <= 8
			tile_label_cache[code] = rank_text + suit_text
			tile_speech_label_cache[code] = str(TILE_RANK_SPEECH_LABELS[rank - 1]) + suit_text
			tile_face_main_cache[code] = rank_text
			tile_face_sub_cache[code] = suit_text
			tile_corner_cache[code] = rank_text
			match suit:
				0:
					tile_accent_cache[code] = Color(0.70, 0.12, 0.12)
				1:
					tile_accent_cache[code] = Color(0.06, 0.46, 0.25)
				2:
					tile_accent_cache[code] = Color(0.08, 0.25, 0.68)
		else:
			var label = ""
			var speech_label = ""
			var sub = ""
			var accent = Color(0.12, 0.15, 0.15)
			match code:
				"E":
					label = "东"
					speech_label = "东风"
					sub = "风"
				"S":
					label = "南"
					speech_label = "南风"
					sub = "风"
				"N":
					label = "西"
					speech_label = "西风"
					sub = "风"
				"R":
					label = "北"
					speech_label = "北风"
					sub = "风"
				"Z":
					label = "中"
					speech_label = "红中"
					sub = "箭"
					accent = Color(0.70, 0.12, 0.12)
				"F":
					label = "发"
					speech_label = "发财"
					sub = "箭"
					accent = Color(0.06, 0.46, 0.25)
				"P":
					label = "白"
					speech_label = "白板"
					sub = "箭"
			tile_suit_cache[code] = -1
			tile_number_cache[code] = false
			tile_terminal_or_honor_cache[code] = true
			tile_simple_number_cache[code] = false
			tile_label_cache[code] = label
			tile_speech_label_cache[code] = speech_label
			tile_face_main_cache[code] = label
			tile_face_sub_cache[code] = sub
			tile_corner_cache[code] = label
			tile_accent_cache[code] = accent
	for i in range(FLOWER_CODES.size()):
		var flower_code = str(FLOWER_CODES[i])
		var flower_label = str(FLOWER_LABELS[i])
		tile_sort_order[flower_code] = TILE_CODES.size() + i
		tile_suit_cache[flower_code] = -1
		tile_number_cache[flower_code] = false
		tile_flower_cache[flower_code] = true
		tile_honor_cache[flower_code] = false
		tile_terminal_or_honor_cache[flower_code] = false
		tile_simple_number_cache[flower_code] = false
		tile_thirteen_orphans_cache[flower_code] = false
		tile_label_cache[flower_code] = flower_label
		tile_speech_label_cache[flower_code] = flower_label
		tile_face_main_cache[flower_code] = flower_label
		tile_face_sub_cache[flower_code] = "花"
		tile_corner_cache[flower_code] = "花"
		tile_accent_cache[flower_code] = Color(0.68, 0.32, 0.08)
	tile_metadata_ready = true

func load_assets() -> void:
	# 优先加载关键资源
	var ui_capture_mode := OS.get_environment("YUNZHUO_UI_CAPTURE") == "1"
	# Visual resources are immutable for one process revision. Avoid clearing and
	# re-reading every path when an audio wake or page rebuild calls this helper
	# again; an explicit tile/asset reload can clear these maps first.
	if bool(get_meta("assets_visuals_loaded", false)) and (ui_capture_mode or bool(get_meta("assets_audio_loaded", false))):
		if not ui_capture_mode and not voice_assets_loaded:
			call_deferred("load_voice_assets")
		return
	tile_back = load_illustration_texture("res://assets/tiles/tile_back.png")
	felt_texture = tile_back
	wood_texture = tile_back
	if not bool(get_meta("assets_visuals_loaded", false)):
		illustration_textures.clear()
	for key in ILLUSTRATION_ASSET_PATHS.keys():
		var path = str(ILLUSTRATION_ASSET_PATHS[key])
		var texture = load_illustration_texture(path)
		if texture != null:
			illustration_textures[key] = texture
	if not bool(get_meta("assets_visuals_loaded", false)):
		optional_gpt_illustration_textures.clear()
	for key in GPT_ILLUSTRATION_ASSET_PATHS.keys():
		var path = str(GPT_ILLUSTRATION_ASSET_PATHS[key])
		if not FileAccess.file_exists(path):
			continue
		var texture = load_illustration_texture(path)
		if texture != null:
			optional_gpt_illustration_textures[key] = texture
	var celadon_tile_back := optional_gpt_illustration_texture("table_tile_back_celadon_gpt")
	var jade_ivory_tile_back := guofeng_tile_back_jade_ivory_texture()
	if jade_ivory_tile_back != null:
		tile_back = jade_ivory_tile_back
	elif celadon_tile_back != null:
		tile_back = celadon_tile_back
	var mic_ink_icon := optional_gpt_illustration_texture("icon_mic_ink_gpt")
	if mic_ink_icon != null:
		optional_gpt_illustration_textures["voice_gpt_channel"] = mic_ink_icon
	else:
		var lucide_voice_tex := lucide_icon_texture("volume-2")
		if lucide_voice_tex != null:
			optional_gpt_illustration_textures["voice_gpt_channel"] = lucide_voice_tex

	# 着色器材质加载
	if not bool(get_meta("assets_visuals_loaded", false)):
		shader_materials.clear()
	for key in SHADER_PATHS.keys():
		var shader = load(str(SHADER_PATHS[key]))
		if shader != null:
			var mat = ShaderMaterial.new()
			mat.shader = shader
			shader_materials[key] = mat

	# 音频资源立即加载；截图捕获不需要音频后端，跳过以降低低资源 QA 耗时。
	if ui_capture_mode:
		audio_streams.clear()
	else:
		if not bool(get_meta("assets_audio_loaded", false)):
			audio_streams = {
				"bgm": load(BGM_STREAM_PATH),
				"bird": load("res://assets/audio/bird.mp3"),
				"discard": load("res://assets/audio/discard.mp3"),
				"draw": load("res://assets/audio/draw.mp3"),
				"gang": load("res://assets/audio/kong.mp3"),
				"peng": load("res://assets/audio/pong.mp3"),
				"win": load("res://assets/audio/win.mp3"),
			}
			set_meta("assets_audio_loaded", true)
		if audio_streams.get("bgm") == null:
			print("BGM: 警告 - BGM文件加载失败！")
		else:
			print("BGM: BGM文件加载成功，类型:", audio_streams.get("bgm").get_class())
	set_meta("assets_visuals_loaded", true)

	# 麻将牌纹理延迟加载（在空闲时间加载）
	call_deferred("_load_tile_textures")

	# 语音资源延迟加载
	if not ui_capture_mode:
		call_deferred("load_voice_assets")

func _load_tile_textures() -> void:
	if tile_assets_validation_complete or tile_assets_load_in_progress and tile_asset_load_cursor >= TILE_CODES.size() + FLOWER_CODES.size():
		return
	if not tile_assets_load_in_progress:
		tile_assets_load_in_progress = true
		tile_asset_load_cursor = 0
		tile_textures.clear()
		tile_decal_textures.clear()
		missing_tile_texture_codes.clear()
		tile_asset_errors.clear()
	var total := TILE_CODES.size() + FLOWER_CODES.size()
	var batch_end := mini(total, tile_asset_load_cursor + TILE_ASSET_BATCH_SIZE)
	while tile_asset_load_cursor < batch_end:
		var code_key := str(TILE_CODES[tile_asset_load_cursor]) if tile_asset_load_cursor < TILE_CODES.size() else str(FLOWER_CODES[tile_asset_load_cursor - TILE_CODES.size()])
		var face_path := tile_path(code_key)
		var face_texture := load_tile_texture(face_path)
		tile_textures[code_key] = face_texture
		tile_decal_textures[code_key] = face_texture
		if face_texture == null:
			missing_tile_texture_codes[code_key] = true
		_register_tile_asset_error(code_key, face_path, face_texture)
		tile_asset_load_cursor += 1
	if tile_asset_load_cursor < total:
		call_deferred("_load_tile_textures")
		return
	tile_assets_load_in_progress = false
	tile_assets_validation_complete = true
	tile_assets_ready = tile_asset_errors.is_empty()
	if tile_assets_ready:
		print("TileAssets: verified %d authored 2D faces under res://assets/tiles/" % (TILE_CODES.size() + FLOWER_CODES.size()))
	else:
		for detail in tile_asset_errors:
			push_error("TileAssets: code=%s path=%s reason=%s" % [detail.get("code", ""), detail.get("path", ""), detail.get("reason", "unknown")])

func load_tile_texture(path: String) -> Texture2D:
	return load_illustration_texture(path)

func tile_asset_error_for(code: String, path: String, texture: Texture2D = null) -> Dictionary:
	if path == "":
		return {"code": code, "path": path, "reason": "empty_face_path"}
	if not path.begins_with("res://assets/tiles/"):
		return {"code": code, "path": path, "reason": "outside_assets_tiles"}
	if not ResourceLoader.exists(path) and not FileAccess.file_exists(path):
		return {"code": code, "path": path, "reason": "missing_file"}
	if texture == null:
		return {"code": code, "path": path, "reason": "texture_unavailable"}
	return {}

func _register_tile_asset_error(code: String, path: String, texture: Texture2D) -> void:
	var detail := tile_asset_error_for(code, path, texture)
	if not detail.is_empty():
		tile_asset_errors.append(detail)

func ensure_tile_assets_ready(show_diagnostic: bool = true) -> bool:
	if not tile_assets_validation_complete:
		if not tile_assets_load_in_progress:
			_load_tile_textures()
		if not tile_assets_validation_complete:
			return false
	if tile_assets_ready:
		return true
	if show_diagnostic:
		show_tile_asset_diagnostic()
	return false

func show_tile_asset_diagnostic() -> void:
	var lines: Array[String] = [
		"【牌面资源校验失败】",
		"为避免对局出现无牌面空槽，本局已停止启动。",
		"仅接受 res://assets/tiles/ 下的已导入 2D 牌面。",
	]
	for detail in tile_asset_errors:
		lines.append("✗ %s · %s · %s" % [detail.get("code", ""), detail.get("path", ""), detail.get("reason", "unknown")])
	lines.append("请修复以上资源后重新启动应用。")
	if root_layer != null and is_instance_valid(root_layer):
		if root_layer.find_child("DiagnosticDialogPanel", true, false) == null:
			call("show_diagnostic_dialog", lines)
	else:
		push_error("TileAssets: startup blocked before diagnostic layer was ready")

func verify_audio_assets() -> void:
	# 验证所有音频资源已正确加载
	print("AudioVerify: Starting audio asset verification...")
	var all_ok = true
	var required_audio = ["bgm", "discard", "draw", "peng", "gang", "win"]

	for audio_key in required_audio:
		var stream = audio_streams.get(audio_key)
		if stream == null:
			print("AudioVerify: ERROR - Missing audio: ", audio_key)
			all_ok = false
		else:
			print("AudioVerify: OK - ", audio_key, " (", stream.get_class(), ")")

	if all_ok:
		print("AudioVerify: All audio assets verified successfully")
	else:
		print("AudioVerify: WARNING - Some audio assets failed to load")
		# 尝试重新加载失败的资源
		for audio_key in required_audio:
			if audio_streams.get(audio_key) == null:
				print("AudioVerify: Attempting to reload ", audio_key)
				match audio_key:
					"bgm":
						audio_streams["bgm"] = load(BGM_STREAM_PATH)
					"discard":
						audio_streams["discard"] = load("res://assets/audio/discard.mp3")
					"draw":
						audio_streams["draw"] = load("res://assets/audio/draw.mp3")
					"peng":
						audio_streams["peng"] = load("res://assets/audio/pong.mp3")
					"gang":
						audio_streams["gang"] = load("res://assets/audio/kong.mp3")
					"win":
						audio_streams["win"] = load("res://assets/audio/win.mp3")
	print("麻将牌纹理加载完成")

func load_voice_assets() -> void:
	if voice_assets_loaded:
		return
	voice_streams.clear()
	for code in TILE_CODES + FLOWER_CODES:
		load_voice_stream(voice_clip_key_for_tile(str(code)))
	for key in ["action_chi", "action_peng", "action_gang", "action_hidden_gang", "action_added_gang", "action_hu", "action_zimo"]:
		load_voice_stream(key)
	voice_assets_loaded = true

func load_voice_stream(key: String) -> void:
	if key == "":
		return
	if voice_streams.has(key):
		return
	var path = "res://assets/audio/voice/%s.mp3" % key
	if not ResourceLoader.exists(path):
		return
	var stream = load(path)
	if stream != null:
		voice_streams[key] = stream

func voice_clip_key_for_tile(tile: String) -> String:
	if tile == "":
		return ""
	return "tile_" + tile

func voice_clip_key_for_action(action: String) -> String:
	match action:
		"吃":
			return "action_chi"
		"碰":
			return "action_peng"
		"杠":
			return "action_gang"
		"暗杠":
			return "action_hidden_gang"
		"补杠":
			return "action_added_gang"
		"胡":
			return "action_hu"
		"自摸":
			return "action_zimo"
	return ""


func ensure_master_audio_bus() -> void:
	var master_index = AudioServer.get_bus_index("Master")
	if master_index >= 0:
		AudioServer.set_bus_mute(master_index, false)
		AudioServer.set_bus_volume_db(master_index, 0.0)

func ensure_audio_layer() -> Node:
	if audio_layer != null and is_instance_valid(audio_layer):
		return audio_layer
	audio_layer = get_node_or_null("PersistentAudio")
	if audio_layer == null:
		audio_layer = Node.new()
		audio_layer.name = "PersistentAudio"
		audio_layer.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(audio_layer)
	return audio_layer

func attach_audio_node(node: Node) -> void:
	if node == null:
		return
	var layer = ensure_audio_layer()
	if node.get_parent() == layer:
		return
	if node.get_parent() != null:
		node.get_parent().remove_child(node)
	layer.add_child(node)

func is_canonical_tile_code(code: String) -> bool:
	if code.length() == 1:
		match code:
			"E", "S", "N", "R", "Z", "F", "P":
				return true
	if code.length() == 2:
		var first := code.substr(0, 1)
		var second := code.substr(1, 1)
		if first >= "1" and first <= "9" and (second == "W" or second == "T" or second == "B"):
			return true
		if first == "H" and second >= "1" and second <= "8":
			return true
	return false

func normalize_tile_code(code: String) -> String:
	# The game stores canonical codes. Avoid strip/uppercase and a dictionary
	# lookup on the hot path; aliases still take the cached normalization path.
	if is_canonical_tile_code(code):
		return code
	var cache_key := code.strip_edges().to_upper()
	if tile_code_normalization_cache.has(cache_key):
		return str(tile_code_normalization_cache[cache_key])
	var normalized := _normalize_tile_code_uncached(cache_key)
	if tile_code_normalization_cache.is_empty():
		clear_cache_lru(tile_code_normalization_lru)
	tile_code_normalization_cache[cache_key] = normalized
	touch_cache_key(tile_code_normalization_lru, cache_key)
	while tile_code_normalization_cache.size() > TILE_CODE_NORMALIZATION_CACHE_LIMIT:
		evict_cache_key(tile_code_normalization_lru, tile_code_normalization_cache)
	return normalized


func _normalize_tile_code_uncached(code: String) -> String:
	# Map legacy aliases so river/meld never fall through to tile_back.
	# Canonical suits: W=万 T=条 B=筒; honors E/S/N/R/Z/F/P.
	var c := code
	if c.is_empty():
		return c
	if FLOWER_CODES.has(c):
		return c
	if c.length() == 2:
		var prefix := c.substr(0, 1)
		var rank := c.substr(1, 1)
		if rank >= "1" and rank <= "9":
			match prefix:
				"M":
					return rank + "W" # Legacy man prefix -> 万
				"S":
					return rank + "T" # Legacy sou prefix -> 条
				"P":
					return rank + "B" # Legacy pin prefix -> 筒
	if c.length() == 2 and c[0] >= "1" and c[0] <= "9":
		var suit := c.substr(1, 1)
		if suit == "M" or suit == "W":
			return c[0] + "W"
		if suit == "S" or suit == "T":
			# Legacy sou (条) suffix → T
			return c[0] + "T"
		if suit == "P" or suit == "B":
			# Legacy pin (筒) suffix → B (honor 白 is bare "P")
			return c[0] + "B"
	match c:
		"W", "WEST", "XI":
			return "N"  # 西
		"C", "ZHONG":
			return "Z"  # 中
		"B", "BAI", "WHITE":
			return "P"  # 白 (bare B alias)
		"GREEN":
			return "F"
		"EAST":
			return "E"
		"SOUTH":
			return "S"
		"NORTH":
			return "R"
		_:
			pass
	return c


func tile_path(code: String) -> String:
	code = normalize_tile_code(code)
	if tile_path_cache.has(code):
		return str(tile_path_cache[code])
	var result := _tile_path_uncached(code)
	if code != "" and tile_path_cache.size() < TILE_CODE_NORMALIZATION_CACHE_LIMIT:
		tile_path_cache[code] = result
	return result


func _tile_path_uncached(code: String) -> String:
	if is_flower_tile(code):
		return preferred_tile_path("res://assets/tiles/tile_flower_%s.png" % code.to_lower())
	if code.length() >= 2 and code.ends_with("W"):
		return preferred_tile_path("res://assets/tiles/tile_man%s.png" % code.left(code.length() - 1))
	if code.length() >= 2 and code.ends_with("T"):
		return preferred_tile_path("res://assets/tiles/tile_sou%s.png" % code.left(code.length() - 1))
	if code.length() >= 2 and code.ends_with("B"):
		return preferred_tile_path("res://assets/tiles/tile_pin%s.png" % code.left(code.length() - 1))
	match code:
		"E":
			return preferred_tile_path("res://assets/tiles/tile_honor_east.png")
		"S":
			return preferred_tile_path("res://assets/tiles/tile_honor_south.png")
		"N":
			return preferred_tile_path("res://assets/tiles/tile_honor_west.png")
		"R":
			return preferred_tile_path("res://assets/tiles/tile_honor_north.png")
		"Z":
			return preferred_tile_path("res://assets/tiles/tile_honor_red.png")
		"F":
			return preferred_tile_path("res://assets/tiles/tile_honor_green.png")
		"P":
			return preferred_tile_path("res://assets/tiles/tile_honor_white.png")
	# Unknown codes are invalid faces, not wall backs. Callers must decide how to
	# represent an unavailable tile instead of presenting a back as a face.
	return ""

func preferred_tile_path(primary: String) -> String:
	# A missing face must remain missing. Returning tile_back here makes a broken
	# face look valid to callers and can leak a wall-back into rivers or hand UI.
	return primary

func tile_decal_path(code: String) -> String:
	# Keep the legacy cache name, but source it from the same 2D face asset.
	return tile_path(code)

func suit_code(suit: int) -> String:
	var cache_key := str(suit)
	if suit_code_cache.has(cache_key):
		return str(suit_code_cache[cache_key])
	var result := ""
	match suit:
		0:
			result = "W"
		1:
			result = "T"
		2:
			result = "B"
	suit_code_cache[cache_key] = result
	return result

func suit_label(suit: String) -> String:
	if suit_label_cache.has(suit):
		return str(suit_label_cache[suit])
	var result := suit
	match suit:
		"W":
			result = "万"
		"T":
			result = "条"
		"B":
			result = "筒"
	suit_label_cache[suit] = result
	return result

func tile_index(tile: String) -> int:
	if not tile_metadata_ready:
		setup_tile_order()
	var normalized := normalize_tile_code(tile)
	if tile_index_cache.has(normalized):
		return int(tile_index_cache[normalized])
	var result := int(tile_order.get(normalized, -1))
	if normalized != "" and tile_index_cache.size() < TILE_CODE_NORMALIZATION_CACHE_LIMIT:
		tile_index_cache[normalized] = result
	return result

func tile_index_normalized(tile: String) -> int:
	if not tile_metadata_ready:
		setup_tile_order()
	if tile_index_normalized_cache.has(tile):
		return int(tile_index_normalized_cache[tile])
	var result := int(tile_order.get(tile, -1))
	if tile != "" and tile_index_normalized_cache.size() < TILE_CODE_NORMALIZATION_CACHE_LIMIT:
		tile_index_normalized_cache[tile] = result
	return result

func tile_sort_index(tile: String) -> int:
	if not tile_metadata_ready:
		setup_tile_order()
	tile = normalize_tile_code(tile)
	if tile_sort_index_cache.has(tile):
		return int(tile_sort_index_cache[tile])
	var result := TILE_CODES.size() + FLOWER_CODES.size() + 1
	if tile_sort_order.has(tile):
		result = int(tile_sort_order[tile])
	else:
		# tile_sort_order already contains all canonical faces, so do not normalize a
		# second time through tile_index for unknown/legacy values.
		var index := int(tile_order.get(tile, -1))
		if index >= 0:
			result = index
		else:
			var flower_index = FLOWER_CODES.find(tile)
			if flower_index >= 0:
				result = TILE_CODES.size() + flower_index
	if tile != "" and tile_sort_index_cache.size() < TILE_CODE_NORMALIZATION_CACHE_LIMIT:
		tile_sort_index_cache[tile] = result
	return result

func is_flower_tile(tile: String) -> bool:
	if not tile_metadata_ready:
		setup_tile_order()
	var normalized := normalize_tile_code(tile)
	if tile_flower_cache.has(normalized):
		return bool(tile_flower_cache[normalized])
	var result := FLOWER_CODES.has(normalized)
	if tile_flower_cache.size() < TILE_CODE_NORMALIZATION_CACHE_LIMIT:
		tile_flower_cache[normalized] = result
	return result

# ===== Shared tile collection helpers =====
func is_number_tile(tile: String) -> bool:
	if not tile_metadata_ready:
		setup_tile_order()
	var normalized := normalize_tile_code(tile)
	if tile_number_cache.has(normalized):
		return bool(tile_number_cache[normalized])
	var result: bool = normalized.ends_with("W") or normalized.ends_with("T") or normalized.ends_with("B")
	if tile_number_cache.size() < TILE_CODE_NORMALIZATION_CACHE_LIMIT:
		tile_number_cache[normalized] = result
	return result


func tile_counts(tiles: Array) -> Array:
	var counts: Array = make_empty_tile_counts()
	if not tile_metadata_ready:
		setup_tile_order()
	for tile in tiles:
		# tile_index() normalizes too; use the canonical lookup directly after one
		# normalization per element.
		var normalized := normalize_tile_code(str(tile))
		var index := int(tile_order.get(normalized, -1))
		if index >= 0:
			counts[index] = int(counts[index]) + 1
	return counts

func make_empty_tile_counts() -> Array:
	return EMPTY_TILE_COUNTS_TEMPLATE.duplicate(false)

func tile_count_from_counts(tile: String, counts: Array, tile_index_snapshot: int = -2) -> int:
	if not tile_metadata_ready:
		setup_tile_order()
	var index := tile_index_snapshot
	if index == -2:
		index = int(tile_order.get(normalize_tile_code(tile), -1))
	if index < 0 or index >= counts.size():
		return 0
	return int(counts[index])

func tile_presence_set(tiles: Array) -> Dictionary:
	var result: Dictionary = {}
	for tile in tiles:
		var code = normalize_tile_code(str(tile))
		if code != "":
			result[code] = true
	return result

func has_tile_list(hand: Array, tiles: Array) -> bool:
	if tiles.is_empty():
		return true
	# Claims contain at most a few tiles. Count only requested indexes so a
	# validation check does not allocate a full hand-count snapshot first.
	if not tile_metadata_ready:
		setup_tile_order()
	var required_amounts: Dictionary = {}
	for tile in tiles:
		var normalized := normalize_tile_code(str(tile))
		var index := int(tile_order.get(normalized, -1))
		if index < 0 or index >= TILE_CODES.size():
			return false
		required_amounts[index] = int(required_amounts.get(index, 0)) + 1
	for required_index_variant in required_amounts:
		var required_index := int(required_index_variant)
		var available := 0
		for hand_tile in hand:
			var raw_hand_tile := str(hand_tile)
			var hand_index := int(tile_order.get(raw_hand_tile, -1)) if is_canonical_tile_code(raw_hand_tile) else int(tile_order.get(normalize_tile_code(raw_hand_tile), -1))
			if hand_index == required_index:
				available += 1
				if available >= int(required_amounts[required_index]):
					break
		if available < int(required_amounts[required_index]):
			return false
	return true

func consume_tile_count(counts: Array, tile: String, amount: int) -> bool:
	if not tile_metadata_ready:
		setup_tile_order()
	var index := int(tile_order.get(normalize_tile_code(tile), -1))
	if index < 0 or index >= counts.size() or amount <= 0:
		return false
	if int(counts[index]) < amount:
		return false
	counts[index] = int(counts[index]) - amount
	return true

func consume_tile_list_counts(counts: Array, tiles: Array) -> bool:
	var tile_size = tiles.size()
	if tile_size == 0:
		return true
	if tile_size == 1:
		return consume_tile_count(counts, str(tiles[0]), 1)
	if tile_size == 2:
		if not tile_metadata_ready:
			setup_tile_order()
		var first_index := int(tile_order.get(normalize_tile_code(str(tiles[0])), -1))
		var second_index := int(tile_order.get(normalize_tile_code(str(tiles[1])), -1))
		if first_index < 0 or second_index < 0 or first_index >= counts.size() or second_index >= counts.size():
			return false
		if first_index == second_index:
			if int(counts[first_index]) < 2:
				return false
			counts[first_index] = int(counts[first_index]) - 2
			return true
		if int(counts[first_index]) <= 0 or int(counts[second_index]) <= 0:
			return false
		counts[first_index] = int(counts[first_index]) - 1
		counts[second_index] = int(counts[second_index]) - 1
		return true
	if not tile_metadata_ready:
		setup_tile_order()
	var required_amounts: Dictionary = {}
	for tile in tiles:
		var index := int(tile_order.get(normalize_tile_code(str(tile)), -1))
		if index < 0 or index >= counts.size():
			return false
		required_amounts[index] = int(required_amounts.get(index, 0)) + 1
	for required_index_variant in required_amounts:
		var required_index := int(required_index_variant)
		if int(required_amounts[required_index]) > int(counts[required_index]):
			return false
	for required_index_variant in required_amounts:
		var required_index := int(required_index_variant)
		counts[required_index] = int(counts[required_index]) - int(required_amounts[required_index])
	return true

func restore_tile_list_counts(counts: Array, tiles: Array) -> void:
	if not tile_metadata_ready:
		setup_tile_order()
	for tile in tiles:
		var index := int(tile_order.get(normalize_tile_code(str(tile)), -1))
		if index >= 0 and index < counts.size():
			counts[index] = int(counts[index]) + 1

func has_tile_list_counts(counts: Array, tiles: Array) -> bool:
	var tile_size = tiles.size()
	if tile_size == 0:
		return true
	if tile_size == 1:
		if not tile_metadata_ready:
			setup_tile_order()
		var single_index := int(tile_order.get(normalize_tile_code(str(tiles[0])), -1))
		return single_index >= 0 and single_index < counts.size() and int(counts[single_index]) > 0
	if tile_size == 2:
		if not tile_metadata_ready:
			setup_tile_order()
		var first_index := int(tile_order.get(normalize_tile_code(str(tiles[0])), -1))
		var second_index := int(tile_order.get(normalize_tile_code(str(tiles[1])), -1))
		if first_index < 0 or second_index < 0 or first_index >= counts.size() or second_index >= counts.size():
			return false
		if first_index == second_index:
			return int(counts[first_index]) >= 2
		return int(counts[first_index]) > 0 and int(counts[second_index]) > 0
	if not tile_metadata_ready:
		setup_tile_order()
	var required_amounts: Dictionary = {}
	for tile in tiles:
		var index := int(tile_order.get(normalize_tile_code(str(tile)), -1))
		if index < 0 or index >= counts.size():
			return false
		required_amounts[index] = int(required_amounts.get(index, 0)) + 1
	for required_index_variant in required_amounts:
		var required_index := int(required_index_variant)
		if int(counts[required_index]) < int(required_amounts[required_index]):
			return false
	return true

func remove_known_tile_list(hand: Array, tiles: Array) -> bool:
	for tile in tiles:
		var index = find_tile_in_hand(hand, normalize_tile_code(str(tile)))
		if index < 0:
			return false
		hand.remove_at(index)
	return true

func remove_known_tiles(hand: Array, tile: String, amount: int) -> bool:
	if amount <= 0:
		return false
	for n in range(amount):
		var index = find_tile_in_hand(hand, normalize_tile_code(tile))
		if index < 0:
			return false
		hand.remove_at(index)
	return true

func remove_tile_list(hand: Array, tiles: Array) -> bool:
	for tile in tiles:
		if count_tile(hand, str(tile)) <= 0:
			return false
	for tile in tiles:
		var index = find_tile_in_hand(hand, str(tile))
		if index >= 0:
			hand.remove_at(index)
	return true

func remove_tiles(hand: Array, tile: String, amount: int) -> bool:
	if count_tile(hand, tile) < amount:
		return false
	for n in range(amount):
		var index = find_tile_in_hand(hand, tile)
		if index >= 0:
			hand.remove_at(index)
	return true

func find_tile_in_hand(hand: Array, tile: String) -> int:
	var normalized := normalize_tile_code(tile)
	# Canonical hands are the common case. A direct pass avoids normalizing every
	# item; the fallback preserves compatibility with imported legacy aliases.
	var saw_noncanonical := false
	for i in range(hand.size()):
		var raw := str(hand[i])
		if raw == normalized and not saw_noncanonical:
			return i
		if not is_canonical_tile_code(raw):
			saw_noncanonical = true
	if not saw_noncanonical:
		return -1
	for i in range(hand.size()):
		if normalize_tile_code(str(hand[i])) == normalized:
			return i
	return -1

func count_tile(hand: Array, tile: String) -> int:
	var normalized := normalize_tile_code(tile)
	var count = 0
	var needs_normalization := false
	for item in hand:
		var raw := str(item)
		if raw == normalized:
			count += 1
		elif not is_canonical_tile_code(raw):
			needs_normalization = true
	if not needs_normalization:
		return count
	# Imported/replayed hands may still contain legacy aliases.
	count = 0
	for item in hand:
		if normalize_tile_code(str(item)) == normalized:
			count += 1
	return count

func add_log(text: String) -> void:
	if offline_sim_quiet:
		return
	var clean := text.strip_edges()
	if clean == "":
		return
	table_logs.append(clean.left(ONLINE_LOG_ENTRY_MAX_LENGTH))
	if table_logs.size() > 10:
		table_logs = table_logs.slice(table_logs.size() - 10)

func log_performance_stats() -> void:
	# 输出性能统计信息
	var stats_lines: Array[String] = []

	if perf_render_count > 0:
		var avg_render = perf_render_total_ms / float(perf_render_count)
		stats_lines.append("渲染: %d次, 平均%.1fms" % [perf_render_count, avg_render])

	if perf_ai_decision_count > 0:
		var avg_ai = perf_ai_decision_total_ms / float(perf_ai_decision_count)
		stats_lines.append("AI决策: %d次, 平均%.1fms" % [perf_ai_decision_count, avg_ai])

	# 缓存统计
	var total_shanten = shanten_cache_hits + shanten_cache_misses
	if total_shanten > 0:
		var shanten_hit_rate = float(shanten_cache_hits) / float(total_shanten) * 100.0
		stats_lines.append("向听缓存: %.1f%% (%d/%d)" % [shanten_hit_rate, shanten_cache_hits, total_shanten])

	var total_effective = effective_tiles_cache_hits + effective_tiles_cache_misses
	if total_effective > 0:
		var effective_hit_rate = float(effective_tiles_cache_hits) / float(total_effective) * 100.0
		stats_lines.append("进张缓存: %.1f%% (%d/%d)" % [effective_hit_rate, effective_tiles_cache_hits, total_effective])

	var total_ai_report = ai_report_cache_hits + ai_report_cache_misses
	if total_ai_report > 0:
		var ai_report_hit_rate = float(ai_report_cache_hits) / float(total_ai_report) * 100.0
		stats_lines.append("AI报告缓存: %.1f%% (%d/%d)" % [ai_report_hit_rate, ai_report_cache_hits, total_ai_report])

	if not stats_lines.is_empty():
		print("=== 性能统计 ===")
		for line in stats_lines:
			print(line)
		print("===============")

func reset_performance_stats() -> void:
	# 重置性能统计
	perf_render_count = 0
	perf_render_total_ms = 0.0
	perf_ai_decision_count = 0
	perf_ai_decision_total_ms = 0.0

# ===== Shared state display helpers =====
func get_self_hand() -> Array:
	if mode == "offline":
		return players[0]["hand"]
	return online_game.get("hand", [])

func get_discards(seat: int) -> Array:
	if mode == "offline":
		return players[seat]["discards"]
	var player := online_player_for_seat(seat)
	var discards = player.get("discards", [])
	return discards if typeof(discards) == TYPE_ARRAY else []

func get_melds(seat: int) -> Array:
	if mode == "offline":
		return players[seat]["melds"]
	var player := online_player_for_seat(seat)
	var melds = player.get("melds", [])
	return melds if typeof(melds) == TYPE_ARRAY else []


func online_player_for_seat(seat: int) -> Dictionary:
	if int(online_game.get(ONLINE_PLAYER_INDEX_TOKEN_KEY, -1)) != online_player_index_token:
		rebuild_online_player_index(online_game)
	if online_players_by_seat.has(seat):
		return online_players_by_seat[seat]
	for raw_player in online_game.get("players", []):
		if typeof(raw_player) == TYPE_DICTIONARY and int((raw_player as Dictionary).get("seat", -1)) == seat:
			online_players_by_seat[seat] = raw_player as Dictionary
			return raw_player as Dictionary
	return {}


func rebuild_online_player_index(game: Dictionary) -> void:
	online_player_index_token += 1
	game[ONLINE_PLAYER_INDEX_TOKEN_KEY] = online_player_index_token
	online_players_by_seat.clear()
	var players_value = game.get("players", [])
	if typeof(players_value) != TYPE_ARRAY:
		return
	for raw_player in players_value:
		if typeof(raw_player) != TYPE_DICTIONARY:
			continue
		var player: Dictionary = raw_player
		var seat := int(player.get("seat", -1))
		if seat >= 0 and seat < 4:
			online_players_by_seat[seat] = player

func get_player_info(seat: int) -> Dictionary:
	var cache_token := "%s|%d|%d|%d" % [mode, ai_state_revision, online_game_revision, players.size()]
	if cache_token != player_info_cache_token:
		player_info_cache_token = cache_token
		player_info_cache.clear()
	if player_info_cache.has(seat):
		return player_info_cache[seat]
	var result: Dictionary = {}
	if mode == "offline":
		var player: Dictionary = players[seat] if seat >= 0 and seat < players.size() else {}
		var hand_value = player.get("hand", [])
		var hand_count = hand_value.size() if hand_value is Array else int(player.get("hand_count", 0))
		result = {
			"name": str(player.get("name", "玩家")),
			"hand_count": hand_count,
			"flowers": int(player.get("flowers", 0)),
			"flower_tiles": player.get("flower_tiles", []),
			"score": int(player.get("score", 0)),
		}
	else:
		var online_player := online_player_for_seat(seat)
		if not online_player.is_empty():
			result = {
			"name": str(online_player.get("name", "玩家")),
			"hand_count": int(online_player.get("handCount", 0)),
			"flowers": int(online_player.get("flowerCount", 0)),
			"score": int(online_player.get("score", 0)),
		}
		else:
			result = {"name": "空位", "hand_count": 0, "flowers": 0, "score": 0}
	player_info_cache[seat] = result
	return result

func get_current_seat() -> int:
	return current_seat if mode == "offline" else int(online_game.get("currentSeat", 0))

func get_wall_count() -> int:
	return wall.size() if mode == "offline" else int(online_game.get("wallCount", 0))

func get_last_discard() -> String:
	if mode == "offline":
		return last_discard
	return str(online_game.get("lastDiscard", ""))

func get_last_discard_seat() -> int:
	if mode == "offline":
		return last_discard_seat
	return int(online_game.get("lastDiscardSeat", -1))

func can_self_discard() -> bool:
	if mode == "offline":
		return offline_phase == "await_discard" and current_seat == 0 and not offline_turn_needs_draw
	if online_waiting_for_server or online_resume_pending or online_feedback.find("连接已断开") >= 0 or online_feedback.find("重新连接") >= 0:
		return false
	return str(online_game.get("phase", "")) == "awaitDiscard" and int(online_game.get("currentSeat", -1)) == int(online_game.get("youSeat", -2))

func discard_preview(seat: int) -> String:
	var discards = get_discards(seat)
	return join_tile_labels(discards, tail_window_start(discards.size(), 8))

func tail_window_start(total: int, limit: int) -> int:
	return max(0, total - max(0, limit))

func join_tail_lines(items: Array, limit: int) -> String:
	var start := tail_window_start(items.size(), limit)
	var lines: Array[String] = []
	for i in range(start, items.size()):
		lines.append(str(items[i]))
	return "\n".join(lines)

func join_tile_labels(tiles: Array, start_index: int = 0, max_count: int = -1) -> String:
	var start: int = min(max(0, start_index), tiles.size())
	var end: int = tiles.size()
	if max_count >= 0:
		end = min(end, start + max_count)
	var labels: Array[String] = []
	for i in range(start, end):
		labels.append(tile_label(str(tiles[i])))
	return " ".join(labels)

func join_limited_strings(values: Array, separator: String, max_count: int) -> String:
	var end: int = min(values.size(), max(0, max_count))
	var selected: Array[String] = []
	for i in range(end):
		selected.append(str(values[i]))
	return separator.join(selected)

func flower_preview(seat: int) -> String:
	if mode != "offline" or seat < 0 or seat >= players.size():
		return ""
	return join_tile_labels(players[seat].get("flower_tiles", []))


func package_payer_from_state(winner: int) -> int:
	if winner < 0 or winner >= players.size() or not offline_package_liability.has(winner):
		return -1
	var payer = int(offline_package_liability.get(winner, -1))
	if payer < 0 or payer >= players.size() or payer == winner:
		return -1
	return payer


func package_preview(seat: int) -> String:
	if mode != "offline":
		return ""
	var package_token := "%d|%d|%d" % [ai_package_liability_revision, players.size(), offline_package_liability.size()]
	if package_token != package_preview_cache_token:
		package_preview_cache_token = package_token
		package_preview_cache.clear()
		# Seat rendering asks for all four summaries. Build payer and covered-winner
		# directions once instead of scanning the liability map once per seat.
		var targets_by_payer: Dictionary = {}
		for key in offline_package_liability.keys():
			var winner := int(key)
			var payer := package_payer_from_state(winner)
			if payer < 0:
				continue
			package_preview_cache[winner] = "%s包" % players[payer]["name"]
			var targets: Array[String] = []
			for target in targets_by_payer.get(payer, []):
				targets.append(str(target))
			targets.append(str(players[winner]["name"]))
			targets_by_payer[payer] = targets
		for payer_key in targets_by_payer.keys():
			var payer_seat := int(payer_key)
			# Preserve the old direct-payer precedence when a seat is both covered
			# and responsible for another winner.
			if not package_preview_cache.has(payer_seat):
				package_preview_cache[payer_seat] = "包%s" % "、".join(targets_by_payer[payer_seat])
	if package_preview_cache.has(seat):
		return str(package_preview_cache[seat])
	package_preview_cache[seat] = ""
	return ""

func active_package_lines() -> Array[String]:
	var lines: Array[String] = []
	for key in offline_package_liability.keys():
		var winner = int(key)
		var payer = package_payer_from_state(winner)
		if payer >= 0:
			lines.append("包三搭：%s包赔%s" % [players[payer]["name"], players[winner]["name"]])
	return lines


func shop_item_ids_shared() -> Array[String]:
	if not shop_item_ids_cache.is_empty():
		return shop_item_ids_cache
	for item_id in ITEM_TYPES.keys():
		var key := str(item_id)
		shop_item_ids_cache.append(key)
		shop_item_index_cache[key] = shop_item_ids_cache.size() - 1
	return shop_item_ids_cache


func shop_item_index(item_id: String) -> int:
	shop_item_ids_shared()
	return int(shop_item_index_cache.get(item_id, -1))

func tile_label(tile: String) -> String:
	if not tile_metadata_ready:
		setup_tile_order()
	tile = normalize_tile_code(tile)
	if tile_label_cache.has(tile):
		return str(tile_label_cache[tile])
	var result := tile
	if is_flower_tile(tile):
		match tile:
			"H1":
				result = "春"
			"H2":
				result = "夏"
			"H3":
				result = "秋"
			"H4":
				result = "冬"
			"H5":
				result = "梅"
			"H6":
				result = "兰"
			"H7":
				result = "竹"
			"H8":
				result = "菊"
	elif tile.ends_with("W"):
		result = tile.left(tile.length() - 1) + "万"
	elif tile.ends_with("T"):
		result = tile.left(tile.length() - 1) + "条"
	elif tile.ends_with("B"):
		result = tile.left(tile.length() - 1) + "筒"
	else:
		match tile:
			"E":
				result = "东"
			"S":
				result = "南"
			"N":
				result = "西"
			"R":
				result = "北"
			"Z":
				result = "中"
			"F":
				result = "发"
			"P":
				result = "白"
	if tile != "" and tile_label_cache.size() < TILE_CODE_NORMALIZATION_CACHE_LIMIT:
		tile_label_cache[tile] = result
	return result

func tile_speech_label(tile: String) -> String:
	if not tile_metadata_ready:
		setup_tile_order()
	tile = normalize_tile_code(tile)
	if tile_speech_label_cache.has(tile):
		return str(tile_speech_label_cache[tile])
	var result := ""
	if is_flower_tile(tile):
		result = tile_label(tile)
	elif tile.ends_with("W"):
		result = chinese_rank(tile.left(tile.length() - 1)) + "万"
	elif tile.ends_with("T"):
		result = chinese_rank(tile.left(tile.length() - 1)) + "条"
	elif tile.ends_with("B"):
		result = chinese_rank(tile.left(tile.length() - 1)) + "筒"
	else:
		match tile:
			"E":
				result = "东风"
			"S":
				result = "南风"
			"N":
				result = "西风"
			"R":
				result = "北风"
			"Z":
				result = "红中"
			"F":
				result = "发财"
			"P":
				result = "白板"
			_:
				result = tile_label(tile)
	if tile != "" and tile_speech_label_cache.size() < TILE_CODE_NORMALIZATION_CACHE_LIMIT:
		tile_speech_label_cache[tile] = result
	return result

func chinese_rank(text: String) -> String:
	if chinese_rank_cache.has(text):
		return str(chinese_rank_cache[text])
	var result := text
	match text:
		"1":
			result = "一"
		"2":
			result = "二"
		"3":
			result = "三"
		"4":
			result = "四"
		"5":
			result = "五"
		"6":
			result = "六"
		"7":
			result = "七"
		"8":
			result = "八"
		"9":
			result = "九"
	if chinese_rank_cache.size() < 16:
		chinese_rank_cache[text] = result
	return result

func tile_corner(tile: String) -> String:
	if not tile_metadata_ready:
		setup_tile_order()
	tile = normalize_tile_code(tile)
	if tile_corner_cache.has(tile):
		return str(tile_corner_cache[tile])
	var result := ""
	if is_flower_tile(tile):
		result = "花"
	elif tile.ends_with("W") or tile.ends_with("T") or tile.ends_with("B"):
		result = tile.left(tile.length() - 1)
	else:
		result = tile_label(tile)
	if tile != "" and tile_corner_cache.size() < TILE_CODE_NORMALIZATION_CACHE_LIMIT:
		tile_corner_cache[tile] = result
	return result

func tile_accent(tile: String) -> Color:
	if not tile_metadata_ready:
		setup_tile_order()
	tile = normalize_tile_code(tile)
	if tile_accent_cache.has(tile):
		return tile_accent_cache[tile]
	var result := Color(0.14, 0.16, 0.16)
	if is_flower_tile(tile):
		result = Color(0.60, 0.34, 0.12)
	elif tile.ends_with("W") or tile == "Z":
		result = Color(0.66, 0.16, 0.16)
	elif tile.ends_with("T") or tile == "F":
		result = Color(0.10, 0.42, 0.28)
	elif tile.ends_with("B"):
		result = Color(0.14, 0.28, 0.62)
	if tile != "" and tile_accent_cache.size() < TILE_CODE_NORMALIZATION_CACHE_LIMIT:
		tile_accent_cache[tile] = result
	return result


func tile_semantic_record(tile: String) -> Dictionary:
	if not tile_metadata_ready:
		setup_tile_order()
	var code := normalize_tile_code(tile)
	if code == "":
		code = tile
	var cached: Variant = tile_semantic_cache.get(code, null)
	if cached != null:
		touch_cache_key(tile_semantic_lru, code)
		return cached
	var label := str(tile_label_cache.get(code, ""))
	if label == "" and not tile_label_cache.has(code):
		label = tile_label(code)
	var corner := str(tile_corner_cache.get(code, ""))
	if corner == "" and not tile_corner_cache.has(code):
		corner = tile_corner(code)
	var accent: Color = tile_accent_cache[code] if tile_accent_cache.has(code) else tile_accent(code)
	var speech_label := str(tile_speech_label_cache[code]) if tile_speech_label_cache.has(code) else tile_speech_label(code)
	var record := {
		"code": code,
		"label": label,
		"corner": corner,
		"speech_label": speech_label,
		"accent": accent,
	}
	if tile_semantic_cache.is_empty():
		clear_cache_lru(tile_semantic_lru)
	tile_semantic_cache[code] = record
	touch_cache_key(tile_semantic_lru, code)
	while tile_semantic_cache.size() > TILE_SEMANTIC_CACHE_LIMIT:
		evict_cache_key(tile_semantic_lru, tile_semantic_cache)
	return record

func claim_label(claim: String) -> String:
	if claim_label_cache.has(claim):
		return str(claim_label_cache[claim])
	var result := claim
	match claim:
		"chi":
			result = "吃"
		"peng":
			result = "碰"
		"gang":
			result = "杠"
		"hu":
			result = "胡"
	claim_label_cache[claim] = result
	return result

func claim_color(claim: String) -> Color:
	if claim_color_cache.has(claim):
		return claim_color_cache[claim]
	var result := Color(0.36, 0.30, 0.22)
	match claim:
		"hu":
			result = Color(0.66, 0.20, 0.14)
		"gang":
			result = Color(0.64, 0.42, 0.18)
		"peng":
			result = Color(0.72, 0.48, 0.22)
		"chi":
			result = Color(0.36, 0.46, 0.32)
	claim_color_cache[claim] = result
	return result

# ===== Shared wall view helpers =====
func make_wall_back_strip(count: int, horizontal: bool, capacity: int = -1, wall_ratio: float = 1.0, low_wall: bool = false, recent_feedback: bool = false) -> Control:
	var strip = WallBackStrip.new()
	var resolved_wall_back := table_tile_back_texture()
	if resolved_wall_back != null:
		strip.wall_back_texture_cache = resolved_wall_back
	# Wave 18: double-tier jade-and-ivory wall stack block + felt-grounded contact shadow
	# beneath each untinted tile_back face so all 4 walls read as thick two-layer tiles.
	var double_stack := guofeng_tile_wall_double_stack_texture()
	var ivory_body := guofeng_tile_concealed_body_texture()
	if resolved_wall_back == guofeng_tile_back_jade_ivory_texture():
		if double_stack != null:
			strip.wall_stack_pedestal_cache = double_stack
		elif ivory_body != null:
			strip.wall_stack_pedestal_cache = ivory_body
	var felt_shadow := guofeng_tile_lying_felt_shadow_texture()
	if felt_shadow != null:
		strip.wall_stack_shadow_cache = felt_shadow
	var continuous_shadow := guofeng_tile_wall_continuous_shadow_texture()
	if continuous_shadow != null:
		strip.wall_continuous_shadow_cache = continuous_shadow
	# Wave 25: tile_back_jade_ivory_v2_gpt already carries its baked-in curved upper-left
	# porcelain-lacquer gloss; skip the 52 redundant WallTileTopSheen_* overlays when v2 is active
	# to avoid double-glare and recover 1080p software-render headroom.
	var using_v2_gloss_back := table_tile_back_texture() == optional_gpt_illustration_texture("tile_back_jade_ivory_v2_gpt")
	if not high_contrast_enabled and not using_v2_gloss_back:
		var top_sheen := guofeng_tile_opp_top_jade_sheen_texture()
		if top_sheen != null:
			strip.wall_top_sheen_cache = top_sheen
	strip.configure(count, horizontal, WALL_BACK_TILE_SIZE, Color(0.20, 0.34, 0.27, 0.72), Color(0.82, 0.66, 0.36, 0.24), capacity, wall_ratio, low_wall, recent_feedback)
	return strip
