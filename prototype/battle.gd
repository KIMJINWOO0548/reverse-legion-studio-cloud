extends Control

const Combat = preload("res://combat.gd")
const CREAM := Color("#f8edcf")
const MUTED := Color("#c6c6ae")
const GOLD := Color("#f4c779")
const INK := Color("#152222")
const PANEL := Color("#223332")

var combat := Combat.new()
var status: Label
var telegraph: Label
var events: Label
var charge: Label
var ally_hp: Label
var enemy_hp: Label
var ally_shape: Polygon2D
var enemy_shape: Polygon2D
var actions: Array[Button] = []
var burst: Button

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
		margin.add_theme_constant_override("margin_" + edge, 28)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 12)
	margin.add_child(stack)

	_label(stack, "Title", "역전 군단", 35, CREAM)
	status = _label(stack, "Status", "", 20, GOLD)

	var field := HBoxContainer.new()
	field.add_theme_constant_override("separation", 12)
	stack.add_child(field)
	ally_shape = _fighter(field, true)
	enemy_shape = _fighter(field, false)

	telegraph = _label(stack, "Telegraph", "", 20, GOLD)
	charge = _label(stack, "Charge", "", 18, CREAM)
	events = _label(stack, "Events", "", 18, MUTED)
	events.size_flags_vertical = Control.SIZE_EXPAND_FILL
	events.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	var controls := HBoxContainer.new()
	controls.add_theme_constant_override("separation", 8)
	stack.add_child(controls)
	actions.append(_button(controls, "Wait", "대기", "아무 행동 없이 한 턴을 보냅니다.", &"wait"))
	actions.append(_button(controls, "Attack", "공격", "살아남으면 피해 5를 줍니다.", &"attack"))
	actions.append(_button(controls, "Guard", "방어", "최대 8 차단. 충전 기회 피해의 절반 이상을 막으면 1칸을 얻습니다.", &"guard"))
	burst = _button(controls, "Burst", "역전로 발동", "한 칸은 피해 10과 같은 턴 강공격 취소, 두 칸은 피해 25.", &"burst")
	var restart := _button(controls, "Restart", "재시작", "전투를 처음부터 다시 시작합니다.")
	restart.pressed.connect(_restart)
	_restart()

func _fighter(parent: Control, is_ally: bool) -> Polygon2D:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := StyleBoxFlat.new()
	style.bg_color = PANEL
	style.set_content_margin_all(14)
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)
	var column := VBoxContainer.new()
	panel.add_child(column)
	var title := "산문 방패병" if is_ally else "돌망치 도깨비"
	_label(column, "FighterName", title, 23, CREAM)
	_label(column, "Motif", "창작 병종 · 착호갑사 모티브" if is_ally else "창작 적 · 도깨비 모티브", 15, MUTED)

	var drawing := Control.new()
	drawing.custom_minimum_size = Vector2(0, 72)
	drawing.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(drawing)
	var shape := Polygon2D.new()
	if is_ally:
		shape.polygon = PackedVector2Array([Vector2(12, 12), Vector2(62, 12), Vector2(57, 46), Vector2(37, 64), Vector2(17, 46)])
	else:
		shape.polygon = PackedVector2Array([Vector2(12, 12), Vector2(56, 12), Vector2(68, 25), Vector2(56, 38), Vector2(43, 38), Vector2(43, 64), Vector2(31, 64), Vector2(31, 38), Vector2(12, 38)])
	drawing.add_child(shape)
	if is_ally:
		ally_hp = _label(column, "AllyHP", "", 18, CREAM)
	else:
		enemy_hp = _label(column, "EnemyHP", "", 18, CREAM)
	return shape

func _label(parent: Control, node_name: String, content: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.name = node_name
	label.text = content
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label

func _button(parent: Control, node_name: String, content: String, help: String, action := &"") -> Button:
	var button := Button.new()
	button.name = node_name
	button.text = content
	button.tooltip_text = help
	button.accessibility_name = content
	button.accessibility_description = help
	button.custom_minimum_size.y = 46
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(button)
	if action != &"":
		button.pressed.connect(_act.bind(action))
	return button

func _restart() -> void:
	combat = Combat.new()
	events.text = "아직 행동하지 않았습니다."
	_render()
	actions[0].grab_focus()

func _act(action: StringName) -> void:
	if combat.result != &"active" or (action == &"burst" and not combat.can_burst()):
		return
	var lines := PackedStringArray()
	match action:
		&"wait": lines.append("대기 · 턴을 보냈습니다.")
		&"attack": lines.append("공격 · 적의 타격 이후 반격합니다.")
		&"guard": lines.append("방어 · 방패를 들었습니다.")
		&"burst": lines.append("역전로 · 발동했습니다.")
	for event in combat.step(action):
		match event["kind"]:
			&"enemy_hit":
				lines.append("적 피해 %d → 차단 %d → 체력 −%d" % [event["raw"], event["blocked"], event["lost"]])
			&"charge":
				lines.append("역전로 충전 +1 · %d / 2" % event["charge"])
			&"burst":
				lines.append("충전 %d칸 소모 · 역습 피해 %d" % [event["spent"], event["damage"]])
			&"cancel":
				lines.append("같은 턴의 강공격 취소")
			&"ally_hit":
				lines.append("방패병의 공격 · 적 체력 −%d" % event["lost"])
	events.text = "\n".join(lines)
	_render()

func _render() -> void:
	ally_hp.text = "체력  %d / %d" % [combat.ally_hp, Combat.ALLY_MAX_HP]
	enemy_hp.text = "체력  %d / %d" % [combat.enemy_hp, Combat.ENEMY_MAX_HP]
	var active := combat.result == &"active"
	var forecast := combat.forecast()
	var heavy: bool = forecast.get("kind") == &"heavy"
	ally_shape.color = Color("#87cab8") if combat.ally_hp > 0 else MUTED.darkened(0.45)
	enemy_shape.color = GOLD if heavy else Color("#e59a7e")
	if combat.enemy_hp == 0:
		enemy_shape.color = MUTED.darkened(0.45)

	status.text = "턴 %d / %d · 행동 선택" % [combat.turn, Combat.TURN_LIMIT]
	telegraph.text = "◇ 이번 턴 · 예정된 적 공격 없음"
	if not forecast.is_empty():
		var kind := "▲ 강공격" if heavy else "◇ 충전 기회"
		telegraph.text = "%s · 이번 턴 적 피해 %d" % [kind, forecast["damage"]]
	match combat.result:
		&"win": status.text = "승리 · %d턴에 도깨비를 쓰러뜨렸습니다." % combat.turn
		&"defeat": status.text = "패배 · 방패병이 쓰러졌습니다."
		&"timeout": status.text = "패배 · 8턴 제한을 넘겼습니다."
	if not active:
		telegraph.text = "전투 종료 · 재시작할 수 있습니다."
	charge.text = "역전로  %s%s  %d / 2" % ["■" if combat.charge > 0 else "□", "■" if combat.charge > 1 else "□", combat.charge]
	if combat.burst_used:
		charge.text += " · 이번 전투 사용 완료"
	elif combat.can_burst():
		charge.text += " · 발동 가능"
	else:
		charge.text += " · 충전 필요" if active else " · 종료"
	for button in actions:
		button.disabled = not active
	burst.disabled = not combat.can_burst()
