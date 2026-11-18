extends "res://phase5/battle.gd"

const RefinedFighters = preload("res://phase6/refined_fighters.gd")
const STAGE_SIZE := Vector2(432, 142)
const WINDUP_TIME := 0.24

var anticipated_turn := 0
var last_arena_transform := Transform2D.IDENTITY

func _ready() -> void:
	super._ready()
	var reduced := find_child("ReducedEffects", true, false) as CheckButton
	fighters.free()
	var refined := RefinedFighters.new()
	fighters = refined
	fighters.name = "RefinedFighters"
	arena.add_child(fighters)
	reduced.toggled.connect(refined.set_reduced_effects)
	_resize_stage_frame()
	_show_forecast_pose()

func _restart() -> void:
	anticipated_turn = 0
	super._restart()

func _process(delta: float) -> void:
	super._process(delta)
	if _physical_canvas() * arena.get_global_transform_with_canvas() != last_arena_transform:
		_resize_stage_frame()
	if combat.result != &"active" or anticipated_turn == combat.turn:
		return
	if timer.time_left > WINDUP_TIME or timer.is_stopped():
		return
	anticipated_turn = combat.turn
	if combat.reserved > 0 or combat.scheduled_damage() == 0:
		fighters.set_pose(&"windup", &"telegraph" if combat.scheduled_damage() > 0 else &"idle")
	elif combat.is_guard_turn():
		fighters.set_pose(&"guard", &"windup")
	else:
		fighters.set_pose(&"idle", &"windup")

func _resize_stage_frame() -> void:
	var arena_to_screen := _physical_canvas() * arena.get_global_transform_with_canvas()
	last_arena_transform = arena_to_screen
	if is_zero_approx(arena_to_screen.determinant()):
		return

	# Snap in screen coordinates after the project's viewport stretch.
	var physical_start := (arena_to_screen * Vector2(2, 2)).ceil()
	var physical_end := (arena_to_screen * (arena.size - Vector2(2, 2))).floor()
	var physical_size := physical_end - physical_start
	var fit := maxi(1, floori(minf(physical_size.x / STAGE_SIZE.x, physical_size.y / STAGE_SIZE.y)))
	var top_left := physical_start + ((physical_size - STAGE_SIZE * fit) * 0.5).floor()
	var physical_transform := Transform2D(Vector2(fit, 0), Vector2(0, fit), top_left)
	fighters.transform = arena_to_screen.affine_inverse() * physical_transform

func _physical_canvas() -> Transform2D:
	return get_viewport().get_final_transform()
