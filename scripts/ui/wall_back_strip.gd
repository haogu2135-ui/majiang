class_name WallBackStrip
extends Control

# 牌墙背面：仅 GPT/既有 illustrations + 牌背纹理，不使用程序 draw_rect 色块当视觉。

const WALL_STRIP_TEXTURE_PATH := "res://assets/illustrations/wall_strip_landscape_v2.png"
const WALL_STRIP_FALLBACK_TEXTURE_PATH := "res://assets/illustrations/wall_strip_landscape.png"
const WALL_BACK_TEXTURE_PATH := "res://assets/tiles/tile_back.png"
const WALL_STACK_PEDESTAL_V2_PATH := "res://assets/illustrations/tile_wall_double_stack_v2_gpt.png"
const WALL_STACK_PEDESTAL_PATH := "res://assets/illustrations/tile_wall_double_stack_gpt.png"
const WALL_STACK_PEDESTAL_FALLBACK_PATH := "res://assets/illustrations/tile_lying_jade_block_gpt.png"
const WALL_STACK_SHADOW_PATH := "res://assets/illustrations/tile_lying_felt_shadow_gpt.png"
const WALL_STACK_SHADOW_FALLBACK_PATH := "res://assets/illustrations/tile_soft_shadow_gpt.png"
const WALL_CONTINUOUS_SHADOW_PATH := "res://assets/illustrations/tile_wall_continuous_shadow_gpt.png"
const SOFT_FLASH_PATH := "res://assets/illustrations/ui_soft_flash.png"
const WARNING_PATH := "res://assets/illustrations/center_wall_gpt_warning.png"
const WARNING_FALLBACK_PATH := "res://assets/illustrations/top_hud_wall_gpt_warning.png"

var tile_count := 0
var capacity_count := 0
var horizontal := true
var tile_size := Vector2.ZERO
var tile_style: StyleBoxFlat
var remaining_ratio := 1.0
var low_wall := false
var recent_feedback := false
var high_contrast_mode := false
var shade_color := Color(0.12, 0.09, 0.06, 0.22)
var depth_color := Color(0.050, 0.035, 0.020, 0.28)
var lower_edge_color := Color(0.040, 0.030, 0.020, 0.34)
var porcelain_highlight := Color(0.96, 0.90, 0.70, 0.13)
var feedback_glint_color := Color(0.98, 0.78, 0.36, 0.22)
# 兼容旧烟测属性（不再绘制程序色）
var rail_color := Color(0.86, 0.72, 0.38, 0.16)
var endpoint_color := Color(0.92, 0.78, 0.42, 0.22)
var rhythm_color := Color(0.96, 0.84, 0.50, 0.18)
var flow_color := Color(0.42, 0.72, 0.58, 0.14)
var break_color := Color(0.96, 0.82, 0.42, 0.24)
var count_mark_color := Color(0.18, 0.12, 0.07, 0.20)
var wall_strip_texture_cache: Texture2D
var wall_back_texture_cache: Texture2D
var wall_stack_pedestal_cache: Texture2D
var wall_stack_shadow_cache: Texture2D
var wall_continuous_shadow_cache: Texture2D
var wall_top_sheen_cache: Texture2D
var wall_back_corner_material_cache: ShaderMaterial
var wall_shadow_host: Control
var wall_shadow_layer: Control
var wall_pedestal_layer: Control
var wall_top_gloss_host: Control
var wall_continuous_shadow_rect: TextureRect
var wall_shadow_pool: Array[TextureRect] = []
var wall_pedestal_pool: Array[TextureRect] = []
var wall_face_pool: Array[TextureRect] = []
var wall_sheen_pool: Array[TextureRect] = []
var soft_flash_texture_cache: Texture2D
var warning_texture_cache: Texture2D

