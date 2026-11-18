extends "res://phase4/battle.gd"

const PixelFighters = preload("res://phase5/pixel_fighters.gd")
const BORDER := Color("#5c5847")
const HUD := Color("#242923")
const TEAL := Color("#85bfad")
const CORAL := Color("#e6a58a")

func _ready() -> void:
	fighters.free()
	fighters = PixelFighters.new()
	fighters.name = "PixelFighters"
	super._ready()

	var backdrop := get_child(0) as ColorRect
	backdrop.color = Color("#151b19")
	var margin := get_child(1) as MarginContainer
	for edge in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + edge, 14)
	var stack := margin.get_child(0) as VBoxContainer
	stack.add_theme_constant_override("separation", 5)

	var title := find_child("Title", true, false) as Label
	var title_row := HBoxContainer.new()
	stack.add_child(title_row)
	stack.move_child(title_row, 0)
	title.reparent(title_row)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 29)
	var effects := CheckButton.new()
	effects.name = "ReducedEffects"
	effects.text = "효과 줄이기"
	effects.accessibility_name = effects.text
	effects.accessibility_description = "움직임을 줄입니다. 전투 규칙과 자동 진행은 같습니다."
	effects.tooltip_text = effects.accessibility_description
	effects.toggled.connect(fighters.set_reduced_effects)
	title_row.add_child(effects)

	arena.clip_contents = true
	arena.custom_minimum_size.y = 290
	arena.resized.connect(_resize_stage_frame)
	var frame := Panel.new()
	frame.name = "StageFrame"
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	arena.add_child(frame)
	arena.move_child(frame, 0)
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.add_theme_stylebox_override("panel", _box(Color("#111817"), BORDER, 2, 0))

	forecast.add_theme_font_size_override("font_size", 19)
	forecast.add_theme_stylebox_override("normal", _box(HUD, BORDER, 1, 4))
	charge.add_theme_font_size_override("font_size", 17)
	charge.add_theme_stylebox_override("normal", _box(Color("#242d27"), Color("#48675f"), 1, 4))
	var event_slot := Control.new()
	event_slot.clip_contents = true
	event_slot.custom_minimum_size.y = 79
	event_slot.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var event_index := events.get_index()
	stack.add_child(event_slot)
	stack.move_child(event_slot, event_index)
	events.reparent(event_slot)
	events.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	events.max_lines_visible = 3
	events.add_theme_font_size_override("font_size", 16)
	events.add_theme_stylebox_override("normal", _box(Color("#1b2420"), Color("#31433b"), 1, 4))
	status.add_theme_font_size_override("font_size", 18)
	countdown.add_theme_font_size_override("font_size", 17)
	for hp in [ally_hp, enemy_hp]:
		var column := hp.get_parent() as VBoxContainer
		column.add_theme_constant_override("separation", 0)
		(column.get_child(0) as Label).add_theme_font_size_override("font_size", 20)
		(column.get_child(1) as Label).add_theme_font_size_override("font_size", 13)
		hp.add_theme_font_size_override("font_size", 16)
	ally_hp.add_theme_color_override("font_color", TEAL)
	enemy_hp.add_theme_color_override("font_color", CORAL)

	for button: Button in [one, two, find_child("Restart", true, false)]:
		var is_burst := button == one or button == two
		var accent := Color("#8e764b") if is_burst else Color("#53665a")
		button.add_theme_stylebox_override("normal", _box(Color("#34382c"), accent, 1, 6))
		button.add_theme_stylebox_override("hover", _box(Color("#484537"), GOLD, 2, 5))
		button.add_theme_stylebox_override("pressed", _box(Color("#514432"), GOLD, 2, 5))
		button.add_theme_stylebox_override("disabled", _box(Color("#272c26"), Color("#485148"), 1, 6))
		var focus := _box(Color.TRANSPARENT, GOLD, 2, 0)
		focus.draw_center = false
		button.add_theme_stylebox_override("focus", focus)
		button.add_theme_color_override("font_disabled_color", Color("#a2a697"))
	_resize_stage_frame()

func _resize_fighters() -> void:
	_resize_stage_frame()

func _resize_stage_frame() -> void:
	var available := arena.size - Vector2(4, 4)
	var fit := maxf(0.0, minf(available.x / 450.0, available.y / 180.0))
	fighters.scale = Vector2.ONE * fit
	fighters.position = ((arena.size - Vector2(450, 180) * fit) * 0.5).round()

func _box(fill: Color, edge: Color, width: int, inset: float) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_border_width_all(width)
	box.set_content_margin_all(inset)
	return box
