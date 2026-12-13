extends Node2D

const SCREEN := Rect2(0, 0, 1600, 900)
const PAPER := Color("#fff4d3")
const GOLD := Color("#ffce69")
const JADE := Color("#77efd7")
const ASH := Color("#b9bfd1")
const INK := Color("#151323")
const WINE := Color("#392840")
const RED := Color("#ff927e")
const BRASS := Color("#bd8958")
const SLATE := Color("#302c44")
const NAMES := {"guard":"방패병", "archer":"각궁수", "blade":"환도 검사", "monk":"호법승", "mage":"도사", "imp":"삐딱 도깨비", "brute":"돌장승", "ghost":"청사초롱", "boatman":"뱃사공", "tiger":"산군"}
var font := FontFile.new()
var troops := preload("res://phase9/troops.gd").new()
var clock := 0.0
var quiet_motion := false
var regions: Array[Dictionary] = []
var focus_id := ""
var mouse_active := false

func setup_art() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var path := "res://phase9/font/neodgm.ttf"
	if FileAccess.file_exists(path):
		font.load_dynamic_font(path)
	else:
		font = load(path) as FontFile
	font.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	font.hinting = TextServer.HINTING_NONE
	font.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	font.oversampling = 1.0

func label(words: String, x: float, baseline: float, px := 28, tint := PAPER, align := 0, limit := 0.0) -> void:
	var width := font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	while limit > 0 and width > limit and px > 16:
		px -= 1
		width = font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var start := Vector2(roundf(x - align * width * 0.5), baseline)
	draw_string(font, start + Vector2(0, 3), words, HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color(INK, tint.a))
	draw_string(font, start, words, HORIZONTAL_ALIGNMENT_LEFT, -1, px, tint)

func center(words: String, baseline: float, px := 28, tint := PAPER, limit := 0.0) -> void:
	label(words, 800, baseline, px, tint, 1, limit)

func diamond(p: Vector2, r: float, tint: Color) -> void:
	for i in range(-2, 3):
		var span := (3 - absi(i)) * r / 3
		draw_rect(Rect2(p.x - span, p.y + (i - 0.5) * r / 2.5, span * 2, r / 2.5 + 1), tint)

func rule(x1: float, x2: float, y: float, tint := BRASS) -> void:
	draw_rect(Rect2(x1, y, x2 - x1, 4), tint)
	diamond(Vector2(x1, y + 2), 7, tint)
	diamond(Vector2(x2, y + 2), 7, tint)

func cut(rect: Rect2, tint: Color, corner := 8.0) -> void:
	draw_rect(Rect2(rect.position + Vector2(corner, 0), rect.size - Vector2(corner * 2, 0)), tint)
	for x in [rect.position.x, rect.end.x - corner]:
		draw_rect(Rect2(x, rect.position.y + corner, corner, rect.size.y - corner * 2), tint)

func panel(rect: Rect2, fill := SLATE, line := BRASS) -> void:
	cut(Rect2(rect.position + Vector2(0, 6), rect.size), INK, 12)
	cut(rect, INK, 12)
	cut(rect.grow(-4), line)
	cut(rect.grow(-8), fill)
	draw_rect(Rect2(rect.position.x + 12, rect.position.y + 8, rect.size.x - 24, 4), Color.WHITE * Color(1, 1, 1, 0.12))
	draw_rect(Rect2(rect.position.x + 12, rect.end.y - 14, rect.size.x - 24, 6), Color(INK, 0.48))

func actor(kind: String, foot: Vector2, scale_px := 2.0, pose := 0, reverse := false, tint := Color.WHITE) -> void:
	var tex: Texture2D = troops.get_frame(kind, pose)
	var size := tex.get_size() * scale_px
	var pos := (foot - Vector2(size.x * 0.5, size.y)).round()
	draw_texture_rect(tex, Rect2(pos, Vector2(-size.x if reverse else size.x, size.y)), false, tint)

func hot(id: String, area: Rect2, enabled := true) -> bool:
	if not enabled:
		return false
	regions.append({"id":id, "rect":area})
	return focus_id == id

func over(p: Vector2) -> String:
	for zone in regions:
		if zone.rect.has_point(p):
			return zone.id
	return ""

func focus_step(direction: int) -> void:
	if regions.is_empty():
		return
	var index := -1
	for i in range(regions.size()):
		if regions[i].id == focus_id:
			index = i
			break
	if index < 0:
		index = -1 if direction > 0 else 0
	focus_id = regions[posmod(index + direction, regions.size())].id
	mouse_active = false
	queue_redraw()

func button(id: String, words: String, rect: Rect2, primary := false, enabled := true, px := 28) -> void:
	var active := hot(id, rect, enabled)
	var bg := Color("#903d40") if primary else SLATE
	var edge := GOLD if primary else Color("#82687b")
	panel(rect, bg.lightened(0.13) if active else bg, PAPER if active else edge)
	label(words, rect.get_center().x, rect.get_center().y + px * 0.33, px, GOLD if active else (PAPER if enabled else ASH), 1, rect.size.x - 28)

func link(id: String, words: String, rect: Rect2) -> void:
	var active := hot(id, rect)
	label(words, rect.get_center().x, rect.get_center().y + 9, 24, GOLD if active else PAPER, 1)
	if active:
		rule(rect.position.x + 10, rect.end.x - 10, rect.end.y - 4)