func configure(count: int, is_horizontal: bool, requested_tile_size: Vector2, fill_color: Color, border_color: Color, requested_capacity: int = -1, ratio: float = 1.0, is_low_wall: bool = false, has_recent_feedback: bool = false) -> void:
	var next_tile_count: int = maxi(0, count)
	var requested_capacity_value: int = requested_capacity if requested_capacity >= 0 else next_tile_count
	var next_capacity_count: int = maxi(next_tile_count, requested_capacity_value)
	var next_ratio: float = clampf(ratio, 0.0, 1.0)
	var visual_state_changed: bool = tile_count != next_tile_count or capacity_count != next_capacity_count or horizontal != is_horizontal or tile_size != requested_tile_size or not is_equal_approx(remaining_ratio, next_ratio) or low_wall != is_low_wall or recent_feedback != has_recent_feedback
	tile_count = next_tile_count
	capacity_count = next_capacity_count
	horizontal = is_horizontal
	tile_size = requested_tile_size
	remaining_ratio = next_ratio
	low_wall = is_low_wall
	recent_feedback = has_recent_feedback
	name = "WallBackStrip_%s_%d" % ["h" if horizontal else "v", capacity_count]
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style_was_created := false
	if tile_style == null:
		tile_style = StyleBoxFlat.new()
		style_was_created = true
	# Keep StyleBox for smoke/property probes only — never paint program slabs.
	tile_style.bg_color = Color(fill_color.r, fill_color.g, fill_color.b, 0.0)
	tile_style.border_color = Color(border_color.r, border_color.g, border_color.b, 0.0)
	tile_style.set_border_width_all(0)
	tile_style.set_corner_radius_all(7)
	if visual_state_changed or style_was_created:
		sync_wall_faces()

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		sync_wall_faces()


func set_high_contrast(enabled: bool) -> void:
	if high_contrast_mode == enabled:
		return
	high_contrast_mode = enabled
	sync_wall_faces()


static func face_center_for_layout(index: int, capacity: int, is_horizontal: bool, available_size: Vector2, face_size: Vector2, visible_count: int = -1) -> Vector2:
	var slots := float(maxi(1, capacity))
	var active_slots := float(maxi(1, visible_count if visible_count > 0 else capacity))
	# Center horizontal wall tracks around the table compass with crisp physical tile seams.
	# For vertical side walls, center gently around the side river/compass band (0.35 bias)
	# while staying strictly inside [0, capacity - 1] so compressed/pending walls never cross lower drawers.
	var center_shift := maxf(0.0, (slots - active_slots) * (0.5 if is_horizontal else 0.35))
	if is_horizontal:
		var pitch := minf(available_size.x / slots, face_size.x + 2.0)
		var start := (available_size.x - pitch * slots) * 0.5
		return Vector2(start + (float(index) + center_shift + 0.5) * pitch, available_size.y * 0.5)
	var v_pitch := minf(available_size.y / slots, face_size.y * 4.0 / 3.0)
	var v_start := (available_size.y - v_pitch * slots) * 0.5
	return Vector2(available_size.x * 0.5, v_start + (float(index) + center_shift + 0.5) * v_pitch)


