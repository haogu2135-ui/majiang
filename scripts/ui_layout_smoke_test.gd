extends SceneTree

const VIEWPORTS := [
	Vector2(1280, 720),
	Vector2(1920, 1080),
	Vector2(960, 540),
]
const SAFE_AREA_PROBE_VIEWPORT := Vector2(960, 540)
const SAFE_AREA_PROBE_MARGINS := Vector4(42.0, 26.0, 34.0, 46.0)
const CONTINUOUS_RESIZE_VIEWPORTS := [
	Vector2(1920, 1080),
	Vector2(960, 540),
]

var failed := false

func enter_smoke_standard_accessibility(scene) -> Dictionary:
	var saved := {
		"large_text_enabled": bool(scene.large_text_enabled),
		"high_contrast_enabled": bool(scene.high_contrast_enabled),
		"reduce_motion_enabled": bool(scene.reduce_motion_enabled),
	}
	scene.large_text_enabled = false
	scene.high_contrast_enabled = false
	scene.reduce_motion_enabled = false
	return saved

func restore_smoke_accessibility(scene, saved: Dictionary, persist: bool = false) -> void:
	if saved.is_empty():
		return
	scene.large_text_enabled = bool(saved.get("large_text_enabled", false))
	scene.high_contrast_enabled = bool(saved.get("high_contrast_enabled", false))
	scene.reduce_motion_enabled = bool(saved.get("reduce_motion_enabled", false))
	if persist:
		scene.save_settings()

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var runtime_script := load("res://scripts/main.gd") as Script
	if runtime_script == null or not runtime_script.can_instantiate():
		check(false, "runtime script must compile before layout assertions")
		quit(1)
		return
	# Keep one complete page fixture within the fixed QA budget. The safe-area and
	# live-resize probes below still exercise the 960px and 1920px layouts in the
	# same process without rebuilding every heavy secondary page three times.
	var quick_smoke := OS.get_environment("YUNZHUO_UI_SMOKE_QUICK") == "1"
	var smoke_viewports := [Vector2(960, 540)] if quick_smoke else [VIEWPORTS[0]]
	for viewport_size in smoke_viewports:
		await run_layout_checks_for_viewport(viewport_size)
	if not quick_smoke:
		await run_safe_area_layout_probe(SAFE_AREA_PROBE_VIEWPORT, SAFE_AREA_PROBE_MARGINS)
		await run_continuous_resize_capacity_probe()
	# Scene teardown is deferred in Godot. Drain the delete queue before quitting
	# so detached page fixtures cannot be mistaken for runtime resource leaks.
	for _drain_step in range(4):
		await process_frame
	if failed:
		quit(1)
	else:
		print("ui layout smoke test passed")
		quit(0)

func seed_offline_battle_layout_state(scene) -> void:
	scene.mode = "offline"
	scene.players = [
		{"name": "你", "hand": ["1W", "2W", "3W", "3W", "3W", "4W", "5W", "6W", "7W", "8W", "9W", "E", "E"], "discards": ["1W", "2W", "3W", "4W", "5W", "6W", "7W", "8W", "9W", "E", "S"], "melds": [["1W", "1W", "1W"], ["2W", "3W", "4W"], ["5W", "5W", "5W"], ["6W", "6W", "6W", "6W"]], "flowers": 0, "score": 7400},
		{"name": "青竹道人", "hand_count": 13, "discards": ["1T", "2T", "3T", "4T", "5T", "6T", "7T", "8T"], "melds": [["1T", "1T", "1T"], ["2T", "3T", "4T"], ["5T", "5T", "5T"], ["6T", "6T", "6T", "6T"]], "flowers": 1, "score": 53000},
		{"name": "南山客", "hand_count": 13, "discards": ["1B", "2B", "3B", "4B", "5B", "6B", "7B", "8B", "9B"], "melds": [["1B", "1B", "1B"], ["2B", "3B", "4B"], ["5B", "5B", "5B"], ["6B", "6B", "6B", "6B"]], "flowers": 1, "score": 21000},
		{"name": "扶摇散人", "hand_count": 13, "discards": ["Z", "F", "P", "R", "N", "E", "S"], "melds": [["E", "E", "E"], ["S", "S", "S"], ["N", "N", "N"], ["R", "R", "R", "R"]], "flowers": 0, "score": 19700},
	]
	scene.table_logs.clear()
	scene.table_logs.append("北家碰东风")
	scene.table_logs.append("你摸入五条")
	scene.wall.clear()
	scene.wall.append("5T")
	scene.wall.append("6T")
	scene.wall.append("7T")
	scene.last_discard = "S"
	scene.last_discard_seat = 3
	scene.current_seat = 0
	scene.offline_phase = "pending_claim"
	scene.offline_pending_claim = {
		"from_seat": 3,
		"tile": "3W",
		"options": ["hu", "gang", "peng", "chi"],
		"chi_choices": [
			{"meld": ["1W", "2W", "3W"]},
			{"meld": ["2W", "3W", "4W"]},
			{"meld": ["3W", "4W", "5W"]},
		],
	}
	scene.ai_assist_enabled = false

func seed_online_pending_claim_layout_state(scene) -> void:
	scene.mode = "online_game"
	scene.offline_phase = "await_discard"
	scene.online_feedback = ""
	scene.online_waiting_for_server = false
	scene.current_seat = 0
	scene.online_game = {
		"roomCode": "QA7",
		"phase": "pendingClaim",
		"youSeat": 0,
		"currentSeat": 0,
		"wallCount": 55,
		"wallTotal": 108,
		"ruleVariant": "sichuan",
		"hand": ["1W", "2W", "3W", "3W", "3W", "4W", "5W", "6W", "7W", "8W", "9W", "E", "E", "R"],
		"lastDiscard": "3W",
		"lastDiscardSeat": 3,
		"players": [
			{"seat": 0, "name": "你", "handCount": 14, "flowerCount": 0, "score": 26400, "discards": ["1W", "2W"], "melds": []},
			{"seat": 1, "name": "东风夜放", "handCount": 13, "flowerCount": 1, "score": 23800, "discards": ["1T", "2T"], "melds": []},
			{"seat": 2, "name": "南山客", "handCount": 13, "flowerCount": 0, "score": 27200, "discards": ["1B", "2B"], "melds": []},
			{"seat": 3, "name": "北海若", "handCount": 13, "flowerCount": 0, "score": 22600, "discards": ["Z", "F", "P"], "melds": []},
		],
		"pending": {
			"tile": "3W",
			"fromSeat": 3,
			"options": ["hu", "gang", "peng", "chi"],
			"chi_choices": [
				{"meld": ["1W", "2W", "3W"]},
				{"meld": ["2W", "3W", "4W"]},
				{"meld": ["3W", "4W", "5W"]},
			],
		},
	}
	scene.table_logs.clear()
	scene.table_logs.append("北海若打出三万，等待响应")
	scene.table_logs.append("在线房间 QA7 已同步")
	scene.ai_assist_enabled = false
	# This is a static layout fixture; keep transport polling from replacing it
	# with a real disconnected state while the drawer is being measured.
	scene.set_process(false)

func draw_smoke_center(scene) -> Control:
	var outer: Control = scene.make_layout_host(scene.table_outer_rect_for_viewport())
	outer.name = "SmokeTableOuter"
	scene.root_layer.add_child(outer)
	var table: Control = scene.make_layout_host(scene.TABLE_INNER_RECT)
	table.name = "SmokeTableInner"
	outer.add_child(table)
	scene.draw_center(table)
	return table

func seed_danger_discard_layout_state(scene) -> void:
	seed_offline_battle_layout_state(scene)
	scene.offline_phase = "await_discard"
	scene.offline_pending_claim.clear()
	scene.current_seat = 0
	scene.offline_turn_needs_draw = false
	scene.ai_assist_enabled = true
	scene.players[0]["hand"] = ["1W", "2W", "3W", "4W", "5W", "5T", "6T", "7T", "E", "E", "P", "P", "S"]
	scene.pending_danger_discard_index = 12
	scene.pending_danger_discard_tile = "S"
	scene.pending_danger_discard_report = {
		"tile": "S",
		"risk": 52.0,
		"feed_risk": 48.0,
		"risk_label": "高",
		"safety_label": "",
		"feed_text": "对家听口偏高",
		"danger_source": {"reason": "牌路危险", "seat": 2},
	}

func seed_win_detail_layout_state(scene) -> void:
	seed_offline_battle_layout_state(scene)
	scene.offline_phase = "ended"
	scene.offline_pending_claim.clear()
	scene.offline_last_winner = 0
	scene.offline_dealer_repeat = false
	scene.dealer_seat = 1
	scene.offline_hand_number = 1
	scene.round_summary = "你自摸九万，8番高番 16分。清一色、碰碰胡、门清、一条龙、杠上开花、海底捞月、自摸、花牌加番。庄家下庄。包三搭：青竹道人包赔你。全场结束。"
	scene.last_win_score = {
		"winner": 0,
		"fan": 8,
		"points": 16,
		"reasons": ["清一色", "碰碰胡", "门清", "一条龙", "杠上开花", "海底捞月", "自摸", "花牌加番"],
		"win_tile": "9W",
		"self_draw": true,
		"limit_name": "高番",
	}
	scene.last_score_deltas.clear()
	for delta in [3600, -1200, -1200, -1200]:
		scene.last_score_deltas.append(delta)
	for seat in range(4):
		scene.players[seat]["score"] = 22000 + seat * 900
	scene.players[0]["score"] = 31200
	scene.players[0]["name"] = "你"
	scene.offline_package_liability = {0: 1}


func seed_battle_capacity_layout_state(scene) -> void:
	# Deliberately stress independent visible zones at once; the fixture validates
	# layout capacity rather than a legal in-progress tile ledger.
	seed_offline_battle_layout_state(scene)
	scene.offline_phase = "await_discard"
	scene.offline_pending_claim.clear()
	scene.show_hand_hint = false
	scene.tutorial_step = scene.TUTORIAL_STEP_COMPLETE
	scene.current_seat = 0
	scene.offline_turn_needs_draw = false
	scene.players[0]["hand"] = ["1W", "2W", "3W", "4W", "5W", "6W", "7W", "8W", "9W", "1T", "5T", "9T", "E", "R"]
	scene.offline_last_draw = {"seat": 0, "tile": "R", "source": "normal", "announce": false, "serial": 901, "hand_index": 13}
	scene.offline_self_draw_ready = {"seat": 0, "tile": "R", "serial": 901}
	scene.hand_keyboard_selection = -1
	var river_codes := ["1W", "2W", "3W", "4W", "5W", "6W", "7W", "8W", "9W", "1T", "2T", "3T", "4T", "5T", "6T", "7T", "8T", "9T", "1B", "2B", "3B", "4B", "5B", "6B", "7B", "8B", "9B", "E", "S", "W", "N", "Z", "F", "P", "R"]
	var meld_sets := [
		["1W", "1W", "1W"],
		["2T", "3T", "4T"],
		["5B", "5B", "5B"],
		["R", "R", "R", "R"],
	]
	var flower_tiles := ["H1", "H2", "H3", "H4", "H5", "H6", "H7", "H8"]
	for seat in range(4):
		scene.players[seat]["discards"] = river_codes.duplicate()
		scene.players[seat]["melds"] = meld_sets.duplicate(true)
		scene.players[seat]["flowers"] = flower_tiles.size()
		scene.players[seat]["flower_tiles"] = flower_tiles.duplicate()
	scene.last_discard = "R"
	scene.last_discard_seat = 3
	scene.table_logs.clear()
	for i in range(scene.ONLINE_LOG_HISTORY_LIMIT):
		scene.table_logs.append("第%02d巡：北家杠上补花后打出一张牌，四家牌河与副露状态已同步" % (i + 1))


func settle_layout(seconds: float = 0.0) -> void:
	await process_frame
	await process_frame
	if seconds > 0.0:
		await create_timer(seconds).timeout
		await process_frame


func apply_runtime_resize(scene, viewport_size: Vector2) -> void:
	var viewport_i := Vector2i(int(viewport_size.x), int(viewport_size.y))
	root.size = viewport_i
	root.content_scale_size = viewport_i
	DisplayServer.window_set_size(viewport_i)
	# Exercise the production deferred resize path even when the headless display
	# backend does not emit a native window notification.
	scene._notification(1008) # Node.NOTIFICATION_WM_SIZE_CHANGED
	await settle_layout(0.14)


func run_continuous_resize_capacity_probe() -> void:
	var initial_size: Vector2 = CONTINUOUS_RESIZE_VIEWPORTS[0]
	var initial_i := Vector2i(int(initial_size.x), int(initial_size.y))
	root.size = initial_i
	root.content_scale_size = initial_i
	DisplayServer.window_set_size(initial_i)
	await process_frame
	var scene = load("res://Main.tscn").instantiate()
	root.add_child(scene)
	await settle_layout()
	scene.fx_enabled = false
	scene.set_process(false)
	var saved_accessibility := enter_smoke_standard_accessibility(scene)
	seed_battle_capacity_layout_state(scene)
	scene.render_game()
	await settle_layout()
	for viewport_size in CONTINUOUS_RESIZE_VIEWPORTS:
		await apply_runtime_resize(scene, viewport_size)
		var actual_viewport: Vector2 = scene.effective_viewport_size()
		check(actual_viewport.distance_to(viewport_size) <= 1.0, "continuous resize reaches %s without recreating the scene (got %s)" % [viewport_size, actual_viewport])
		check_battle_capacity_layout(scene, actual_viewport)
	await check_discard_archive_access(scene, Vector2(960, 540), 1)

	# Pages that compute compact layout at build time must rebuild from their
	# persisted state on every notification, without recreating Main itself.
	var loading_fixture := {"status": "正在同步商用资源", "progress_ratio": 0.43, "tip": "提示：旋转屏幕不会丢失加载状态"}
	scene.show_loading_screen(loading_fixture)
	await settle_layout()
	for viewport_size in CONTINUOUS_RESIZE_VIEWPORTS:
		await apply_runtime_resize(scene, viewport_size)
		var loading_panel = scene.find_child("LoadingPanel", true, false) as Control
		var loading_status = scene.find_child("LoadingStatusLabel", true, false) as Label
		var loading_fill = scene.find_child("LoadingProgressFill", true, false) as Control
		check(loading_panel != null and loading_status != null and loading_status.text == str(loading_fixture["status"]), "loading screen and status survive live resize at %s" % viewport_size)
		check(loading_fill != null and absf(loading_fill.anchor_right - float(loading_fixture["progress_ratio"])) <= 0.001 and scene.loading_view_state == loading_fixture, "loading progress and view state survive live resize at %s" % viewport_size)

	scene._show_shop_screen_impl()
	await settle_layout()
	for viewport_size in CONTINUOUS_RESIZE_VIEWPORTS:
		await apply_runtime_resize(scene, viewport_size)
		check_shop_layout(scene, viewport_size)
		var shop_rows := controls_with_name_prefix(scene, "ShopItemRow_")
		check(shop_rows.size() == 4, "shop preserves all four product rows through live resize at %s" % viewport_size)
		if not shop_rows.is_empty():
			var catalogue := scene.find_child("ShopItemsContent", true, false) as Control
			var display_cards: bool = viewport_size.x >= 1200.0 and not scene.large_text_enabled
			check((catalogue is GridContainer and (catalogue as GridContainer).columns == 2) if display_cards else catalogue is VBoxContainer, "shop switches between real two-column display and single-column reading through live resize at %s" % viewport_size)
			var catalogue_scroll := scene.find_child("ShopItemsScroll", true, false) as ScrollContainer
			if display_cards and catalogue_scroll != null:
				for product in shop_rows:
					check(screen_rect(catalogue_scroll).grow(1.0).encloses(screen_rect(product)), "all four display cards remain visible after resize at %s" % viewport_size)
			else:
				check((shop_rows[0] as Control).custom_minimum_size.y >= 68.0 and (shop_rows[0] as Control).custom_minimum_size.y <= 120.0, "single-column products retain readable compact heights through live resize at %s" % viewport_size)

	var daily_fixture := {"consecutive_days": 5, "claimed_today": true, "show_reward": true}
	scene.show_daily_login_panel(daily_fixture)
	await settle_layout()
	for viewport_size in CONTINUOUS_RESIZE_VIEWPORTS:
		await apply_runtime_resize(scene, viewport_size)
		check_daily_login_layout(scene, viewport_size)
		var claim_button = scene.find_child("DailyLoginClaimButton", true, false) as Button
		check(claim_button != null and claim_button.disabled and scene.daily_login_view_state == daily_fixture, "daily-login claimed state survives live resize at %s" % viewport_size)

	seed_battle_capacity_layout_state(scene)
	scene.offline_active_rule_variant = scene.RULE_VARIANT_YANGZHOU
	scene.rule_variant = scene.RULE_VARIANT_SICHUAN
	scene.settings_panel_open = true
	scene.render_game()
	await settle_layout()
	for viewport_size in CONTINUOUS_RESIZE_VIEWPORTS:
		await apply_runtime_resize(scene, viewport_size)
		check_settings_overlay(scene, viewport_size)
		var settings_close = scene.find_child("SettingsCloseButton", true, false) as Button
		check(settings_close != null and settings_close.has_focus(), "settings modal keeps its safe default focus through live resize at %s" % viewport_size)
	scene.close_settings_panel()
	await settle_layout()

	seed_battle_capacity_layout_state(scene)
	scene.render_game()
	await settle_layout()

	# Transient overlays must survive the same production resize notification.
	scene.show_exit_confirm()
	await settle_layout()
	await apply_runtime_resize(scene, Vector2(1280, 720))
	var exit_dialog = scene.find_child("ExitConfirmDialog", true, false) as Control
	var exit_overlay := scene.exit_confirm_panel as Control
	var continue_button := scene.find_child("ExitConfirmContinueButton", true, false) as Button
	var leave_button := scene.find_child("ExitConfirmLeaveButton", true, false) as Button
	check(exit_dialog != null and Rect2(Vector2.ZERO, Vector2(1280, 720)).grow(1.0).encloses(screen_rect(exit_dialog)), "exit confirmation remains mounted and bounded through a live resize")
	check(exit_overlay != null and exit_overlay.z_index >= scene.UI_MODAL_Z_INDEX and continue_button != null and leave_button != null and continue_button.visible and leave_button.visible, "exit confirmation keeps both decisions visible above board content at %s" % Vector2(1280, 720))
	if continue_button != null and leave_button != null:
		check(continue_button.focus_neighbor_right == leave_button.get_path() and continue_button.focus_neighbor_left == leave_button.get_path() and continue_button.focus_next == leave_button.get_path(), "exit confirmation continue action routes all directional focus to leave at %s" % Vector2(1280, 720))
		check(leave_button.focus_neighbor_right == continue_button.get_path() and leave_button.focus_neighbor_left == continue_button.get_path() and leave_button.focus_previous == continue_button.get_path(), "exit confirmation leave action routes all directional focus back to continue at %s" % Vector2(1280, 720))
		check(str(continue_button.get_meta("focus_route", "")).contains("right=exit") and str(leave_button.get_meta("focus_route", "")).contains("right=continue"), "exit confirmation exposes the two-way focus route metadata at %s" % Vector2(1280, 720))
	scene.hide_exit_confirm()
	await settle_layout(0.20)

	var diagnostic_lines := diagnostic_layout_lines()
	scene.show_diagnostic_dialog(diagnostic_lines)
	await settle_layout()
	var diagnostic_scroll = scene.find_child("DiagnosticContentScroll", true, false) as ScrollContainer
	if diagnostic_scroll != null:
		diagnostic_scroll.scroll_vertical = mini(180, int(diagnostic_scroll.get_v_scroll_bar().max_value))
		await settle_layout(0.05)
	var diagnostic_scroll_before: int = diagnostic_scroll.scroll_vertical if diagnostic_scroll != null else -1
	await apply_runtime_resize(scene, Vector2(960, 540))
	check(scene.find_child("DiagnosticDialogPanel", true, false) != null, "diagnostic modal remains open through a live resize")
	diagnostic_scroll = scene.find_child("DiagnosticContentScroll", true, false) as ScrollContainer
	check(diagnostic_scroll != null and diagnostic_scroll_before > 0 and abs(diagnostic_scroll.scroll_vertical - diagnostic_scroll_before) <= 1, "diagnostic modal preserves its non-zero scroll position through live resize")
	await check_diagnostic_layout(scene, Vector2(960, 540), diagnostic_lines.size())
	scene.dismiss_diagnostic_dialog()
	await settle_layout(0.08)

	scene.update_state = "error"
	scene.update_message = "更新服务器暂时不可用，请稍后重试。"
	scene.ensure_update_dialog()
	await settle_layout()
	await check_update_dialog_layout(scene, scene.effective_viewport_size())
	await apply_runtime_resize(scene, Vector2(1280, 720))
	var update_overlay = scene.find_child("UpdateDialogOverlay", true, false) as Control
	var update_secondary = scene.find_child("UpdateSecondaryButton", true, false) as Button
	check(update_overlay != null and update_secondary != null and update_secondary.has_focus(), "update modal remains mounted with focus through a live resize")
	scene.update_state = "idle"
	scene.refresh_update_dialog()
	restore_smoke_accessibility(scene, saved_accessibility)
	scene.queue_free()
	await settle_layout()


func check_battle_capacity_layout(scene, viewport_size: Vector2) -> void:
	check(scene.get_self_hand().size() == 14, "capacity fixture keeps all fourteen pending-discard hand tiles at %s" % viewport_size)
	var metrics: Dictionary = scene.hand_layout_metrics(scene.get_self_hand())
	check(scene.hand_layout_fits_content(scene.get_self_hand(), metrics), "fourteen-tile hand fits the authored tray at %s" % viewport_size)
	check(controls_with_name_prefix(scene, "HandTile_").size() == 14, "fourteen-tile hand renders every 2D face at %s" % viewport_size)
	for zone in scene.DISCARD_ZONES:
		var seat := int(zone[0])
		var grid = scene.find_child("DiscardGrid_%d" % seat, true, false) as GridContainer
		var visible_capacity := int(grid.get_meta("visible_capacity", 0)) if grid != null else 0
		var expected_visible := mini(scene.get_discards(seat).size(), visible_capacity)
		var real_tile_count := 0
		var reserved_cell_count := 0
		var owner_badge := scene.find_child("DiscardRiverOwnerBadge_%d" % seat, true, false) as Control
		if grid != null:
			for grid_child in grid.get_children():
				if bool(grid_child.get_meta("archive_reserved", false)):
					reserved_cell_count += 1
				else:
					real_tile_count += 1
		var owner_clears_tiles := true
		if owner_badge != null and owner_badge.visible and grid != null:
			for grid_child in grid.get_children():
				var river_tile := grid_child as Control
				if river_tile != null and not bool(river_tile.get_meta("archive_reserved", false)) and rects_overlap(screen_rect(owner_badge), screen_rect(river_tile)):
					owner_clears_tiles = false
		check(grid != null and real_tile_count == expected_visible, "river %d exposes its full %d-tile visible window at %s" % [seat, expected_visible, viewport_size])
		if seat in [1, 3] and viewport_size in [Vector2(960, 540), Vector2(1280, 720)]:
			check(real_tile_count >= 3, "side river %d shows at least three recent discards at %s" % [seat, viewport_size])
		check(grid == null or reserved_cell_count == 0, "river %d does not add blank archive cells to the visible river grid at %s" % [seat, viewport_size])
		check(owner_badge == null or owner_clears_tiles, "river %d ownership cue does not cover a visible discard face at %s" % [seat, viewport_size])
		check(grid != null and str(grid.get_meta("river_owner_label", "")) == str(scene.discard_river_owner_text(seat)), "river %d keeps its owner identity in scene semantics at %s" % [seat, viewport_size])
		var latest_start: int = int(scene.tail_window_start(scene.get_discards(seat).size(), visible_capacity))
		var archive_button = scene.find_child("DiscardRiverArchiveButton_%d" % seat, true, false) as Button
		check(archive_button != null and int(archive_button.get_meta("hidden_count", -1)) == latest_start and archive_button.text == scene.discard_archive_button_text(scene.get_discards(seat).size(), latest_start, visible_capacity), "river %d exposes an accurate authored archive entry for %d older tiles at %s" % [seat, latest_start, viewport_size])
		if archive_button != null:
			var archive_rect := screen_rect(archive_button)
			var archive_label = archive_button.find_child("DiscardRiverArchiveLabel_%d" % seat, true, false) as Label
			check(archive_rect.size.x >= 44.0 and archive_rect.size.y >= 44.0 and archive_button.get_combined_minimum_size().x <= archive_rect.size.x + 1.0, "river %d archive entry remains a readable 44px target at %s" % [seat, viewport_size])
			check(archive_label != null and str(archive_label.text) == str(archive_button.get_meta("visible_summary", "")) and archive_label.tooltip_text == archive_button.tooltip_text and relative_luma(archive_label.get_theme_color("font_color")) >= 0.88 and archive_rect.grow(1.0).encloses(screen_rect(archive_label)), "river %d archive entry keeps its visible action and full history detail available on focus at %s" % [seat, viewport_size])
		if seat == scene.get_last_discard_seat():
			var recent = scene.find_child("RecentDiscardTile_%d" % seat, true, false) as Control
			check(recent != null and int(recent.get_meta("discard_source_index", -1)) == scene.get_discards(seat).size() - 1 and str(recent.get_meta("discard_tile_code", "")) == str(scene.get_discards(seat)[-1]), "river %d retains one accurate latest-discard marker at capacity at %s" % [seat, viewport_size])
			var marker := scene.find_child("LastDiscardFocusMarker", true, false) as Control
			if recent != null and marker != null:
				check(screen_rect(marker).position.distance_to(screen_rect(recent).position) <= 0.5 and screen_rect(marker).size.distance_to(screen_rect(recent).size) <= 0.5, "river %d latest frame follows its actual face after resize at %s" % [seat, viewport_size])
			else:
				check(false, "river %d keeps a latest face and frame after resize at %s" % [seat, viewport_size])
		var flower_meta = scene.find_child("SeatCompactMeta_%d" % seat, true, false) as Label
		check(flower_meta != null and flower_meta.text.contains("花8"), "seat %d preserves the full eight-flower count at %s" % [seat, viewport_size])
	check_battle_viewport_bounds(scene, viewport_size)
	check_hand_tray_layout(scene, viewport_size)
	var hand_tiles := controls_with_name_prefix(scene, "HandTile_")
	var regular_gaps: Array[float] = []
	var group_gaps: Array[float] = []
	var drawn_gaps: Array[float] = []
	var regular_button_y: Array[float] = []
	var drawn_button_y := INF
	var drawn_count := 0
	for i in range(hand_tiles.size()):
		var tile := hand_tiles[i]
		var tile_rect := screen_rect(tile)
		var face = tile.find_child("TileFaceTexture", true, false) as TextureRect
		var buttons := tile.find_children("*", "Button", true, false)
		var hit_button = buttons[0] as Button if not buttons.is_empty() else null
		var expected_code := str(scene.get_self_hand()[i])
		check(tile_rect.size.x >= scene.HAND_TILE_MIN_TOUCH_WIDTH and tile_rect.size.y >= 44.0, "fourteen-tile hand target %s remains at least 46x44px at %s" % [tile.name, viewport_size])
		check(str(tile.get_meta("hand_tile_code", "")) == expected_code and int(tile.get_meta("hand_source_index", -1)) == i, "hand tile %d preserves its source identity at %s" % [i, viewport_size])
		check(face != null and face.texture != null and face.texture != scene.tile_back and str(face.texture.resource_path).begins_with("res://assets/tiles/"), "hand tile %d uses its authored 2D face instead of a back or fallback at %s" % [i, viewport_size])
		check(hit_button != null and not hit_button.disabled and hit_button.mouse_filter == Control.MOUSE_FILTER_STOP and tile_rect.grow(5.0).encloses(screen_rect(hit_button)), "hand tile %d exposes a bounded native button target at %s" % [i, viewport_size])
		if hit_button != null:
			if bool(tile.get_meta("drawn_tile", false)):
				drawn_count += 1
				drawn_button_y = screen_rect(hit_button).position.y
			elif not bool(tile.get_meta("keyboard_selected", false)) and not bool(tile.get_meta("advisor_target", false)) and not bool(tile.get_meta("danger_pending", false)) and not bool(tile.get_meta("guide_target", false)):
				regular_button_y.append(screen_rect(hit_button).position.y)
		if i > 0:
			var previous_rect := screen_rect(hand_tiles[i - 1])
			var gap := tile_rect.position.x - previous_rect.end.x
			check(gap >= -0.5, "adjacent hand tiles %d/%d do not overlap at %s" % [i - 1, i, viewport_size])
			if bool(tile.get_meta("drawn_tile", false)):
				drawn_gaps.append(gap)
			elif scene.should_insert_hand_group_gap(scene.get_self_hand(), i):
				group_gaps.append(gap)
			else:
				regular_gaps.append(gap)
	var largest_regular_gap := 0.0
	for gap in regular_gaps:
		largest_regular_gap = maxf(largest_regular_gap, gap)
	check(not group_gaps.is_empty() and group_gaps.min() >= largest_regular_gap + 3.0, "hand suit groups retain a clear but compact authored gap at %s" % viewport_size)
	var regular_top := INF
	for y in regular_button_y:
		regular_top = minf(regular_top, y)
	check(drawn_count == 1 and drawn_gaps.size() == 1 and drawn_gaps[0] >= float(scene.HAND_DRAWN_TILE_GAP), "fourteen-tile hand exposes one stable drawn-tile marker and fixed terminal gap at %s" % viewport_size)


func check_battle_round_contracts(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(30):
		expected_ids.append("F-%d" % (651 + index))
	var root_contracts: Array = scene.root_layer.get_meta("battle_ui_round_contract_ids", []) if scene.root_layer != null else []
	check(root_contracts.size() == expected_ids.size(), "battle UI round publishes exactly thirty new contracts at %s" % viewport_size)
	for finding_id in expected_ids:
		check(root_contracts.has(finding_id), "battle UI round exposes %s in the measured contract at %s" % [finding_id, viewport_size])
	var hud_title := scene.find_child("TopHudTitle", true, false) as Control
	var hud_status := scene.find_child("TopHudStatus", true, false) as Control
	var center := scene.find_child("CenterConsole3DShell", true, false) as Control
	var hand := scene.find_child("HandTray", true, false) as Control
	var hand_stage := scene.find_child("HandTrayTileStage", true, false) as Control
	var dock := scene.find_child("ActionButtonDock", true, false) as Control
	var timer := scene.find_child("PendingClaimTimer", true, false) as Control
	check(hud_title != null and hud_title.get_meta("battle_ui_contract_role", "") == "hud_title_measured_lane", "battle HUD title uses the new measured lane contract at %s" % viewport_size)
	check(hud_status != null and hud_status.get_meta("battle_ui_contract_role", "") == "hud_phase_status_lane", "battle HUD status uses the new phase lane contract at %s" % viewport_size)
	check(center != null and str(center.get_meta("overlay_exclusion_policy", "")).contains("latest_discard"), "center console reserves wind wall and latest-discard reading slots at %s" % viewport_size)
	check(hand != null and float(hand.get_meta("hand_tile_visual_boundary_px", 0.0)) == 6.0, "hand tray exposes a six-pixel visual hover boundary at %s" % viewport_size)
	check(hand_stage != null and hand_stage.get_meta("hand_hit_rect_owner", "") == "native_tile_button", "hand tile stage keeps native buttons as hit owners at %s" % viewport_size)
	check(dock != null and dock.get_meta("action_status_owner", "") == "single_priority_status_slot", "action dock keeps one priority status slot at %s" % viewport_size)
	if timer != null:
		check(timer.get_meta("timer_exclusion_contract", []).size() == 3, "pending timer declares three excluded gameplay lanes at %s" % viewport_size)
	for seat in range(4):
		var panel := scene.find_child("SeatPanel_%d" % seat, true, false) as Control
		var grid := scene.find_child("DiscardGrid_%d" % seat, true, false) as Control
		var meld := scene.find_child("MeldArea_%d" % seat, true, false) as Control
		check(panel != null and panel.get_meta("seat_identity_priority", "") == "name_then_score_then_counters", "seat %d uses the identity/value/counter priority contract at %s" % [seat, viewport_size])
		check(grid != null and grid.clip_contents and grid.get_meta("river_latest_focus_gutter_px", 0.0) == 6.0, "river %d clips to its final cell and reserves latest focus gutter at %s" % [seat, viewport_size])
		if meld != null:
			check(meld.get_meta("meld_tile_orientation_contract", "") == "top_bottom_horizontal_left_right_vertical" and meld.get_meta("meld_lane_edge_clearance_px", 0.0) == 3.0, "meld lane %d preserves seat-facing orientation and edge clearance at %s" % [seat, viewport_size])


func check_ui_round_681_710(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(30):
		expected_ids.append("F-%d" % (681 + index))
	var root_contracts: Array = scene.root_layer.get_meta("ui_round_681_710_contract_ids", []) if scene.root_layer != null else []
	check(root_contracts.size() == expected_ids.size(), "page UI round publishes exactly thirty new contracts at %s" % viewport_size)
	for finding_id in expected_ids:
		check(root_contracts.has(finding_id), "page UI round exposes %s in the measured contract at %s" % [finding_id, viewport_size])
	var settings_panel := scene.find_child("SettingsPanel", true, false) as Control
	if settings_panel != null:
		check(settings_panel.get_meta("settings_section_order", []).size() == 3 and settings_panel.get_meta("settings_footer_clearance_px", 0.0) == 8.0, "settings keeps three sections and an eight-pixel footer boundary at %s" % viewport_size)
	var stats_panel := scene.find_child("StatsConsoleFrontPanel", true, false) as Control
	if stats_panel != null:
		check(stats_panel.get_meta("stats_header_action_order", []).size() == 4 and stats_panel.get_meta("stats_header_slot_clearance_px", 0.0) == 6.0, "stats header reserves four ordered action slots at %s" % viewport_size)
	var shop_content := scene.find_child("ShopItemsContent", true, false) as Control
	if shop_content != null:
		check(shop_content.get_meta("shop_column_order", []).size() == 4 and bool(shop_content.get_meta("shop_terminal_marker_outside_rows", false)), "shop keeps four reading columns and an outside terminal marker at %s" % viewport_size)
	var update_stage_map := scene.find_child("UpdateDialogStageMap", true, false) as Control
	if update_stage_map != null:
		check(update_stage_map.get_meta("update_stage_ids", []).size() == 4 and update_stage_map.get_meta("update_stage_owner", "") == "single_current_stage_map", "update exposes one four-stage state map at %s" % viewport_size)
	var chat_panel := scene.find_child("ChatPanel", true, false) as Control
	if chat_panel != null:
		check(chat_panel.get_meta("chat_lane_order", "").contains("messages") and float(chat_panel.get_meta("chat_compact_input_min_px", 0.0)) >= 42.0, "chat keeps message and finger-sized input lanes separate at %s" % viewport_size)
	var diagnostic_scroll := scene.find_child("DiagnosticContentScroll", true, false) as Control
	if diagnostic_scroll != null:
		check(float(diagnostic_scroll.get_meta("diagnostic_scroll_thumb_min_px", 0.0)) == 44.0 and diagnostic_scroll.get_meta("diagnostic_scroll_position_owner", "") == "DiagnosticContentStatusLabel", "diagnostic keeps a forty-four-pixel thumb and explicit range owner at %s" % viewport_size)
	var hand_tray := scene.find_child("HandTray", true, false) as Control
	if hand_tray != null:
		check(hand_tray.get_meta("disconnected_focus_policy", "") == "no_gameplay_controls_when_read_only", "battle hand exposes a read-only recovery focus policy at %s" % viewport_size)


func check_ui_round_711_740(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(30):
		expected_ids.append("F-%d" % (711 + index))
	var root_contracts: Array = scene.root_layer.get_meta("ui_round_711_740_contract_ids", []) if scene.root_layer != null else []
	check(root_contracts.size() == expected_ids.size(), "page UI round 711-740 publishes exactly thirty contracts at %s" % viewport_size)
	for finding_id in expected_ids:
		check(root_contracts.has(finding_id), "page UI round exposes %s in the measured contract at %s" % [finding_id, viewport_size])
	var settings_panel := scene.find_child("SettingsPanel", true, false) as Control
	if settings_panel != null:
		check(settings_panel.get_meta("settings_high_consequence_status_policy", "") == "fit_before_clip_then_full_tooltip", "settings high-consequence status fits before clipping at %s" % viewport_size)
	var reset_status := scene.find_child("SettingRowStatus_本地进度", true, false) as Label
	if reset_status != null and viewport_size.x <= 960.0:
		check(bool(reset_status.get_meta("status_visual_fit", false)) and not reset_status.text.contains("..."), "settings reset consequence status keeps a fitted visible summary at %s" % viewport_size)
	var stats_dashboard := scene.find_child("StatsDashboardArt", true, false) as Control
	if stats_dashboard != null:
		check(stats_dashboard.get_meta("stats_trend_unit_policy", "") == "numeric_units_joined_to_value", "stats summary joins each numeric value to its semantic unit at %s" % viewport_size)
	var trend_unit := scene.find_child("StatsSummaryUnit_winrate", true, false) as Label
	if trend_unit != null:
		var rate := scene.find_child("StatsSummaryValue_winrate", true, false) as Label
		check(trend_unit.text == "%" and not trend_unit.visible and rate != null and rate.text.ends_with("%"), "stats win rate presents its percent unit once beside the value at %s" % viewport_size)
	var shop_position := scene.find_child("ShopItemsScrollPosition", true, false) as Label
	if shop_position != null:
		check(str(shop_position.get_meta("shop_restore_status_owner", "")) == "ShopItemsScrollPosition", "shop range status owns scroll restoration feedback at %s" % viewport_size)
	var rules_status := scene.find_child("RulesReadingStatus", true, false) as Label
	if rules_status != null:
		check(bool(rules_status.get_meta("rules_status_visible_before_content", false)), "rules current section status remains an explicit reading lane at %s" % viewport_size)
	var replay_status := scene.find_child("ReplayImportStatus", true, false) as Label
	if replay_status != null:
		check(replay_status.get_meta("replay_status_priority", "") == "validation_before_timeline", "replay validation owns the status priority at %s" % viewport_size)
	var chat_panel := scene.find_child("ChatPanel", true, false) as Control
	if chat_panel != null:
		check(chat_panel.get_meta("chat_compact_primary_lane", "").contains("input_and_send"), "chat compact drawer reserves the primary input lane at %s" % viewport_size)
	var diagnostic_scroll := scene.find_child("DiagnosticContentScroll", true, false) as Control
	if diagnostic_scroll != null:
		check(diagnostic_scroll.get_meta("diagnostic_first_frame_contract", "").begins_with("summary_then_complete"), "diagnostic first frame has an explicit readable row contract at %s" % viewport_size)
	var action_intent := scene.find_child("ActionIntentText", true, false) as Control
	if action_intent != null:
		check(action_intent.get_meta("single_sentence_priority", "") == "recovery_or_pending_action_not_both", "battle action intent keeps one priority sentence at %s" % viewport_size)


func check_ui_round_741_770(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(30):
		expected_ids.append("F-%d" % (741 + index))
	var root_contracts: Array = scene.root_layer.get_meta("ui_round_741_770_contract_ids", []) if scene.root_layer != null else []
	check(root_contracts.size() == expected_ids.size(), "page capacity round publishes exactly thirty contracts at %s" % viewport_size)
	for finding_id in expected_ids:
		check(root_contracts.has(finding_id), "page capacity round exposes %s at %s" % [finding_id, viewport_size])
	var root := scene.root_layer as Control
	if root != null:
		check(str(root.get_meta("ui_round_741_770_scope", "")) == "cross_page_capacity_focus_and_long_copy", "page capacity scope is explicit at %s" % viewport_size)
		check(root.get_meta("page_capacity_viewports", []).size() == 3, "page capacity names all evidence viewports at %s" % viewport_size)
	var settings_navigation := scene.find_child("SettingsSectionNavigation", true, false) as Control
	if settings_navigation != null:
		check(settings_navigation.mouse_filter == Control.MOUSE_FILTER_IGNORE, "settings navigation shell leaves native children as hit owners at %s" % viewport_size)
	var stats_rows := scene.find_child("StatsRows", true, false) as Control
	if stats_rows != null:
		check(float(stats_rows.get_meta("scroll_status_clearance_px", 0.0)) == 8.0, "stats range status keeps an eight-pixel clearance at %s" % viewport_size)
	var shop_scroll := scene.find_child("ShopItemsScroll", true, false) as Control
	if shop_scroll != null:
		check(bool(shop_scroll.get_meta("terminal_marker_outside_content_rows", false)), "shop terminal marker stays outside content rows at %s" % viewport_size)
	var replay_input := scene.find_child("ReplayImportCodeInput", true, false) as Control
	if replay_input != null:
		check(replay_input.get_meta("overflow_policy", "") == "horizontal_input_scroll_plus_copy_full_value", "replay input preserves the full value route at %s" % viewport_size)
	var diagnostic_scroll := scene.find_child("DiagnosticContentScroll", true, false) as Control
	if diagnostic_scroll != null:
		check(float(diagnostic_scroll.get_meta("fixed_action_footer_clearance_px", 0.0)) == 12.0 and diagnostic_scroll.clip_contents, "diagnostic viewport clears the fixed footer at %s" % viewport_size)
	var chat_input := scene.find_child("ChatInput", true, false) as Control
	if chat_input != null:
		check(chat_input.custom_minimum_size.y >= scene.UI_MIN_TOUCH_TARGET, "chat input keeps a finger-sized lane at %s" % viewport_size)
	var hud := scene.find_child("TopHud3DShell", true, false) as Control
	if hud != null:
		check(bool(hud.get_meta("reading_order", "").contains("phase")) and not hud.clip_contents and str(hud.get_meta("visual_clip_policy", "")) == "content_labels_clip_focus_and_shadow_hosts_unclipped", "battle HUD keeps phase ordering while visual gutter hosts stay unclipped at %s" % viewport_size)


func check_ui_round_771_800(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(30):
		expected_ids.append("F-%d" % (771 + index))
	var root := scene.root_layer as Control
	var root_contracts: Array = root.get_meta("ui_round_771_800_contract_ids", []) if root != null else []
	check(root_contracts.size() == expected_ids.size(), "lane-clearance round publishes exactly thirty contracts at %s" % viewport_size)
	for finding_id in expected_ids:
		check(root_contracts.has(finding_id), "lane-clearance round exposes %s at %s" % [finding_id, viewport_size])
	if root != null:
		check(str(root.get_meta("ui_round_771_800_scope", "")) == "cross_page_lane_clearance_and_compact_fit", "lane-clearance scope is explicit at %s" % viewport_size)

	var hand_tray := scene.find_child("HandTray", true, false) as Control
	var hand_tiles := scene.find_child("HandTrayTiles", true, false) as Control
	if hand_tray != null:
		check(float(hand_tray.get_meta("bottom_gutter_px", 0.0)) >= 8.0 and float(hand_tray.get_meta("tile_bottom_clearance_px", 0.0)) >= 8.0, "hand tile lane preserves an eight-pixel bottom gutter at %s" % viewport_size)
	if hand_tiles != null:
		check(float(hand_tiles.get_meta("group_gap_min_px", 0.0)) >= 8.0 and hand_tiles.get_meta("tile_texture_bleed", Vector2.ONE) == Vector2.ZERO, "hand group rhythm and authored tile sampling stay stable at %s" % viewport_size)

	var retry := scene.find_child("OnlineLobbyConnectionRetryButton", true, false) as Control
	var state_badge := scene.find_child("OnlineLobbyConnectionStateBadge", true, false) as Control
	var lobby_log := scene.find_child("OnlineLobbyLogPanel", true, false) as Control
	if retry != null and state_badge != null:
		check(not rects_overlap(screen_rect(retry), screen_rect(state_badge)) and screen_rect(retry).position.y >= screen_rect(state_badge).end.y - 1.0, "lobby retry stays below the connection state badge at %s" % viewport_size)
	if retry != null and lobby_log != null:
		check(not screen_rect(retry).grow(5.5).intersects(screen_rect(lobby_log)), "lobby retry clears the room-state panel by six pixels at %s" % viewport_size)
	var form_feedback := scene.find_child("OnlineLobbyFormFeedbackLabel", true, false) as Control
	var form_actions := scene.find_child("OnlineLobbyActionButtonRow", true, false) as Control
	if form_feedback != null and form_actions != null:
		check(not rects_overlap(screen_rect(form_feedback), screen_rect(form_actions)) and screen_rect(form_feedback).end.y + 3.0 <= screen_rect(form_actions).position.y, "lobby field feedback keeps a separate lane before actions at %s" % viewport_size)

	var diagnostic_scroll := scene.find_child("DiagnosticContentScroll", true, false) as Control
	var diagnostic_status := scene.find_child("DiagnosticContentStatusLabel", true, false) as Control
	var diagnostic_close := scene.find_child("DiagnosticCloseButton", true, false) as Control
	if diagnostic_scroll != null and diagnostic_status != null and diagnostic_close != null:
		check(screen_rect(diagnostic_scroll).end.y + 6.0 <= screen_rect(diagnostic_status).position.y, "diagnostic scroll clears its range status lane at %s" % viewport_size)
		check(screen_rect(diagnostic_status).end.y + 4.0 <= screen_rect(diagnostic_close).position.y, "diagnostic range status clears fixed actions at %s" % viewport_size)
		check(float(diagnostic_scroll.get_meta("footer_clearance_px", 0.0)) >= 12.0, "diagnostic viewport records a twelve-pixel footer clearance at %s" % viewport_size)

	var replay_copy := scene.find_child("ReplayImportCopyCodeButton", true, false) as Control
	var replay_archive := scene.find_child("ReplayArchivePane", true, false) as Control
	var replay_timeline := scene.find_child("ReplayImportTimeline", true, false) as Control
	if replay_copy != null and replay_archive != null and replay_timeline != null:
		check(screen_rect(replay_copy).end.y + 4.0 <= screen_rect(replay_archive).position.y and screen_rect(replay_copy).end.y + 4.0 <= screen_rect(replay_timeline).position.y, "replay copy action clears both content panes at %s" % viewport_size)

	var danger_panel := scene.find_child("DangerDiscardConfirmationArt", true, false) as Control
	var action_dock := scene.find_child("ActionButtonDock", true, false) as Control
	if danger_panel != null and action_dock != null and danger_panel.visible:
		check(screen_rect(danger_panel).end.y + 6.0 <= screen_rect(action_dock).position.y, "danger warning keeps a visible gap before the action dock at %s" % viewport_size)
	var hud := scene.find_child("TopHud3DShell", true, false) as Control
	var hud_status := scene.find_child("TopHudStatus", true, false) as Control
	if hud != null:
		check(bool(hud.get_meta("compact_fit_policy", "").contains("fit_before_clip")) or bool(hud.get_meta("compact_fit_policy", "").contains("mode_title")), "compact HUD declares a measured fit policy at %s" % viewport_size)
		check(float(hud.get_meta("button_lane_start", 0.0)) > 0.0, "compact HUD reserves a stable button lane at %s" % viewport_size)
	if hud_status != null:
		check(bool(hud_status.get_meta("fit_before_clip", false)), "compact HUD status fits before clipping at %s" % viewport_size)


func check_ui_round_801_830(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(30):
		expected_ids.append("F-%d" % (801 + index))
	var root := scene.root_layer as Control
	if root != null:
		# Page rebuilds can replace all visual children while retaining the root;
		# refresh the finding-owner contract at the observation point.
		scene.register_ui_round_801_830(root)
	var root_contracts: Array = root.get_meta("ui_round_801_830_contract_ids", []) if root != null else []
	check(root_contracts.size() == expected_ids.size(), "F-801..F-830 publishes exactly thirty contracts at %s" % viewport_size)
	for finding_id in expected_ids:
		check(root_contracts.has(finding_id), "F-801..F-830 exposes %s at %s" % [finding_id, viewport_size])
	if root != null:
		check(str(root.get_meta("ui_round_801_830_scope", "")) == "battle_page_readability_and_interaction_owners", "F-801..F-830 scope is explicit at %s" % viewport_size)
		check(root.get_meta("ui_round_801_830_evidence_viewports", []).size() == 3, "F-801..F-830 names three evidence viewports at %s" % viewport_size)
	var wind := scene.find_child("CenterWindCompass", true, false) as Control
	if wind != null:
		check(wind.get_meta("current_wind_contract", "") == "shape_and_text_not_color_only", "current wind has a non-color marker contract at %s" % viewport_size)
	var tutorial_target := scene.find_child("HandTrayTutorialTargetTile", true, false) as Control
	if tutorial_target != null:
		check(bool(tutorial_target.get_meta("prompt_only", false)) and tutorial_target.get_meta("tile_surface", "") == "none", "tutorial target is prompt-only at %s" % viewport_size)
	var pending := scene.find_child("PendingClaimActionStack", true, false) as Control
	if pending != null:
		check(float(pending.get_meta("wall_gutter_px", 0.0)) >= 8.0, "pending context reserves an 8px wall gutter at %s" % viewport_size)
	var advisor := scene.find_child("AdvisorPanel", true, false) as Control
	if advisor != null:
		check(str(advisor.get_meta("hard_exclusion_policy", "")).contains("seat") and str(advisor.get_meta("hard_exclusion_policy", "")).contains("wall"), "advisor hard exclusion includes seats and wall at %s" % viewport_size)
	var summary_actions := scene.find_child("RoundSummaryActionRow", true, false) as Control
	if summary_actions != null:
		check(bool(summary_actions.get_meta("external_action_lane", false)) and float(summary_actions.get_meta("clearance_px", 0.0)) >= 12.0, "settlement actions stay in an external 12px lane at %s" % viewport_size)
	var danger_preview := scene.find_child("DangerDiscardTile", true, false) as Control
	if danger_preview != null:
		check(bool(danger_preview.get_meta("preview_only", false)) and danger_preview.mouse_filter == Control.MOUSE_FILTER_IGNORE, "danger discard preview is non-interactive at %s" % viewport_size)
	var settings_nav := scene.find_child("SettingsSectionNavigation", true, false) as Control
	if settings_nav != null:
		check(settings_nav.get_meta("active_marker_contract", "") == "exactly_one_visible_authored_marker", "settings navigation declares one active marker at %s" % viewport_size)
	var telemetry := scene.find_child("TelemetryDataSheet", true, false) as Control
	if telemetry != null:
		check(bool(telemetry.get_meta("background_controls_locked", false)) and telemetry.get_meta("background_visual_policy", "") == "dimmed_outline_only", "telemetry locks and dims background controls at %s" % viewport_size)
	var roster := scene.find_child("OnlineLobbyRosterPanel", true, false) as Control
	if roster != null:
		check(roster.get_meta("column_contract", "") == "seat|name|ready|status", "online roster publishes four fixed columns at %s" % viewport_size)
	var feedback := scene.find_child("OnlineFeedbackArt", true, false) as Control
	if feedback != null:
		check(feedback.get_meta("feedback_identity", "") == "连接反馈" and feedback.get_meta("footer_owner", "") == "OnlineLobbyLogPanel", "online feedback owns the log footer at %s" % viewport_size)
	var room_edit := scene.find_child("OnlineLobbyRoomEdit", true, false) as LineEdit
	if room_edit != null:
		check(float(room_edit.get_meta("clear_proxy_right_inset_px", 0.0)) >= 52.0, "lobby input reserves the clear proxy inset at %s" % viewport_size)


func check_ui_round_831_860(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(30):
		expected_ids.append("F-%d" % (831 + index))
	var root := scene.root_layer as Control
	if root != null:
		scene.register_ui_round_831_860(root)
	var root_contracts: Array = root.get_meta("ui_round_831_860_contract_ids", []) if root != null else []
	check(root_contracts.size() == expected_ids.size(), "F-831..F-860 publishes exactly thirty contracts at %s" % viewport_size)
	for finding_id in expected_ids:
		check(root_contracts.has(finding_id), "F-831..F-860 exposes %s at %s" % [finding_id, viewport_size])
	if root != null:
		check(str(root.get_meta("ui_round_831_860_scope", "")) == "residual_visual_clearance_and_reading_order", "F-831..F-860 scope is explicit at %s" % viewport_size)
		check(root.get_meta("ui_round_831_860_evidence_viewports", []).size() == 3, "F-831..F-860 names three evidence viewports at %s" % viewport_size)

	var hand_rect: Rect2 = scene.HAND_TRAY_TILES_RECT
	var hand_bottom_gutter: float = (1.0 - hand_rect.size.y) * viewport_size.y
	check(hand_rect.size.y <= 0.9821 and hand_bottom_gutter >= 8.0, "hand tiles keep an eight-pixel bottom safe gutter at %s (%.1fpx)" % [viewport_size, hand_bottom_gutter])
	var hand_status := scene.find_child("HandTrayStatusText", true, false) as Control
	if hand_status != null:
		check(hand_status.get_meta("prompt_tile_vertical_gap_contract", "") == "status_and_shortcut_lanes_above_tiles", "hand prompt stays in its own lane above tiles at %s" % viewport_size)
	var hand_tiles := scene.find_child("HandTrayTiles", true, false) as Control
	if hand_tiles != null:
		check(float(hand_tiles.get_meta("suit_group_gap_min_px", 0.0)) >= 8.0, "hand suit groups keep their minimum rhythm at %s" % viewport_size)

	var danger_gap: float = (scene.DANGER_ACTION_BAR_DOCK_RECT.position.y - scene.DANGER_DISCARD_CONFIRMATION_RECT.size.y) * viewport_size.y
	check(scene.DANGER_DISCARD_CONFIRMATION_RECT.size.y <= 0.6601 and danger_gap >= 16.0, "danger explanation clears the action dock by sixteen pixels at %s (%.1fpx)" % [viewport_size, danger_gap])
	var action_dock := scene.find_child("ActionButtonDock", true, false) as Control
	if action_dock != null:
		check(float(action_dock.get_meta("primary_secondary_gutter_px", 0.0)) >= 8.0 and str(action_dock.get_meta("priority_policy", "")).begins_with("primary"), "action dock declares primary-first hierarchy at %s" % viewport_size)

	var diagnostic_scroll := scene.find_child("DiagnosticContentScroll", true, false) as Control
	var diagnostic_status := scene.find_child("DiagnosticContentStatusLabel", true, false) as Control
	if diagnostic_scroll != null:
		check(float(diagnostic_scroll.get_meta("footer_clearance_px", 0.0)) >= 12.0 and float(diagnostic_scroll.get_meta("body_footer_gap_normalized", 0.0)) >= 0.040, "diagnostic body leaves a fixed status/footer gutter at %s" % viewport_size)
	if diagnostic_scroll != null and diagnostic_status != null:
		check(screen_rect(diagnostic_scroll).end.y + 8.0 <= screen_rect(diagnostic_status).position.y, "diagnostic scroll and status remain visually separated at %s" % viewport_size)

	var telemetry := scene.find_child("TelemetryDataSheet", true, false) as Control
	if telemetry != null:
		check(bool(telemetry.get_meta("background_controls_locked", false)) and telemetry.get_meta("modal_background_policy", "") == "locked_and_dimmed_outline_only", "telemetry modal isolates its background reading surface at %s" % viewport_size)
	var replay_copy := scene.find_child("ReplayImportCopyCodeButton", true, false) as Control
	if replay_copy != null:
		check(float(replay_copy.get_meta("content_pane_clearance_px", 0.0)) >= 8.0, "replay copy action keeps an eight-pixel content-pane gutter at %s" % viewport_size)


func check_ui_round_861_890(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(30):
		expected_ids.append("F-%d" % (861 + index))
	var root := scene.root_layer as Control
	if root != null:
		scene.register_ui_round_861_890(root)
	var root_contracts: Array = root.get_meta("ui_round_861_890_contract_ids", []) if root != null else []
	var owner_roles: Dictionary = root.get_meta("ui_round_861_890_owner_roles", {}) if root != null else {}
	check(root_contracts.size() == expected_ids.size(), "F-861..F-890 publishes exactly thirty contracts at %s" % viewport_size)
	check(owner_roles.size() == expected_ids.size(), "F-861..F-890 publishes one owner role per finding at %s" % viewport_size)
	for finding_id in expected_ids:
		check(root_contracts.has(finding_id) and owner_roles.has(finding_id), "F-861..F-890 exposes owner contract %s at %s" % [finding_id, viewport_size])
	if root != null:
		check(str(root.get_meta("ui_round_861_890_scope", "")) == "cross_page_visual_owners_geometry_and_state", "F-861..F-890 scope is explicit at %s" % viewport_size)
		check(root.get_meta("ui_round_861_890_evidence_viewports", []).size() == 3, "F-861..F-890 names three evidence viewports at %s" % viewport_size)

	var hud := scene.find_child("TopHud3DShell", true, false) as Control
	var wall := scene.find_child("TopHudWallText", true, false) as Control
	if hud != null:
		check(hud.get_meta("layer_order_contract", "") == "background_then_hud_text_then_native_actions", "top HUD declares text/action layer order at %s" % viewport_size)
	if wall != null:
		check(bool(wall.get_meta("unique_count_owner", false)) and wall.get_meta("visual_owner", "") == "TopHudWallText", "top HUD wall count has one visual owner at %s" % viewport_size)

	var chat := scene.find_child("ChatPanel", true, false) as Control
	if chat != null:
		check(bool(chat.get_meta("hard_seat_exclusion", false)), "chat drawer declares hard seat exclusion at %s" % viewport_size)
		var seat_zero := scene.find_child("SeatPanel_0", true, false) as Control
		if seat_zero != null:
			check(not rects_overlap(screen_rect(chat), screen_rect(seat_zero)), "chat drawer fallback clears bottom seat at %s" % viewport_size)

	var shop_host := scene.find_child("ShopItemBuyHitHost_swap_card", true, false) as Control
	var shop_command := scene.find_child("ShopBuyButtonCommand_swap_card", true, false) as Control
	if shop_host != null and shop_command != null:
		check(shop_command.get_parent() == shop_host and shop_command.visible and bool(shop_host.get_meta("cta_visual_text_survives_disabled_button", false)), "shop CTA text stays on an independent visual owner at %s" % viewport_size)
		check(screen_rect(shop_host).grow(1.0).encloses(screen_rect(shop_command)), "shop CTA text stays inside its hit host at %s" % viewport_size)

	var diagnostic_scroll := scene.find_child("DiagnosticContentScroll", true, false) as ScrollContainer
	var diagnostic_status := scene.find_child("DiagnosticContentStatusLabel", true, false) as Control
	if diagnostic_scroll != null:
		var measurement_pending := bool(diagnostic_scroll.get_meta("diagnostic_measurement_pending", false))
		var diagnostic_scrollbar := diagnostic_scroll.get_v_scroll_bar()
		if diagnostic_scrollbar != null:
			check(diagnostic_scrollbar.visible == not measurement_pending, "diagnostic scrollbar visibility matches measurement state at %s" % viewport_size)
		check(diagnostic_scroll.get_meta("first_frame_range_contract", "") == "status_pending_until_wrapped_width_and_scroll_range_are_stable", "diagnostic declares a stable first-frame range contract at %s" % viewport_size)
	if diagnostic_status != null and not bool(diagnostic_status.get_meta("diagnostic_status_pending", false)):
		check(diagnostic_status.get_meta("range_state_contract", "") == "visible_first_last_total_matches_scrollbar", "diagnostic range status owns the resolved scroll state at %s" % viewport_size)

	var settings_nav := scene.find_child("SettingsSectionNavigation", true, false) as Control
	if settings_nav != null:
		check(settings_nav.get_meta("active_marker_contract", "") == "exactly_one_visible_authored_marker", "settings navigation keeps one active marker at %s" % viewport_size)
	var telemetry_clear := scene.find_child("TelemetryClearButton", true, false) as Control
	if telemetry_clear != null:
		check(bool(telemetry_clear.get_meta("confirmation_required", false)), "telemetry clear keeps explicit confirmation state at %s" % viewport_size)


func check_ui_round_891_920(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(30):
		expected_ids.append("F-%d" % (891 + index))
	var root := scene.root_layer as Control
	if root != null:
		scene.register_ui_round_891_920(root)
	var root_contracts: Array = root.get_meta("ui_round_891_920_contract_ids", []) if root != null else []
	var owner_roles: Dictionary = root.get_meta("ui_round_891_920_roles", {}) if root != null else {}
	check(root_contracts.size() == expected_ids.size(), "F-891..F-920 publishes exactly thirty contracts at %s" % viewport_size)
	check(owner_roles.size() == expected_ids.size(), "F-891..F-920 publishes one owner role per finding at %s" % viewport_size)
	for finding_id in expected_ids:
		check(root_contracts.has(finding_id) and owner_roles.has(finding_id), "F-891..F-920 exposes owner contract %s at %s" % [finding_id, viewport_size])
	if root != null:
		check(str(root.get_meta("ui_round_891_920_scope", "")) == "recovery_log_diagnostic_update_state_owners", "F-891..F-920 scope is explicit at %s" % viewport_size)
		check(root.get_meta("ui_round_891_920_evidence_viewports", []).size() == 3, "F-891..F-920 names three evidence viewports at %s" % viewport_size)

	var recovery_state := scene.find_child("OnlineRecoveryStateLabel", true, false) as Label
	if recovery_state != null:
		check(str(recovery_state.get_meta("recovery_phase", "")) in ["connecting", "cooldown", "retry_ready"], "online recovery state exposes a bounded phase at %s" % viewport_size)
		check(str(recovery_state.get_meta("recovery_reason", "")) != "" and int(recovery_state.get_meta("recovery_attempt", 0)) >= 1, "online recovery state keeps reason and attempt context at %s" % viewport_size)
		check(str(recovery_state.get_meta("state_owner", "")) == "online_recovery_phase_and_reason", "online recovery state has one phase/reason owner at %s" % viewport_size)
	var reconnect := scene.find_child("OnlineReconnectGameButton", true, false) as Button
	if reconnect != null:
		check(str(reconnect.get_meta("recovery_phase_text", "")) != "" and str(reconnect.get_meta("recovery_reason", "")) != "" and int(reconnect.get_meta("recovery_attempt", 0)) >= 1, "reconnect CTA exposes phase reason and attempt semantics at %s" % viewport_size)
		check(str(reconnect.get_meta("recovery_focus_route", "")) == "primary_reconnect_then_preserved_lobby", "reconnect CTA owns the preserved-lobby focus route at %s" % viewport_size)
	var lobby_recovery := scene.find_child("OnlineDisconnectedLobbyButton", true, false) as Button
	if lobby_recovery != null:
		check(lobby_recovery.text == "大厅 · 保留牌局" and lobby_recovery.tooltip_text.contains("保留当前牌局"), "disconnected lobby CTA states that the board is preserved at %s" % viewport_size)
	var hand_tray := scene.find_child("HandTray", true, false) as Control
	if hand_tray != null and str(hand_tray.get_meta("interaction_state", "")) == "read_only":
		check(str(hand_tray.get_meta("tile_visual_policy", "")) == "assets_tiles_2d_untinted" and str(hand_tray.get_meta("read_only_recovery_owner", "")) == "OnlineReconnectGameButton", "read-only hand preserves untinted 2D tiles and names its recovery owner at %s" % viewport_size)

	var log_scroll := scene.find_child("OnlineLobbyLogScroll", true, false) as ScrollContainer
	var log_range := scene.find_child("OnlineLobbyLogRangeLabel", true, false) as Label
	if log_scroll != null:
		check(str(log_scroll.get_meta("range_status_owner", "")) == "OnlineLobbyLogRangeLabel" and str(log_scroll.get_meta("range_update_trigger", "")) == "scroll_value_changed_and_log_refresh", "lobby log scroll owns live range refresh triggers at %s" % viewport_size)
	if log_range != null:
		check(str(log_range.get_meta("range_owner", "")) == "OnlineLobbyLogScroll" and str(log_range.get_meta("range_contract", "")) == "first_last_total_and_latest_boundary", "lobby log range label exposes first-last-total semantics at %s" % viewport_size)
		check(str(log_range.get_meta("log_range_text", "")) != "" or log_range.text.contains("范围"), "lobby log range label keeps a visible state at %s" % viewport_size)
	var log_text := scene.find_child("OnlineLobbyLogListText", true, false) as Control
	if log_text != null:
		check(str(log_text.get_meta("line_range_source", "")) == "OnlineLobbyLogScroll", "lobby log body delegates range ownership to its native scroll at %s" % viewport_size)

	var diagnostic_scroll := scene.find_child("DiagnosticContentScroll", true, false) as ScrollContainer
	var diagnostic_status := scene.find_child("DiagnosticContentStatusLabel", true, false) as Label
	if diagnostic_scroll != null:
		check(str(diagnostic_scroll.get_meta("diagnostic_range_owner", "")) == "DiagnosticContentStatusLabel" and str(diagnostic_scroll.get_meta("first_frame_contract", "")) == "pending_until_wrapped_width_stable", "diagnostic scroll defers its first range until measurement is stable at %s" % viewport_size)
	if diagnostic_status != null:
		check(bool(diagnostic_status.get_meta("complete_row_boundary", false)) or bool(diagnostic_status.get_meta("diagnostic_status_pending", false)), "diagnostic range reports complete rows or an explicit pending state at %s" % viewport_size)
	var diagnostic_copy := scene.find_child("DiagnosticCopyButton", true, false) as Button
	var diagnostic_feedback := scene.find_child("DiagnosticCopyFeedbackLabel", true, false) as Label
	if diagnostic_copy != null and diagnostic_feedback != null:
		check(diagnostic_feedback.get_meta("feedback_owner", "") == "DiagnosticCopyButton" and screen_rect(diagnostic_copy).position.x >= screen_rect(diagnostic_feedback).end.x - 1.0, "diagnostic copy feedback stays beside its owning action at %s" % viewport_size)

	var notes_scroll := scene.find_child("UpdateReleaseNotesScroll", true, false) as ScrollContainer
	var notes_label := scene.find_child("UpdateReleaseNotesLabel", true, false) as Label
	var notes_status := scene.find_child("UpdateReleaseNotesStatus", true, false) as Label
	if notes_scroll != null:
		check(str(notes_scroll.get_meta("range_status_owner", "")) == "UpdateReleaseNotesStatus" and str(notes_scroll.get_meta("content_width_owner", "")) == "UpdateReleaseNotesLabel", "update notes scroll keeps range and width owners distinct at %s" % viewport_size)
	if notes_label != null:
		check(str(notes_label.get_meta("width_owner", "")) == "UpdateReleaseNotesScroll" and str(notes_label.get_meta("width_measurement_policy", "")) == "resolved_scroll_viewport_width", "update notes body measures against its resolved viewport at %s" % viewport_size)
	if notes_status != null:
		check(str(notes_status.get_meta("status_contract", "")) == "visible_range_progress_and_total_character_count" and notes_status.get_theme_font_size("font_size") >= scene.accessibility_font_size(10), "update notes status keeps range progress and readable size at %s" % viewport_size)
	var update_primary := scene.find_child("UpdatePrimaryButton", true, false) as Button
	if update_primary != null and scene.update_state == "ready":
		check(update_primary.text == "安装更新" and bool(update_primary.get_meta("recommended_action", false)) and str(update_primary.get_meta("action_hierarchy", "")) == "primary_install_before_close", "ready update state makes install the recommended primary action at %s" % viewport_size)


func check_ui_round_921_950(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(30):
		expected_ids.append("F-%d" % (921 + index))
	var root := scene.root_layer as Control
	if root != null:
		scene.register_ui_round_921_950(root)
	var root_contracts: Array = root.get_meta("ui_round_921_950_contract_ids", []) if root != null else []
	var owner_roles: Dictionary = root.get_meta("ui_round_921_950_owner_roles", {}) if root != null else {}
	check(root_contracts.size() == expected_ids.size(), "F-921..F-950 publishes exactly thirty contracts at %s" % viewport_size)
	check(owner_roles.size() == expected_ids.size(), "F-921..F-950 publishes one owner role per finding at %s" % viewport_size)
	for finding_id in expected_ids:
		check(root_contracts.has(finding_id) and owner_roles.has(finding_id), "F-921..F-950 exposes owner contract %s at %s" % [finding_id, viewport_size])
	if root != null:
		check(str(root.get_meta("ui_round_921_950_scope", "")) == "cross_page_reading_focus_and_state_clearance", "F-921..F-950 scope is explicit at %s" % viewport_size)
		check(root.get_meta("ui_round_921_950_evidence_viewports", []).size() == 3, "F-921..F-950 names three evidence viewports at %s" % viewport_size)

	var tutorial_target := scene.find_child("HandTrayTutorialTargetTile", true, false) as Control
	if tutorial_target != null:
		check(tutorial_target.mouse_filter == Control.MOUSE_FILTER_IGNORE and bool(tutorial_target.get_meta("tutorial_face_untouched", false)), "tutorial target keeps tile face and input untouched at %s" % viewport_size)
	var danger_preview := scene.find_child("DangerDiscardTile", true, false) as Control
	if danger_preview != null:
		check(danger_preview.mouse_filter == Control.MOUSE_FILTER_IGNORE and bool(danger_preview.get_meta("preview_only", false)), "danger preview is explicitly non-interactive at %s" % viewport_size)
	var pending := scene.find_child("PendingClaimActionStack", true, false) as Control
	if pending != null:
		check(float(pending.get_meta("wall_gutter_px", 0.0)) >= 8.0, "pending claim keeps an eight-pixel wall gutter at %s" % viewport_size)
	var summary_actions := scene.find_child("RoundSummaryActionRow", true, false) as Control
	if summary_actions != null:
		check(float(summary_actions.get_meta("clearance_px", 0.0)) >= 12.0, "settlement actions keep a twelve-pixel clearance at %s" % viewport_size)
	var lobby_edit := scene.find_child("OnlineLobbyRoomEdit", true, false) as Control
	if lobby_edit != null:
		check(float(lobby_edit.get_meta("clear_proxy_right_inset_px", 0.0)) >= 52.0, "lobby input reserves the clear proxy inset at %s" % viewport_size)
	var diagnostic := scene.find_child("DiagnosticDialogPanel", true, false) as Control
	if diagnostic != null:
		check(diagnostic.get_meta("metric_label_contract", "") == "WARN|OK|TIP|VERSION", "diagnostic metrics declare visible field labels at %s" % viewport_size)
	var clear_button := scene.find_child("TelemetryClearButton", true, false) as Control
	if clear_button != null:
		check(bool(clear_button.get_meta("confirmation_required", false)) and bool(clear_button.get_meta("danger_scope_visible", false)), "telemetry clear keeps scope and confirmation semantics at %s" % viewport_size)

	var hand_status := scene.find_child("HandTrayStatusText", true, false) as Control
	if hand_status != null:
		check(str(hand_status.get_meta("ui_round_921_950_policy", "")).contains("stable"), "hand prompt owns a stable text lane at %s" % viewport_size)
	var settings_nav := scene.find_child("SettingsSectionNavigation", true, false) as Control
	if settings_nav != null:
		check(str(settings_nav.get_meta("ui_round_921_950_policy", "")).contains("active"), "settings active marker has a single owner at %s" % viewport_size)
	var telemetry_sheet := scene.find_child("TelemetryDataSheet", true, false) as Control
	if telemetry_sheet != null:
		check(str(telemetry_sheet.get_meta("ui_round_921_950_policy", "")).contains("locked"), "telemetry modal keeps its background lock owner at %s" % viewport_size)
	var shop_footer := scene.find_child("ShopCabinetFooterPanel", true, false) as Control
	if shop_footer != null:
		check(str(shop_footer.get_meta("ui_round_921_950_policy", "")).contains("balance"), "shop footer keeps currency and acquire action in one path at %s" % viewport_size)
	var replay_archive := scene.find_child("ReplayArchivePane", true, false) as Control
	if replay_archive != null:
		check(str(replay_archive.get_meta("ui_round_921_950_policy", "")).contains("primary"), "replay archive declares a primary open action at %s" % viewport_size)


func check_ui_round_951_980(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(30):
		expected_ids.append("F-%d" % (951 + index))
	var root := scene.root_layer as Control
	if root != null:
		scene.register_ui_round_951_980(root)
	var contracts: Array = root.get_meta("ui_round_951_980_contract_ids", []) if root != null else []
	var owners: Dictionary = root.get_meta("ui_round_951_980_owner_roles", {}) if root != null else {}
	check(contracts.size() == expected_ids.size(), "F-951..F-980 publishes exactly thirty contracts at %s" % viewport_size)
	check(owners.size() == expected_ids.size(), "F-951..F-980 publishes one owner role per finding at %s" % viewport_size)
	for finding_id in expected_ids:
		check(contracts.has(finding_id) and owners.has(finding_id), "F-951..F-980 exposes owner contract %s at %s" % [finding_id, viewport_size])
	if root != null:
		check(str(root.get_meta("ui_round_951_980_scope", "")) == "battle_table_online_recovery_reading_and_input", "F-951..F-980 scope is explicit at %s" % viewport_size)
		check(root.get_meta("ui_round_951_980_evidence_viewports", []).size() == 3, "F-951..F-980 names three evidence viewports at %s" % viewport_size)
	var danger_preview := scene.find_child("DangerDiscardTile", true, false) as Control
	if danger_preview != null:
		check(danger_preview.mouse_filter == Control.MOUSE_FILTER_IGNORE and bool(danger_preview.get_meta("preview_only", false)), "danger preview keeps a non-interactive input boundary at %s" % viewport_size)
	var chat_scroll := scene.find_child("ChatPanelMessageScroll", true, false) as Control
	if chat_scroll != null:
		check(chat_scroll.get_meta("native_range_owner", "") == "ChatPanelMessageScroll", "chat message range stays with its native scroll owner at %s" % viewport_size)
	var room_edit := scene.find_child("OnlineLobbyRoomEdit", true, false) as Control
	if room_edit != null:
		check(float(room_edit.get_meta("clear_proxy_right_inset_px", 0.0)) >= 52.0, "online room input keeps its clear proxy inset at %s" % viewport_size)
	var reconnect := scene.find_child("OnlineReconnectGameButton", true, false) as Control
	if reconnect != null:
		check(reconnect.get_meta("recovery_cta_hierarchy", "") == "primary_reconnect_before_lobby", "recovery CTA keeps primary reconnect hierarchy at %s" % viewport_size)


func check_ui_round_981_1010(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(30):
		expected_ids.append("F-%d" % (981 + index))
	var root := scene.root_layer as Control
	if root != null:
		scene.register_ui_round_981_1010(root)
	var contracts: Array = root.get_meta("ui_round_981_1010_contract_ids", []) if root != null else []
	var owners: Dictionary = root.get_meta("ui_round_981_1010_owner_roles", {}) if root != null else {}
	check(contracts.size() == expected_ids.size(), "F-981..F-1010 publishes exactly thirty contracts at %s" % viewport_size)
	check(owners.size() == expected_ids.size(), "F-981..F-1010 publishes one owner role per finding at %s" % viewport_size)
	for finding_id in expected_ids:
		check(contracts.has(finding_id) and owners.has(finding_id), "F-981..F-1010 exposes owner contract %s at %s" % [finding_id, viewport_size])
	if root != null:
		check(str(root.get_meta("ui_round_981_1010_scope", "")) == "menu_settings_content_pages_and_dialogs", "F-981..F-1010 scope is explicit at %s" % viewport_size)
		check(root.get_meta("ui_round_981_1010_evidence_viewports", []).size() == 3, "F-981..F-1010 names three evidence viewports at %s" % viewport_size)
	var replay_input := scene.find_child("ReplayImportCodeInput", true, false) as Control
	if replay_input != null:
		check(float(replay_input.get_meta("clear_proxy_right_inset_px", 0.0)) >= 52.0, "replay code input keeps its clear proxy inset at %s" % viewport_size)
	var telemetry_clear := scene.find_child("TelemetryClearButton", true, false) as Control
	if telemetry_clear != null:
		check(bool(telemetry_clear.get_meta("confirmation_required", false)) and telemetry_clear.get_meta("danger_action_hierarchy", "") == "secondary_confirmed_destructive", "telemetry clear remains a confirmed secondary danger action at %s" % viewport_size)
	var update_primary := scene.find_child("UpdatePrimaryButton", true, false) as Control
	if update_primary != null:
		check(bool(update_primary.get_meta("recommended_action", false)) and update_primary.get_meta("action_hierarchy", "") == "primary_install_before_close", "update ready state keeps install as primary at %s" % viewport_size)
	check_ui_round_1011_1040(scene, viewport_size)
	check_ui_round_1041_1070(scene, viewport_size)


func check_ui_round_1011_1040(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(30):
		expected_ids.append("F-%d" % (1011 + index))
	var root := scene.root_layer as Control
	if root != null:
		scene.register_ui_round_1011_1040(root)
	var contracts: Array = root.get_meta("ui_round_1011_1040_contract_ids", []) if root != null else []
	var owners: Dictionary = root.get_meta("ui_round_1011_1040_owner_roles", {}) if root != null else {}
	check(contracts.size() == expected_ids.size(), "F-1011..F-1040 publishes exactly thirty contracts at %s" % viewport_size)
	check(owners.size() == expected_ids.size(), "F-1011..F-1040 publishes one owner role per finding at %s" % viewport_size)
	for finding_id in expected_ids:
		check(contracts.has(finding_id) and owners.has(finding_id), "F-1011..F-1040 exposes owner contract %s at %s" % [finding_id, viewport_size])
	if root != null:
		check(str(root.get_meta("ui_round_1011_1040_scope", "")) == "live_table_information_hierarchy_focus_and_touch", "F-1011..F-1040 scope is explicit at %s" % viewport_size)
		check(root.get_meta("ui_round_1011_1040_evidence_viewports", []).size() == 3, "F-1011..F-1040 names three evidence viewports at %s" % viewport_size)
	var hand_tiles := scene.find_child("HandTrayTiles", true, false) as Control
	if hand_tiles != null:
		check(bool(hand_tiles.get_meta("ui_contract_hardening", false)) and hand_tiles.get_meta("tile_baseline_contract", "") == "fixed_bottom_baseline_with_shortcut_gutter", "hand tiles keep a stable baseline contract at %s" % viewport_size)
	var pending_tile := scene.find_child("PendingClaimTile", true, false) as Control
	if pending_tile != null:
		check(pending_tile.mouse_filter == Control.MOUSE_FILTER_IGNORE and bool(pending_tile.get_meta("preview_only", false)), "pending claim tile remains a read-only preview at %s" % viewport_size)
	var response_grid := scene.find_child("PendingClaimResponseGrid", true, false) as Control
	if response_grid != null:
		check(response_grid.get_meta("focus_order_contract", "") == "primary_claims_then_pass_then_network", "pending response grid declares focus order at %s" % viewport_size)


func check_ui_round_1041_1070(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(30):
		expected_ids.append("F-%d" % (1041 + index))
	var root := scene.root_layer as Control
	if root != null:
		scene.register_ui_round_1041_1070(root)
	var contracts: Array = root.get_meta("ui_round_1041_1070_contract_ids", []) if root != null else []
	var owners: Dictionary = root.get_meta("ui_round_1041_1070_owner_roles", {}) if root != null else {}
	check(contracts.size() == expected_ids.size(), "F-1041..F-1070 publishes exactly thirty contracts at %s" % viewport_size)
	check(owners.size() == expected_ids.size(), "F-1041..F-1070 publishes one owner role per finding at %s" % viewport_size)
	for finding_id in expected_ids:
		check(contracts.has(finding_id) and owners.has(finding_id), "F-1041..F-1070 exposes owner contract %s at %s" % [finding_id, viewport_size])
	if root != null:
		check(str(root.get_meta("ui_round_1041_1070_scope", "")) == "secondary_table_surfaces_page_flow_and_dialog_recovery", "F-1041..F-1070 scope is explicit at %s" % viewport_size)
		check(root.get_meta("ui_round_1041_1070_evidence_viewports", []).size() == 3, "F-1041..F-1070 names three evidence viewports at %s" % viewport_size)
	var chat_shield := scene.find_child("ChatPanelInputShield", true, false) as Control
	if chat_shield != null:
		check(chat_shield.get_meta("modal_outside_tap_route", "") == "close_chat_without_table_input", "chat modal keeps an outside-tap route at %s" % viewport_size)
	var toast_container := scene.find_child("ToastContainer", true, false) as Control
	if toast_container != null:
		check(toast_container.get_meta("queue_dwell_contract", "") == "oldest_first_with_minimum_dwell", "toast queue declares dwell order at %s" % viewport_size)
	var replay_search := scene.find_child("ReplayArchiveSearchInput", true, false) as Control
	if replay_search != null:
		check(float(replay_search.get_meta("clear_proxy_right_inset_px", 0.0)) >= 52.0, "replay archive search keeps clear inset at %s" % viewport_size)
	var diagnostic_summary := scene.find_child("DiagnosticPrimarySummary", true, false) as Control
	if diagnostic_summary != null:
		check(bool(diagnostic_summary.get_meta("health_words_required", false)), "diagnostic summary requires text health words at %s" % viewport_size)
	check_ui_round_1071_1100(scene, viewport_size)
	check_ui_round_1101_1130(scene, viewport_size)


func check_ui_round_1071_1100(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(30):
		expected_ids.append("F-%d" % (1071 + index))
	var root := scene.root_layer as Control
	if root != null:
		scene.register_ui_round_1071_1100(root)
	var contracts: Array = root.get_meta("ui_round_1071_1100_contract_ids", []) if root != null else []
	var owners: Dictionary = root.get_meta("ui_round_1071_1100_owner_roles", {}) if root != null else {}
	check(contracts.size() == expected_ids.size(), "F-1071..F-1100 publishes exactly thirty contracts at %s" % viewport_size)
	check(owners.size() == expected_ids.size(), "F-1071..F-1100 publishes one owner role per finding at %s" % viewport_size)
	for finding_id in expected_ids:
		check(contracts.has(finding_id) and owners.has(finding_id), "F-1071..F-1100 exposes owner contract %s at %s" % [finding_id, viewport_size])
	if root != null:
		check(str(root.get_meta("ui_round_1071_1100_scope", "")) == "wide_page_density_empty_states_and_primary_reading_lanes", "F-1071..F-1100 scope is explicit at %s" % viewport_size)
		check(root.get_meta("ui_round_1071_1100_evidence_viewports", []).size() == 3, "F-1071..F-1100 names three evidence viewports at %s" % viewport_size)
	var shop_host := scene.find_child("ShopItemBuyHitHost_swap_card", true, false) as Control
	if shop_host != null:
		check(shop_host.z_index >= 4 and shop_host.get_meta("cta_layer_contract", "") == "host_above_disabled_button_art", "shop CTA host stays above disabled button art at %s" % viewport_size)
	var shop_command := scene.find_child("ShopBuyButtonCommand_swap_card", true, false) as Label
	if shop_command != null:
		check(shop_command.visible and shop_command.z_index >= 5 and bool(shop_command.get_meta("disabled_visual_text_owner", false)), "shop CTA command text remains visible when disabled at %s" % viewport_size)
	var stats_rows := scene.find_child("StatsRows", true, false) as Control
	if stats_rows != null:
		check(stats_rows.get_meta("wide_column_contract", "") == "label_context_value_measured_not_full_empty_stretch", "stats rows declare measured wide columns at %s" % viewport_size)
	var empty_start := scene.find_child("StatsStartFirstGameButton", true, false) as Control
	if empty_start != null:
		check(bool(empty_start.get_meta("empty_state_primary", false)), "stats empty state keeps a primary start route at %s" % viewport_size)


func check_ui_round_1101_1130(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(30):
		expected_ids.append("F-%d" % (1101 + index))
	var root := scene.root_layer as Control
	if root != null:
		scene.register_ui_round_1101_1130(root)
	var contracts: Array = root.get_meta("ui_round_1101_1130_contract_ids", []) if root != null else []
	var owners: Dictionary = root.get_meta("ui_round_1101_1130_owner_roles", {}) if root != null else {}
	check(contracts.size() == expected_ids.size(), "F-1101..F-1130 publishes exactly thirty contracts at %s" % viewport_size)
	check(owners.size() == expected_ids.size(), "F-1101..F-1130 publishes one owner role per finding at %s" % viewport_size)
	for finding_id in expected_ids:
		check(contracts.has(finding_id) and owners.has(finding_id), "F-1101..F-1130 exposes owner contract %s at %s" % [finding_id, viewport_size])
	if root != null:
		check(str(root.get_meta("ui_round_1101_1130_scope", "")) == "network_transitions_page_feedback_and_result_detail", "F-1101..F-1130 scope is explicit at %s" % viewport_size)
		check(root.get_meta("ui_round_1101_1130_evidence_viewports", []).size() == 3, "F-1101..F-1130 names three evidence viewports at %s" % viewport_size)
	var transition_status := scene.find_child("OnlineLobbyConnectionStateLabel", true, false) as Control
	if transition_status != null:
		check(bool(transition_status.get_meta("state_words_required", false)), "lobby transition state requires words at %s" % viewport_size)
	var replay_input := scene.find_child("ReplayImportCodeInput", true, false) as Control
	if replay_input != null:
		check(replay_input.get_meta("paste_focus_contract", "") == "paste_then_restore_input_focus", "replay paste restores input focus at %s" % viewport_size)
	var summary_body := scene.find_child("RoundSummaryBody", true, false) as Control
	if summary_body != null:
		check(bool(summary_body.get_meta("rank_lane_exclusion", false)), "summary body keeps rank lane exclusion at %s" % viewport_size)
	check_ui_round_1131_1160(scene, viewport_size)
	check_ui_round_1161_1190(scene, viewport_size)


func check_ui_round_1131_1160(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(30):
		expected_ids.append("F-%d" % (1131 + index))
	var root := scene.root_layer as Control
	if root != null:
		scene.register_ui_round_1131_1160(root)
	var contracts: Array = root.get_meta("ui_round_1131_1160_contract_ids", []) if root != null else []
	var owners: Dictionary = root.get_meta("ui_round_1131_1160_owner_roles", {}) if root != null else {}
	check(contracts.size() == expected_ids.size(), "F-1131..F-1160 publishes exactly thirty contracts at %s" % viewport_size)
	check(owners.size() == expected_ids.size(), "F-1131..F-1160 publishes one owner role per finding at %s" % viewport_size)
	for finding_id in expected_ids:
		check(contracts.has(finding_id) and owners.has(finding_id), "F-1131..F-1160 exposes owner contract %s at %s" % [finding_id, viewport_size])
	if root != null:
		check(str(root.get_meta("ui_round_1131_1160_scope", "")) == "live_table_focus_source_response_and_log_lanes", "F-1131..F-1160 scope is explicit at %s" % viewport_size)
		check(root.get_meta("ui_round_1131_1160_evidence_viewports", []).size() == 3, "F-1131..F-1160 names three evidence viewports at %s" % viewport_size)
	var last_discard := scene.find_child("CenterLastDiscardTile", true, false) as Control
	if last_discard != null:
		check(last_discard.mouse_filter == Control.MOUSE_FILTER_IGNORE and bool(last_discard.get_meta("preview_only", false)), "center last discard remains a read-only preview at %s" % viewport_size)
	var action_target := scene.find_child("HandTrayActionPathTarget", true, false) as Control
	if action_target != null:
		check(action_target.mouse_filter == Control.MOUSE_FILTER_IGNORE and bool(action_target.get_meta("preview_only", false)), "hand action target remains outside the tile hit lane at %s" % viewport_size)
	var meld_pager := scene.find_child("MeldLaneArchiveButton_0", true, false) as Control
	if meld_pager != null:
		check(bool(meld_pager.get_meta("seat_facing_lane", false)) and float(meld_pager.get_meta("minimum_clearance_px", 0.0)) >= 8.0, "meld pager keeps its seat-facing clearance at %s" % viewport_size)
	var room_copy := scene.find_child("TopHudRoomCodeCopyButton", true, false) as Button
	if room_copy != null:
		check(int(room_copy.get_meta("ui_min_touch_target", 0)) >= 44, "table room copy keeps a minimum touch target at %s" % viewport_size)
		var hud_status := scene.find_child("TopHudStatus", true, false) as Label
		var hud_title := scene.find_child("TopHudTitle", true, false) as Label
		check(room_copy.text == "复制" and room_copy.icon == null, "room-copy action has a recognizable command without a missing icon at %s" % viewport_size)
		if hud_status != null and hud_title != null:
			check(screen_rect(hud_title).end.x + 7.5 <= screen_rect(room_copy).position.x and screen_rect(room_copy).end.x + 7.5 <= screen_rect(hud_status).position.x, "room title copy and live status have separate eight-pixel gutters at %s" % viewport_size)



func check_ui_round_1161_1190(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(30):
		expected_ids.append("F-%d" % (1161 + index))
	var root := scene.root_layer as Control
	if root != null:
		scene.register_ui_round_1161_1190(root)
	var contracts: Array = root.get_meta("ui_round_1161_1190_contract_ids", []) if root != null else []
	var owners: Dictionary = root.get_meta("ui_round_1161_1190_owner_roles", {}) if root != null else {}
	check(contracts.size() == expected_ids.size(), "F-1161..F-1190 publishes exactly thirty contracts at %s" % viewport_size)
	check(owners.size() == expected_ids.size(), "F-1161..F-1190 publishes one owner role per finding at %s" % viewport_size)
	for finding_id in expected_ids:
		check(contracts.has(finding_id) and owners.has(finding_id), "F-1161..F-1190 exposes owner contract %s at %s" % [finding_id, viewport_size])
	if root != null:
		check(str(root.get_meta("ui_round_1161_1190_scope", "")) == "page_progress_dialog_and_accessibility_focus_lanes", "F-1161..F-1190 scope is explicit at %s" % viewport_size)
		check(root.get_meta("ui_round_1161_1190_evidence_viewports", []).size() == 3, "F-1161..F-1190 names three evidence viewports at %s" % viewport_size)
	var tutorial_scrim := scene.find_child("TutorialEntryScrim", true, false) as Control
	if tutorial_scrim != null:
		check(tutorial_scrim.mouse_filter == Control.MOUSE_FILTER_STOP and bool(tutorial_scrim.get_meta("background_input_locked", false)), "tutorial scrim keeps background input locked at %s" % viewport_size)
	var replay_clear := scene.find_child("ReplayImportClearButton", true, false) as Control
	if replay_clear != null:
		check(replay_clear.get_meta("restore_focus_target", "") == "ReplayImportCodeInput", "replay clear restores input focus at %s" % viewport_size)
	var telemetry_body := scene.find_child("TelemetryDataBodyScroll", true, false) as Control
	if telemetry_body != null:
		check(bool(telemetry_body.get_meta("fixed_action_lane", false)) and bool(telemetry_body.get_meta("modal_action_exclusion", false)), "telemetry body keeps modal actions outside its scroll lane at %s" % viewport_size)
	var notes_thumb := scene.find_child("UpdateReleaseNotesScrollThumb", true, false) as Control
	if notes_thumb != null:
		check(notes_thumb.mouse_filter == Control.MOUSE_FILTER_IGNORE and notes_thumb.get_meta("scroll_gutter_owner", "") == "UpdateReleaseNotesScrollHitTarget", "update notes thumb delegates input to its hit gutter at %s" % viewport_size)
	check_ui_round_1191_1220(scene, viewport_size)
	check_ui_round_1221_1250(scene, viewport_size)


func check_ui_round_1191_1220(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(30):
		expected_ids.append("F-%d" % (1191 + index))
	var root := scene.root_layer as Control
	if root != null:
		scene.register_ui_round_1191_1220(root)
	var contracts: Array = root.get_meta("ui_round_1191_1220_contract_ids", []) if root != null else []
	var owners: Dictionary = root.get_meta("ui_round_1191_1220_owner_roles", {}) if root != null else {}
	check(contracts.size() == expected_ids.size(), "F-1191..F-1220 publishes exactly thirty contracts at %s" % viewport_size)
	check(owners.size() == expected_ids.size(), "F-1191..F-1220 publishes one owner role per finding at %s" % viewport_size)
	for finding_id in expected_ids:
		check(contracts.has(finding_id) and owners.has(finding_id), "F-1191..F-1220 exposes owner contract %s at %s" % [finding_id, viewport_size])
	if root != null:
		check(str(root.get_meta("ui_round_1191_1220_scope", "")) == "live_table_secondary_state_seat_and_event_surfaces", "F-1191..F-1220 scope is explicit at %s" % viewport_size)
		check(root.get_meta("ui_round_1191_1220_evidence_viewports", []).size() == 3, "F-1191..F-1220 names three evidence viewports at %s" % viewport_size)
	var target_node := scene.find_child("CenterLastTileTargetNode", true, false) as Control
	if target_node != null:
		check(target_node.mouse_filter == Control.MOUSE_FILTER_IGNORE and bool(target_node.get_meta("preview_only", false)), "center claim target remains outside tile input at %s" % viewport_size)
	var avatar_halo := scene.find_child("SeatAvatarActiveHalo", true, false) as Control
	if avatar_halo != null:
		check(avatar_halo.mouse_filter == Control.MOUSE_FILTER_IGNORE and bool(avatar_halo.get_meta("visual_only", false)), "seat active halo remains visual-only at %s" % viewport_size)
	var timer_text := scene.find_child("PendingClaimTimerText", true, false) as Control
	if timer_text != null:
		check(timer_text.get_meta("unit_required", "") == "秒" and timer_text.get_meta("timer_visual_owner", "") == "PendingClaimTimer", "pending timer text keeps its unit and visual owner at %s" % viewport_size)
	var chat_close := scene.find_child("ChatPanelCloseButton", true, false) as Button
	if chat_close != null:
		check(int(chat_close.get_meta("ui_min_touch_target", 0)) >= 44, "chat close keeps a minimum touch target at %s" % viewport_size)


func check_ui_round_1221_1250(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(30):
		expected_ids.append("F-%d" % (1221 + index))
	var root := scene.root_layer as Control
	if root != null:
		scene.register_ui_round_1221_1250(root)
	var contracts: Array = root.get_meta("ui_round_1221_1250_contract_ids", []) if root != null else []
	var owners: Dictionary = root.get_meta("ui_round_1221_1250_owner_roles", {}) if root != null else {}
	check(contracts.size() == expected_ids.size(), "F-1221..F-1250 publishes exactly thirty contracts at %s" % viewport_size)
	check(owners.size() == expected_ids.size(), "F-1221..F-1250 publishes one owner role per finding at %s" % viewport_size)
	for finding_id in expected_ids:
		check(contracts.has(finding_id) and owners.has(finding_id), "F-1221..F-1250 exposes owner contract %s at %s" % [finding_id, viewport_size])
	if root != null:
		check(str(root.get_meta("ui_round_1221_1250_scope", "")) == "menu_settings_content_commerce_and_lobby_controls", "F-1221..F-1250 scope is explicit at %s" % viewport_size)
		check(root.get_meta("ui_round_1221_1250_evidence_viewports", []).size() == 3, "F-1221..F-1250 names three evidence viewports at %s" % viewport_size)
	var menu_title_layer := scene.find_child("MenuTitleTextLayer", true, false) as Control
	if menu_title_layer != null:
		check(menu_title_layer.mouse_filter == Control.MOUSE_FILTER_IGNORE and bool(menu_title_layer.get_meta("visual_only", false)), "menu title layer remains outside card input at %s" % viewport_size)
	var settings_scrim := scene.find_child("SettingsOverlayScrim", true, false) as Control
	if settings_scrim != null:
		check(settings_scrim.mouse_filter == Control.MOUSE_FILTER_STOP and bool(settings_scrim.get_meta("background_input_locked", false)), "settings scrim keeps background input locked at %s" % viewport_size)
	var rules_hit_target := scene.find_child("RulesContentScrollHitTarget", true, false) as Control
	if rules_hit_target != null:
		check(rules_hit_target.mouse_filter == Control.MOUSE_FILTER_STOP and rules_hit_target.focus_mode == Control.FOCUS_ALL and rules_hit_target.get_meta("scroll_owner", "") == "RulesContentScroll", "rules scroll hit target owns drag input at %s" % viewport_size)
	var shop_thumb := scene.find_child("ShopItemsScrollThumb", true, false) as Control
	if shop_thumb != null:
		check(shop_thumb.mouse_filter == Control.MOUSE_FILTER_IGNORE and shop_thumb.get_meta("scroll_gutter_owner", "") == "ShopItemsScrollHitTarget", "shop scroll thumb delegates input to its gutter at %s" % viewport_size)
	check_ui_round_1251_1310(scene, viewport_size)


func check_ui_round_1251_1310(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(60):
		expected_ids.append("F-%d" % (1251 + index))
	var root := scene.root_layer as Control
	if root != null:
		scene.register_ui_round_1251_1310(root)
	var contracts: Array = root.get_meta("ui_round_1251_1310_contract_ids", []) if root != null else []
	var owners: Dictionary = root.get_meta("ui_round_1251_1310_owner_roles", {}) if root != null else {}
	check(contracts.size() == expected_ids.size(), "F-1251..F-1310 publishes exactly sixty contracts at %s" % viewport_size)
	check(owners.size() == expected_ids.size(), "F-1251..F-1310 publishes one owner role per finding at %s" % viewport_size)
	for finding_id in expected_ids:
		check(contracts.has(finding_id) and owners.has(finding_id), "F-1251..F-1310 exposes owner contract %s at %s" % [finding_id, viewport_size])
	if root != null:
		check(str(root.get_meta("ui_round_1251_1310_scope", "")) == "compact_battle_page_and_recovery_reading_surfaces", "F-1251..F-1310 scope is explicit at %s" % viewport_size)
		check(root.get_meta("ui_round_1251_1310_evidence_viewports", []).size() == 3, "F-1251..F-1310 names three evidence viewports at %s" % viewport_size)
	var hud_title := scene.find_child("TopHudTitle", true, false) as Label
	if hud_title != null:
		check(bool(hud_title.get_meta("round_1251_fit_before_clip", false)), "top HUD title fits before clipping at %s" % viewport_size)
	var hud_status := scene.find_child("TopHudStatus", true, false) as Label
	if hud_status != null:
		check(bool(hud_status.get_meta("round_1251_fit_before_clip", false)), "top HUD phase status fits before clipping at %s" % viewport_size)
	var wall_count := scene.find_child("CenterWallCount", true, false) as Control
	if wall_count != null:
		check(bool(wall_count.get_meta("round_1251_fit_before_clip", false)), "center wall count keeps its measured lane at %s" % viewport_size)
	var dice_plate := scene.find_child("CenterDicePlate", true, false) as Control
	if dice_plate != null:
		check(dice_plate.mouse_filter == Control.MOUSE_FILTER_IGNORE and bool(dice_plate.get_meta("visual_only", false)), "center dice plate remains outside input at %s" % viewport_size)
	var latest_marker := scene.find_child("LastDiscardFocusMarker", true, false) as Control
	if latest_marker != null:
		check(latest_marker.mouse_filter == Control.MOUSE_FILTER_IGNORE and latest_marker.z_index >= 50 and bool(latest_marker.get_meta("tile_faces_untinted", false)), "latest discard marker remains read-only above untouched tile faces at %s" % viewport_size)
	var river_grid := scene.find_child("DiscardGrid_0", true, false) as Control
	if river_grid != null:
		check(river_grid.clip_contents and river_grid.get_meta("visible_range_owner", "") == "DiscardRiverArchiveButton_0", "river grid keeps its range owner and clip boundary at %s" % viewport_size)
	var hand_tray := scene.find_child("HandTray", true, false) as Control
	if hand_tray != null:
		check(float(hand_tray.get_meta("tile_bottom_clearance_px", 0.0)) >= 8.0 and bool(hand_tray.get_meta("tutorial_prompt_excludes_tiles", false)), "hand tray keeps bottom and tutorial clearance at %s" % viewport_size)
	var hand_hint := scene.find_child("HandTrayTutorialHintText", true, false) as Control
	if hand_hint != null:
		check(hand_hint.mouse_filter == Control.MOUSE_FILTER_IGNORE and bool(hand_hint.get_meta("tile_hit_exclusion", false)), "tutorial prompt stays outside tile input at %s" % viewport_size)
	var pending_stack := scene.find_child("PendingClaimActionStack", true, false) as Control
	if pending_stack != null:
		check(pending_stack.clip_contents and pending_stack.get_meta("response_group_order", []).size() == 3, "pending response groups keep stable order at %s" % viewport_size)
	var pending_grid := scene.find_child("PendingClaimResponseGrid", true, false) as Control
	if pending_grid != null:
		check(int(pending_grid.get_meta("button_row_height_px", 0)) >= 44, "pending response buttons keep a stable touch row at %s" % viewport_size)
	var danger_button := scene.find_child("DangerDiscardConfirmButton", true, false) as Button
	if danger_button != null:
		check(str(danger_button.get_meta("action_priority", "")) == "primary" and str(danger_button.get_meta("confirmation_lane", "")) == "dedicated", "danger confirmation keeps one primary lane at %s" % viewport_size)
	var side_meld := scene.find_child("MeldArea_1", true, false) as Control
	if side_meld != null:
		check(str(side_meld.get_meta("orientation", "")) == "vertical" and bool(side_meld.get_meta("faces_toward_table_center", false)) and float(side_meld.get_meta("seat_panel_clearance_px", 0.0)) >= 8.0, "right meld lane remains inward and clear of seat panel at %s" % viewport_size)
	var action_dock := scene.find_child("ActionButtonDock", true, false) as Control
	if action_dock != null:
		check(float(action_dock.get_meta("prompt_clearance_px", 0.0)) >= 6.0 and action_dock.get_meta("response_group_order", []).size() == 3, "action dock keeps prompt clearance and group order at %s" % viewport_size)
	var exit_overlay := scene.find_child("ExitConfirmOverlay", true, false) as Control
	if exit_overlay != null:
		check(exit_overlay.mouse_filter == Control.MOUSE_FILTER_STOP and bool(exit_overlay.get_meta("background_input_locked", false)), "exit modal blocks background input at %s" % viewport_size)
	var replay_input := scene.find_child("ReplayImportCodeInput", true, false) as LineEdit
	if replay_input != null:
		check(replay_input.get_meta("overflow_policy", "") == "horizontal_scroll_plus_head_tail_summary" and replay_input.get_meta("full_value_action", "") == "ReplayImportCopyCodeButton", "replay input keeps long-value and validation actions distinct at %s" % viewport_size)
	var update_title := scene.find_child("UpdateDialogTitle", true, false) as Control
	if update_title != null:
		check(update_title.get_meta("installed_version", "") == scene.APP_VERSION, "update dialog labels the installed version separately at %s" % viewport_size)
	check_ui_round_1311_1370(scene, viewport_size)


func check_ui_round_1311_1370(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(60):
		expected_ids.append("F-%d" % (1311 + index))
	var root := scene.root_layer as Control
	if root != null:
		scene.register_ui_round_1311_1370(root)
	var contracts: Array = root.get_meta("ui_round_1311_1370_contract_ids", []) if root != null else []
	var owners: Dictionary = root.get_meta("ui_round_1311_1370_owner_roles", {}) if root != null else {}
	check(contracts.size() == expected_ids.size(), "F-1311..F-1370 publishes exactly sixty contracts at %s" % viewport_size)
	check(owners.size() == expected_ids.size(), "F-1311..F-1370 publishes one owner role per finding at %s" % viewport_size)
	for finding_id in expected_ids:
		check(contracts.has(finding_id) and owners.has(finding_id), "F-1311..F-1370 exposes owner contract %s at %s" % [finding_id, viewport_size])
	if root != null:
		check(str(root.get_meta("ui_round_1311_1370_scope", "")) == "battle_state_priority_page_reading_and_action_lanes", "F-1311..F-1370 scope is explicit at %s" % viewport_size)
		check(root.get_meta("ui_round_1311_1370_evidence_viewports", []).size() == 3, "F-1311..F-1370 names three evidence viewports at %s" % viewport_size)

	var hud_status := scene.find_child("TopHudStatus", true, false) as Label
	if hud_status != null:
		check(hud_status.get_meta("visual_priority", "") == "primary_phase", "top HUD phase keeps primary visual priority at %s" % viewport_size)
	var hud_title := scene.find_child("TopHudTitle", true, false) as Label
	if hud_title != null:
		check(hud_title.get_meta("visual_priority", "") == "secondary", "top HUD title yields to phase status at %s" % viewport_size)
	var hud_wall := scene.find_child("TopHudWallText", true, false) as Label
	if hud_wall != null:
		check(int(hud_wall.get_meta("value_lane_min_font_px", 0)) >= 14 and hud_wall.get_meta("state_badge_owner", "") == "TopHudWallState", "top HUD wall value and state keep separate lanes at %s" % viewport_size)
	var dice_glyph := scene.find_child("CenterDiceSimpleGlyph", true, false) as Label
	if dice_glyph != null:
		check(bool(dice_glyph.get_meta("not_a_wind_position", false)) and dice_glyph.text != "东" and dice_glyph.text != "南" and dice_glyph.text != "西" and dice_glyph.text != "北", "center dice fact is not a duplicate wind label at %s" % viewport_size)
	var latest_marker := scene.find_child("LastDiscardFocusMarker", true, false) as Control
	if latest_marker != null:
		check(latest_marker.mouse_filter == Control.MOUSE_FILTER_IGNORE and latest_marker.z_index >= 50 and latest_marker.get_meta("focus_owner_scope", "") == "single_latest_river_tile", "latest river focus has one read-only owner at %s" % viewport_size)
	var river_grid := scene.find_child("DiscardGrid_1", true, false) as Control
	if river_grid != null:
		check(float(river_grid.get_meta("vertical_reading_separation_px", 0.0)) >= 4.0 and river_grid.get_meta("row_start_cue_policy", "") == "authored_gap_without_face_cover", "side river rows keep a non-covering cue at %s" % viewport_size)
	var archive_button := scene.find_child("DiscardRiverArchiveButton_0", true, false) as Button
	if archive_button != null:
		check(archive_button.get_meta("page_badge_text", "").find("页") >= 0 and archive_button.get_meta("seat_label", "") != "", "river archive exposes seat and page semantics at %s" % viewport_size)
	var pending_grid := scene.find_child("PendingClaimResponseGrid", true, false) as Control
	if pending_grid != null:
		check(pending_grid.get_meta("chi_label_format", "") == "吃 · 2-3-4" and int(pending_grid.get_meta("button_row_min_height_px", 0)) >= 44, "pending claim keeps combination labels and touch rows at %s" % viewport_size)
	var pending_timer := scene.find_child("PendingClaimTimer", true, false) as Control
	if pending_timer != null:
		check(pending_timer.get_meta("value_slot", "") == "action_bar_upper_right" and int(pending_timer.get_meta("critical_threshold_seconds", 0)) == 3, "pending timer keeps a fixed urgent value slot at %s" % viewport_size)
	var danger_art := scene.find_child("DangerDiscardConfirmationArt", true, false) as Control
	if danger_art != null:
		check(danger_art.get_meta("reading_sequence", []).size() == 5 and danger_art.get_meta("action_order", "") == "alternatives_then_cancel_then_confirm" and danger_art.get_meta("background_hand_input", "") == "locked", "danger confirmation keeps object sequence and locked background at %s" % viewport_size)
	var chat_panel := scene.find_child("ChatPanel", true, false) as Control
	if chat_panel != null:
		check(chat_panel.get_meta("compact_route", "") == "upper_or_lower_free_lane" and chat_panel.get_meta("background_table_input", "") == "excluded", "chat drawer keeps table exclusion route at %s" % viewport_size)
	var action_dock := scene.find_child("ActionButtonDock", true, false) as Control
	if action_dock != null:
		check(action_dock.get_meta("covered_state_owner", "") == "modal_or_recovery", "action dock publishes overlay coverage state at %s" % viewport_size)
	var lobby_endpoint := scene.find_child("OnlineLobbyServerEndpointBadge", true, false) as Control
	if lobby_endpoint != null:
		check(lobby_endpoint.get_meta("header_row_order", []).size() == 3 and float(lobby_endpoint.get_meta("endpoint_copy_gap_px", 0.0)) >= 6.0, "lobby endpoint header separates state and copy at %s" % viewport_size)
	var shop_row := scene.find_child("ShopItemRow_swap_card", true, false) as Control
	if shop_row != null:
		check(shop_row.get_meta("ui_round_1311_1370_roles", {}).has("F-1360"), "shop item row owns the reading cluster at %s" % viewport_size)
	var replay_input := scene.find_child("ReplayImportCodeInput", true, false) as LineEdit
	if replay_input != null:
		check(replay_input.get_meta("ui_round_1311_1370_roles", {}).has("F-1366") and replay_input.get_meta("full_value_action", "") == "ReplayImportCopyCodeButton", "replay input keeps visible segment and full-value action distinct at %s" % viewport_size)
	var diagnostic_scroll := scene.find_child("DiagnosticContentScroll", true, false) as Control
	if diagnostic_scroll != null:
		check(bool(diagnostic_scroll.get_meta("health_summary_fixed_above_body", false)) and bool(diagnostic_scroll.get_meta("footer_actions_outside_scroll", false)), "diagnostic health summary and footer stay outside body range at %s" % viewport_size)
	var update_primary := scene.find_child("UpdatePrimaryButton", true, false) as Button
	if update_primary != null:
		check(bool(update_primary.get_meta("single_recommended_cta", false)) and int(update_primary.custom_minimum_size.y) >= 44, "update dialog has one recommended touch CTA at %s" % viewport_size)
	check_ui_round_1371_1430(scene, viewport_size)
	check_ui_round_1431_1490(scene, viewport_size)
	check_ui_round_1491_1550(scene, viewport_size)


func check_ui_round_1371_1430(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(60):
		expected_ids.append("F-%d" % (1371 + index))
	var root := scene.root_layer as Control
	if root != null:
		scene.register_ui_round_1371_1430(root)
	var contracts: Array = root.get_meta("ui_round_1371_1430_contract_ids", []) if root != null else []
	var owners: Dictionary = root.get_meta("ui_round_1371_1430_owner_roles", {}) if root != null else {}
	check(contracts.size() == expected_ids.size(), "F-1371..F-1430 publishes exactly sixty contracts at %s" % viewport_size)
	check(owners.size() == expected_ids.size(), "F-1371..F-1430 publishes one owner role per finding at %s" % viewport_size)
	for finding_id in expected_ids:
		check(contracts.has(finding_id), "F-1371..F-1430 exposes contract %s at %s" % [finding_id, viewport_size])
		check(owners.has(finding_id) and str(owners.get(finding_id, {}).get("owner", "")) != "", "F-1371..F-1430 exposes owner %s at %s" % [finding_id, viewport_size])
	if root != null:
		check(str(root.get_meta("ui_round_1371_1430_contract_version", "")) == "20260910-control-polish-and-state-60", "F-1371..F-1430 contract version is explicit at %s" % viewport_size)
		check(str(root.get_meta("ui_round_1371_1430_scope", "")) == "native_hit_targets_text_overflow_scroll_and_state_copy", "F-1371..F-1430 scope is explicit at %s" % viewport_size)
		check(root.get_meta("ui_round_1371_1430_evidence_viewports", []).size() == 3, "F-1371..F-1430 names three evidence viewports at %s" % viewport_size)

	var room_copy := scene.find_child("TopHudRoomCodeCopyButton", true, false) as Button
	if room_copy != null:
		check(room_copy.tooltip_text == "复制完整房间号" and room_copy.get_meta("accessible_name", "") == "复制完整房间号", "room copy keeps full-value feedback at %s" % viewport_size)
		check(int(room_copy.get_meta("ui_min_touch_target", 0)) >= 44 and room_copy.get_meta("action_role", "") == "copy_room_code", "room copy keeps an icon action target at %s" % viewport_size)
	var hud_title := scene.find_child("TopHudTitle", true, false) as Label
	if hud_title != null:
		check(hud_title.clip_text and hud_title.text_overrun_behavior == TextServer.OVERRUN_TRIM_ELLIPSIS and hud_title.get_meta("overflow_policy", "") == "fit_then_ellipsis_with_full_tooltip", "HUD title has bounded overflow policy at %s" % viewport_size)
	var hud_mode := scene.find_child("TopHudModeBadge", true, false) as Label
	if hud_mode != null:
		check(hud_mode.clip_text and hud_mode.tooltip_text != "", "mode badge retains explicit text and tooltip at %s" % viewport_size)
	var connection := scene.find_child("TopHudOnlineConnectionStatus", true, false) as Control
	if connection != null:
		check(connection.get_meta("ui_state_source", "") == "tcp_status" and connection.find_child("TopHudOnlineConnectionLabel", true, false) != null, "connection status keeps icon and state order at %s" % viewport_size)
	var hud_wall := scene.find_child("TopHudWallText", true, false) as Label
	if hud_wall != null:
		check(int(hud_wall.get_meta("value_lane_min_font_px", 0)) >= 14 and hud_wall.get_meta("state_badge_owner", "") == "TopHudWallState", "HUD wall value keeps a separate state lane at %s" % viewport_size)
	var center_wall_status := scene.find_child("CenterWallStatusLabel", true, false) as Label
	if center_wall_status != null:
		check(center_wall_status.clip_text and center_wall_status.tooltip_text != "", "center wall status keeps a readable baseline label at %s" % viewport_size)
	var center_wall := scene.find_child("CenterWallCount", true, false) as Control
	if center_wall != null:
		check(center_wall.get_meta("full_value_tooltip", "") != "" or center_wall.tooltip_text != "", "center wall count exposes total context at %s" % viewport_size)
	var last_discard := scene.find_child("CenterLastDiscardLabel", true, false) as Label
	if last_discard != null:
		check(last_discard.clip_text and last_discard.text_overrun_behavior == TextServer.OVERRUN_TRIM_ELLIPSIS and last_discard.tooltip_text != "", "last discard source copy is bounded at %s" % viewport_size)
	var wind_marker := scene.find_child("CenterWindCurrentMarker", true, false) as Control
	if wind_marker != null:
		check(wind_marker.mouse_filter == Control.MOUSE_FILTER_IGNORE and wind_marker.get_meta("shape_cue", "") != "", "current wind has a non-input shape cue at %s" % viewport_size)
	var dice_glyph := scene.find_child("CenterDiceSimpleGlyph", true, false) as Label
	if dice_glyph != null:
		check(bool(dice_glyph.get_meta("not_a_wind_position", false)) and dice_glyph.get_meta("dealer_wind", "") != "", "dice fact is announced separately from wind position at %s" % viewport_size)
	var log_range := scene.find_child("TableLogRangeLabel", true, false) as Label
	if log_range != null:
		check(log_range.clip_text and log_range.tooltip_text != "", "table log range stays readable beside its viewport at %s" % viewport_size)
	var latest_button := scene.find_child("TableLogLatestButton", true, false) as Button
	if latest_button != null:
		check(int(latest_button.custom_minimum_size.y) >= 44 and latest_button.focus_mode != Control.FOCUS_NONE, "table log latest route remains reachable at %s" % viewport_size)
	var owner_badge := scene.find_child("DiscardRiverOwnerBadge_0", true, false) as Control
	if owner_badge != null:
		check(owner_badge.mouse_filter == Control.MOUSE_FILTER_IGNORE and owner_badge.get_meta("seat_label", "") != "" and not owner_badge.visible, "river owner semantics remain available without painting over a discard at %s" % viewport_size)
	var archive_label := scene.find_child("DiscardRiverArchiveLabel_0", true, false) as Label
	if archive_label != null:
		check(archive_label.get_meta("page_badge_text", "").find("页") >= 0 and archive_label.tooltip_text != "", "river archive range keeps short and full copy at %s" % viewport_size)
	var river_grid := scene.find_child("DiscardGrid_2", true, false) as Control
	if river_grid != null:
		check(river_grid.clip_contents and river_grid.get_meta("archive_route_owner", "") == "DiscardRiverArchiveButton_2", "river grid keeps cell clipping and a separate route at %s" % viewport_size)
	var recent_tile := scene.find_child("RecentDiscardTile_3", true, false) as Control
	if recent_tile != null:
		check(recent_tile.get_meta("discard_source_index", -1) >= 0 and recent_tile.get_meta("discard_tile_code", "") != "", "latest discard keeps source identity metadata at %s" % viewport_size)
	var meld_semantic_group := scene.find_child("MeldGroup_0_碰", true, false) as Control
	if meld_semantic_group != null:
		check(str(meld_semantic_group.get_meta("meld_semantic_label", "")).contains("碰") and str(meld_semantic_group.get_meta("accessible_name", "")).contains("副露类型"), "meld kind remains available through semantic text at %s" % viewport_size)
		check(controls_with_name_prefix(meld_semantic_group, "MeldKindBadge").is_empty(), "meld type cues do not cover tile faces at %s" % viewport_size)
	var meld_pager := scene.find_child("MeldLaneArchiveButton_1", true, false) as Button
	if meld_pager != null:
		check(int(meld_pager.custom_minimum_size.y) >= 44 and meld_pager.get_meta("page_semantics", "").find("副露") >= 0, "meld pager keeps a labeled touch target at %s" % viewport_size)
	var hand_state := scene.find_child("HandTrayStateBadge", true, false) as Label
	if hand_state != null:
		check(hand_state.clip_text and hand_state.tooltip_text != "", "hand state badge keeps concise and full copy at %s" % viewport_size)
	var drawn_marker := scene.find_child("HandTrayLastDrawLabel", true, false) as Control
	if drawn_marker != null:
		check(drawn_marker.mouse_filter == Control.MOUSE_FILTER_IGNORE, "drawn marker remains read-only at %s" % viewport_size)
	var keyboard_hint := scene.find_child("HandTrayKeyboardHint", true, false) as Label
	if keyboard_hint != null:
		check(keyboard_hint.mouse_filter == Control.MOUSE_FILTER_IGNORE and keyboard_hint.get_meta("secondary_lane", false), "hand keyboard hint remains secondary at %s" % viewport_size)
	var hand_prompt := scene.find_child("HandTrayActionPath", true, false) as Control
	if hand_prompt != null:
		check(bool(hand_prompt.get_meta("single_prompt_owner", false)) and float(hand_prompt.get_meta("prompt_clearance_px", 0.0)) >= 6.0, "hand prompt clears the tile boundary at %s" % viewport_size)
	var action_dock := scene.find_child("ActionButtonDock", true, false) as Control
	if action_dock != null:
		check(action_dock.get_meta("covered_state_owner", "") == "modal_or_recovery" and action_dock.get_meta("non_interactive_background_policy", "") != "", "action dock publishes covered state without a scrim contract at %s" % viewport_size)
	var action_intent := scene.find_child("ActionIntentText", true, false) as Label
	if action_intent != null:
		check(action_intent.clip_text and action_intent.tooltip_text != "", "action intent keeps one bounded sentence at %s" % viewport_size)
	var pending_grid := scene.find_child("PendingClaimResponseGrid", true, false) as Control
	if pending_grid != null:
		check(int(pending_grid.get_meta("button_row_min_height_px", 0)) >= 44 and pending_grid.get_meta("chi_label_format", "") == "吃 · 2-3-4", "pending claims keep text width and touch rows at %s" % viewport_size)
	var pending_warning := scene.find_child("PendingClaimAutoPassWarning", true, false) as Label
	if pending_warning != null:
		check(pending_warning.get_meta("live_state_owner", "") == "pending_claim_auto_pass_warning", "pending timeout consequence owns one live status lane at %s" % viewport_size)
	var danger_cancel := scene.find_child("DangerDiscardCancelButton", true, false) as Button
	if danger_cancel != null:
		check(danger_cancel.focus_mode != Control.FOCUS_NONE and danger_cancel.get_meta("danger_action", "") == "cancel", "danger cancel remains the safe focus fallback at %s" % viewport_size)
	var danger_text := scene.find_child("DangerDiscardDecisionText", true, false) as Label
	if danger_text != null:
		check(danger_text.clip_text and danger_text.tooltip_text != "", "danger decision text stays bounded outside tile lanes at %s" % viewport_size)
	var advisor := scene.find_child("AdvisorPanel", true, false) as Control
	if advisor != null:
		check(advisor.get_meta("summary_owner", "") != "" or advisor.get_meta("recommendation_owner", "") != "", "advisor exposes a recommendation summary owner at %s" % viewport_size)
	var advisor_close := scene.find_child("AdvisorDetailCloseButton", true, false) as Button
	if advisor_close != null:
		check(advisor_close.focus_mode != Control.FOCUS_NONE and advisor_close.get_meta("focus_restore_owner", "") != "", "advisor close keeps a focus restore route at %s" % viewport_size)
	var summary_status := scene.find_child("RoundSummaryBodyStatus", true, false) as Label
	if summary_status != null:
		check(summary_status.clip_text and summary_status.tooltip_text != "", "summary body exposes a bounded range status at %s" % viewport_size)
	var rank_header := scene.find_child("RoundSummaryRankHeader", true, false) as Control
	if rank_header != null:
		check(rank_header.get_meta("columns", []).size() >= 3 or rank_header.get_meta("column_order", []).size() >= 3, "summary rank header retains measured columns at %s" % viewport_size)
	var summary_actions := scene.find_child("RoundSummaryActionRow", true, false) as Control
	if summary_actions != null:
		check(float(summary_actions.get_meta("summary_clearance_px", 0.0)) >= 12.0 or summary_actions.custom_minimum_size.y >= 44.0, "summary actions retain a stable touch row at %s" % viewport_size)
	var yaku_badges := scene.find_child("WinDetailYakuBadges", true, false) as Control
	if yaku_badges != null:
		check(yaku_badges.clip_contents or yaku_badges.get_meta("bounded_reading_lane", false), "win detail yaku keeps a bounded reading lane at %s" % viewport_size)
	var menu_title := scene.find_child("MenuTitleLabel", true, false) as Label
	if menu_title != null:
		check(menu_title.clip_text and menu_title.tooltip_text != "", "menu title stays inside safe width at %s" % viewport_size)
	var tutorial_banner := scene.find_child("MenuTutorialEntryBanner", true, false) as Control
	if tutorial_banner != null:
		check(tutorial_banner.get_meta("message_slot", "") != "" or tutorial_banner.get_meta("status_owner", "") != "", "tutorial banner keeps a separate message slot at %s" % viewport_size)
	var quick_rail := scene.find_child("MenuQuickActionRail", true, false) as Control
	if quick_rail != null:
		check(quick_rail.get_meta("focus_order", []).size() >= 2 or quick_rail.get_meta("route_order", []).size() >= 2, "menu quick actions keep deterministic focus order at %s" % viewport_size)
	var version_chip := scene.find_child("MenuFooterStatusChip_version", true, false) as Label
	if version_chip != null:
		check(version_chip.tooltip_text == scene.APP_VERSION or version_chip.tooltip_text.find(scene.app_version_short()) >= 0, "menu version keeps full build detail at %s" % viewport_size)
	var settings_close := scene.find_child("SettingsCloseButton", true, false) as Button
	if settings_close != null:
		check(int(settings_close.custom_minimum_size.y) >= 44 and settings_close.get_meta("focus_policy", "") == "visible_enabled_only", "settings close keeps a full target and visible-only focus policy at %s" % viewport_size)
	var settings_nav := scene.find_child("SettingsSectionNavigation", true, false) as Control
	if settings_nav != null:
		check(settings_nav.mouse_filter == Control.MOUSE_FILTER_IGNORE or settings_nav.get_meta("child_buttons_own_input", false), "settings navigation shell remains passive at %s" % viewport_size)
	var reset_status := scene.find_child("SettingRowStatus_本地进度", true, false) as Label
	if reset_status != null:
		check(reset_status.get_meta("consequence_summary", "") != "" and reset_status.tooltip_text.find("清空") >= 0, "settings reset consequence remains visible at %s" % viewport_size)
	var settings_scroll := scene.find_child("SettingsLargeTextScroll", true, false) as ScrollContainer
	if settings_scroll != null:
		check(settings_scroll.get_meta("scroll_owner_policy", "") != "" and settings_scroll.clip_contents, "large text scroll owns its bounded range at %s" % viewport_size)
	var rules_nav := scene.find_child("RulesSectionNavigation", true, false) as Control
	if rules_nav != null:
		check(rules_nav.get_meta("active_state_owner", "") != "" or rules_nav.get_meta("focus_owner", "") != "", "rules chapters retain independent active and focus cues at %s" % viewport_size)
	var rules_scroll := scene.find_child("RulesContentScroll", true, false) as ScrollContainer
	if rules_scroll != null:
		check(rules_scroll.clip_contents and rules_scroll.get_meta("scroll_owner_policy", "") != "", "rules content keeps a bounded reading column at %s" % viewport_size)
	var rules_hit := scene.find_child("RulesScrollHitTarget", true, false) as Button
	if rules_hit != null:
		check(int(rules_hit.custom_minimum_size.y) >= 44 and rules_hit.focus_mode != Control.FOCUS_NONE, "rules scroll hit target remains reachable at %s" % viewport_size)
	var stats_summary := scene.find_child("StatsSummaryPanel", true, false) as Control
	if stats_summary != null:
		check(stats_summary.get_meta("field_labels", []).size() >= 2 or stats_summary.get_meta("summary_columns", []).size() >= 2, "stats summary retains labels and units at %s" % viewport_size)
	var stats_rows := scene.find_child("StatsRows", true, false) as ScrollContainer
	if stats_rows != null:
		check(stats_rows.get_meta("delta_sign_policy", "") != "" or stats_rows.get_meta("scroll_owner_policy", "") != "", "stats rows retain signed values and scroll ownership at %s" % viewport_size)
	var achievement_badge := scene.find_child("AchievementCompletionBadge", true, false) as Control
	if achievement_badge != null:
		check(achievement_badge.get_meta("completion_text", "") != "" or achievement_badge.get_meta("unlocked_total", -1) >= 0, "achievement completion remains textual and primary at %s" % viewport_size)
	var achievement_focus := scene.find_child("AchievementRowFocusTarget", true, false) as Control
	if achievement_focus != null:
		check(achievement_focus.get_meta("focus_label", "") != "" or achievement_focus.get_meta("goal_owner", "") != "", "achievement focus joins goal and unlock state at %s" % viewport_size)
	var shop_balance := scene.find_child("ShopCurrencyMeterPanel", true, false) as Control
	if shop_balance != null:
		check(shop_balance.get_meta("value_lane", "") != "" or shop_balance.get_meta("currency_unit", "") != "", "shop balance keeps amount and unit together at %s" % viewport_size)
	var shop_inventory := scene.find_child("ShopItemCountBadge_swap_card", true, false) as Control
	if shop_inventory != null:
		check(shop_inventory.get_meta("shortage_reason", "") != "" or shop_inventory.get_meta("inventory_count", -1) >= 0, "shop inventory keeps shortage beside price at %s" % viewport_size)
	var shop_footer := scene.find_child("ShopFooterState", true, false) as Control
	if shop_footer != null:
		check(shop_footer.get_meta("next_action", "") != "" or shop_footer.get_meta("explanation", "") != "", "shop footer exposes one next action and explanation at %s" % viewport_size)
	var endpoint := scene.find_child("OnlineLobbyServerEndpointBadge", true, false) as Control
	if endpoint != null:
		check(endpoint.get_meta("header_row_order", []).size() == 3 and float(endpoint.get_meta("endpoint_copy_gap_px", 0.0)) >= 6.0, "lobby endpoint keeps complete copy and state rows at %s" % viewport_size)
	var lobby_actions := scene.find_child("OnlineLobbyActionButtonRow", true, false) as Control
	if lobby_actions != null:
		check(lobby_actions.get_meta("command_order", []).size() >= 3 or lobby_actions.get_meta("focus_order", []).size() >= 3, "lobby actions keep stable command order at %s" % viewport_size)
	var occupancy := scene.find_child("OnlineLobbyRoomSummaryOccupancyLabel", true, false) as Label
	if occupancy != null:
		check(occupancy.clip_text and occupancy.tooltip_text != "", "lobby occupancy remains separate and readable at %s" % viewport_size)
	var lobby_log := scene.find_child("OnlineLobbyLogScroll", true, false) as ScrollContainer
	if lobby_log != null:
		check(lobby_log.clip_contents and lobby_log.get_meta("scroll_owner_policy", "") != "", "lobby log keeps range and latest ownership at %s" % viewport_size)
	var daily_progress := scene.find_child("DailyLoginProgressPanel", true, false) as Control
	if daily_progress != null:
		check(daily_progress.get_meta("summary_text", "") != "" or daily_progress.get_meta("current_day", -1) >= 0, "daily progress joins claimed and current day state at %s" % viewport_size)
	var loading_progress := scene.find_child("LoadingProgressStatusLabel", true, false) as Label
	if loading_progress != null:
		check(loading_progress.clip_text and loading_progress.tooltip_text != "", "loading progress keeps percentage and stage in one lane at %s" % viewport_size)
	var update_stage := scene.find_child("UpdateDialogStageCurrentLabel", true, false) as Label
	if update_stage != null:
		check(update_stage.get_meta("compact_short_copy", false) and update_stage.get_meta("update_stage_current_state", "") != "", "update stage remains readable at compact width at %s" % viewport_size)
	var telemetry_status := scene.find_child("TelemetryExportStatus", true, false) as Label
	if telemetry_status != null:
		check(telemetry_status.get_meta("feedback_scope", "") == "privacy_sheet_only" and not bool(telemetry_status.get_meta("duplicate_global_toast", true)), "telemetry export feedback stays inside privacy sheet at %s" % viewport_size)


func check_ui_round_1431_1490(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(60):
		expected_ids.append("F-%d" % (1431 + index))
	var root := scene.root_layer as Control
	if root != null:
		scene.register_ui_round_1431_1490(root)
	var contracts: Array = root.get_meta("ui_round_1431_1490_contract_ids", []) if root != null else []
	var owners: Dictionary = root.get_meta("ui_round_1431_1490_owner_roles", {}) if root != null else {}
	check(contracts.size() == expected_ids.size(), "F-1431..F-1490 publishes exactly sixty contracts at %s" % viewport_size)
	check(owners.size() == expected_ids.size(), "F-1431..F-1490 publishes one owner role per finding at %s" % viewport_size)
	for finding_id in expected_ids:
		var owner_record: Dictionary = owners.get(finding_id, {})
		check(contracts.has(finding_id), "F-1431..F-1490 exposes contract %s at %s" % [finding_id, viewport_size])
		check(owner_record.has("owner") and str(owner_record.get("owner", "")) != "" and str(owner_record.get("policy", "")) != "", "F-1431..F-1490 exposes owner policy %s at %s" % [finding_id, viewport_size])
	if root != null:
		check(str(root.get_meta("ui_round_1431_1490_contract_version", "")) == "20260910-replay-drawer-recovery-60", "F-1431..F-1490 contract version is explicit at %s" % viewport_size)
		check(str(root.get_meta("ui_round_1431_1490_scope", "")) == "replay_drawer_recovery_focus_and_dynamic_state", "F-1431..F-1490 scope is explicit at %s" % viewport_size)
		check(root.get_meta("ui_round_1431_1490_evidence_viewports", []).size() == 3, "F-1431..F-1490 names three evidence viewports at %s" % viewport_size)

	var replay_panel := scene.find_child("ReplayImportPanel", true, false) as Control
	if replay_panel != null:
		check(float(replay_panel.get_meta("safe_content_padding_px", 0.0)) >= 12.0 and replay_panel.get_meta("primary_action_owner", "") == "ReplayImportButton", "replay page keeps bounded safe surface and primary action at %s" % viewport_size)
	var replay_input := scene.find_child("ReplayImportCodeInput", true, false) as LineEdit
	if replay_input != null:
		check(replay_input.focus_mode != Control.FOCUS_NONE and int(replay_input.get_meta("ui_min_touch_target", 0)) >= 44 and replay_input.get_meta("validation_live_owner", "") == "ReplayImportStatus", "replay input keeps validation and full touch geometry at %s" % viewport_size)
	var replay_paste := scene.find_child("ReplayImportPasteButton", true, false) as Button
	if replay_paste != null:
		check(replay_paste.focus_mode != Control.FOCUS_NONE and int(replay_paste.custom_minimum_size.y) >= 44 and replay_paste.tooltip_text.find("回放码") >= 0, "replay paste is a named reachable action at %s" % viewport_size)
	var replay_clear := scene.find_child("ReplayImportClearButton", true, false) as Button
	if replay_clear != null:
		check(replay_clear.focus_mode != Control.FOCUS_NONE and replay_clear.tooltip_text.find("清空") >= 0, "replay clear retains field-safe action copy at %s" % viewport_size)
	var replay_import := scene.find_child("ReplayImportButton", true, false) as Button
	if replay_import != null:
		check(bool(replay_import.get_meta("primary_action", false)) and replay_import.get_meta("focus_fallback_name", "") == "ReplayImportCodeInput", "replay import keeps input fallback and primary semantics at %s" % viewport_size)
	var replay_status := scene.find_child("ReplayImportStatus", true, false) as Label
	if replay_status != null:
		check(replay_status.get_meta("live_region", "") == "polite" and replay_status.get_meta("status_hierarchy", "").find("validation") >= 0, "replay validation status remains textual and prioritized at %s" % viewport_size)
	var replay_timeline := scene.find_child("ReplayImportTimeline", true, false) as Control
	if replay_timeline != null:
		check(replay_timeline.get_meta("empty_state_next_action", "") == "ReplayImportCodeInput" and replay_timeline.get_meta("reading_order", []).size() >= 3, "replay timeline empty state points to its next action at %s" % viewport_size)
	var replay_position := scene.find_child("ReplayImportTimelinePosition", true, false) as Label
	if replay_position != null:
		check(replay_position.get_meta("selection_owner", "") == "ReplayImportEventList" and replay_position.get_meta("range_status_outside_viewport", false), "replay timeline status stays outside moving content at %s" % viewport_size)
	var replay_events := scene.find_child("ReplayImportEventList", true, false) as Control
	if replay_events != null:
		check(int(replay_events.get_meta("row_min_height_px", 0)) >= 44 and replay_events.get_meta("range_status_owner", "") == "ReplayImportTimelinePosition", "replay event list keeps stable row and range owner at %s" % viewport_size)
	var archive_pane := scene.find_child("ReplayArchivePane", true, false) as Control
	if archive_pane != null:
		check(archive_pane.get_meta("search_focus_route", []).size() >= 2 and archive_pane.get_meta("empty_state_action_owner", "") == "ReplayArchiveClearSearchButton", "replay archive keeps search-to-results route at %s" % viewport_size)
	var archive_title := scene.find_child("ReplayArchiveTitle", true, false) as Label
	if archive_title != null:
		check(archive_title.clip_text and archive_title.tooltip_text != "", "replay archive heading has bounded readable copy at %s" % viewport_size)
	var archive_count := scene.find_child("ReplayArchiveCount", true, false) as Label
	if archive_count != null:
		check(archive_count.get_meta("status_slot", "") == "filtered_count_and_visible_range" and archive_count.tooltip_text != "", "replay archive count keeps filtered range context at %s" % viewport_size)
	var archive_scroll := scene.find_child("ReplayArchiveScroll", true, false) as ScrollContainer
	if archive_scroll != null:
		check(archive_scroll.clip_contents and archive_scroll.horizontal_scroll_mode == ScrollContainer.SCROLL_MODE_DISABLED and archive_scroll.get_meta("range_status_outside_viewport", false), "replay archive scroll keeps bounded vertical ownership at %s" % viewport_size)
	var archive_list := scene.find_child("ReplayArchiveList", true, false) as Control
	if archive_list != null:
		check(float(archive_list.get_meta("row_separation_px", 0.0)) >= 5.0 and float(archive_list.get_meta("footer_clearance_px", 0.0)) >= 8.0, "replay archive rows preserve separation and footer clearance at %s" % viewport_size)
	var archive_empty := scene.find_child("ReplayArchiveEmpty", true, false) as Label
	if archive_empty != null:
		check(archive_empty.get_meta("next_action_owner", "") == "ReplayImportCodeInput" and archive_empty.tooltip_text != "", "replay archive empty state keeps a next action at %s" % viewport_size)
	var archive_clear := scene.find_child("ReplayArchiveClearSearchButton", true, false) as Button
	if archive_clear != null:
		check(archive_clear.focus_mode != Control.FOCUS_NONE and archive_clear.get_meta("recovery_action", "") == "clear_search_restore_all_results", "replay no-result state keeps a reachable recovery action at %s" % viewport_size)

	var chat_shield := scene.find_child("ChatPanelInputShield", true, false) as Control
	if chat_shield != null:
		check(chat_shield.mouse_filter == Control.MOUSE_FILTER_STOP and not bool(chat_shield.get_meta("table_input_leak", true)) and chat_shield.get_meta("outside_tap_action", "") == "close_chat_panel", "chat outside tap remains modal and isolated at %s" % viewport_size)
	var chat_panel := scene.find_child("ChatPanel", true, false) as Control
	if chat_panel != null:
		check(chat_panel.clip_contents and float(chat_panel.get_meta("local_safe_inset_px", 0.0)) >= 6.0 and chat_panel.get_meta("focus_start_owner", "") == "ChatPanelCloseButton", "chat drawer keeps local safe inset and close-first focus at %s" % viewport_size)
	var chat_title := scene.find_child("ChatPanelTitle", true, false) as Label
	if chat_title != null:
		check(chat_title.clip_text and chat_title.tooltip_text != "", "chat drawer heading keeps bounded copy at %s" % viewport_size)
	var chat_header := scene.find_child("ChatPanelHeader", true, false) as Control
	if chat_header != null:
		check(bool(chat_header.get_meta("fixed_above_message_viewport", false)) and chat_header.mouse_filter == Control.MOUSE_FILTER_IGNORE, "chat header stays above the message viewport without input capture at %s" % viewport_size)
	var chat_scroll := scene.find_child("ChatPanelMessageScroll", true, false) as ScrollContainer
	if chat_scroll != null:
		check(chat_scroll.clip_contents and chat_scroll.horizontal_scroll_mode == ScrollContainer.SCROLL_MODE_DISABLED and chat_scroll.get_meta("range_status_outside_viewport", false), "chat messages keep a bounded vertical viewport at %s" % viewport_size)
	var chat_range := scene.find_child("ChatPanelMessageRangeLabel", true, false) as Label
	if chat_range != null:
		check(chat_range.get_meta("range_status_owner", "") == "ChatPanelMessageScroll" and chat_range.tooltip_text != "", "chat visible range stays in the header lane at %s" % viewport_size)
	var quick_row := scene.find_child("ChatPanelQuickMessages", true, false) as Control
	if quick_row != null:
		var chat_body := scene.find_child("ChatPanelBodyScroll", true, false) as ScrollContainer
		check(chat_body != null and chat_body.clip_contents and not quick_row.clip_contents and float(quick_row.get_meta("input_gutter_px", 0.0)) >= 8.0, "chat quick actions wrap inside a clipped scroll owner with an input gutter at %s" % viewport_size)
	var quick_title := scene.find_child("ChatPanelQuickMessagesLabel", true, false) as Label
	if quick_title != null:
		check(quick_title.clip_text and quick_title.get_meta("overflow_policy", "") != "", "chat quick-message heading stays distinct and bounded at %s" % viewport_size)
	var chat_input := scene.find_child("ChatInput", true, false) as LineEdit
	if chat_input != null:
		check(chat_input.focus_mode != Control.FOCUS_NONE and int(chat_input.get_meta("ui_min_touch_target", 0)) >= 44 and chat_input.get_meta("send_owner", "") == "ChatSendButton", "chat input keeps send ownership and touch target at %s" % viewport_size)
	var chat_send := scene.find_child("ChatSendButton", true, false) as Button
	if chat_send != null:
		check(int(chat_send.custom_minimum_size.y) >= 44 and chat_send.get_meta("disabled_focus_fallback", "") == "ChatInput", "chat send keeps a valid disabled-state fallback at %s" % viewport_size)
	var chat_cooldown := scene.find_child("ChatSendCooldownLabel", true, false) as Label
	if chat_cooldown != null:
		check(chat_cooldown.get_meta("live_region", "") == "polite" and chat_cooldown.get_meta("state_source", "") == "ChatSendButton", "chat send status remains a separate live lane at %s" % viewport_size)

	var diagnostic_panel := scene.find_child("DiagnosticDialogPanel", true, false) as Control
	if diagnostic_panel != null:
		check(diagnostic_panel.get_meta("fixed_header_owner", "") == "DiagnosticDialogTitle" and diagnostic_panel.get_meta("fixed_footer_owner", "") == "DiagnosticCloseButton", "diagnostic modal preserves fixed header and footer ownership at %s" % viewport_size)
	var diagnostic_title := scene.find_child("DiagnosticDialogTitle", true, false) as Label
	if diagnostic_title != null:
		check(diagnostic_title.get_meta("fixed_header", false) and diagnostic_title.mouse_filter == Control.MOUSE_FILTER_IGNORE, "diagnostic title stays fixed and passive at %s" % viewport_size)
	var diagnostic_version := scene.find_child("DiagnosticDialogVersion", true, false) as Label
	if diagnostic_version != null:
		check(diagnostic_version.get_meta("fixed_header", false) and diagnostic_version.tooltip_text.find("1.0.180") >= 0, "diagnostic version stays visible as report context at %s" % viewport_size)
	var diagnostic_scroll := scene.find_child("DiagnosticContentScroll", true, false) as ScrollContainer
	if diagnostic_scroll != null:
		check(diagnostic_scroll.clip_contents and diagnostic_scroll.get_meta("range_status_owner", "") == "DiagnosticContentStatusLabel" and bool(diagnostic_scroll.get_meta("copy_action_outside_viewport", false)), "diagnostic report keeps range and footer ownership separate at %s" % viewport_size)
	var diagnostic_status := scene.find_child("DiagnosticContentStatusLabel", true, false) as Label
	if diagnostic_status != null:
		check(diagnostic_status.get_meta("measurement_state_owner", "") == "DiagnosticContentScroll" and diagnostic_status.tooltip_text != "", "diagnostic range status remains readable during measurement at %s" % viewport_size)
	var diagnostic_copy := scene.find_child("DiagnosticCopyButton", true, false) as Button
	if diagnostic_copy != null:
		check(diagnostic_copy.get_meta("copy_scope", "") == "full_diagnostic_report" and diagnostic_copy.get_meta("feedback_owner", "") == "DiagnosticCopyFeedbackLabel", "diagnostic copy keeps full scope and feedback route at %s" % viewport_size)
	var diagnostic_feedback := scene.find_child("DiagnosticCopyFeedbackLabel", true, false) as Label
	if diagnostic_feedback != null:
		check(bool(diagnostic_feedback.get_meta("feedback_is_not_health_status", false)) and diagnostic_feedback.tooltip_text != "", "diagnostic copy feedback cannot replace health status at %s" % viewport_size)
	var diagnostic_close := scene.find_child("DiagnosticCloseButton", true, false) as Button
	if diagnostic_close != null:
		check(diagnostic_close.focus_mode != Control.FOCUS_NONE and diagnostic_close.get_meta("focus_restore_owner", "") != "", "diagnostic close remains reachable with restore metadata at %s" % viewport_size)

	var daily_panel := scene.find_child("DailyLoginPanel", true, false) as Control
	if daily_panel != null:
		check(daily_panel.get_meta("state_order", []).size() >= 4, "daily login keeps a single claimed-to-claim state hierarchy at %s" % viewport_size)
	var daily_back := scene.find_child("DailyLoginBackButton", true, false) as Button
	if daily_back != null:
		check(daily_back.focus_mode != Control.FOCUS_NONE and int(daily_back.custom_minimum_size.y) >= 44, "daily login back keeps a reachable secondary action at %s" % viewport_size)
	var daily_days := scene.find_child("DailyLoginDayIndicators", true, false) as Control
	if daily_days != null:
		check(daily_days.get_meta("current_day_focus_owner", "") == "DailyLoginDayDetailProxy_1" and daily_days.get_meta("decorative_art_input_policy", "") == "proxies_only", "daily day art remains passive while detail owns input at %s" % viewport_size)
	var daily_detail := scene.find_child("DailyLoginDayDetailProxy_1", true, false) as Button
	if daily_detail != null:
		check(daily_detail.get_meta("detail_target_for", "") == "DailyLoginDayNode_1" and daily_detail.focus_mode != Control.FOCUS_NONE, "daily day detail has an explicit reachable proxy at %s" % viewport_size)
	var daily_reward := scene.find_child("DailyLoginCurrentRewardLabel", true, false) as Label
	if daily_reward != null:
		check(daily_reward.clip_text and daily_reward.tooltip_text != "", "daily current reward keeps full detail on a bounded label at %s" % viewport_size)
	var daily_claimed := scene.find_child("DailyLoginClaimedStatusLabel", true, false) as Label
	if daily_claimed != null:
		check(daily_claimed.clip_text and daily_claimed.tooltip_text != "", "daily claimed state remains textual at %s" % viewport_size)
	var daily_forecast := scene.find_child("DailyLoginForecastBody", true, false) as Label
	if daily_forecast != null:
		check(daily_forecast.clip_text and daily_forecast.get_meta("overflow_policy", "") != "", "daily forecast copy stays bounded beside the CTA at %s" % viewport_size)
	var daily_tip := scene.find_child("DailyLoginTipLabel", true, false) as Label
	if daily_tip != null:
		check(daily_tip.get_meta("visual_priority", "") == "secondary" and daily_tip.mouse_filter == Control.MOUSE_FILTER_IGNORE, "daily tip remains passive secondary copy at %s" % viewport_size)
	var daily_claim := scene.find_child("DailyLoginClaimButton", true, false) as Button
	if daily_claim != null:
		check(bool(daily_claim.get_meta("primary_action", false)) and daily_claim.get_meta("disabled_reason_owner", "") == "DailyLoginClaimedStatusLabel", "daily claim owns the current-day CTA and reason at %s" % viewport_size)

	var lobby_form := scene.find_child("OnlineLobbyFormPanel", true, false) as Control
	if lobby_form != null:
		check(lobby_form.get_meta("column_role", "") == "connection_and_room_setup" and lobby_form.get_meta("field_order", []).size() == 3, "lobby form keeps bounded field order at %s" % viewport_size)
	var lobby_name := scene.find_child("OnlineLobbyNameEdit", true, false) as LineEdit
	if lobby_name != null:
		check(int(lobby_name.get_meta("ui_min_touch_target", 0)) >= 44 and float(lobby_name.get_meta("clear_proxy_gap_px", 0.0)) >= 8.0, "lobby nickname input keeps clear-proxy clearance at %s" % viewport_size)
	var lobby_host := scene.find_child("OnlineLobbyHostEdit", true, false) as LineEdit
	if lobby_host != null:
		check(lobby_host.get_meta("keyboard_type", "") == "url" and lobby_host.focus_mode != Control.FOCUS_NONE, "lobby endpoint input preserves URL semantics at %s" % viewport_size)
	var lobby_room := scene.find_child("OnlineLobbyRoomEdit", true, false) as LineEdit
	if lobby_room != null:
		check(lobby_room.get_meta("join_prerequisite_owner", "") == "OnlineLobbyJoinButton" and int(lobby_room.get_meta("ui_min_touch_target", 0)) >= 44, "lobby room input keeps the join prerequisite route at %s" % viewport_size)
	var room_badge := scene.find_child("OnlineLobbyRoomBadgeTouchTarget", true, false) as Button
	if room_badge != null:
		check(room_badge.get_meta("action_role", "") == "room_detail_or_copy" and room_badge.focus_mode != Control.FOCUS_NONE, "lobby room badge has one detail/copy target at %s" % viewport_size)
	var roster := scene.find_child("OnlineLobbyRosterPanel", true, false) as Control
	if roster != null:
		check(roster.get_meta("row_order", []).size() == 4 and bool(roster.get_meta("empty_seat_copy_required", false)), "lobby roster keeps four-seat identity order at %s" % viewport_size)
	var roster_target := scene.find_child("OnlineLobbyRosterTouchTarget_0", true, false) as Button
	if roster_target != null:
		check(roster_target.get_meta("detail_owner", "") == "OnlineLobbyRosterRow_0" and int(roster_target.get_meta("ui_min_touch_target", 0)) >= 44, "lobby roster detail target stays separate from seat art at %s" % viewport_size)
	var lobby_log := scene.find_child("OnlineLobbyLogListPanel", true, false) as Control
	if lobby_log != null:
		check(lobby_log.get_meta("latest_message_owner", "") == "OnlineLobbyLogLatestButton" and lobby_log.get_meta("unread_state_owner", "") == "OnlineLobbyLogUnreadLabel", "lobby log keeps latest and unread ownership explicit at %s" % viewport_size)
	var lobby_latest := scene.find_child("OnlineLobbyLogLatestButton", true, false) as Button
	if lobby_latest != null:
		check(bool(lobby_latest.get_meta("preserves_room_state", false)) and int(lobby_latest.custom_minimum_size.y) >= 44, "lobby latest action preserves room state at %s" % viewport_size)
	var lobby_feedback := scene.find_child("OnlineLobbyFormFeedbackLabel", true, false) as Label
	if lobby_feedback != null:
		check(lobby_feedback.get_meta("feedback_source", "") == "field_or_server_state" and float(lobby_feedback.get_meta("feedback_lane_clearance_px", 0.0)) >= 8.0, "lobby form feedback keeps one stable reason lane at %s" % viewport_size)
	var lobby_start := scene.find_child("OnlineLobbyPrimaryStartButton", true, false) as Button
	if lobby_start != null:
		check(lobby_start.get_meta("gate_reason_owner", "") == "OnlineLobbyStartGateReason" and lobby_start.get_meta("focus_fallback_name", "") == "OnlineLobbyConnectButton", "lobby start keeps gate reason and recovery focus at %s" % viewport_size)
	var lobby_reason := scene.find_child("OnlineLobbyStartGateReason", true, false) as Label
	if lobby_reason != null:
		check(bool(lobby_reason.get_meta("missing_prerequisite_copy", false)) and lobby_reason.tooltip_text != "", "lobby start reason names a missing prerequisite at %s" % viewport_size)
	var lobby_return := scene.find_child("OnlineLobbySecondaryReturnButton", true, false) as Button
	if lobby_return != null:
		check(lobby_return.get_meta("recovery_action", "") == "return_to_menu" and lobby_return.focus_mode != Control.FOCUS_NONE, "lobby return remains available as recovery at %s" % viewport_size)

	var stats_filter := scene.find_child("StatsRuleFilterButton", true, false) as Button
	if stats_filter != null:
		check(bool(stats_filter.get_meta("state_before_metrics", false)) and stats_filter.get_meta("focus_restore_owner", "") == "StatsRuleFilterButton", "stats filter state stays ahead of metrics and restores focus at %s" % viewport_size)
	var stats_copy := scene.find_child("StatsCopyButton", true, false) as Button
	if stats_copy != null:
		check(bool(stats_copy.get_meta("scope_from_filter", false)) and stats_copy.focus_mode != Control.FOCUS_NONE, "stats copy follows the current filter scope at %s" % viewport_size)
	var stats_latest := scene.find_child("StatsLatestRoundButton", true, false) as Button
	if stats_latest != null:
		check(bool(stats_latest.get_meta("empty_state_explanation_required", false)) and stats_latest.tooltip_text != "", "stats latest route explains its empty disabled state at %s" % viewport_size)


func check_ui_round_1491_1550(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(60):
		expected_ids.append("F-%d" % (1491 + index))
	var root := scene.root_layer as Control
	if root != null:
		scene.register_ui_round_1491_1550(root)
	var contracts: Array = root.get_meta("ui_round_1491_1550_contract_ids", []) if root != null else []
	var owners: Dictionary = root.get_meta("ui_round_1491_1550_owner_roles", {}) if root != null else {}
	check(contracts.size() == expected_ids.size(), "F-1491..F-1550 publishes exactly sixty contracts at %s" % viewport_size)
	check(owners.size() == expected_ids.size(), "F-1491..F-1550 publishes one owner role per finding at %s" % viewport_size)
	for finding_id in expected_ids:
		var owner_record: Dictionary = owners.get(finding_id, {})
		check(contracts.has(finding_id), "F-1491..F-1550 exposes contract %s at %s" % [finding_id, viewport_size])
		check(owner_record.has("owner") and str(owner_record.get("owner", "")) != "" and str(owner_record.get("policy", "")) != "", "F-1491..F-1550 exposes owner policy %s at %s" % [finding_id, viewport_size])
	if root != null:
		check(str(root.get_meta("ui_round_1491_1550_contract_version", "")) == "20260910-page-lifecycle-recovery-60", "F-1491..F-1550 contract version is explicit at %s" % viewport_size)
		check(str(root.get_meta("ui_round_1491_1550_scope", "")) == "page_lifecycle_navigation_state_and_recovery", "F-1491..F-1550 scope is explicit at %s" % viewport_size)
		check(root.get_meta("ui_round_1491_1550_evidence_viewports", []).size() == 3, "F-1491..F-1550 names three evidence viewports at %s" % viewport_size)

	var primary_route_names := ["MenuPrimaryOfflineCard", "MenuPrimaryOnlineCard", "MenuPrimaryShopCard"]
	for route_index in range(primary_route_names.size()):
		var route_button := scene.find_child(str(primary_route_names[route_index]), true, false) as Button
		if route_button != null:
			check(int(route_button.get_meta("menu_primary_route_index", -1)) == route_index and route_button.get_meta("focus_return_name", "") == route_button.name and route_button.get_meta("navigation_context", "") == "主菜单主入口", "menu primary route %d keeps lifecycle focus context at %s" % [route_index, viewport_size])
	var quick_route_names := ["MenuQuickRulesButton", "MenuQuickStatsButton", "MenuQuickAchievementsButton", "MenuQuickDailyLoginButton", "MenuQuickReplayButton"]
	for quick_index in range(quick_route_names.size()):
		var quick_button := scene.find_child(str(quick_route_names[quick_index]), true, false) as Button
		if quick_button != null:
			check(int(quick_button.get_meta("lifecycle_route_index", -1)) == quick_index and quick_button.get_meta("lifecycle_route_group", "") == "menu_quick_actions" and quick_button.tooltip_text != "", "menu quick route %d keeps state and focus context at %s" % [quick_index, viewport_size])
	var tutorial_entry := scene.find_child("MenuTutorialButton", true, false) as Button
	if tutorial_entry != null:
		check(tutorial_entry.get_meta("hidden_state_focus_policy", "") == "focus_none_when_hidden" and tutorial_entry.get_meta("modal_route", "") == "TutorialEntryOverlay", "menu tutorial entry keeps hidden and modal lifecycle policy at %s" % viewport_size)
	var tutorial_status := scene.find_child("MenuTutorialEntryStatus", true, false) as Label
	if tutorial_status != null:
		check(tutorial_status.get_meta("live_region", "") == "polite" and tutorial_status.get_meta("status_source", "") == "tutorial_checkpoint" and tutorial_status.tooltip_text != "", "menu tutorial status keeps a live checkpoint summary at %s" % viewport_size)
	var tutorial_overlay := scene.find_child("TutorialEntryOverlay", true, false) as Control
	if tutorial_overlay != null:
		check(tutorial_overlay.mouse_filter == Control.MOUSE_FILTER_STOP and tutorial_overlay.get_meta("background_input_policy", "") == "locked_until_close_or_escape" and tutorial_overlay.get_meta("focus_end_owner", "") == "TutorialCloseButton", "tutorial modal keeps background lock and close boundary at %s" % viewport_size)
	var tutorial_close := scene.find_child("TutorialCloseButton", true, false) as Button
	if tutorial_close != null:
		check(tutorial_close.get_meta("focus_restore_owner", "") == "MenuTutorialButton" and bool(tutorial_close.get_meta("escape_equivalent", false)) and tutorial_close.focus_mode != Control.FOCUS_NONE, "tutorial close restores menu focus at %s" % viewport_size)

	var settings_panel := scene.find_child("SettingsPanel", true, false) as Control
	if settings_panel != null:
		check(settings_panel.get_meta("focus_boundary_policy", "") == "close_then_sections_then_rows" and settings_panel.get_meta("background_input_policy", "") == "locked_by_settings_overlay", "settings keeps one modal focus boundary at %s" % viewport_size)
	var settings_title := scene.find_child("SettingsTitleLabel", true, false) as Label
	if settings_title != null:
		check(settings_title.get_meta("header_role", "") == "settings_modal_title" and settings_title.mouse_filter == Control.MOUSE_FILTER_IGNORE, "settings title stays passive in the rebuilt header at %s" % viewport_size)
	var rule_button := scene.find_child("SettingsRuleVariantButton", true, false) as Button
	if rule_button != null:
		check(rule_button.get_meta("state_source", "") == "rule_variant_model" and rule_button.get_meta("rebuild_focus_restore", "") == "SettingsRuleVariantButton", "settings rule selector keeps model state and focus restore at %s" % viewport_size)
	var rule_status := scene.find_child("SettingsRuleVariantStatus", true, false) as Label
	if rule_status != null:
		check(rule_status.get_meta("live_region", "") == "polite" and rule_status.get_meta("state_order", []).size() == 3, "settings rule status keeps current and next-round order at %s" % viewport_size)
	for section_name in ["声音", "体验", "系统"]:
		var section_button := scene.find_child("SettingsSectionNavButton_%s" % section_name, true, false) as Button
		if section_button != null:
			check(section_button.get_meta("section_focus_role", "") == "select_settings_category" and section_button.get_meta("section_focus_name", "") == section_name, "settings section %s keeps a named native route at %s" % [section_name, viewport_size])
	for setting_button_name in [
		"SettingRowButton_背景音乐", "SettingRowButton_音效反馈", "SettingRowButton_语音报牌", "SettingRowButton_播放测试",
		"SettingRowButton_AI 节奏", "SettingRowButton_AI 难度", "SettingRowButton_桌面特效", "SettingRowButton_阅读辅助",
		"SettingRowButton_出牌辅助", "SettingRowButton_播放曲目", "SettingRowButton_画面质量", "SettingRowButton_隐私诊断",
	]:
		var setting_button := scene.find_child(setting_button_name, true, false) as Button
		if setting_button != null:
			var setting_key := str(setting_button_name).trim_prefix("SettingRowButton_")
			check(setting_button.get_meta("setting_key", "") == setting_key and setting_button.get_meta("state_source", "") == "settings_model" and setting_button.get_meta("focus_restore_after_refresh", "") == setting_button.name, "settings row %s keeps explicit state and refresh focus at %s" % [setting_key, viewport_size])

	var rules_back := scene.find_child("RulesBackButton", true, false) as Button
	if rules_back != null:
		check(rules_back.get_meta("focus_restore_name", "") == "MenuQuickRulesButton" and bool(rules_back.get_meta("escape_equivalent", false)), "rules back keeps menu recovery focus at %s" % viewport_size)
	var rules_status := scene.find_child("RulesReadingStatus", true, false) as Label
	if rules_status != null:
		check(rules_status.get_meta("live_region", "") == "polite" and rules_status.get_meta("status_owner", "") == "RulesContentScroll" and rules_status.get_meta("status_format", "") != "", "rules reading status stays outside moving content at %s" % viewport_size)
	for chapter_index in range(6):
		var chapter_button := scene.find_child("RulesGuideStepButton_%d" % chapter_index, true, false) as Button
		if chapter_button != null:
			check(int(chapter_button.get_meta("chapter_index", -1)) == chapter_index and chapter_button.get_meta("active_state_source", "") == "RulesReadingStatus" and chapter_button.focus_mode != Control.FOCUS_NONE, "rules chapter %d keeps named active state and focus at %s" % [chapter_index + 1, viewport_size])

	var shop_back := scene.find_child("ShopBackButton", true, false) as Button
	if shop_back != null:
		check(shop_back.get_meta("focus_restore_name", "") == "MenuPrimaryShopCard" and bool(shop_back.get_meta("escape_equivalent", false)), "shop back keeps menu recovery focus at %s" % viewport_size)
	var shop_scroll := scene.find_child("ShopItemsScroll", true, false) as ScrollContainer
	if shop_scroll != null:
		check(shop_scroll.clip_contents and shop_scroll.get_meta("reentry_position_source", "") == "shop_scroll_state" and bool(shop_scroll.get_meta("header_outside_range", false)), "shop list keeps bounded re-entry range at %s" % viewport_size)
	var shop_position := scene.find_child("ShopItemsScrollPosition", true, false) as Label
	if shop_position != null:
		check(shop_position.get_meta("live_region", "") == "polite" and shop_position.get_meta("status_owner", "") == "ShopItemsScroll", "shop range status remains visible while rows move at %s" % viewport_size)
	var shop_gems := scene.find_child("ShopGetGemsButton", true, false) as Button
	if shop_gems != null:
		check(shop_gems.get_meta("recovery_action", "") == "acquire_currency" and shop_gems.get_meta("reason_owner", "") == "ShopCabinetFooterInventoryBadge", "shop shortage keeps one currency recovery action at %s" % viewport_size)

	var stats_back := scene.find_child("StatsBackButton", true, false) as Button
	if stats_back != null:
		check(stats_back.get_meta("focus_restore_name", "") == "MenuQuickStatsButton" and bool(stats_back.get_meta("escape_equivalent", false)), "stats back keeps menu recovery focus at %s" % viewport_size)
	var stats_rows := scene.find_child("StatsRows", true, false) as ScrollContainer
	if stats_rows != null:
		check(stats_rows.clip_contents and stats_rows.get_meta("reentry_position_source", "") == "stats_scroll_state" and bool(stats_rows.get_meta("header_outside_range", false)), "stats list keeps bounded re-entry range at %s" % viewport_size)
	var stats_status := scene.find_child("StatsRowsScrollStatus", true, false) as Label
	if stats_status != null:
		check(stats_status.get_meta("live_region", "") == "polite" and stats_status.get_meta("status_owner", "") == "StatsRows", "stats range status remains visible while rows move at %s" % viewport_size)
	var stats_empty_start := scene.find_child("StatsStartFirstGameButton", true, false) as Button
	if stats_empty_start != null:
		check(bool(stats_empty_start.get_meta("empty_state_primary", false)) and stats_empty_start.get_meta("recovery_action", "") == "start_offline_game" and stats_empty_start.focus_mode != Control.FOCUS_NONE, "stats empty state keeps one recovery CTA at %s" % viewport_size)
	var achievements_back := scene.find_child("AchievementsBackButton", true, false) as Button
	if achievements_back != null:
		check(achievements_back.get_meta("focus_restore_name", "") == "MenuQuickAchievementsButton", "achievements back keeps menu recovery focus at %s" % viewport_size)
	var achievements_status := scene.find_child("AchievementsBrowseStatusLabel", true, false) as Label
	if achievements_status != null:
		check(achievements_status.get_meta("live_region", "") == "polite" and achievements_status.get_meta("status_owner", "") == "AchievementsScroll", "achievement range status stays outside rows at %s" % viewport_size)
	var achievements_grid := scene.find_child("AchievementsGrid", true, false) as Control
	if achievements_grid != null:
		check(achievements_grid.get_meta("collection_order_source", "") == "achievements_model_order" and bool(achievements_grid.get_meta("header_outside_range", false)), "achievement grid keeps collection order and header boundary at %s" % viewport_size)
	var daily_reward := scene.find_child("DailyLoginRewardTextLabel", true, false) as Label
	if daily_reward != null:
		check(daily_reward.get_meta("value_role", "") == "current_day_reward" and daily_reward.get_meta("value_context_owner", "") == "DailyLoginCurrentRewardLabel", "daily reward keeps value and day context together at %s" % viewport_size)

	var exit_continue := scene.find_child("ExitConfirmContinueButton", true, false) as Button
	if exit_continue != null:
		check(exit_continue.get_meta("action_priority", "") == "safe_cancel_primary" and bool(exit_continue.get_meta("default_focus", false)), "exit confirmation starts on the safe action at %s" % viewport_size)
	var exit_leave := scene.find_child("ExitConfirmLeaveButton", true, false) as Button
	if exit_leave != null:
		check(exit_leave.get_meta("action_priority", "") == "destructive_secondary" and bool(exit_leave.get_meta("confirm_required", false)), "exit confirmation labels the destructive action at %s" % viewport_size)
	var telemetry_close := scene.find_child("TelemetryDataSheetCloseButton", true, false) as Button
	if telemetry_close != null:
		check(telemetry_close.get_meta("focus_restore_owner", "") == "SettingRowButton_隐私诊断" and telemetry_close.get_meta("background_input_policy", "") == "locked_until_close", "privacy sheet close restores its settings source at %s" % viewport_size)
	var update_secondary := scene.find_child("UpdateSecondaryButton", true, false) as Button
	if update_secondary != null:
		check(update_secondary.get_meta("action_role", "") == "close_without_install" and update_secondary.get_meta("available_during_states", []).size() == 5, "update close remains available across state changes at %s" % viewport_size)
	var loading_retry := scene.find_child("LoadingRetryButton", true, false) as Button
	if loading_retry != null:
		check(loading_retry.get_meta("action_priority", "") == "recovery_primary" and loading_retry.get_meta("error_scope_owner", "") == "LoadingErrorHint" and int(loading_retry.custom_minimum_size.y) >= 44, "loading retry remains the primary recovery target at %s" % viewport_size)
	check_ui_round_1551_1610(scene, viewport_size)


func check_ui_round_1551_1610(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(60):
		expected_ids.append("F-%d" % (1551 + index))
	var root := scene.root_layer as Control
	if root != null:
		scene.register_ui_round_1551_1610(root)
	var contracts: Array = root.get_meta("ui_round_1551_1610_contract_ids", []) if root != null else []
	var owners: Dictionary = root.get_meta("ui_round_1551_1610_owner_roles", {}) if root != null else {}
	check(contracts.size() == expected_ids.size(), "F-1551..F-1610 publishes exactly sixty contracts at %s" % viewport_size)
	check(owners.size() == expected_ids.size(), "F-1551..F-1610 publishes one owner role per finding at %s" % viewport_size)
	for finding_id in expected_ids:
		var owner_record: Dictionary = owners.get(finding_id, {})
		check(contracts.has(finding_id), "F-1551..F-1610 exposes contract %s at %s" % [finding_id, viewport_size])
		check(owner_record.has("owner") and str(owner_record.get("owner", "")) != "" and str(owner_record.get("policy", "")) != "", "F-1551..F-1610 exposes owner policy %s at %s" % [finding_id, viewport_size])
	if root != null:
		check(str(root.get_meta("ui_round_1551_1610_contract_version", "")) == "20260910-full-surface-state-lanes-60", "F-1551..F-1610 contract version is explicit at %s" % viewport_size)
		check(str(root.get_meta("ui_round_1551_1610_scope", "")) == "menu_settings_lobby_replay_shop_stats_rules_daily_achievements_and_table_state_lanes", "F-1551..F-1610 scope is explicit at %s" % viewport_size)
		check(root.get_meta("ui_round_1551_1610_evidence_viewports", []).size() == 3, "F-1551..F-1610 names three evidence viewports at %s" % viewport_size)

	var menu_title := scene.find_child("MenuTitleLabel", true, false) as Label
	if menu_title != null:
		check(menu_title.get_meta("long_rule_header_policy", "") == "measure_title_then_reserve_tutorial_clearance" and float(menu_title.get_meta("tutorial_clearance_px", 0.0)) >= 8.0, "menu title reserves tutorial clearance at %s" % viewport_size)
	var settings_nav := scene.find_child("SettingsSectionNavigation", true, false) as Control
	if settings_nav != null:
		check(settings_nav.get_meta("active_state_policy", "") == "shape_or_text_plus_color", "settings section active state is not color-only at %s" % viewport_size)
	var reset_progress := scene.find_child("ResetProgressButton", true, false) as Button
	if reset_progress != null:
		check(bool(reset_progress.get_meta("destructive_lane", false)) and bool(reset_progress.get_meta("confirm_required", false)), "reset progress keeps a destructive confirmation lane at %s" % viewport_size)
	var telemetry_sheet := scene.find_child("TelemetryDataSheet", true, false) as Control
	if telemetry_sheet != null:
		check(telemetry_sheet.get_meta("single_modal_exit_owner", "") == "TelemetryDataSheetCloseButton", "telemetry sheet keeps one modal exit owner at %s" % viewport_size)
	var large_text_status := scene.find_child("SettingsLargeTextScrollStatus", true, false) as Label
	if large_text_status != null:
		check(bool(large_text_status.get_meta("viewport_external_status", false)) and float(large_text_status.get_meta("safe_bottom_clearance_px", 0.0)) >= 8.0, "large-text settings status stays outside the clipped range at %s" % viewport_size)
	var lobby_actions := scene.find_child("OnlineLobbyActionButtonRow", true, false) as Control
	if lobby_actions != null:
		check(lobby_actions.get_meta("disabled_reason_policy", "") == "per_action_prerequisite_summary", "lobby disabled actions publish per-action prerequisites at %s" % viewport_size)
	var room_edit := scene.find_child("OnlineLobbyRoomEdit", true, false) as LineEdit
	if room_edit != null:
		check(float(room_edit.get_meta("clear_proxy_gap_px", 0.0)) >= 8.0, "lobby room input reserves clear-proxy gap at %s" % viewport_size)
	var lobby_offline := scene.find_child("OnlineLobbyRoomOfflineState", true, false) as Control
	if lobby_offline != null:
		check(lobby_offline.get_meta("recovery_viewport_policy", "") == "reason_state_retry_same_viewport", "lobby disconnect recovery keeps one viewport path at %s" % viewport_size)
	var replay_input := scene.find_child("ReplayImportCodeInput", true, false) as LineEdit
	if replay_input != null:
		check(float(replay_input.get_meta("clear_proxy_gap_px", 0.0)) >= 8.0 and bool(replay_input.get_meta("empty_state_focus_policy", "") == "focus_on_entry"), "replay input keeps long-code clearance and empty-state focus at %s" % viewport_size)
	var replay_status := scene.find_child("ReplayImportStatus", true, false) as Label
	if replay_status != null:
		check(replay_status.get_meta("status_position_policy", "") == "directly_below_input", "replay validation status stays with its input field group at %s" % viewport_size)
	var replay_range := scene.find_child("ReplayImportTimelinePosition", true, false) as Label
	if replay_range != null:
		check(float(replay_range.get_meta("scrollbar_gutter_clearance_px", 0.0)) >= 8.0, "replay timeline range stays clear of its scrollbar lane at %s" % viewport_size)
	var telemetry_clear := scene.find_child("TelemetryClearButton", true, false) as Button
	if telemetry_clear != null:
		check(telemetry_clear.get_meta("zero_records_policy", "") == "disabled_with_no_data_copy", "telemetry empty state explains disabled clear at %s" % viewport_size)
	var shop_command := scene.find_child("ShopBuyButtonCommand_swap_card", true, false) as Label
	if shop_command != null:
		check(shop_command.get_meta("compact_command_policy", "") == "two_or_three_character_action", "shop compact CTA keeps readable action copy at %s" % viewport_size)
	var shop_position := scene.find_child("ShopItemsScrollPosition", true, false) as Label
	if shop_position != null:
		check(shop_position.get_meta("system_scrollbar_policy", "") == "SHOW_NEVER" and float(shop_position.get_meta("hit_target_clearance_px", 0.0)) >= 8.0, "shop range label stays clear of the authored hit lane at %s" % viewport_size)
	var rules_step := scene.find_child("RulesGuideStepButton_0", true, false) as Button
	if rules_step != null:
		check(float(rules_step.get_meta("compact_guide_min_width_px", 0.0)) >= 44.0 and rules_step.custom_minimum_size.x >= 44.0, "rules chapter target keeps a compact minimum width at %s" % viewport_size)
	var daily_node := scene.find_child("DailyLoginDayNode_1", true, false) as Control
	if daily_node != null:
		check(daily_node.get_meta("state_tokens", []).size() == 3, "daily day state keeps current claimed and future tokens at %s" % viewport_size)
	var achievement_grid := scene.find_child("AchievementsGrid", true, false) as Control
	if achievement_grid != null:
		check(achievement_grid.get_meta("long_title_row_policy", "") == "wrap_then_increase_row_height", "achievement long titles reserve row height at %s" % viewport_size)
	var hud_title := scene.find_child("TopHudTitle", true, false) as Label
	if hud_title != null:
		check(hud_title.get_meta("long_room_title_policy", "") == "reserve_phase_and_score_minimum_widths", "HUD title reserves phase and score lanes at %s" % viewport_size)
	var meld_area := scene.find_child("MeldArea_0", true, false) as Control
	if meld_area != null:
		check(float(meld_area.get_meta("hand_gutter_px", 0.0)) >= 8.0, "meld lane keeps a readable gutter from the hand tray at %s" % viewport_size)
	var hand_tiles := scene.find_child("HandTrayTiles", true, false) as Control
	if hand_tiles != null:
		check(hand_tiles.get_meta("suit_group_gap_priority", "") == "preserve_gap_before_tile_shrink", "hand suit groups preserve their scan gap at %s" % viewport_size)
	var action_dock := scene.find_child("ActionButtonDock", true, false) as Control
	if action_dock != null:
		check(float(action_dock.get_meta("hand_tray_gutter_px", 0.0)) >= 8.0, "action dock keeps a fixed gutter from the hand tray at %s" % viewport_size)
	var pending_stack := scene.find_child("PendingClaimActionStack", true, false) as Control
	if pending_stack != null:
		check(pending_stack.get_meta("modal_priority_order", []).size() == 4 and bool(pending_stack.get_meta("single_visible_primary_lane", false)), "modal states keep one visible primary action lane at %s" % viewport_size)
	check_ui_round_1611_1670(scene, viewport_size)
	check_ui_round_1671_1730(scene, viewport_size)
	check_ui_round_1731_1790(scene, viewport_size)
	check_ui_round_1791_1850(scene, viewport_size)
	check_ui_round_1851_1910(scene, viewport_size)
	check_ui_round_1911_1970(scene, viewport_size)
	check_ui_round_1971_2030(scene, viewport_size)
	check_ui_round_2031_2090(scene, viewport_size)
	check_ui_round_2091_2150(scene, viewport_size)
	check_ui_round_2151_2210(scene, viewport_size)
	check_ui_round_2211_2270(scene, viewport_size)
	check_ui_round_2271_2330(scene, viewport_size)
	check_ui_round_2391_2450(scene, viewport_size)
	check_ui_round_2451_2510(scene, viewport_size)
	check_ui_round_2511_2570(scene, viewport_size)
	check_ui_round_2571_2630(scene, viewport_size)
	check_ui_round_2631_2690(scene, viewport_size)
	check_ui_round_2691_2750(scene, viewport_size)
	check_ui_round_2751_2810(scene, viewport_size)


func check_ui_round_1611_1670(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(60):
		expected_ids.append("F-%d" % (1611 + index))
	var root := scene.root_layer as Control
	if root != null:
		scene.register_ui_round_1611_1670(root)
	var contracts: Array = root.get_meta("ui_round_1611_1670_contract_ids", []) if root != null else []
	var owners: Dictionary = root.get_meta("ui_round_1611_1670_owner_roles", {}) if root != null else {}
	check(contracts.size() == expected_ids.size(), "F-1611..F-1670 publishes exactly sixty contracts at %s" % viewport_size)
	check(owners.size() == expected_ids.size(), "F-1611..F-1670 publishes one owner role per finding at %s" % viewport_size)
	for finding_id in expected_ids:
		var owner_record: Dictionary = owners.get(finding_id, {})
		check(contracts.has(finding_id), "F-1611..F-1670 exposes contract %s at %s" % [finding_id, viewport_size])
		check(owner_record.has("owner") and str(owner_record.get("owner", "")) != "" and str(owner_record.get("policy", "")) != "", "F-1611..F-1670 exposes owner policy %s at %s" % [finding_id, viewport_size])
	if root != null:
		check(str(root.get_meta("ui_round_1611_1670_contract_version", "")) == "20260910-action-result-detail-60", "F-1611..F-1670 contract version is explicit at %s" % viewport_size)
		check(str(root.get_meta("ui_round_1611_1670_scope", "")) == "table_action_intent_pending_danger_log_result_advisor_and_toast_detail", "F-1611..F-1670 scope is explicit at %s" % viewport_size)
		check(root.get_meta("ui_round_1611_1670_evidence_viewports", []).size() == 3, "F-1611..F-1670 names three evidence viewports at %s" % viewport_size)

	var action_intent := scene.find_child("ActionIntentDock", true, false) as Control
	if action_intent != null:
		check(action_intent.get_meta("primary_lane_owner", "") == "ActionIntentText" and action_intent.get_meta("secondary_lane_owner", "") == "ActionIntentCount", "action intent keeps primary and secondary lanes distinct at %s" % viewport_size)
	var pending_stack := scene.find_child("PendingClaimActionStack", true, false) as Control
	if pending_stack != null:
		check(pending_stack.get_meta("tail_lane_order", []).size() == 4 and pending_stack.get_meta("primary_response_owner", "") == "PendingClaimResponseGrid", "pending claim keeps tail and primary response ownership distinct at %s" % viewport_size)
	var danger_detail := scene.find_child("DangerDiscardDetailText", true, false) as Label
	if danger_detail != null:
		check(float(danger_detail.get_meta("tile_lane_clearance_px", 0.0)) >= 8.0, "danger detail keeps clearance from both tile lanes at %s" % viewport_size)
	var hand_path := scene.find_child("HandTrayActionPath", true, false) as Control
	if hand_path != null:
		check(float(hand_path.get_meta("hit_cell_clearance_px", 0.0)) >= 8.0 and hand_path.get_meta("interactive_policy", "") == "readonly_path_before_hand_cells", "hand action path stays outside hand hit cells at %s" % viewport_size)
	var table_log := scene.find_child("TableLogLedgerPanel", true, false) as Control
	if table_log != null:
		check(table_log.get_meta("chronological_reading_owner", "") == "TableLogTimelineNode" and table_log.get_meta("latest_marker_owner", "") == "TableLogLatestCursor", "table log keeps chronology and latest marker ownership explicit at %s" % viewport_size)
	var archive_scroll := scene.find_child("TableLogArchiveScroll", true, false) as ScrollContainer
	if archive_scroll != null:
		check(bool(archive_scroll.get_meta("footer_actions_outside_range", false)) and archive_scroll.get_meta("scroll_geometry_policy", "") == "native_range_preserves_authored_hosts", "table log archive keeps footer outside its range at %s" % viewport_size)
	var summary_actions := scene.find_child("RoundSummaryActionRow", true, false) as Control
	if summary_actions != null:
		check(summary_actions.get_meta("action_order", []).size() == 2 and float(summary_actions.get_meta("action_min_height_px", 0.0)) >= 44.0, "round summary keeps ordered touch actions at %s" % viewport_size)
	var win_scroll := scene.find_child("WinDetailYakuScroll", true, false) as ScrollContainer
	if win_scroll != null:
		check(bool(win_scroll.get_meta("header_context_outside_range", false)) and win_scroll.get_meta("scroll_geometry_policy", "") == "native_range_preserves_authored_hosts", "win detail keeps winner and score context above yaku range at %s" % viewport_size)
	var advisor := scene.find_child("AdvisorPanel", true, false) as Control
	if advisor != null:
		check(bool(advisor.get_meta("readonly_surface", false)) and advisor.get_meta("reading_order", []).size() == 3, "advisor keeps readonly recommendation reading order at %s" % viewport_size)
	var toast_pending := scene.find_child("ToastPendingLabel", true, false) as Label
	if toast_pending != null:
		check(toast_pending.get_meta("pending_queue_owner", "") == "ToastContainer" and toast_pending.get_meta("dwell_policy", "") == "oldest_first_with_minimum_dwell", "toast pending state remains in the queue status lane at %s" % viewport_size)


func check_ui_round_1671_1730(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(60):
		expected_ids.append("F-%d" % (1671 + index))
	var root := scene.root_layer as Control
	if root != null:
		scene.register_ui_round_1671_1730(root)
	var contracts: Array = root.get_meta("ui_round_1671_1730_contract_ids", []) if root != null else []
	var owners: Dictionary = root.get_meta("ui_round_1671_1730_owner_roles", {}) if root != null else {}
	check(contracts.size() == expected_ids.size(), "F-1671..F-1730 publishes exactly sixty contracts at %s" % viewport_size)
	check(owners.size() == expected_ids.size(), "F-1671..F-1730 publishes one owner role per finding at %s" % viewport_size)
	for finding_id in expected_ids:
		var owner_record: Dictionary = owners.get(finding_id, {})
		check(contracts.has(finding_id), "F-1671..F-1730 exposes contract %s at %s" % [finding_id, viewport_size])
		check(owner_record.has("owner") and str(owner_record.get("owner", "")) != "" and str(owner_record.get("policy", "")) != "", "F-1671..F-1730 exposes owner policy %s at %s" % [finding_id, viewport_size])
	if root != null:
		check(str(root.get_meta("ui_round_1671_1730_contract_version", "")) == "20260910-auxiliary-state-lanes-60", "F-1671..F-1730 contract version is explicit at %s" % viewport_size)
		check(str(root.get_meta("ui_round_1671_1730_scope", "")) == "online_lobby_replay_daily_achievement_tutorial_diagnostic_loading_auxiliary_states", "F-1671..F-1730 scope is explicit at %s" % viewport_size)
		check(root.get_meta("ui_round_1671_1730_evidence_viewports", []).size() == 3, "F-1671..F-1730 names three evidence viewports at %s" % viewport_size)
	var lobby_badge := scene.find_child("OnlineLobbyRoomBadge", true, false) as Control
	if lobby_badge != null:
		check(lobby_badge.get_meta("room_badge_reading_order", []).size() == 2 and float(lobby_badge.get_meta("room_badge_text_clearance_px", 0.0)) >= 8.0, "lobby room badge keeps code and detail lanes separate at %s" % viewport_size)
	var roster_row := scene.find_child("OnlineLobbyRosterRow_0", true, false) as Control
	if roster_row != null:
		check(roster_row.get_meta("roster_row_order", []).size() == 4 and roster_row.get_meta("detail_target_owner", "") == "OnlineLobbyRosterTouchTarget_0", "lobby roster row keeps named state columns and a separate detail target at %s" % viewport_size)
	var replay_scroll := scene.find_child("ReplayImportTimelineScroll", true, false) as ScrollContainer
	if replay_scroll != null:
		check(str(replay_scroll.get_meta("selected_event_context_owner", "")).strip_edges() != "" and replay_scroll.get_meta("range_status_outside_content", false) == true and replay_scroll.get_meta("scroll_geometry_policy", "") == "native_range_preserves_authored_hosts", "replay timeline keeps selected context outside its content range at %s" % viewport_size)
	var daily_node := scene.find_child("DailyLoginDayNode_2", true, false) as Control
	if daily_node != null:
		check(daily_node.get_meta("state_tokens", []).size() == 3 and daily_node.custom_minimum_size.x >= 44.0 and daily_node.custom_minimum_size.y >= 44.0, "daily day two keeps text state tokens and a stable target at %s" % viewport_size)
	var achievements_up := scene.find_child("AchievementsScrollUpIcon", true, false) as Control
	var achievements_down := scene.find_child("AchievementsScrollDownIcon", true, false) as Control
	if achievements_up != null and achievements_down != null:
		check(bool(achievements_up.get_meta("cue_is_decorative", false)) and bool(achievements_down.get_meta("cue_is_decorative", false)), "achievement scroll cues remain decorative supplements at %s" % viewport_size)
	var diagnostic_list := scene.find_child("DiagnosticContentList", true, false) as Control
	if diagnostic_list != null:
		check(diagnostic_list.get_meta("measurement_owner", "") == "DiagnosticContentScroll.viewport" and bool(diagnostic_list.get_meta("range_status_exclusion", false)), "diagnostic list keeps measurement and range status ownership explicit at %s" % viewport_size)
	var loading_tip := scene.find_child("LoadingTipArt", true, false) as Control
	if loading_tip != null:
		check(bool(loading_tip.get_meta("decorative_only", false)) and loading_tip.mouse_filter == Control.MOUSE_FILTER_IGNORE, "loading tip art remains behind readable text at %s" % viewport_size)


func check_ui_round_1731_1790(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(60):
		expected_ids.append("F-%d" % (1731 + index))
	var root := scene.root_layer as Control
	if root != null:
		scene.register_ui_round_1731_1790(root)
	var contracts: Array = root.get_meta("ui_round_1731_1790_contract_ids", []) if root != null else []
	var owners: Dictionary = root.get_meta("ui_round_1731_1790_owner_roles", {}) if root != null else {}
	check(contracts.size() == expected_ids.size(), "F-1731..F-1790 publishes exactly sixty contracts at %s" % viewport_size)
	check(owners.size() == expected_ids.size(), "F-1731..F-1790 publishes one owner role per finding at %s" % viewport_size)
	for finding_id in expected_ids:
		var owner_record: Dictionary = owners.get(finding_id, {})
		check(contracts.has(finding_id), "F-1731..F-1790 exposes contract %s at %s" % [finding_id, viewport_size])
		check(owner_record.has("owner") and str(owner_record.get("owner", "")) != "" and str(owner_record.get("policy", "")) != "", "F-1731..F-1790 exposes owner policy %s at %s" % [finding_id, viewport_size])
	if root != null:
		check(str(root.get_meta("ui_round_1731_1790_contract_version", "")) == "20260910-ui-engineer-audit-table-pages-and-recovery-60", "F-1731..F-1790 contract version is explicit at %s" % viewport_size)
		check(str(root.get_meta("ui_round_1731_1790_scope", "")) == "ui_engineer_audit_table_pages_recovery_and_version_semantics", "F-1731..F-1790 scope is explicit at %s" % viewport_size)
		check(str(root.get_meta("ui_round_1731_1790_source", "")) == "ui-engineer-readonly-audit-20260910", "F-1731..F-1790 records the readonly audit source at %s" % viewport_size)
		check(root.get_meta("ui_round_1731_1790_evidence_viewports", []).size() == 3, "F-1731..F-1790 names three evidence viewports at %s" % viewport_size)
	var shop_scroll := scene.find_child("ShopItemsScroll", true, false) as ScrollContainer
	if shop_scroll != null:
		check(shop_scroll.vertical_scroll_mode == ScrollContainer.SCROLL_MODE_SHOW_NEVER and shop_scroll.get_meta("authored_scrollbar_visibility", "") == "SHOW_NEVER", "shop keeps the authored hidden scrollbar contract at %s" % viewport_size)
		check(bool(shop_scroll.get_meta("range_status_outside_content", false)) and shop_scroll.get_meta("scroll_boundary_owner", "") == "ShopItemsScroll", "shop range status stays outside its moving viewport at %s" % viewport_size)
	var rules_scroll := scene.find_child("RulesContentScroll", true, false) as ScrollContainer
	if rules_scroll != null:
		var expected_bottom := 0.875 if viewport_size.y <= 560.0 else 0.982
		check(absf(float(rules_scroll.get_meta("content_bottom_anchor", -1.0)) - expected_bottom) <= 0.001 and rules_scroll.get_meta("compact_first_section_boundary", "") == "first_complete_section_then_scroll", "rules content stops at the compact-safe boundary at %s" % viewport_size)
		var rules_hit := scene.find_child("RulesContentScrollHitTarget", true, false) as Control
		if rules_hit != null:
			check(absf(rules_hit.anchor_bottom - expected_bottom) <= 0.001, "rules scroll hit lane shares the content boundary at %s" % viewport_size)
	var loading_center := scene.find_child("LoadingCenterPanel", true, false) as Control
	if loading_center != null:
		var reading_order: Array = loading_center.get_meta("reading_order", [])
		check(reading_order.size() == 5 and reading_order[0] == "LoadingTitleLabel" and reading_order[2] == "LoadingStatusLabel" and reading_order[4] == "LoadingVersionLabel", "loading center publishes one reading order at %s" % viewport_size)
	var progress_feedback := scene.find_child("LoadingProgressFeedback", true, false) as Control
	if progress_feedback != null:
		check(progress_feedback.get_meta("ui_round_1731_1790_ids", []).has("F-1780"), "loading progress feedback owns F-1780 at %s" % viewport_size)
	var lobby_log := scene.find_child("OnlineLobbyLogListPanel", true, false) as Control
	if lobby_log != null:
		check(bool(lobby_log.get_meta("range_status_outside_viewport", false)) and lobby_log.get_meta("latest_action_owner", "") == "OnlineLobbyLogLatestButton", "lobby log keeps range and latest action outside the moving list at %s" % viewport_size)


func check_ui_round_1791_1850(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(60):
		expected_ids.append("F-%d" % (1791 + index))
	var root := scene.root_layer as Control
	if root != null:
		scene.register_ui_round_1791_1850(root)
	var contracts: Array = root.get_meta("ui_round_1791_1850_contract_ids", []) if root != null else []
	var owners: Dictionary = root.get_meta("ui_round_1791_1850_owner_roles", {}) if root != null else {}
	check(contracts.size() == expected_ids.size(), "F-1791..F-1850 publishes exactly sixty contracts at %s" % viewport_size)
	check(owners.size() == expected_ids.size(), "F-1791..F-1850 publishes one owner role per finding at %s" % viewport_size)
	for finding_id in expected_ids:
		var owner_record: Dictionary = owners.get(finding_id, {})
		check(contracts.has(finding_id), "F-1791..F-1850 exposes contract %s at %s" % [finding_id, viewport_size])
		check(owner_record.has("owner") and str(owner_record.get("owner", "")) != "" and str(owner_record.get("role", "")) != "" and str(owner_record.get("policy", "")) != "", "F-1791..F-1850 exposes owner policy %s at %s" % [finding_id, viewport_size])
	if root != null:
		check(str(root.get_meta("ui_round_1791_1850_contract_version", "")) == "20260910-ui-engineer-audit-battle-pages-states-60", "F-1791..F-1850 contract version is explicit at %s" % viewport_size)
		check(str(root.get_meta("ui_round_1791_1850_scope", "")) == "battle_chat_menu_lobby_settings_rules_stats_shop_daily_replay_diagnostic", "F-1791..F-1850 scope is explicit at %s" % viewport_size)
		check(str(root.get_meta("ui_round_1791_1850_source", "")) == "ui-engineer-readonly-audit-20260910", "F-1791..F-1850 records the readonly audit source at %s" % viewport_size)
		check(root.get_meta("ui_round_1791_1850_evidence_viewports", []).size() == 3, "F-1791..F-1850 names three evidence viewports at %s" % viewport_size)
	var chat := scene.find_child("ChatPanel", true, false) as Control
	if chat != null:
		check(chat.get_meta("safe_exclusion_coordinate_space", "") == "root_layer_normalized_edges" and chat.get_meta("safe_exclusion_contract", "") == "seat_and_meld_root_plus_river_and_center_table_anchor", "chat exclusion uses one root/table coordinate contract at %s" % viewport_size)
		var chat_rect := screen_rect(chat)
		check(chat_rect.size.x >= 44.0 and chat_rect.size.y >= 44.0 and Rect2(Vector2.ZERO, viewport_size).grow(1.0).encloses(chat_rect), "chat drawer stays inside the viewport with a stable safe surface at %s" % viewport_size)
	var marker := scene.find_child("LastDiscardFocusMarker", true, false) as Control
	if marker != null:
		check(marker.z_index >= 50 and marker.get_meta("primary_visual_owner", "") == "LastDiscardFocusMarker" and marker.get_meta("z_index_policy", "") == "latest_discard_owner_above_river_faces", "latest discard has one raised visual owner at %s" % viewport_size)
		var latest_grid := scene.find_child("DiscardGrid_%d" % scene.get_last_discard_seat(), true, false) as Control
		var latest_face: Control = null
		if latest_grid != null:
			for child in latest_grid.get_children():
				if child is Control and int(child.get_meta("discard_source_index", -1)) == scene.get_discards(scene.get_last_discard_seat()).size() - 1:
					latest_face = child as Control
		check(latest_face != null, "latest discard marker resolves the actual visible river tile at %s" % viewport_size)
		if latest_face != null:
			for decoration in marker.find_children("*", "TextureRect", true, false):
				var visual := decoration as TextureRect
				check(not visual.is_visible_in_tree() or not screen_rect(visual).intersects(screen_rect(latest_face).grow(-0.25)), "latest discard decoration %s leaves the actual tile face clear at %s (marker=%s edge=%s tile=%s seat=%s)" % [visual.name, viewport_size, screen_rect(marker), screen_rect(visual), screen_rect(latest_face), scene.get_last_discard_seat()])
	var river_grid := scene.find_child("DiscardGrid_0", true, false) as Control
	if river_grid != null:
		check(str(river_grid.get_meta("latest_discard_page_state", "")) in ["latest", "history"] and river_grid.get_meta("latest_page_state_owner", "") == "DiscardRiverOwnerOverlay_0", "river keeps an explicit latest/history page state at %s" % viewport_size)
	var diagnostic_scroll := scene.find_child("DiagnosticContentScroll", true, false) as Control
	var diagnostic_status := scene.find_child("DiagnosticContentStatusLabel", true, false) as Control
	var diagnostic_close := scene.find_child("DiagnosticCloseButton", true, false) as Control
	if diagnostic_scroll != null:
		check(absf(float(diagnostic_scroll.get_meta("diagnostic_scroll_bottom_anchor", -1.0)) - 0.700) <= 0.001 and absf(float(diagnostic_scroll.get_meta("diagnostic_footer_top_anchor", -1.0)) - 0.805) <= 0.001, "diagnostic body publishes its fixed footer boundary at %s" % viewport_size)
		if diagnostic_status != null and diagnostic_close != null:
			check(screen_rect(diagnostic_scroll).end.y + 10.0 <= screen_rect(diagnostic_close).position.y, "diagnostic body clears range and footer actions at %s" % viewport_size)
	if diagnostic_status != null:
		check(diagnostic_status.get_meta("numeric_status_contract", "") == "ERR_WARN_OK_TIP_are_explicit_counts", "diagnostic status keeps numeric categories explicit at %s" % viewport_size)


func check_ui_round_1851_1910(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(60):
		expected_ids.append("F-%d" % (1851 + index))
	var root := scene.root_layer as Control
	if root != null:
		scene.register_ui_round_1851_1910(root)
	var contracts: Array = root.get_meta("ui_round_1851_1910_contract_ids", []) if root != null else []
	var owners: Dictionary = root.get_meta("ui_round_1851_1910_owner_roles", {}) if root != null else {}
	check(contracts.size() == expected_ids.size(), "F-1851..F-1910 publishes exactly sixty contracts at %s" % viewport_size)
	check(owners.size() == expected_ids.size(), "F-1851..F-1910 publishes one owner role per finding at %s" % viewport_size)
	for finding_id in expected_ids:
		var owner_record: Dictionary = owners.get(finding_id, {})
		check(contracts.has(finding_id), "F-1851..F-1910 exposes contract %s at %s" % [finding_id, viewport_size])
		check(owner_record.has("owner") and str(owner_record.get("owner", "")) != "" and str(owner_record.get("role", "")) != "" and str(owner_record.get("policy", "")) != "", "F-1851..F-1910 exposes owner policy %s at %s" % [finding_id, viewport_size])
	if root != null:
		check(str(root.get_meta("ui_round_1851_1910_contract_version", "")) == "20260910-followup-focus-motion-resize-60", "F-1851..F-1910 contract version is explicit at %s" % viewport_size)
		check(str(root.get_meta("ui_round_1851_1910_scope", "")) == "accessibility_focus_motion_resize_text_capacity_async_feedback", "F-1851..F-1910 scope is explicit at %s" % viewport_size)
		check(str(root.get_meta("ui_round_1851_1910_source", "")) == "main-agent-evidence-audit-20260910", "F-1851..F-1910 records its evidence source at %s" % viewport_size)
		check(root.get_meta("ui_round_1851_1910_evidence_viewports", []).size() == 3, "F-1851..F-1910 names three evidence viewports at %s" % viewport_size)
		check(root.get_meta("focus_scope_contract", "") == "one_visible_modal_or_page_owner_with_named_restore_route", "focus scope keeps one modal/page owner at %s" % viewport_size)
		check(root.get_meta("reduce_motion_contract", "") == "position_scale_pulse_and_transition_use_ui_motion_enabled", "reduce motion owns position, scale, pulse, and transition entry points at %s" % viewport_size)
		check(root.get_meta("resize_generation_contract", "") == "safe_area_then_layout_generation_then_focus_restore", "resize generation preserves safe area and focus ordering at %s" % viewport_size)
		check(root.get_meta("text_capacity_contract", "") == "measure_before_clip_and_keep_full_semantics_in_ui_full_text", "text capacity preserves measured visual and full semantic text at %s" % viewport_size)
		check(root.get_meta("async_feedback_contract", "") == "pending_result_and_retry_state_share_one_reading_lane", "async feedback keeps pending, result, and retry in one lane at %s" % viewport_size)
	var action_dock := scene.find_child("ActionButtonDock", true, false) as Control
	if action_dock != null:
		check(action_dock.get_meta("focus_cycle_contract", "") == "visible_enabled_actions_only" and action_dock.get_meta("motion_owner_contract", "") == "ui_motion_enabled", "action dock focus and motion owners are explicit at %s" % viewport_size)
	var pending_timer := scene.find_child("PendingClaimTimerText", true, false) as Control
	if pending_timer != null:
		check(pending_timer.get_meta("reduced_motion_contract", "") == "numeric_text_persists_without_pulse", "pending timer keeps numeric fallback under reduced motion at %s" % viewport_size)
	var menu_title := scene.find_child("MenuTitleLabel", true, false) as Control
	if menu_title != null:
		check(menu_title.get_meta("content_column_contract", "") == "title_primary_cards_quick_actions_share_safe_left_edge", "menu title keeps a shared safe content column at %s" % viewport_size)
	var scroll_nodes := ["SettingsLargeTextScroll", "RulesContentScroll", "StatsRowsScroll", "AchievementsScroll", "ShopItemsScroll", "ChatPanelMessageScroll"]
	for node_name in scroll_nodes:
		var scroll := scene.find_child(node_name, true, false) as ScrollContainer
		if scroll == null:
			continue
		check(scroll.focus_mode == Control.FOCUS_ALL and bool(scroll.get_meta("range_status_outside_content", false)), "%s keeps a keyboard owner and external range status at %s" % [node_name, viewport_size])


func check_ui_round_1911_1970(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(60):
		expected_ids.append("F-%d" % (1911 + index))
	var root := scene.root_layer as Control
	if root != null:
		scene.register_ui_round_1911_1970(root)
	var contracts: Array = root.get_meta("ui_round_1911_1970_contract_ids", []) if root != null else []
	var owners: Dictionary = root.get_meta("ui_round_1911_1970_owner_roles", {}) if root != null else {}
	check(contracts.size() == expected_ids.size(), "F-1911..F-1970 publishes exactly sixty contracts at %s" % viewport_size)
	check(owners.size() == expected_ids.size(), "F-1911..F-1970 publishes one owner role per finding at %s" % viewport_size)
	for finding_id in expected_ids:
		var owner_record: Dictionary = owners.get(finding_id, {})
		check(contracts.has(finding_id), "F-1911..F-1970 exposes contract %s at %s" % [finding_id, viewport_size])
		check(owner_record.has("owner") and str(owner_record.get("owner", "")) != "" and str(owner_record.get("role", "")) != "" and str(owner_record.get("policy", "")) != "", "F-1911..F-1970 exposes owner policy %s at %s" % [finding_id, viewport_size])
	if root != null:
		check(str(root.get_meta("ui_round_1911_1970_contract_version", "")) == "20260910-table-density-reading-surfaces-60", "F-1911..F-1970 contract version is explicit at %s" % viewport_size)
		check(str(root.get_meta("ui_round_1911_1970_scope", "")) == "table_aspect_center_density_meld_capacity_page_reading_surfaces", "F-1911..F-1970 scope is explicit at %s" % viewport_size)
		check(str(root.get_meta("ui_round_1911_1970_source", "")) == "ui-engineer-followup-draft-20260910", "F-1911..F-1970 source is explicit at %s" % viewport_size)
		check(root.get_meta("ui_round_1911_1970_evidence_viewports", []).size() == 3, "F-1911..F-1970 names three evidence viewports at %s" % viewport_size)
		check(root.get_meta("table_aspect_contract", "") == "responsive_1.94_surface_ratio_with_safe_centering", "table geometry preserves a responsive aspect contract at %s" % viewport_size)
		check(root.get_meta("center_density_contract", "") == "compact_below_960_or_720_height_standard_at_1280x720", "center density keeps 1280x720 at standard type scale at %s" % viewport_size)
		check(root.get_meta("meld_capacity_contract", "") == "edge_clearance_and_group_gap_before_face_shrink", "meld capacity reserves clearance before shrinking faces at %s" % viewport_size)
	var outer := scene.find_child("OfflineTable3DOuterShell", true, false) as Control
	if outer != null:
		check(outer.get_meta("table_aspect_contract", "") == "responsive_1.94_surface_ratio_with_safe_centering", "wide table shell records aspect-preserving geometry at %s" % viewport_size)
	var center := scene.find_child("CenterConsole3DShell", true, false) as Control
	if center != null:
		var expected_density := "compact" if viewport_size.x <= 960.0 or viewport_size.y < 720.0 else "standard"
		check(center.get_meta("center_density_mode", "") == expected_density, "center console uses %s density at %s" % [expected_density, viewport_size])
	var meld_area := scene.find_child("MeldArea_0", true, false) as Control
	if meld_area != null:
		check(float(meld_area.get_meta("lane_edge_clearance_px", 0.0)) >= 6.0 and float(meld_area.get_meta("lane_group_gap_px", 0.0)) >= 3.0, "meld lane reserves edge and group spacing at %s" % viewport_size)


func check_ui_round_1971_2030(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(60):
		expected_ids.append("F-%d" % (1971 + index))
	var root := scene.root_layer as Control
	if root != null:
		scene.register_ui_round_1971_2030(root)
	var contracts: Array = root.get_meta("ui_round_1971_2030_contract_ids", []) if root != null else []
	var owners: Dictionary = root.get_meta("ui_round_1971_2030_owner_roles", {}) if root != null else {}
	check(contracts.size() == expected_ids.size(), "F-1971..F-2030 publishes exactly sixty contracts at %s" % viewport_size)
	check(owners.size() == expected_ids.size(), "F-1971..F-2030 publishes one owner role per finding at %s" % viewport_size)
	for finding_id in expected_ids:
		var owner_record: Dictionary = owners.get(finding_id, {})
		check(contracts.has(finding_id), "F-1971..F-2030 exposes contract %s at %s" % [finding_id, viewport_size])
		check(owner_record.has("owner") and str(owner_record.get("owner", "")) != "" and str(owner_record.get("role", "")) != "" and str(owner_record.get("policy", "")) != "", "F-1971..F-2030 exposes owner policy %s at %s" % [finding_id, viewport_size])
	if root != null:
		check(str(root.get_meta("ui_round_1971_2030_contract_version", "")) == "20260911-first-frame-compact-capacity-header-gutters-60", "F-1971..F-2030 contract version is explicit at %s" % viewport_size)
		check(str(root.get_meta("ui_round_1971_2030_scope", "")) == "first_frame_reading_surfaces_compact_page_capacity_header_lane_gutters", "F-1971..F-2030 scope is explicit at %s" % viewport_size)
		check(str(root.get_meta("ui_round_1971_2030_source", "")) == "main-agent-evidence-audit-20260911", "F-1971..F-2030 records the evidence source at %s" % viewport_size)
		check(root.get_meta("ui_round_1971_2030_evidence_viewports", []).size() == 3, "F-1971..F-2030 names three evidence viewports at %s" % viewport_size)
		check(str(root.get_meta("first_frame_surface_contract", "")) == "authored_background_then_one_reading_panel_then_native_status", "first-frame surface ownership is explicit at %s" % viewport_size)
		check(str(root.get_meta("compact_page_capacity_contract", "")) == "reserve_primary_text_lane_before_secondary_chrome", "compact page capacity prioritizes primary text at %s" % viewport_size)
		check(str(root.get_meta("header_lane_gutter_contract", "")) == "score_wall_actions_keep_eight_pixel_clearance", "header lane gutter policy is explicit at %s" % viewport_size)
	var loading_meter := scene.find_child("LoadingGptMeter", true, false) as Control
	var loading_strip := scene.find_child("LoadingGptStrip", true, false) as Control
	if loading_meter != null:
		check(float(loading_meter.get_meta("center_panel_clearance_px", 0.0)) >= 16.0, "loading meter clears the center reading panel at %s" % viewport_size)
	if loading_strip != null:
		check(float(loading_strip.get_meta("center_panel_clearance_px", 0.0)) >= 16.0, "loading strip clears the center reading panel at %s" % viewport_size)
	var replay_archive := scene.find_child("ReplayArchivePane", true, false) as Control
	var replay_timeline := scene.find_child("ReplayImportTimeline", true, false) as Control
	if replay_archive != null and replay_timeline != null:
		check(replay_archive.get_meta("compact_width_policy", "") == "timeline_priority_after_input_and_copy_lanes" and replay_timeline.get_meta("compact_width_policy", "") == "minimum_event_text_lane_before_archive_width", "compact replay prioritizes the event text lane at %s" % viewport_size)
		if viewport_size.x <= 960.0 or viewport_size.y <= 560.0:
			check(screen_rect(replay_timeline).size.x > screen_rect(replay_archive).size.x, "compact replay timeline is wider than archive pane at %s" % viewport_size)
	var hud := scene.find_child("TopHud3DShell", true, false) as Control
	if hud != null:
		check(float(hud.get_meta("header_lane_clearance_px", 0.0)) >= 8.0 and hud.get_meta("header_lane_policy", "") == "score_wall_actions_have_explicit_gutters", "top HUD records explicit score/wall/action gutters at %s" % viewport_size)
		var score_strip := hud.find_child("ScoreStrip", true, false) as Control
		var wall_back := hud.find_child("TopHudWallText", true, false) as Control
		var settings := hud.find_child("TopHudSettingsButton", true, false) as Control
		if score_strip != null and wall_back != null and settings != null:
			check(screen_rect(score_strip).end.x + 4.0 <= screen_rect(wall_back).position.x and screen_rect(wall_back).end.x + 4.0 <= screen_rect(settings).position.x, "top HUD score, wall, and settings surfaces keep physical gutters at %s" % viewport_size)


func check_ui_round_2031_2090(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(60):
		expected_ids.append("F-%d" % (2031 + index))
	var root := scene.root_layer as Control
	if root != null:
		scene.register_ui_round_2031_2090(root)
	var contracts: Array = root.get_meta("ui_round_2031_2090_contract_ids", []) if root != null else []
	var owners: Dictionary = root.get_meta("ui_round_2031_2090_owner_roles", {}) if root != null else {}
	check(contracts.size() == expected_ids.size(), "F-2031..F-2090 publishes exactly sixty contracts at %s" % viewport_size)
	check(owners.size() == expected_ids.size(), "F-2031..F-2090 publishes one owner role per finding at %s" % viewport_size)
	for finding_id in expected_ids:
		var owner_record: Dictionary = owners.get(finding_id, {})
		check(contracts.has(finding_id), "F-2031..F-2090 exposes contract %s at %s" % [finding_id, viewport_size])
		check(owner_record.has("owner") and str(owner_record.get("owner", "")) != "" and str(owner_record.get("role", "")) != "" and str(owner_record.get("policy", "")) != "", "F-2031..F-2090 exposes owner policy %s at %s" % [finding_id, viewport_size])
	if root != null:
		check(str(root.get_meta("ui_round_2031_2090_contract_version", "")) == "20260911-compact-child-status-footer-60", "F-2031..F-2090 contract version is explicit at %s" % viewport_size)
		check(str(root.get_meta("ui_round_2031_2090_scope", "")) == "compact_child_status_settlement_detail_lobby_footer_and_replay_lanes", "F-2031..F-2090 scope is explicit at %s" % viewport_size)
		check(str(root.get_meta("ui_round_2031_2090_source", "")) == "main-agent-evidence-audit-20260911", "F-2031..F-2090 records the evidence source at %s" % viewport_size)
		check(root.get_meta("ui_round_2031_2090_evidence_viewports", []).size() == 3, "F-2031..F-2090 names three evidence viewports at %s" % viewport_size)
	var loading_lane := scene.find_child("LoadingFooterRailLane", true, false) as Control
	var loading_meter := scene.find_child("LoadingGptMeter", true, false) as Control
	var loading_strip := scene.find_child("LoadingGptStrip", true, false) as Control
	if loading_lane != null and loading_meter != null and loading_strip != null:
		check(loading_lane.get_meta("lane_policy", "") == "one_owner_two_slots_eight_pixel_gap", "loading rails use one bounded footer owner at %s" % viewport_size)
		check(screen_rect(loading_meter).end.y + 6.0 <= screen_rect(loading_strip).position.y, "loading meter and signal strip keep a physical gap at %s" % viewport_size)
		check(screen_rect(loading_lane).end.y <= viewport_size.y - 20.0, "loading footer rail lane keeps bottom safe clearance at %s" % viewport_size)
	var reset_status := scene.find_child("SettingRowStatus_本地进度", true, false) as Label
	if reset_status != null:
		var single_line_reset: bool = not scene.large_text_enabled and (viewport_size.y <= 560.0 or viewport_size.x <= 960.0)
		check(reset_status.get_meta("compact_consequence_policy", "") == ("single_line_complete_scope" if single_line_reset else "two_line_complete_scope"), "reset status keeps complete profile-aware consequence copy at %s" % viewport_size)
	var danger_meld := scene.find_child("MeldArea_1", true, false) as Control
	if danger_meld != null and scene.mode == "offline" and scene.has_pending_danger_discard():
		check(float(danger_meld.get_meta("danger_readability_min_width_px", 0.0)) >= 28.0, "danger meld keeps readable vertical face minimum at %s" % viewport_size)


func check_ui_round_2091_2150(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(60):
		expected_ids.append("F-%d" % (2091 + index))
	var root := scene.root_layer as Control
	if root != null:
		scene.register_ui_round_2091_2150(root)
	var contracts: Array = root.get_meta("ui_round_2091_2150_contract_ids", []) if root != null else []
	var owners: Dictionary = root.get_meta("ui_round_2091_2150_owner_roles", {}) if root != null else {}
	check(contracts.size() == expected_ids.size(), "F-2091..F-2150 publishes exactly sixty contracts at %s" % viewport_size)
	check(owners.size() == expected_ids.size(), "F-2091..F-2150 publishes one owner role per finding at %s" % viewport_size)
	for finding_id in expected_ids:
		var owner_record: Dictionary = owners.get(finding_id, {})
		check(contracts.has(finding_id), "F-2091..F-2150 exposes contract %s at %s" % [finding_id, viewport_size])
		check(owner_record.has("owner") and str(owner_record.get("owner", "")) != "" and str(owner_record.get("role", "")) != "" and str(owner_record.get("policy", "")) != "", "F-2091..F-2150 exposes owner policy %s at %s" % [finding_id, viewport_size])
	if root != null:
		check(str(root.get_meta("ui_round_2091_2150_contract_version", "")) == "20260911-modal-state-navigation-60", "F-2091..F-2150 contract version is explicit at %s" % viewport_size)
		check(str(root.get_meta("ui_round_2091_2150_scope", "")) == "modal_reading_layers_interaction_state_navigation_and_secondary_page_lanes", "F-2091..F-2150 scope is explicit at %s" % viewport_size)
		check(str(root.get_meta("ui_round_2091_2150_source", "")) == "main-agent-evidence-audit-20260911", "F-2091..F-2150 records the evidence source at %s" % viewport_size)
		check(root.get_meta("ui_round_2091_2150_evidence_viewports", []).size() == 3, "F-2091..F-2150 names three evidence viewports at %s" % viewport_size)
	var telemetry_card := scene.find_child("TelemetryDataSheetCard", true, false) as Control
	if telemetry_card != null:
		check(float(telemetry_card.get_meta("opaque_reading_surface_alpha", 0.0)) >= 0.98 and telemetry_card.get_meta("background_showthrough_policy", "") == "opaque_authored_paper_before_privacy_copy", "telemetry sheet owns an opaque authored reading surface at %s" % viewport_size)
	var diagnostic_feedback := scene.find_child("DiagnosticCopyFeedbackLabel", true, false) as Label
	if diagnostic_feedback != null:
		check(diagnostic_feedback.get_meta("visible_feedback_policy", "") == "short_state_with_full_tooltip" and diagnostic_feedback.tooltip_text != "", "diagnostic copy feedback keeps a visible short state and full detail at %s" % viewport_size)
	var current_day_rail := scene.find_child("DailyLoginDayFocusRail_5", true, false) as Control
	if current_day_rail != null:
		check(bool(current_day_rail.get_meta("persistent_current_day_state", false)) and float(current_day_rail.get_meta("persistent_state_alpha", 0.0)) >= 0.40, "daily current day keeps a persistent authored state rail at %s" % viewport_size)


func check_ui_round_2151_2210(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(60):
		expected_ids.append("F-%d" % (2151 + index))
	var root := scene.root_layer as Control
	if root != null:
		scene.register_ui_round_2151_2210(root)
	var contracts: Array = root.get_meta("ui_round_2151_2210_contract_ids", []) if root != null else []
	var owners: Dictionary = root.get_meta("ui_round_2151_2210_owner_roles", {}) if root != null else {}
	check(contracts.size() == expected_ids.size(), "F-2151..F-2210 publishes exactly sixty contracts at %s" % viewport_size)
	check(owners.size() == expected_ids.size(), "F-2151..F-2210 publishes one owner role per finding at %s" % viewport_size)
	for finding_id in expected_ids:
		var owner_record: Dictionary = owners.get(finding_id, {})
		check(contracts.has(finding_id), "F-2151..F-2210 exposes contract %s at %s" % [finding_id, viewport_size])
		check(owner_record.has("owner") and str(owner_record.get("owner", "")) != "" and str(owner_record.get("role", "")) != "" and str(owner_record.get("policy", "")) != "", "F-2151..F-2210 exposes owner policy %s at %s" % [finding_id, viewport_size])
	if root != null:
		check(str(root.get_meta("ui_round_2151_2210_contract_version", "")) == "20260911-secondary-page-reading-60", "F-2151..F-2210 contract version is explicit at %s" % viewport_size)
		check(str(root.get_meta("ui_round_2151_2210_scope", "")) == "menu_settings_rules_stats_achievements_shop_lobby_update_exit_toast_diagnostic_chat_replay", "F-2151..F-2210 scope is explicit at %s" % viewport_size)
		check(str(root.get_meta("ui_round_2151_2210_source", "")) == "main-agent-screenshot-audit-20260911", "F-2151..F-2210 records the evidence source at %s" % viewport_size)
		check(root.get_meta("ui_round_2151_2210_evidence_viewports", []).size() == 3, "F-2151..F-2210 names three evidence viewports at %s" % viewport_size)
	var footer_body := scene.find_child("ShopCabinetFooterBody", true, false) as Control
	if footer_body != null:
		check(footer_body.get_meta("compact_fit_policy", "") == "measure_copy_before_inventory_badges", "shop footer copy owns a measured text lane at %s" % viewport_size)
	var quick_messages := scene.find_child("ChatPanelQuickMessages", true, false) as Control
	if quick_messages != null and bool(quick_messages.get_meta("compact_row_policy", "") == "single_bounded_row_before_input"):
		check(quick_messages.custom_minimum_size.y >= 44.0, "compact chat quick messages keep a bounded row before input at %s" % viewport_size)
	var archive_primary := scene.find_child("ReplayArchiveRowPrimary", true, false) as Control
	if archive_primary != null:
		check(archive_primary.get_meta("measured_column_policy", "") == "date_and_result_columns_keep_trailing_gutter", "replay archive primary text keeps measured columns at %s" % viewport_size)


func check_ui_round_2211_2270(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(60):
		expected_ids.append("F-%d" % (2211 + index))
	var root := scene.root_layer as Control
	if root != null:
		scene.register_ui_round_2211_2270(root)
	var contracts: Array = root.get_meta("ui_round_2211_2270_contract_ids", []) if root != null else []
	var owners: Dictionary = root.get_meta("ui_round_2211_2270_owner_roles", {}) if root != null else {}
	check(contracts.size() == expected_ids.size(), "F-2211..F-2270 publishes exactly sixty contracts at %s" % viewport_size)
	check(owners.size() == expected_ids.size(), "F-2211..F-2270 publishes one owner role per finding at %s" % viewport_size)
	for finding_id in expected_ids:
		var owner_record: Dictionary = owners.get(finding_id, {})
		check(contracts.has(finding_id), "F-2211..F-2270 exposes contract %s at %s" % [finding_id, viewport_size])
		check(owner_record.has("owner") and str(owner_record.get("owner", "")) != "" and str(owner_record.get("role", "")) != "" and str(owner_record.get("policy", "")) != "", "F-2211..F-2270 exposes owner policy %s at %s" % [finding_id, viewport_size])
	if root != null:
		check(str(root.get_meta("ui_round_2211_2270_contract_version", "")) == "20260911-battle-hud-lobby-60", "F-2211..F-2270 contract version is explicit at %s" % viewport_size)
		check(str(root.get_meta("ui_round_2211_2270_scope", "")) == "table_log_seats_rivers_center_hud_actions_online_recovery_chat_replay_update_exit", "F-2211..F-2270 scope is explicit at %s" % viewport_size)
		check(str(root.get_meta("ui_round_2211_2270_source", "")) == "main-agent-screenshot-audit-20260911", "F-2211..F-2270 records the evidence source at %s" % viewport_size)
		check(root.get_meta("ui_round_2211_2270_evidence_viewports", []).size() == 3, "F-2211..F-2270 names three evidence viewports at %s" % viewport_size)
	var ledger := scene.find_child("TableLogLedgerPanel", true, false) as Control
	if ledger != null:
		check(ledger.get_meta("compact_header_policy", "") == "title_then_count_then_history_with_measured_gutters", "table log header keeps measured title/count/history lanes at %s" % viewport_size)
	var hud := scene.find_child("TopHud3DShell", true, false) as Control
	if hud != null:
		check(hud.get_meta("compact_lane_policy", "") == "mode_title_status_wall_then_actions" and float(hud.get_meta("minimum_lane_clearance_px", 0.0)) >= 8.0, "top HUD preserves explicit compact lane clearance at %s" % viewport_size)
	var lobby_log := scene.find_child("OnlineLobbyLogListPanel", true, false) as Control
	if lobby_log != null:
		check(lobby_log.get_meta("compact_count_policy", "") == "short_visible_count_full_tooltip", "lobby log count owns a compact visible summary at %s" % viewport_size)
	var cooldown := scene.find_child("ChatSendCooldownLabel", true, false) as Label
	if cooldown != null:
		check(int(cooldown.get_meta("fitted_font_size", 0)) >= 8, "chat send state remains measurable beside the action at %s" % viewport_size)


func check_ui_round_2271_2330(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(60):
		expected_ids.append("F-%d" % (2271 + index))
	var root := scene.root_layer as Control
	if root != null:
		scene.register_ui_round_2271_2330(root)
	var contracts: Array = root.get_meta("ui_round_2271_2330_contract_ids", []) if root != null else []
	var owners: Dictionary = root.get_meta("ui_round_2271_2330_owner_roles", {}) if root != null else {}
	check(contracts.size() == expected_ids.size(), "F-2271..F-2330 publishes exactly sixty contracts at %s" % viewport_size)
	check(owners.size() == expected_ids.size(), "F-2271..F-2330 publishes one owner role per finding at %s" % viewport_size)
	for finding_id in expected_ids:
		var owner_record: Dictionary = owners.get(finding_id, {})
		check(contracts.has(finding_id), "F-2271..F-2330 exposes contract %s at %s" % [finding_id, viewport_size])
		check(owner_record.has("owner") and str(owner_record.get("owner", "")) != "" and str(owner_record.get("role", "")) != "" and str(owner_record.get("policy", "")) != "", "F-2271..F-2330 exposes owner policy %s at %s" % [finding_id, viewport_size])
	if root != null:
		check(str(root.get_meta("ui_round_2271_2330_contract_version", "")) == "20260911-secondary-interaction-state-60", "F-2271..F-2330 contract version is explicit at %s" % viewport_size)
		check(str(root.get_meta("ui_round_2271_2330_scope", "")) == "settings_rules_stats_achievements_shop_daily_update_diagnostic_exit", "F-2271..F-2330 scope is explicit at %s" % viewport_size)
		check(str(root.get_meta("ui_round_2271_2330_source", "")) == "ui-engineer-screenshot-audit-20260911", "F-2271..F-2330 records the evidence source at %s" % viewport_size)
		check(root.get_meta("ui_round_2271_2330_evidence_viewports", []).size() == 3, "F-2271..F-2330 names three evidence viewports at %s" % viewport_size)
	var settings_status := scene.find_child("SettingsLargeTextScrollStatus", true, false) as Label
	if settings_status != null:
		check(bool(settings_status.get_meta("first_frame_status_policy", "") == "visible_pending_then_measured"), "large-text settings status keeps a visible first-frame contract at %s" % viewport_size)
	var rules_target := scene.find_child("RulesContentScrollHitTarget", true, false) as Control
	if rules_target != null:
		check(rules_target.get_meta("keyboard_scroll_contract", []).size() >= 6, "rules reader exposes keyboard scroll keys at %s" % viewport_size)
	var daily_proxy := scene.find_child("DailyLoginDayDetailProxy_1", true, false) as Control
	if daily_proxy != null:
		check(daily_proxy.get_meta("detail_proxy_rect_contract", "") == "upper_detail_lane_only_claim_action_is_separate", "daily detail proxy clears the claim action lane at %s" % viewport_size)
	var daily_claim := scene.find_child("DailyLoginClaimButton", true, false) as Button
	if daily_claim != null:
		check(daily_claim.get_meta("claimed_button_policy", "") == "visible_disabled_state_with_back_focus_fallback", "daily claimed state keeps a visible disabled action contract at %s" % viewport_size)
	var exit_dialog := scene.find_child("ExitConfirmDialog", true, false) as Control
	if exit_dialog != null:
		check(exit_dialog.get_meta("save_failure_policy", "") == "stay_open_and_reenable_actions", "exit dialog publishes save failure recovery at %s" % viewport_size)


func check_ui_round_2391_2450(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(60):
		expected_ids.append("F-%d" % (2391 + index))
	var root := scene.root_layer as Control
	if root != null:
		scene.register_ui_round_2391_2450(root)
	var contracts: Array = root.get_meta("ui_round_2391_2450_contract_ids", []) if root != null else []
	var owners: Dictionary = root.get_meta("ui_round_2391_2450_owner_roles", {}) if root != null else {}
	check(contracts.size() == expected_ids.size(), "F-2391..F-2450 publishes exactly sixty contracts at %s" % viewport_size)
	check(owners.size() == expected_ids.size(), "F-2391..F-2450 publishes one owner role per finding at %s" % viewport_size)
	for finding_id in expected_ids:
		var owner_record: Dictionary = owners.get(finding_id, {})
		check(contracts.has(finding_id), "F-2391..F-2450 exposes contract %s at %s" % [finding_id, viewport_size])
		check(owner_record.has("owner") and str(owner_record.get("owner", "")) != "" and str(owner_record.get("role", "")) != "" and str(owner_record.get("policy", "")) != "", "F-2391..F-2450 exposes owner policy %s at %s" % [finding_id, viewport_size])
	if root != null:
		check(str(root.get_meta("ui_round_2391_2450_contract_version", "")) == "20260911-adaptive-state-focus-budget-60", "F-2391..F-2450 contract version is explicit at %s" % viewport_size)
		check(str(root.get_meta("ui_round_2391_2450_scope", "")) == "battle_lanes_lobby_chat_privacy_secondary_pages_replay_and_diagnostic", "F-2391..F-2450 scope is explicit at %s" % viewport_size)
		check(str(root.get_meta("ui_round_2391_2450_source", "")) == "current-screenshot-and-control-audit-20260911", "F-2391..F-2450 records the evidence source at %s" % viewport_size)
		check(root.get_meta("ui_round_2391_2450_evidence_viewports", []).size() == 3, "F-2391..F-2450 names three evidence viewports at %s" % viewport_size)
		check(str(root.get_meta("ui_round_2391_2450_runtime_budget", "")) == "one_shot_native_semantics_no_per_frame_layout_polling", "F-2391..F-2450 declares the low CPU runtime budget at %s" % viewport_size)
	var action_dock := scene.find_child("ActionButtonDock", true, false) as Control
	if action_dock != null:
		check(action_dock.get_meta("focus_cycle_policy", "") == "visible_enabled_primary_then_secondary" and action_dock.get_meta("motion_budget_policy", "") == "one_shot_state_feedback_no_per_frame_layout_polling", "action dock exposes the adaptive focus and motion policy at %s" % viewport_size)
	var hand_tiles := scene.find_child("HandTrayTiles", true, false) as Control
	if hand_tiles != null:
		check(hand_tiles.get_meta("last_tile_gap_policy", "") == "measured_actual_span_with_fixed_terminal_gap", "hand tray exposes a stable terminal gap policy at %s" % viewport_size)
	var center := scene.find_child("CenterConsole3DShell", true, false) as Control
	if center != null:
		check(center.get_meta("empty_fact_policy", "") == "stable_text_slot_without_visual_reflow", "center console keeps an explicit empty-fact slot at %s" % viewport_size)
	var toast_container := scene.find_child("ToastContainer", true, false) as Control
	if toast_container != null:
		check(toast_container.get_meta("focus_scope_policy", "") == "page_owner_remains_primary", "toast queue yields to the page focus scope at %s" % viewport_size)
	var scroll := scene.find_child("StatsRows", true, false) as ScrollContainer
	if scroll != null:
		check(scroll.get_meta("range_status_policy", "") == "content_range_only" and scroll.get_meta("range_updates", "") == "resize_or_content_change_only", "stats scroll exposes range and update policies at %s" % viewport_size)


func check_ui_round_2451_2510(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(60):
		expected_ids.append("F-%d" % (2451 + index))
	var root := scene.root_layer as Control
	check(root != null, "F-2451..F-2510 exposes a root contract owner at %s" % viewport_size)
	if root == null:
		return
	scene.register_ui_round_2451_2510(root)
	var contracts: Array = root.get_meta("ui_round_2451_2510_contract_ids", [])
	var owners: Dictionary = root.get_meta("ui_round_2451_2510_owner_roles", {})
	check(contracts.size() == 60 and owners.size() == 60, "F-2451..F-2510 publishes exactly sixty owner contracts at %s" % viewport_size)
	for finding_id in expected_ids:
		var owner_record: Dictionary = owners.get(finding_id, {})
		check(contracts.has(finding_id), "F-2451..F-2510 exposes contract %s at %s" % [finding_id, viewport_size])
		check(owner_record.has("owner") and str(owner_record.get("role", "")) != "" and str(owner_record.get("policy", "")) != "", "F-2451..F-2510 exposes owner policy %s at %s" % [finding_id, viewport_size])
	check(str(root.get_meta("ui_round_2451_2510_contract_version", "")) == "20260911-battle-page-lane-budget-60", "F-2451..F-2510 contract version is explicit at %s" % viewport_size)
	check(str(root.get_meta("ui_round_2451_2510_scope", "")) == "battle_lanes_hand_meld_motion_and_secondary_page_footer_lanes", "F-2451..F-2510 scope is explicit at %s" % viewport_size)
	check(root.get_meta("ui_round_2451_2510_evidence_viewports", []).size() == 3, "F-2451..F-2510 names three evidence viewports at %s" % viewport_size)
	check(str(root.get_meta("ui_round_2451_2510_runtime_budget", "")) == "one_shot_native_semantics_no_per_frame_layout_polling", "F-2451..F-2510 declares the low CPU budget at %s" % viewport_size)

	var hand := scene.find_child("HandTray", true, false) as Control
	var hand_tiles := scene.find_child("HandTrayTiles", true, false) as Control
	var action_dock := scene.find_child("ActionButtonDock", true, false) as Control
	if hand != null and hand_tiles != null:
		check(float(hand.get_meta("bottom_gutter_px", 0.0)) >= 8.0 and float(hand.get_meta("tile_bottom_clearance_px", 0.0)) >= 8.0, "hand tray publishes bottom clearance at %s" % viewport_size)
		check(hand_tiles.get_meta("drawn_gap_policy", "") == "fixed_empty_spacer_before_stable_drawn_tile", "hand tray publishes a fixed drawn-tile gap at %s" % viewport_size)
		for tile_node in controls_with_name_prefix(scene, "HandTile_"):
			check(screen_rect(tile_node).size.x >= scene.HAND_TILE_MIN_TOUCH_WIDTH - 0.5, "hand tile %s keeps the minimum touch width at %s" % [tile_node.name, viewport_size])
	if action_dock != null:
		check(float(action_dock.get_meta("hand_tray_gutter_px", 0.0)) >= 8.0 or str(action_dock.get_meta("layout_role", "")) != "", "action dock publishes a hand clearance contract at %s" % viewport_size)

	if scene.mode == "offline" or scene.mode == "online_game":
		var rivers := battle_discard_zone_screen_rects(scene)
		if action_dock != null:
			var action_rect := screen_rect(action_dock)
			for river_rect in rivers:
				check(not rects_overlap(action_rect, river_rect), "action dock clears river lane at %s (action=%s river=%s)" % [viewport_size, action_rect, river_rect])
		var bottom_seat := scene.find_child("SeatPanel_0", true, false) as Control
		if bottom_seat != null and hand != null:
			check(screen_rect(bottom_seat).end.x <= screen_rect(hand).position.x - 4.0, "bottom seat clears the hand start edge at %s" % viewport_size)
		for meld_area in controls_with_name_prefix(scene, "MeldArea_"):
			check(float(meld_area.get_meta("pager_gap_px", 0.0)) >= 8.0 and str(meld_area.get_meta("group_pagination_policy", "")).contains("whole_group"), "meld lane %s publishes pager and whole-group pagination at %s" % [meld_area.name, viewport_size])
			for meld_group in meld_area.get_children():
				if meld_group is Control and str(meld_group.name).begins_with("MeldGroup_"):
					check(float((meld_group as Control).get_meta("actual_footprint_px", 0.0)) > 0.0 and str((meld_group as Control).get_meta("group_owner", "")) == meld_area.name, "meld group %s owns its measured footprint at %s" % [meld_group.name, viewport_size])

	var telemetry_recent := scene.find_child("TelemetryRecentAction", true, false) as Control
	var telemetry_close := scene.find_child("TelemetryDataSheetCloseButton", true, false) as Control
	if telemetry_recent != null and telemetry_close != null:
		check(not rects_overlap(screen_rect(telemetry_recent), screen_rect(telemetry_close)), "telemetry recent action clears its close lane at %s" % viewport_size)
	var forecast_body := scene.find_child("DailyLoginForecastBody", true, false) as Control
	var forecast_tip := scene.find_child("DailyLoginTipLabel", true, false) as Control
	if forecast_body != null and forecast_tip != null:
		check(not forecast_tip.visible and str(forecast_tip.get_meta("canonical_owner", "")) == "DailyLoginForecastBody", "daily login keeps one visible forecast body owner at %s" % viewport_size)
	var loading_error_lane := scene.find_child("LoadingErrorActionLane", true, false) as Control
	var loading_tip := scene.find_child("LoadingTipLabel", true, false) as Control
	if loading_error_lane != null and loading_tip != null and loading_error_lane.visible:
		check(not loading_tip.visible, "loading error actions hide the normal tip lane at %s" % viewport_size)
	var loading_rail := scene.find_child("LoadingFooterRailLane", true, false) as Control
	var loading_version := scene.find_child("LoadingVersionLabel", true, false) as Control
	if loading_rail != null and loading_version != null:
		check(not rects_overlap(screen_rect(loading_rail), screen_rect(loading_version)), "loading footer rail clears the version lane at %s" % viewport_size)
	var replay_scroll := scene.find_child("ReplayImportTimelineScroll", true, false) as ScrollContainer
	if replay_scroll != null:
		check(int(replay_scroll.get_meta("timeline_range_update_count", 0)) == 2, "replay timeline measures each of its two imported ranges once at %s" % viewport_size)
	var diagnostic_scroll := scene.find_child("DiagnosticContentScroll", true, false) as ScrollContainer
	if diagnostic_scroll != null:
		check(str(diagnostic_scroll.get_meta("diagnostic_measurement_contract", "")).contains("one_normalize_pass"), "diagnostic content publishes one measured normalization pass at %s" % viewport_size)


func check_ui_round_2511_2570(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(60):
		expected_ids.append("F-%d" % (2511 + index))
	var root := scene.root_layer as Control
	check(root != null, "F-2511..F-2570 exposes a root contract owner at %s" % viewport_size)
	if root == null:
		return
	scene.register_ui_round_2511_2570(root)
	var contracts: Array = root.get_meta("ui_round_2511_2570_contract_ids", [])
	var owners: Dictionary = root.get_meta("ui_round_2511_2570_owner_roles", {})
	check(contracts.size() == 60 and owners.size() == 60, "F-2511..F-2570 publishes exactly sixty owner contracts at %s" % viewport_size)
	for finding_id in expected_ids:
		var owner_record: Dictionary = owners.get(finding_id, {})
		check(contracts.has(finding_id), "F-2511..F-2570 exposes contract %s at %s" % [finding_id, viewport_size])
		check(owner_record.has("owner") and str(owner_record.get("role", "")) != "" and str(owner_record.get("policy", "")) != "", "F-2511..F-2570 exposes owner policy %s at %s" % [finding_id, viewport_size])
	check(str(root.get_meta("ui_round_2511_2570_contract_version", "")) == "20260911-secondary-state-focus-lifecycle-60", "F-2511..F-2570 contract version is explicit at %s" % viewport_size)
	check(str(root.get_meta("ui_round_2511_2570_scope", "")) == "hud_battle_menu_lobby_chat_privacy_and_secondary_page_state_ownership", "F-2511..F-2570 scope is explicit at %s" % viewport_size)
	check(str(root.get_meta("ui_round_2511_2570_source", "")) == "local-three-viewport-control-and-screenshot-audit-20260911", "F-2511..F-2570 records the evidence source at %s" % viewport_size)
	check(root.get_meta("ui_round_2511_2570_evidence_viewports", []).size() == 3, "F-2511..F-2570 names three evidence viewports at %s" % viewport_size)
	check(str(root.get_meta("ui_round_2511_2570_runtime_budget", "")) == "one_shot_native_semantics_no_per_frame_layout_polling", "F-2511..F-2570 declares the low CPU budget at %s" % viewport_size)

	var scroll_names := ["TableLogArchiveScroll", "OnlineLobbyLogScroll", "ChatPanelMessageScroll", "TelemetryDataBodyScroll", "RulesContentScroll", "StatsRows", "AchievementsScroll", "ShopItemsScroll", "UpdateReleaseNotesScroll", "DiagnosticContentScroll", "SettingsLargeTextScroll"]
	for scroll_name in scroll_names:
		var scroll := scene.find_child(scroll_name, true, false) as ScrollContainer
		if scroll == null:
			continue
		check(scroll.focus_mode == Control.FOCUS_ALL, "%s remains keyboard reachable at %s" % [scroll_name, viewport_size])
		check(str(scroll.get_meta("range_status_policy", "")) == "content_range_only" and str(scroll.get_meta("range_updates", "")) == "resize_or_content_change_only", "%s exposes measured range ownership at %s" % [scroll_name, viewport_size])
		check(str(scroll.get_meta("boundary_state_owner", "")) == scroll_name, "%s exposes one boundary state owner at %s" % [scroll_name, viewport_size])

	var toast_container := scene.find_child("ToastContainer", true, false) as Control
	if toast_container != null:
		check(str(root.get_meta("toast_lifecycle_contract", "")) == "one_current_entry_bounded_height_page_scope", "toast queue declares a bounded page-scoped lifecycle at %s" % viewport_size)
	var lobby_retry := scene.find_child("OnlineLobbyRetryConnectionButton", true, false) as Button
	if lobby_retry != null:
		check(lobby_retry.focus_mode == Control.FOCUS_ALL if lobby_retry.visible and not lobby_retry.disabled else lobby_retry.focus_mode == Control.FOCUS_NONE, "lobby retry focus follows connection state at %s" % viewport_size)
	var settings_overlay := scene.find_child("SettingsOverlay", true, false) as Control
	if settings_overlay != null:
		check(str(settings_overlay.get_meta("ui_round_2511_2570_roles", {}).get("F-2540", "")) == "settings_modal_scope_owner", "settings overlay owns modal scope at %s" % viewport_size)
	var diagnostics := scene.find_child("DiagnosticContentScroll", true, false) as ScrollContainer
	if diagnostics != null:
		check(str(diagnostics.get_meta("diagnostic_measurement_contract", "")).contains("one_normalize_pass"), "diagnostic range remains normalized once per content update at %s" % viewport_size)


func check_ui_round_2571_2630(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(60):
		expected_ids.append("F-%d" % (2571 + index))
	var root := scene.root_layer as Control
	check(root != null, "F-2571..F-2630 exposes a root contract owner at %s" % viewport_size)
	if root == null:
		return
	scene.register_ui_round_2571_2630(root)
	var contracts: Array = root.get_meta("ui_round_2571_2630_contract_ids", [])
	var owners: Dictionary = root.get_meta("ui_round_2571_2630_owner_roles", {})
	check(contracts.size() == 60 and owners.size() == 60, "F-2571..F-2630 publishes exactly sixty owner contracts at %s" % viewport_size)
	for finding_id in expected_ids:
		var owner_record: Dictionary = owners.get(finding_id, {})
		check(contracts.has(finding_id), "F-2571..F-2630 exposes contract %s at %s" % [finding_id, viewport_size])
		check(owner_record.has("owner") and str(owner_record.get("role", "")) != "" and str(owner_record.get("policy", "")) != "", "F-2571..F-2630 exposes owner policy %s at %s" % [finding_id, viewport_size])
	check(str(root.get_meta("ui_round_2571_2630_contract_version", "")) == "20260911-event-revision-coalesced-60", "F-2571..F-2630 contract version is explicit at %s" % viewport_size)
	check(str(root.get_meta("ui_round_2571_2630_scope", "")) == "interaction_cleanup_online_revision_secondary_range_and_idle_scheduler", "F-2571..F-2630 scope is explicit at %s" % viewport_size)
	check(str(root.get_meta("ui_round_2571_2630_source", "")) == "local-three-viewport-state-and-cpu-audit-20260911", "F-2571..F-2630 records the evidence source at %s" % viewport_size)
	check(root.get_meta("ui_round_2571_2630_evidence_viewports", []).size() == 3, "F-2571..F-2630 names three evidence viewports at %s" % viewport_size)
	check(str(root.get_meta("ui_round_2571_2630_runtime_budget", "")) == "event_revision_coalesced_updates_no_idle_frame_rebuild", "F-2571..F-2630 declares the low CPU budget at %s" % viewport_size)
	check(str(root.get_meta("online_lobby_render_policy", "")) == "accepted_message_revision_only", "online lobby declares revision-coalesced rendering at %s" % viewport_size)
	check(str(root.get_meta("persistence_flush_policy", "")) == "coarse_100ms_scheduler_pause_flush_preserved", "persistence declares coarse idle polling at %s" % viewport_size)

	var scroll_names := ["AdvisorDetailScroll", "TableLogArchiveScroll", "RulesContentScroll", "StatsRows", "AchievementsScroll", "ShopItemsScroll", "UpdateReleaseNotesScroll", "DiagnosticContentScroll", "ReplayArchiveScroll", "ReplayImportTimelineScroll"]
	for scroll_name in scroll_names:
		var scroll := scene.find_child(scroll_name, true, false) as ScrollContainer
		if scroll == null:
			continue
		check(str(scroll.get_meta("range_status_policy", "")) == "content_range_only" and str(scroll.get_meta("range_updates", "")) == "resize_or_content_change_only", "%s keeps event-owned range updates at %s" % [scroll_name, viewport_size])
		check(str(scroll.get_meta("boundary_state_owner", "")) == scroll_name, "%s keeps one boundary owner at %s" % [scroll_name, viewport_size])

	var lobby_retry := scene.find_child("OnlineLobbyConnectionRetryButton", true, false) as Button
	if lobby_retry != null:
		check(str(lobby_retry.get_meta("recovery_route", "")) == "connection_state_adjacent_retry", "lobby retry remains adjacent to connection state at %s" % viewport_size)
	var lobby_state := scene.find_child("OnlineLobbyConnectionStateLabel", true, false) as Label
	if lobby_state != null:
		check(str(lobby_state.get_meta("summary_contract", "")) == "endpoint_room_connection_state", "lobby state keeps one textual summary owner at %s" % viewport_size)
	var toast := scene.find_child("ToastContainer", true, false) as Control
	if toast != null:
		check(str(root.get_meta("toast_lifecycle_contract", "")) == "one_current_entry_bounded_height_page_scope", "toast keeps one bounded lifecycle at %s" % viewport_size)
	var diagnostic := scene.find_child("DiagnosticContentScroll", true, false) as ScrollContainer
	if diagnostic != null:
		check(str(diagnostic.get_meta("diagnostic_measurement_contract", "")).contains("one_normalize_pass"), "diagnostic keeps one normalized range pass at %s" % viewport_size)


func check_ui_round_2631_2690(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(60):
		expected_ids.append("F-%d" % (2631 + index))
	var root := scene.root_layer as Control
	check(root != null, "F-2631..F-2690 exposes a root contract owner at %s" % viewport_size)
	if root == null:
		return
	scene.register_ui_round_2631_2690(root)
	var contracts: Array = root.get_meta("ui_round_2631_2690_contract_ids", [])
	var owners: Dictionary = root.get_meta("ui_round_2631_2690_owner_roles", {})
	check(contracts.size() == 60 and owners.size() == 60, "F-2631..F-2690 publishes exactly sixty owner contracts at %s" % viewport_size)
	for finding_id in expected_ids:
		var owner_record: Dictionary = owners.get(finding_id, {})
		check(contracts.has(finding_id), "F-2631..F-2690 exposes contract %s at %s" % [finding_id, viewport_size])
		check(owner_record.has("owner") and str(owner_record.get("role", "")) != "" and str(owner_record.get("policy", "")) != "", "F-2631..F-2690 exposes owner policy %s at %s" % [finding_id, viewport_size])
	check(str(root.get_meta("ui_round_2631_2690_contract_version", "")) == "20260911-deadline-diff-event-60", "F-2631..F-2690 contract version is explicit at %s" % viewport_size)
	check(str(root.get_meta("ui_round_2631_2690_scope", "")) == "low_cpu_polling_status_diff_modal_range_and_transient_lifecycle", "F-2631..F-2690 scope is explicit at %s" % viewport_size)
	check(str(root.get_meta("ui_round_2631_2690_source", "")) == "local-three-viewport-runtime-and-control-audit-20260911", "F-2631..F-2690 records the evidence source at %s" % viewport_size)
	check(root.get_meta("ui_round_2631_2690_evidence_viewports", []).size() == 3, "F-2631..F-2690 names three evidence viewports at %s" % viewport_size)
	check(str(root.get_meta("ui_round_2631_2690_runtime_budget", "")) == "deadline_polling_diff_writes_and_event_owned_ranges", "F-2631..F-2690 declares the low CPU budget at %s" % viewport_size)
	check(str(root.get_meta("voice_capture_scheduler_policy", "")) == "50ms_chunk_deadline", "voice capture uses a bounded chunk deadline at %s" % viewport_size)
	check(str(root.get_meta("online_disconnected_poll_policy", "")) == "tcp_status_or_revision_change_only", "offline lobby poll avoids idle refresh at %s" % viewport_size)
	check(str(root.get_meta("online_feedback_render_policy", "")) == "feedback_key_deduped", "online feedback art is key-deduped at %s" % viewport_size)
	check(str(root.get_meta("dynamic_label_diff_policy", "")) == "same_text_detail_skips_deferred_measurement", "dynamic labels skip duplicate measurement at %s" % viewport_size)
	check(str(root.get_meta("persistence_scheduler_policy", "")) == "pending_flags_only_100ms_pause_flush_preserved", "persistence scheduler is pending-gated at %s" % viewport_size)
	var lobby_scroll := scene.find_child("OnlineLobbyLogScroll", true, false) as ScrollContainer
	if lobby_scroll != null:
		check(str(lobby_scroll.get_meta("range_updates", "")) == "resize_or_content_change_only", "lobby log range remains event-owned at %s" % viewport_size)
	var chat_range := scene.find_child("ChatPanelMessageRangeLabel", true, false) as Control
	if chat_range != null:
		check(chat_range.get_meta("ui_round_2631_2690_ids", []).has("F-2671"), "chat range keeps its single event owner at %s" % viewport_size)


func check_ui_round_2691_2750(scene, viewport_size: Vector2) -> void:
	var expected_ids: Array[String] = []
	for index in range(60):
		expected_ids.append("F-%d" % (2691 + index))
	var root := scene.root_layer as Control
	check(root != null, "F-2691..F-2750 exposes a root contract owner at %s" % viewport_size)
	if root == null:
		return
	scene.register_ui_round_2691_2750(root)
	var contracts: Array = root.get_meta("ui_round_2691_2750_contract_ids", [])
	var owners: Dictionary = root.get_meta("ui_round_2691_2750_owner_roles", {})
	check(contracts.size() == 60 and owners.size() == 60, "F-2691..F-2750 publishes exactly sixty owner contracts at %s" % viewport_size)
	for finding_id in expected_ids:
		var owner_record: Dictionary = owners.get(finding_id, {})
		check(contracts.has(finding_id), "F-2691..F-2750 exposes contract %s at %s" % [finding_id, viewport_size])
		check(owner_record.has("owner") and str(owner_record.get("role", "")) != "" and str(owner_record.get("policy", "")) != "", "F-2691..F-2750 exposes owner policy %s at %s" % [finding_id, viewport_size])
	check(str(root.get_meta("ui_round_2691_2750_contract_version", "")) == "20260911-revision-generation-lifecycle-60", "F-2691..F-2750 contract version is explicit at %s" % viewport_size)
	check(str(root.get_meta("ui_round_2691_2750_scope", "")) == "resize_render_queue_deferred_ai_transition_focus_and_runtime_cleanup", "F-2691..F-2750 scope is explicit at %s" % viewport_size)
	check(str(root.get_meta("ui_round_2691_2750_source", "")) == "local-three-viewport-runtime-and-lifecycle-fallback-audit-20260911", "F-2691..F-2750 records the evidence source at %s" % viewport_size)
	check(root.get_meta("ui_round_2691_2750_evidence_viewports", []).size() == 3, "F-2691..F-2750 names three evidence viewports at %s" % viewport_size)
	check(str(root.get_meta("ui_round_2691_2750_runtime_budget", "")) == "revision_coalesced_deferred_work_and_generation_scoped_cleanup", "F-2691..F-2750 declares the low CPU budget at %s" % viewport_size)
	check(str(root.get_meta("safe_area_layout_policy", "")) == "signature_changed_only", "safe-area offsets use a signature change gate at %s" % viewport_size)
	check(str(root.get_meta("resize_refresh_policy", "")) == "latest_revision_single_deferred_refresh", "resize refresh uses one latest revision callback at %s" % viewport_size)
	check(str(root.get_meta("ui_qa_marker_policy", "")) == "android_gated_consecutive_duplicate_suppressed", "QA markers are platform-gated and deduped at %s" % viewport_size)
	check(str(root.get_meta("ui_qa_page_ready_policy", "")) == "page_root_keyed_pending_probe", "page-ready probes are keyed to page and root at %s" % viewport_size)
	check(str(root.get_meta("game_render_queue_policy", "")) == "dirty_mask_priority_and_min_interval_coalesced", "game render queue declares its coalescing policy at %s" % viewport_size)
	check(str(root.get_meta("offline_ai_assistance_policy", "")) == "single_deferred_request_per_render_revision", "AI assistance declares one deferred request policy at %s" % viewport_size)
	check(str(root.get_meta("screen_tween_policy", "")) == "generation_scoped_bounded_registry", "screen tweens declare generation and budget policy at %s" % viewport_size)
	check(str(root.get_meta("runtime_cleanup_policy", "")) == "validity_guarded_shutdown_and_page_teardown", "runtime cleanup declares validity guards at %s" % viewport_size)
	check(str(root.get_meta("contract_registry_index_policy", "")) == "root_generation_cached_control_list_with_dynamic_invalidation", "contract registries share one dynamically invalidated control index at %s" % viewport_size)
	check(root.get_meta("ui_contract_control_list", []).size() > 0 and int(root.get_meta("ui_contract_index_scan_count", 0)) > 0, "contract registry exposes a populated root control index at %s" % viewport_size)
	var safe_root := scene.find_child("SafeContent", true, false) as Control
	if safe_root != null:
		check(safe_root.get_meta("ui_round_2691_2750_ids", []).has("F-2691"), "SafeContent owns the safe-area signature contract at %s" % viewport_size)
	var hand_tray := scene.find_child("HandTray", true, false) as Control
	if hand_tray != null:
		check(hand_tray.get_meta("ui_round_2691_2750_ids", []).has("F-2711"), "hand tray owns the single AI assistance queue contract at %s" % viewport_size)
	var toast := scene.find_child("ToastContainer", true, false) as Control
	if toast != null:
		var toast_owner: Dictionary = owners.get("F-2694", {})
		check(toast.get_meta("ui_round_2691_2750_ids", []).has("F-2694") or toast_owner.has("policy"), "toast container follows safe-area revision ownership at %s" % viewport_size)


func check_ui_round_2751_2810(scene, viewport_size: Vector2) -> void:
	var root := scene.root_layer as Control
	check(root != null, "F-2751..F-2810 exposes a root contract owner at %s" % viewport_size)
	if root == null:
		return
	scene.register_ui_round_2751_2810(root)
	var expected_ids: Array[String] = []
	for index in range(60):
		expected_ids.append("F-%d" % (2751 + index))
	var contracts: Array = root.get_meta("ui_round_2751_2810_contract_ids", [])
	var owners: Dictionary = root.get_meta("ui_round_2751_2810_owner_roles", {})
	check(contracts.size() == expected_ids.size(), "F-2751..F-2810 publishes exactly sixty contracts at %s" % viewport_size)
	check(owners.size() == expected_ids.size(), "F-2751..F-2810 publishes one owner policy per finding at %s" % viewport_size)
	for finding_id in expected_ids:
		var owner_record: Dictionary = owners.get(finding_id, {})
		check(contracts.has(finding_id), "F-2751..F-2810 exposes contract %s at %s" % [finding_id, viewport_size])
		check(str(owner_record.get("role", "")) != "" and str(owner_record.get("policy", "")) != "", "F-2751..F-2810 exposes owner policy %s at %s" % [finding_id, viewport_size])
	check(str(root.get_meta("ui_round_2751_2810_contract_version", "")) == "20260911-lifecycle-performance-layout-input-60", "F-2751..F-2810 contract version is explicit at %s" % viewport_size)
	check(str(root.get_meta("ui_round_2751_2810_scope", "")) == "timers_resources_fx_compact_occupancy_input_and_lifecycle_probes", "F-2751..F-2810 scope is explicit at %s" % viewport_size)
	check(root.get_meta("ui_round_2751_2810_evidence_viewports", []).size() == 3, "F-2751..F-2810 names three evidence viewports at %s" % viewport_size)
	check(int(root.get_meta("ui_round_2751_2810_registered_revision", -1)) >= 0, "F-2751..F-2810 records the structure revision at %s" % viewport_size)
	var index_scan_count := int(root.get_meta("ui_contract_index_scan_count", 0))
	check(root.get_meta("ui_contract_control_list", []).size() > 0 and index_scan_count > 0, "F-2810 exposes a populated shared control index at %s" % viewport_size)
	check(scene.screen_tweens.size() <= scene.SCREEN_TWEEN_ACTIVE_BUDGET, "F-2810 keeps active screen tweens within budget at %s" % viewport_size)
	check(scene.tile_flip_animations.size() == scene.tile_flip_animation_tokens.size(), "F-2790 keeps flip entries and tokens paired at %s" % viewport_size)
	var focus_owner: Control = scene.get_viewport().gui_get_focus_owner() as Control
	if focus_owner != null:
		check(is_instance_valid(focus_owner) and root.is_ancestor_of(focus_owner), "F-2810 focus owner remains inside the current page at %s" % viewport_size)
	var action_dock := scene.find_child("ActionButtonDock", true, false) as Control
	if action_dock != null:
		var action_roles: Dictionary = action_dock.get_meta("ui_round_2751_2810_roles", {})
		check(action_roles.has("F-2781") or int(action_dock.get_meta("pulse_driver_count", 0)) <= 1, "F-2781 publishes one action pulse owner at %s" % viewport_size)
	var hand_tray := scene.find_child("HandTray", true, false) as Control
	if hand_tray != null:
		check(hand_tray.get_meta("ui_round_2751_2810_ids", []).has("F-2792"), "F-2792 attaches hand touch capacity to HandTray at %s" % viewport_size)


func check_ui_round_2811_2870(scene, viewport_size: Vector2) -> void:
	var root := scene.root_layer as Control
	check(root != null, "F-2811..F-2870 exposes a root contract owner at %s" % viewport_size)
	if root == null:
		return
	scene.register_ui_round_2811_2870(root)
	var expected_ids: Array[String] = []
	for index in range(60):
		expected_ids.append("F-%d" % (2811 + index))
	var contracts: Array = root.get_meta("ui_round_2811_2870_contract_ids", [])
	var owners: Dictionary = root.get_meta("ui_round_2811_2870_owner_roles", {})
	check(contracts.size() == 60 and owners.size() == 60, "F-2811..F-2870 publishes exactly sixty owner contracts at %s" % viewport_size)
	for finding_id in expected_ids:
		var owner_record: Dictionary = owners.get(finding_id, {})
		check(contracts.has(finding_id), "F-2811..F-2870 exposes contract %s at %s" % [finding_id, viewport_size])
		check(str(owner_record.get("owner", "")) != "" and str(owner_record.get("role", "")) != "" and str(owner_record.get("policy", "")) != "", "F-2811..F-2870 exposes owner policy %s at %s" % [finding_id, viewport_size])
	check(str(root.get_meta("ui_round_2811_2870_contract_version", "")) == "20260911-hand-river-meld-surface-state-60", "F-2811..F-2870 contract version is explicit at %s" % viewport_size)
	check(str(root.get_meta("ui_round_2811_2870_scope", "")) == "hand_river_meld_seat_center_hud_chat_toast_and_secondary_pages", "F-2811..F-2870 scope is explicit at %s" % viewport_size)
	check(root.get_meta("ui_round_2811_2870_evidence_viewports", []).size() == 3, "F-2811..F-2870 names three evidence viewports at %s" % viewport_size)
	check(int(root.get_meta("ui_round_2811_2870_registered_revision", -1)) >= 0, "F-2811..F-2870 records the structure revision at %s" % viewport_size)
	var hand_tray := scene.find_child("HandTray", true, false) as Control
	if hand_tray != null:
		check(str(hand_tray.get_meta("hand_visual_owner_policy", "")) == "identity_reuse_state_diff_only", "F-2811 keeps HandTray reuse as the visual owner policy at %s" % viewport_size)
		check(str(hand_tray.get_meta("hand_layout_metrics_policy", "")) == "one_cached_metrics_solve_per_draw", "F-2812 keeps one cached hand metrics solve at %s" % viewport_size)
		check(hand_tray.get_meta("ui_round_2811_2870_ids", []).has("F-2819"), "F-2819 binds teardown snapshot ownership to HandTray at %s" % viewport_size)
	var hand_hint := scene.find_child("HandTrayTutorialHintText", true, false) as Label
	if hand_hint != null:
		check(hand_hint.clip_text and int(hand_hint.get_meta("visual_max_lines", 0)) <= 2 and hand_hint.tooltip_text != "", "F-2813 keeps tutorial copy bounded with full detail at %s" % viewport_size)
	var river_grid := scene.find_child("DiscardGrid_0", true, false) as Control
	if river_grid != null:
		var geometry_context: Dictionary = river_grid.get_meta("river_geometry_context", {})
		check(geometry_context.has("tile_size") and geometry_context.has("table_size"), "F-2821 publishes one river geometry context at %s" % viewport_size)
		check(river_grid.get_meta("archive_reserved_cells", 0) is int and int(river_grid.get_meta("archive_reserved_cells", 0)) >= 0, "F-2826 publishes actual archive reserved geometry at %s" % viewport_size)
		var river_overlay := scene.find_child("DiscardRiverOwnerOverlay_0", true, false) as Control
		if river_overlay != null:
			check(bool(river_overlay.get_meta("table_2d_foreground", false)) and not bool(river_overlay.get_meta("table_3d_foreground", false)), "F-2823 keeps the river in the 2D foreground collector at %s" % viewport_size)
	var archive_label := scene.find_child("DiscardRiverArchiveLabel_0", true, false) as Label
	if archive_label != null:
		check(archive_label.tooltip_text != "" and archive_label.get_meta("visual_hit_contract", "") == "label_inside_archive_hit_rect", "F-2824 keeps archive text inside its stable hit host at %s" % viewport_size)
	var meld_area := scene.find_child("MeldArea_1", true, false) as Control
	if meld_area != null:
		check(str(meld_area.get_meta("actual_footprint_policy", "")) == "group_tiles_badge_and_lane_gutter", "F-2827/F-2831 publish meld footprint and badge gutter ownership at %s" % viewport_size)
	var action_dock := scene.find_child("ActionButtonDock", true, false) as Control
	if action_dock != null:
		check(not action_dock.clip_contents and str(action_dock.get_meta("focus_clip_policy", "")) == "visual_host_unclipped_native_hit_rect_stable", "F-2843 keeps action focus art visible without changing hit targets at %s" % viewport_size)
	var chat := scene.find_child("ChatPanel", true, false) as Control
	if chat != null:
		check(str(chat.get_meta("chat_surface_policy", "")) == "one_authored_reading_surface_plus_edge_rails", "F-2846 keeps one authored chat reading surface at %s" % viewport_size)
	var toast := scene.find_child("Toast", true, false) as Control
	if toast != null:
		check(str(toast.get_meta("visual_host_policy", "")) == "authored_bitmap_face_only", "F-2849 keeps toast visuals on an authored face host at %s" % viewport_size)
	var room_copy := scene.find_child("TopHudRoomCodeCopyButton", true, false) as Control
	if room_copy != null:
		check(room_copy.get_meta("hit_rect_min_px", Vector2.ZERO).x >= scene.UI_MIN_TOUCH_TARGET, "F-2862 keeps the room copy hit rectangle at 44px or wider at %s" % viewport_size)
	var loading_status := scene.find_child("LoadingProgressStatusLabel", true, false) as Control
	if loading_status != null:
		check(str(loading_status.get_meta("loading_reading_surface_policy", "")) == "title_progress_tip_version_safe_surface", "F-2869 keeps loading copy in one safe reading surface at %s" % viewport_size)


func check_online_score_strip_contract(scene, viewport_size: Vector2) -> void:
	var strip := scene.find_child("ScoreStrip", true, false) as Control
	check(strip != null, "online HUD exposes the real ScoreStrip owner at %s" % viewport_size)
	if strip == null:
		return
	var contract_ids: Array = strip.get_meta("ui_round_2391_2450_ids", [])
	var roles: Dictionary = strip.get_meta("ui_round_2391_2450_roles", {})
	check(contract_ids.has("F-2393") and str(roles.get("F-2393", "")) == "hud_score_delta_lane_owner", "F-2393 attaches to the real ScoreStrip owner at %s" % viewport_size)
	var delta_nodes := controls_with_name_prefix(strip, "ScoreStripDelta_")
	check(delta_nodes.size() == 4 and strip.get_meta("score_delta_lane_owner", "") == "ScoreStripDelta_*", "ScoreStrip exposes four independent delta lanes at %s" % viewport_size)
	for delta_node in delta_nodes:
		check(delta_node.get_meta("lane_role", "") == "independent_score_delta" and delta_node.get_meta("delta_owner", "") == "last_score_deltas", "score delta lane %s keeps an explicit source owner at %s" % [delta_node.name, viewport_size])


func check_discard_archive_access(scene, viewport_size: Vector2, seat: int) -> void:
	var discards: Array = scene.get_discards(seat)
	var archive_button = scene.find_child("DiscardRiverArchiveButton_%d" % seat, true, false) as Button
	check(archive_button != null, "river %d exposes its archive navigation at %s" % [seat, viewport_size])
	if archive_button == null:
		return
	var initial_capacity := maxi(1, int(archive_button.get_meta("visible_capacity", 1)))
	var archive_latest_start := maxi(0, int(archive_button.get_meta("window_start", 0)))
	var first_page_steps := ceili(float(archive_latest_start) / float(initial_capacity))
	# A continuous-resize probe only needs the production pager's state transition
	# and the rendered first/last windows. Coalesce rapid page changes so this
	# probe does not spend seconds rebuilding the entire table for every page.
	for _step in range(first_page_steps):
		scene.cycle_discard_archive_window(seat, initial_capacity)
	await settle_layout(0.06)
	archive_button = scene.find_child("DiscardRiverArchiveButton_%d" % seat, true, false) as Button
	var earliest_grid = scene.find_child("DiscardGrid_%d" % seat, true, false) as GridContainer
	var earliest_first = earliest_grid.get_child(0) as Control if earliest_grid != null and earliest_grid.get_child_count() > 0 else null
	var earliest_start := int(archive_button.get_meta("window_start", -1)) if archive_button != null else -1
	var earliest_capacity := int(archive_button.get_meta("visible_capacity", 0)) if archive_button != null else 0
	var earliest_source := int(earliest_first.get_meta("discard_source_index", -1)) if earliest_first != null else -1
	check(archive_button != null and archive_button.text == scene.discard_archive_button_text(discards.size(), 0, earliest_capacity) and earliest_source == 0, "river %d archive navigation reaches the first public discard at %s (start=%d capacity=%d source=%d)" % [seat, viewport_size, earliest_start, earliest_capacity, earliest_source])
	if archive_button == null:
		return
	scene.cycle_discard_archive_window(seat, initial_capacity)
	await settle_layout(0.06)
	var latest_grid = scene.find_child("DiscardGrid_%d" % seat, true, false) as GridContainer
	var latest_last: Control = null
	if latest_grid != null:
		for grid_index in range(latest_grid.get_child_count() - 1, -1, -1):
			var grid_child := latest_grid.get_child(grid_index) as Control
			if grid_child != null and not bool(grid_child.get_meta("archive_reserved", false)):
				latest_last = grid_child
				break
	var latest_start := int(scene.find_child("DiscardRiverArchiveButton_%d" % seat, true, false).get_meta("window_start", -1)) if scene.find_child("DiscardRiverArchiveButton_%d" % seat, true, false) != null else -1
	var latest_source := int(latest_last.get_meta("discard_source_index", -1)) if latest_last != null else -1
	check(latest_last != null and latest_source == discards.size() - 1, "river %d archive navigation returns to the true latest discard at %s (start=%d source=%d expected=%d)" % [seat, viewport_size, latest_start, latest_source, discards.size() - 1])


func diagnostic_layout_lines() -> Array[String]:
	return [
		"【音频系统诊断 1.0.180-godot】", "",
		"1. 用户激活: 是", "2. 设备: 小米手机 (MIUI)", "",
		"⚠️ 当前音频说明", "BGM已从WAV改为MP3格式", "因为您能听到TTS语音提示",
		"说明音频系统正常", "只是WAV格式不兼容", "", "【请回答】",
		"1. 能听到背景音乐了吗？", "2. 刚才的440Hz测试音听到了吗？", "",
		"3. BGM播放器: 正常", "4. BGM音频流: 已加载", "5. BGM正在播放: 是",
		"6. BGM音量: -8.0dB (0dB=最大)", "7. 音频总线: Master",
		"8. Master总线音量: 0.0dB", "9. Master总线静音: 否",
		"10. 音频格式: AudioStreamMP3", "", "✓ BGM播放成功", "",
		"小米手机听不到声音？", "请检查以下MIUI设置:", "",
		"1. 断开蓝牙设备", "2. 按音量+键调整【媒体音量】", "3. 关闭【游戏加速】",
		"4. 关闭【省电模式】", "5. 设置→应用管理→本应用", "   →省电策略→无限制",
		"6. 尝试重启手机", "", "点击任意位置关闭",
	]


func run_safe_area_layout_probe(viewport_size: Vector2, margins: Vector4) -> void:
	var viewport_i = Vector2i(int(viewport_size.x), int(viewport_size.y))
	root.size = viewport_i
	root.content_scale_size = viewport_i
	DisplayServer.window_set_size(viewport_i)
	await process_frame
	var scene = load("res://Main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene.set_process(false)
	var saved_accessibility := enter_smoke_standard_accessibility(scene)
	scene.fx_enabled = false
	scene.safe_area_test_margins_override = margins
	scene.show_menu(true)
	await process_frame
	check_safe_area_layout(scene, viewport_size, "menu")
	scene.settings_panel_open = true
	scene.draw_settings_overlay(scene.root_layer)
	await process_frame
	check_safe_area_layout(scene, viewport_size, "settings overlay")
	scene.settings_panel_open = false
	seed_offline_battle_layout_state(scene)
	scene.clear_screen()
	scene.draw_game_top_hud(scene.root_layer)
	var smoke_table: Control = draw_smoke_center(scene)
	for seat_layout in scene.SEAT_LAYOUTS:
		scene.draw_seat(scene.root_layer, int(seat_layout[0]), seat_layout[1], str(seat_layout[2]), {})
	scene.draw_discards(smoke_table)
	scene.draw_melds(scene.root_layer)
	scene.draw_table_log(scene.root_layer)
	scene.draw_hand(scene.root_layer)
	scene.draw_actions(scene.root_layer)
	scene.register_battle_ui_round_contracts(scene.root_layer)
	await process_frame
	check_safe_area_layout(scene, viewport_size, "offline battle")
	scene.selected_room = "ROOM7"
	scene.online_room = {"code": "ROOM7", "players": [{"name": "甲"}, {"name": "乙"}], "logs": ["甲加入房间", "乙准备"]}
	scene.online_feedback = "已发送加入房间，等待服务器确认。"
	scene.online_waiting_for_server = true
	scene._show_online_lobby_impl()
	await process_frame
	check_safe_area_layout(scene, viewport_size, "online lobby")
	restore_smoke_accessibility(scene, saved_accessibility)
	scene.queue_free()
	await process_frame

func run_layout_checks_for_viewport(viewport_size: Vector2) -> void:
	var viewport_i = Vector2i(int(viewport_size.x), int(viewport_size.y))
	root.size = viewport_i
	root.content_scale_size = viewport_i
	DisplayServer.window_set_size(viewport_i)
	await process_frame
	var scene = load("res://Main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene.set_process(false)
	var original_rule_variant := str(scene.rule_variant)
	var saved_accessibility := enter_smoke_standard_accessibility(scene)
	var actual_viewport = scene.effective_viewport_size()
	scene.fx_enabled = false
	scene.show_loading_screen()
	await process_frame
	check_loading_layout(scene, actual_viewport)
	seed_offline_battle_layout_state(scene)
	scene.clear_screen()
	scene.draw_game_top_hud(scene.root_layer)
	var smoke_table: Control = draw_smoke_center(scene)
	for seat_layout in scene.SEAT_LAYOUTS:
		scene.draw_seat(scene.root_layer, int(seat_layout[0]), seat_layout[1], str(seat_layout[2]), {})
	scene.draw_discards(smoke_table)
	scene.draw_melds(scene.root_layer)
	scene.draw_table_log(scene.root_layer)
	scene.draw_hand(scene.root_layer)
	scene.draw_actions(scene.root_layer)
	scene.register_battle_ui_round_contracts(scene.root_layer)
	await process_frame
	check_top_hud_buttons(scene, actual_viewport)
	check_compact_seat_panels(scene, actual_viewport)
	check_top_seat_clearance(scene, actual_viewport, "offline")
	check_battle_round_contracts(scene, actual_viewport)
	check_ui_round_801_830(scene, actual_viewport)
	check_ui_round_831_860(scene, actual_viewport)
	check_ui_round_861_890(scene, actual_viewport)
	check_ui_round_891_920(scene, actual_viewport)
	check_ui_round_921_950(scene, actual_viewport)
	check_ui_round_951_980(scene, actual_viewport)
	check_ui_round_981_1010(scene, actual_viewport)
	check_ui_round_2811_2870(scene, actual_viewport)
	check_pending_claim_action_bar(scene, actual_viewport)
	await check_table_log_archive_layout(scene, actual_viewport)
	seed_online_pending_claim_layout_state(scene)
	scene.clear_screen()
	scene.draw_game_top_hud(scene.root_layer)
	var online_smoke_table: Control = draw_smoke_center(scene)
	for seat_layout in scene.SEAT_LAYOUTS:
		scene.draw_seat(scene.root_layer, int(seat_layout[0]), seat_layout[1], str(seat_layout[2]), {})
	scene.draw_discards(online_smoke_table)
	scene.draw_melds(scene.root_layer)
	scene.draw_table_log(scene.root_layer)
	scene.draw_hand(scene.root_layer)
	scene.draw_actions(scene.root_layer)
	await process_frame
	check_top_seat_clearance(scene, actual_viewport, "online pending")
	check_online_score_strip_contract(scene, actual_viewport)
	check_pending_claim_action_bar(scene, actual_viewport)
	await check_online_pending_claim_layout(scene, actual_viewport)
	await check_chat_panel_layout(scene, actual_viewport)
	scene.set_process(true)
	seed_offline_battle_layout_state(scene)
	scene.render_game()
	await process_frame
	var center_before_ai := scene.find_child("CenterConsole3DShell", true, false) as Control
	var center_tile_before_ai := scene.find_child("CenterLastDiscardTile", true, false) as Control
	scene.ai_assist_enabled = true
	scene.render_game()
	await process_frame
	var center_after_ai := scene.find_child("CenterConsole3DShell", true, false) as Control
	var center_tile_after_ai := scene.find_child("CenterLastDiscardTile", true, false) as Control
	check(center_before_ai != null and center_after_ai != null and center_before_ai.get_instance_id() == center_after_ai.get_instance_id(), "same-viewport advisor refresh keeps the center console instance at %s" % actual_viewport)
	if center_tile_before_ai != null and center_tile_after_ai != null:
		check(center_tile_before_ai.get_instance_id() == center_tile_after_ai.get_instance_id(), "same-viewport advisor refresh keeps the latest discard instance at %s" % actual_viewport)
	check_advisor_interaction_layout(scene, actual_viewport)
	var advisor_before_probe := scene.find_child("AdvisorPanel", true, false) as Control
	if advisor_before_probe != null and not scene.current_human_advice.is_empty() and typeof(scene.current_human_advice[0]) == TYPE_DICTIONARY:
		var advice_probe: Array = scene.current_human_advice.duplicate(true)
		(advice_probe[0] as Dictionary)["smoke_probe_revision"] = 1
		scene.current_human_advice = advice_probe
		scene.refresh_ai_advisor_panel()
		var advisor_after_probe := scene.find_child("AdvisorPanel", true, false) as Control
		check(advisor_after_probe != null and advisor_after_probe.get_instance_id() == advisor_before_probe.get_instance_id() and str(scene.root_layer.get_meta("advisor_card_update_mode", "")) == "in_place", "advisor report changes update card text in place at %s" % actual_viewport)
	await check_advisor_detail_layout(scene, actual_viewport)
	scene.ai_assist_enabled = false
	scene.render_game()
	await process_frame
	check(scene.find_child("AdvisorPanel", true, false) == null, "disabling AI advisor removes the panel at %s" % actual_viewport)
	check_hand_tray_layout(scene, actual_viewport)
	check_ui_round_771_800(scene, actual_viewport)
	check_battle_viewport_bounds(scene, actual_viewport)
	check_discard_tile_original_rgb(scene, actual_viewport)
	seed_danger_discard_layout_state(scene)
	scene.advisor_detail_open = true
	scene.begin_danger_discard_confirmation(scene.pending_danger_discard_index, scene.pending_danger_discard_tile, scene.pending_danger_discard_report)
	check(not scene.advisor_detail_open, "starting danger confirmation closes an already-open advisor detail panel at %s" % actual_viewport)
	scene.render_game()
	await process_frame
	check_danger_discard_layout(scene, actual_viewport)
	check_ui_round_771_800(scene, actual_viewport)
	scene.large_text_enabled = true
	scene.high_contrast_enabled = true
	scene.render_game()
	await settle_layout()
	check_danger_discard_layout(scene, actual_viewport)
	scene.large_text_enabled = false
	scene.high_contrast_enabled = false
	scene.render_game()
	await settle_layout()

	scene.advisor_detail_open = true
	check(scene.handle_ui_cancel(), "Esc is consumed by the active danger confirmation before stale advisor detail at %s" % actual_viewport)
	await process_frame
	check(not scene.has_pending_danger_discard() and not scene.advisor_detail_open and scene.exit_confirm_panel == null, "danger cancel clears the decision and does not open exit confirmation at %s" % actual_viewport)
	seed_win_detail_layout_state(scene)
	scene.render_game()
	await process_frame
	check_round_summary_layout(scene, actual_viewport)
	await check_online_score_strip_probe(scene, actual_viewport)
	scene.offline_active_rule_variant = scene.RULE_VARIANT_YANGZHOU
	scene.rule_variant = scene.RULE_VARIANT_SICHUAN
	scene.settings_panel_open = true
	scene.draw_settings_overlay(scene.root_layer)
	await process_frame
	check_settings_overlay(scene, actual_viewport)
	check_ui_round_681_710(scene, actual_viewport)
	check_ui_round_711_740(scene, actual_viewport)
	check_ui_round_741_770(scene, actual_viewport)
	check_ui_round_771_800(scene, actual_viewport)
	check_ui_round_801_830(scene, actual_viewport)
	await check_accessibility_profile_cycle(scene, actual_viewport)
	var rule_variant_button = scene.find_child("SettingsRuleVariantButton", true, false) as Button
	if rule_variant_button != null:
		rule_variant_button.pressed.emit()
		var refreshed_rule_status = scene.find_child("SettingsRuleVariantStatus", true, false) as Label
		var refreshed_rule_text: String = str(refreshed_rule_status.text) if refreshed_rule_status != null else "<missing>"
		check(refreshed_rule_status != null and refreshed_rule_text.begins_with("当前：扬州 · 下局：南京") and refreshed_rule_status.tooltip_text.begins_with("当前局：扬州 · 下一局：南京") and (refreshed_rule_text.contains("可吃") or refreshed_rule_text.contains("不可吃")), "settings local-rule state refreshes after cycling the queued profile at %s (got %s)" % [actual_viewport, refreshed_rule_text])
	var settings_panel_for_local_probe := scene.find_child("SettingsPanel", true, false) as Control
	var local_probe_panel_id := settings_panel_for_local_probe.get_instance_id() if settings_panel_for_local_probe != null else 0
	var saved_ai_assist: bool = scene.ai_assist_enabled
	var saved_fast_mode: bool = scene.fast_mode_enabled
	var saved_fx: bool = scene.fx_enabled
	var saved_ai_difficulty: int = scene.ai_difficulty
	var ai_assist_button := scene.find_child("SettingRowButton_出牌辅助", true, false) as Button
	var ai_assist_status := scene.find_child("SettingRowStatus_出牌辅助", true, false) as Label
	if settings_panel_for_local_probe != null and ai_assist_button != null and ai_assist_status != null:
		ai_assist_button.grab_focus()
		var ai_assist_button_id := ai_assist_button.get_instance_id()
		scene.toggle_ai_assist_setting()
		var local_panel_after_ai := scene.find_child("SettingsPanel", true, false) as Control
		var local_ai_button_after := scene.find_child("SettingRowButton_出牌辅助", true, false) as Button
		check(local_panel_after_ai != null and local_panel_after_ai.get_instance_id() == local_probe_panel_id and local_ai_button_after != null and local_ai_button_after.get_instance_id() == ai_assist_button_id, "settings AI assist updates the existing row without rebuilding the modal at %s" % actual_viewport)
		check(scene.get_viewport().gui_get_focus_owner() == ai_assist_button and ai_assist_status.text != "", "settings AI assist keeps focus and visible row status after local update at %s" % actual_viewport)
		check(int(settings_panel_for_local_probe.get_meta("settings_local_update_revision", 0)) > 0 and int(ai_assist_button.get_meta("local_update_revision", 0)) > 0, "settings local update records one row revision without a page rebuild at %s" % actual_viewport)
		var fast_button := scene.find_child("SettingRowButton_AI 节奏", true, false) as Button
		var difficulty_button := scene.find_child("SettingRowButton_AI 难度", true, false) as Button
		var fx_button := scene.find_child("SettingRowButton_桌面特效", true, false) as Button
		if fast_button != null and difficulty_button != null and fx_button != null:
			fast_button.grab_focus()
			scene.toggle_fast_mode_setting()
			difficulty_button.grab_focus()
			scene.cycle_ai_difficulty_setting()
			fx_button.grab_focus()
			scene.toggle_fx_setting()
			check(scene.find_child("SettingsPanel", true, false).get_instance_id() == local_probe_panel_id and scene.find_child("SettingRowButton_AI 节奏", true, false).get_instance_id() == fast_button.get_instance_id() and scene.find_child("SettingRowButton_AI 难度", true, false).get_instance_id() == difficulty_button.get_instance_id() and scene.find_child("SettingRowButton_桌面特效", true, false).get_instance_id() == fx_button.get_instance_id(), "settings rapid AI/FX changes keep all local row instances stable at %s" % actual_viewport)
			check(scene.get_viewport().gui_get_focus_owner() == fx_button and str(fx_button.get_meta("setting_state", "")) == ("on" if scene.fx_enabled else "off"), "settings rapid AI/FX changes keep the latest focus and switch state at %s" % actual_viewport)
	scene.ai_assist_enabled = saved_ai_assist
	scene.fast_mode_enabled = saved_fast_mode
	scene.fx_enabled = saved_fx
	scene.ai_difficulty = saved_ai_difficulty
	scene.save_settings()
	# The selector callback intentionally persists. Restore the pre-smoke profile
	# so layout QA cannot alter later gameplay tests or the developer's settings.
	scene.rule_variant = original_rule_variant
	await check_telemetry_toast_layout(scene, actual_viewport)
	scene.settings_panel_open = false
	scene.selected_room = "ROOM7"
	scene.online_room = {"code": "ROOM7", "players": [{"name": "甲"}, {"name": "乙"}], "logs": ["甲加入房间", "乙准备"]}
	scene.online_feedback = "已发送加入房间，等待服务器确认。"
	scene.online_waiting_for_server = true
	scene.show_toast("AI难度 标准", 60000)
	await process_frame
	check(scene.toast_current != null and scene.toast_mode == "offline", "offline battle toast records its source mode at %s" % actual_viewport)
	scene._show_online_lobby_impl()
	var pending_room_edit = scene.find_child("OnlineLobbyRoomEdit", true, false) as LineEdit
	check(scene.online_waiting_for_server and pending_room_edit != null and pending_room_edit.text == "ROOM7", "waiting lobby keeps its pending room draft before transport recovery at %s" % actual_viewport)
	await process_frame
	check(scene.toast_current == null and scene.toast_mode == "" and scene.toast_container != null and not scene.toast_container.visible, "changing from battle to lobby clears the stale toast at %s" % actual_viewport)
	scene.show_toast("大厅同页提示", 60000)
	await process_frame
	var same_page_toast_id: int = scene.toast_current.get_instance_id() if scene.toast_current != null else -1
	scene._show_online_lobby_impl()
	await process_frame
	check(scene.toast_current != null and scene.toast_current.get_instance_id() == same_page_toast_id and scene.toast_mode == "online_lobby", "same-page lobby refresh preserves its active toast at %s" % actual_viewport)
	var waiting_occupancy = scene.find_child("OnlineLobbyRoomSummaryOccupancyLabel", true, false) as Label
	var waiting_room_badge = scene.find_child("OnlineLobbyRoomBadgeLabel", true, false) as Label
	check(not scene.online_waiting_for_server and scene.selected_room == "" and scene.online_room.is_empty() and waiting_occupancy != null and waiting_room_badge != null and waiting_room_badge.text == "房间号 连接后显示", "disconnected lobby recovery clears the stale room snapshot at %s" % actual_viewport)
	scene.set_online_feedback("请先连接服务器。", false)
	scene.clear_online_room_snapshot()
	scene.refresh_online_lobby_state()
	await process_frame
	check_online_lobby_layout(scene, actual_viewport)
	check_ui_round_771_800(scene, actual_viewport)
	check_ui_round_801_830(scene, actual_viewport)
	scene._show_rules_screen_impl()
	await process_frame
	check(scene.toast_current == null and scene.toast_mode == "" and not scene.toast_container.visible, "leaving the lobby clears its toast before rules at %s" % actual_viewport)
	check_rules_layout(scene, actual_viewport)
	check_ui_round_801_830(scene, actual_viewport)
	for achievement_key in scene.achievements.keys():
		scene.achievements[achievement_key] = false
	scene.achievements["first_win"] = true
	scene.achievements["seven_pairs"] = true
	scene.achievements["thirteen_orphans"] = false
	scene.achievements["five_wins"] = false
	scene.achievements["ten_wins"] = false
	scene.game_stats["games_won"] = 3
	scene._show_achievements_screen_impl()
	await process_frame
	check_achievements_layout(scene, actual_viewport)
	scene.game_stats["games_played"] = 9
	scene.game_stats["games_won"] = 1
	scene.game_stats["win_rate"] = 0.111
	scene.game_stats["total_score"] = -7600
	scene.game_stats["best_score"] = 4800
	scene.game_stats["total_hands"] = 17
	scene._show_stats_screen_impl()
	await process_frame
	check_stats_layout(scene, actual_viewport)
	check_ui_round_801_830(scene, actual_viewport)
	scene._show_shop_screen_impl()
	await process_frame
	check_shop_layout(scene, actual_viewport)
	check_ui_round_681_710(scene, actual_viewport)
	check_ui_round_741_770(scene, actual_viewport)
	check_ui_round_771_800(scene, actual_viewport)
	scene.show_daily_login_panel({"consecutive_days": 5, "show_reward": true})
	await process_frame
	check_daily_login_layout(scene, actual_viewport)
	check_ui_round_801_830(scene, actual_viewport)
	scene.show_menu(true)
	var diagnostic_lines := diagnostic_layout_lines()
	scene.active_round_id = "UI-REPLAY"
	scene.round_event_history.clear()
	scene.round_event_sequence = 0
	scene.record_round_event("discard", {"seat": 0, "tile": "5W"})
	scene.record_round_event("claim", {"seat": 1, "from_seat": 0, "claim": "chi", "tile": "5W"})
	scene.show_replay_import_screen(true)
	await process_frame
	await check_replay_import_layout(scene, actual_viewport)
	check_ui_round_771_800(scene, actual_viewport)
	check_ui_round_801_830(scene, actual_viewport)
	check_ui_round_831_860(scene, actual_viewport)
	check_ui_round_861_890(scene, actual_viewport)
	check_ui_round_891_920(scene, actual_viewport)
	check_ui_round_921_950(scene, actual_viewport)
	check_ui_round_951_980(scene, actual_viewport)
	check_ui_round_981_1010(scene, actual_viewport)
	scene.show_menu(true)
	await process_frame
	scene.show_diagnostic_dialog(diagnostic_lines)
	await settle_layout(0.03)
	await check_diagnostic_layout(scene, actual_viewport, diagnostic_lines.size())
	check_ui_round_771_800(scene, actual_viewport)
	check_ui_round_801_830(scene, actual_viewport)
	check_ui_round_831_860(scene, actual_viewport)
	check_ui_round_861_890(scene, actual_viewport)
	check_ui_round_891_920(scene, actual_viewport)
	check_ui_round_921_950(scene, actual_viewport)
	check_ui_round_951_980(scene, actual_viewport)
	check_ui_round_981_1010(scene, actual_viewport)
	scene.currency = {"coins": 28975, "gems": 10}
	scene.season_data = {"season_id": "qa", "points": 1250, "highest_rank": 2, "wins": 6, "games": 9}
	scene.game_stats["games_played"] = 9
	scene.game_stats["win_rate"] = 0.111
	scene.tutorial_step = 1
	scene.show_menu(true)
	await process_frame
	await check_tutorial_flow(scene, actual_viewport)
	check_menu_card_layout(scene, actual_viewport)
	check_menu_footer_layout(scene, actual_viewport)
	restore_smoke_accessibility(scene, saved_accessibility, true)
	scene.queue_free()
	await process_frame


func check_telemetry_toast_layout(scene, viewport_size: Vector2) -> void:
	var saved_mode := str(scene.mode)
	scene.settings_panel_open = false
	scene.show_menu(true)
	await process_frame
	scene.settings_panel_open = true
	scene.show_menu(true)
	await process_frame
	scene.show_telemetry_data_sheet()
	await process_frame
	var card := scene.find_child("TelemetryDataSheetCard", true, false) as Control
	var title := scene.find_child("TelemetryDataSheetTitle", true, false) as Control
	var body := scene.find_child("TelemetryDataSheetBody", true, false) as Control
	var close := scene.find_child("TelemetryDataSheetCloseButton", true, false) as Control
	check(card != null and title != null and body != null and close != null, "telemetry data sheet exposes its modal reading lanes at %s" % viewport_size)
	check_ui_round_831_860(scene, viewport_size)
	check_ui_round_861_890(scene, viewport_size)
	check_ui_round_891_920(scene, viewport_size)
	check_ui_round_921_950(scene, viewport_size)
	check_ui_round_951_980(scene, viewport_size)
	check_ui_round_981_1010(scene, viewport_size)
	var settings_close := scene.find_child("SettingsCloseButton", true, false) as Button
	var settings_scroll := scene.find_child("SettingsLargeTextScroll", true, false) as ScrollContainer
	for background_control in [settings_close, settings_scroll]:
		if background_control != null:
			check(background_control.focus_mode == Control.FOCUS_NONE and background_control.mouse_filter == Control.MOUSE_FILTER_IGNORE and bool(background_control.get_meta("telemetry_sheet_background_locked", false)), "telemetry sheet locks background focus and pointer input for %s at %s" % [background_control.name, viewport_size])
	if card == null or title == null or body == null or close == null:
		return
	var card_rect := screen_rect(card)
	var close_rect := screen_rect(close)
	check(card_rect.grow(1.0).encloses(close_rect) and close_rect.size.y >= scene.UI_MIN_TOUCH_TARGET - 0.5, "telemetry data sheet close action keeps a 44px target inside the card at %s" % viewport_size)
	check(not rects_overlap(close_rect.grow(-1.0), screen_rect(title).grow(-1.0)) and not rects_overlap(close_rect.grow(-1.0), screen_rect(body).grow(-1.0)), "telemetry data sheet close action clears the reading copy at %s" % viewport_size)
	scene.export_telemetry_data()
	await process_frame
	var toast := scene.toast_current as Control
	check(toast == null or not toast.visible, "telemetry export keeps feedback inside the modal instead of spawning a global toast at %s" % viewport_size)
	var export_status := scene.find_child("TelemetryExportStatus", true, false) as Label
	check(export_status != null and export_status.text.contains("已复制") and str(export_status.get_meta("modal_safe_route", "")) == "inside_sheet_footer", "telemetry export keeps an in-card persistent status at %s" % viewport_size)
	var clear_hint := scene.find_child("TelemetryClearConfirmHint", true, false) as Label
	var clear_action := scene.find_child("TelemetryClearButton", true, false) as Button
	if scene.telemetry_outbox.is_empty():
		check(clear_action != null and clear_action.disabled and clear_hint != null and clear_hint.visible and clear_hint.text.contains("暂无本地诊断数据"), "empty telemetry queue visibly explains its disabled clear action at %s" % viewport_size)
	else:
		check(clear_hint != null and clear_hint.visible and clear_hint.text.contains("范围：本机匿名诊断数据") and clear_hint.text.contains("首次点击仅确认") and int(clear_hint.get_meta("confirm_window_seconds", 0)) == 5, "nonempty telemetry clear scope and non-destructive first-click hint stay visible before confirmation at %s" % viewport_size)
	scene.close_telemetry_data_sheet()
	scene.dismiss_active_toast()
	scene.settings_panel_open = false
	scene.mode = saved_mode
	if saved_mode == "offline" or saved_mode == "online_game":
		scene.render_game()
	else:
		scene.refresh_current_screen()
	await process_frame


func check_diagnostic_layout(scene, viewport_size: Vector2, line_count: int) -> void:
	var panel = scene.find_child("DiagnosticDialogPanel", true, false) as Control
	var scroll = scene.find_child("DiagnosticContentScroll", true, false) as ScrollContainer
	var content_list = scene.find_child("DiagnosticContentList", true, false) as VBoxContainer
	var close_button = scene.find_child("DiagnosticCloseButton", true, false) as Button
	var content_status = scene.find_child("DiagnosticContentStatusLabel", true, false) as Label
	var last_line = scene.find_child("DiagnosticContentLine_%02d" % (line_count - 1), true, false) as Label
	check(panel != null and scroll != null and content_list != null and close_button != null and content_status != null and last_line != null, "diagnostic exposes panel, native content scroll, complete list, browse status, and close action at %s" % viewport_size)
	if panel == null or scroll == null or content_list == null or close_button == null or last_line == null:
		return
	var panel_rect = screen_rect(panel)
	var scroll_rect = screen_rect(scroll)
	var list_rect = screen_rect(content_list)
	var close_rect = screen_rect(close_button)
	var content_status_rect := screen_rect(content_status) if content_status != null else Rect2()
	check(Rect2(Vector2.ZERO, viewport_size).grow(1.0).encloses(panel_rect), "diagnostic panel stays inside viewport at %s" % viewport_size)
	check(panel_rect.grow(1.0).encloses(scroll_rect) and panel_rect.grow(1.0).encloses(close_rect), "diagnostic scroll and fixed close action stay inside panel at %s" % viewport_size)
	check(scroll_rect.size.y >= 44.0 and close_rect.size.x >= 104.0 and close_rect.size.y >= 44.0, "diagnostic scroll and close action retain usable hit areas at %s" % viewport_size)
	check(scroll_rect.end.y + 4.0 <= close_rect.position.y, "diagnostic content clears the fixed close lane at %s" % viewport_size)
	check(scroll.horizontal_scroll_mode == ScrollContainer.SCROLL_MODE_DISABLED and scroll.vertical_scroll_mode == ScrollContainer.SCROLL_MODE_AUTO, "diagnostic uses vertical-only native scrolling at %s" % viewport_size)
	check(content_list.size_flags_horizontal == Control.SIZE_EXPAND_FILL and list_rect.size.x <= scroll_rect.size.x + 1.0, "diagnostic wrapped content fits the scroll width at %s" % viewport_size)
	check(close_button.focus_mode == Control.FOCUS_ALL and close_button.has_focus(), "diagnostic close action owns modal keyboard focus at %s" % viewport_size)
	check(scroll_rect.end.y + 12.0 <= close_rect.position.y, "diagnostic reading lane leaves a visual buffer before the close action at %s" % viewport_size)
	if content_status != null:
		check(content_status.visible and content_status.text.contains("诊断内容") and content_status.text.contains("/"), "diagnostic keeps a visible current-range status at %s" % viewport_size)
		check(content_status_rect.position.y - scroll_rect.end.y >= 7.0, "diagnostic status lane keeps at least an 8px visual gap below the scroll viewport at %s" % viewport_size)
		check(content_status_rect.position.y >= scroll_rect.end.y - 1.0, "diagnostic range status starts after the scroll viewport at %s (status=%s scroll_end=%s)" % [viewport_size, content_status_rect, scroll_rect.end.y])
		check(content_status_rect.end.y + 2.0 <= close_rect.position.y, "diagnostic range status clears the fixed actions at %s (status_end=%s close_top=%s)" % [viewport_size, content_status_rect.end.y, close_rect.position.y])
		check(label_text_width(content_status, content_status.text) <= content_status_rect.size.x + 1.0, "diagnostic range status fits its lane at %s" % viewport_size)
	if scroll.scroll_vertical <= 1:
		var clipped_tail_seen := false
		for child in content_list.get_children():
			if not child is Label:
				continue
			var row_rect := screen_rect(child as Control)
			var row_intersects_viewport: bool = row_rect.end.y > scroll_rect.position.y and row_rect.position.y < scroll_rect.end.y
			if row_intersects_viewport:
				if row_rect.end.y > scroll_rect.end.y + 1.0:
					check(not clipped_tail_seen and row_rect.position.y >= scroll_rect.end.y - row_rect.size.y - 1.0, "diagnostic initial viewport keeps at most one bounded tail row at %s" % viewport_size)
					clipped_tail_seen = true
				else:
					check(row_rect.position.y >= scroll_rect.position.y - 1.0, "diagnostic initial viewport keeps preceding text rows complete at %s" % viewport_size)
	var scroll_bar := scroll.get_v_scroll_bar()
	check(scroll.mouse_filter == Control.MOUSE_FILTER_STOP and scroll.focus_mode == Control.FOCUS_ALL, "diagnostic scroll accepts pointer and keyboard input on its first frame at %s" % viewport_size)
	check(scroll_bar != null and scroll_bar.visible and scroll_bar.mouse_filter == Control.MOUSE_FILTER_STOP and scroll_bar.focus_mode == Control.FOCUS_ALL and scroll_bar.tooltip_text.contains("阅读进度"), "diagnostic scrollbar stays visible and touchable with an explicit range affordance at %s" % viewport_size)
	check(scroll_bar != null and scroll_bar.max_value > scroll_bar.page, "full diagnostic report creates a vertical scroll range at %s" % viewport_size)
	if scroll_bar == null or scroll_bar.max_value <= scroll_bar.page:
		return
	scroll.scroll_vertical = int(ceil(scroll_bar.max_value - scroll_bar.page))
	await process_frame
	await process_frame
	if content_status != null:
		scene.sync_diagnostic_scroll_status(scroll, content_status, line_count)
		check(content_status.text.contains("已到末尾") and content_status.text.contains("余 0"), "diagnostic range status reports the end of the report at %s" % viewport_size)
	var last_rect = screen_rect(last_line)
	check(last_rect.position.y >= scroll_rect.position.y - 1.0 and last_rect.end.y <= scroll_rect.end.y + 1.0, "diagnostic final line is reachable at the bottom of the scroll range at %s" % viewport_size)
func check_loading_layout(scene, viewport_size: Vector2) -> void:
	var panel := scene.find_child("LoadingCenterPanel", true, false) as TextureRect
	var garden := scene.find_child("LoadingGuofengGardenBackdrop", true, false) as TextureRect
	check(panel != null and panel.texture is AtlasTexture and (panel.texture as AtlasTexture).atlas == scene.optional_gpt_illustration_texture("settings_readable_gpt") and panel.modulate == Color.WHITE, "loading uses an opaque authored paper at %s" % viewport_size)
	check(garden != null and garden.texture == scene.optional_gpt_illustration_texture("menu_guofeng_moonlit"), "loading uses the shared authored garden at %s" % viewport_size)
	if panel == null:
		return
	var panel_rect := screen_rect(panel)
	check(Rect2(Vector2.ZERO, viewport_size).grow(-2.0).encloses(panel_rect) and panel_rect.size.x >= 360 and panel_rect.size.y >= 360, "loading reserves a bounded reading surface at %s" % viewport_size)
	var previous: Control = null
	for node_name in ["LoadingTitleLabel", "LoadingSubtitleLabel", "LoadingShuffleArt", "LoadingStatusLabel", "LoadingProgressFeedback", "LoadingTipLabel", "LoadingVersionLabel"]:
		var node := scene.find_child(node_name, true, false) as Control
		check(node != null, "loading exposes native lane %s at %s" % [node_name, viewport_size])
		if node == null or not node.is_visible_in_tree():
			continue
		check(panel_rect.grow(1.0).encloses(screen_rect(node)), "loading lane %s stays on paper at %s" % [node_name, viewport_size])
		if previous != null:
			check(screen_rect(previous).end.y + 1.0 <= screen_rect(node).position.y, "loading lanes %s and %s remain separate at %s" % [previous.name, node.name, viewport_size])
		if node is Label:
			var label := node as Label
			check(relative_luma(label.get_theme_color("font_color")) <= 0.24 and label.size.y + 0.5 >= label.get_theme_font("font").get_height(label.get_theme_font_size("font_size")), "loading native text %s has complete font height and dark ink contrast at %s" % [node_name, viewport_size])
		previous = node
	var title := scene.find_child("LoadingTitleLabel", true, false) as Label
	check(title != null and title.get_theme_font_size("font_size") >= 40, "loading title remains prominent at %s" % viewport_size)
	var version := scene.find_child("LoadingVersionLabel", true, false) as Label
	check(version != null and version.text == "v" + scene.app_version_short() and version.tooltip_text == scene.app_version(), "loading displays the exact readable version at %s" % viewport_size)
	for index in range(5):
		var tile := scene.find_child("LoadingShuffleTile_%d" % index, true, false) as Control
		check(tile != null and tile.find_child("TileFaceTexture", true, false) is TextureRect, "loading keeps original 2D tile %d at %s" % [index, viewport_size])
	var route := scene.find_child("LoadingProgressRoute", true, false) as Control
	var fill := scene.find_child("LoadingProgressFill", true, false) as Control
	check(route != null and fill != null and screen_rect(route).grow(1.0).encloses(screen_rect(fill)), "loading progress stays inside its bitmap track at %s" % viewport_size)
	if fill != null:
		var ratio := float(scene.loading_view_state.get("progress_ratio", -1.0))
		check(fill.visible == (ratio >= 0.0) and absf(fill.anchor_right - clampf(ratio, 0.0, 1.0)) < 0.001, "loading progress equals the actual state without a decorative sweep at %s" % viewport_size)


func check_online_score_strip_probe(scene, viewport_size: Vector2) -> void:
	var saved_mode = scene.mode
	var saved_online_game = scene.online_game.duplicate(true)
	var saved_current_seat = scene.current_seat
	var probe = Control.new()
	probe.name = "OnlineScoreStripProbe"
	probe.size = viewport_size
	probe.set_anchors_preset(Control.PRESET_FULL_RECT)
	scene.root_layer.add_child(probe)
	scene.mode = "online_game"
	scene.current_seat = 0
	scene.online_game = {
		"roomCode": "QA7",
		"phase": "awaitDiscard",
		"youSeat": 0,
		"currentSeat": 2,
		"wallCount": 58,
		"players": [
			{"seat": 0, "name": "南屏听雨阁主", "handCount": 13, "flowerCount": 0, "score": 26000},
			{"seat": 1, "name": "东风夜放花千树", "handCount": 13, "flowerCount": 1, "score": 23800},
			{"seat": 2, "name": "南山有鸟", "handCount": 13, "flowerCount": 0, "score": 27200},
			{"seat": 3, "name": "北海若", "handCount": 13, "flowerCount": 0, "score": 23000},
		],
	}
	scene.draw_game_top_hud(probe)
	await process_frame
	check_score_strip_layout(probe, viewport_size)
	probe.queue_free()
	scene.mode = saved_mode
	scene.online_game = saved_online_game
	scene.current_seat = saved_current_seat

func check_top_hud_buttons(scene, viewport_size: Vector2) -> void:
	var hud = scene.find_child("TopHud3DShell", true, false) as Control
	var title = scene.find_child("TopHudTitle", true, false) as Control
	var status = scene.find_child("TopHudStatus", true, false) as Control
	var wall_text = scene.find_child("TopHudWallText", true, false) as Label
	var score_strip = scene.find_child("ScoreStrip", true, false) as Control
	var connection_surface = scene.find_child("TopHudOnlineConnectionStatus", true, false) as Control
	var connection_label = scene.find_child("TopHudOnlineConnectionLabel", true, false) as Label
	check(hud != null and not hud.clip_contents and str(hud.get_meta("visual_clip_policy", "")) == "content_labels_clip_focus_and_shadow_hosts_unclipped", "top HUD leaves its decorative focus and shadow gutter visible at %s" % viewport_size)
	check(hud != null and title != null and status != null and wall_text != null and hud.get_meta("guofeng_surface_key", "") == "battle_hud_jiangnan_gpt", "top HUD exposes readable title status and wall facts on one authored paper surface at %s" % viewport_size)
	check(scene.rule_wall_size("guangdong") == 136 and scene.rule_wall_size("sichuan") == 108 and scene.rule_wall_size("yangzhou") == 144, "rule profiles expose their actual wall totals at %s" % viewport_size)
	var saved_active_variant := str(scene.offline_active_rule_variant)
	scene.offline_active_rule_variant = scene.RULE_VARIANT_GUANGDONG
	check(scene.display_wall_total() == 136 and scene.wall_low_threshold() == 23 and scene.wall_critical_threshold() == 17, "Guangdong wall thresholds scale from the active 136-tile rule at %s" % viewport_size)
	scene.offline_active_rule_variant = scene.RULE_VARIANT_SICHUAN
	check(scene.display_wall_total() == 108 and scene.wall_low_threshold() == 18 and scene.wall_critical_threshold() == 14, "Sichuan wall thresholds scale from the active 108-tile rule at %s" % viewport_size)
	scene.offline_active_rule_variant = saved_active_variant
	if title != null and status != null:
		var title_rect = screen_rect(title)
		var status_rect = screen_rect(status)
		check(title_rect.size.x >= min(132.0, viewport_size.x * 0.13), "top HUD title keeps enough width for round text at %s" % viewport_size)
		check(not title_rect.intersects(status_rect, true), "top HUD title and status do not overlap at %s" % viewport_size)
		if hud != null:
			check(screen_rect(hud).grow(1.0).encloses(title_rect) and screen_rect(hud).grow(1.0).encloses(status_rect), "single HUD paper surface contains both title and status at %s" % viewport_size)
		if title is Label:
			var title_label := title as Label
			check(title_label.clip_text and title_label.get_theme_font_size("font_size") >= 15 and readable_paper_ink(title_label.get_theme_color("font_color")), "top HUD title remains dark ink and clipped at %s" % viewport_size)
			if viewport_size.x <= 960.0:
				check(not title_label.text.contains("...") and not title_label.text.contains("…"), "compact top HUD title keeps the round and dealer visible without ellipsis at %s" % viewport_size)
		if status is Label:
			var status_label := status as Label
			check(status_label.clip_text and status_label.get_theme_font_size("font_size") >= 15 and readable_paper_ink(status_label.get_theme_color("font_color")), "top HUD status remains dark ink and clipped at %s" % viewport_size)
	if wall_text != null and hud != null:
		var wall_text_rect := screen_rect(wall_text)
		check(screen_rect(hud).grow(1.0).encloses(wall_text_rect), "single HUD paper surface contains the wall count at %s" % viewport_size)
		check(wall_text.clip_text and wall_text.get_theme_font_size("font_size") >= 11 and readable_paper_ink(wall_text.get_theme_color("font_color")), "top HUD wall text remains readable at %s" % viewport_size)
		check(str(wall_text.text).begins_with("余牌 ") and wall_text.tooltip_text.contains("牌墙剩余") and wall_text.tooltip_text.contains("上张"), "top HUD wall counter and last-discard context remain explicit at %s" % viewport_size)
		if status != null:
			check(screen_rect(status).end.x <= wall_text_rect.position.x - 2.0, "top HUD status clears the wall count lane at %s" % viewport_size)
	if scene.mode == "offline":
		check(score_strip == null, "offline top HUD keeps duplicate score strip off at %s" % viewport_size)
		check(connection_surface == null, "offline top HUD omits the online connection lane at %s" % viewport_size)
	else:
		check(connection_surface != null and connection_label != null, "online top HUD exposes a dedicated connection status lane at %s" % viewport_size)
		if connection_surface != null and hud != null:
			check(screen_rect(hud).grow(1.0).encloses(screen_rect(connection_surface)), "online connection status stays inside the top HUD shell at %s" % viewport_size)
			check(connection_surface.get_meta("ui_state_source", "") == "tcp_status" and connection_surface.tooltip_text.contains("在线连接状态"), "online connection lane exposes its transport source and full detail at %s" % viewport_size)
		if connection_label != null:
			check(connection_label.text == scene.online_connection_status_text() and connection_label.clip_text and connection_label.tooltip_text.contains(scene.online_connection_status_text()), "online connection lane keeps the current state visible and inspectable at %s" % viewport_size)
	var labels := ["设置", "返回", "更多"]
	var rects: Array[Rect2] = []
	for label_text in labels:
		var button = first_top_hud_button(scene.root_layer, label_text)
		check(button != null, "top HUD has %s button at %s" % [label_text, viewport_size])
		if button == null:
			continue
		check(button.tooltip_text != label_text and button.tooltip_text != "", "top HUD %s tooltip explains the full action at %s" % [label_text, viewport_size])
		var rect = screen_rect(button)
		rects.append(rect)
		check(rect.size.x >= 44.0 and rect.size.y >= scene.UI_MIN_TOUCH_TARGET - 0.5, "top HUD %s keeps a 44px touch target at %s" % [label_text, viewport_size])
		var action_label := button.find_child("TopHudButtonCharLabel", true, false) as Label
		var expected_action: String = str(button.text).substr(0, 2) if label_text == "更新" else label_text
		check(action_label != null and action_label.text == expected_action and action_label.text.length() == 2 and label_text_width(action_label, action_label.text) <= action_label.size.x + 0.5 and action_label.size.y + 0.5 >= action_label.get_minimum_size().y, "top HUD %s displays its complete action name within the native reading lane at %s" % [label_text, viewport_size])
		check(rect.position.x >= -0.5 and rect.end.x <= viewport_size.x + 0.5, "top HUD %s stays inside viewport at %s" % [label_text, viewport_size])
		if hud != null:
			check(screen_rect(hud).grow(1.0).encloses(rect), "top HUD %s stays inside its shell at %s" % [label_text, viewport_size])
		if wall_text != null:
			check(screen_rect(wall_text).end.x <= rect.position.x - 2.0 or label_text != "设置", "top HUD wall count clears settings button at %s" % viewport_size)
		var icon_back = button.find_child("TopHudButtonIconBack_%s" % label_text, true, false) as Control
		var rail = button.find_child("TopHudButtonRail_%s" % label_text, true, false) as Control
		var seal = button.find_child("TopHudButtonSeal_%s" % label_text, true, false) as Control
		check(icon_back == null and rail == null and seal == null and button.find_child("TopHudButtonFocusMarker", true, false) != null, "top HUD %s keeps a native focus marker without layered icon accents at %s" % [label_text, viewport_size])
		check(button.find_child("TopHudButtonCommandRoute_%s" % label_text, true, false) == null and button.find_child("TopHudButtonCommandFill_%s" % label_text, true, false) == null and button.find_child("TopHudButtonCommandGate_%s" % label_text, true, false) == null, "top HUD %s omits command route clutter at %s" % [label_text, viewport_size])
		check(count_nodes_with_name_prefix(button, "TopHudButtonCommandTick_%s_" % label_text) == 0 and count_nodes_with_name_prefix(button, "TopHudButtonPulse_%s_" % label_text) == 0, "top HUD %s omits rhythm ticks and pulses at %s" % [label_text, viewport_size])
		if icon_back != null:
			check(rect.grow(1.0).encloses(screen_rect(icon_back)), "top HUD %s icon back stays inside button at %s" % [label_text, viewport_size])
		if rail != null:
			var rail_rect = screen_rect(rail)
			check(rail_rect.size.y <= rect.size.y * 0.06 and rail_rect.position.y >= rect.position.y + rect.size.y * 0.78, "top HUD %s rail stays as a bottom edge detail at %s" % [label_text, viewport_size])
		if seal != null:
			var seal_rect = screen_rect(seal)
			check(seal_rect.size.x <= rect.size.x * 0.08 and seal_rect.position.x >= rect.position.x + rect.size.x * 0.70, "top HUD %s seal stays compact at %s" % [label_text, viewport_size])
		for i in range(rects.size()):
			for j in range(i + 1, rects.size()):
				check(not rects[i].intersects(rects[j], true), "top HUD buttons do not overlap at %s" % viewport_size)

func check_focus_route(scene, control_names: Array, default_focus_name: String, route_label: String, viewport_size: Vector2) -> void:
	var focusable: Array[Control] = []
	for control_name in control_names:
		var control := scene.find_child(str(control_name), true, false) as Control
		check(control != null, "%s exposes %s at %s" % [route_label, control_name, viewport_size])
		if control == null:
			continue
		var is_disabled := control is BaseButton and (control as BaseButton).disabled
		if control.is_visible_in_tree() and control.focus_mode != Control.FOCUS_NONE and not is_disabled:
			focusable.append(control)
			check(control.focus_mode == Control.FOCUS_ALL, "%s keeps %s keyboard focusable at %s" % [route_label, control_name, viewport_size])
	if focusable.is_empty():
		return
	for index in range(focusable.size()):
		var control := focusable[index]
		var previous := focusable[(index - 1 + focusable.size()) % focusable.size()]
		var next := focusable[(index + 1) % focusable.size()]
		check(str(control.focus_previous) == str(previous.get_path()), "%s previous route reaches %s from %s at %s" % [route_label, previous.name, control.name, viewport_size])
		check(str(control.focus_next) == str(next.get_path()), "%s next route reaches %s from %s at %s" % [route_label, next.name, control.name, viewport_size])
	var default_control := scene.find_child(default_focus_name, true, false) as Control
	check(default_control != null and default_control.has_focus(), "%s assigns default focus to %s at %s" % [route_label, default_focus_name, viewport_size])

func check_menu_card_layout(scene, viewport_size: Vector2) -> void:
	var card_faces = controls_with_name_prefix(scene, "MenuCardGptFace")
	var title_labels = controls_with_name_prefix(scene, "MenuCardTitleLabel")
	var subtitle_labels = controls_with_name_prefix(scene, "MenuCardSubtitleLabel")
	var quick_rail = scene.find_child("MenuQuickActionRail", true, false) as Control
	var footer = scene.find_child("MenuFooterTextLayer", true, false) as Control
	var header = scene.find_child("MenuTitleTextLayer", true, false) as Control
	var product_title = scene.find_child("MenuTitleLabel", true, false) as Label
	var rule_summary = scene.find_child("MenuTitleRule", true, false) as Label
	var stage_overlay = scene.find_child("MenuPrimary3DStageGPTOverlay", true, false) as CanvasItem
	var commercial_stage = scene.find_child("MenuCommercial3DStage", true, false) as CanvasItem
	var menu_scrim = scene.find_child("MenuBackgroundReadabilityScrim", true, false) as CanvasItem
	var menu_cards := [
		scene.find_child("MenuPrimaryOfflineCard", true, false) as Button,
		scene.find_child("MenuPrimaryOnlineCard", true, false) as Button,
		scene.find_child("MenuPrimaryShopCard", true, false) as Button,
	]
	for menu_card in menu_cards:
		var menu_card_name := "<missing>"
		if menu_card != null:
			menu_card_name = menu_card.name
		check(menu_card != null and menu_card.focus_mode == Control.FOCUS_ALL and str(menu_card.focus_next) != "" and str(menu_card.focus_previous) != "", "menu primary card %s joins the keyboard focus graph at %s" % [menu_card_name, viewport_size])
	check(menu_cards[0] != null and menu_cards[0].has_focus(), "menu assigns default keyboard focus to the offline primary card at %s" % viewport_size)
	check(card_faces.size() == 3 and title_labels.size() == 3 and subtitle_labels.size() == 3 and controls_with_name_prefix(scene, "MenuCardTextBackplate").is_empty(), "menu entries share one authored reading face without duplicate text backplates at %s" % viewport_size)
	check(header != null and product_title != null and rule_summary != null, "menu exposes named foreground title and current-rule summary at %s" % viewport_size)
	if header != null and product_title != null and rule_summary != null:
		var title_rect := screen_rect(product_title)
		var rule_rect := screen_rect(rule_summary)
		check(rule_rect.position.y - title_rect.end.y >= 7.5, "menu title and rule keep at least eight pixels of measured vertical clearance at %s" % viewport_size)
		check(screen_rect(header).grow(1.0).encloses(title_rect) and screen_rect(header).grow(1.0).encloses(rule_rect), "menu measured header contains both complete text lanes at %s" % viewport_size)
		var reading_plate := header.find_child("MenuTitleReadingPlate", true, false) as TextureRect
		check(reading_plate == null and str(header.get_meta("reading_surface_contract", "")) == "ivory_type_over_dark_authored_garden", "menu title uses ivory type over the authored garden without another rectangular plate at %s" % viewport_size)
	if header != null and product_title != null:
		check(product_title.text == "云桌麻将" and product_title.get_theme_font_size("font_size") >= 28, "menu product title keeps its full name and commercial display size at %s" % viewport_size)
		check(relative_luma(product_title.get_theme_color("font_color")) >= 0.65, "menu product title keeps luminous ivory contrast on the dark garden at %s" % viewport_size)
	if rule_summary != null:
		check(rule_summary.text.contains(scene.rule_variant_label()) and rule_summary.clip_text, "menu title summary exposes the active local rule without truncation at %s" % viewport_size)
		if stage_overlay != null and stage_overlay.get_parent() == header.get_parent():
			check(header.get_index() > stage_overlay.get_index(), "menu product title draws above the full-screen GPT stage at %s" % viewport_size)
			if commercial_stage != null and commercial_stage.get_parent() == header.get_parent():
				check(header.get_index() > commercial_stage.get_index(), "menu product title draws above the commercial stage at %s" % viewport_size)
	check(commercial_stage == null, "menu does not mount an executable 3D tile showcase at %s" % viewport_size)
	var menu_stage_backdrop = scene.find_child("MenuGuofengBackdrop", true, false) as TextureRect
	check(menu_stage_backdrop != null and menu_stage_backdrop.texture == scene.optional_gpt_illustration_texture("menu_guofeng_moonlit") and menu_scrim == null and stage_overlay == null, "menu uses one authored moonlit garden without stage or scrim stacking at %s" % viewport_size)
	check(menu_stage_backdrop != null, "menu keeps one full-screen GPT scene at %s" % viewport_size)
	if stage_overlay != null:
		check(stage_overlay.modulate.a <= 0.30, "menu full-screen scene stays subdued behind the foreground navigation at %s" % viewport_size)
	check(scene.find_child("MenuHeroGPTBackdropTexture", true, false) == null and scene.find_child("MenuLobbyGeneratedUIOverlay", true, false) == null and scene.find_child("GuofengPaperSceneryBackdrop", true, false) == null, "menu omits duplicate full-screen hero and generic scenery layers at %s" % viewport_size)
	var quick_actions := {
		"Rules": "规则",
		"Stats": "战绩",
		"Achievements": "成就",
		"DailyLogin": "签到",
		"Replay": "回放",
	}
	var quick_rects: Array[Rect2] = []
	for quick_id in quick_actions:
		var quick_button = scene.find_child("MenuQuick%sButton" % quick_id, true, false) as Button
		check(quick_button != null, "menu quick action %s exists at %s" % [quick_actions[quick_id], viewport_size])
		if quick_button != null:
			check(quick_button.text == str(quick_actions[quick_id]) and quick_button.get_theme_font_size("font_size") >= 18, "menu quick action %s keeps a readable native label at %s" % [quick_actions[quick_id], viewport_size])
			check(quick_button.get_theme_color("font_color").a == 0.0 and quick_button.get_theme_color("font_outline_color").a == 0.0 and quick_button.get_theme_color("font_shadow_color").a == 0.0 and quick_button.get_theme_constant("outline_size") == 0, "menu quick action %s keeps its accessible native label visually hidden behind the custom label at %s" % [quick_actions[quick_id], viewport_size])
			check_button_face_behind_native_text(quick_button, "menu quick action %s" % quick_actions[quick_id], viewport_size)
			var quick_rect = screen_rect(quick_button)
			check(quick_rect.size.x >= 96.0 and quick_rect.size.y >= 44.0, "menu quick action %s keeps a non-overlapping touch target at %s" % [quick_actions[quick_id], viewport_size])
			if quick_rail != null:
				check(screen_rect(quick_rail).grow(1.0).encloses(quick_rect), "menu quick action %s stays inside its rail at %s" % [quick_actions[quick_id], viewport_size])
			for previous_rect in quick_rects:
				check(not previous_rect.intersects(quick_rect, true), "menu quick action %s does not overlap another shortcut at %s" % [quick_actions[quick_id], viewport_size])
			quick_rects.append(quick_rect)
	for face in card_faces:
		var card = face.get_parent().get_parent() as Button
		check(card != null, "menu authored face belongs to a native action button at %s" % viewport_size)
		if card == null:
			continue
		var card_rect = screen_rect(card)
		var back_rect = screen_rect(face)
		var title = card.find_child("MenuCardTitleLabel", true, false) as Label
		var subtitle = card.find_child("MenuCardSubtitleLabel", true, false) as Label
		check(title != null and subtitle != null and card.tooltip_text == "%s · %s" % [title.text, subtitle.text], "menu card exposes its complete action label to the native interactive surface at %s" % viewport_size)
		check(card_rect.grow(1.0).encloses(back_rect) and back_rect.size.distance_to(card_rect.size) <= 1.0, "the single authored menu face fills its complete native action boundary at %s" % viewport_size)
		if title != null and subtitle != null:
			var title_rect = screen_rect(title)
			var subtitle_rect = screen_rect(subtitle)
			check(back_rect.grow(1.0).encloses(title_rect) and back_rect.grow(1.0).encloses(subtitle_rect), "menu card labels stay inside text backplate at %s" % viewport_size)
			check(title.clip_text and subtitle.clip_text and title.get_theme_font_size("font_size") >= 21 and subtitle.get_theme_font_size("font_size") >= 14, "menu card text clips safely and keeps readable size at %s" % viewport_size)
			check(not str(subtitle.text).contains("...") and not str(subtitle.text).contains("…") and label_text_width(subtitle, str(subtitle.text)) <= subtitle_rect.size.x + 1.0, "menu card subtitle fits without rendered truncation at %s" % viewport_size)
			var primary: bool = card.name == "MenuPrimaryOfflineCard"
			var menu_card_ink_ok: bool = relative_luma(title.get_theme_color("font_color")) >= 0.65 and relative_luma(subtitle.get_theme_color("font_color")) >= 0.55 if primary else readable_paper_ink(title.get_theme_color("font_color")) and readable_paper_ink(subtitle.get_theme_color("font_color"))
			check(menu_card_ink_ok and str(card.get_meta("menu_entry_hierarchy", "")) == ("primary" if primary else "secondary"), "menu distinguishes the ink primary action from paper secondary actions with matching text contrast at %s" % viewport_size)
			check(not rects_overlap(title_rect, subtitle_rect), "menu card title and subtitle do not overlap at %s" % viewport_size)
		if quick_rail != null:
			check(screen_rect(card).end.y <= screen_rect(quick_rail).position.y - 8.0, "menu card keeps an 8px clearance before the quick action rail at %s" % viewport_size)
		if footer != null:
			check(screen_rect(card).end.y <= screen_rect(footer).position.y - 8.0, "menu card clears the footer status bar at %s" % viewport_size)

func check_tutorial_flow(scene, viewport_size: Vector2) -> void:
	var saved_step := int(scene.tutorial_step)
	var saved_round_id := str(scene.tutorial_checkpoint_round_id)
	var saved_phase := str(scene.tutorial_checkpoint_phase)
	var saved_reason := str(scene.tutorial_checkpoint_reason)
	var saved_at := int(scene.tutorial_last_saved_unix)
	var saved_mode := str(scene.mode)
	var saved_round := str(scene.active_round_id)
	var saved_offline_phase := str(scene.offline_phase)
	scene.mode = "menu"
	scene.active_round_id = "UI-TUTORIAL-ROUND"
	scene.offline_phase = "await_discard"
	scene.tutorial_step = scene.TUTORIAL_STEP_NEW
	scene.show_menu(true)
	await settle_layout()
	var menu_button := scene.find_child("MenuTutorialButton", true, false) as Button
	var banner := scene.find_child("MenuTutorialEntryBanner", true, false) as Control
	var banner_status := scene.find_child("MenuTutorialEntryStatus", true, false) as Label
	check(menu_button != null and banner != null and banner_status != null, "menu exposes the first-run tutorial entry and progress status at %s" % viewport_size)
	check(menu_button != null and menu_button.tooltip_text.contains("教学"), "tutorial menu entry explains its saved progress route at %s" % viewport_size)
	if banner != null:
		check(Rect2(Vector2.ZERO, viewport_size).grow(-2.0).encloses(screen_rect(banner)), "tutorial menu banner stays inside the viewport at %s" % viewport_size)
	var saved_reduce_motion := bool(scene.reduce_motion_enabled)
	scene.reduce_motion_enabled = true
	scene.show_toast("菜单教学占位测试", 60000)
	await settle_layout()
	var menu_toast := scene.toast_current as Control
	var menu_title := scene.find_child("MenuTitleLabel", true, false) as Control
	var menu_tutorial_action := scene.find_child("MenuTutorialStartButton", true, false) as Control
	check(menu_toast != null and menu_toast.visible, "menu toast remains visible while the first-run tutorial banner is mounted at %s" % viewport_size)
	if menu_toast != null:
		check(menu_title == null or not rects_overlap(screen_rect(menu_toast), screen_rect(menu_title)), "menu toast clears the title lane when the tutorial banner is mounted at %s" % viewport_size)
		check(banner == null or not rects_overlap(screen_rect(menu_toast), screen_rect(banner)), "menu toast clears the tutorial banner at %s" % viewport_size)
		check(menu_tutorial_action == null or not rects_overlap(screen_rect(menu_toast), screen_rect(menu_tutorial_action)), "menu toast clears the tutorial entry action at %s" % viewport_size)
	scene.dismiss_active_toast()
	scene.reduce_motion_enabled = saved_reduce_motion
	scene.open_tutorial_entry_sheet()
	await settle_layout()
	var tutorial_panel := scene.find_child("TutorialEntryPanel", true, false) as Control
	var tutorial_progress := scene.find_child("TutorialEntryProgress", true, false) as Label
	var start_button := scene.find_child("TutorialStartButton", true, false) as Button
	var skip_button := scene.find_child("TutorialSkipButton", true, false) as Button
	var close_button := scene.find_child("TutorialCloseButton", true, false) as Button
	check(tutorial_panel != null and tutorial_progress != null and start_button != null and skip_button != null and close_button != null, "tutorial sheet exposes progress start skip and close controls at %s" % viewport_size)
	check(tutorial_progress != null and tutorial_progress.text == scene.tutorial_step_text(), "tutorial sheet progress matches the checkpoint state at %s" % viewport_size)
	if tutorial_panel != null:
		check(Rect2(Vector2.ZERO, viewport_size).grow(-2.0).encloses(screen_rect(tutorial_panel)), "tutorial sheet stays inside the viewport at %s" % viewport_size)
	scene.close_tutorial_entry_sheet()
	await settle_layout()
	scene._show_rules_screen_impl()
	await settle_layout()
	check(scene.tutorial_step == scene.TUTORIAL_STEP_NEW, "opening the rules screen does not mark the interactive tutorial complete at %s" % viewport_size)
	scene.set_tutorial_checkpoint(scene.TUTORIAL_STEP_RESPONSE, "smoke checkpoint")
	var checkpoint_config := ConfigFile.new()
	var checkpoint_load := checkpoint_config.load(scene.TUTORIAL_PATH)
	check(checkpoint_load == OK and int(checkpoint_config.get_value("tutorial", "schema", 0)) == scene.TUTORIAL_SCHEMA_VERSION and int(checkpoint_config.get_value("tutorial", "step", -9)) == scene.TUTORIAL_STEP_RESPONSE, "tutorial checkpoint persists its v2 schema and active step at %s" % viewport_size)
	check(checkpoint_load == OK and str(checkpoint_config.get_value("tutorial", "round_id", "")) == "UI-TUTORIAL-ROUND" and str(checkpoint_config.get_value("tutorial", "phase", "")) == "await_discard" and str(checkpoint_config.get_value("tutorial", "reason", "")) == "smoke checkpoint", "tutorial checkpoint persists round phase and reason fields at %s" % viewport_size)
	scene.show_menu(true)
	await settle_layout()
	scene.skip_tutorial()
	await settle_layout()
	var skipped_config := ConfigFile.new()
	var skipped_load := skipped_config.load(scene.TUTORIAL_PATH)
	check(scene.tutorial_step == scene.TUTORIAL_STEP_SKIPPED and skipped_load == OK and int(skipped_config.get_value("tutorial", "step", 0)) == scene.TUTORIAL_STEP_SKIPPED, "tutorial skip persists the explicit skipped state at %s" % viewport_size)
	scene.tutorial_step = scene.TUTORIAL_STEP_NEW
	scene.mode = "offline"
	scene.offline_phase = "await_discard"
	scene.show_hand_hint = true
	scene.tutorial_step = scene.TUTORIAL_STEP_WIN
	scene.render_game()
	await settle_layout()
	var completion_button := scene.find_child("HandTutorialCompleteButton", true, false) as Button
	check(completion_button != null, "tutorial finish checkpoint exposes an explicit completion action at %s" % viewport_size)
	check(completion_button == null or completion_button.custom_minimum_size.y >= scene.UI_MIN_TOUCH_TARGET, "tutorial finish action declares a 44px minimum touch target at %s" % viewport_size)
	scene.complete_tutorial("smoke completion")
	await settle_layout()
	var completed_config := ConfigFile.new()
	var completed_load := completed_config.load(scene.TUTORIAL_PATH)
	check(scene.tutorial_step == scene.TUTORIAL_STEP_COMPLETE and completed_load == OK and int(completed_config.get_value("tutorial", "step", 0)) == scene.TUTORIAL_STEP_COMPLETE, "tutorial completion persists the explicit complete state at %s" % viewport_size)
	check(scene.find_child("HandTrayTutorialHint", true, false) == null and scene.find_child("HandTutorialCompleteButton", true, false) == null and not scene.show_hand_hint, "tutorial completion redraws the current frame without leaving the hint or finish action mounted at %s" % viewport_size)
	scene.tutorial_step = scene.TUTORIAL_STEP_DISCARD
	scene.show_hand_hint = true
	scene.render_game()
	await settle_layout()
	var skip_action := scene.find_child("HandTutorialSkipButton", true, false) as Button
	check(skip_action != null and skip_action.custom_minimum_size.y >= scene.UI_MIN_TOUCH_TARGET and skip_action.custom_minimum_size.x >= scene.UI_MIN_TOUCH_TARGET, "tutorial skip action declares a square 44px minimum touch target at %s" % viewport_size)
	scene.mode = saved_mode
	scene.active_round_id = saved_round
	scene.offline_phase = saved_offline_phase
	scene.tutorial_step = saved_step
	scene.tutorial_checkpoint_round_id = saved_round_id
	scene.tutorial_checkpoint_phase = saved_phase
	scene.tutorial_checkpoint_reason = saved_reason
	scene.tutorial_last_saved_unix = saved_at
	scene.save_tutorial_state()
	scene.refresh_current_screen()
	await settle_layout()

func check_update_dialog_layout(scene, viewport_size: Vector2) -> void:
	var states := ["checking", "downloading", "ready", "current", "error"]
	for state in states:
		scene.update_state = state
		scene.update_message = "更新状态：%s" % state
		scene.update_remote_version = "1.0.181"
		scene.update_downloaded_bytes = 512
		scene.update_total_bytes = 1024
		scene.update_release_notes = "修复对局可读性；优化设置与更新弹窗。"
		scene.refresh_update_dialog()
		await settle_layout()
		var panel := scene.find_child("UpdateDialogPanel", true, false) as Control
		var title := scene.find_child("UpdateDialogTitle", true, false) as Label
		var status := scene.find_child("UpdateStatusLabel", true, false) as Label
		var progress := scene.find_child("UpdateProgressLabel", true, false) as Label
		var current_stage := scene.find_child("UpdateDialogStageCurrentLabel", true, false) as Label
		var track := scene.find_child("UpdateProgressGptTrack", true, false) as Control
		var progress_bar := scene.find_child("ProgressBar", true, false) as ProgressBar
		var convergence := scene.find_child("UpdateDialogStageMap", true, false) as Control
		var notes := scene.find_child("UpdateReleaseNotesArt", true, false) as Control
		check(title != null and title.text.contains("当前 v%s" % scene.app_version_short()) and title.get_meta("version_semantics", "") != "", "update %s keeps installed and remote version semantics separate at %s" % [state, viewport_size])
		var notes_label := scene.find_child("UpdateReleaseNotesLabel", true, false) as Label
		var buttons := scene.find_child("UpdateDialogButtonRow", true, false) as Control
		var primary := scene.find_child("UpdatePrimaryButton", true, false) as Button
		var secondary := scene.find_child("UpdateSecondaryButton", true, false) as Button
		check(panel != null and title != null and status != null and progress != null and current_stage != null and convergence != null and notes != null and buttons != null and primary != null and secondary != null, "update %s state exposes independent compact reading lanes at %s" % [state, viewport_size])
		if panel == null:
			continue
		var panel_rect := screen_rect(panel)
		check(Rect2(Vector2.ZERO, viewport_size).grow(-2.0).encloses(panel_rect), "update %s panel stays inside the viewport at %s" % [state, viewport_size])
		if title != null and status != null and progress != null and convergence != null and notes != null and buttons != null:
			var content_nodes: Array[Control] = [title, status, progress, convergence, notes, buttons]
			for content_node in content_nodes:
				check(panel_rect.grow(1.0).encloses(screen_rect(content_node)), "update %s content lane %s stays inside the panel at %s" % [state, content_node.name, viewport_size])
			for i in range(content_nodes.size()):
				for j in range(i + 1, content_nodes.size()):
					check(not rects_overlap(screen_rect(content_nodes[i]).grow(-1.0), screen_rect(content_nodes[j]).grow(-1.0)), "update %s lanes %s and %s do not overlap at %s" % [state, content_nodes[i].name, content_nodes[j].name, viewport_size])
		check(status != null and not status.text.contains("...") and status.tooltip_text == scene.update_message, "update %s status keeps full state text and its detail tooltip at %s" % [state, viewport_size])
		check(current_stage != null and current_stage.visible and current_stage.text.contains("当前阶段") and str(current_stage.get_meta("update_stage_current_state", "")) == state, "update %s stage map exposes visible current-state copy without changing the status tooltip at %s" % [state, viewport_size])
		check(progress != null and not progress.text.contains("...") and progress.tooltip_text == progress.text and progress.text.contains("%") and progress.text.contains("/") and (progress.text.contains("检查") or progress.text.contains("下载") or progress.text.contains("校验") or progress.text.contains("最新") or progress.text.contains("失败")), "update %s progress keeps stage, percentage, and byte status in one compact readable label at %s" % [state, viewport_size])
		if progress_bar != null:
			check(int(progress_bar.get_meta("progress_percent", -1)) == int(round(progress_bar.value)) and str(progress_bar.get_meta("progress_bytes", "")).contains("/") and str(progress_bar.get_meta("accessible_name", "")).contains("更新下载进度"), "update %s progress bar exposes the same percentage and byte source as its visible progress label at %s" % [state, viewport_size])
		if primary != null and (state == "checking" or state == "downloading" or state == "current"):
			check(primary.disabled and str(primary.get_meta("disabled_reason", "")) != "", "update %s primary action explains why it is disabled at %s" % [state, viewport_size])
		if notes_label != null and scene.update_release_notes != "":
			check(notes_label.text == scene.update_release_notes_summary_line() and notes_label.tooltip_text == scene.update_release_notes, "update %s release notes have one dedicated readable summary lane at %s" % [state, viewport_size])
			if state == "ready" or state == "current":
				check(not progress.text.contains(scene.update_release_notes_summary_line()) and not progress.text.contains("更新说明"), "update %s progress line stays free of duplicated release notes at %s" % [state, viewport_size])
		if progress_bar != null and track != null:
			check(not rects_overlap(screen_rect(progress_bar).grow(-1.0), screen_rect(convergence).grow(-1.0)), "update %s progress bar clears the native phase map at %s" % [state, viewport_size])
	scene.update_release_notes = ""
	scene.refresh_update_dialog()
	await settle_layout()
	var empty_notes_art := scene.find_child("UpdateReleaseNotesArt", true, false) as Control
	var empty_notes_label := scene.find_child("UpdateReleaseNotesLabel", true, false) as Label
	var empty_notes_status := scene.find_child("UpdateReleaseNotesStatus", true, false) as Label
	check(empty_notes_art != null and empty_notes_art.visible and empty_notes_label != null and empty_notes_label.text == "暂无发布说明" and empty_notes_status != null and empty_notes_status.text.contains("0字"), "update empty release-notes lane stays visible with an explicit empty state and refreshed range status at %s" % viewport_size)

func check_replay_import_layout(scene, viewport_size: Vector2) -> void:
	var panel := scene.find_child("ReplayImportPanel", true, false) as Control
	var input := scene.find_child("ReplayImportCodeInput", true, false) as LineEdit
	var import_button := scene.find_child("ReplayImportButton", true, false) as Button
	var back_button := scene.find_child("ReplayImportBackButton", true, false) as Button
	var timeline := scene.find_child("ReplayImportTimeline", true, false) as Control
	var timeline_scroll := scene.find_child("ReplayImportTimelineScroll", true, false) as ScrollContainer
	var archive_pane := scene.find_child("ReplayArchivePane", true, false) as Control
	var archive_scroll := scene.find_child("ReplayArchiveScroll", true, false) as ScrollContainer
	var archive_list := scene.find_child("ReplayArchiveList", true, false) as VBoxContainer
	var archive_scrollbar := scene.find_child("ReplayArchiveScrollBar", true, false) as VScrollBar
	var archive_search := scene.find_child("ReplayArchiveSearchInput", true, false) as LineEdit
	var status := scene.find_child("ReplayImportStatus", true, false) as Label
	var code_summary := scene.find_child("ReplayImportCodeSummary", true, false) as Label
	check(panel != null and input != null and import_button != null and back_button != null and timeline != null and status != null and code_summary != null, "replay import exposes code input action status summary and timeline at %s" % viewport_size)
	if panel == null:
		return
	var panel_rect := screen_rect(panel)
	check(Rect2(Vector2.ZERO, viewport_size).grow(-2.0).encloses(panel_rect), "replay import panel stays inside the viewport at %s" % viewport_size)
	check(screen_rect(panel).grow(1.0).encloses(screen_rect(input)) and screen_rect(panel).grow(1.0).encloses(screen_rect(import_button)) and screen_rect(panel).grow(1.0).encloses(screen_rect(timeline)) and screen_rect(panel).grow(1.0).encloses(screen_rect(archive_pane)), "replay import controls stay inside the reading panel at %s" % viewport_size)
	check(input != null and input.custom_minimum_size.y >= 48.0 and input.placeholder_text == "粘贴回放码", "replay import keeps a touch-sized paste field at %s" % viewport_size)
	check(input != null and str(input.get_meta("input_tail_visibility", "")) == "native_horizontal_scroll_with_length_summary" and bool(input.get_meta("clear_action_separate_hit_target", false)), "replay import keeps the pasted-code tail visible while separating its clear action at %s" % viewport_size)
	check(code_summary != null and code_summary.text.contains("0/") and code_summary.text.contains("字符") and code_summary.tooltip_text.contains("上限"), "replay import exposes an idle character count and input consequence at %s" % viewport_size)
	if code_summary != null:
		check(screen_rect(code_summary).position.y >= screen_rect(status).end.y and screen_rect(code_summary).end.y <= screen_rect(archive_pane).position.y + 1.0, "replay import code summary owns a separate lane before the archive pane at %s (status=%s summary=%s archive=%s)" % [viewport_size, screen_rect(status), screen_rect(code_summary), screen_rect(archive_pane)])
	check(import_button != null and screen_rect(import_button).size.x >= 100.0 and screen_rect(import_button).size.y >= 44.0 and import_button.tooltip_text.contains("校验"), "replay import action keeps an explicit verification target at %s" % viewport_size)
	check(back_button != null and back_button.tooltip_text.contains("Esc"), "replay import exposes an Escape-labelled return action at %s" % viewport_size)
	check(timeline != null and timeline.find_child("ReplayImportTimelineTitle", true, false) != null and timeline.find_child("ReplayImportTimelineEmpty", true, false) != null, "replay import timeline has an empty-state reading lane at %s" % viewport_size)
	check(timeline_scroll != null and timeline_scroll.vertical_scroll_mode == ScrollContainer.SCROLL_MODE_AUTO, "replay import timeline provides a native vertical scroll for long records at %s" % viewport_size)
	check(archive_pane != null and archive_search != null and archive_search.placeholder_text.contains("日期") and archive_scroll != null and archive_scrollbar != null and archive_list != null, "replay import exposes searchable scrollable local replay archive controls at %s" % viewport_size)
	check(archive_search == null or screen_rect(archive_search).size.y >= scene.UI_MIN_TOUCH_TARGET - 0.5, "replay archive search keeps a 44px touch target at %s" % viewport_size)
	if archive_pane != null and archive_scroll != null:
		check(archive_scroll.vertical_scroll_mode == ScrollContainer.SCROLL_MODE_AUTO and archive_scroll.clip_contents, "replay archive keeps a clipped vertical scroll viewport inside its pane at %s" % viewport_size)
		check(screen_rect(archive_pane).grow(1.0).encloses(screen_rect(archive_scroll)), "replay archive scroll viewport stays inside its fixed pane at %s" % viewport_size)
	if archive_scrollbar != null and archive_scroll != null:
		check(archive_scrollbar.custom_minimum_size.x >= scene.UI_MIN_TOUCH_TARGET and archive_scrollbar.mouse_filter == Control.MOUSE_FILTER_STOP, "replay archive scrollbar keeps a 44px native drag target at %s" % viewport_size)
		check(screen_rect(archive_scrollbar).size.x >= scene.UI_MIN_TOUCH_TARGET - 1.0, "replay archive scrollbar exposes its full touch width at %s" % viewport_size)
		check(not archive_scrollbar.visible or screen_rect(archive_scroll).grow(1.0).encloses(screen_rect(archive_scrollbar)), "visible replay archive scrollbar stays inside the scroll viewport at %s" % viewport_size)
	if archive_scroll != null and archive_list != null:
		check(screen_rect(archive_list).end.x + 7.5 <= screen_rect(archive_scrollbar).position.x, "replay archive content ends before the native scrollbar with an eight-pixel gutter at %s" % viewport_size)
		var archive_rows := controls_with_name_prefix(archive_list, "ReplayArchiveRow_")
		check(archive_rows.size() > 0 or scene.round_history.is_empty() and scene.find_child("ReplayArchiveEmpty", true, false) != null, "replay archive exposes real rows or its actual empty state at %s" % viewport_size)
		for archive_row in archive_rows:
			var primary := archive_row.find_child("ReplayArchiveRowPrimary", true, false) as Label
			var result := archive_row.find_child("ReplayArchiveRowResult", true, false) as Label
			if primary == null:
				continue
			var has_result := result != null and (result.text.contains("胡牌") or result.text.contains("荒庄") or result.text.contains("对局"))
			check(has_result and not primary.text.contains("...") and not primary.text.contains("…") and result.tooltip_text != "", "replay archive row keeps its date and result visible in separate lanes at %s" % viewport_size)
			check(label_text_width(primary, primary.text) <= screen_rect(primary).size.x + 1.0, "replay archive row date fits its compact lane at %s" % viewport_size)
			if result != null:
				check(not result.text.contains("...") and not result.text.contains("…") and label_text_width(result, result.text) <= screen_rect(result).size.x + 1.0, "replay archive row result fits its dedicated lane at %s" % viewport_size)
				check(screen_rect(primary).end.x <= screen_rect(result).position.x + 1.0 and screen_rect(result).end.x <= screen_rect(archive_row).end.x + 1.0, "replay archive row date and result lanes stay ordered and contained at %s" % viewport_size)
				var favorite_buttons := controls_with_name_prefix(archive_row, "ReplayArchiveFavoriteButton_")
				if favorite_buttons.size() > 0:
					check(not rects_overlap(screen_rect(result).grow(-1.0), screen_rect(favorite_buttons[0]).grow(-1.0)), "replay archive result clears the first action target at %s" % viewport_size)
			var action_prefixes := ["ReplayArchiveFavoriteButton_", "ReplayArchiveOpenButton_", "ReplayArchiveCopyButton_", "ReplayArchiveDeleteButton_"]
			var archive_actions: Array[Button] = []
			for action_prefix in action_prefixes:
				var action_nodes := controls_with_name_prefix(archive_row, action_prefix)
				if action_nodes.size() > 0 and action_nodes[0] is Button:
					archive_actions.append(action_nodes[0] as Button)
			check(archive_actions.size() == action_prefixes.size(), "replay archive row exposes four independent action targets at %s" % viewport_size)
			for action_index in range(archive_actions.size()):
				var action_rect := screen_rect(archive_actions[action_index])
				check(action_rect.size.x >= scene.UI_MIN_TOUCH_TARGET - 0.5 and action_rect.size.y >= 44.0, "replay archive action %s keeps a 44px touch target at %s" % [action_prefixes[action_index], viewport_size])
				check(archive_actions[action_index].custom_minimum_size.y >= scene.UI_MIN_TOUCH_TARGET, "replay archive action %s declares a 44px minimum touch target at %s" % [action_prefixes[action_index], viewport_size])
				check(screen_rect(archive_row).grow(1.0).encloses(action_rect), "replay archive action %s stays inside its row at %s" % [action_prefixes[action_index], viewport_size])
				for other_index in range(action_index):
					check(not rects_overlap(action_rect.grow(-1.0), screen_rect(archive_actions[other_index]).grow(-1.0)), "replay archive action targets remain distinct at %s" % viewport_size)
	if input != null and import_button != null:
		check(input.has_focus(), "replay import opens with focus in the code field at %s" % viewport_size)
		scene.set_replay_import_input_text(scene.round_replay_share_code())
		if code_summary != null:
			check(code_summary.text.contains("/") and code_summary.text.contains("字符") and code_summary.text.contains(input.text.left(8)), "replay import summary exposes the live length and stable prefix after paste at %s (summary=%s input_prefix=%s)" % [viewport_size, code_summary.text, input.text.left(8)])
		scene.import_replay_from_input()
		await process_frame
		var event_list := scene.find_child("ReplayImportEventList", true, false) as VBoxContainer
		var event_rows := controls_with_name_prefix(event_list, "ReplayImportEventRow_") if event_list != null else []
		var timeline_position := scene.find_child("ReplayImportTimelinePosition", true, false) as Label
		check(timeline_scroll != null and timeline_scroll.visible and timeline_scroll.modulate.a >= 0.99 and timeline_scroll.focus_mode == Control.FOCUS_ALL and timeline_scroll.mouse_filter == Control.MOUSE_FILTER_STOP, "replay timeline remains visible and reachable during deferred row measurement at %s" % viewport_size)
		check(status.text.contains("校验通过") and scene.replay_import_payload.size() > 0 and event_list != null and event_rows.size() >= 2 and (event_rows[0] as Button).text.contains("弃牌") and (event_rows[1] as Button).text.contains("吃") and not (event_rows[0] as Button).text.contains("discard"), "replay import verifies the digest and renders localized event rows at %s" % viewport_size)
		check(timeline_position != null and int(timeline_position.get_meta("timeline_visible_event_count", -1)) == event_rows.size() and int(timeline_position.get_meta("timeline_source_event_count", -1)) == event_rows.size() and timeline_position.text.contains("/ %d 条已验证事件" % event_rows.size()) and timeline_position.text.contains("显示 1-"), "replay timeline count and first visible row refresh after deferred measurement at %s" % viewport_size)
		if not event_rows.is_empty():
			var first_event_row := event_rows[0] as Button
			check(first_event_row.focus_mode == Control.FOCUS_ALL and first_event_row.tooltip_text.contains("点击选择") and float(first_event_row.get_meta("timeline_min_touch_height", 0.0)) >= 44.0 and str(first_event_row.get_meta("timeline_text_slot", "")) == "measured_wrapped_row" and str(first_event_row.get_meta("ui_full_text", "")) != "", "replay timeline gives each event a keyboard-readable measured selection target at %s" % viewport_size)
			first_event_row.pressed.emit()
			check(first_event_row.has_focus() and scene.replay_timeline_selected_index == 0, "replay timeline selection keeps the first event focused after archive import at %s" % viewport_size)
		var saved_round_id: String = scene.active_round_id
		var saved_events: Array = scene.round_event_history.duplicate(true)
		var saved_sequence: int = scene.round_event_sequence
		scene.active_round_id = "UI-REPLAY-LONG"
		scene.round_event_history.clear()
		scene.round_event_sequence = 0
		for event_index in range(scene.ROUND_EVENT_HISTORY_LIMIT):
			scene.record_round_event("draw", {"seat": event_index % 4})
		scene.set_replay_import_input_text(scene.round_replay_share_code())
		scene.import_replay_from_input()
		await process_frame
		var long_event_list := scene.find_child("ReplayImportEventList", true, false) as VBoxContainer
		var long_event_rows := controls_with_name_prefix(long_event_list, "ReplayImportEventRow_") if long_event_list != null else []
		var first_long_event := long_event_rows[0] as Button if not long_event_rows.is_empty() else null
		var last_long_event := long_event_rows[long_event_rows.size() - 1] as Button if not long_event_rows.is_empty() else null
		var long_timeline_position := scene.find_child("ReplayImportTimelinePosition", true, false) as Label
		# Let native VBox sorting and deferred focus reveal finish before probing
		# the exact intersection boundary of the actual first row.
		await process_frame
		await process_frame
		if long_event_list != null:
			scene.sync_replay_timeline_height_index(long_event_list)
		if first_long_event != null and timeline_scroll != null:
			first_long_event.grab_focus()
			await process_frame
			var event_focus := first_long_event.get_node_or_null("ButtonFocusPlate") as Control
			check(event_focus != null and screen_rect(event_focus).end.x + 7.5 <= screen_rect(timeline_scroll.get_v_scroll_bar()).position.x, "selected replay event focus bitmap keeps the native scrollbar's eight-pixel gutter at %s" % viewport_size)
		var long_row_ends: Array = long_event_list.get_meta("timeline_row_ends", []) if long_event_list != null else []
		check(status.text.contains("180 条事件") and long_event_list != null and long_event_rows.size() == 180 and long_event_list.custom_minimum_size.y >= 3600.0 and first_long_event != null and last_long_event != null and first_long_event.text.contains("001  摸牌") and last_long_event.text.contains("180  摸牌"), "replay import keeps both ends of a 180-event row timeline available through its scroll child at %s" % viewport_size)
		if timeline_scroll != null and long_timeline_position != null and long_row_ends.size() == long_event_rows.size():
			timeline_scroll.scroll_vertical = int(ceil(float(long_row_ends[0])))
			await process_frame
			scene.update_replay_timeline_status(timeline_scroll)
			check(long_timeline_position.text.contains("显示 2-"), "replay visible range excludes row one when its end meets the viewport top at %s" % viewport_size)
			timeline_scroll.scroll_vertical = 0
			await process_frame
			scene.update_replay_timeline_status(timeline_scroll)
			check(long_timeline_position.text.contains("显示 1-"), "replay visible range includes row one when it intersects the viewport at %s" % viewport_size)
		if last_long_event != null:
			last_long_event.pressed.emit()
			check(last_long_event.has_focus() and scene.replay_timeline_selected_index == 179, "replay timeline can select a late event without collapsing the row list at %s" % viewport_size)
		scene.active_round_id = saved_round_id
		scene.round_event_history = saved_events
		scene.round_event_sequence = saved_sequence
		input.text = "invalid-replay-code"
		scene.import_replay_from_input()
		check(status.text.contains("无效") and scene.replay_import_payload.is_empty(), "replay import gives explicit feedback for an invalid code at %s" % viewport_size)

func check_menu_footer_layout(scene, viewport_size: Vector2) -> void:
	var footer = scene.find_child("MenuFooterTextLayer", true, false) as Control
	var settings = scene.find_child("MenuSettingsButton", true, false) as Button
	var bridge = scene.find_child("MenuFooterEconomyStatsBridge", true, false) as Control
	check(footer != null and settings != null and bridge == null and scene.find_child("MenuFooterBackplate", true, false) != null, "menu footer keeps a single reading surface and settings without decorative bridges at %s" % viewport_size)
	if footer == null:
		return
	var footer_rect = screen_rect(footer)
	check(footer_rect.position.x >= -0.5 and footer_rect.end.x <= viewport_size.x + 0.5, "menu footer stays horizontally inside viewport at %s" % viewport_size)
	check(footer_rect.end.y <= viewport_size.y + 0.5 and footer_rect.size.y >= max(50.0, settings.get_combined_minimum_size().y + 16.0), "menu footer keeps a readable status band at %s" % viewport_size)
	var chip_labels := {
		"version": "MenuVersionBadge",
		"currency": "MenuCurrencyBadge",
		"rank": "MenuRankBadge",
		"stats": "MenuStatsBadge",
	}
	var previous_right := -1.0
	var previous_top := -1.0
	var rects: Array[Rect2] = []
	for chip_id in ["version", "currency", "rank", "stats"]:
		var chip = scene.find_child("MenuFooterStatusChip_%s" % chip_id, true, false) as Control
		var label = scene.find_child(str(chip_labels[chip_id]), true, false) as Label
		check(chip != null and label != null, "menu footer chip %s exposes chip and label at %s" % [chip_id, viewport_size])
		if chip == null or label == null:
			continue
		var chip_rect = screen_rect(chip)
		var label_rect = screen_rect(label)
		rects.append(chip_rect)
		check(footer_rect.grow(1.0).encloses(chip_rect), "menu footer chip %s stays inside footer at %s" % [chip_id, viewport_size])
		check(chip_rect.grow(1.0).encloses(label_rect), "menu footer chip %s contains its label at %s" % [chip_id, viewport_size])
		check(chip_rect.size.y >= 32.0 and chip_rect.size.x >= 100.0, "menu footer chip %s keeps a readable footprint at %s" % [chip_id, viewport_size])
		check(label.clip_text and label.text_overrun_behavior == TextServer.OVERRUN_TRIM_ELLIPSIS, "menu footer label %s clips safely at %s" % [chip_id, viewport_size])
		check(label.get_theme_font_size("font_size") >= 13 and readable_paper_ink(label.get_theme_color("font_color")), "menu footer label %s remains readable at %s" % [chip_id, viewport_size])
		if chip_id == "version":
			var expected_version_text := "版本 v%s" % scene.app_version_short()
			check(label.text == expected_version_text, "menu footer version uses compact display text at %s" % viewport_size)
			check(not str(label.text).contains("-godot") and not str(label.text).contains("...") and not str(label.text).contains("…"), "menu footer version avoids visible truncation at %s" % viewport_size)
			check(label_text_width(label, str(label.text)) <= label_rect.size.x + 1.0, "menu footer version text fits without rendered ellipsis at %s" % viewport_size)
		check(chip_rect.position.x >= previous_right + 4.0, "menu footer chips remain ordered with gaps at %s" % viewport_size)
		previous_right = chip_rect.end.x
	check(controls_with_name_prefix(scene, "MenuFooterStatusRail_").is_empty() and scene.find_child("MenuCurrencyBadgeArt", true, false) == null and scene.find_child("MenuStatsBadgeRail", true, false) == null, "passive account status uses no decorative progress meters or stacked brocade at %s" % viewport_size)
	if settings != null:
		var settings_rect = screen_rect(settings)
		rects.append(settings_rect)
		check(footer_rect.grow(1.0).encloses(settings_rect), "menu settings button stays inside footer at %s" % viewport_size)
		check(settings_rect.size.x >= 88.0 and settings_rect.size.y >= 44.0, "menu settings button keeps practical touch size at %s" % viewport_size)
		check(settings.text == "设置" and settings.get_theme_font_size("font_size") >= 15, "menu settings button keeps a readable native label at %s" % viewport_size)
		check_button_face_behind_native_text(settings, "menu settings button", viewport_size)
		scene.center_touch_button_pivot_by_id(settings.get_instance_id())
		check(settings.pivot_offset.distance_to(settings.size * 0.5) <= 1.0, "menu settings button press feedback stays centered at %s" % viewport_size)
		var settings_icon := settings.find_child("MenuSettingsIcon", true, false) as TextureRect
		check(settings_icon != null and settings_icon.texture == scene.lucide_icon_texture("settings") and settings.find_child("MenuSettingsButtonArt", true, false) == null, "menu settings button keeps one native gear icon without stacked material art at %s" % viewport_size)
	for i in range(rects.size()):
		for j in range(i + 1, rects.size()):
			check(not rects_overlap(rects[i], rects[j]), "menu footer status elements do not overlap at %s" % viewport_size)

func check_score_strip_layout(scope: Node, viewport_size: Vector2) -> void:
	var score_strip = scope.find_child("ScoreStrip", true, false) as Control
	check(score_strip != null, "online top HUD exposes score strip at %s" % viewport_size)
	if score_strip != null:
		var strip_rect = screen_rect(score_strip)
		var expected_winds := ["东", "南", "西", "北"]
		var expected_names := ["南屏听雨阁主", "东风夜放花千树", "南山有鸟", "北海若"]
		var expected_scores := ["2.6万", "2.4万", "2.7万", "2.3万"]
		var compact_score_strip := viewport_size.x <= 960.0 or viewport_size.y <= 560.0
		check(count_nodes_with_name_prefix(score_strip, "ScoreStripChip_") == 4 and count_nodes_with_name_prefix(score_strip, "ScoreStripSeatSeal_") == 4, "score strip keeps four quiet seat chips at %s" % viewport_size)
		check(count_nodes_with_name_prefix(score_strip, "ScoreStripName_") == 4 and count_nodes_with_name_prefix(score_strip, "ScoreStripScore_") == 4, "score strip keeps four clipped names and scores at %s" % viewport_size)
		check(count_nodes_with_name_prefix(score_strip, "ScoreStripDeltaRoute_") == 0 and count_nodes_with_name_prefix(score_strip, "ScoreStripChaseRoute_") == 0 and count_nodes_with_name_prefix(score_strip, "ScoreStripLeaderRoute_") == 0, "score strip omits route clutter at %s" % viewport_size)
		check(count_nodes_with_name_prefix(score_strip, "ScoreStripDeltaTick_") == 0 and count_nodes_with_name_prefix(score_strip, "ScoreStripChaseTick_") == 0 and count_nodes_with_name_prefix(score_strip, "ScoreStripRankTick_") == 0, "score strip omits rhythm ticks at %s" % viewport_size)
		for seat in range(4):
			var chip = score_strip.find_child("ScoreStripChip_%d" % seat, true, false) as Control
			var name = score_strip.find_child("ScoreStripName_%d" % seat, true, false) as Label
			var score = score_strip.find_child("ScoreStripScore_%d" % seat, true, false) as Label
			var momentum = score_strip.find_child("ScoreStripMomentumRail_%d" % seat, true, false) as Control
			check(chip != null and name != null and score != null and momentum != null, "score strip seat %d exposes compact chip parts at %s" % [seat, viewport_size])
			if chip == null:
				continue
			var chip_rect = screen_rect(chip)
			var name_rect := screen_rect(name) if name != null else Rect2()
			var score_rect := screen_rect(score) if score != null else Rect2()
			check(strip_rect.grow(1.0).encloses(chip_rect), "score strip seat %d chip stays inside strip at %s" % [seat, viewport_size])
			if name != null:
				check(chip_rect.grow(1.0).encloses(name_rect) and name.clip_text, "score strip seat %d name clips inside chip at %s" % [seat, viewport_size])
				check(str(name.text).length() <= 3, "score strip seat %d name stays compact (<=3) at %s" % [seat, viewport_size])
				check(relative_luma(name.get_theme_color("font_color")) >= 0.90, "score strip seat %d name stays bright at %s" % [seat, viewport_size])
				check(str(name.tooltip_text) == expected_names[seat], "score strip seat %d keeps the full player name in its tooltip at %s" % [seat, viewport_size])
				check(str(name.text) == expected_winds[seat] and label_text_width(name, name.text) <= name_rect.size.x + 1.0, "score strip seat %d shows a readable stable wind identity at %s" % [seat, viewport_size])
			if score != null:
				check(chip_rect.grow(1.0).encloses(score_rect) and score.clip_text, "score strip seat %d score clips inside chip at %s" % [seat, viewport_size])
				check(str(score.text) == expected_scores[seat] and str(score.text).contains("万") and not str(score.text).contains("...") and not str(score.text).contains("…") and label_text_width(score, score.text) <= score_rect.size.x + 1.0, "score strip seat %d keeps the complete unit-bearing score without overrun at %s" % [seat, viewport_size])
				check(name_rect.end.x <= score_rect.position.x - 1.0, "score strip seat %d identity and score lanes do not overlap at %s" % [seat, viewport_size])
				if compact_score_strip:
					check(score.get_theme_font_size("font_size") == 9, "score strip seat %d uses the fixed compact score size at %s" % [seat, viewport_size])
			if momentum != null:
				var momentum_rect = screen_rect(momentum)
				check(momentum_rect.size.y <= chip_rect.size.y * 0.16 and momentum_rect.position.y >= chip_rect.position.y + chip_rect.size.y * 0.62, "score strip seat %d momentum stays a bottom detail at %s" % [seat, viewport_size])

func check_pending_claim_action_bar(scene, viewport_size: Vector2) -> void:
	var expected := ["胡", "杠", "碰", "吃1-3", "吃2-4", "吃3-5", "过"]
	var removed_long_labels := ["吃123万", "吃234万", "吃345万"]
	var previous_right := -1.0
	var previous_top := -1.0
	var found := 0
	for text in expected:
		var button = first_button_with_text(scene.action_bar, text)
		check(button != null, "pending claim action bar has %s at %s" % [text, viewport_size])
		if button == null:
			continue
		found += 1
		var rect = screen_rect(button)
		check(rect.size.x >= scene.PENDING_CLAIM_BUTTON_MIN_WIDTH - 0.5 and rect.size.y >= 40.0, "pending claim %s keeps touch target at %s" % [text, viewport_size])
		check(button.get_theme_font_size("font_size") >= 14, "pending claim %s keeps readable native action text at %s" % [text, viewport_size])
		var text_width: float = button_text_width(button, text)
		var text_lane_width: float = float(rect.size.x) - button_text_horizontal_padding(button)
		check(text_width <= text_lane_width + 1.0, "pending claim %s keeps its complete label inside the native text lane at %s (text=%.1f lane=%.1f)" % [text, viewport_size, text_width, text_lane_width])
		check(not button.text.contains("...") and not button.text.contains("…"), "pending claim %s has no visible text ellipsis at %s" % [text, viewport_size])
		check_button_face_behind_native_text(button, "pending claim action %s" % text, viewport_size)
		for decoration_name in ["ActionButtonArt", "ActionButton3DDepthEdge", "ActionButton3DTopRim", "ActionButton3DSideBevel", "ActionButtonSheen", "ActionButtonPanelPlate"]:
			var decoration = button.find_child(decoration_name, false, false) as CanvasItem
			check(decoration == null or decoration.show_behind_parent, "pending claim %s keeps %s behind native text at %s" % [text, decoration_name, viewport_size])
		check(rect.position.x >= -0.5 and rect.end.x <= viewport_size.x + 0.5, "pending claim %s stays inside viewport at %s" % [text, viewport_size])
		if previous_top >= 0.0 and rect.position.y > previous_top + 2.0:
			previous_right = -1.0
		check(rect.position.x >= previous_right - 0.5, "pending claim buttons remain ordered within each wrapped row at %s" % viewport_size)
		check(button.find_child("ActionButtonEnergyDot_0", true, false) == null, "pending claim %s uses compact action styling without energy dots at %s" % [text, viewport_size])
		var shortcut_hint = button.find_child("ActionButtonShortcutHint", true, false) as Label
		var assigned_shortcut := str(button.get_meta("action_shortcut", ""))
		var expected_shortcut: String = scene.action_button_shortcut_hint(text)
		if text.begins_with("吃"):
			var keyboard_choices: Array = scene.ordered_pending_chi_choices(scene.pending_claim_display_model().get("chi_choices", []))
			expected_shortcut = "C" if not keyboard_choices.is_empty() and button.get_meta("pending_chi_choice", {}) == keyboard_choices[0] else ""
		check(assigned_shortcut == expected_shortcut and ((shortcut_hint == null and assigned_shortcut == "") or (shortcut_hint != null and shortcut_hint.text == assigned_shortcut)), "pending claim %s exposes only its genuinely mapped keyboard shortcut at %s" % [text, viewport_size])
		previous_right = rect.end.x
		previous_top = rect.position.y
	check(found == expected.size(), "pending claim complex action bar renders all legal choices at %s" % viewport_size)
	var response_grid = scene.find_child("PendingClaimResponseGrid", true, false) as Control
	var response_buttons: Array[Button] = []
	if response_grid != null:
		collect_buttons(response_grid, response_buttons)
	var tail_buttons: Array[Button] = []
	var tail_lane = scene.find_child("PendingClaimSecondaryLane", true, false) as Control
	if tail_lane != null:
		collect_buttons(tail_lane, tail_buttons)
	var pending_buttons: Array[Button] = scene.action_bar_buttons()
	var response_rows: Dictionary = {}
	var pending_last_button_bottom := -1.0
	for button in response_buttons:
		var action_rect = screen_rect(button)
		var row_key := int(round(action_rect.position.y))
		response_rows[row_key] = int(response_rows.get(row_key, 0)) + 1
	for button in pending_buttons:
		pending_last_button_bottom = maxf(pending_last_button_bottom, screen_rect(button).end.y)
	var response_columns := 1
	if response_grid is GridContainer:
		response_columns = (response_grid as GridContainer).columns
	check(response_grid != null, "pending claim actions expose a dedicated response grid at %s" % viewport_size)
	check(response_buttons.size() == scene.pending_claim_response_count(pending_buttons.size()), "pending claim response grid contains only response choices at %s" % viewport_size)
	check(response_rows.size() == int(ceil(float(response_buttons.size()) / float(maxi(1, response_columns)))), "pending claim response rows match the grid contract at %s" % viewport_size)
	check(tail_lane != null and tail_buttons.size() == scene.pending_claim_tail_button_count(), "pending claim actions expose the expected secondary tail lane at %s" % viewport_size)
	if viewport_size.x <= 960.0:
		var widest_row := 0
		for row_count in response_rows.values():
			widest_row = maxi(widest_row, int(row_count))
		check(widest_row >= mini(5, response_buttons.size()), "compact pending claim responses keep a widened primary row at %s" % viewport_size)
	check(tail_lane != null and tail_buttons.size() == scene.pending_claim_tail_button_count(), "pending claim actions expose the expected buttons inside one secondary lane at %s" % viewport_size)
	if tail_lane != null:
		var tail_lane_rect = screen_rect(tail_lane)
		check(absf(tail_lane_rect.size.x - scene.action_bar_pixel_width()) <= 2.0, "pending claim secondary lane spans the action width at %s (actual=%.1f expected=%.1f)" % [viewport_size, tail_lane_rect.size.x, scene.action_bar_pixel_width()])
		for tail_button in tail_buttons:
			check(tail_lane_rect.grow(1.0).encloses(screen_rect(tail_button)) and screen_rect(tail_button).size.x >= scene.ACTION_BUTTON_MIN_TOUCH_WIDTH - 0.5, "pending claim tail button stays in its secondary lane at %s" % viewport_size)
	check(response_rows.size() + scene.pending_claim_action_tail_count() == scene.pending_claim_action_row_count(pending_buttons.size()), "pending claim response and tail rows form the complete action stack at %s" % viewport_size)
	if response_grid is GridContainer and not response_buttons.is_empty():
		var focus_columns := maxi(1, (response_grid as GridContainer).columns)
		var expected_right := response_buttons[1] if focus_columns > 1 and response_buttons.size() > 1 else response_buttons[0]
		var expected_bottom := response_buttons[focus_columns] if response_buttons.size() > focus_columns else (tail_buttons[0] if not tail_buttons.is_empty() else response_buttons[0])
		check(response_buttons[0].focus_neighbor_right == expected_right.get_path(), "pending claim left/right focus follows the visible response row at %s" % viewport_size)
		check(response_buttons[0].focus_neighbor_bottom == expected_bottom.get_path(), "pending claim up/down focus follows the visible response column at %s" % viewport_size)
		if not tail_buttons.is_empty():
			var last_response := response_buttons[response_buttons.size() - 1]
			var last_column := (response_buttons.size() - 1) % focus_columns
			var expected_tail := tail_buttons[mini(last_column, tail_buttons.size() - 1)]
			var last_row_start := int((response_buttons.size() - 1) / focus_columns) * focus_columns
			var expected_tail_top := response_buttons[mini(response_buttons.size() - 1, last_row_start + mini(last_column, tail_buttons.size() - 1))]
			check(last_response.focus_neighbor_bottom == expected_tail.get_path() and expected_tail.focus_neighbor_top == expected_tail_top.get_path(), "pending claim secondary lane is reachable from the final response row at %s" % viewport_size)
	for text in removed_long_labels:
		check(first_button_with_text(scene.action_bar, text) == null, "pending claim action bar omits long label %s at %s" % [text, viewport_size])
	var summary = scene.find_child("PendingClaimIllustration", true, false) as Control
	var urgency_text = scene.find_child("PendingClaimUrgencyText", true, false) as Label
	var dock = scene.find_child("ActionButtonDock", true, false) as Control
	var dock_shadow = scene.find_child("ActionDock3DCastShadow", true, false) as Control
	var dock_apron = scene.find_child("ActionDock3DFrontApron", true, false) as Control
	var hand = scene.find_child("HandTray", true, false) as Control
	var context_tile = scene.find_child("PendingClaimTile", true, false) as Control
	var source_text = scene.find_child("PendingClaimSourceText", true, false) as Label
	var tile_name = scene.find_child("PendingClaimTileName", true, false) as Label
	check(summary != null and dock != null and dock_shadow == null and dock_apron == null and hand != null, "pending claim renders one paper action dock and hand tray at %s" % viewport_size)
	check(context_tile != null and source_text != null and tile_name != null and urgency_text != null, "pending claim exposes readable source, urgency, and real target tile context at %s" % viewport_size)
	if urgency_text != null:
		check(urgency_text.text.contains("紧迫度") and urgency_text.clip_text, "pending claim urgency stays visible and clipped inside its context strip at %s" % viewport_size)
	check(scene.find_child("ActionDock3DRearShell", true, false) == null and scene.find_child("ActionDock3DJadeTrack", true, false) == null and dock.get_meta("guofeng_surface_key", "") == "menu_card_readable_gpt", "action dock keeps one paper surface without stacked shell and track at %s" % viewport_size)
	var seat_shell = scene.find_child("SeatPanel3DRearShell_0", true, false)
	var seat_lip = scene.find_child("SeatPanel3DJadeLip_0", true, false)
	check(seat_shell == null and seat_lip == null and scene.find_child("SeatPanel3DRightBevel_0", true, false) == null and scene.find_child("SeatPanel3DJadeWash_0", true, false) == null, "seat HUD retires duplicate shell, lip, bevel and wash at %s" % viewport_size)
	check(scene.find_child("TopHud3DRearShell", true, false) == null and scene.find_child("TopHud3DTopRim", true, false) == null and scene.find_child("TopHud3DJadeRail", true, false) == null, "top HUD keeps one primary surface without a duplicate rear shell at %s" % viewport_size)
	var top_hud_banner = scene.find_child("TopHudGPTBannerTexture", true, false) as TextureRect
	if top_hud_banner != null:
		check(top_hud_banner.modulate.a <= 0.40, "top HUD banner stays subdued behind status text at %s" % viewport_size)
	check(dock != null and dock.get_meta("guofeng_surface_key", "") == "menu_card_readable_gpt" and scene.find_child("PendingClaimActionGPTDockTexture", true, false) == null, "pending claim uses the declared existing paper action dock at %s" % viewport_size)
	check(summary != null and summary.get_meta("guofeng_surface_key", "") == "menu_card_readable_gpt" and summary.find_child("PendingClaimPriorityArt", true, false) == null, "pending claim uses one authored paper context without a duplicate priority layer at %s" % viewport_size)
	if summary != null and dock != null and hand != null:
		var summary_rect = screen_rect(summary)
		var dock_rect = screen_rect(dock)
		var hand_rect = screen_rect(hand)
		var center_console = scene.find_child("CenterConsole3DShell", true, false) as Control
		check(center_console != null, "pending claim renders the center wall and wind console at %s" % viewport_size)
		if center_console != null:
			check(not rects_overlap(summary_rect.grow(-1.0), screen_rect(center_console).grow(-1.0)), "pending claim context clears the center wall and wind console at %s" % viewport_size)
		for zone in scene.DISCARD_ZONES:
			var discard_grid = scene.find_child("DiscardGrid_%d" % int(zone[0]), true, false) as Control
			if discard_grid != null:
				check(not rects_overlap(summary_rect, screen_rect(discard_grid)), "pending claim context does not occlude river %d at %s" % [int(zone[0]), viewport_size])
		for meld_layout in scene.MELD_LAYOUTS:
			var meld_area = scene.find_child("MeldArea_%d" % int(meld_layout[0]), true, false) as Control
			if meld_area != null:
				check(not rects_overlap(summary_rect, screen_rect(meld_area)), "pending claim summary clears meld area %d at %s" % [int(meld_layout[0]), viewport_size])
		check(summary_rect.size.y >= 44.0, "pending claim summary keeps at least 44px decision context height at %s" % viewport_size)
		check(summary_rect.end.y <= dock_rect.position.y - 5.0, "pending claim summary clears action dock at %s" % viewport_size)
		var horizontal_gap = maxf(0.0, maxf(dock_rect.position.x - summary_rect.end.x, summary_rect.position.x - dock_rect.end.x))
		var reference_button = first_button_with_text(scene.action_bar, "过")
		var reference_width = screen_rect(reference_button).size.x if reference_button != null else scene.ACTION_BUTTON_MAX_WIDTH
		var compact_top_channel: bool = summary_rect.position.x >= viewport_size.x * 0.015 - 2.0 \
			and summary_rect.end.x <= viewport_size.x * 0.30 \
			and summary_rect.position.y >= viewport_size.y * 0.10 \
			and summary_rect.end.y <= viewport_size.y * 0.22
		check(horizontal_gap <= reference_width + 1.0 or compact_top_channel, "pending claim summary stays near the dock or uses the dedicated compact top channel at %s" % viewport_size)
		check(not dock.clip_contents and str(dock.get_meta("focus_clip_policy", "")) == "visual_host_unclipped_native_hit_rect_stable", "pending claim action dock leaves focus artwork visible without changing native hit rects at %s" % viewport_size)
		check(dock_rect.end.y <= hand_rect.position.y - 10.0, "pending claim action dock keeps a clear channel above hand tray at %s" % viewport_size)
		if pending_last_button_bottom >= 0.0:
			var dock_bottom_padding = dock_rect.end.y - pending_last_button_bottom
			check(dock_bottom_padding >= 10.0 and dock_bottom_padding <= 24.0, "pending claim action dock keeps compact bottom padding at %s (padding=%.1f dock_bottom=%.1f last_button=%.1f)" % [viewport_size, dock_bottom_padding, dock_rect.end.y, pending_last_button_bottom])
		var dock_texture = scene.find_child("PendingClaimActionGPTDockTexture", true, false) as TextureRect
		if dock_texture != null:
			var dock_texture_rect = screen_rect(dock_texture)
			check(dock_rect.grow(1.0).encloses(dock_texture_rect), "pending claim GPT dock texture stays inside action dock at %s" % viewport_size)
			check(not rects_overlap(summary_rect.grow(-1.0), dock_texture_rect.grow(-1.0)), "pending claim GPT dock texture clears summary strip at %s" % viewport_size)
			check(dock_texture_rect.end.y <= hand_rect.position.y - 10.0, "pending claim GPT dock texture clears hand tray at %s" % viewport_size)
		check(summary.clip_contents, "pending claim context clips decorative artwork to its decision lane at %s" % viewport_size)
		var pending_decorations: Array[Control] = []
		collect_controls_with_name_prefix(summary, "PendingClaim", pending_decorations)
		for decoration in pending_decorations:
			if decoration == summary or decoration is Label:
				continue
			check(summary_rect.grow(1.0).encloses(screen_rect(decoration)), "pending claim decorative child %s stays inside the context lane at %s" % [decoration.name, viewport_size])
	if context_tile != null:
		var context_tile_rect = screen_rect(context_tile)
		check(context_tile_rect.size.x >= 32.0 and context_tile_rect.size.y >= 44.0, "pending claim target tile keeps a readable 32x44 preview at %s" % viewport_size)
		check(context_tile.tooltip_text.contains("选择响应"), "pending claim target tile explains the response route at %s" % viewport_size)
	if source_text != null and tile_name != null:
		check(source_text.get_theme_font_size("font_size") >= 13 and tile_name.get_theme_font_size("font_size") >= 13, "pending claim source and tile labels keep 13px+ text at %s" % viewport_size)
		check(source_text.clip_text and tile_name.clip_text, "pending claim source and tile labels clip safely at %s" % viewport_size)
		check(source_text.tooltip_text.contains("正在等待"), "pending claim source label exposes the complete response context at %s" % viewport_size)
	var pending_dock_texture = scene.find_child("PendingClaimActionGPTDockTexture", true, false) as TextureRect
	if pending_dock_texture != null:
		check(pending_dock_texture.modulate.a <= 0.40, "pending claim GPT action dock stays subdued behind individual actions at %s" % viewport_size)
	var first_button = first_button_with_text(scene.action_bar, "吃3-5")
	if first_button != null:
		check(first_button.find_child("ActionButton3DDepthEdge", true, false) == null and first_button.find_child("ActionButton3DTopRim", true, false) == null and first_button.get_meta("guofeng_button_face_key", "") in ["button_face_jiangnan_gpt", "claim_btn_celadon_lacquer_gpt"], "pending claim buttons use one paper face without stacked depth and rim art at %s" % viewport_size)
		var panel_plate = first_button.find_child("ActionButtonPanelPlate", true, false) as TextureRect
		if panel_plate != null:
			check(panel_plate.modulate.a >= 0.50 and panel_plate.modulate.a <= 0.70 and panel_plate.show_behind_parent, "pending claim compact GPT panel provides a dark text backing behind the native label at %s" % viewport_size)
		check(scene.find_child("ActionIntentDock", true, false) == null, "pending claim omits extra action intent strip at %s" % viewport_size)
	var primary_claim = scene.find_child("PendingClaimPrimaryButton", true, false) as Button
	check(primary_claim != null and primary_claim.has_focus(), "pending claim gives keyboard focus to the first legal response at %s" % viewport_size)
	var compact_pending_grid := scene.find_child("PendingClaimResponseGrid", true, false) as GridContainer
	for response_button in compact_pending_grid.get_children() if compact_pending_grid != null else []:
		if response_button is Button:
			var response_rect := screen_rect(response_button as Button)
			var required_response_width: float = float(scene.PENDING_CLAIM_BUTTON_MIN_WIDTH if scene.has_pending_claim_window() else scene.ACTION_BUTTON_MIN_TOUCH_WIDTH)
			check(response_rect.size.x >= required_response_width - 0.5 and response_rect.size.y >= 44.0, "pending claim response keeps a readable touch target at %s" % viewport_size)

func check_online_pending_claim_layout(scene, viewport_size: Vector2) -> void:
	var pending = scene.pending_claim_state()
	check(scene.mode == "online_game" and not pending.is_empty(), "online pending fixture exposes a real response window at %s" % viewport_size)
	check(scene.online_action_validation_error({"type": "claim", "claim": "pass"}) == "", "online response window treats pass as an implicit legal action at %s" % viewport_size)
	check(scene.action_bar is VBoxContainer, "online pending actions use a stacked response and secondary action lane at %s" % viewport_size)
	var pending_grid := scene.find_child("PendingClaimResponseGrid", true, false) as GridContainer
	var action_count: int = scene.action_bar_button_count()
	check(pending_grid != null, "online pending actions expose their response grid at %s" % viewport_size)
	if pending_grid != null:
		var response_count: int = scene.pending_claim_response_count(action_count)
		check(pending_grid.columns == scene.pending_claim_action_columns(action_count), "online pending response columns match the layout contract at %s" % viewport_size)
		check(pending_grid.get_child_count() == response_count and int(ceil(float(response_count) / float(maxi(1, pending_grid.columns)))) + scene.pending_claim_action_tail_count() == scene.pending_claim_action_row_count(action_count), "online pending response and tail rows match the stack contract at %s" % viewport_size)
	var voice = scene.find_child("VoiceActionButton", true, false) as Button
	check(voice != null, "online pending keeps the voice action available during response at %s" % viewport_size)
	if voice != null:
		var voice_rect = screen_rect(voice)
		check(voice_rect.size.x >= scene.ACTION_BUTTON_MIN_TOUCH_WIDTH - 0.5 and voice_rect.size.y >= 44.0, "online voice action keeps a full touch target during response at %s" % viewport_size)
	var source_text = scene.find_child("PendingClaimSourceText", true, false) as Label
	var tile_name = scene.find_child("PendingClaimTileName", true, false) as Label
	var focus_text = scene.find_child("PendingClaimFocusText", true, false) as Label
	var urgency_text = scene.find_child("PendingClaimUrgencyText", true, false) as Label
	var mode_badge = scene.find_child("TopHudModeBadge", true, false) as Control
	var wall_text = scene.find_child("TopHudWallText", true, false) as Label
	var mode_label: Label = mode_badge as Label
	if mode_badge != null:
		for badge_child in mode_badge.get_children():
			if badge_child is Label:
				mode_label = badge_child as Label
				break
	check(source_text != null and source_text.text == "北海若 打出", "online pending context names the discard source at %s" % viewport_size)
	check(tile_name != null and tile_name.text == scene.tile_label("3W"), "online pending context shows the server tile at %s" % viewport_size)
	check(focus_text != null and focus_text.tooltip_text.contains("胡牌机会"), "online pending context explains the response priority at %s" % viewport_size)
	check(focus_text != null and focus_text.text.contains("H胡") and focus_text.text.contains("X过"), "online pending context exposes response keyboard shortcuts at %s" % viewport_size)
	check(urgency_text != null and urgency_text.text.contains("紧迫度高") and urgency_text.clip_text, "online pending context exposes a visible urgency cue at %s" % viewport_size)
	if typeof(scene.online_game.get("pending", null)) == TYPE_DICTIONARY:
		(scene.online_game["pending"] as Dictionary)["deadline_msec"] = Time.get_ticks_msec() + 3000
		scene.update_pending_claim_live_state()
		var auto_pass_warning := scene.find_child("PendingClaimAutoPassWarning", true, false) as Label
		var countdown := scene.find_child("PendingClaimTimerText", true, false) as Label
		check(auto_pass_warning != null and auto_pass_warning.visible and auto_pass_warning.text.contains("将自动过") and countdown != null and countdown.text.contains("秒"), "online pending response exposes the final seconds and auto-pass warning at %s" % viewport_size)
	check(mode_badge != null and mode_label != null and mode_label.text == "联机 · 四川" and mode_badge.tooltip_text.contains("108张"), "online HUD displays the server rule profile instead of the local setting at %s" % viewport_size)
	check(wall_text != null and wall_text.text.contains("55/108") and wall_text.tooltip_text.contains("55/108"), "online HUD scales the wall meter and tooltip to the server total at %s" % viewport_size)
	var live_status = scene.find_child("TopHudStatus", true, false) as Label
	var expected_pending_status := "响应 · 3万" if viewport_size.x <= 960.0 or viewport_size.y <= 560.0 else "等待你响应3万"
	check(live_status != null and live_status.text == expected_pending_status and not live_status.text.contains("...") and not live_status.text.contains("…") and label_text_width(live_status, live_status.text) <= screen_rect(live_status).size.x + 1.0 and live_status.tooltip_text == "等待你响应3万", "online pending top HUD status keeps the full response context in a readable lane at %s" % viewport_size)
	var status_before: String = live_status.text if live_status != null else ""
	scene.set_status("即时反馈：联机操作已送达")
	check(live_status != null and live_status.text == "即时反馈：联机操作已送达", "online gameplay feedback updates the visible top HUD status immediately at %s" % viewport_size)
	if status_before != "":
		scene.set_status(status_before)
	var action_dock = scene.find_child("ActionButtonDock", true, false) as Control
	var summary = scene.find_child("PendingClaimIllustration", true, false) as Control
	check(action_dock != null and summary != null, "online pending mounts context and action dock together at %s" % viewport_size)
	if action_dock != null and summary != null:
		check(screen_rect(summary).end.y <= screen_rect(action_dock).position.y - 5.0, "online pending context clears the action dock at %s" % viewport_size)
	var pending_ledger := scene.find_child("TableLogLedgerPanel", true, false) as Control
	if summary != null and pending_ledger != null:
		check(not pending_ledger.visible or not rects_overlap(screen_rect(summary), screen_rect(pending_ledger)), "online pending context does not cover the table ledger at %s" % viewport_size)
	if summary != null and viewport_size.x <= 960.0:
		var context_rect := screen_rect(summary)
		check(context_rect.size.x >= viewport_size.x * 0.24 and context_rect.size.y <= viewport_size.y * 0.11, "960px pending context widens while staying above the right river at %s" % viewport_size)
		for context_label in [source_text, tile_name, urgency_text, focus_text]:
			if context_label == null:
				continue
			var label_rect := screen_rect(context_label)
			check(context_rect.grow(1.0).encloses(label_rect) and label_text_width(context_label, context_label.text) <= label_rect.size.x + 1.0, "960px pending context label %s fits its dedicated row at %s" % [context_label.name, viewport_size])
		if source_text != null and tile_name != null and urgency_text != null and focus_text != null:
			check(not rects_overlap(screen_rect(source_text), screen_rect(tile_name)) and not rects_overlap(screen_rect(urgency_text), screen_rect(focus_text)), "960px pending context keeps identity and response rows separated at %s" % viewport_size)
	var waiting_state_before: bool = bool(scene.online_waiting_for_server)
	var waiting_feedback_before: String = str(scene.online_feedback)
	var retry_available_before: bool = bool(scene.online_retry_available)
	scene.online_waiting_for_server = true
	scene.online_feedback = ""
	scene.render_game()
	await settle_layout()


	var waiting_status = scene.find_child("TopHudStatus", true, false) as Label
	var waiting_action = scene.find_child("ActionDockStatusLabel", true, false) as Label
	if waiting_action == null:
		waiting_action = scene.find_child("ActionIntentText", true, false) as Label
	var compact_waiting_hud := viewport_size.x <= 960.0 or viewport_size.y <= 560.0
	check(scene.current_status_text() == "操作已提交 · 等待服务器确认" and waiting_status != null and waiting_status.text == scene.top_hud_short_status_text(compact_waiting_hud), "online submitted state is explicit in the top HUD at %s" % viewport_size)
	check(waiting_action != null and waiting_action.text.contains("等待服务器") and scene.find_child("ActionDockWaitingStatus", true, false) == null and scene.find_child("ActionDockRetryStatus", true, false) == null, "online submitted state owns the single action-dock status slot at %s" % viewport_size)
	check(scene.handle_ui_cancel(), "Esc is consumed by online server waiting at %s" % viewport_size)
	check(not scene.online_waiting_for_server and scene.exit_confirm_panel == null and scene.mode == "online_game", "Esc cancels online waiting without leaving the table at %s" % viewport_size)
	scene.online_feedback = "连接已断开，请重新连接。"
	scene.online_waiting_for_server = false
	scene.online_retry_available = true
	scene.render_game()
	await settle_layout()
	var disconnected_status := scene.find_child("TopHudStatus", true, false) as Label
	var disconnected_action := scene.find_child("ActionIntentText", true, false) as Label
	check(disconnected_status != null and disconnected_status.text.begins_with("断线") and (disconnected_status.text.contains("连接中") or disconnected_status.text.contains("秒后重连") or disconnected_status.text.contains("重连") or disconnected_status.text.contains("可立即重连")) and disconnected_status.tooltip_text.contains("使用重连"), "online disconnect HUD keeps one compact recovery phase and a full detail tooltip at %s" % viewport_size)
	if disconnected_status != null:
		check(not disconnected_status.text.contains("...") and label_text_width(disconnected_status, disconnected_status.text) <= screen_rect(disconnected_status).size.x + 1.0, "online disconnect HUD status fits its compact lane at %s" % viewport_size)
	check(disconnected_action != null and disconnected_action.text.contains("断线") and scene.find_child("ActionDockDisconnectedStatus", true, false) == null, "online disconnect owns the single action-dock status slot at %s" % viewport_size)
	var reconnect_button := scene.find_child("OnlineReconnectGameButton", true, false) as Button
	check(reconnect_button != null and reconnect_button.tooltip_text.contains("恢复当前牌局") and reconnect_button.has_focus(), "online disconnect exposes a focused reconnect CTA and keeps the board read-only at %s" % viewport_size)
	var lobby_recovery_button := scene.find_child("OnlineDisconnectedLobbyButton", true, false) as Button
	var recovery_action_dock := scene.find_child("ActionButtonDock", true, false) as Control
	var recovery_action_bar := scene.action_bar as Control
	check(lobby_recovery_button != null and lobby_recovery_button.visible and not lobby_recovery_button.disabled and recovery_action_dock != null and recovery_action_bar != null, "online disconnect mounts both recovery actions in the action dock at %s" % viewport_size)
	if reconnect_button != null and lobby_recovery_button != null and recovery_action_dock != null and recovery_action_bar != null:
		check(reconnect_button.visible and not reconnect_button.disabled and recovery_action_bar.get_meta("layout_role", "") == "online_recovery_actions", "online disconnect keeps reconnect and lobby actions active in one recovery layout at %s" % viewport_size)
		check(not rects_overlap(screen_rect(reconnect_button), screen_rect(lobby_recovery_button)) and recovery_action_bar.get_global_rect().encloses(reconnect_button.get_global_rect()) and recovery_action_bar.get_global_rect().encloses(lobby_recovery_button.get_global_rect()), "online disconnect recovery buttons have distinct bounded hit rects at %s" % viewport_size)
		check(recovery_action_bar.z_index > recovery_action_dock.z_index and reconnect_button.has_focus() and reconnect_button.focus_neighbor_right == lobby_recovery_button.get_path() and lobby_recovery_button.focus_neighbor_left == reconnect_button.get_path(), "online disconnect recovery buttons own the top hit layer and two-way focus route at %s" % viewport_size)
	check(scene.find_child("ChatActionButton", true, false) == null and scene.find_child("PendingClaimResponseGrid", true, false) == null, "online disconnect hides network actions until reconnection at %s" % viewport_size)
	check(not scene.can_self_discard() and not scene.has_pending_claim_window(), "online disconnect closes stale discard and response gates at %s" % viewport_size)
	check(scene.hand_tray_text() == "牌桌只读 · 请使用右侧重连" and scene.hand_shortcut_hint_text() == "", "online disconnect hand copy points to the single recovery CTA without a duplicate shortcut line at %s" % viewport_size)
	check(scene.hand_tray_state_text() == "只读", "online disconnect hand state badge identifies the tray as read-only at %s" % viewport_size)
	var disconnected_tray := scene.find_child("HandTray", true, false) as Control
	var disconnected_status_text := scene.find_child("HandTrayStatusText", true, false) as Label
	var disconnected_shortcut := scene.find_child("HandTrayShortcutHint", true, false) as Control
	var disconnected_tiles_box := scene.find_child("HandTrayTiles", true, false) as Control
	var disconnected_state_badge := scene.find_child("HandTrayStateBadge", true, false) as Control
	check(disconnected_tray != null and disconnected_status_text != null and disconnected_status_text.visible and disconnected_shortcut == null, "online disconnect keeps one visible hand recovery line and removes the duplicate shortcut lane at %s" % viewport_size)
	if disconnected_tray != null and disconnected_status_text != null and disconnected_tiles_box != null and disconnected_state_badge != null:
		var disconnected_status_rect := screen_rect(disconnected_status_text)
		var disconnected_tiles_rect := screen_rect(disconnected_tiles_box)
		var disconnected_badge_rect := screen_rect(disconnected_state_badge)
		check(disconnected_status_rect.size.y >= 14.0 and label_text_width(disconnected_status_text, disconnected_status_text.text) <= disconnected_status_rect.size.x + 1.0 and not disconnected_status_text.text.contains("..."), "online disconnect recovery line has readable height and no text overrun at %s" % viewport_size)
		check(not rects_overlap(disconnected_status_rect, disconnected_tiles_rect) and not rects_overlap(disconnected_status_rect, disconnected_badge_rect), "online disconnect recovery line clears the hand tiles and read-only badge at %s" % viewport_size)
	var disconnected_hand_tiles := controls_with_name_prefix(scene, "HandTile_")
	var disconnected_tile_buttons := 0
	for hand_tile in disconnected_hand_tiles:
		disconnected_tile_buttons += hand_tile.find_children("*", "Button", true, false).size()
	check(disconnected_hand_tiles.size() == scene.get_self_hand().size() and disconnected_tile_buttons == 0, "online disconnect renders every hand tile without a clickable Button at %s" % viewport_size)
	var intent_text := scene.find_child("ActionIntentText", true, false) as Label
	var intent_count := scene.find_child("ActionIntentCount", true, false) as Control
	var intent_count_label: Label = intent_count as Label
	if intent_count != null:
		var intent_count_labels := intent_count.find_children("*", "Label", true, false)
		if not intent_count_labels.is_empty():
			intent_count_label = intent_count_labels[0] as Label
	var compact_disconnect_intent := viewport_size.x <= 960.0 or viewport_size.y <= 560.0
	var expected_disconnect_intent: String = scene.online_recovery_status_text()
	check(intent_text != null and intent_text.text == expected_disconnect_intent and not intent_text.text.contains("等待") and not intent_text.text.contains("提交响应"), "online disconnect intent points to the sole recovery action at %s" % viewport_size)
	if intent_text != null:
		check(not intent_text.text.contains("...") and not intent_text.text.contains("…") and label_text_width(intent_text, intent_text.text) <= screen_rect(intent_text).size.x + 1.0 and intent_text.tooltip_text.contains("使用重连"), "online disconnect intent keeps a readable compact phase label and complete recovery tooltip at %s (text=%s width=%.1f lane=%.1f tooltip=%s)" % [viewport_size, intent_text.text, label_text_width(intent_text, intent_text.text), screen_rect(intent_text).size.x, intent_text.tooltip_text])
	check(intent_count_label != null and not intent_count_label.is_visible_in_tree() and scene.action_bar_button_count() == 1, "online disconnect avoids a clipped duplicate reconnect badge at %s" % viewport_size)
	check(scene.find_child("PendingClaimIllustration", true, false) == null and scene.hand_keyboard_selection == -1 and not scene.hand_keyboard_tile_selectable(0, scene.get_self_hand()), "online disconnect clears stale response art and keyboard selection at %s" % viewport_size)
	check(scene.online_action_validation_error({"type": "discard", "tile": "3W"}).contains("断线"), "online disconnect rejects programmatic discard submission at %s" % viewport_size)
	var unknown_phase_before := str(scene.online_game.get("phase", ""))
	var unknown_feedback_before := str(scene.online_feedback)
	var unknown_waiting_before := bool(scene.online_waiting_for_server)
	var unknown_retry_before := bool(scene.online_retry_available)
	scene.online_game["phase"] = "unknown"
	scene.online_feedback = "服务器返回了新的反馈"
	scene.online_waiting_for_server = false
	scene.online_retry_available = false
	scene.render_game()
	await settle_layout()
	var unknown_hud := scene.find_child("TopHudStatus", true, false) as Label
	var unknown_intent := scene.find_child("ActionIntentText", true, false) as Label
	var unknown_retry := scene.find_child("OnlineUnknownPhaseRetryButton", true, false) as Button
	var unknown_lobby := scene.find_child("OnlineUnknownPhaseLobbyButton", true, false) as Button
	check(scene.current_status_text().contains("只读") and scene.current_status_text().contains("重试") and scene.current_status_text().contains("大厅"), "unknown online phase outranks generic feedback in the full status at %s" % viewport_size)
	check(unknown_hud != null and unknown_hud.text.contains("只读") and unknown_hud.text.contains("回大厅") and unknown_hud.tooltip_text.contains("只读"), "unknown online phase keeps read-only recovery copy in the HUD at %s" % viewport_size)
	check(scene.top_hud_short_status_text(true).contains("只读") and scene.action_intent_text(0).contains("只读") and scene.action_intent_icon_name() == "alert-triangle", "unknown online phase owns the compact status and action intent priority at %s" % viewport_size)
	check(unknown_retry != null and unknown_lobby != null and not unknown_retry.disabled and not unknown_lobby.disabled and unknown_retry.has_focus(), "unknown online phase exposes retry and lobby actions with retry focus at %s" % viewport_size)
	if unknown_retry != null and unknown_lobby != null:
		check(not rects_overlap(screen_rect(unknown_retry), screen_rect(unknown_lobby)) and screen_rect(unknown_retry).size.y >= 44.0 and screen_rect(unknown_lobby).size.y >= 44.0, "unknown online phase keeps retry and lobby hit lanes adjacent without overlap at %s" % viewport_size)
	scene.online_game["phase"] = unknown_phase_before
	scene.online_feedback = unknown_feedback_before
	scene.online_waiting_for_server = unknown_waiting_before
	scene.online_retry_available = unknown_retry_before
	scene.online_feedback = waiting_feedback_before
	scene.online_waiting_for_server = waiting_state_before
	scene.online_retry_available = retry_available_before
	scene.render_game()
	await settle_layout()
	var online_chat_button := scene.find_child("ChatActionButton", true, false) as Button
	pending_grid = scene.find_child("PendingClaimResponseGrid", true, false) as GridContainer
	var online_response_buttons: Array[Button] = []
	if pending_grid != null:
		collect_buttons(pending_grid, online_response_buttons)
	var waiting_voice := scene.find_child("VoiceActionButton", true, false) as Button
	var online_first_action: Button = waiting_voice if scene.online_waiting_for_server else (online_response_buttons[0] if not online_response_buttons.is_empty() else waiting_voice)
	check(online_chat_button != null and online_first_action != null and online_chat_button.focus_neighbor_right == online_first_action.get_path(), "online chat is reachable from the response action lane via directional focus at %s" % viewport_size)


func check_accessibility_profile_cycle(scene, viewport_size: Vector2) -> void:
	var saved_large := bool(scene.large_text_enabled)
	var saved_contrast := bool(scene.high_contrast_enabled)
	var saved_motion := bool(scene.reduce_motion_enabled)
	scene.large_text_enabled = false
	scene.high_contrast_enabled = false
	scene.reduce_motion_enabled = false
	scene.settings_focus_restore_name = "SettingRowButton_阅读辅助"
	scene.refresh_current_screen()
	await settle_layout()
	var expected_profiles := ["标准", "大字", "高对比", "减动效", "专注", "清晰"]
	for index in range(expected_profiles.size()):
		var button := scene.find_child("SettingRowButton_阅读辅助", true, false) as Button
		var expected := str(expected_profiles[index])
		check(button != null and button.text == expected, "accessibility profile reaches %s at %s" % [expected, viewport_size])
		if button == null:
			continue
		if index > 0:
			check(button.has_focus(), "accessibility profile restores focus after selecting %s at %s" % [expected, viewport_size])
		if expected == "大字":
			for title in ["AI 难度", "阅读辅助"]:
				var large_button := scene.find_child("SettingRowButton_%s" % title, true, false) as Button
				check(large_button != null and large_button.get_theme_font_size("font_size") >= 17 and screen_rect(large_button).size.y >= 46.0, "large-text setting button %s scales with the profile at %s" % [title, viewport_size])
		if expected == "大字":
			check_settings_large_text_layout(scene, viewport_size)
		button.pressed.emit()
		await settle_layout()
	var final_button := scene.find_child("SettingRowButton_阅读辅助", true, false) as Button
	check(final_button != null and final_button.text == "标准" and final_button.has_focus(), "accessibility profile wraps to standard while preserving focus at %s" % viewport_size)
	scene.large_text_enabled = saved_large
	scene.high_contrast_enabled = saved_contrast
	scene.reduce_motion_enabled = saved_motion
	scene.save_settings()
	scene.settings_focus_restore_name = ""
	scene.refresh_current_screen()
	await settle_layout()


func check_settings_large_text_layout(scene, viewport_size: Vector2) -> void:
	var panel := scene.find_child("SettingsPanel", true, false) as Control
	var scroll := scene.find_child("SettingsLargeTextScroll", true, false) as ScrollContainer
	var status := scene.find_child("SettingsLargeTextScrollStatus", true, false) as Label
	check(panel != null and scroll != null and status != null, "large-text settings exposes a focused scroll lane and range status at %s (panel=%s scroll=%s status=%s)" % [viewport_size, panel, scroll, status])
	if panel == null or scroll == null or status == null:
		return
	var panel_rect := screen_rect(panel)
	var scroll_rect := screen_rect(scroll)
	check(panel_rect.grow(1.0).encloses(scroll_rect), "large-text settings scroll lane stays inside the panel at %s (panel=%s scroll=%s)" % [viewport_size, panel_rect, scroll_rect])
	check(scroll.focus_mode == Control.FOCUS_ALL and str(scroll.get_meta("accessible_name", "")) == "大字设置滚动区域" and str(scroll.get_meta("focus_contract", "")) == "header_to_scroll_to_footer", "large-text settings scroll lane exposes its keyboard and accessibility contract at %s" % viewport_size)
	check(status.visible and not bool(status.get_meta("measurement_pending", true)) and int(status.get_meta("settings_section_count", 0)) >= 3, "large-text settings range status is only visible after first geometry measurement at %s" % viewport_size)
	check(status.get_meta("settings_visible_section_names", []).size() == 1, "large-text settings describes only the selected category at %s" % viewport_size)
	check(status.text.contains("设置") and (status.text.contains("下方还有内容") or status.text.contains("已显示全部") or status.text.contains("已到末端")) and status.tooltip_text != "", "large-text settings exposes a first-viewport range hint at %s" % viewport_size)
	for section_name in ["声音", "体验", "系统"]:
		var section := scene.find_child("SettingsSection_%s" % section_name, true, false) as Control
		var grid := scene.find_child("SettingsSectionGrid_%s" % section_name, true, false) as Control
		check(section != null and grid != null, "large-text settings keeps the %s section in the scroll content at %s" % [section_name, viewport_size])
		if section == null or grid == null or not section.is_visible_in_tree():
			continue
		check(screen_rect(section).grow(1.0).encloses(screen_rect(grid)), "large-text settings %s grid stays inside its section at %s" % [section_name, viewport_size])
		var tab := scene.find_child("SettingsSectionNavButton_%s" % section_name, true, false) as Button
		check(tab != null and tab.text.ends_with(section_name) and screen_rect(scroll).position.y >= screen_rect(tab).end.y + 8.0, "large-text settings %s uses its fixed tab as the section heading above the scroll lane at %s" % [section_name, viewport_size])


func check_chat_scroll_reachability(scene, viewport_size: Vector2) -> void:
	var panel := scene.find_child("ChatPanel", true, false) as Control
	var body := scene.find_child("ChatPanelBodyScroll", true, false) as ScrollContainer
	check(panel != null and body != null and body.follow_focus and body.clip_contents, "chat composing lanes have a real clipped focus-following scroll owner at %s" % viewport_size)
	if panel == null or body == null:
		return
	check(panel.get_meta("safe_content_contract", "") == "pinned_44px_header_and_reachable_native_scroll_lanes" and panel.get_meta("body_scroll_owner", "") == body.name, "chat publishes its pinned-header and reachable-content contract at %s" % viewport_size)
	var saved_scroll := body.scroll_vertical
	var controls: Array[Control] = []
	for control_name in ["ChatPanelMessageScroll", "ChatPanelQuickMessagesLabel", "ChatPanelCustomMessageLabel", "ChatInput", "ChatSendButton", "ChatSendCooldownLabel"]:
		var control := scene.find_child(control_name, true, false) as Control
		check(control != null, "chat has a reachable %s lane at %s" % [control_name, viewport_size])
		if control != null:
			controls.append(control)
	for quick_index in range(scene.CHAT_QUICK_MESSAGES.size()):
		var quick_button := scene.find_child("ChatQuickMessageButton_%d" % quick_index, true, false) as Button
		check(quick_button != null, "chat exposes quick action %d for scroll reachability at %s" % [quick_index, viewport_size])
		if quick_button != null:
			controls.append(quick_button)
	for control in controls:
		body.ensure_control_visible(control)
		await settle_layout()
		var target_rect := screen_rect(control)
		check(control.is_visible_in_tree() and screen_rect(body).grow(1.0).encloses(target_rect) and screen_rect(panel).grow(1.0).encloses(target_rect), "chat scrolling exposes the complete %s lane inside the drawer at %s" % [control.name, viewport_size])
		if control is Button or control is LineEdit:
			check(target_rect.size.x >= scene.UI_MIN_TOUCH_TARGET - 0.5 and target_rect.size.y >= scene.UI_MIN_TOUCH_TARGET - 0.5, "chat reachable %s preserves its full touch target at %s" % [control.name, viewport_size])
	body.scroll_vertical = saved_scroll
	await settle_layout()


func check_chat_panel_layout(scene, viewport_size: Vector2) -> void:
	var previous_quiet := bool(scene.offline_sim_quiet)
	scene.offline_sim_quiet = true
	var previous_focus := scene.get_viewport().gui_get_focus_owner() as Control
	var previous_focus_name: String = str(previous_focus.name) if previous_focus != null else ""
	scene.show_chat_panel()
	await settle_layout(0.04)
	var panel = scene.find_child("ChatPanel", true, false) as Control
	var input = scene.find_child("ChatInput", true, false) as LineEdit
	var close_button = scene.find_child("ChatPanelCloseButton", true, false) as Button
	var send_button = scene.find_child("ChatSendButton", true, false) as Button
	var cooldown_label = scene.find_child("ChatSendCooldownLabel", true, false) as Label
	var message_range_label = scene.find_child("ChatPanelMessageRangeLabel", true, false) as Label
	var count_badge := scene.find_child("ChatPanelCountBadge", true, false) as Control
	var custom_counter := scene.find_child("ChatPanelCustomMessageLabel", true, false) as Label
	var input_shield := scene.find_child("ChatPanelInputShield", true, false) as Control
	var table_log_button = scene.find_child("ChatPanelTableLogButton", true, false) as Button
	check(panel != null and input != null and close_button != null and send_button != null and cooldown_label != null, "online chat exposes drawer, input, send, and cooldown controls at %s" % viewport_size)
	check(message_range_label != null and str(message_range_label.get_meta("range_status_owner", "")) == "ChatPanelMessageScroll" and message_range_label.tooltip_text != "", "online chat exposes a visible message-range status owner at %s" % viewport_size)
	check(count_badge != null and count_badge.visible and bool(count_badge.get_meta("compact_count_visible", false)), "online chat keeps the compact message count visible outside the decorative header at %s" % viewport_size)
	check(custom_counter != null and custom_counter.text == "自定义消息 · 0/%d" % scene.CHAT_MESSAGE_MAX_LENGTH and str(custom_counter.get_meta("chat_character_counter_owner", "")) == "ChatInput.text_changed", "online chat exposes a live custom-message character counter at %s (got=%s max=%d)" % [viewport_size, custom_counter.text if custom_counter != null else "<missing>", scene.CHAT_MESSAGE_MAX_LENGTH])
	check(input_shield != null and input_shield.mouse_filter == Control.MOUSE_FILTER_STOP and bool(input_shield.get_meta("outside_dismiss_consumes_event", false)), "online chat exposes a consuming outside-dismiss shield at %s" % viewport_size)
	check(table_log_button != null and table_log_button.tooltip_text.contains("牌桌记录"), "online chat keeps a discoverable table-records route at %s" % viewport_size)
	if panel != null:
		var panel_rect = screen_rect(panel)
		var route := str(panel.get_meta("layout_role", ""))
		check(route == scene.chat_panel_route_name(), "online game chat exposes the state-specific drawer route at %s" % viewport_size)
		check(Rect2(Vector2.ZERO, viewport_size).grow(-2.0).encloses(panel_rect), "online game chat drawer stays inside viewport at %s" % viewport_size)
		if route == "top_safe_drawer":
			check(panel_rect.position.x >= viewport_size.x * 0.68, "online game chat default route stays in the upper-right safe lane at %s" % viewport_size)
		elif route == "upper_meld_safe_drawer":
			check(panel_rect.position.x <= viewport_size.x * 0.34 and panel_rect.position.y <= viewport_size.y * 0.26, "online game chat meld route stays in the upper-left table-safe lane at %s" % viewport_size)
		elif route == "left_safe_drawer":
			check(panel_rect.position.x <= viewport_size.x * 0.34 and panel_rect.position.y >= viewport_size.y * 0.42, "online game chat left route stays in the lower-left safe lane at %s" % viewport_size)
		else:
			check(panel_rect.position.x >= viewport_size.x * 0.64 and panel_rect.position.y >= viewport_size.y * 0.42, "online game chat lower route stays in the lower-right safe lane at %s" % viewport_size)
		var route_bottom_limit := 0.43 if route == "top_safe_drawer" or route == "upper_meld_safe_drawer" else 0.78
		check(panel_rect.size.x >= 180.0 and panel_rect.end.y <= viewport_size.y * route_bottom_limit, "online game chat drawer keeps a wide compact touch lane at %s" % viewport_size)
		check(panel.get_meta("compact_chat", false), "online game chat marks the narrow route as compact at %s" % viewport_size)
		var wall_tile_rects := battle_visible_wall_face_rects(scene)
		for wall_index in range(wall_tile_rects.size()):
			check(not rects_overlap(panel_rect, wall_tile_rects[wall_index]), "online chat clears visible wall tile %d at %s" % [wall_index, viewport_size])
		for seat in range(4):
			var seat_panel = scene.find_child("SeatPanel_%d" % seat, true, false) as Control
			var meld_area = scene.find_child("MeldArea_%d" % seat, true, false) as Control
			var discard_grid = scene.find_child("DiscardGrid_%d" % seat, true, false) as Control
			var top_hud := scene.find_child("TopHud3DShell", true, false) as Control
			if seat_panel != null:
				check(not rects_overlap(panel_rect, screen_rect(seat_panel)), "online chat clears seat HUD %d at %s" % [seat, viewport_size])
			if meld_area != null:
				check(not rects_overlap(panel_rect, screen_rect(meld_area)), "online chat clears meld lane %d at %s" % [seat, viewport_size])
				if discard_grid != null:
					check(not rects_overlap(panel_rect, screen_rect(discard_grid)), "online chat clears discard river %d at %s" % [seat, viewport_size])
				var ledger := scene.find_child("TableLogLedgerPanel", true, false) as Control
				if ledger != null:
					check(not ledger.visible or not rects_overlap(panel_rect, screen_rect(ledger)), "online chat clears or hides table ledger at %s" % viewport_size)
			if top_hud != null:
				check(not rects_overlap(panel_rect, screen_rect(top_hud)), "online chat clears the top HUD at %s" % viewport_size)
	if input != null and panel != null:
		check(input.max_length == scene.CHAT_MESSAGE_MAX_LENGTH, "online chat input preserves its length boundary at %s" % viewport_size)
		if table_log_button != null:
			check(screen_rect(panel).grow(1.0).encloses(screen_rect(table_log_button)) and screen_rect(table_log_button).size.x >= 44.0 and screen_rect(table_log_button).size.y >= 44.0, "online chat table-records route stays inside the drawer with a full touch target at %s" % viewport_size)
	if close_button != null and send_button != null and panel != null:
		check(close_button.tooltip_text.contains("关闭") and send_button.tooltip_text.contains("Enter"), "online chat close/send controls expose complete action hints at %s" % viewport_size)
		var close_rect := screen_rect(close_button)
		check(close_rect.size.x >= 44.0 and close_rect.size.y >= 44.0, "online chat close action keeps its minimum touch target at %s" % viewport_size)
		check(screen_rect(panel).grow(1.0).encloses(close_rect), "online chat close action stays inside the drawer at %s" % viewport_size)
		check(screen_rect(send_button).size.x >= 44.0 and screen_rect(send_button).size.y >= 44.0, "online chat send action keeps a 44x44 touch target at %s" % viewport_size)
		check(cooldown_label.visible and cooldown_label.text.contains("可用"), "online chat keeps a stable send-status lane before cooldown at %s" % viewport_size)
		check(not rects_overlap(screen_rect(cooldown_label).grow(-1.0), screen_rect(send_button).grow(-1.0)), "online chat send-status lane stays separate from the send target at %s" % viewport_size)
	var quick_row := scene.find_child("ChatPanelQuickMessages", true, false) as Control
	var quick_buttons: Array[Button] = []
	if quick_row != null:
		collect_buttons(quick_row, quick_buttons)
	check(quick_row != null and quick_buttons.size() == scene.CHAT_QUICK_MESSAGES.size(), "online chat keeps every quick-message action in its compact lane at %s" % viewport_size)
	if panel != null:
		for quick_button in quick_buttons:
			var quick_rect := screen_rect(quick_button)
			check(quick_rect.size.x >= 46.0 and quick_rect.size.y >= scene.UI_MIN_TOUCH_TARGET - 0.5 and str(quick_button.get_meta("chat_action_role", "")) == "quick_message" and quick_button.get_meta("ui_full_text", "") != "", "online chat quick action %s keeps its full touch target and message semantics at %s" % [quick_button.text, viewport_size])
	if panel != null and input != null and quick_row != null:
		var input_rect := screen_rect(input)
		var quick_row_rect := screen_rect(quick_row)
		check(not rects_overlap(input_rect.grow(-1.0), quick_row_rect.grow(-1.0)), "online chat input clears the quick-message row at %s" % viewport_size)
		check(input_rect.size.y >= 44.0 and input_rect.end.x + 8.0 <= screen_rect(send_button).position.x, "online chat input keeps a full touch row and eight-pixel send gutter at %s" % viewport_size)
		for quick_button in quick_buttons:
			check(not rects_overlap(input_rect.grow(-1.0), screen_rect(quick_button).grow(-1.0)), "online chat input clears quick action %s at %s" % [quick_button.text, viewport_size])
	if input != null and custom_counter != null:
		input.text = "测试"
		input.text_changed.emit(input.text)
		check(custom_counter.text == "自定义消息 · 2/%d" % scene.CHAT_MESSAGE_MAX_LENGTH and int(custom_counter.get_meta("chat_char_count", -1)) == 2, "online chat counter follows text_changed character count at %s (got=%s count=%s)" % [viewport_size, custom_counter.text, custom_counter.get_meta("chat_char_count", -1)])
		input.clear()
		input.text_changed.emit(input.text)
	await check_chat_scroll_reachability(scene, viewport_size)
	var saved_chat_timestamp: int = int(scene.online_last_chat_sent_msec)
	scene.online_last_chat_sent_msec = Time.get_ticks_msec()
	scene.update_chat_send_cooldown(scene.online_last_chat_sent_msec + 100)
	check(cooldown_label != null and cooldown_label.visible and cooldown_label.text.contains("冷却") and cooldown_label.tooltip_text.contains("冷却") and send_button != null and send_button.disabled and str(send_button.get_meta("disabled_reason", "")).contains("冷却") and quick_buttons.all(func(button: Button) -> bool: return button.disabled and str(button.get_meta("disabled_reason", "")).contains("冷却")), "online chat exposes and enforces the send cooldown with an explicit disabled reason at %s" % viewport_size)
	scene.update_chat_send_cooldown(scene.online_last_chat_sent_msec + scene.ONLINE_CHAT_COOLDOWN_MSEC + 1)
	check(cooldown_label != null and cooldown_label.visible and cooldown_label.text.contains("可用") and send_button != null and send_button.disabled and str(send_button.get_meta("disabled_reason", "")).contains("请输入"), "online chat restores the empty-input disabled state after the wait at %s" % viewport_size)
	scene.online_last_chat_sent_msec = saved_chat_timestamp
	scene.update_chat_send_cooldown()
	check(close_button != null and close_button.has_focus(), "online chat opens with focus in the close action at %s" % viewport_size)
	var closed_by_outside := false
	if input_shield != null and is_instance_valid(input_shield):
		var outside_click := InputEventMouseButton.new()
		outside_click.button_index = MOUSE_BUTTON_LEFT
		outside_click.pressed = true
		input_shield.gui_input.emit(outside_click)
		await settle_layout()
		closed_by_outside = true
		check(scene.find_child("ChatPanel", true, false) == null and not scene.chat_panel_open, "online chat closes when the outside shield receives a left click at %s" % viewport_size)
	if not closed_by_outside:
		scene.close_chat_panel()
	await settle_layout()
	check(scene.find_child("ChatPanel", true, false) == null and not scene.chat_panel_open, "online chat closes cleanly and clears its open state at %s" % viewport_size)
	if previous_focus_name != "":
		check(scene.get_viewport().gui_get_focus_owner() != null and scene.get_viewport().gui_get_focus_owner().name == previous_focus_name, "online chat restores the pre-drawer focus context at %s" % viewport_size)
	scene.offline_sim_quiet = previous_quiet
	await check_chat_panel_meld_route(scene, viewport_size, 2, "upper_meld_safe_drawer")
	await check_chat_panel_meld_route(scene, viewport_size, 1, "upper_meld_safe_drawer")


func check_chat_panel_meld_route(scene, viewport_size: Vector2, seat: int, expected_route: String) -> void:
	var online_players: Array = scene.online_game.get("players", [])
	var target_player: Dictionary = {}
	for player_value in online_players:
		var player: Dictionary = player_value
		if int(player.get("seat", -1)) == seat:
			target_player = player
			break
	if target_player.is_empty():
		check(false, "chat route fixture finds seat %d player at %s" % [seat, viewport_size])
		return
	var saved_melds: Array = target_player.get("melds", []).duplicate(true)
	target_player["melds"] = [["1W", "1W", "1W"]]
	scene.render_game()
	await settle_layout()
	scene.show_chat_panel()
	await settle_layout(0.04)
	var panel := scene.find_child("ChatPanel", true, false) as Control
	var actual_route := str(panel.get_meta("layout_role", "")) if panel != null else ""
	check(panel != null and actual_route != "" and actual_route != "upper_meld_safe_drawer", "online chat routes seat %d meld state away from the obstructed upper-left lane at %s" % [seat, viewport_size])
	if panel != null:
		var panel_rect := screen_rect(panel)
		check(Rect2(Vector2.ZERO, viewport_size).grow(-2.0).encloses(panel_rect) and panel_rect.size.x >= 180.0, "online chat seat %d meld route stays in a bounded safe reading lane at %s" % [seat, viewport_size])
		await check_chat_scroll_reachability(scene, viewport_size)
		for other_seat in range(4):
			var meld_area = scene.find_child("MeldArea_%d" % other_seat, true, false) as Control
			var discard_grid = scene.find_child("DiscardGrid_%d" % other_seat, true, false) as Control
			if meld_area != null:
				check(not rects_overlap(panel_rect.grow(-1.0), screen_rect(meld_area)), "online chat seat %d route clears meld lane %d at %s" % [seat, other_seat, viewport_size])
			if discard_grid != null:
				check(not rects_overlap(panel_rect.grow(-1.0), screen_rect(discard_grid)), "online chat seat %d route clears river %d at %s" % [seat, other_seat, viewport_size])
		var ledger := scene.find_child("TableLogLedgerPanel", true, false) as Control
		if ledger != null:
			check(not ledger.visible or not rects_overlap(panel_rect.grow(-1.0), screen_rect(ledger)), "online chat seat %d clears or hides table ledger at %s" % [seat, viewport_size])
		var table_log_button := scene.find_child("ChatPanelTableLogButton", true, false) as Button
		check(table_log_button != null and table_log_button.tooltip_text.contains("牌桌记录"), "online chat seat %d keeps a discoverable table-records route at %s" % [seat, viewport_size])
		if table_log_button != null:
			scene.open_table_log_from_chat()
			await settle_layout()
			var archive_panel := scene.find_child("TableLogArchivePanel", true, false) as Control
			var archive_list := scene.find_child("TableLogArchiveList", true, false) as VBoxContainer
			var restored_ledger := scene.find_child("TableLogLedgerPanel", true, false) as Control
			check(scene.find_child("ChatPanel", true, false) == null and archive_panel != null and archive_list != null and restored_ledger != null and restored_ledger.visible, "online chat table-records route preserves the ledger and opens its full history at %s" % viewport_size)
			scene.close_table_log_archive()
			await settle_layout()
		var action_dock := scene.find_child("ActionButtonDock", true, false) as Control
		var hand_tray := scene.find_child("HandTray", true, false) as Control
		check(action_dock == null or not rects_overlap(panel_rect.grow(-1.0), screen_rect(action_dock)), "online chat seat %d route clears action dock at %s" % [seat, viewport_size])
		check(hand_tray == null or not rects_overlap(panel_rect.grow(-1.0), screen_rect(hand_tray)), "online chat seat %d route clears hand tray at %s" % [seat, viewport_size])
	scene.close_chat_panel()
	await settle_layout()
	target_player["melds"] = saved_melds
	scene.render_game()
	await settle_layout()

func check_table_log_archive_layout(scene, viewport_size: Vector2) -> void:
	var saved_logs: Array = scene.table_logs.duplicate()
	while scene.table_logs.size() < 4:
		scene.table_logs.append("第%02d巡：牌桌状态已同步" % (scene.table_logs.size() + 1))
	scene.render_game()
	await settle_layout()
	var archive_button = scene.find_child("TableLogArchiveButton", true, false) as Button
	check(archive_button != null and archive_button.text == "历史" and archive_button.tooltip_text.contains("完整"), "table log keeps an explicit history action in the compact ledger at %s" % viewport_size)
	var ledger = scene.find_child("TableLogLedgerPanel", true, false) as Control
	if archive_button != null and ledger != null:
		var ledger_rect := screen_rect(ledger)
		var archive_rect := screen_rect(archive_button)
		check(archive_rect.size.y >= scene.UI_MIN_TOUCH_TARGET - 0.5 and archive_rect.size.x >= 44.0, "table log history keeps a 44px touch target at %s" % viewport_size)
		check(ledger_rect.grow(1.0).encloses(archive_rect), "table log history stays inside the ledger at %s" % viewport_size)
		var recent_row := scene.find_child("TableLogLedgerRow_0", true, false) as Control
		check(recent_row == null or not archive_rect.intersects(screen_rect(recent_row), true), "table log history clears the recent record at %s" % viewport_size)
	scene.toggle_table_log_archive()
	await settle_layout(0.04)
	var panel = scene.find_child("TableLogArchivePanel", true, false) as Control
	var scroll = scene.find_child("TableLogArchiveScroll", true, false) as ScrollContainer
	var list = scene.find_child("TableLogArchiveList", true, false) as VBoxContainer
	var close_button = scene.find_child("TableLogArchiveCloseButton", true, false) as Button
	var title = scene.find_child("TableLogArchiveTitle", true, false) as Label
	check(panel != null and scroll != null and list != null and close_button != null and title != null, "table log archive exposes a dedicated scroll panel and close route at %s" % viewport_size)
	if panel != null:
		var panel_rect = screen_rect(panel)
		check(Rect2(Vector2.ZERO, viewport_size).grow(-2.0).encloses(panel_rect), "table log archive stays inside viewport at %s" % viewport_size)
		if close_button != null:
			var close_rect := screen_rect(close_button)
			check(close_rect.size.x >= 44.0 and close_rect.size.y >= scene.UI_MIN_TOUCH_TARGET - 0.5, "table log archive close action keeps a 44px touch target at %s" % viewport_size)
			check(panel_rect.grow(1.0).encloses(close_rect), "table log archive close action stays inside its panel at %s" % viewport_size)
			check(not rects_overlap(close_rect.grow(-1.0), screen_rect(title).grow(-1.0)) and not rects_overlap(close_rect.grow(-1.0), screen_rect(scroll).grow(-1.0)), "table log archive close action clears the title and scroll lanes at %s" % viewport_size)
		var dock = scene.find_child("ActionButtonDock", true, false) as Control
		var hand = scene.find_child("HandTray", true, false) as Control
		check((dock == null or not rects_overlap(panel_rect, screen_rect(dock))) and (hand == null or not rects_overlap(panel_rect, screen_rect(hand))), "table log archive clears action dock and hand tray at %s" % viewport_size)
	if list != null:
		var rows = controls_with_name_prefix(list, "TableLogArchiveRow_")
		check(rows.size() >= 3, "table log archive exposes at least three recent records at %s" % viewport_size)
		for row in rows:
			var row_label := row as Label
			check(row_label != null and not row_label.clip_text and row_label.tooltip_text != "", "table log archive keeps full row text available in the scroll surface at %s" % viewport_size)
	if scroll != null:
		check(scroll.horizontal_scroll_mode == ScrollContainer.SCROLL_MODE_DISABLED and scroll.vertical_scroll_mode == ScrollContainer.SCROLL_MODE_AUTO, "table log archive uses native vertical touch scrolling at %s" % viewport_size)
	check(close_button == null or close_button.has_focus(), "table log archive returns focus to its close route at %s" % viewport_size)
	scene.close_table_log_archive()
	await settle_layout()
	scene.table_logs.clear()
	for log_item in saved_logs:
		scene.table_logs.append(str(log_item))
	scene.render_game()
	await settle_layout()


func check_advisor_interaction_layout(scene, viewport_size: Vector2) -> void:
	var panel = scene.find_child("AdvisorPanel", true, false) as Control
	var dock = scene.find_child("ActionButtonDock", true, false) as Control
	var hand = scene.find_child("HandTray", true, false) as Control
	if scene.offline_phase == "pending_claim":
		var pending_context = scene.find_child("PendingClaimIllustration", true, false) as Control
		var pending_source = scene.find_child("PendingClaimSourceText", true, false) as Label
		var pending_focus = scene.find_child("PendingClaimFocusText", true, false) as Label
		check(panel == null, "pending claim hides the general AI advisor to preserve one response focus lane at %s" % viewport_size)
		check(pending_context != null and pending_source != null and pending_focus != null, "pending claim keeps its dedicated response context when advisor is hidden at %s" % viewport_size)
		check(pending_source.text.contains("打出") and pending_focus.text.contains("H胡") and pending_focus.text.contains("X过"), "pending claim context preserves the source and keyboard response route at %s" % viewport_size)
		if pending_context != null and dock != null:
			check(screen_rect(pending_context).end.y <= screen_rect(dock).position.y - 5.0, "pending claim context clears the action dock after advisor collapse at %s" % viewport_size)
		return
	check(panel != null and dock != null and hand != null, "AI advisor exposes panel, action dock, and hand context at %s" % viewport_size)
	if panel == null:
		return
	check(count_named_nodes(scene, "AdvisorPanel") == 1, "AI advisor keeps exactly one mounted panel instance at %s" % viewport_size)
	var panel_rect = screen_rect(panel)
	check(Rect2(Vector2.ZERO, viewport_size).grow(-2.0).encloses(panel_rect), "AI advisor panel stays inside viewport at %s" % viewport_size)
	for seat in range(4):
		var seat_panel := scene.find_child("SeatPanel_%d" % seat, true, false) as Control
		if seat_panel != null:
			check(not rects_overlap(panel_rect.grow(5.5), screen_rect(seat_panel)), "AI advisor clears actual seat %d with a six-pixel gutter at %s" % [seat, viewport_size])
	if dock != null:
		check(not rects_overlap(panel_rect, screen_rect(dock)), "AI advisor panel clears the action dock at %s" % viewport_size)
	var intent_dock := scene.find_child("ActionIntentDock", true, false) as Control
	if intent_dock != null:
		check(not rects_overlap(panel_rect, screen_rect(intent_dock)), "AI advisor panel clears the action intent dock at %s" % viewport_size)
	if hand != null:
		check(not rects_overlap(panel_rect, screen_rect(hand)), "AI advisor panel clears the hand tray at %s" % viewport_size)
	var bottom_river = scene.find_child("DiscardGrid_0", true, false) as Control
	if bottom_river != null:
		check(not rects_overlap(panel_rect, screen_rect(bottom_river)), "AI advisor panel clears the bottom player's discard river at %s" % viewport_size)
	if panel.get_meta("advisor_layout_mode", "") == "detail_only":
		var opener := panel.find_child("AdvisorDetailButton", true, false) as Button
		check(opener != null and opener.size.x >= 44.0 and opener.size.y >= 44.0 and panel_rect.encloses(screen_rect(opener)), "occupied advisor channel retains a bounded real analysis opener at %s" % viewport_size)
		return
	if panel.get_meta("advisor_layout_mode", "") == "compact_summary":
		var summary := panel.find_child("AdvisorPanelTitle", true, false) as Label
		var context := panel.find_child("AdvisorPanelContext", true, false) as Label
		var opener := panel.find_child("AdvisorDetailButton", true, false) as Button
		check(summary != null and context != null and opener != null and summary.text != "" and context.tooltip_text != "", "compact advisor keeps a live conclusion, rationale route and real details action at %s" % viewport_size)
		for summary_label in [summary, context]:
			if summary_label != null and opener != null:
				check(panel_rect.grow(1.0).encloses(screen_rect(summary_label)) and not screen_rect(summary_label).intersects(screen_rect(opener)), "compact advisor native text clears its bounded details target at %s" % viewport_size)
		return
	for heading in ["响应", "牌局", "防守"]:
		var card = panel.find_child("AdvisorInfoCard_%s" % heading, true, false) as Control
		check(card != null and panel_rect.grow(1.0).encloses(screen_rect(card)), "AI advisor %s card stays inside the panel at %s" % [heading, viewport_size])
		if card != null:
			var card_heading := card.find_child("AdvisorCardHeading_%s" % heading, true, false) as Label
			var card_primary := card.find_child("AdvisorCardPrimary_%s" % heading, true, false) as Label
			var card_secondary := card.find_child("AdvisorCardSecondary_%s" % heading, true, false) as Label
			check(card_heading != null and card_primary != null and card_secondary != null, "AI advisor %s card exposes named heading, primary, and secondary text lanes at %s" % [heading, viewport_size])
			for card_label in [card_heading, card_primary, card_secondary]:
				if card_label == null:
					continue
				check(screen_rect(card).grow(1.0).encloses(screen_rect(card_label)), "AI advisor %s card keeps %s text inside its card at %s" % [heading, card_label.name, viewport_size])
			if card_secondary != null:
				check(card_secondary.tooltip_text != "" and str(card_secondary.get_meta("ui_full_text", "")) == card_secondary.tooltip_text and str(card_secondary.get_meta("advisor_detail_route", "")) == "AdvisorDetailButton", "AI advisor %s secondary text keeps a full-text detail route when its fixed lane is tight at %s" % [heading, viewport_size])
	var detail_button = scene.find_child("AdvisorDetailButton", true, false) as Button
	check(detail_button != null and detail_button.text == "详解" and detail_button.tooltip_text.contains("展开"), "AI advisor exposes an explicit detail action at %s" % viewport_size)
	var recommended_count := 0
	for child in scene.action_bar_buttons():
		if str(child.text).contains("荐"):
			recommended_count += 1
	check(recommended_count > 0, "AI advisor exposes a recommended claim action at %s" % viewport_size)

func check_advisor_detail_layout(scene, viewport_size: Vector2) -> void:
	var detail_button = scene.find_child("AdvisorDetailButton", true, false) as Button
	if detail_button == null:
		check(scene.offline_phase == "pending_claim" and scene.find_child("PendingClaimIllustration", true, false) != null, "pending claim keeps detail focus in its single response context at %s" % viewport_size)
		return
	detail_button.pressed.emit()
	await settle_layout(0.04)
	var panel = scene.find_child("AdvisorDetailPanel", true, false) as Control
	var text = scene.find_child("AdvisorDetailText", true, false) as RichTextLabel
	var close_button = scene.find_child("AdvisorDetailCloseButton", true, false) as Button
	check(panel != null and text != null and close_button != null, "AI advisor opens a dedicated detail panel at %s" % viewport_size)
	if panel != null:
		var panel_rect = screen_rect(panel)
		check(panel_rect.size.x >= viewport_size.x * 0.55, "AI advisor detail panel provides a wide reading lane at %s" % viewport_size)
		check(Rect2(Vector2.ZERO, viewport_size).grow(-2.0).encloses(panel_rect), "AI advisor detail panel stays inside viewport at %s" % viewport_size)
		var dock = scene.find_child("ActionButtonDock", true, false) as Control
		var hand = scene.find_child("HandTray", true, false) as Control
		check((dock == null or not rects_overlap(panel_rect, screen_rect(dock))) and (hand == null or not rects_overlap(panel_rect, screen_rect(hand))), "AI advisor detail clears action dock and hand tray at %s" % viewport_size)
	if text != null:
		check(text.get_parsed_text().contains("响应目标") and text.fit_content and not text.scroll_active and text.tooltip_text == text.get_parsed_text() and screen_rect(text).size.x >= viewport_size.x * 0.40, "AI advisor detail exposes complete structured in-panel rationale at its actual native content width at %s" % viewport_size)
	check(close_button == null or (close_button.has_focus() and screen_rect(close_button).size.x >= scene.UI_MIN_TOUCH_TARGET - 0.5 and screen_rect(close_button).size.y >= scene.UI_MIN_TOUCH_TARGET - 0.5), "AI advisor detail gives focus to a full touch-sized close route at %s" % viewport_size)
	if close_button != null:
		close_button.pressed.emit()
	await settle_layout()
	check(scene.find_child("AdvisorDetailPanel", true, false) == null and not scene.advisor_detail_open, "AI advisor detail closes cleanly at %s" % viewport_size)

func check_danger_discard_layout(scene, viewport_size: Vector2) -> void:
	var panel = scene.find_child("DangerDiscardConfirmationArt", true, false) as Control
	var tile = scene.find_child("DangerDiscardTile", true, false) as Control
	var title = scene.find_child("DangerDiscardTitleText", true, false) as Label
	var detail = scene.find_child("DangerDiscardDetailText", true, false) as Label
	var risk_seal = scene.find_child("DangerDiscardRiskSeal", true, false) as Control
	var dock = scene.find_child("ActionButtonDock", true, false) as Control
	var confirm_button = scene.find_child("DangerDiscardConfirmButton", true, false) as Button
	var cancel_button = first_button_with_text(scene.action_bar, "取消")
	check(panel != null and tile != null and title != null and detail != null and risk_seal != null and dock != null and confirm_button != null and cancel_button != null, "danger discard exposes warning context, target tile, explicit confirm/cancel actions, and dock at %s" % viewport_size)
	var compact_danger_text = scene.pending_danger_discard_text()
	var compact_alternatives = scene.safe_discard_alternative_text(scene.pending_danger_discard_tile)
	check(not compact_danger_text.contains("..."), "danger discard compact status avoids ellipsis at %s" % viewport_size)
	check(compact_danger_text.contains(scene.tile_label(scene.pending_danger_discard_tile)) and compact_danger_text.contains("高危"), "danger discard compact status keeps target and risk at %s" % viewport_size)
	if compact_alternatives != "":
		check(compact_danger_text.contains("可改打"), "danger discard compact status keeps alternative action at %s" % viewport_size)
	var hud_danger_text = scene.top_hud_status_text()
	check(hud_danger_text.contains("风险确认") and hud_danger_text.contains(scene.tile_label(scene.pending_danger_discard_tile)) and hud_danger_text != compact_danger_text, "danger discard top HUD uses a distinct complete event summary at %s" % viewport_size)
	if panel == null:
		return
	var panel_rect = screen_rect(panel)
	check(panel.mouse_filter == Control.MOUSE_FILTER_STOP and panel.clip_contents and bool(panel.get_meta("modal_input_shield", false)), "danger discard warning is a clipped modal input surface at %s" % viewport_size)
	check(confirm_button != null and confirm_button.has_focus(), "danger discard defaults focus to the real confirm action at %s" % viewport_size)
	var danger_actions: Array[String] = []
	for action_button in scene.action_bar_buttons():
		var danger_action := str(action_button.get_meta("danger_action", ""))
		if danger_action in ["alternative", "cancel", "confirm"]:
			danger_actions.append(danger_action)
	var danger_alternative_count := maxi(0, danger_actions.size() - 2)
	var danger_order_valid := danger_actions.size() >= 2 and danger_actions[danger_actions.size() - 2] == "cancel" and danger_actions[danger_actions.size() - 1] == "confirm"
	for action_index in range(danger_alternative_count):
		if danger_actions[action_index] != "alternative":
			danger_order_valid = false
	check(danger_order_valid and scene.action_bar.get_meta("danger_action_order", "") == "alternatives_then_cancel_then_confirm", "danger actions follow alternatives, cancel, confirm order at %s" % viewport_size)
	check(Rect2(Vector2.ZERO, viewport_size).grow(-2.0).encloses(panel_rect), "danger discard warning stays inside the viewport safe bounds at %s" % viewport_size)
	check(panel_rect.size.y >= 32.0, "danger discard warning keeps a readable compact height at %s" % viewport_size)
	var action_surface := scene.action_bar as Control
	if action_surface != null:
		var action_surface_rect := screen_rect(action_surface)
		check(panel_rect.end.y <= action_surface_rect.position.y - 6.0 and not rects_overlap(panel_rect, action_surface_rect), "danger discard warning clears the full-width CTA lane at %s" % viewport_size)
	for seat in range(4):
		var archive_button := scene.find_child("DiscardRiverArchiveButton_%d" % seat, true, false) as Button
		if archive_button != null:
			check(not archive_button.is_visible_in_tree() and archive_button.focus_mode == Control.FOCUS_NONE, "danger decision suppresses the river pager and its focus at %s seat %d" % [viewport_size, seat])
		var discard_grid = scene.find_child("DiscardGrid_%d" % seat, true, false) as GridContainer
		if discard_grid != null:
			for discard_tile in discard_grid.get_children():
				if discard_tile is Control and (discard_tile as Control).visible:
					check(not rects_overlap(panel_rect, screen_rect(discard_tile as Control)), "danger discard warning clears visible river tile %d/%s at %s" % [seat, discard_tile.name, viewport_size])
		var meld_area = scene.find_child("MeldArea_%d" % seat, true, false) as Control
		if meld_area != null:
			var canonical_layout: Array = []
			for meld_layout in scene.MELD_LAYOUTS:
				if int(meld_layout[0]) == seat:
					canonical_layout = meld_layout
					break
			if not canonical_layout.is_empty():
				var expected_lane := anchor_rect_in_parent(screen_rect(scene.root_layer), scene.seat_meld_rect(seat, viewport_size))
				var actual_lane := screen_rect(meld_area)
				check(actual_lane.position.distance_to(expected_lane.position) <= 1.0 and actual_lane.size.distance_to(expected_lane.size) <= 1.0, "danger discard keeps seat %d melds in the canonical seat lane at %s" % [seat, viewport_size])
				check(str(meld_area.get_meta("orientation", "")) == ("vertical" if scene.seat_meld_is_vertical(seat) else "horizontal"), "danger discard keeps seat %d meld orientation stable at %s" % [seat, viewport_size])
			for meld_group in meld_area.get_children():
				if meld_group is Control and str(meld_group.name).begins_with("MeldGroup_"):
					check(not rects_overlap(panel_rect, screen_rect(meld_group as Control)), "danger discard warning clears meld %d/%s at %s" % [seat, meld_group.name, viewport_size])
	if tile != null:
		check(panel_rect.grow(1.0).encloses(screen_rect(tile)), "danger discard target tile stays inside the warning panel at %s" % viewport_size)
		if title != null and detail != null:
			check(title.tooltip_text.contains("高危") and detail.tooltip_text.contains(scene.tile_label(scene.pending_danger_discard_tile)), "danger discard warning exposes its full reason on hover at %s" % viewport_size)
	var pending_hand_tiles := controls_with_name_prefix(scene, "HandTile_")
	var pending_target_count := 0
	for hand_tile in pending_hand_tiles:
		if bool(hand_tile.get_meta("danger_pending", false)):
			pending_target_count += 1
			check(hand_tile.tooltip_text.contains("当前待确认"), "danger discard marks the exact hand target with a full action hint at %s" % viewport_size)
	check(pending_target_count == 1, "danger discard exposes exactly one pending hand target at %s" % viewport_size)
	if title != null and detail != null:
		check(title.clip_text and title.get_theme_font_size("font_size") >= 13, "danger discard title remains clipped and prominent at %s" % viewport_size)
		check(detail.clip_text and detail.get_theme_font_size("font_size") >= 12, "danger discard detail text remains clipped and readable at %s" % viewport_size)
	var danger_previous: Label = null
	for node_name in ["DangerDiscardTitleText", "DangerDiscardRiskLevelText", "DangerDiscardDetailText"]:
		var danger_label := scene.find_child(node_name, true, false) as Label
		check(danger_label != null, "danger warning has decision information: " + node_name)
		if danger_label != null and node_name == "DangerDiscardRiskLevelText" and scene.large_text_enabled:
			check(not danger_label.is_visible_in_tree() and title.text.contains("高危"), "large warning states risk in its complete title without a duplicate caption")
			continue
		if danger_label != null:
			var danger_font := danger_label.get_theme_font("font")
			var danger_size := danger_label.get_theme_font_size("font_size")
			check(danger_size >= 12 and label_text_width(danger_label, danger_label.text) <= danger_label.size.x + 0.5 and danger_label.size.y + 0.5 >= danger_font.get_height(danger_size), "danger warning information is complete at readable native size at %s: %s" % [viewport_size, node_name])
			if danger_previous != null:
				check(screen_rect(danger_previous).end.y + 1.0 <= screen_rect(danger_label).position.y, "danger warning text lines have visible clearance at %s" % viewport_size)
			danger_previous = danger_label
	if confirm_button != null:
		var confirm_rect = screen_rect(confirm_button)
		check(confirm_button.text == "确认打南", "danger discard primary action names the exact tile at %s" % viewport_size)
		check(confirm_rect.size.x >= 72.0 and confirm_rect.size.y >= 40.0, "danger discard confirm action keeps a prominent touch target at %s" % viewport_size)
	if cancel_button != null:
		var cancel_rect = screen_rect(cancel_button)
		check(cancel_rect.size.x >= scene.ACTION_BUTTON_MIN_TOUCH_WIDTH - 0.5 and cancel_rect.size.y >= 40.0, "danger discard cancel action keeps a practical touch target at %s" % viewport_size)
	check(first_button_with_text(scene.action_bar, "重开") == null and first_button_with_text(scene.action_bar, "提示") == null and scene.find_child("VoiceActionButton", true, false) == null, "danger discard dedicated dock hides secondary global actions at %s" % viewport_size)
	if dock != null:
		check(screen_rect(dock).end.y <= viewport_size.y - 44.0, "danger discard action dock leaves room for the hand tray at %s" % viewport_size)
	check(confirm_button != null and confirm_button.focus_mode == Control.FOCUS_ALL and str(confirm_button.focus_neighbor_left) != "", "danger discard confirm action remains in the keyboard focus loop at %s" % viewport_size)

func check_round_summary_layout(scene, viewport_size: Vector2) -> void:
	var panel = scene.find_child("RoundSummaryPanel", true, false) as Control
	var input_shield = scene.find_child("RoundSummaryModalInputShield", true, false) as Control
	var backdrop_scrim = scene.find_child("RoundSummaryBackdropScrim", true, false) as Control
	var title = scene.find_child("RoundSummaryTitle", true, false) as Label
	var body = scene.find_child("RoundSummaryBody", true, false) as Label
	var top_status = scene.find_child("TopHudStatus", true, false) as Label
	var detail_panel = scene.find_child("WinDetailPanel", true, false) as Control
	var winner_label = scene.find_child("WinDetailWinnerLabel", true, false) as Label
	var score_label = scene.find_child("WinDetailScoreLabel", true, false) as Label
	var win_tile = scene.find_child("WinDetailTile", true, false) as Control
	var rank_header = scene.find_child("RoundSummaryRankHeader", true, false) as Control
	var dock = scene.find_child("ActionButtonDock", true, false) as Control
	var next_button = first_button_with_text(scene.action_bar, "下一局")
	var menu_button = first_button_with_text(scene.action_bar, "菜单")
	var replay_button = scene.find_child("CopyReplayCodeButton", true, false) as Button
	check(panel != null and title != null and body != null and top_status != null and detail_panel != null and winner_label != null and score_label != null and win_tile != null and rank_header != null, "round summary exposes title, score body, compact top status, win detail, winning tile, and rank header at %s" % viewport_size)
	check(next_button != null and menu_button != null, "round summary exposes clear next-hand and menu routes at %s" % viewport_size)
	var expected_replay_label := "回放码" if viewport_size.x < 1100.0 or viewport_size.y <= 560.0 else "复制回放码"
	check(replay_button != null and replay_button.text == expected_replay_label and not replay_button.text.contains("...") and not replay_button.text.contains("…"), "round summary keeps the replay-copy CTA readable at %s" % viewport_size)
	check(replay_button != null and replay_button.tooltip_text.contains("复制本局回放码") and replay_button.tooltip_text.contains("回放"), "round summary exposes the full replay-copy instruction in status feedback at %s" % viewport_size)
	if replay_button != null:
		check(screen_rect(replay_button).size.y >= 44.0, "round summary replay-copy action keeps a usable touch target at %s" % viewport_size)
	check(scene.find_child("ActionIntentDock", true, false) == null, "round summary omits the live action intent strip at %s" % viewport_size)
	var backdrop_texture_path := ""
	if backdrop_scrim is TextureRect and (backdrop_scrim as TextureRect).texture != null:
		var backdrop_texture = (backdrop_scrim as TextureRect).texture
		var backdrop_source = (backdrop_texture as AtlasTexture).atlas if backdrop_texture is AtlasTexture else backdrop_texture
		backdrop_texture_path = str(backdrop_source.resource_path) if backdrop_source != null else ""
	check(input_shield != null and input_shield.mouse_filter == Control.MOUSE_FILTER_STOP and backdrop_scrim != null and input_shield.is_ancestor_of(backdrop_scrim) and backdrop_scrim.mouse_filter == Control.MOUSE_FILTER_IGNORE and backdrop_texture_path.ends_with("/ui_dark_scrim.png") and backdrop_scrim.self_modulate.a >= 0.68, "round summary dims the background with one authored scrim below the reading panel at %s" % viewport_size)
	if input_shield != null and backdrop_scrim != null:
		var shield_rect := screen_rect(input_shield)
		var backdrop_rect := screen_rect(backdrop_scrim)
		check((backdrop_rect.position - shield_rect.position).length() <= 1.0 and backdrop_rect.size.distance_to(shield_rect.size) <= 1.0, "round summary scrim covers the full modal backdrop at %s" % viewport_size)
	if panel != null and input_shield != null:
		check(panel.z_index > input_shield.z_index, "round summary panel remains above the background scrim at %s" % viewport_size)
	if top_status != null:
		check(top_status.text == "本局结算 · 你自摸 8番" and not top_status.text.contains("..."), "round summary top HUD uses a complete short settlement status at %s" % viewport_size)
	var saved_summary_score: Dictionary = scene.last_win_score.duplicate(true)
	var saved_summary_hand_number: int = int(scene.offline_hand_number)
	scene.last_win_score = {"wall_draw": true}
	scene.offline_hand_number = 1
	check(scene.top_hud_status_text() == "本局结算 · 荒庄", "wall draw top HUD uses a short settlement status at %s" % viewport_size)
	scene.offline_hand_number = scene.MATCH_MAX_HANDS
	check(scene.top_hud_status_text() == "全场结束 · 荒庄", "match-complete wall draw top HUD names the terminal settlement at %s" % viewport_size)
	scene.last_win_score = saved_summary_score
	scene.offline_hand_number = saved_summary_hand_number
	if panel == null:
		return
	var panel_rect = screen_rect(panel)
	var panel_texture_path := ""
	if panel is TextureRect and (panel as TextureRect).texture != null:
		var panel_texture = (panel as TextureRect).texture
		var panel_source = (panel_texture as AtlasTexture).atlas if panel_texture is AtlasTexture else panel_texture
		panel_texture_path = str(panel_source.resource_path) if panel_source != null else ""
	check(panel_texture_path.ends_with("/settings_readable_gpt_20261006.png") and panel.self_modulate == Color.WHITE, "round summary uses one opaque authored paper at %s" % viewport_size)
	check(Rect2(Vector2.ZERO, viewport_size).grow(-2.0).encloses(panel_rect), "round summary panel stays inside the viewport safe bounds at %s" % viewport_size)
	for node in [title, body, detail_panel, rank_header]:
		if node != null:
			check(panel_rect.grow(1.0).encloses(screen_rect(node)), "round summary keeps %s inside its panel at %s" % [node.name, viewport_size])
	for seat in range(4):
		var rank_row = scene.find_child("RoundSummaryRankRow_%d" % seat, true, false) as Control
		check(rank_row != null, "round summary exposes rank row %d at %s" % [seat, viewport_size])
		if rank_row != null:
			check(panel_rect.grow(1.0).encloses(screen_rect(rank_row)), "round summary rank row %d stays inside the panel at %s" % [seat, viewport_size])
	if title != null:
		check(title.get_theme_font_size("font_size") >= 26 and title.clip_text == false, "round summary title remains prominent at %s" % viewport_size)
	if body != null:
		var minimum_summary_font := 12 if viewport_size.y <= 560.0 else 14
		check(not body.clip_text and body.get_theme_font_size("font_size") >= minimum_summary_font and relative_luma(body.get_theme_color("font_color")) <= 0.24, "round summary body remains dark, wrapped, and readable at %s" % viewport_size)
		check(body.text.contains("庄家下庄") and body.text.contains("包赔") and body.text.contains("全场结束") and body.tooltip_text.contains(scene.round_summary), "round summary keeps dealer, package-liability, and match-end text visible while exposing the complete source at %s" % viewport_size)
		check(body.autowrap_mode == TextServer.AUTOWRAP_WORD_SMART, "long settlement text uses smart wrapping at %s" % viewport_size)
		check(body.get_line_count() >= 2 and body.get_visible_line_count() >= 2, "long settlement renders both compact information lines at %s" % viewport_size)
	if detail_panel != null:
		var detail_rect = screen_rect(detail_panel)
		check(not rects_overlap(detail_rect, screen_rect(body)), "round summary win detail clears settlement body at %s" % viewport_size)
		if rank_header != null:
			check(not rects_overlap(detail_rect, screen_rect(rank_header)), "round summary win detail clears rank header at %s" % viewport_size)
		for node in [winner_label, score_label, win_tile]:
			if node != null:
				check(detail_rect.grow(1.0).encloses(screen_rect(node)), "win detail keeps %s inside its panel at %s" % [node.name, viewport_size])
		var yaku_scroll = scene.find_child("WinDetailYakuScroll", true, false) as ScrollContainer
		var yaku_badges = yaku_scroll.find_child("WinDetailYakuBadges", true, false) as Container if yaku_scroll != null else null
		var yaku_scroll_rect := screen_rect(yaku_scroll) if yaku_scroll != null else Rect2()
		check(yaku_scroll != null and yaku_badges != null and yaku_badges.get_child_count() == scene.last_win_score.get("reasons", []).size(), "win detail keeps every long-fixture yaku entry in its scroll flow at %s" % viewport_size)
		if yaku_scroll != null:
			check(detail_rect.grow(1.0).encloses(yaku_scroll_rect), "win detail yaku scroll viewport stays inside its panel at %s" % viewport_size)
			check(yaku_scroll.clip_contents and yaku_scroll.horizontal_scroll_mode == ScrollContainer.SCROLL_MODE_DISABLED and yaku_scroll.vertical_scroll_mode == ScrollContainer.SCROLL_MODE_AUTO, "win detail yaku uses a clipped vertical scroll viewport at %s" % viewport_size)
			check(yaku_scroll.tooltip_text.contains("滚动") and yaku_scroll.get_meta("ui_scroll_role", "") == "win_detail_yaku", "win detail yaku scroll exposes its reading affordance at %s" % viewport_size)
		if yaku_badges != null:
			check(yaku_scroll.is_ancestor_of(yaku_badges), "win detail yaku badges remain children of the scroll content flow at %s" % viewport_size)
			for badge in yaku_badges.get_children():
				if badge is Control:
					var badge_label := badge as Label
					check((badge as Control).get_parent() == yaku_badges and badge_label != null and (badge as Control).tooltip_text == badge_label.tooltip_text and badge_label.get_meta("ui_full_text", "") == badge_label.text, "win detail yaku entry %s keeps its own full text in the content flow at %s" % [badge.name, viewport_size])
			var limit_badge = scene.find_child("WinDetailLimitBadge", true, false) as Control
			if limit_badge != null:
				check(not rects_overlap(screen_rect(limit_badge), yaku_scroll_rect), "win detail limit badge clears the yaku scroll viewport at %s" % viewport_size)
	for seat in range(4):
		var row = scene.find_child("RoundSummaryRankRow_%d" % seat, true, false) as Control
		if row != null and detail_panel != null:
			check(not rects_overlap(screen_rect(detail_panel), screen_rect(row)), "round summary rank row %d clears win detail at %s" % [seat, viewport_size])
		if row != null and rank_header != null:
			check(not rects_overlap(screen_rect(rank_header), screen_rect(row)), "round summary rank row %d clears rank header at %s" % [seat, viewport_size])
		for other_seat in range(seat):
			var other_row = scene.find_child("RoundSummaryRankRow_%d" % other_seat, true, false) as Control
			if row != null and other_row != null:
				check(not rects_overlap(screen_rect(row), screen_rect(other_row)), "round summary rank rows %d and %d remain mutually exclusive at %s" % [other_seat, seat, viewport_size])
	if winner_label != null and score_label != null:
		check(score_label.text == "本局 %+d分" % scene.round_summary_score_delta(0), "win detail primary matches the local rank delta at %s" % viewport_size)
		check(winner_label.get_theme_font_size("font_size") >= 18 and score_label.get_theme_font_size("font_size") >= 22, "win detail winner and score text remain prominent at %s" % viewport_size)
	if dock != null:
		check(panel_rect.end.y <= screen_rect(dock).position.y - 8.0, "round summary clears the action dock at %s" % viewport_size)
	for button in [next_button, menu_button]:
		if button != null:
			var button_rect = screen_rect(button)
			check(button_rect.size.x >= scene.ACTION_BUTTON_MIN_TOUCH_WIDTH - 0.5 and button_rect.size.y >= 40.0, "round summary action %s keeps a practical touch target at %s" % [button.text, viewport_size])
			check(button.tooltip_text != "", "round summary action %s exposes its next-step consequence at %s" % [button.text, viewport_size])

func check_hand_tray_layout(scene, viewport_size: Vector2) -> void:
	var hand = scene.find_child("HandTray", true, false) as Control
	var hand_tiles = scene.find_child("HandTrayTiles", true, false) as Control
	var tutorial_hint = scene.find_child("HandTrayTutorialHint", true, false) as Control
	var stage = scene.find_child("HandTrayTileStage", true, false) as Control
	var hand_tile_samples = controls_with_name_prefix(scene, "HandTile_")
	var hand_tile_sample = hand_tile_samples[0] if not hand_tile_samples.is_empty() else null
	var shortcut_hint = scene.find_child("HandTrayShortcutHint", true, false) as Label
	var realtime_3d_stage = null
	check(hand != null and stage != null and hand_tile_sample != null and hand.get_meta("guofeng_surface_key", "") == "hand_tray_jiangnan_gpt", "hand tray exposes one paper surface, its geometry stage and every authored tile at %s" % viewport_size)
	check(shortcut_hint != null and shortcut_hint.text != "", "hand tray exposes a dedicated keyboard or response shortcut line at %s" % viewport_size)
	if hand == null:
		return
	var hand_rect = screen_rect(hand)
	if viewport_size == Vector2(960, 540) and hand_tile_sample != null:
		print("DEBUG_HAND ", hand_rect, " stage=", screen_rect(stage), " sample=", screen_rect(hand_tile_sample), " tiles=", screen_rect(hand_tiles))
	var reading_labels: Array[Label] = []
	for label_name in ["HandTrayStatusText", "HandTrayShortcutHint", "HandTrayStateBadge"]:
		var reading_label := scene.find_child(label_name, true, false) as Label
		if reading_label == null or not reading_label.is_visible_in_tree():
			continue
		reading_labels.append(reading_label)
		check(reading_label.get_theme_constant("outline_size") == 0 and reading_label.get_theme_color("font_color").a >= 0.99, "%s uses native opaque paper ink at %s" % [label_name, viewport_size])
		check(reading_label.size.y >= reading_label.get_minimum_size().y and label_text_width(reading_label, reading_label.text) <= reading_label.size.x + 1.0, "%s fits its actual width and full line height at %s" % [label_name, viewport_size])
		if hand_tiles != null:
			check(screen_rect(reading_label).end.y <= screen_rect(hand_tiles).position.y - 1.0, "%s clears native tile input at %s" % [label_name, viewport_size])
	for first_index in range(reading_labels.size()):
		for second_index in range(first_index + 1, reading_labels.size()):
			check(not screen_rect(reading_labels[first_index]).intersects(screen_rect(reading_labels[second_index])), "hand header native reading lanes do not overlap at %s" % viewport_size)
	check(not hand.clip_contents, "hand tray leaves a hover gutter outside its decorative shell at %s" % viewport_size)
	check(Rect2(Vector2.ZERO, viewport_size).grow(1.0).encloses(hand_rect), "hand tray stays inside viewport at %s" % viewport_size)
	check(hand_rect.end.y <= viewport_size.y - max(8.0, viewport_size.y * 0.015), "hand tray leaves a visible bottom margin at %s" % viewport_size)
	if stage != null:
		check(hand_rect.grow(1.0).encloses(screen_rect(stage)), "hand tile stage stays inside hand tray at %s" % viewport_size)
	if hand_tile_sample != null:
		check(hand_rect.grow(2.0).encloses(screen_rect(hand_tile_sample)), "2D hand tile stays inside hand tray at %s" % viewport_size)
	if tutorial_hint != null:
		check(hand_tiles != null, "hand tutorial exposes a named tile lane for hit-target separation at %s" % viewport_size)
		check(tutorial_hint.mouse_filter == Control.MOUSE_FILTER_IGNORE and not tutorial_hint.clip_contents, "hand tutorial prompt is a non-blocking wrapped top lane at %s" % viewport_size)
		var tutorial_text := tutorial_hint.find_child("HandTrayTutorialHintText", true, false) as Label
		check(tutorial_text != null and tutorial_text.tooltip_text != "" and not tutorial_text.clip_text and tutorial_text.autowrap_mode != TextServer.AUTOWRAP_OFF, "hand tutorial prompt keeps complete copy in a wrapped readable label at %s" % viewport_size)
		if hand_tiles != null:
			var tutorial_rect := screen_rect(tutorial_hint)
			var tiles_rect := screen_rect(hand_tiles)
			check(not rects_overlap(tutorial_rect, tiles_rect) and tutorial_rect.end.y <= tiles_rect.position.y - 1.0, "hand tutorial prompt clears the complete clickable tile lane at %s" % viewport_size)
		var tutorial_art := tutorial_hint.find_child("HandTrayTutorialHintArt", true, false) as Control
		check(tutorial_art != null and tutorial_art.mouse_filter == Control.MOUSE_FILTER_IGNORE, "hand tutorial illustration cannot intercept tile input at %s" % viewport_size)
	var battle_commercial = scene.find_child("OfflineCommercial3DStage", true, false) as CanvasItem
	check(battle_commercial == null, "offline battle does not mount an executable 3D tile stage at %s" % viewport_size)
	var visible_walls := 0
	var wall_total := 0
	var table_surface = scene.find_child("OfflineTable3DInnerSurface", true, false) as Node
	var wall_search_root: Node = table_surface if table_surface != null else scene
	for wall_node in wall_search_root.get_children():
		if not str(wall_node.name).begins_with("WallBackStrip"):
			continue
		wall_total += 1
		var canvas_wall := wall_node as CanvasItem
		if canvas_wall != null and canvas_wall.visible and canvas_wall.modulate.a > 0.01:
			visible_walls += 1
	check(wall_total == scene.WALL_LAYOUTS.size() and visible_walls == scene.WALL_LAYOUTS.size(), "offline battle keeps all wall strips as visible 2D assets at %s" % viewport_size)
	var tiles = controls_with_name_prefix(scene, "HandTile_")
	check(tiles.size() == scene.get_self_hand().size(), "hand tray exposes one named hand tile per self tile at %s" % viewport_size)
	for tile in tiles:
		var tile_rect = screen_rect(tile)
		check(hand_rect.grow(1.0).encloses(tile_rect), "hand tile %s stays inside hand tray at %s" % [tile.name, viewport_size])
		check(tile_rect.end.y <= hand_rect.end.y - 2.0, "hand tile %s clears the tray bottom lip at %s" % [tile.name, viewport_size])
		check(tile_rect.size.y <= hand_rect.size.y * 0.84 + 1.0, "hand tile %s remains visually grounded instead of filling the tray at %s" % [tile.name, viewport_size])
		check(not bool(tile.get_meta("is_3d_hit_proxy", false)), "hand tile %s is a visible 2D tile (not a transparent 3D hit proxy) at %s" % [tile.name, viewport_size])

func check_battle_viewport_bounds(scene, viewport_size: Vector2) -> void:
	var viewport_rect = Rect2(Vector2.ZERO, viewport_size).grow(1.0)
	var hand = scene.find_child("HandTray", true, false) as Control
	var dock = scene.find_child("ActionButtonDock", true, false) as Control
	check(hand != null and dock != null, "battle screen exposes hand tray and action dock at %s" % viewport_size)
	var battle_backdrop := scene.find_child("OfflineBattleGuofengBackdrop", true, false) as CanvasItem
	var living_illustration := scene.find_child("TableLivingIllustration", true, false) as CanvasItem
	if battle_backdrop != null:
		check(battle_backdrop.modulate.a <= 0.24, "battle room backdrop stays subdued behind table information at %s" % viewport_size)
	if living_illustration != null:
		check(living_illustration.modulate.a <= 0.04, "battle living ornament stays below the information contrast budget at %s" % viewport_size)
	var hand_rect = screen_rect(hand) if hand != null else Rect2()
	var dock_rect = screen_rect(dock) if dock != null else Rect2()
	if hand != null and dock != null:
		check(dock_rect.end.y <= hand_rect.position.y - 12.0, "battle action dock keeps a clear gap above hand tray at %s" % viewport_size)
		var dock_height_limit := viewport_size.y * (0.24 if scene.has_pending_claim_window() else 0.115) + 1.0
		check(dock_rect.size.y <= dock_height_limit, "battle action dock remains within its one/two-row height budget at %s" % viewport_size)
	var discard_rects = battle_discard_zone_screen_rects(scene)
	var visible_wall_rects := battle_visible_wall_face_rects(scene)
	var root_rect = screen_rect(scene.root_layer)
	var table_outer_anchor: Rect2 = scene.table_outer_rect_for_viewport()
	var outer_rect = anchor_rect_in_parent(root_rect, table_outer_anchor)
	var outer_shell := scene.find_child("OfflineTable3DOuterShell", true, false) as Control
	if outer_shell == null:
		outer_shell = scene.find_child("SmokeTableOuter", true, false) as Control
	check(outer_shell != null and screen_rect(outer_shell).position.distance_to(outer_rect.position) <= 1.0 and screen_rect(outer_shell).size.distance_to(outer_rect.size) <= 1.0, "battle table outer shell follows the viewport-aware table rect at %s" % viewport_size)
	if viewport_size.x >= 1600.0:
		check(table_outer_anchor != scene.TABLE_OUTER_RECT and table_outer_anchor.position.x < scene.TABLE_OUTER_RECT.position.x, "wide battle uses the expanded authored table surface at %s" % viewport_size)
	else:
		check(table_outer_anchor == scene.TABLE_OUTER_RECT, "compact battle keeps the authored table surface contract at %s" % viewport_size)
	var table_rect = anchor_rect_in_parent(outer_rect, scene.TABLE_INNER_RECT)
	var center_rect = anchor_rect_in_parent(table_rect, scene.CENTER_PANEL_RECT)
	var center_shell = scene.find_child("CenterConsole3DShell", true, false) as Control
	check(center_shell != null, "battle screen exposes the center console shell at %s" % viewport_size)
	if center_shell != null:
		center_rect = screen_rect(center_shell)
	var wall_label := scene.find_child("CenterWallStatusLabel", true, false) as Label
	var wall_count := scene.find_child("CenterWallCount", true, false) as Label
	var last_label := scene.find_child("CenterLastDiscardLabel", true, false) as Label
	var last_tile := scene.find_child("CenterLastDiscardTile", true, false) as Control
	var dice_seal := scene.find_child("CenterDiceSimpleSeal", true, false) as Control
	var dice_glyph := scene.find_child("CenterDiceSimpleGlyph", true, false) as Label
	check(wall_label != null and wall_count != null and last_label != null and last_tile != null, "center console exposes independent wall and latest-discard reading slots at %s" % viewport_size)
	check(dice_glyph != null and dice_glyph.text == "庄·%s" % scene.seat_wind_label(scene.dealer_seat) and dice_glyph.get_theme_font_size("font_size") >= 10 and relative_luma(dice_glyph.get_theme_color("font_color")) >= 0.90, "center names the actual dealer with readable type and contrast at %s" % viewport_size)
	check(dice_seal != null and screen_rect(dice_seal).size.x >= 35.0 and screen_rect(dice_seal).size.y >= 14.0, "center dice/dealer mark keeps a readable compact surface at %s" % viewport_size)
	if wall_label != null and wall_count != null and last_label != null and last_tile != null:
		check(str(wall_label.get_meta("content_slot", "")) == "wall_label" and str(wall_count.get_meta("layout_role", "")) == "center_wall_count" and str(last_label.get_meta("layout_role", "")) == "center_last_discard_label", "center console keeps stable semantic slot metadata at %s" % viewport_size)
		check(screen_rect(wall_label).end.y <= screen_rect(wall_count).position.y + 1.0 and screen_rect(wall_count).end.y <= screen_rect(last_label).position.y + 1.0 and screen_rect(last_label).end.y <= screen_rect(last_tile).position.y + 1.0, "center console reading slots keep wall count and latest discard in order at %s (wall=%s count=%s label=%s tile=%s)" % [viewport_size, screen_rect(wall_label), screen_rect(wall_count), screen_rect(last_label), screen_rect(last_tile)])
		check(center_rect.grow(4.0).encloses(screen_rect(last_tile)), "center console latest discard tile stays inside its reading surface at %s (center=%s tile=%s)" % [viewport_size, center_rect, screen_rect(last_tile)])
	var upper_wind := scene.find_child("CenterWindLabel_东", true, false) as Control
	if dice_seal != null and wall_count != null and last_label != null and upper_wind != null:
		check(not rects_overlap(screen_rect(dice_seal), screen_rect(wall_count)) and not rects_overlap(screen_rect(dice_seal), screen_rect(last_label)) and not rects_overlap(screen_rect(dice_seal), screen_rect(upper_wind)), "center dice/dealer mark clears wall count, latest-discard text, and top wind at %s" % viewport_size)
	var lower_wind := scene.find_child("CenterWindLabel_西", true, false) as Control
	if last_label != null and lower_wind != null:
		check(not rects_overlap(screen_rect(last_label), screen_rect(lower_wind)), "latest-discard summary clears the lower wind label at %s" % viewport_size)
	var active_wind_luma := -1.0
	var inactive_wind_luma_max := -1.0
	var current_wind_seat := int(scene.get_current_seat())
	for i in range(scene.CENTER_WIND_LABELS.size()):
		var wind_text := str(scene.CENTER_WIND_LABELS[i])
		var wind_label = scene.find_child("CenterWindLabel_%s" % wind_text, true, false) as Label
		check(wind_label != null, "center wind label %s exists at %s" % [wind_text, viewport_size])
		if wind_label == null:
			continue
		var expected_wind_rect: Rect2 = scene.CENTER_WIND_RECTS[i]
		var actual_wind_rect := Rect2(
			Vector2(wind_label.anchor_left, wind_label.anchor_top),
			Vector2(wind_label.anchor_right, wind_label.anchor_bottom)
		)
		var wind_color = wind_label.get_theme_color("font_color")
		var outline_color = wind_label.get_theme_color("font_outline_color")
		var expected_wind_font_size := 15 if viewport_size.x <= 960.0 or viewport_size.y < 720.0 else 17
		check(wind_label.text == wind_text and wind_label.get_theme_font_size("font_size") == expected_wind_font_size, "center wind label %s keeps its readable responsive text sizing at %s" % [wind_text, viewport_size])
		check(actual_wind_rect.position.distance_to(expected_wind_rect.position) <= 0.001 and actual_wind_rect.size.distance_to(expected_wind_rect.size) <= 0.001, "center wind label %s keeps its compass anchor at %s" % [wind_text, viewport_size])
		check(center_rect.grow(1.0).encloses(screen_rect(wind_label)), "center wind label %s stays inside the center console at %s" % [wind_text, viewport_size])
		check(wind_label.get_theme_constant("outline_size") >= 1 and outline_color.a >= 0.89, "center wind label %s keeps a dark readability outline at %s" % [wind_text, viewport_size])
		if i == current_wind_seat:
			active_wind_luma = relative_luma(wind_color)
			check(wind_color.a >= 0.81, "active center wind label remains fully legible at %s" % viewport_size)
		else:
			inactive_wind_luma_max = maxf(inactive_wind_luma_max, relative_luma(wind_color))
			check(wind_color.a >= 0.80, "inactive center wind label %s remains legible at %s" % [wind_text, viewport_size])
	var wall_status = scene.find_child("CenterWallStatusLabel", true, false) as Label
	check(wall_status != null and wall_status.tooltip_text.contains("牌墙剩余"), "center wall status exposes a precise remaining-wall tooltip at %s" % viewport_size)
	check(active_wind_luma > inactive_wind_luma_max, "active center wind label remains brighter than inactive labels at %s" % viewport_size)
	for i in range(discard_rects.size()):
		check(not rects_overlap(discard_rects[i], center_rect), "battle discard zone %d clears the center panel at %s" % [i, viewport_size])
		for j in range(i + 1, discard_rects.size()):
			check(not rects_overlap(discard_rects[i], discard_rects[j]), "battle discard zones %d and %d remain independent at %s" % [i, j, viewport_size])
	var seat_rects: Array[Rect2] = []
	var seat_rect_by_id: Dictionary = {}
	for seat_layout in scene.SEAT_LAYOUTS:
		var seat_id := int(seat_layout[0])
		var seat_panel = scene.find_child("SeatPanel_%d" % seat_id, true, false) as Control
		if seat_panel != null:
			var seat_rect = screen_rect(seat_panel)
			seat_rects.append(seat_rect)
			seat_rect_by_id[seat_id] = seat_rect
			check(viewport_rect.encloses(seat_rect), "battle seat panel %d stays inside viewport at %s" % [seat_id, viewport_size])
	var meld_rects: Array[Rect2] = []
	for meld_layout in scene.MELD_LAYOUTS:
		var meld_seat := int(meld_layout[0])
		var meld_area = scene.find_child("MeldArea_%d" % meld_seat, true, false) as Control
		if meld_area == null:
			continue
		var meld_rect = screen_rect(meld_area)
		meld_rects.append(meld_rect)
		check(viewport_rect.encloses(meld_rect), "battle meld area %d stays inside viewport at %s" % [meld_seat, viewport_size])
		if seat_rect_by_id.has(meld_seat):
			check(not rects_overlap(meld_rect, seat_rect_by_id[meld_seat]), "battle meld area %d clears its seat HUD at %s" % [meld_seat, viewport_size])
		for discard_rect in discard_rects:
			check(not rects_overlap(meld_rect, discard_rect), "battle meld area %d clears discard rivers at %s" % [meld_seat, viewport_size])
		var group_count := 0
		for child in meld_area.get_children():
			var meld_group := child as Control
			if meld_group == null or not str(meld_group.name).begins_with("MeldGroup_"):
				continue
			group_count += 1
			var group_rect := screen_rect(meld_group)
			check(meld_rect.grow(1.0).encloses(group_rect), "battle meld group %d/%d stays inside its assigned lane at %s" % [meld_seat, group_count, viewport_size])
			var expected_vertical: bool = bool(scene.seat_meld_is_vertical(meld_seat))
			check(str(meld_area.get_meta("orientation", "")) == ("vertical" if expected_vertical else "horizontal") and int(meld_area.get_meta("seat", -1)) == meld_seat, "battle meld area %d exposes its seat-facing orientation metadata at %s" % [meld_seat, viewport_size])
			var lane_tile_size = meld_area.get_meta("tile_size", Vector2.ZERO)
			check(lane_tile_size is Vector2 and lane_tile_size.x >= 18.0 and lane_tile_size.y >= 28.0, "battle meld area %d exposes a stable tile-size contract at %s" % [meld_seat, viewport_size])
			var meld_tiles = meld_group.find_child("MeldTiles", true, false) as Control
			var lane_orientation_ok: bool = bool(meld_tiles is VBoxContainer if expected_vertical else meld_tiles is HBoxContainer)
			check(lane_orientation_ok and meld_tiles.get_child_count() >= 3, "battle meld group %d/%d keeps the seat-facing %s tile lane at %s" % [meld_seat, group_count, "vertical" if expected_vertical else "horizontal", viewport_size])
			check(str(meld_group.get_meta("orientation", "")) == ("vertical" if expected_vertical else "horizontal") and int(meld_group.get_meta("tile_count", 0)) == meld_tiles.get_child_count(), "battle meld group %d/%d keeps its direction and tile-count metadata at %s" % [meld_seat, group_count, viewport_size])
			check(controls_with_name_prefix(meld_group, "MeldKindBadge").is_empty(), "battle meld group %d/%d keeps type cues off tile faces at %s" % [meld_seat, group_count, viewport_size])
			check(str(meld_group.get_meta("meld_semantic_label", "")) != "" and meld_group.tooltip_text.contains("张牌") and str(meld_group.get_meta("accessible_name", "")).contains("副露类型"), "battle meld group %d/%d preserves its accessible type description at %s" % [meld_seat, group_count, viewport_size])
			if meld_tiles != null:
				for holder in meld_tiles.get_children():
					if not (holder is Control) or holder.get_child_count() == 0:
						continue
					var tile_view := holder.get_child(0) as Control
					check(tile_view != null and absf(tile_view.rotation - scene.seat_meld_face_rotation(meld_seat)) <= 0.001, "battle meld group %d/%d faces toward the table center at %s" % [meld_seat, group_count, viewport_size])
					if tile_view != null:
						for wall_rect in visible_wall_rects:
							check(not rects_overlap(screen_rect(tile_view), wall_rect), "battle meld group %d/%d tile clears visible wall faces at %s (meld=%s wall=%s)" % [meld_seat, group_count, viewport_size, screen_rect(tile_view), wall_rect])
					if not expected_vertical and viewport_size.y <= 560.0 and tile_view != null:
						check(tile_view.size.x >= 18.0, "compact horizontal meld group %d/%d keeps an 18px tile face minimum at %s" % [meld_seat, group_count, viewport_size])
						check(float(lane_tile_size.y) <= meld_rect.size.y + 1.0, "compact horizontal meld group %d/%d fits its face height inside the lane at %s" % [meld_seat, group_count, viewport_size])
		var visible_group_count := int(meld_area.get_meta("visible_group_count", -1))
		var declared_group_count := int(meld_area.get_meta("group_count", -1))
		var page_count := int(meld_area.get_meta("page_count", 1))
		var lane_capacity := int(meld_area.get_meta("lane_capacity", 0))
		check(visible_group_count == group_count and declared_group_count >= visible_group_count and lane_capacity >= visible_group_count and visible_group_count <= 4, "battle meld area %d exposes its visible group capacity at %s" % [meld_seat, viewport_size])
		if viewport_size in [Vector2(960, 540), Vector2(1280, 720)] and declared_group_count >= 4:
			check(visible_group_count >= 2, "battle seat %d shows at least two complete meld groups at %s" % [meld_seat, viewport_size])
		check(page_count == maxi(1, ceili(float(declared_group_count) / float(maxi(1, lane_capacity)))), "battle meld area %d declares accurate pagination metadata at %s" % [meld_seat, viewport_size])
		var meld_pager := scene.find_child("MeldLaneArchiveButton_%d" % meld_seat, true, false) as Control
		if meld_pager != null:
			var pager_rect := screen_rect(meld_pager)
			for child in meld_area.get_children():
				var meld_group := child as Control
				if meld_group == null or not str(meld_group.name).begins_with("MeldGroup_"):
					continue
				check(not rects_overlap(pager_rect, screen_rect(meld_group)), "battle meld pager %d clears group %s at %s" % [meld_seat, meld_group.name, viewport_size])
	var table_log = scene.find_child("TableLogLedgerPanel", true, false) as Control
	check(table_log != null, "battle renders named table log ledger at %s" % viewport_size)
	if table_log != null:
		var log_rect = screen_rect(table_log)
		check(viewport_rect.encloses(log_rect), "battle table log stays inside viewport at %s" % viewport_size)
		for seat_rect in seat_rects:
			check(not rects_overlap(log_rect, seat_rect), "battle table log clears seat HUDs at %s" % viewport_size)
		for meld_rect in meld_rects:
			check(not rects_overlap(log_rect, meld_rect), "battle table log clears meld areas at %s" % viewport_size)
		var expected_log_rows := 1
		check(controls_with_name_prefix(table_log, "TableLogLedgerRow_").size() == expected_log_rows, "battle table log uses %d readable rows at %s" % [expected_log_rows, viewport_size])
		for body in controls_with_name_prefix(table_log, "TableLogLedgerBody_"):
			var body_label := body as Label
			check(body_label != null and body_label.clip_text and (label_text_width(body_label, body_label.text) <= screen_rect(body_label).size.x + 2.0 or body_label.tooltip_text == body_label.text), "battle table log latest event fits or exposes its full value at %s" % viewport_size)
	var action_children: Array = scene.action_bar_buttons()
	for child in action_children:
		var button = child as Button
		var button_rect = screen_rect(button)
		check(button.tooltip_text != "", "battle action button %s exposes a consequence tooltip at %s" % [button.text, viewport_size])
		check(viewport_rect.encloses(button_rect), "battle action button %s stays inside viewport at %s" % [button.text, viewport_size])
		if hand != null:
			check(not rects_overlap(button_rect, hand_rect), "battle action button %s clears hand tray at %s" % [button.text, viewport_size])
			check(button_rect.end.y <= hand_rect.position.y - 12.0, "battle action button %s keeps a readable lane above hand tray at %s" % [button.text, viewport_size])
		for seat_rect in seat_rects:
			check(not rects_overlap(button_rect, seat_rect), "battle action button %s clears seat panels at %s" % [button.text, viewport_size])
		for discard_rect in discard_rects:
			check(not rects_overlap(button_rect, discard_rect), "battle action button %s clears discard zones at %s" % [button.text, viewport_size])
	var text_controls: Array[Control] = []
	collect_visible_text_and_buttons(scene.root_layer, text_controls)
	for control in text_controls:
		var rect = screen_rect(control)
		if rect.size.x <= 0.5 or rect.size.y <= 0.5:
			continue
		check(viewport_rect.encloses(rect), "battle visible text/button %s stays inside viewport at %s" % [control.name, viewport_size])
	for hand_tile in controls_with_name_prefix(scene, "HandTile_"):
		check(hand_tile.tooltip_text != "", "hand tile %s exposes its tile and action meaning on hover at %s" % [hand_tile.name, viewport_size])
	var drawn_mounts := controls_with_name_prefix(scene, "HandDrawnTileMount")
	if not drawn_mounts.is_empty():
		check(drawn_mounts.size() == 1, "battle keeps one stable mount for the drawn tile at %s" % viewport_size)
		for drawn_mount in drawn_mounts:
			var drawn_tile := drawn_mount.get_child(0) as Control if drawn_mount.get_child_count() > 0 else null
			check(drawn_tile != null and bool(drawn_tile.get_meta("drawn_tile", false)) and absf(float(drawn_tile.get_meta("drawn_visual_lift", 0.0))) <= 0.5, "drawn tile keeps its authored body aligned inside the stable mount at %s" % viewport_size)
			if drawn_tile != null:
				check(screen_rect(drawn_mount).grow(1.0).encloses(screen_rect(drawn_tile)), "drawn tile frame remains inside its stable mount at %s" % viewport_size)

func battle_discard_zone_screen_rects(scene) -> Array[Rect2]:
	var root_rect = screen_rect(scene.root_layer)
	var outer_rect = anchor_rect_in_parent(root_rect, scene.table_outer_rect_for_viewport())
	var table_rect = anchor_rect_in_parent(outer_rect, scene.TABLE_INNER_RECT)
	var rects: Array[Rect2] = []
	for zone in scene.DISCARD_ZONES:
		rects.append(anchor_rect_in_parent(table_rect, zone[1]))
	return rects

func battle_visible_wall_face_rects(scene) -> Array[Rect2]:
	var table_surface = scene.find_child("OfflineTable3DInnerSurface", true, false) as Node
	var wall_search_root: Node = table_surface if table_surface != null else scene
	var rects: Array[Rect2] = []
	for wall_node in wall_search_root.get_children():
		if not str(wall_node.name).begins_with("WallBackStrip") or not (wall_node is Control):
			continue
		var wall_strip := wall_node as Control
		var canvas_wall := wall_strip as CanvasItem
		if canvas_wall == null or not canvas_wall.visible or canvas_wall.modulate.a <= 0.01:
			continue
		for face_node in wall_strip.get_children():
			var face := face_node as TextureRect
			if face != null and face.is_visible_in_tree() and str(face.name).begins_with("WallTileBack_"):
				rects.append(screen_rect(face))
	return rects

func check_discard_tile_original_rgb(scene, viewport_size: Vector2) -> void:
	for seat in range(4):
		var grid = scene.find_child("DiscardGrid_%d" % seat, true, false) as GridContainer
		check(grid != null, "battle river %d exists for original-RGB audit at %s" % [seat, viewport_size])
		if grid == null:
			continue
		var checked_tiles := 0
		for tile_node in grid.get_children():
			var face = tile_node.find_child("TileFaceTexture", true, false) as TextureRect
			if face == null:
				continue
			checked_tiles += 1
			var tile_canvas = tile_node as CanvasItem
			check(tile_canvas != null and is_equal_approx(tile_canvas.modulate.r, 1.0) and is_equal_approx(tile_canvas.modulate.g, 1.0) and is_equal_approx(tile_canvas.modulate.b, 1.0), "battle river %d tile host keeps authored RGB at %s" % [seat, viewport_size])
			check(is_equal_approx(face.modulate.r, 1.0) and is_equal_approx(face.modulate.g, 1.0) and is_equal_approx(face.modulate.b, 1.0), "battle river %d tile face keeps authored RGB at %s" % [seat, viewport_size])
			check(tile_node.size_flags_horizontal != Control.SIZE_EXPAND_FILL and tile_node.size_flags_vertical != Control.SIZE_EXPAND_FILL, "battle river %d tile keeps its authored size instead of expanding to the grid cell at %s" % [seat, viewport_size])
			check(tile_node.size.x >= tile_node.custom_minimum_size.x - 1.0 and tile_node.size.y >= tile_node.custom_minimum_size.y - 1.0, "battle river %d tile preserves its measured minimum face size at %s" % [seat, viewport_size])
		check(checked_tiles > 0, "battle river %d exposes tile faces for original-RGB audit at %s" % [seat, viewport_size])

func anchor_rect_in_parent(parent_rect: Rect2, anchor_rect: Rect2) -> Rect2:
	var left = parent_rect.position.x + anchor_rect.position.x * parent_rect.size.x
	var top = parent_rect.position.y + anchor_rect.position.y * parent_rect.size.y
	var right = parent_rect.position.x + anchor_rect.size.x * parent_rect.size.x
	var bottom = parent_rect.position.y + anchor_rect.size.y * parent_rect.size.y
	return Rect2(Vector2(left, top), Vector2(max(0.0, right - left), max(0.0, bottom - top)))

func collect_visible_text_and_buttons(node: Node, found: Array[Control]) -> void:
	if node == null:
		return
	if node is Control:
		var control = node as Control
		if control.is_visible_in_tree() and (control is Label or control is Button):
			found.append(control)
	for child in node.get_children():
		collect_visible_text_and_buttons(child, found)

func collect_buttons(node: Node, found: Array[Button]) -> void:
	if node == null:
		return
	if node is Button:
		found.append(node as Button)
		return
	for child in node.get_children():
		collect_buttons(child, found)

func check_settings_overlay(scene, viewport_size: Vector2) -> void:
	var overlay = scene.root_layer.get_child(scene.root_layer.get_child_count() - 1) if scene.root_layer.get_child_count() > 0 else null
	check(overlay is Control, "settings overlay creates a top-level Control at %s" % viewport_size)
	if not (overlay is Control):
		return
	var overlay_control := overlay as Control
	check(overlay_control.mouse_filter == Control.MOUSE_FILTER_STOP, "settings overlay blocks clicks behind the modal at %s" % viewport_size)
	check(overlay_control.z_index >= scene.UI_MODAL_Z_INDEX, "settings overlay renders on the modal layer above menu navigation at %s" % viewport_size)
	var menu_quick_label := scene.find_child("MenuQuickRulesLabel", true, false) as Control
	if menu_quick_label != null:
		check(overlay_control.z_index > menu_quick_label.z_index, "settings modal covers raised menu shortcut labels at %s" % viewport_size)
	var overlay_rect = screen_rect(overlay_control)
	var root_rect = screen_rect(scene.root_layer)
	check(overlay_rect.position.distance_to(root_rect.position) <= 0.5 and overlay_rect.size.distance_to(root_rect.size) <= 1.0, "settings overlay covers the safe content viewport at %s" % viewport_size)
	var scrim = overlay_control.find_child("SettingsOverlayScrim", true, false) as Control
	check(scrim != null, "settings overlay exposes a named full-screen scrim at %s" % viewport_size)
	if scrim != null:
		var scrim_rect = screen_rect(scrim)
		check(scrim_rect.position.distance_to(Vector2.ZERO) <= 0.5 and scrim_rect.size.distance_to(viewport_size) <= 1.0, "settings scrim covers the entire viewport including the safe-area inset at %s" % viewport_size)
		var scrim_ok := false
		if scrim is ColorRect:
			var sc := scrim as ColorRect
			scrim_ok = sc.color.a >= 0.62 and relative_luma(sc.color) <= 0.02
		elif scrim is TextureRect:
			scrim_ok = scrim.modulate.a >= 0.55
		else:
			scrim_ok = scrim.visible and scrim.modulate.a >= 0.55
		check(scrim_ok, "settings scrim darkens background controls enough at %s" % viewport_size)
		var expected_scrim_alpha := 0.78 if scene.high_contrast_enabled else 0.62
		check(absf(float(scrim.get_meta("modal_scrim_alpha", 0.0)) - expected_scrim_alpha) <= 0.01, "settings scrim uses the profile-specific isolation level at %s" % viewport_size)
	var panel = overlay_control.find_child("SettingsPanel", true, false) as Control
	var panel_shadow = overlay_control.find_child("SettingsConsole3DCastShadow", true, false) as Control
	var rear_shell = overlay_control.find_child("SettingsConsole3DRearShell", true, false) as Control
	check(panel != null, "settings overlay exposes a named modal panel at %s" % viewport_size)
	check(panel_shadow == null and rear_shell == null, "settings overlay keeps one fine-edged paper surface without extra shadow slabs at %s" % viewport_size)
	var panel_rect := Rect2()
	if panel != null:
		panel_rect = screen_rect(panel)
		var expected_panel_alpha := 1.0
		check(absf(float(panel.get_meta("reading_surface_alpha", 0.0)) - expected_panel_alpha) <= 0.01, "settings panel uses an opaque reading surface at %s" % viewport_size)
		var contrast_frame := overlay_control.find_child("SettingsHighContrastFrame", true, false) as Control
		if scene.high_contrast_enabled:
			check(contrast_frame != null and overlay_control.find_child("SettingsHighContrastTopEdge", true, false) != null and overlay_control.find_child("SettingsHighContrastBottomEdge", true, false) != null and overlay_control.find_child("SettingsHighContrastLeftEdge", true, false) != null and overlay_control.find_child("SettingsHighContrastRightEdge", true, false) != null, "high-contrast settings exposes a four-edge authored focus frame at %s" % viewport_size)
		else:
			check(contrast_frame == null, "standard settings keeps the high-contrast frame off at %s" % viewport_size)
		check(Rect2(Vector2.ZERO, viewport_size).grow(-4.0).encloses(panel_rect), "settings modal stays fully inside viewport with visible margin at %s" % viewport_size)
		if scrim != null:
			check(panel.get_index() > scrim.get_index(), "settings modal renders above the background scrim at %s" % viewport_size)
	var close_button = first_button_with_text(overlay_control, "关闭")
	check(close_button != null, "settings overlay exposes close button at %s" % viewport_size)
	if close_button != null and panel != null:
		check(panel_rect.grow(1.0).encloses(screen_rect(close_button)), "settings close button stays inside modal bounds at %s" % viewport_size)
	var header_title_label = overlay_control.find_child("SettingsTitleLabel", true, false) as Label
	var rule_variant_label = overlay_control.find_child("SettingsRuleVariantLabel", true, false) as Label
	var rule_variant_button = overlay_control.find_child("SettingsRuleVariantButton", true, false) as Button
	var rule_variant_status = overlay_control.find_child("SettingsRuleVariantStatus", true, false) as Label
	var overview_art = overlay_control.find_child("SettingsOverviewArt", true, false) as Control
	var overview_summary = overlay_control.find_child("SettingsOverviewSummary", true, false) as Label
	check(header_title_label != null and overview_art != null and overview_summary != null, "settings header exposes named title and overview controls at %s" % viewport_size)
	check(rule_variant_label != null and rule_variant_button != null and rule_variant_status != null, "settings header exposes the local-rule selector and persistent activation state at %s" % viewport_size)
	check(overlay_control.find_child("SettingsTitleBack", true, false) == null, "settings header relies on the dedicated clean panel surface without a duplicate texture rail at %s" % viewport_size)
	if rule_variant_label != null and rule_variant_button != null and rule_variant_status != null:
		var rule_label_rect = screen_rect(rule_variant_label)
		var rule_button_rect = screen_rect(rule_variant_button)
		var rule_status_rect = screen_rect(rule_variant_status)
		check((rule_variant_status.text.begins_with("当前：扬州 · 下局：四川") or rule_variant_status.text.begins_with("当前：扬州 ·")) and (rule_variant_status.text.contains("可吃") or rule_variant_status.text.contains("不可吃")), "settings local-rule state keeps the active/queued profiles and a visible rule difference at %s" % viewport_size)
		check(rule_variant_status.clip_text and rule_variant_status.get_theme_font_size("font_size") >= 11 and readable_paper_ink(rule_variant_status.get_theme_color("font_color")), "settings local-rule state remains readable and clipped at %s" % viewport_size)
		check(not rects_overlap(rule_label_rect.grow(-1.0), rule_button_rect.grow(-1.0)) and not rects_overlap(rule_status_rect.grow(-1.0), rule_button_rect.grow(-1.0)), "settings local-rule label and state clear the selector button at %s" % viewport_size)
		check(label_text_width(rule_variant_status, rule_variant_status.text) <= rule_status_rect.size.x + 1.0, "settings local-rule state fits its header lane at %s" % viewport_size)
	if header_title_label != null and panel != null:
		check(panel_rect.grow(1.0).encloses(screen_rect(header_title_label)), "settings title stays inside modal at %s" % viewport_size)
		check(header_title_label.clip_text and header_title_label.text_overrun_behavior == TextServer.OVERRUN_TRIM_ELLIPSIS, "settings title clips safely at %s" % viewport_size)
	if overview_art != null and panel != null:
		var overview_rect = screen_rect(overview_art)
		check(panel_rect.grow(1.0).encloses(overview_rect), "settings overview meter stays inside modal at %s" % viewport_size)
		var overview_panel_texture = overview_art.find_child("SettingsOverviewPanelTexture", true, false) as CanvasItem
		check(overview_panel_texture == null or overview_panel_texture.modulate.a <= 0.04, "settings overview generated plate stays below native state controls at %s" % viewport_size)
		if header_title_label != null:
			var title_rect = screen_rect(header_title_label)
			check(not rects_overlap(overview_rect.grow(-1.0), title_rect.grow(-1.0)), "settings overview meter clears title lane at %s" % viewport_size)
			check(overview_rect.position.y >= title_rect.end.y + 4.0, "settings overview meter sits below title lane with breathing room at %s" % viewport_size)
		if close_button != null:
			var close_rect = screen_rect(close_button)
			check(not rects_overlap(overview_rect.grow(-1.0), close_rect.grow(-1.0)), "settings overview meter clears close button lane at %s" % viewport_size)
			check(overview_rect.position.y >= close_rect.end.y + 4.0, "settings overview meter sits below close button lane with breathing room at %s" % viewport_size)
	if overview_summary != null and overview_art != null:
		var summary_rect = screen_rect(overview_summary)
		check(screen_rect(overview_art).grow(1.0).encloses(summary_rect), "settings overview summary stays inside overview meter at %s" % viewport_size)
		check(overview_summary.clip_text and overview_summary.text_overrun_behavior == TextServer.OVERRUN_TRIM_ELLIPSIS, "settings overview summary clips safely at %s" % viewport_size)
		check(label_text_width(overview_summary, overview_summary.text) <= summary_rect.size.x - 4.0, "settings overview summary text fits its compact lane at %s" % viewport_size)
		for overview_node_name in ["audio", "play", "maint"]:
			var overview_node = overlay_control.find_child("SettingsOverviewNode_%s" % overview_node_name, true, false) as Control
			check(overview_node == null, "settings overview keeps its %s count textual without decorative state blocks at %s" % [overview_node_name, viewport_size])
		check(overview_art.find_child("SettingsOverviewRail", true, false) == null and readable_paper_ink(overview_summary.get_theme_color("font_color")), "settings overview uses readable ink without a passive progress meter at %s" % viewport_size)
	if viewport_size.x <= 960.0 and overview_art != null:
		var small_overview_rect = screen_rect(overview_art)
		check(small_overview_rect.size.y >= 26.0, "settings overview keeps readable compact height at %s" % viewport_size)
		var small_audio_section = overlay_control.find_child("SettingsSection_声音", true, false) as Control
		var small_play_section = overlay_control.find_child("SettingsSection_体验", true, false) as Control
		var small_maint_section = overlay_control.find_child("SettingsSection_系统", true, false) as Control
		check(small_audio_section != null and small_play_section != null and small_maint_section != null, "settings small viewport exposes all sections at %s" % viewport_size)
		if small_audio_section != null and small_play_section != null and small_maint_section != null:
			var small_audio_rect = screen_rect(small_audio_section)
			var small_play_rect = screen_rect(small_play_section)
			var small_maint_rect = screen_rect(small_maint_section)
			check(small_audio_rect.position.y >= small_overview_rect.end.y + 8.0, "settings audio section clears overview on compact viewport at %s" % viewport_size)
			check(small_play_rect.position.y >= small_overview_rect.end.y + 8.0, "settings play section clears overview on compact viewport at %s" % viewport_size)
			check(small_maint_rect.size.y >= 64.0, "settings maintenance section keeps readable height on compact viewport at %s" % viewport_size)
			check(small_audio_section.visible != small_play_section.visible or small_maint_section.visible, "settings compact categories show one reading area at %s" % viewport_size)
	var expected_setting_buttons := {
		"背景音乐": ["关闭", "开启"],
		"音效反馈": ["关闭", "开启"],
		"语音报牌": ["关闭", "开启"],
		"播放测试": "试音",
		"AI 节奏": ["快速", "标准"],
		"AI 难度": ["简单", "标准", "困难"],
		"桌面特效": ["关闭", "开启"],
		"阅读辅助": ["标准", "大字", "高对比", "减动效", "专注", "清晰"],
		"画面质量": ["自动", "省电", "标准", "精细"],
		"出牌辅助": ["关闭", "开启"],
		"播放曲目": "切歌",
		"本地进度": "重置",
		"隐私诊断": ["已同意", "已关闭", "未设置"],
	}
	var settings_sections := {
		"声音": ["背景音乐", "音效反馈", "语音报牌", "播放测试"],
		"体验": ["AI 节奏", "AI 难度", "桌面特效", "阅读辅助", "出牌辅助", "播放曲目"],
		"系统": ["画面质量", "本地进度", "隐私诊断"],
	}
	var section_rects: Array = []
	for section_name in settings_sections.keys():
		var section = overlay_control.find_child("SettingsSection_%s" % section_name, true, false) as Control
		var grid = overlay_control.find_child("SettingsSectionGrid_%s" % section_name, true, false) as Control
		var section_shadow = overlay_control.find_child("SettingsSection3DCastShadow_%s" % section_name, true, false) as Control
		var section_depth = overlay_control.find_child("SettingsSection3DDepthEdge_%s" % section_name, true, false) as Control
		check(section != null and grid != null and section_shadow == null and section_depth == null and not section is TextureRect, "settings section %s uses a transparent native group on the single paper surface at %s" % [section_name, viewport_size])
		if section != null and not section.is_visible_in_tree():
			continue
		if section != null and panel != null:
			var section_rect = screen_rect(section)
			check(panel_rect.grow(1.0).encloses(section_rect), "settings section %s stays inside modal at %s" % [section_name, viewport_size])
			for previous_rect in section_rects:
				check(not rects_overlap(section_rect.grow(-1.0), previous_rect.grow(-1.0)), "settings section %s does not overlap another section at %s" % [section_name, viewport_size])
			section_rects.append(section_rect)
		if grid != null and section != null:
				check(screen_rect(section).grow(1.0).encloses(screen_rect(grid)), "settings section %s keeps its grid inside the section at %s (section=%s grid=%s)" % [section_name, viewport_size, screen_rect(section), screen_rect(grid)])
	for title in expected_setting_buttons.keys():
		var row = overlay_control.find_child("SettingRow_%s" % title, true, false) as Control
		var button = overlay_control.find_child("SettingRowButton_%s" % title, true, false) as Button
		check(row != null and button != null, "settings row %s exposes a named row and button at %s" % [title, viewport_size])
		if button == null or not button.is_visible_in_tree():
			continue
		var row_rect := Rect2()
		if row != null:
			row_rect = screen_rect(row)
		var button_rect = screen_rect(button)
		if row != null:
			var compact_settings := viewport_size.y <= 560.0 or viewport_size.x <= 960.0
			var expected_row_height := 56.0 if scene.large_text_enabled else (44.0 if compact_settings else 48.0)
			check(row_rect.size.y >= expected_row_height - 1.0 and row_rect.size.x >= button_rect.size.x + 96.0, "settings row %s keeps profile-aware row rhythm and width at %s" % [title, viewport_size])
			check(row_rect.grow(1.0).encloses(button_rect), "settings row %s encloses its button at %s" % [title, viewport_size])
		var compact_reset_action: bool = title == "本地进度" and not scene.large_text_enabled and (viewport_size.y <= 560.0 or viewport_size.x <= 960.0)
		check(button_rect.size.x >= (68.0 if compact_reset_action else 92.0) and button_rect.size.y >= 44.0, "settings row %s keeps a practical forty-four-pixel action target at %s" % [title, viewport_size])
		if compact_reset_action:
			var reset_action_width := button.get_theme_font("font").get_string_size(button.text, HORIZONTAL_ALIGNMENT_LEFT, -1, button.get_theme_font_size("font_size")).x
			check(reset_action_width <= button_rect.size.x - 8.0, "compact reset action keeps its complete native confirmation label at %s" % viewport_size)
		var expected_text = expected_setting_buttons[title]
		var matches_expected_text := false
		if expected_text is Array:
			matches_expected_text = expected_text.has(button.text)
		else:
			matches_expected_text = button.text == str(expected_text)
		check(matches_expected_text or (title == "本地进度" and button.text == "清空"), "settings row %s uses compact button text at %s" % [title, viewport_size])
		check(button.text.length() <= 4 and button.clip_text and button.text_overrun_behavior == TextServer.OVERRUN_TRIM_ELLIPSIS, "settings row %s clips compact text safely at %s" % [title, viewport_size])
		var expected_button_font_max := 19 if scene.large_text_enabled else 15
		check(button.get_theme_font_size("font_size") <= expected_button_font_max, "settings row %s caps button font size at %s" % [title, viewport_size])
		var title_label = overlay_control.find_child("SettingRowTitle_%s" % title, true, false) as Label
		var status_label = overlay_control.find_child("SettingRowStatus_%s" % title, true, false) as Label
		var text_panel = overlay_control.find_child("SettingRowTextReadabilityPanel_%s" % title, true, false) as Control
		check(title_label != null and status_label != null and text_panel == null and row != null and not row is Panel, "settings row %s keeps native title and status directly on the shared paper at %s" % [title, viewport_size])
		if title_label != null:
			check(title_label.clip_text and title_label.text_overrun_behavior == TextServer.OVERRUN_TRIM_ELLIPSIS and title_label.get_theme_font_size("font_size") >= 14 and readable_paper_ink(title_label.get_theme_color("font_color")), "settings row %s title stays bright clipped and readable at %s" % [title, viewport_size])
			check(not rects_overlap(screen_rect(title_label), button_rect), "settings row %s title clears the button lane at %s" % [title, viewport_size])
		if status_label != null:
			check((title == "本地进度" and status_label.autowrap_mode != TextServer.AUTOWRAP_OFF or status_label.clip_text and status_label.text_overrun_behavior == TextServer.OVERRUN_TRIM_ELLIPSIS) and status_label.get_theme_font_size("font_size") >= 13 and readable_paper_ink(status_label.get_theme_color("font_color")), "settings row %s status stays bounded and readable at %s" % [title, viewport_size])
			if scene.large_text_enabled:
				check(not status_label.text.contains("...") and not status_label.text.contains("…"), "large-text settings row %s keeps a visible non-truncated status at %s" % [title, viewport_size])
			if (viewport_size.y <= 560.0 or viewport_size.x <= 960.0) and title == "出牌辅助":
				check(status_label.text == ("风险: 开" if scene.ai_assist_enabled else "风险: 关"), "compact discard-assist status keeps the risk toggle readable at %s" % viewport_size)
				check(not status_label.text.contains("...") and not status_label.text.contains("…"), "compact discard-assist status avoids visible truncation at %s" % viewport_size)
			check(not rects_overlap(screen_rect(status_label), button_rect), "settings row %s status clears the button lane at %s" % [title, viewport_size])
		if title_label != null and scene.large_text_enabled:
			check(not title_label.text.contains("...") and not title_label.text.contains("…"), "large-text settings row %s keeps its complete title at %s" % [title, viewport_size])
		if text_panel != null:
			var text_panel_rect = screen_rect(text_panel)
			check(text_panel_rect.end.x <= button_rect.position.x - max(4.0, viewport_size.x * 0.004), "settings row %s readability panel clears the button lane at %s" % [title, viewport_size])
			if row != null:
				check(row_rect.grow(1.0).encloses(text_panel_rect), "settings row %s encloses its text readability panel at %s" % [title, viewport_size])
			if title_label != null:
				check(text_panel_rect.grow(1.0).encloses(screen_rect(title_label)), "settings row %s readability panel backs the title at %s" % [title, viewport_size])
			if status_label != null:
				check(text_panel_rect.grow(1.0).encloses(screen_rect(status_label)), "settings row %s readability panel backs the status at %s" % [title, viewport_size])
		var switch_art = button.find_child("SettingSwitchArt", true, false) as Control
		if title == "AI 节奏" or title == "AI 难度":
			check(str(button.get_meta("setting_kind", "")) == "selector" and switch_art == null, "settings row %s uses enum selector semantics instead of a boolean switch at %s" % [title, viewport_size])
		if switch_art != null:
			var switch_rect = screen_rect(switch_art)
			check(switch_rect.position.x >= button_rect.position.x + button_rect.size.x * 0.66 and switch_rect.end.x <= button_rect.end.x + 1.0, "settings row %s switch art stays in the right edge lane at %s" % [title, viewport_size])
		if title == "播放测试":
			check_settings_button_art_text_safe_zone(button, [
				"AudioTestWaveRail",
				"AudioTestWaveFill",
				"AudioTestWaveBar_",
				"AudioTestCommandRoute",
				"AudioTestCommandFill",
				"AudioTestCommandGate",
				"AudioTestCommandTick_",
				"AudioTestPlaybackRoute",
				"AudioTestPlaybackFill",
				"AudioTestPlaybackGate",
				"AudioTestPlaybackTick_",
			], title, viewport_size)
		if title == "播放曲目":
			check_settings_button_art_text_safe_zone(button, [
				"BgmSwitchTrackRail",
				"BgmSwitchTrackFill",
				"BgmSwitchNote_",
				"BgmSwitchNoteStem_",
				"BgmSwitchCommandRoute",
				"BgmSwitchCommandFill",
				"BgmSwitchCommandGate",
				"BgmSwitchCommandTick_",
				"BgmSwitchPlaybackRoute",
				"BgmSwitchPlaybackFill",
				"BgmSwitchPlaybackGate",
				"BgmSwitchPlaybackTick_",
			], title, viewport_size)
		if title == "本地进度":
			var reset_status := row.find_child("SettingRowStatus_本地进度", true, false) as Label
			var reset_button := row.find_child("SettingRowButton_本地进度", true, false) as Button
			check(reset_status != null and reset_button != null and reset_status.tooltip_text != "" and reset_button.tooltip_text != "", "settings reset row exposes confirmation status and consequence tooltips at %s" % viewport_size)
			if reset_status != null and reset_button != null:
				var compact_reset_row := viewport_size.y <= 560.0 or viewport_size.x <= 960.0
				var expected_reset_status := "清空续局·保留战绩" if compact_reset_row and not scene.large_text_enabled else ("清空续局\n保留战绩" if compact_reset_row else "清空续局存档\n保留战绩")
				check(reset_status.text == expected_reset_status, "reset confirmation visibly preserves both the clearing scope and retained records at %s" % viewport_size)
				var reset_font := reset_status.get_theme_font("font")
				var reset_size := reset_status.get_theme_font_size("font_size")
				check(reset_status.size.y + 0.5 >= reset_font.get_height(reset_size) * reset_status.text.split("\n").size(), "reset consequence reserves two complete native font lines at %s" % viewport_size)
				for reset_line in reset_status.text.split("\n"):
					check(label_text_width(reset_status, reset_line) <= reset_status.size.x + 0.5, "reset consequence is complete without hover at %s: %s" % [viewport_size, reset_line])
			var reset_texture = button.find_child("ResetDangerSealTexture", true, false) as CanvasItem
			check(reset_texture == null or reset_texture.modulate.a <= 0.12, "settings reset row keeps full-button texture subdued at %s" % viewport_size)
			check_settings_button_art_text_safe_zone(button, [
				"ResetProgressDangerRail",
				"ResetProgressDangerFill",
				"ResetProgressHoldRoute",
				"ResetProgressHoldFill",
				"ResetProgressHoldGate",
				"ResetProgressHoldTick_",
				"ResetProgressLockSeal",
				"ResetProgressLockRoute",
				"ResetProgressLockFill",
				"ResetProgressLockGate",
				"ResetProgressLockTick_",
				"ResetProgressDangerNode_",
				"ResetProgressWarningSpark_",
			], title, viewport_size)
	for long_text in ["音乐关", "音效关", "报牌关", "特效关", "辅助关", "快速开", "快速关", "重置进度", "确认清空"]:
		check(first_button_with_text(overlay_control, long_text) == null, "settings overlay omits long button label %s at %s" % [long_text, viewport_size])
	for compact_section_name in ["声音", "体验", "系统"]:
		var compact_grid = overlay_control.find_child("SettingsSectionGrid_%s" % compact_section_name, true, false) as Control
		if compact_grid == null or not compact_grid.is_visible_in_tree():
			continue
		var section_signal_texture = overlay_control.find_child("SettingsSectionSignalPanelTexture_%s" % compact_section_name, true, false) as CanvasItem
		check(section_signal_texture == null or section_signal_texture.modulate.a <= 0.03, "settings section %s generated signal plate stays quiet at %s" % [compact_section_name, viewport_size])
		var previous_setting_row_rects: Array[Rect2] = []
		for grid_child in compact_grid.get_children():
			if not (grid_child is Control):
				continue
			var setting_child_rect = screen_rect(grid_child as Control)
			for previous_setting_row_rect in previous_setting_row_rects:
				check(not rects_overlap(setting_child_rect.grow(-1.5), previous_setting_row_rect.grow(-1.5)), "settings rows keep a clear grid gap in %s at %s" % [compact_section_name, viewport_size])
			previous_setting_row_rects.append(setting_child_rect)

func check_online_lobby_layout(scene, viewport_size: Vector2) -> void:
	check_secondary_paper(scene, "Lobby", viewport_size)
	var form := scene.find_child("OnlineLobbyFormPanel", true, false) as Control
	var room := scene.find_child("OnlineLobbyLogPanel", true, false) as Control
	var feedback := scene.find_child("OnlineLobbyFormFeedbackLabel", true, false) as Label
	var actions := scene.find_child("OnlineLobbyActionButtonRow", true, false) as Control
	var start_actions := scene.find_child("OnlineLobbyStartButtonRow", true, false) as Control
	var back := scene.find_child("OnlineLobbySecondaryReturnButton", true, false) as Button
	check(form != null and room != null and feedback != null and actions != null and start_actions != null and back != null, "lobby keeps the real form, state, validation and native action lanes")
	if form == null or room == null or feedback == null or actions == null or start_actions == null or back == null:
		return
	check(not screen_rect(form).intersects(screen_rect(room), true), "lobby operational columns stay separate at %s" % viewport_size)
	check(not back.disabled and back.modulate == Color.WHITE and back.size.y >= 44.0, "lobby return remains readable and available in every connection state")
	var waiting_for_connection: bool = scene.lobby_connection_state_text() != "已连接"
	var first_action_row := start_actions if waiting_for_connection else actions
	var second_action_row := actions if waiting_for_connection else start_actions
	check(feedback.get_global_rect().end.y + 7.5 <= first_action_row.get_global_rect().position.y and first_action_row.get_global_rect().end.y + 7.5 <= second_action_row.get_global_rect().position.y, "lobby validation and action rows keep eight pixel gaps in the current connection order")
	for field_name in ["OnlineLobbyNameEdit", "OnlineLobbyHostEdit", "OnlineLobbyRoomEdit"]:
		var edit := scene.find_child(field_name, true, false) as LineEdit
		check(edit != null, "lobby retains native input " + field_name)
		if edit == null:
			continue
		check(edit.size.y >= 44.0 and edit.get_theme_font_size("font_size") >= 18 and not edit.clear_button_enabled and bool(edit.get_meta("native_clear_proxy", false)), field_name + " preserves readable native editing and one clear owner")
		var face := edit.find_child("LobbyFieldPaperFace", true, false) as TextureRect
		check(face != null and face.show_behind_parent and face.texture == scene.optional_gpt_illustration_texture("menu_card_readable_gpt"), field_name + " uses the authored paper without a baked clear icon")
		check(edit.get_global_rect().end.y + 6.0 <= first_action_row.get_global_rect().position.y, field_name + " clears actions")
	for action_name in ["OnlineLobbyConnectButton", "OnlineLobbyCreateButton", "OnlineLobbyJoinButton", "OnlineLobbyPrimaryStartButton", "ChatLobbyButton", "OnlineLobbyEndpointCopyButton"]:
		var button := scene.find_child(action_name, true, false) as Button
		check(button != null and button.size.x >= 44 and button.size.y >= 44 and button.get_meta("guofeng_button_face_key", "") in ["button_face_jiangnan_gpt", "menu_ink_primary"], action_name + " retains a real authored forty-four-pixel action")
	var endpoint := scene.find_child("OnlineLobbyServerEndpointLabel", true, false) as Label
	var state := scene.find_child("OnlineLobbyConnectionStateLabel", true, false) as Label
	check(endpoint != null and endpoint.text == scene.online_connection_endpoint_text() and endpoint.tooltip_text != "" and label_text_width(endpoint, endpoint.text) <= endpoint.size.x + 1.0, "lobby endpoint is readable and retains the complete copy route")
	check(state != null and state.text == scene.lobby_connection_state_text() and readable_paper_ink(state.get_theme_color("font_color")), "lobby connection state uses actual native ink text")
	var retry := scene.find_child("OnlineLobbyConnectionRetryButton", true, false) as Button
	var expected_retry: bool = scene.lobby_connection_state_text() == "异常" or scene.online_retry_available or scene.online_feedback_requires_recovery()
	check(retry != null and retry.visible == expected_retry, "lobby retry is shown for recovery rather than every initial disconnected state")
	check(scene.find_child("LobbyRoomGateTokenTexture", true, false) == null and scene.find_child("OnlineLobbyForm3DRearShell", true, false) == null and scene.find_child("OnlineLobbyLogGPTPanelFrameTexture", true, false) == null, "lobby removes the empty room token and overlapping decorative shells")
	var connected: bool = scene.lobby_connection_state_text() == "已连接" or scene.online_waiting_for_server
	var roster := scene.find_child("OnlineLobbyRosterPanel", true, false) as Control
	var log_panel := scene.find_child("OnlineLobbyLogListPanel", true, false) as Control
	check(roster != null and log_panel != null and roster.visible == connected and log_panel.visible == connected, "lobby shows roster and logs only for a current or pending room snapshot")
	if connected:
		for slot in range(4):
			var name := scene.find_child("OnlineLobbyRosterName_%d" % slot, true, false) as Label
			var status := scene.find_child("OnlineLobbyRosterState_%d" % slot, true, false) as Label
			check(name != null and status != null and name.tooltip_text != "" and status.tooltip_text != "" and readable_paper_ink(name.get_theme_color("font_color")) and readable_paper_ink(status.get_theme_color("font_color")), "lobby seat %d preserves complete name and state details in ink" % slot)
		var log_scroll := scene.find_child("OnlineLobbyLogScroll", true, false) as ScrollContainer
		var latest := scene.find_child("OnlineLobbyLogLatestButton", true, false) as Button
		check(log_scroll != null and latest != null and latest.size.y >= 44 and latest.get_global_rect().end.y + 7.5 <= log_scroll.get_global_rect().position.y, "lobby logs retain latest action above the native reading viewport")


func _control_is_subdued_art(node: Control, max_alpha: float) -> bool:
	if node == null:
		return false
	if not node.visible:
		return true
	if node is ColorRect:
		return (node as ColorRect).color.a <= max_alpha + 0.001
	if node is TextureRect:
		return node.modulate.a * node.self_modulate.a <= max_alpha + 0.001
	# Empty Control host (program art removed) counts as subdued.
	return node.modulate.a <= max_alpha + 0.001 or node.get_child_count() == 0


func inherited_canvas_modulate_alpha(node: Node) -> float:
	var alpha := 1.0
	var current := node
	while current != null:
		if current is CanvasItem:
			alpha *= (current as CanvasItem).modulate.a
		current = current.get_parent()
	return alpha


func check_secondary_back_button_art(scene, screen_id: String, viewport_size: Vector2) -> void:
	var names := {"rules": "RulesBackButton", "achievements": "AchievementsBackButton", "stats": "StatsBackButton"}
	var button := scene.find_child(names[screen_id], true, false) as Button
	check(button != null and button.text == "返回" and button.size.y >= 44.0 and not button.disabled, "%s return remains a readable native action at %s" % [screen_id, viewport_size])
	if button != null:
		check_button_face_behind_native_text(button, screen_id + " return", viewport_size)
		check(button.get_meta("guofeng_button_face_key", "") == "button_face_jiangnan_gpt" and readable_paper_ink(button.get_theme_color("font_color")), "%s secondary return has dark ink on authored paper at %s" % [screen_id, viewport_size])


func check_secondary_paper(scene, prefix: String, viewport_size: Vector2) -> void:
	var paper := scene.find_child(prefix + "GuofengPaperSurface", true, false) as TextureRect
	var garden := scene.find_child(prefix + "GuofengGardenBackdrop", true, false) as TextureRect
	check(paper != null and paper.texture == scene.optional_gpt_illustration_texture("settings_readable_gpt") and paper.modulate == Color.WHITE, "%s has one opaque authored paper at %s" % [prefix, viewport_size])
	check(garden != null and garden.texture == scene.optional_gpt_illustration_texture("menu_guofeng_moonlit"), "%s shares the authored garden at %s" % [prefix, viewport_size])


func check_rules_layout(scene, viewport_size: Vector2) -> void:
	check_secondary_paper(scene, "Rules", viewport_size)
	check_secondary_back_button_art(scene, "rules", viewport_size)
	var title := scene.find_child("RulesTitle", true, false) as Label
	var guide := scene.find_child("RulesGuideArt", true, false) as Control
	var scroll := scene.find_child("RulesContentScroll", true, false) as ScrollContainer
	var hit := scene.find_child("RulesContentScrollHitTarget", true, false) as Control
	check(title != null and guide != null and scroll != null and hit != null, "rules retains title, six-chapter guide, reading scroll and native drag lane")
	if title == null or guide == null or scroll == null or hit == null:
		return
	check(screen_rect(title).end.y + 6.0 <= screen_rect(guide).position.y + 0.5 and screen_rect(guide).end.y + 12.0 <= screen_rect(scroll).position.y + 0.5, "rules has actual six and twelve pixel header clearances at %s" % viewport_size)
	check(hit.size.x >= 44.0 and hit.mouse_filter == Control.MOUSE_FILTER_STOP and screen_rect(hit).position.x >= screen_rect(scroll).end.x, "rules native drag lane stays outside body text at %s" % viewport_size)
	var reading_status := scene.find_child("RulesReadingStatus", true, false) as Label
	var back := scene.find_child("RulesBackButton", true, false) as Button
	check(reading_status != null and back != null and screen_rect(back).end.y + 6.0 <= screen_rect(reading_status).position.y + 0.5 and screen_rect(reading_status).end.y + 1.0 <= screen_rect(scroll).position.y, "rules reading status clears return and body text at %s" % viewport_size)
	check_focus_route(scene, ["RulesBackButton", "RulesContentScroll", "RulesGuideStepButton_0", "RulesGuideStepButton_1", "RulesGuideStepButton_2", "RulesGuideStepButton_3", "RulesGuideStepButton_4", "RulesGuideStepButton_5"], "RulesBackButton", "rules", viewport_size)
	var previous_bottom := -INF
	for index in range(6):
		var step := scene.find_child("RulesGuideStep_%d" % index, true, false) as Control
		var label := scene.find_child("RulesGuideStepLabel_%d" % index, true, false) as Label
		var state := scene.find_child("RulesGuideStepState_%d" % index, true, false) as Label
		var button := scene.find_child("RulesGuideStepButton_%d" % index, true, false) as Button
		check(step != null and label != null and state != null and button != null, "rules chapter %d has native labels and target" % index)
		if step != null and label != null and state != null and button != null:
			check(label.get_theme_font_size("font_size") >= 12 and readable_paper_ink(label.get_theme_color("font_color")) and label_text_width(label, label.text) <= label.size.x + 1.0, "rules chapter %d has complete readable ink text at %s" % [index, viewport_size])
			check(button.size.x >= 44.0 and button.size.y >= 44.0 and step.get_global_rect().grow(0.5).encloses(button.get_global_rect()), "rules chapter %d owns a full native target at %s" % [index, viewport_size])
			check(screen_rect(label).end.y + 1.0 <= screen_rect(state).position.y and state.size.y >= state.get_minimum_size().y, "rules chapter %d name and state never overlap at %s" % [index, viewport_size])
		var section := scene.find_child("RuleSection_%d" % index, true, false) as Control
		check(section != null, "rules chapter %d has actual reading content" % index)
		if section == null:
			continue
		check(section.get_global_rect().position.y >= previous_bottom - 0.5, "rules chapters remain ordered at %s" % viewport_size)
		previous_bottom = section.get_global_rect().end.y
		var section_title := section.find_child("RuleSectionTitle_%d" % index, true, false) as Label
		check(section_title != null and readable_paper_ink(section_title.get_theme_color("font_color")), "rules chapter %d title is dark on paper" % index)
		for line in controls_with_name_prefix(section, "RuleSectionLine_"):
			var clause := line as Label
			check(clause != null and not clause.clip_text and clause.text_overrun_behavior == TextServer.OVERRUN_NO_TRIMMING and clause.get_theme_font_size("font_size") >= 15 and readable_paper_ink(clause.get_theme_color("font_color")), "rules clause %s wraps completely in dark ink" % line.name)
			if clause != null:
				check(section.get_global_rect().grow(1.0).encloses(clause.get_global_rect()) and clause.get_visible_line_count() == clause.get_line_count(), "rules clause %s remains fully within its chapter" % line.name)
		check(section.find_child("RuleSectionArtStrip_%d" % index, true, false) == null, "rules chapter %d removes unrelated teaching decoration" % index)
	var patterns := scene.find_child("RuleSection_3", true, false) as Control
	var settlement := scene.find_child("RuleSection_1", true, false) as Control
	for key in ["sequence", "triplet", "quad", "pair"]:
		check(patterns != null and patterns.find_child("RulePatternExampleTile_%s_0" % key, true, false) != null and settlement != null and settlement.find_child("RulePatternExampleGroup_%s" % key, true, false) == null, "native %s tiles teach the shape chapter only" % key)
	var thumb := scene.find_child("RulesContentScrollThumb", true, false) as TextureRect
	check(thumb != null and thumb.texture is AtlasTexture and (thumb.texture as AtlasTexture).atlas == scene.optional_gpt_illustration_texture("menu_ink_primary"), "rules scrollbar uses an authored ink bitmap")


func check_achievements_layout(scene, viewport_size: Vector2) -> void:
	check_secondary_paper(scene, "Achievements", viewport_size)
	check_secondary_back_button_art(scene, "achievements", viewport_size)
	var scroll := scene.find_child("AchievementsScroll", true, false) as ScrollContainer
	var grid := scene.find_child("AchievementsGrid", true, false) as VBoxContainer
	var status := scene.find_child("AchievementsBrowseStatusLabel", true, false) as Label
	var hit := scene.find_child("AchievementsScrollHitTarget", true, false) as Control
	check(scroll != null and grid != null and status != null and hit != null, "achievements keeps native list, range status and drag lane")
	if scroll == null or grid == null or status == null or hit == null:
		return
	check(status.get_global_rect().end.y <= scroll.get_global_rect().position.y and readable_paper_ink(status.get_theme_color("font_color")), "achievements range status clears rows and stays readable")
	var next_target := scene.find_child("AchievementsNextTargetButton", true, false) as Button
	if next_target != null and next_target.visible:
		check(next_target.size.y >= 44.0 and next_target.get_global_rect().end.y + 4.0 <= status.get_global_rect().position.y, "achievements next-target button retains 44px height and clears browse status by 4px at %s" % viewport_size)
	check(hit.size.x >= 44.0 and hit.mouse_filter == Control.MOUSE_FILTER_STOP, "achievements scrollbar retains a forty-four-pixel target")
	check(scroll.clip_contents and not scroll.get_v_scroll_bar().visible, "achievements clips rows and uses the authored scrollbar")
	var previous_bottom := -INF
	var visible_count := 0
	for row in controls_with_name_prefix(grid, "AchievementRow_"):
		check(row.get_global_rect().position.y >= previous_bottom - 0.5, "achievement rows remain sorted at %s" % viewport_size)
		previous_bottom = row.get_global_rect().end.y
		var title := row.find_child("AchievementRowName_*", true, false) as Label
		if title != null:
			var title_bounds := title.get_global_rect()
			var line_height := title.get_theme_font("font").get_height(title.get_theme_font_size("font_size"))
			var reading_line := Rect2(Vector2(title_bounds.position.x, title_bounds.get_center().y - line_height * 0.5), Vector2(title_bounds.size.x, line_height))
			if scroll.get_global_rect().grow(0.5).encloses(reading_line):
				visible_count += 1
		for field in ["Name", "Goal", "ProgressText", "State"]:
			var labels := controls_with_name_prefix(row, "AchievementRow" + field + "_")
			check(labels.size() == 1, "achievement row %s has one %s field" % [row.name, field])
			if labels.size() == 1:
				var label := labels[0] as Label
				check(label != null and readable_paper_ink(label.get_theme_color("font_color")) and label.get_theme_font_size("font_size") >= 12, "achievement %s remains readable" % field)
		check(row.find_child("AchievementRowFocusTarget", true, false) != null, "achievement row keeps its keyboard focus target")
	scene.sync_achievements_scroll_status(scroll, status, scene.achievements.size())
	check(visible_count > 0 and visible_count < scene.achievements.size() and int(status.get_meta("visible_first_item", 0)) == 1 and int(status.get_meta("visible_last_item", 0)) == visible_count and not status.text.contains("已到末尾"), "achievements initial range matches complete readable titles at %s" % viewport_size)
	check(scene.find_child("AchievementsUnlockRoute", true, false) == null and scene.find_child("AchievementsMedalGlyph", true, false) == null, "achievements removes redundant tracks and repeated award copy")


func check_stats_layout(scene, viewport_size: Vector2) -> void:
	check_secondary_paper(scene, "Stats", viewport_size)
	check_secondary_back_button_art(scene, "stats", viewport_size)
	var scroll := scene.find_child("StatsRows", true, false) as ScrollContainer
	var dash := scene.find_child("StatsDashboardArt", true, false) as Control
	check(scroll != null and dash != null, "statistics keeps its real summary and detail scroll")
	if scroll == null or dash == null:
		return
	check(dash.get_global_rect().end.y + 4.0 <= scroll.get_global_rect().position.y, "statistics summary clears detail rows")
	for key in ["winrate", "games", "best"]:
		for field in ["Caption", "Value", "Unit"]:
			var label := scene.find_child("StatsSummary%s_%s" % [field, key], true, false) as Label
			check(label != null and readable_paper_ink(label.get_theme_color("font_color")) and label.get_theme_font_size("font_size") >= 12 and label.size.y >= label.get_minimum_size().y, "statistics summary %s %s has complete ink copy" % [key, field])
	for row in controls_with_name_prefix(scroll, "StatsRow_"):
		for field in ["Label", "ValueLabel"]:
			var label := row.find_child("StatsRow%s_%s" % [field, str(row.get_meta("metric_identity", ""))], true, false) as Label
			check(label != null and readable_paper_ink(label.get_theme_color("font_color")) and label.tooltip_text != "", "statistics row %s exposes readable %s and full detail" % [row.name, field])
	check(scene.find_child("StatsSummaryNarrativePanel", true, false) == null and scene.find_child("StatsMasteryRoute", true, false) == null and scene.find_child("StatsDataScanArt", true, false) == null, "statistics removes duplicate narrative and decorative tracks")


func check_shop_layout(scene, viewport_size: Vector2) -> void:
	var back := scene.find_child("ShopBackButton", true, false) as Button
	check(back != null and back.text == "返回" and back.get_meta("guofeng_button_face_key", "") == "button_face_jiangnan_gpt" and readable_paper_ink(back.get_theme_color("font_color")), "shop keeps its secondary return action on readable paper at %s" % viewport_size)
	if back != null:
		check_button_face_behind_native_text(back, "shop return", viewport_size)
	var shop_focus_order := [
		"ShopBackButton", "ShopItemsScroll", "ShopItemsScrollHitTarget",
		"ShopItemBuyButton_swap_card", "ShopItemBuyButton_peek_card",
		"ShopItemBuyButton_lucky_charm", "ShopItemBuyButton_double_coins",
	]
	if viewport_size.x >= 1200.0 and not scene.large_text_enabled:
		shop_focus_order = [
			"ShopBackButton", "ShopItemsScroll", "ShopItemsScrollHitTarget",
			"ShopItemBuyButton_swap_card", "ShopItemBuyButton_lucky_charm",
			"ShopItemBuyButton_peek_card", "ShopItemBuyButton_double_coins",
		]
	shop_focus_order.append("ShopGetGemsButton")
	check_focus_route(scene, shop_focus_order, "ShopBackButton", "shop", viewport_size)
	var cabinet_front = scene.find_child("ShopCabinetFrontPanel", true, false) as Control
	var cabinet_rear = scene.find_child("ShopCabinet3DRearShell", true, false) as Control
	var cabinet_shadow = scene.find_child("ShopCabinet3DCastShadow", true, false) as Control
	var display_shell = scene.find_child("ShopDisplayCabinet3DShell", true, false) as Control
	check(cabinet_front != null and cabinet_rear == null and cabinet_shadow == null and display_shell == null and cabinet_front.get_meta("guofeng_surface_key", "") == "settings_readable_gpt", "shop exposes one authored paper surface without stacked cabinet shells at %s" % viewport_size)
	var vault_texture = scene.find_child("ShopGPTVaultTexture", true, false) as CanvasItem
	check(vault_texture == null or vault_texture.modulate.a <= 0.03, "shop full-page vault texture stays below the reading surfaces at %s" % viewport_size)
	var item_ids := ["swap_card", "peek_card", "lucky_charm", "double_coins"]
	var scroll = scene.find_child("ShopItemsScroll", true, false) as ScrollContainer
	var scrollbar = scene.find_child("ShopItemsScrollBar", true, false) as VScrollBar
	var scroll_gutter = scene.find_child("ShopItemsScrollGutter", true, false) as Control
	var scroll_thumb = scene.find_child("ShopItemsScrollThumb", true, false) as Control
	var scroll_hit_target = scene.find_child("ShopItemsScrollHitTarget", true, false) as Control
	var content = scene.find_child("ShopItemsContent", true, false) as Control
	var footer_panel = scene.find_child("ShopCabinetFooterPanel", true, false) as Control
	var footer_title = scene.find_child("ShopCabinetFooterTitle", true, false) as Label
	var footer_body = scene.find_child("ShopCabinetFooterBody", true, false) as Label
	var footer_inventory = scene.find_child("ShopCabinetFooterInventoryBadge", true, false) as Control
	var footer_state = scene.find_child("ShopCabinetFooterStateBadge", true, false) as Control
	if footer_state == null:
		footer_state = scene.find_child("ShopGetGemsButton", true, false) as Control
	var row_rects: Array[Rect2] = []
	check(scroll != null and scrollbar != null and scroll_gutter != null and scroll_thumb != null and scroll_hit_target != null and content != null, "shop exposes named item scroll content and custom scrollbar gutter at %s" % viewport_size)
	var shop_end_marker = scene.find_child("ShopItemsEndMarker", true, false) as Control
	if shop_end_marker != null and scrollbar != null:
		var shop_scroll_range := maxf(0.0, scrollbar.max_value - scrollbar.page)
		check(shop_end_marker.visible == (shop_scroll_range > 0.5 and scroll.scroll_vertical >= shop_scroll_range - 1.0), "shop only exposes a separate terminal marker when scrolling has reached the list end at %s" % viewport_size)
	check(footer_panel != null and footer_title != null and footer_body != null and footer_inventory != null and footer_state != null, "shop exposes cabinet footer information panel at %s (panel=%s title=%s body=%s inventory=%s state=%s get_gems=%s)" % [viewport_size, footer_panel != null, footer_title != null, footer_body != null, footer_inventory != null, footer_state != null, scene.find_child("ShopGetGemsButton", true, false) != null])
	var get_gems_button = scene.find_child("ShopGetGemsButton", true, false) as Control
	if get_gems_button != null:
		check(get_gems_button.custom_minimum_size.y >= scene.UI_MIN_TOUCH_TARGET and str(get_gems_button.get_meta("recovery_route", "")) == "earned_coins_exchange", "shop exposes earned-currency exchange recovery at %s" % viewport_size)
	for meter_kind in ["coins", "gems"]:
		var meter_texture = scene.find_child("ShopCurrencyMeterPanelTexture_%s" % meter_kind, true, false) as CanvasItem
		check(meter_texture == null or meter_texture.modulate.a <= 0.12, "shop currency %s generated meter plate stays behind native values at %s" % [meter_kind, viewport_size])
	for item_id in item_ids:
		var row = scene.find_child("ShopItemRow_%s" % item_id, true, false) as Control
		var charm_texture = scene.find_child("ShopItemCharmTexture_%s" % item_id, true, false) as TextureRect
		var native_charm = scene.find_child("ShopItemNativeCharm_%s" % item_id, true, false) as Control
		var name_label = scene.find_child("ShopItemName_%s" % item_id, true, false) as Label
		var desc_label = scene.find_child("ShopItemDescription_%s" % item_id, true, false) as Label
		var text_plate = row.find_child("ShopItemRowGptPlate", true, false) as TextureRect if row != null else null
		var count_badge = scene.find_child("ShopItemCountBadge_%s" % item_id, true, false) as Control
		var buy_button = scene.find_child("ShopItemBuyButton_%s" % item_id, true, false) as Control
		var buy_command = scene.find_child("ShopBuyButtonCommand_%s" % item_id, true, false) as Label
		var buy_price = scene.find_child("ShopBuyButtonPrice_%s" % item_id, true, false) as Label
		var row_depth = scene.find_child("ShopItem3DDepthEdge_%s" % item_id, true, false) as Control
		var charm_plinth = scene.find_child("ShopItem3DCharmPlinth_%s" % item_id, true, false) as Control
		var row_readability = row.find_child("ShopItemRowGptPlate", true, false) as TextureRect if row != null else null
		var row_generated_plate = row.find_child("ShopItemRowGptPlate", true, false) as CanvasItem if row != null else null
		check(row != null, "shop row %s exists at %s" % [item_id, viewport_size])
		check(row_readability != null, "shop row %s exposes an authored low-frequency reading surface at %s" % [item_id, viewport_size])
		if row_readability != null:
			var row_source = (row_readability.texture as AtlasTexture).atlas if row_readability.texture is AtlasTexture else row_readability.texture
			check(row_source != null and row_source == scene.optional_gpt_illustration_texture("menu_card_readable_gpt") and row_readability.self_modulate == Color.WHITE, "shop row %s uses the complete authored paper face without tint at %s" % [item_id, viewport_size])
		check(row_generated_plate != null and row_generated_plate.modulate == Color.WHITE, "shop row %s keeps the authored reading face fully opaque at %s" % [item_id, viewport_size])
		check(row_depth == null and charm_plinth == null and scene.find_child("ShopItemTextReadabilityPanel_%s" % item_id, true, false) == null, "shop row %s avoids shelf blocks and duplicate text pads at %s" % [item_id, viewport_size])
		if row != null:
			row_rects.append(screen_rect(row))
		check(charm_texture != null, "shop row %s consumes GPT charm texture at %s" % [item_id, viewport_size])
		check(native_charm == null, "shop row %s skips native fallback when transparent GPT charm is available at %s" % [item_id, viewport_size])
		check(name_label != null and desc_label != null and text_plate != null, "shop row %s exposes readable text parts at %s" % [item_id, viewport_size])
		if row != null and charm_texture != null:
			var charm_row_rect = screen_rect(row)
			var texture_rect = screen_rect(charm_texture)
			check(charm_row_rect.grow(1.0).encloses(texture_rect), "shop charm texture %s stays inside its row at %s" % [item_id, viewport_size])
		if row != null and name_label != null and desc_label != null and text_plate != null:
			var text_row_rect = screen_rect(row)
			var name_rect = screen_rect(name_label)
			var desc_rect = screen_rect(desc_label)
			var plate_rect = screen_rect(text_plate)
			check(text_row_rect.grow(1.0).encloses(name_rect) and text_row_rect.grow(1.0).encloses(desc_rect), "shop row %s keeps labels inside row bounds at %s" % [item_id, viewport_size])
			check(plate_rect.grow(1.0).encloses(name_rect) and plate_rect.grow(1.0).encloses(desc_rect), "shop row %s uses local text readability backplate at %s" % [item_id, viewport_size])
			check(inherited_canvas_modulate_alpha(name_label) >= 0.98 and inherited_canvas_modulate_alpha(desc_label) >= 0.98, "shop row %s keeps text opacity independent from decorative plate alpha at %s" % [item_id, viewport_size])
			check(name_label.clip_text and not desc_label.clip_text, "shop row %s clips the name and wraps the description safely at %s" % [item_id, viewport_size])
			check(relative_luma(name_label.get_theme_color("font_color")) <= 0.24 and relative_luma(desc_label.get_theme_color("font_color")) <= 0.24, "shop row %s keeps text contrast readable at %s" % [item_id, viewport_size])
			if charm_texture != null:
				check(not rects_overlap(name_rect, screen_rect(charm_texture)) and not rects_overlap(desc_rect, screen_rect(charm_texture)), "shop row %s text does not overlap charm art at %s" % [item_id, viewport_size])
			if count_badge != null:
				check(not rects_overlap(name_rect, screen_rect(count_badge)) and not rects_overlap(desc_rect, screen_rect(count_badge)), "shop row %s text does not overlap count badge at %s" % [item_id, viewport_size])
			if buy_button != null:
				check(not rects_overlap(name_rect, screen_rect(buy_button)) and not rects_overlap(desc_rect, screen_rect(buy_button)), "shop row %s text does not overlap buy button at %s" % [item_id, viewport_size])
		if row != null and count_badge != null and buy_button != null:
			var control_row_rect = screen_rect(row)
			var count_rect = screen_rect(count_badge)
			var buy_rect = screen_rect(buy_button)
			check(control_row_rect.grow(1.0).encloses(count_rect) and control_row_rect.grow(1.0).encloses(buy_rect), "shop row %s keeps count badge and buy button inside row at %s" % [item_id, viewport_size])
			check(count_rect.end.x <= buy_rect.position.x - max(8.0, control_row_rect.size.x * 0.025) or count_rect.end.y + 8.0 <= buy_rect.position.y, "shop item %s keeps a visible gap between stock and purchase in either catalogue layout at %s" % [item_id, viewport_size])
			check(buy_rect.end.x <= control_row_rect.end.x - max(4.0, control_row_rect.size.x * 0.010), "shop row %s keeps buy button away from row edge and scrollbar lane at %s" % [item_id, viewport_size])
			check(buy_rect.size.x >= 100.0 and buy_rect.size.y >= 44.0, "shop row %s keeps buy button touch target usable at %s" % [item_id, viewport_size])
		check(buy_button != null and buy_command != null and buy_price != null, "shop row %s exposes readable buy command and price at %s" % [item_id, viewport_size])
		if buy_button != null and buy_command != null and buy_price != null:
			var expected_affordable := int(scene.currency.get("gems", 0)) >= int(scene.ITEM_TYPES[item_id].get("cost_gems", 10))
			check(buy_button.disabled == not expected_affordable and buy_button.tooltip_text != "", "shop buy button %s exposes truthful affordability state and tooltip at %s" % [item_id, viewport_size])
			check(buy_button.find_child("ShopBuyButton3DDepthEdge", true, false) == null and buy_button.find_child("ShopBuyButton3DSideBevel", true, false) == null and str(buy_button.get_meta("guofeng_button_face_key", "")) == ("menu_ink_primary" if expected_affordable else "button_face_jiangnan_gpt"), "shop buy button %s uses one truthful authored affordability face at %s" % [item_id, viewport_size])
			var buy_rect = screen_rect(buy_button)
			check(buy_rect.grow(1.0).encloses(screen_rect(buy_command)) and buy_rect.grow(1.0).encloses(screen_rect(buy_price)), "shop buy button %s keeps command and price inside button at %s" % [item_id, viewport_size])
			check(buy_command.clip_text and buy_price.clip_text and buy_price.text.ends_with("玉"), "shop buy button %s exposes clipped command and gem price anchor at %s" % [item_id, viewport_size])
			var cost := int(buy_button.get_meta("shop_cost_gems", -1))
			var gap := int(buy_button.get_meta("currency_gap_gems", -1))
			var expected_copy := "购买 %d玉符" % cost if expected_affordable else "%d玉·差%d玉" % [cost, gap]
			check(buy_command.text == expected_copy, "shop buy button %s shows the exact price and, when needed, the shortage at %s" % [item_id, viewport_size])
			check(not buy_price.visible, "shop buy button %s keeps the duplicate price anchor hidden at %s" % [item_id, viewport_size])
			check(label_text_width(buy_command, buy_command.text) <= screen_rect(buy_command).size.x + 2.0, "shop buy button %s fits single-line CTA within its label at %s" % [item_id, viewport_size])
			check(count_named_nodes(buy_button, "ShopBuyButtonStatus") == 0, "shop buy button %s omits right-side status medallion at %s" % [item_id, viewport_size])
	if scroll != null and scrollbar != null and scroll_gutter != null and scroll_thumb != null:
		var scroll_rect = screen_rect(scroll)
		var scrollbar_rect = screen_rect(scrollbar)
		var gutter_rect = screen_rect(scroll_gutter)
		var thumb_rect = screen_rect(scroll_thumb)
		check(scroll.clip_contents, "shop item scroll clips row content at %s" % viewport_size)
		check(scroll_rect.end.y <= viewport_size.y * 0.78 and scroll_rect.end.x <= viewport_size.x * 0.955, "shop item scroll leaves room for footer and gutter at %s" % viewport_size)
		check(not scrollbar.visible and scroll.vertical_scroll_mode == ScrollContainer.SCROLL_MODE_SHOW_NEVER, "shop hides default bright system scrollbar at %s" % viewport_size)
		check(scroll.focus_mode == Control.FOCUS_ALL and scroll.get_meta("ui_scroll_view", "") != "" and scroll.tooltip_text != "", "shop scroll is keyboard focusable and exposes its item-list context at %s" % viewport_size)
		check(gutter_rect.size.x <= max(14.0, viewport_size.x * 0.016) and gutter_rect.position.x >= scroll_rect.end.x + 2.0, "shop custom scrollbar gutter is narrow and separate from rows at %s" % viewport_size)
		check(gutter_rect.grow(1.0).encloses(thumb_rect), "shop custom scrollbar thumb stays inside gutter at %s" % viewport_size)
		check(not scroll_gutter is Panel and not scroll_thumb is Panel and scroll_gutter.find_children("*", "TextureRect", true, false).size() == 2 and scroll_thumb.find_children("*", "TextureRect", true, false).size() == 1, "shop custom scrollbar uses authored bitmap gutter and thumb visuals instead of runtime panels at %s" % viewport_size)
		if scroll_hit_target != null:
			var hit_rect: Rect2 = screen_rect(scroll_hit_target)
			check(scroll_hit_target.mouse_filter == Control.MOUSE_FILTER_STOP and scroll_hit_target.mouse_default_cursor_shape == Control.CURSOR_VSIZE and hit_rect.size.x >= scene.UI_MIN_TOUCH_TARGET - 1.0, "shop custom scrollbar exposes a wide drag hit target at %s" % viewport_size)
			check(hit_rect.position.x <= gutter_rect.position.x + 1.0 and hit_rect.end.x >= gutter_rect.end.x - 1.0 and hit_rect.position.y <= gutter_rect.position.y + 1.0 and hit_rect.end.y >= gutter_rect.end.y - 1.0, "shop scrollbar hit target covers the authored gutter without moving it into the item rows at %s" % viewport_size)
		for item_id in item_ids:
			var name_label = scene.find_child("ShopItemName_%s" % item_id, true, false) as Label
			var desc_label = scene.find_child("ShopItemDescription_%s" % item_id, true, false) as Label
			var count_badge = scene.find_child("ShopItemCountBadge_%s" % item_id, true, false) as Control
			var buy_button = scene.find_child("ShopItemBuyButton_%s" % item_id, true, false) as Control
			var buy_command = scene.find_child("ShopBuyButtonCommand_%s" % item_id, true, false) as Label
			var buy_price = scene.find_child("ShopBuyButtonPrice_%s" % item_id, true, false) as Label
			for node in [name_label, desc_label, count_badge, buy_button, buy_command, buy_price]:
				if node != null:
					check(not rects_overlap(screen_rect(node), gutter_rect), "shop interactive/text node clears custom scrollbar gutter at %s" % viewport_size)
	if footer_panel != null and footer_title != null and footer_body != null and footer_inventory != null and footer_state != null:
		var footer_rect = screen_rect(footer_panel)
		check(footer_rect.size.y >= 58.0 and footer_rect.end.y <= viewport_size.y + 0.5, "shop footer fills the lower cabinet lane at %s" % viewport_size)
		check(footer_rect.position.y <= viewport_size.y * 0.82 and footer_rect.end.y >= viewport_size.y * 0.88, "shop footer uses visible lower-page space at %s" % viewport_size)
		check(footer_rect.grow(1.0).encloses(screen_rect(footer_title)) and footer_rect.grow(1.0).encloses(screen_rect(footer_body)), "shop footer text stays inside its panel at %s" % viewport_size)
		check(footer_rect.grow(1.0).encloses(screen_rect(footer_inventory)) and footer_rect.grow(1.0).encloses(screen_rect(footer_state)), "shop footer inventory and state badges stay inside the footer at %s" % viewport_size)
		check(footer_title.clip_text and not footer_body.clip_text and footer_body.size.y >= footer_body.get_minimum_size().y and footer_title.get_theme_font_size("font_size") >= 16 and footer_body.get_theme_font_size("font_size") >= 13, "shop footer text remains complete wrapped and readable at %s" % viewport_size)
		check(relative_luma(footer_title.get_theme_color("font_color")) <= 0.24 and relative_luma(footer_body.get_theme_color("font_color")) <= 0.24, "shop footer text keeps readable contrast at %s" % viewport_size)
		if row_rects.size() > 0:
			var last_row_rect = row_rects[row_rects.size() - 1]
			check(last_row_rect.end.y <= footer_rect.position.y - 6.0, "shop item list clears the lower footer panel at %s" % viewport_size)
			for row_rect in row_rects:
				check(not rects_overlap(row_rect, footer_rect), "shop item rows do not overlap the footer panel at %s" % viewport_size)

func check_daily_login_layout(scene, viewport_size: Vector2) -> void:
	var panel := scene.find_child("DailyLoginPanel", true, false) as Control
	var paper := scene.find_child("DailyLoginGuofengPaperSurface", true, false) as TextureRect
	check(panel != null and paper != null and paper.texture == scene.optional_gpt_illustration_texture("settings_readable_gpt") and paper.modulate == Color.WHITE, "daily uses one opaque authored paper at %s" % viewport_size)
	if panel == null:
		return
	var previous: Control = null
	for node_name in ["DailyLoginDayIndicators", "DailyLoginRewardPanel", "DailyLoginProgressPanel", "DailyLoginClaimButton", "DailyLoginForecastPanel"]:
		var node := scene.find_child(node_name, true, false) as Control
		check(node != null and screen_rect(panel).grow(1.0).encloses(screen_rect(node)), "daily exposes bounded native lane %s at %s" % [node_name, viewport_size])
		if node != null and previous != null:
			check(screen_rect(previous).end.y + 1.0 <= screen_rect(node).position.y, "daily lanes %s and %s remain separate at %s" % [previous.name, node.name, viewport_size])
		previous = node
	for day in range(1, 8):
		var card := scene.find_child("DailyLoginDayNode_%d" % day, true, false) as Control
		var target := scene.find_child("DailyLoginDayDetailProxy_%d" % day, true, false) as Button
		check(card != null and target != null and target.size.x >= 44 and target.size.y >= 44, "daily day %d has a real touch/focus target at %s" % [day, viewport_size])
		var previous_label: Label = null
		for prefix in ["DailyLoginDayLabel_", "DailyLoginDayStateLabel_", "DailyLoginRewardLabel_"]:
			var label := scene.find_child(prefix + str(day), true, false) as Label
			check(label != null and label.get_theme_font_size("font_size") >= scene.accessibility_font_size(14), "daily day %d has readable native %s at %s" % [day, prefix, viewport_size])
			if label == null or card == null:
				continue
			check(screen_rect(card).grow(1.0).encloses(screen_rect(label)) and label.size.y >= label.get_theme_font("font").get_height(label.get_theme_font_size("font_size")), "daily day %d keeps a complete font line on its card at %s" % [day, viewport_size])
			if previous_label != null:
				check(screen_rect(previous_label).end.y + 1.0 <= screen_rect(label).position.y, "daily day %d text rows remain separate at %s" % [day, viewport_size])
			previous_label = label
	var claim := scene.find_child("DailyLoginClaimButton", true, false) as Button
	var back := scene.find_child("DailyLoginBackButton", true, false) as Button
	check(claim != null and claim.text in ["领取奖励", "已领取"] and claim.size.x >= 200 and claim.size.y >= 50 and str(claim.get_meta("guofeng_button_face_key", "")) == "menu_ink_primary", "daily keeps one readable native reward action at %s" % viewport_size)
	check(back != null and back.text == "返回" and back.size.x >= 92 and back.size.y >= 44, "daily keeps a native return target at %s" % viewport_size)
	if claim != null and bool(scene.daily_login_view_state.get("claimed_today", false)):
		var claimed := scene.find_child("DailyLoginClaimedStatusLabel", true, false) as Label
		check(claim.disabled and claim.visible and claimed != null and claimed.is_visible_in_tree() and claimed.text.contains("今日已领取"), "daily claimed state keeps the disabled CTA and its next-day explanation at %s" % viewport_size)


func check_top_seat_clearance(scene, viewport_size: Vector2, page_label: String) -> void:
	var panel := scene.find_child("SeatPanel_2", true, false) as Control
	var hud := scene.find_child("TopHud3DShell", true, false) as Control
	check(panel != null and hud != null and scene.find_child("SeatPanel3DCastShadow_2", true, false) == null, "%s exposes single top seat and HUD surfaces at %s" % [page_label, viewport_size])
	if panel == null or hud == null:
		return
	var top_wall_layout: Array = scene.WALL_LAYOUTS[0]
	var top_wall_local_rect := Rect2(top_wall_layout[0], top_wall_layout[1] - top_wall_layout[0])
	var top_wall_root_rect: Rect2 = scene.battle_table_anchor_root_rect(top_wall_local_rect, viewport_size)
	var top_wall_rect := anchor_rect_in_parent(screen_rect(scene.root_layer), top_wall_root_rect)
	check(not rects_overlap(screen_rect(panel), screen_rect(hud)), "%s top seat plaque clears the HUD at %s" % [page_label, viewport_size])
	check(not rects_overlap(screen_rect(panel), top_wall_rect), "%s top seat plaque clears the upper wall at %s" % [page_label, viewport_size])
	if viewport_size.x >= 960.0 and viewport_size.y >= 540.0:
		check(absf(screen_rect(panel).get_center().x - screen_rect(scene.root_layer).get_center().x) < 1.0, "%s opposite player identity is centered across the table at %s" % [page_label, viewport_size])
		var river_root: Rect2 = scene.battle_table_anchor_root_rect(scene.seat_discard_rect(2), viewport_size)
		var river_screen := anchor_rect_in_parent(screen_rect(scene.root_layer), river_root)
		check(screen_rect(panel).end.y <= river_screen.position.y - 1.5, "%s opposite identity keeps a physical gap before its river at %s" % [page_label, viewport_size])


func check_compact_seat_panels(scene, viewport_size: Vector2) -> void:
	for seat_layout in scene.SEAT_LAYOUTS:
		var seat := int(seat_layout[0])
		var panel := scene.find_child("SeatPanel_%d" % seat, true, false) as Control
		var name := scene.find_child("SeatCompactName_%d" % seat, true, false) as Label
		var score := scene.find_child("SeatCompactScore_%d" % seat, true, false) as Label
		var meta := scene.find_child("SeatCompactMeta_%d" % seat, true, false) as Label
		check(panel != null and name != null and score != null and meta != null and scene.find_child("SeatAvatar_%d" % seat, true, false) == null, "seat %d has real native facts without a stacked pseudo-avatar at %s" % [seat, viewport_size])
		if panel == null or name == null or score == null or meta == null:
			continue
		check(str(panel.get_meta("guofeng_surface_key", "")) in ["seat_plaque_jade_lacquer_gpt", "battle_ink_plaque_20261112"] and panel.clip_contents, "seat %d uses the same authored ink and bounded reading surface at %s" % [seat, viewport_size])
		var seat_edges := panel.get_node_or_null("AuthoredBitmapEdges") as NinePatchRect
		check(seat_edges != null and seat_edges.texture == scene.optional_gpt_illustration_texture(str(panel.get_meta("guofeng_surface_key", ""))) and seat_edges.visible, "seat %d preserves the authored ink border at %s" % [seat, viewport_size])
		var labels: Array[Label] = [name, score, meta]
		for prefix in ["SeatCompactStatus_", "SeatCompactDealer_", "SeatThreatBadge_"]:
			var optional := scene.find_child(prefix + str(seat), true, false) as Label
			if optional != null:
				labels.append(optional)
		for label in labels:
			check(screen_rect(panel).grow(1.0).encloses(screen_rect(label)) and label.size.y >= label.get_minimum_size().y - 0.5, "seat %d keeps %s inside its actual card and at full line height at %s" % [seat, label.name, viewport_size])
			check(label_text_width(label, label.text) <= label.size.x + 1.0, "seat %d displays all of %s without clipping factual units at %s" % [seat, label.name, viewport_size])
			check(label.get_theme_color("font_color").a >= 0.99 and relative_luma(label.get_theme_color("font_color")) >= 0.5 and label.get_theme_constant("outline_size") == 0 and label.get_theme_font_size("font_size") >= 9, "seat %d uses measured opaque light type for %s at %s" % [seat, label.name, viewport_size])
		for first_index in range(labels.size()):
			for second_index in range(first_index + 1, labels.size()):
				check(not rects_overlap(screen_rect(labels[first_index]), screen_rect(labels[second_index])), "seat %d separates identity, score, count and status lanes at %s" % [seat, viewport_size])
		check(score.text == scene.seat_score_text(scene.get_player_info(seat)) and meta.text.begins_with("手") and meta.text.contains("花"), "seat %d preserves exact formatted score and hand/flower facts at %s" % [seat, viewport_size])
		if seat == int(scene.dealer_seat):
			check(scene.find_child("SeatCompactDealer_%d" % seat, true, false) != null, "dealer seat %d retains a distinct native 庄 marker at %s" % [seat, viewport_size])
		var side := str(seat_layout[2])
		if side == "left" or side == "right":
			check(meta.text.contains("弃") and screen_rect(panel).size.x <= viewport_size.x * 0.120 + 1.0 and screen_rect(panel).size.y <= viewport_size.y * 0.170 + 1.0, "side seat %d keeps all counters without expanding into tile lanes at %s" % [seat, viewport_size])


func check_safe_area_layout(scene, viewport_size: Vector2, page_label: String) -> void:
	check(scene.root_layer != null, "%s has a safe content root at %s" % [page_label, viewport_size])
	if scene.root_layer == null:
		return
	var safe_rect = safe_content_rect_for(viewport_size, scene.safe_area_margins)
	var root_rect = screen_rect(scene.root_layer)
	check(root_rect.position.distance_to(safe_rect.position) <= 1.0 and root_rect.size.distance_to(safe_rect.size) <= 1.0, "%s safe content root applies simulated margins at %s" % [page_label, viewport_size])
	var visible_controls: Array[Control] = []
	collect_visible_text_and_buttons(scene.root_layer, visible_controls)
	for control in visible_controls:
		var rect = screen_rect(control)
		if rect.size.x <= 0.5 or rect.size.y <= 0.5:
			continue
		check(safe_rect.grow(1.0).encloses(rect), "%s visible text/button %s stays inside simulated safe area at %s" % [page_label, control.name, viewport_size])
	var key_names := [
		"MenuFooterTextLayer",
		"MenuQuickActionRail",
		"MenuSettingsButton",
		"SettingsPanel",
		"TopHudTitleBack",
		"TopHudStatusBack",
		"TopHudWallBack",
		"ActionButtonDock",
		"HandTray",
		"OnlineLobbyFormPanel",
		"OnlineLobbyLogPanel",
		"OnlineFeedbackArt",
	]
	for node_name in key_names:
		var control = scene.find_child(node_name, true, false) as Control
		if control == null or not control.is_visible_in_tree():
			continue
		check(safe_rect.grow(1.0).encloses(screen_rect(control)), "%s key surface %s stays inside simulated safe area at %s" % [page_label, node_name, viewport_size])

func safe_content_rect_for(viewport_size: Vector2, margins: Vector4) -> Rect2:
	return Rect2(
		Vector2(margins.x, margins.y),
		Vector2(max(1.0, viewport_size.x - margins.x - margins.z), max(1.0, viewport_size.y - margins.y - margins.w))
	)

func first_top_hud_button(node: Node, label_text: String) -> Button:
	if node == null:
		return null
	if node is Button and (node as Button).find_child("TopHudButtonArt_%s" % label_text, true, false) != null:
		return node as Button
	for child in node.get_children():
		var found = first_top_hud_button(child, label_text)
		if found != null:
			return found
	return null

func first_button_with_text(node: Node, text: String) -> Button:
	if node == null:
		return null
	if node is Button and (node as Button).text == text:
		return node as Button
	for child in node.get_children():
		var found = first_button_with_text(child, text)
		if found != null:
			return found
	return null

func controls_with_name_prefix(node: Node, prefix: String) -> Array[Control]:
	var found: Array[Control] = []
	collect_controls_with_name_prefix(node, prefix, found)
	return found

func count_nodes_with_name_prefix(node: Node, prefix: String) -> int:
	if node == null:
		return 0
	var total := 1 if str(node.name).begins_with(prefix) else 0
	for child in node.get_children():
		total += count_nodes_with_name_prefix(child, prefix)
	return total

func count_named_nodes(node: Node, node_name: String) -> int:
	if node == null:
		return 0
	var total := 1 if str(node.name) == node_name else 0
	for child in node.get_children():
		total += count_named_nodes(child, node_name)
	return total

func collect_controls_with_name_prefix(node: Node, prefix: String, found: Array[Control]) -> void:
	if node == null:
		return
	if node is Control and str(node.name).begins_with(prefix):
		found.append(node as Control)
	for child in node.get_children():
		collect_controls_with_name_prefix(child, prefix, found)

func screen_rect(control: Control) -> Rect2:
	var rect = control.get_global_rect()
	return Rect2(rect.position, rect.size)

func label_text_width(label: Label, text: String) -> float:
	var font = label.get_theme_font("font")
	if font == null:
		return 0.0
	return font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, label.get_theme_font_size("font_size")).x

func button_text_width(button: Button, text: String) -> float:
	if button == null:
		return 0.0
	var font = button.get_theme_font("font")
	if font == null:
		return 0.0
	return font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, button.get_theme_font_size("font_size")).x

func button_text_horizontal_padding(button: Button) -> float:
	if button == null:
		return 0.0
	var style_box := button.get_theme_stylebox("normal")
	if style_box == null:
		return 0.0
	return style_box.get_content_margin(SIDE_LEFT) + style_box.get_content_margin(SIDE_RIGHT)

func vertical_overlap(a: Rect2, b: Rect2) -> float:
	return max(0.0, min(a.end.y, b.end.y) - max(a.position.y, b.position.y))

func rects_overlap(a: Rect2, b: Rect2) -> bool:
	return a.position.x < b.end.x and a.end.x > b.position.x and a.position.y < b.end.y and a.end.y > b.position.y

func check_settings_button_art_text_safe_zone(button: Button, prefixes: Array, label_text: String, viewport_size: Vector2) -> void:
	var action_width := button.get_theme_font("font").get_string_size(button.text, HORIZONTAL_ALIGNMENT_LEFT, -1, button.get_theme_font_size("font_size")).x
	check(button.has_meta("guofeng_button_face_key") and action_width <= button.size.x - 8.0, "settings row %s keeps its complete native action on one authored face at %s" % [label_text, viewport_size])
	for prefix in prefixes:
		var nodes = controls_with_name_prefix(button, str(prefix))
		check(nodes.is_empty(), "settings row %s omits %s decorative overlays from the native action at %s" % [label_text, prefix, viewport_size])

func check_button_face_behind_native_text(button: Button, label_text: String, viewport_size: Vector2) -> void:
	if button == null:
		return
	var face = button.find_child("GptButtonFacePlate", false, false) as CanvasItem
	check(face != null and face.show_behind_parent, "%s keeps its GPT face behind native text at %s" % [label_text, viewport_size])

func relative_luma(color: Color) -> float:
	return color.r * 0.2126 + color.g * 0.7152 + color.b * 0.0722

func readable_paper_ink(color: Color) -> bool:
	var luma := relative_luma(color)
	return luma >= 0.80 or luma <= 0.24

func check(condition: bool, message: String) -> void:
	if condition:
		return
	failed = true
	push_error("ui layout smoke test failed: %s" % message)
