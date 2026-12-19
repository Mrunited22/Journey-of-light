extends Node2D
## Gambar placeholder platform & panjatan dari data JSON.
## Node diposisikan di sudut kiri-atas rect; gambar memakai koordinat lokal.

var rect_size: Vector2 = Vector2(64, 32)
var kind: String = "ground" # ground|roof|bridge|broken_bridge|aqueduct|ladder
var _tile_ground: Texture2D
var _tile_platform: Texture2D
var _tile_wall: Texture2D

const SAND := Color(0.92, 0.72, 0.46)
const SAND_DARK := Color(0.78, 0.56, 0.34)
const STONE := Color(0.78, 0.63, 0.46)
const STONE_DARK := Color(0.60, 0.46, 0.33)
const WOOD := Color(0.62, 0.42, 0.24)
const WOOD_DARK := Color(0.46, 0.30, 0.17)
const ROOF := Color(0.78, 0.42, 0.26)
const ROOF_DARK := Color(0.62, 0.32, 0.20)
const LEAF := Color(0.30, 0.56, 0.32)


func setup(size: Vector2, p_kind: String) -> void:
	rect_size = size
	kind = p_kind
	# Tile Agen 4 bila sudah ada; gambar bentuk di bawah jadi cadangan.
	if ResourceLoader.exists("res://assets/tiles/tile_ground_32.png"):
		_tile_ground = load("res://assets/tiles/tile_ground_32.png") as Texture2D
	if ResourceLoader.exists("res://assets/tiles/tile_platform_32.png"):
		_tile_platform = load("res://assets/tiles/tile_platform_32.png") as Texture2D
	if ResourceLoader.exists("res://assets/tiles/tile_stone_wall_32.png"):
		_tile_wall = load("res://assets/tiles/tile_stone_wall_32.png") as Texture2D
	queue_redraw()


func _draw() -> void:
	var plate_mode := str(ProjectSettings.get_setting(
		"journey/visual_version", "v5")) in ["v4", "v5"]
	if plate_mode and kind == "ground":
		return
	if plate_mode and kind in ["roof", "aqueduct", "bridge", "broken_bridge"]:
		draw_rect(Rect2(Vector2(0, 0), Vector2(rect_size.x, 7)),
			Color(0.45, 0.30, 0.17, 0.55))
		draw_rect(Rect2(Vector2(0, 7), Vector2(rect_size.x, 3)),
			Color(0.30, 0.20, 0.11, 0.35))
		return
	match kind:
		"ladder":
			_draw_ladder()
		"bridge", "broken_bridge":
			_draw_bridge()
		"roof":
			_draw_roof()
		"aqueduct":
			_draw_aqueduct()
		_:
			_draw_ground()


func _draw_ground() -> void:
	if _tile_ground != null:
		draw_texture_rect(_tile_ground, Rect2(Vector2.ZERO, rect_size), true)
		draw_rect(Rect2(Vector2(0, 0), Vector2(rect_size.x, 3)),
			Color(0.99, 0.86, 0.60))
		return
	draw_rect(Rect2(Vector2.ZERO, rect_size), SAND_DARK)
	draw_rect(Rect2(Vector2(0, 0), Vector2(rect_size.x, 10)), SAND)
	draw_rect(Rect2(Vector2(0, 10), Vector2(rect_size.x, 4)), Color(0.84, 0.62, 0.38))
	# Batu bata pasir deterministik (tanpa acak agar stabil antar-frame).
	var row := 0
	var y := 18.0
	while y < rect_size.y - 4.0:
		var offset := 24.0 if row % 2 == 0 else 0.0
		var x := -offset
		while x < rect_size.x:
			draw_line(Vector2(maxf(x, 0.0), y), Vector2(minf(x + 44.0, rect_size.x), y),
				STONE_DARK, 1.5)
			x += 48.0
		y += 14.0
		row += 1
	# Kerikil & rumput kering kecil di permukaan.
	var gx := 18.0
	while gx < rect_size.x - 10.0:
		draw_circle(Vector2(gx, 8), 2.0, STONE)
		if int(gx) % 96 < 20:
			draw_line(Vector2(gx + 8, 8), Vector2(gx + 5, -2), LEAF, 2.0)
			draw_line(Vector2(gx + 10, 8), Vector2(gx + 13, -3), LEAF, 2.0)
		gx += 64.0