func sync_wall_faces() -> void:
	# Reuse original untinted 2D bitmaps. Double-stack jade pedestal and soft
	# contact shadows live inside a non-TextureRect Control behind the faces so
	# every direct WallTileBack_* child stays a clean untinted tile_back face.
	var back := get_wall_back_texture()
	var pedestal_tex := get_wall_stack_pedestal_texture()
	var shadow_tex := get_wall_stack_shadow_texture()
	var continuous_shadow_tex := get_wall_continuous_shadow_texture()
	var using_soft_shadow := shadow_tex != null and shadow_tex != pedestal_tex
	var using_double_stack := pedestal_tex != null and (pedestal_tex.resource_path.ends_with("tile_wall_double_stack_v2_gpt.png") or pedestal_tex.resource_path.ends_with("tile_wall_double_stack_gpt.png"))
	var using_felt_shadow := shadow_tex != null and shadow_tex.resource_path.ends_with("tile_lying_felt_shadow_gpt.png")
	# Wave 25: tile_back_jade_ivory(_v2)_gpt PNGs already carry exact anti-aliased rounded
	# corners from tile_round_mask; skip the per-pixel SDF corner shader on those 52 wall tiles.
	var back_has_baked_corners := back != null and (back.resource_path.ends_with("tile_back_jade_ivory_v2_gpt.png") or back.resource_path.ends_with("tile_back_jade_ivory_gpt.png"))
	var corner_mat: ShaderMaterial = null if back_has_baked_corners else get_wall_back_corner_material()
	var visible_count := tile_count if back != null and capacity_count > 0 else 0
	if pedestal_tex != null:
		if wall_shadow_host == null or not is_instance_valid(wall_shadow_host):
			wall_shadow_host = Control.new()
			wall_shadow_host.name = "WallStackShadows"
			wall_shadow_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
			wall_shadow_host.set_anchors_preset(Control.PRESET_FULL_RECT)
			add_child(wall_shadow_host)
		move_child(wall_shadow_host, 0)
		if continuous_shadow_tex != null:
			if wall_continuous_shadow_rect == null or not is_instance_valid(wall_continuous_shadow_rect):
				wall_continuous_shadow_rect = TextureRect.new()
				wall_continuous_shadow_rect.name = "WallContinuousGroundShadow"
				wall_continuous_shadow_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				wall_continuous_shadow_rect.stretch_mode = TextureRect.STRETCH_SCALE
				wall_continuous_shadow_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
				wall_continuous_shadow_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
				wall_shadow_host.add_child(wall_continuous_shadow_rect)
			wall_continuous_shadow_rect.texture = continuous_shadow_tex
			wall_shadow_host.move_child(wall_continuous_shadow_rect, 0)
		if wall_shadow_layer == null or not is_instance_valid(wall_shadow_layer):
			wall_shadow_layer = Control.new()
			wall_shadow_layer.name = "WallTileShadowsLayer"
			wall_shadow_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
			wall_shadow_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
			wall_shadow_host.add_child(wall_shadow_layer)
		if wall_pedestal_layer == null or not is_instance_valid(wall_pedestal_layer):
			wall_pedestal_layer = Control.new()
			wall_pedestal_layer.name = "WallTilePedestalsLayer"
			wall_pedestal_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
			wall_pedestal_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
			wall_shadow_host.add_child(wall_pedestal_layer)
		if wall_continuous_shadow_rect != null and is_instance_valid(wall_continuous_shadow_rect):
			wall_shadow_host.move_child(wall_continuous_shadow_rect, 0)
		wall_shadow_host.move_child(wall_shadow_layer, 1 if wall_continuous_shadow_rect != null and is_instance_valid(wall_continuous_shadow_rect) else 0)
		wall_shadow_host.move_child(wall_pedestal_layer, wall_shadow_host.get_child_count() - 1)
		var felt_shadow_alpha := 0.56 if high_contrast_mode else 0.76
		var soft_shadow_alpha := 0.50 if high_contrast_mode else 0.66
		while wall_shadow_pool.size() < visible_count:
			var sh := TextureRect.new()
			sh.name = "WallTileShadow_%d" % wall_shadow_pool.size()
			sh.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			sh.stretch_mode = TextureRect.STRETCH_SCALE if using_felt_shadow else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			sh.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			sh.mouse_filter = Control.MOUSE_FILTER_IGNORE
			sh.texture = shadow_tex if shadow_tex != null else pedestal_tex
			sh.modulate = Color(1.0, 1.0, 1.0, felt_shadow_alpha if using_felt_shadow else soft_shadow_alpha) if using_soft_shadow else Color(0.02, 0.05, 0.04, 0.36 if high_contrast_mode else 0.46)
			wall_shadow_layer.add_child(sh)
			wall_shadow_pool.append(sh)
		while wall_pedestal_pool.size() < visible_count:
			var ped := TextureRect.new()
			ped.name = "WallTileLowerStack_%d" % wall_pedestal_pool.size()
			ped.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ped.stretch_mode = TextureRect.STRETCH_SCALE if using_double_stack else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ped.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			ped.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ped.texture = pedestal_tex
			ped.modulate = Color(1.0, 1.0, 1.0, 1.0) if using_double_stack else Color(0.98, 1.0, 0.96, 1.0)
			wall_pedestal_layer.add_child(ped)
			wall_pedestal_pool.append(ped)
	while wall_face_pool.size() < visible_count:
		var face := TextureRect.new()
		face.name = "WallTileBack_%d" % wall_face_pool.size()
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		face.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		face.texture = back
		if corner_mat != null:
			face.material = corner_mat
		add_child(face)
		wall_face_pool.append(face)
	# Wave 22: glossy imperial-jade top sheen matching OpponentHand_2 (non-TextureRect
	# Control placed last so direct WallTileBack_* TextureRect checks stay 100% intact).
	var top_sheen_tex := wall_top_sheen_cache
	if top_sheen_tex != null:
		if wall_top_gloss_host == null or not is_instance_valid(wall_top_gloss_host):
			wall_top_gloss_host = Control.new()
			wall_top_gloss_host.name = "WallTopGlossHost"
			wall_top_gloss_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
			wall_top_gloss_host.set_anchors_preset(Control.PRESET_FULL_RECT)
			add_child(wall_top_gloss_host)
		move_child(wall_top_gloss_host, get_child_count() - 1)
		while wall_sheen_pool.size() < visible_count:
			var shn := TextureRect.new()
			shn.name = "WallTileTopSheen_%d" % wall_sheen_pool.size()
			shn.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			shn.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			shn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			shn.mouse_filter = Control.MOUSE_FILTER_IGNORE
			shn.texture = top_sheen_tex
			shn.modulate = Color(1.0, 1.0, 1.0, 0.44)
			wall_top_gloss_host.add_child(shn)
			wall_sheen_pool.append(shn)
	var ped_offset := Vector2(clampf(tile_size.x * 0.05, 0.8, 2.0), clampf(tile_size.y * 0.145, 2.4, 4.6))
	var shadow_offset := Vector2(clampf(tile_size.x * 0.09, 1.4, 3.0), clampf(tile_size.y * 0.19, 3.2, 5.8))
	var shadow_pad := Vector2(tile_size.x * 0.14, tile_size.y * 0.14) if using_soft_shadow else Vector2.ZERO
	var double_extra_y := clampf(tile_size.y * (0.30 if horizontal else 0.25), 5.2 if horizontal else 4.4, 6.8 if horizontal else 5.4)
	if not horizontal and capacity_count > 0 and size.y > 1.0:
		var v_pitch_actual := minf(size.y / float(capacity_count), tile_size.y * 4.0 / 3.0)
		double_extra_y = minf(double_extra_y, maxf(2.4, v_pitch_actual - tile_size.y - 1.5))
	if wall_continuous_shadow_rect != null and is_instance_valid(wall_continuous_shadow_rect):
		if visible_count >= 2:
			var first_c := face_center_for_layout(0, capacity_count, horizontal, size, tile_size, visible_count)
			var last_c := face_center_for_layout(visible_count - 1, capacity_count, horizontal, size, tile_size, visible_count)
			wall_continuous_shadow_rect.visible = true
			if horizontal:
				var span_w := absf(last_c.x - first_c.x) + tile_size.x * 1.38
				var band_h := tile_size.y + double_extra_y + 5.0
				var mid_x := (first_c.x + last_c.x) * 0.5
				wall_continuous_shadow_rect.rotation = 0.0
				wall_continuous_shadow_rect.size = Vector2(roundf(span_w), roundf(band_h))
				wall_continuous_shadow_rect.pivot_offset = wall_continuous_shadow_rect.size * 0.5
				wall_continuous_shadow_rect.position = Vector2(roundf(mid_x - span_w * 0.5 + 1.0), roundf(first_c.y - tile_size.y * 0.5 - 0.5))
				wall_continuous_shadow_rect.modulate = Color(1.0, 1.0, 1.0, 0.42 if high_contrast_mode else 0.58)
			else:
				var span_h := absf(last_c.y - first_c.y) + tile_size.y + double_extra_y + 8.0
				var band_w := tile_size.x + 12.0
				var mid_y := (first_c.y + last_c.y) * 0.5 + double_extra_y * 0.35
				wall_continuous_shadow_rect.rotation = PI * 0.5
				wall_continuous_shadow_rect.size = Vector2(roundf(span_h), roundf(band_w))
				wall_continuous_shadow_rect.pivot_offset = wall_continuous_shadow_rect.size * 0.5
				wall_continuous_shadow_rect.position = Vector2(roundf(first_c.x - span_h * 0.5 + 1.5), roundf(mid_y - band_w * 0.5))
				wall_continuous_shadow_rect.modulate = Color(1.0, 1.0, 1.0, 0.38 if high_contrast_mode else 0.52)
		else:
			wall_continuous_shadow_rect.visible = false
	var active_felt_shadow_alpha := 0.56 if high_contrast_mode else 0.76
	var active_soft_shadow_alpha := 0.50 if high_contrast_mode else 0.66
	for index in range(wall_face_pool.size()):
		var face := wall_face_pool[index]
		face.visible = index < visible_count
		if index < wall_shadow_pool.size():
			wall_shadow_pool[index].visible = face.visible
		if index < wall_pedestal_pool.size():
			wall_pedestal_pool[index].visible = face.visible
		if index < wall_sheen_pool.size():
			wall_sheen_pool[index].visible = face.visible and top_sheen_tex != null and not high_contrast_mode
		if not face.visible:
			continue
		# Center remaining stacks along the wall track around the table compass and pixel-snap faces.
		var center := face_center_for_layout(index, capacity_count, horizontal, size, tile_size, visible_count)
		var base_pos := Vector2(roundf(center.x - tile_size.x * 0.5), roundf(center.y - tile_size.y * 0.5))
		if face.texture != back:
			face.texture = back
		if face.material != corner_mat:
			face.material = corner_mat
		face.position = base_pos
		face.size = tile_size
		if index < wall_sheen_pool.size():
			var shn := wall_sheen_pool[index]
			shn.position = base_pos
			shn.size = tile_size
		var ped_pos := base_pos + Vector2(-0.3, 1.0) if using_double_stack else (base_pos + ped_offset - Vector2(1.0, 0.8))
		var ped_size := Vector2(tile_size.x + 0.6, tile_size.y + double_extra_y) if using_double_stack else (tile_size + Vector2(2.0, 1.8))
		if index < wall_shadow_pool.size():
			var sh := wall_shadow_pool[index]
			sh.texture = shadow_tex if shadow_tex != null else pedestal_tex
			sh.stretch_mode = TextureRect.STRETCH_SCALE if using_felt_shadow else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			sh.modulate = Color(1.0, 1.0, 1.0, active_felt_shadow_alpha if using_felt_shadow else active_soft_shadow_alpha) if using_soft_shadow else Color(0.02, 0.05, 0.04, 0.36 if high_contrast_mode else 0.46)
			if using_felt_shadow:
				var body_w := ped_size.x
				var body_h := ped_size.y
				var bot_mul := 0.215 if horizontal else 0.165
				var side_l := 0.240 if horizontal else 0.195
				var side_r := 0.265 if horizontal else 0.220
				sh.position = Vector2(ped_pos.x - body_w * side_l, ped_pos.y - body_h * 0.170)
				sh.size = Vector2(body_w * (1.0 + side_l + side_r), body_h * (1.0 + 0.170 + bot_mul))
			else:
				sh.position = base_pos + shadow_offset - shadow_pad * 0.5
				sh.size = tile_size + shadow_pad
		if index < wall_pedestal_pool.size():
			var ped := wall_pedestal_pool[index]
			ped.texture = pedestal_tex
			ped.stretch_mode = TextureRect.STRETCH_SCALE if using_double_stack else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ped.modulate = Color(1.0, 1.0, 1.0, 1.0) if using_double_stack else Color(0.98, 1.0, 0.96, 1.0)
			ped.position = ped_pos
			ped.size = ped_size
	set_meta("wall_bitmap_face_count", visible_count)
	set_meta("wall_bitmap_source", WALL_BACK_TEXTURE_PATH)


