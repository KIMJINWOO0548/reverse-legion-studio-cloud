extends Node2D
## Lanterns over the tide. The parent owns time so that pausing and scrubbing are deterministic.

const INK := Color("081921")
const SLATE := Color("132e35")
const GOLD := Color("ffac4c")
const WICK := Color("fff2be")
const LIGHTS := [
	Vector3(873, 641, 0.66), Vector3(1325, 617, 0.44), Vector3(982, 582, 0.3),
	Vector3(1448, 726, 0.94), Vector3(801, 768, 1.16),
]
var _time := 0.0
var _lights := 3
var _age := 10.0
var _reduced := false


func frame(seconds: float, lights: int, echo_age: float, reduced: bool) -> void:
	var stamp := 0.0 if reduced else seconds
	var age := echo_age if echo_age >= 0.0 and echo_age < 1.6 else 10.0
	if reduced and _reduced and _age == age and _lights == lights:
		return
	_time = stamp
	_lights = clampi(lights, 0, 5)
	_age = age
	_reduced = reduced
	queue_redraw()


func _draw() -> void:
	_pavilion()
	for index in _lights:
		var light: Vector3 = LIGHTS[index]
		var drift := Vector2(9.0 * sin(_time * 0.36 + index), sin(_time * 1.6 + index))
		_lantern(Vector2(light.x, light.y) + drift * light.z, light.z, float(index))
	for i in 24:
		var phase := float(i) * 83.1
		var life := fposmod(_time * 0.095 + i * 0.37, 1.0)
		var p := Vector2(1150 + sin(phase) * 318 + sin(phase + life * 5) * 11,
				622 + 91 * cos(phase * 3) - life * 216)
		draw_circle(p, 2.1 + 0.9 * cos(phase), Color(WICK, 0.72 * sin(PI * life)), true, -1, true)
	_boat(Vector2(1110, 705 + 1.65 * sin(_time * 1.44)))


func _shape(points: Array, paint: Color, shades: PackedColorArray = PackedColorArray()) -> void:
	var poly := PackedVector2Array()
	for i in range(0, points.size(), 2):
		poly.append(Vector2(points[i], points[i + 1]))
	if shades.is_empty():
		draw_colored_polygon(poly, paint)
	else:
		draw_polygon(poly, shades)
	poly.append(poly[0])
	draw_polyline(poly, Color(paint, paint.a * 0.7), 0.85, true)


func _glow(p: Vector2, radius: float, energy: float) -> void:
	for i in range(12, 0, -1):
		var r := i / 12.0
		draw_circle(p, radius * r, Color(Color("ff8f29"), energy * 0.19 * (1.06 - r)))


func _reflection(p: Vector2, length: float, width: float, power: float) -> void:
	for i in 26:
		var u := i / 26.0
		var angle := p.x + i * 27.31 + _time * 1.79
		var center := p + Vector2(width * sin(angle) * (0.17 + u * 0.52), length * u * u)
		var half := Vector2(width * (0.3 + 0.25 * sin(angle * 2.2)) * (1.0 + u), 0)
		draw_line(center - half, center + half, Color(GOLD.lerp(WICK, u * u), power * (1.0 - u)), 3.4)


func _pavilion() -> void:
	# A small island, with the pavilion reflected in bands of broken ink.
	for i in 39:
		var y := float(i * i) * 0.118
		var edge := 1218.0 + minf(y * 1.8, 93.0) + 31 * sin(i * 14.31 + _time)
		draw_line(Vector2(edge, 560 + y), Vector2(1600, 560 + y), Color(INK, 0.65 - i * 0.016), 4 + i * 0.18)
	_shape([1185,557,1256,550,1281,540,1313,538,1346,528,1495,532,1546,515,1600,509,1600,561,1324,560], INK)
	# Stone platform, balustrade, open bays and stepped bracket ends.
	draw_rect(Rect2(1308, 518, 220, 20), INK)
	draw_rect(Rect2(1301, 515, 234, 4), SLATE)
	for x in [1326, 1386, 1447, 1507]:
		draw_rect(Rect2(x - 5, 436, 10, 81), INK)
		draw_rect(Rect2(x - 13, 439, 26, 9), INK)
		draw_rect(Rect2(x - 9, 448, 18, 6), INK)
		draw_line(Vector2(x-4,454), Vector2(x-4,503), Color("725436"), 4.0)
	for i in 23:
		draw_rect(Rect2(1317 + i * 9, 497, 4, 18), INK)
	draw_rect(Rect2(1310, 495, 216, 4), INK)
	draw_rect(Rect2(1310, 504, 216, 4), INK)
	# Raised ridge and a broad double eave with swept corners.
	_shape([1260,408,1278,414,1305,416,1332,411,1360,399,1375,383,
		1459,383,1474,399,1502,411,1529,416,1556,414,1574,408,
		1564,422,1535,433,1519,443,1315,443,1299,433,1270,422], INK)
	_shape([1261,407,1283,414,1302,414,1331,409,1358,396,1373,379,
		1461,379,1476,396,1503,409,1532,414,1551,414,1573,407,
		1558,418,1528,425,1488,429,1417,430,1346,429,1306,425,1276,418], SLATE)
	for i in range(-15,16):
		var u := i / 15.0
		var a := Vector2(1417 + 41 * u, 383)
		var b := Vector2(1417 + 140 * u, 430 - 11 * pow(u, 4))
		draw_line(a, b, Color(INK,0.75), 3.0)
	_shape([1361,365,1368,373,1386,376,1448,376,1466,373,1473,365,
		1470,378,1460,385,1374,385,1364,378], INK)
	draw_polyline(PackedVector2Array([Vector2(1262,410),Vector2(1280,419),Vector2(1310,426),
		Vector2(1350,430),Vector2(1417,431),Vector2(1484,430),Vector2(1524,426),Vector2(1554,419),
		Vector2(1572,410)]), Color("997446"), 4.0)
	for x in [1280, 1554]:
		draw_line(Vector2(x, 423),Vector2(x, 443), INK, 4.0)
		draw_circle(Vector2(x, 443), 3.4, INK)
		draw_line(Vector2(x, 444),Vector2(x + 2 * sin(_time * 2), 455), INK, 4.0)
	for i in mini(_lights, 3):
		var x: float = [1417,1356,1477][i]
		_reflection(Vector2(x,561), 85, 12, 0.35)
		draw_line(Vector2(x,440),Vector2(x,458), INK, 4)
		_glow(Vector2(x,465), 36, 0.7)
		draw_circle(Vector2(x,465), 7.6, GOLD)
		draw_circle(Vector2(x,465), 5.0, WICK)
		draw_line(Vector2(x,471),Vector2(x,483), GOLD, 4.0)


