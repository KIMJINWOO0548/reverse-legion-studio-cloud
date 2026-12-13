extends "res://phase6/battle.gd"

const Formation = preload("res://phase7/formation.gd")
const FORMATION_SIZE := Vector2(432, 216)
const FRAME_INSET := Vector2(2, 2)

@export var formation_script: Script = Formation

var ally_bar: ProgressBar
var enemy_bar: ProgressBar
var details_overlay: PanelContainer
var detail_toggle: Button

func _ready() -> void:
	super._ready()
	fighters.free()
	var formation: Formation = formation_script.new()
	fighters = formation
	fighters.name = "Formation"
	arena.add_child(fighters)
	var reduced := find_child("ReducedEffects", true, false) as CheckButton
	reduced.toggled.connect(formation.set_reduced_effects)

	var stack := arena.get_parent() as VBoxContainer
	stack.add_theme_constant_override("separation", 5)
	var title := find_child("Title", true, false) as Label
	title.add_theme_font_size_override("font_size", 22)
	var title_row := title.get_parent() as HBoxContainer
	title_row.add_theme_constant_override("separation", 10)
	var turn_row := status.get_parent() as HBoxContainer
	status.reparent(title_row)
	title_row.move_child(status, 1)
	status.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	status.custom_minimum_size.x = 236
	status.add_theme_font_size_override("font_size", 15)
	countdown.reparent(title_row)
	title_row.move_child(countdown, 2)
	countdown.custom_minimum_size.x = 114
	countdown.add_theme_font_size_override("font_size", 14)
	turn_row.free()
	detail_toggle = Button.new()
	detail_toggle.name = "DetailsToggle"
	detail_toggle.text = "기록"
	detail_toggle.accessibility_name = "전투 기록"
	detail_toggle.tooltip_text = "최근 전투 결과를 펼칩니다."
	detail_toggle.pressed.connect(_toggle_details)
	title_row.add_child(detail_toggle)

	ally_bar = _compact_hp(ally_hp, "AllyHPBar", Combat.ALLY_HP, TEAL)
	enemy_bar = _compact_hp(enemy_hp, "EnemyHPBar", Combat.ENEMY_HP, CORAL)
	arena.custom_minimum_size.y = 436

	var readouts := HBoxContainer.new()
	readouts.add_theme_constant_override("separation", 6)
	var readout_index := forecast.get_index()
	stack.add_child(readouts)
	stack.move_child(readouts, readout_index)
	forecast.reparent(readouts)
	charge.reparent(readouts)
	forecast.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	forecast.add_theme_font_size_override("font_size", 15)
	charge.add_theme_font_size_override("font_size", 15)
	charge.custom_minimum_size.x = 236

	var old_event_slot := events.get_parent()
	details_overlay = PanelContainer.new()
	details_overlay.name = "DetailsOverlay"
	details_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	details_overlay.z_index = 1
	arena.add_child(details_overlay)
	details_overlay.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	details_overlay.offset_left = 10
	details_overlay.offset_right = -10
	details_overlay.offset_top = 10
	details_overlay.add_theme_stylebox_override("panel", _box(Color("#17201ff2"), BORDER, 1, 7))
	events.reparent(details_overlay)
	events.mouse_filter = Control.MOUSE_FILTER_IGNORE
	events.remove_theme_stylebox_override("normal")
	details_overlay.hide()
	old_event_slot.free()

	one.text = "◇ 1칸 역습"
	two.text = "◇◇ 2칸 역습"
	for button: Button in [one, two, find_child("Restart", true, false)]:
		button.custom_minimum_size.y = 44
	_resize_stage_frame()
	_render()
	_show_forecast_pose()

func _compact_hp(hp: Label, node_name: String, maximum: int, tint: Color) -> ProgressBar:
	var column := hp.get_parent() as VBoxContainer
	var name_label := column.get_child(0) as Label
	name_label.add_theme_font_size_override("font_size", 16)
	var motif := column.get_child(1) as Label
	hp.accessibility_name = name_label.text + " 체력"
	hp.accessibility_description = motif.text
	motif.hide()
	hp.add_theme_font_size_override("font_size", 13)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	column.add_child(row)
	hp.reparent(row)
	var bar := ProgressBar.new()
	bar.name = node_name
	bar.max_value = maximum
	bar.value = maximum
	bar.show_percentage = false
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.custom_minimum_size.y = 8
	bar.add_theme_stylebox_override("background", _box(Color("#26342e"), Color("#526459"), 1, 0))
	bar.add_theme_stylebox_override("fill", _box(tint, tint.darkened(0.3), 1, 0))
	row.add_child(bar)
	if hp.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT:
		row.move_child(bar, 0)
	return bar

func _toggle_details() -> void:
	details_overlay.visible = not details_overlay.visible
	detail_toggle.text = "닫기" if details_overlay.visible else "기록"

func _restart() -> void:
	super._restart()
	if details_overlay != null:
		details_overlay.hide()
		detail_toggle.text = "기록"

func _render() -> void:
	super._render()
	if ally_bar == null:
		return
	ally_bar.value = combat.ally_hp
	enemy_bar.value = combat.enemy_hp
	ally_hp.text = "%d / %d" % [combat.ally_hp, Combat.ALLY_HP]
	enemy_hp.text = "%d / %d" % [combat.enemy_hp, Combat.ENEMY_HP]
	match combat.result:
		&"win":
			status.text = "승리 · %d틱" % combat.turn
		&"defeat":
			status.text = "패배 · 방패병 쓰러짐"
		&"timeout":
			status.text = "패배 · 턴 제한"
	for event in latest_events:
		match event["kind"]:
			&"cancel":
				forecast.text = "✓ 강공격 취소   |   " + forecast.text
			&"charge":
				forecast.text = "◆ 흡수 +1   |   " + forecast.text
			&"burst":
				if combat.result == &"win":
					forecast.text = "◇ %d칸 역습 · 피해 %d" % [event["cost"], event["damage"]]

func _resize_stage_frame() -> void:
	var canvas_to_screen := _physical_canvas() * arena.get_global_transform_with_canvas()
	last_arena_transform = canvas_to_screen
	if is_zero_approx(canvas_to_screen.determinant()):
		return
	var start := (canvas_to_screen * FRAME_INSET).ceil()
	var end := (canvas_to_screen * (arena.size - FRAME_INSET)).floor()
	var available := end - start
	var fit := maxi(1, floori(minf(available.x / FORMATION_SIZE.x, available.y / FORMATION_SIZE.y)))
	var position_on_screen := start + ((available - FORMATION_SIZE * fit) * 0.5).floor()
	var target := Transform2D(Vector2(fit, 0), Vector2(0, fit), position_on_screen)
	fighters.transform = canvas_to_screen.affine_inverse() * target