func get_wall_stack_pedestal_texture() -> Texture2D:
	if wall_stack_pedestal_cache != null:
		return wall_stack_pedestal_cache
	wall_stack_pedestal_cache = load_wall_texture(WALL_STACK_PEDESTAL_V2_PATH)
	if wall_stack_pedestal_cache == null:
		wall_stack_pedestal_cache = load_wall_texture(WALL_STACK_PEDESTAL_PATH)
	if wall_stack_pedestal_cache == null:
		wall_stack_pedestal_cache = load_wall_texture(WALL_STACK_PEDESTAL_FALLBACK_PATH)
	return wall_stack_pedestal_cache


func get_wall_stack_shadow_texture() -> Texture2D:
	if wall_stack_shadow_cache != null:
		return wall_stack_shadow_cache
	wall_stack_shadow_cache = load_wall_texture(WALL_STACK_SHADOW_PATH)
	if wall_stack_shadow_cache == null:
		wall_stack_shadow_cache = load_wall_texture(WALL_STACK_SHADOW_FALLBACK_PATH)
	if wall_stack_shadow_cache == null:
		wall_stack_shadow_cache = get_wall_stack_pedestal_texture()
	return wall_stack_shadow_cache


func get_wall_continuous_shadow_texture() -> Texture2D:
	if wall_continuous_shadow_cache != null:
		return wall_continuous_shadow_cache
	wall_continuous_shadow_cache = load_wall_texture(WALL_CONTINUOUS_SHADOW_PATH)
	return wall_continuous_shadow_cache