func _lantern(p: Vector2, size: float, seed_value: float) -> void:
	var flutter := 0.93 + 0.06 * sin(_time * 4.1 + seed_value * 9)
	_reflection(p + Vector2(0,4), 90 * size, 29 * size, 0.7 * flutter)
	draw_set_transform(p, 0, Vector2.ONE * size)
	_glow(Vector2(0,-18), 93, flutter)
	_shape([-22,-36,0,-44,22,-36,18,-3,-18,-3], GOLD)
	_shape([-21,-36,0,-29,0,-2,-16,-3], Color("ffda78"))
	_shape([0,-29,21,-36,16,-3,0,-2], Color("df662a"))
	_shape([-21,-36,0,-42,21,-36,0,-30], WICK)
	draw_line(Vector2(-25,-1), Vector2(25,-1), Color("763027"), 6)
	draw_line(Vector2(0,-30), Vector2(0,-5), Color(WICK,0.88), 5)
	draw_set_transform(Vector2.ZERO)


func _ring(radius: float, strength: float) -> void:
	draw_set_transform(Vector2(1110,705), 0, Vector2(1,0.18))
	for arc in [0.1, PI + 0.24]:
		draw_arc(Vector2.ZERO, radius, arc, arc + 2.75, 64, Color(WICK, strength), 17.0)
	draw_set_transform(Vector2.ZERO)


func _boat(p: Vector2) -> void:
	if _age < 1.6:
		for delay in [0.0, 0.3]:
			var u: float = (_age - delay) / 1.3
			if u >= 0 and u <= 1:
				_ring(132 + 135 * (0.5 if _reduced else u), 0.63 * sin(u * PI))
	_reflection(p + Vector2(0,7), 165, 91, 0.66)
	var flicker := 0.94 + 0.04 * sin(_time * 5.8) + 0.02 * cos(_time * 9.3)
	draw_set_transform(p, 0.017 * sin(_time * 1.6))
	draw_line(Vector2(-119,3), Vector2(122,3), Color(INK,0.85), 8)
	# Paper lining and the crease behind the candle.
	_shape([-145,-72,-70,-54,0,-92,68,-54,145,-72,76,-6,-70,-6], Color("b05932"))
	_shape([-70,-54,0,-92,0,-17], GOLD)
	_shape([0,-92,68,-54,0,-17], Color("de7239"))
	var tip := Vector2(4 * sin(_time * 2.7), -128 * flicker)
	_glow(Vector2(0,-98), 175, flicker)
	draw_rect(Rect2(-13,-88,26,64), Color("ffcc6b"))
	draw_rect(Rect2(-13,-88,18,64), WICK)
	draw_line(Vector2(0,-88),Vector2(0,-100), Color("964022"), 5)
	_shape([tip.x,tip.y-18,12,-115,14,-104,8,-96,-7,-96,-13,-106,-11,-118], GOLD)
	_shape([tip.x-2,tip.y-8,8,-109,4,-98,-6,-98,-8,-107], Color("fffbd0"))
	# The two folded faces catch different amounts of light.
	_shape([-145,-72,0,-39,74,0,-83,0], Color("f6bb66"),
		PackedColorArray([WICK,Color("fff3a7"),GOLD,Color("ba5c34")]))
	_shape([-65,-1,0,-39,145,-72,79,0], Color("ffdf86"),
		PackedColorArray([Color("df733a"),WICK,Color("fff5cb"),Color("f2ab51")]))
	_shape([-145,-72,-83,0,-47,-12], Color("c27145"))
	_shape([145,-72,79,0,48,-10], Color("e89754"))
	draw_polyline(PackedVector2Array([Vector2(-145,-72),Vector2(0,-39),Vector2(145,-72)]), WICK, 5.0)
	draw_line(Vector2(-63,-2),Vector2(0,-39), Color("f9a43e"), 4)
	draw_set_transform(Vector2.ZERO)
