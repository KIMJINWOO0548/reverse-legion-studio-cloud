extends Control

const Combat = preload("res://phase4/combat.gd")
const Fighters = preload("res://phase4/fighters.gd")
const INTERVAL := 1.6
const ARENA_SIZE := Vector2(820, 230)
const CREAM := Color("#f9edcf")
const MUTED := Color("#c4c6b2")
const GOLD := Color("#f4c779")
const INK := Color("#152222")

var combat := Combat.new()
var timer := Timer.new()
var status: Label
var countdown: Label
var forecast: Label
var charge: Label
var events: Label
var ally_hp: Label
var enemy_hp: Label
var one: Button
var two: Button
var arena: Control
var fighters := Fighters.new()
var visual_time := 0.0
var latest_events: Array[Dictionary] = []

func _ready() -> void:
	var font := SystemFont.new()
	font.font_names = ["Noto Sans CJK KR", "Malgun Gothic", "Apple SD Gothic Neo", "NanumGothic"]
	font.allow_system_fallback = true
	theme = Theme.new()
	theme.default_font = font
	theme.default_font_size = 18
	var backdrop := ColorRect.new()
	backdrop.color = INK
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margin := MarginContainer.new()
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for edge in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + edge, 26)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 10)
	margin.add_child(stack)

	_label(stack, "Title", "역전 군단", 34, CREAM)
	var header := HBoxContainer.new()
	stack.add_child(header)
	status = _label(header, "Status", "", 20, GOLD)
	status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	countdown = _label(header, "Countdown", "", 19, MUTED)
	countdown.custom_minimum_size.x = 160
	countdown.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	var names := HBoxContainer.new()
	names.add_theme_constant_override("separation", 12)
	stack.add_child(names)
	ally_hp = _fighter_hud(names, "산문 방패병", "착호갑사 모티브 · 창작 병종", HORIZONTAL_ALIGNMENT_LEFT)
	enemy_hp = _fighter_hud(names, "돌망치 도깨비", "도깨비 모티브 · 창작 적", HORIZONTAL_ALIGNMENT_RIGHT)

	arena = Control.new()
	arena.custom_minimum_size.y = ARENA_SIZE.y
	stack.add_child(arena)
	arena.add_child(fighters)
	arena.resized.connect(_resize_fighters)

	forecast = _label(stack, "Forecast", "", 21, GOLD)
	charge = _label(stack, "Charge", "", 19, CREAM)
	events = _label(stack, "Events", "", 18, MUTED)
	events.size_flags_vertical = Control.SIZE_EXPAND_FILL
	events.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	var controls := HBoxContainer.new()
	controls.add_theme_constant_override("separation", 8)
	stack.add_child(controls)
	one = _button(controls, "BurstOne", "1칸 역습", "피해 10 · 이번 틱 강공격을 취소합니다.")
	one.pressed.connect(_reserve.bind(1))
	two = _button(controls, "BurstTwo", "2칸 역습", "피해 25 · 다음 자동 해결에서 발동합니다.")
	two.pressed.connect(_reserve.bind(2))
	var restart := _button(controls, "Restart", "재시작", "자동전투를 처음부터 다시 시작합니다.")
	restart.pressed.connect(_restart)

	timer.name = "TurnTimer"
	timer.one_shot = true
	timer.timeout.connect(_resolve_turn)
	add_child(timer)
	_restart()

func _process(delta: float) -> void:
	if combat.result != &"active":
		return
	_update_countdown()
	if visual_time > 0.0:
		visual_time -= delta
		if visual_time <= 0.0:
			_show_forecast_pose()

func _resize_fighters() -> void:
	fighters.scale = arena.size / ARENA_SIZE

func _fighter_hud(parent: Control, title: String, motif: String, alignment: HorizontalAlignment) -> Label:
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(column)
	_label(column, "FighterName", title, 23, CREAM).horizontal_alignment = alignment
	_label(column, "Motif", motif, 15, MUTED).horizontal_alignment = alignment
	var hp := _label(column, "HP", "", 18, CREAM)
	hp.horizontal_alignment = alignment
	return hp

func _label(parent: Control, node_name: String, content: String, font_size: int, tint: Color) -> Label:
	var label := Label.new()
	label.name = node_name
	label.text = content
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", tint)
	parent.add_child(label)
	return label

func _button(parent: Control, node_name: String, content: String, help: String) -> Button:
	var button := Button.new()
	button.name = node_name
	button.text = content
	button.tooltip_text = help
	button.accessibility_name = content
	button.accessibility_description = help
	button.custom_minimum_size.y = 46
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(button)
	return button