func _draw_roof() -> void:
	if _tile_platform != null:
		draw_texture_rect(_tile_platform, Rect2(Vector2.ZERO, rect_size), true)
		draw_rect(Rect2(Vector2(0, 0), Vector2(rect_size.x, 3)),
			Color(0.99, 0.86, 0.60))
		return
	draw_rect(Rect2(Vector2.ZERO, rect_size), STONE)
	draw_rect(Rect2(Vector2(0, 0), Vector2(rect_size.x, 8)), ROOF)
	var x := 6.0
	while x < rect_size.x - 4.0:
		draw_arc(Vector2(x + 8, 8), 8.0, PI, TAU, 10, ROOF_DARK, 2.5)
		x += 18.0
	draw_rect(Rect2(Vector2(0, rect_size.y - 5), Vector2(rect_size.x, 5)), STONE_DARK)
	# Balok penyangga di bawah atap.
	var bx := 24.0
	while bx < rect_size.x - 12.0:
		draw_rect(Rect2(Vector2(bx, rect_size.y), Vector2(8, 18)), WOOD_DARK)
		bx += 96.0


func _draw_bridge() -> void:
	var plank_w := 16.0
	var x := 0.0
	var index := 0
	while x < rect_size.x:
		var w := minf(plank_w - 2.0, rect_size.x - x)
		var tilt := 0.0
		if kind == "broken_bridge" and index == int(rect_size.x / plank_w) - 1:
			tilt = 5.0 # papan terakhir miring, tanda jembatan rusak
		draw_rect(Rect2(Vector2(x, tilt), Vector2(w, rect_size.y)), WOOD)
		draw_line(Vector2(x, tilt + 3), Vector2(x + w, tilt + 3), WOOD_DARK, 1.5)
		x += plank_w
		index += 1
	draw_line(Vector2(0, -8), Vector2(rect_size.x, -8), WOOD_DARK, 2.5)
	var post_x := 4.0
	while post_x < rect_size.x:
		draw_line(Vector2(post_x, -8), Vector2(post_x, rect_size.y + 16), WOOD_DARK, 3.0)
		post_x += 32.0


func _draw_aqueduct() -> void:
	if _tile_wall != null:
		draw_texture_rect(_tile_wall, Rect2(Vector2.ZERO, rect_size), true)
		draw_rect(Rect2(Vector2(0, 0), Vector2(rect_size.x, 5)),
			Color(0.45, 0.68, 0.78))
		return
	draw_rect(Rect2(Vector2.ZERO, rect_size), STONE)
	draw_rect(Rect2(Vector2(0, 0), Vector2(rect_size.x, 6)), Color(0.45, 0.68, 0.78))
	draw_rect(Rect2(Vector2(0, 6), Vector2(rect_size.x, 3)), STONE_DARK)
	var x := 16.0
	while x < rect_size.x - 8.0:
		draw_arc(Vector2(x, rect_size.y), 12.0, PI, TAU, 12, STONE_DARK, 3.0)
		x += 36.0


func _draw_ladder() -> void:
	var left := 5.0
	var right := rect_size.x - 5.0
	draw_line(Vector2(left, 0), Vector2(left, rect_size.y), WOOD_DARK, 4.0)
	draw_line(Vector2(right, 0), Vector2(right, rect_size.y), WOOD_DARK, 4.0)
	var y := 10.0
	while y < rect_size.y:
		draw_line(Vector2(left, y), Vector2(right, y), WOOD, 4.0)
		y += 16.0
	# Daun rambat kecil agar panjatan terbaca.
	draw_circle(Vector2(right + 2, 18), 5.0, LEAF)
	draw_circle(Vector2(left - 2, rect_size.y * 0.55), 4.0, LEAF)
