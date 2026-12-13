extends "res://phase7/formation.gd"

const FOOT_OFFSET := Vector2(-32, -61)

var shield: AnimatedSprite2D
var dokkaebi: AnimatedSprite2D
var foreground: Node2D

func _ready() -> void:
	super._ready()
	shield = _make_lead("ShieldSoldier", "shield", &"guard")
	dokkaebi = _make_lead("HammerDokkaebi", "dokkaebi", &"telegraph")
	# Draw the near ranks and combat cues over both lead sprites.
	foreground = Node2D.new()
	foreground.name = "Foreground"
	foreground.draw.connect(_draw_overlay)
	add_child(foreground)

func _make_lead(node_name: String, file_name: String, special: StringName) -> AnimatedSprite2D:
	var sprite := AnimatedSprite2D.new()
	sprite.name = node_name
	sprite.centered = false
	sprite.offset = FOOT_OFFSET
	var path := "res://phase8/art/" + file_name + ".png"
	var sheet: Texture2D
	if ResourceLoader.exists(path, "Texture2D"):
		sheet = load(path) as Texture2D
	elif FileAccess.file_exists(path):
		var image := Image.load_from_file(path)
		if image != null and not image.is_empty():
			sheet = ImageTexture.create_from_image(image)
	if sheet != null and sheet.get_size() == Vector2(448, 64):
		var frames := SpriteFrames.new()
		frames.remove_animation(&"default")
		var names := [&"idle", &"idle", &"ready", &"attack", special, &"hit", &"down"]
		for index in range(names.size()):
			var clip: StringName = names[index]
			if not frames.has_animation(clip):
				frames.add_animation(clip)
			var tile := AtlasTexture.new()
			tile.atlas = sheet
			tile.region = Rect2(Vector2(index * TILE.x, 0), TILE)
			frames.add_frame(clip, tile)
		sprite.sprite_frames = frames
		sprite.animation = &"idle"
	add_child(sprite)
	return sprite

func _draw_lead(texture: Texture2D, feet: Vector2, facing: float, pose: StringName, tint: Color) -> void:
	var sprite := shield if facing > 0.0 else dokkaebi
	if sprite.sprite_frames == null:
		super._draw_lead(texture, feet, facing, pose, tint)
		return
	var clip := &"ready" if pose == &"windup" else pose
	sprite.animation = clip
	sprite.frame = frame_for(&"idle") if clip == &"idle" else 0
	sprite.position = _lead_position(feet, facing, pose)
	sprite.self_modulate = Color("#ffb3a0") if pose == &"hit" else Color.WHITE

func _draw_foreground() -> void:
	foreground.queue_redraw()

func _draw_overlay() -> void:
	if shield.sprite_frames != null:
		_draw_reduced_pose_cue(LEAD_ALLY, ally_pose, AQUA, foreground)
	if dokkaebi.sprite_frames != null:
		_draw_reduced_pose_cue(LEAD_FOE, enemy_pose, RED, foreground)
	_draw_foreground_on(foreground)