func _restart() -> void:
	combat = Combat.new()
	latest_events.clear()
	visual_time = 0.0
	fighters.reset_visuals()
	events.text = "자동전투가 시작됐습니다."
	timer.start(INTERVAL)
	_render()
	_show_forecast_pose()

func _reserve(cost: int) -> void:
	if combat.reserve(cost):
		_render()

func _resolve_turn() -> void:
	if combat.result != &"active":
		return
	latest_events = combat.resolve()
	events.text = _describe_events()
	_show_resolution()
	if combat.result == &"active":
		timer.start(INTERVAL)
	else:
		timer.stop()
	_render()

func _describe_events() -> String:
	var lines := PackedStringArray()
	for event in latest_events:
		match event["kind"]:
			&"enemy_hit":
				lines.append("적 피해 %d → 차단 %d → 아군 체력 −%d" % [event["raw"], event["blocked"], event["lost"]])
			&"charge":
				lines.append("역전로 충전 +1 · %d / 2" % event["charge"])
			&"burst":
				lines.append("%d칸 역습 · 피해 %d" % [event["cost"], event["damage"]])
			&"cancel":
				lines.append("이번 틱 강공격 취소")
			&"ally_hit":
				lines.append("방패병의 자동 공격 · 적 체력 −%d" % event["lost"])
	return "\n".join(lines)

func _show_resolution() -> void:
	var ally_pose := &"idle"
	var enemy_pose := &"idle"
	for event in latest_events:
		match event["kind"]:
			&"enemy_hit":
				var blocked: bool = event["blocked"] > 0
				ally_pose = &"guard" if blocked else &"hit"
				enemy_pose = &"attack"
				fighters.play_effect(&"guard" if blocked else &"hit", true)
			&"charge":
				fighters.play_effect(&"absorb", true)
			&"burst":
				ally_pose = &"attack"
				enemy_pose = &"hit"
				fighters.play_effect(&"burst", false)
			&"ally_hit":
				ally_pose = &"attack"
				enemy_pose = &"hit"
				fighters.play_effect(&"hit", false)
	if combat.ally_hp == 0:
		ally_pose = &"down"
	if combat.enemy_hp == 0:
		enemy_pose = &"down"
	fighters.set_pose(ally_pose, enemy_pose)
	visual_time = 0.5

func _show_forecast_pose() -> void:
	var incoming := combat.scheduled_damage() > 0
	fighters.set_pose(&"idle", &"telegraph" if incoming else &"idle")
	if incoming:
		fighters.play_effect(&"telegraph", true)

func _render() -> void:
	ally_hp.text = "체력  %d / %d" % [combat.ally_hp, Combat.ALLY_HP]
	enemy_hp.text = "체력  %d / %d" % [combat.enemy_hp, Combat.ENEMY_HP]
	status.text = "틱 %d / %d · 자동전투" % [combat.turn, Combat.LIMIT]
	if combat.scheduled_damage() == 0:
		forecast.text = "◇ 이번 틱 · 방패병 자동 공격 3"
	elif combat.is_guard_turn():
		forecast.text = "◇ 충전 기회 · 적 피해 %d · 자동 방어" % combat.scheduled_damage()
	else:
		forecast.text = "▲ 강공격 · 적 피해 %d · 방패병 대기" % combat.scheduled_damage()
	var squares := "%s%s" % ["■" if combat.charge > 0 else "□", "■" if combat.charge > 1 else "□"]
	charge.text = "역전로 %s  %d / 2" % [squares, combat.charge]
	if combat.burst_used:
		charge.text += " · 이번 전투 사용 완료"
	elif combat.reserved > 0:
		charge.text += " · %d칸 역습 예약" % combat.reserved
	elif combat.charge > 0:
		charge.text += " · 역습 가능"
	else:
		charge.text += " · 충전 필요" if combat.result == &"active" else " · 종료"
	match combat.result:
		&"win":
			status.text = "승리 · %d틱에 도깨비를 쓰러뜨렸습니다." % combat.turn
		&"defeat":
			status.text = "패배 · 방패병이 쓰러졌습니다."
		&"timeout":
			status.text = "패배 · 8틱 제한을 넘겼습니다."
	if combat.result != &"active":
		forecast.text = "전투 종료 · 재시작할 수 있습니다."
	one.disabled = not combat.can_reserve(1)
	two.disabled = not combat.can_reserve(2)
	_update_countdown()

func _update_countdown() -> void:
	countdown.text = "다음 해결 %.1f초" % timer.time_left if not timer.is_stopped() else "자동전투 종료"