func get_wall_back_corner_material() -> ShaderMaterial:
	if wall_back_corner_material_cache != null:
		return wall_back_corner_material_cache
	var shader := Shader.new()
	shader.code = "shader_type canvas_item;\nvarying vec4 v_modulate;\nvoid vertex() {\n\tv_modulate = COLOR;\n}\nvoid fragment() {\n\tvec4 col = texture(TEXTURE, UV);\n\tvec2 p = abs(UV - vec2(0.5)) * vec2(0.7143, 1.0);\n\tvec2 half_ext = vec2(0.334, 0.494);\n\tfloat r = 0.082;\n\tvec2 q = p - (half_ext - vec2(r));\n\tfloat sdf = length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - r;\n\tfloat corner_a = 1.0 - smoothstep(-0.008, 0.006, sdf);\n\tCOLOR = vec4(col.rgb, col.a * corner_a) * v_modulate;\n}\n"
	var mat := ShaderMaterial.new()
	mat.shader = shader
	wall_back_corner_material_cache = mat
	return mat


func get_wall_back_texture() -> Texture2D:
	if wall_back_texture_cache != null:
		return wall_back_texture_cache
	wall_back_texture_cache = load_wall_texture(WALL_BACK_TEXTURE_PATH)
	return wall_back_texture_cache

func get_wall_strip_texture() -> Texture2D:
	if wall_strip_texture_cache != null:
		return wall_strip_texture_cache
	wall_strip_texture_cache = load_wall_texture(WALL_STRIP_TEXTURE_PATH)
	if wall_strip_texture_cache == null:
		wall_strip_texture_cache = load_wall_texture(WALL_STRIP_FALLBACK_TEXTURE_PATH)
	return wall_strip_texture_cache

func get_soft_flash_texture() -> Texture2D:
	if soft_flash_texture_cache != null:
		return soft_flash_texture_cache
	soft_flash_texture_cache = load_wall_texture(SOFT_FLASH_PATH)
	if soft_flash_texture_cache == null:
		soft_flash_texture_cache = get_wall_strip_texture()
	return soft_flash_texture_cache

func get_warning_texture() -> Texture2D:
	if warning_texture_cache != null:
		return warning_texture_cache
	warning_texture_cache = load_wall_texture(WARNING_PATH)
	if warning_texture_cache == null:
		warning_texture_cache = load_wall_texture(WARNING_FALLBACK_PATH)
	if warning_texture_cache == null:
		warning_texture_cache = get_soft_flash_texture()
	return warning_texture_cache

func load_wall_texture(path: String) -> Texture2D:
	if not ResourceLoader.exists(path):
		return null
	var import_path := path + ".import"
	if FileAccess.file_exists(import_path):
		var import_cfg := ConfigFile.new()
		if import_cfg.load(import_path) != OK:
			return null
		var imported_path := str(import_cfg.get_value("remap", "path", ""))
		if imported_path == "" or not FileAccess.file_exists(ProjectSettings.globalize_path(imported_path)):
			return null
	var imported_texture = ResourceLoader.load(path, "Texture2D")
	return imported_texture as Texture2D if imported_texture is Texture2D else null
