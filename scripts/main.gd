extends Node2D

const LEVELS := preload("res://scripts/levels.gd")

const TILE := 64
const PANEL_POS := Vector2(24, 24)
const PANEL_SIZE := Vector2(620, 140)
const GRID_GAP := 16.0
const GRID_MARGIN := 16.0

var level_index := 0
var level: Dictionary = {}
var player := Vector2i.ZERO
var deaths := 0
var won := false
var origin := Vector2.ZERO

var rule_label: Label
var deaths_label: Label
var hint_button: Button
var win_shade: ColorRect
var win_label: Label


func _ready() -> void:
	_build_hud()
	load_level(0)


# --- HUD -------------------------------------------------------------------

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	var panel := ColorRect.new()
	panel.color = Color(0.04, 0.05, 0.07, 0.9)
	panel.position = PANEL_POS
	panel.size = PANEL_SIZE
	layer.add_child(panel)

	var panel_edge := ColorRect.new()
	panel_edge.color = Color("#3a4050")
	panel_edge.position = PANEL_POS
	panel_edge.size = Vector2(PANEL_SIZE.x, 2)
	layer.add_child(panel_edge)

	rule_label = Label.new()
	rule_label.position = PANEL_POS + Vector2(20, 14)
	rule_label.size = PANEL_SIZE - Vector2(40, 28)
	rule_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rule_label.add_theme_font_size_override("font_size", 18)
	rule_label.add_theme_color_override("font_color", Color("#e6e9f0"))
	layer.add_child(rule_label)

	deaths_label = Label.new()
	deaths_label.name = "DeathsLabel"
	deaths_label.position = Vector2(660, 24)
	deaths_label.size = Vector2(460, 30)
	deaths_label.add_theme_font_size_override("font_size", 18)
	deaths_label.add_theme_color_override("font_color", Color("#e6e9f0"))
	layer.add_child(deaths_label)

	hint_button = Button.new()
	hint_button.name = "HintButton"
	hint_button.position = Vector2(660, 60)
	hint_button.size = Vector2(460, 60)
	hint_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_button.add_theme_font_size_override("font_size", 14)
	hint_button.visible = false
	layer.add_child(hint_button)

	win_shade = ColorRect.new()
	win_shade.color = Color(0.02, 0.03, 0.05, 0.95)
	win_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	win_shade.visible = false
	layer.add_child(win_shade)

	win_label = Label.new()
	win_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	win_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	win_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	win_label.add_theme_font_size_override("font_size", 44)
	win_label.text = "YOU WIN\n\nBut the next grid lies more.\n\nR: play again"
	win_label.visible = false
	layer.add_child(win_label)


func _update_hud() -> void:
	var lines := PackedStringArray()
	lines.append("LEVEL %d" % (level_index + 1))
	for rule in level["rules"]:
		lines.append("•  " + rule)
	lines.append("")
	lines.append("R: restart      deaths: %d" % deaths)
	rule_label.text = "\n".join(lines)
	deaths_label.text = "Deaths this level: %d" % deaths


# --- Level flow ------------------------------------------------------------

func load_level(index: int) -> void:
	level_index = index
	level = LEVELS.DATA[index]
	deaths = 0
	reset_level()


func reset_level() -> void:
	player = _find_player()
	won = false
	win_shade.visible = false
	win_label.visible = false
	_center_grid()
	_update_hud()
	_update_hint()
	queue_redraw()


func _truth_text() -> String:
	var truth := String(level.get("glitch", ""))
	if truth == "":
		return "No hidden rule in this level."
	return truth


func _update_hint() -> void:
	if deaths >= 5:
		hint_button.text = "HINT: " + _truth_text()
		hint_button.visible = true
	else:
		hint_button.visible = false


func _advance() -> void:
	if level_index + 1 < LEVELS.DATA.size():
		load_level(level_index + 1)
		return
	won = true
	win_shade.visible = true
	win_label.visible = true


func _die() -> void:
	deaths += 1
	reset_level()
	if deaths == 1 and String(level["glitch"]) != "":
		_flash_glitch(String(level["glitch"]))


func _flash_glitch(text: String) -> void:
	rule_label.text = text
	rule_label.add_theme_color_override("font_color", Color("#ff5b4a"))
	await get_tree().create_timer(1.5).timeout
	rule_label.remove_theme_color_override("font_color")
	_update_hud()


# --- Input and movement ----------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	var key: int = event.keycode
	if key == KEY_R:
		load_level(0 if won else level_index)
		return
	if won:
		return
	var dir := _key_to_dir(key)
	if dir == Vector2i.ZERO:
		return
	if bool(level["controls_lie"]) and _is_arrow(key):
		dir = -dir
	_try_move(dir)


func _try_move(dir: Vector2i) -> void:
	var target := player + dir
	if not _in_bounds(target):
		return
	var tile := _tile_at(target)
	if tile == "#":
		return
	player = target
	queue_redraw()
	if tile == "s":
		_die()
	elif tile == "X":
		_advance()


func _key_to_dir(key: int) -> Vector2i:
	match key:
		KEY_LEFT, KEY_A:
			return Vector2i(-1, 0)
		KEY_RIGHT, KEY_D:
			return Vector2i(1, 0)
		KEY_UP, KEY_W:
			return Vector2i(0, -1)
		KEY_DOWN, KEY_S:
			return Vector2i(0, 1)
	return Vector2i.ZERO


func _is_arrow(key: int) -> bool:
	return key == KEY_LEFT or key == KEY_RIGHT or key == KEY_UP or key == KEY_DOWN


# --- Grid helpers ----------------------------------------------------------

func _rows() -> Array:
	return level["map"]


func _in_bounds(cell: Vector2i) -> bool:
	var rows := _rows()
	return cell.y >= 0 and cell.y < rows.size() and cell.x >= 0 and cell.x < String(rows[cell.y]).length()


func _tile_at(cell: Vector2i) -> String:
	if not _in_bounds(cell):
		return "#"
	return String(_rows()[cell.y])[cell.x]


func _find_player() -> Vector2i:
	var rows := _rows()
	for y in rows.size():
		var row := String(rows[y])
		for x in row.length():
			if row[x] == "P":
				return Vector2i(x, y)
	return Vector2i.ZERO


func _center_grid() -> void:
	# The grid sits below the panel, never under it.
	var rows := _rows()
	var grid_size := Vector2(String(rows[0]).length() * TILE, rows.size() * TILE)
	var viewport_size := get_viewport_rect().size
	var top := PANEL_POS.y + PANEL_SIZE.y + GRID_GAP
	var free_height: float = maxf(viewport_size.y - top - GRID_MARGIN, grid_size.y)
	origin = Vector2(
		(viewport_size.x - grid_size.x) * 0.5,
		top + (free_height - grid_size.y) * 0.5
	)


# --- Drawing ---------------------------------------------------------------

func _draw() -> void:
	if level.is_empty():
		return
	var rows := _rows()
	for y in rows.size():
		var row := String(rows[y])
		for x in row.length():
			var pos := origin + Vector2(x * TILE, y * TILE)
			var rect := Rect2(pos, Vector2(TILE, TILE))
			match row[x]:
				"#":
					draw_rect(rect, Color("#414a5e"))
					draw_rect(Rect2(pos, Vector2(TILE, 3)), Color("#525d75"))
				"r":
					draw_rect(rect, Color("#b93a2d"))
					draw_rect(rect.grow(-12), Color("#d2503f"))
				"s":
					draw_rect(rect, Color("#8b919c"))
					_draw_cross(pos)
				"X":
					draw_rect(rect, Color("#27ae60"))
					draw_rect(rect.grow(-18), Color("#1c7a44"))
				_:
					draw_rect(rect, Color("#10151c"))
			draw_rect(rect, Color("#1d232e"), false, 1.0)

	var player_rect := Rect2(
		origin + Vector2(player.x * TILE, player.y * TILE) + Vector2(14, 14),
		Vector2(TILE - 28, TILE - 28)
	)
	draw_rect(player_rect, Color("#f2c94c"))
	draw_rect(player_rect, Color("#fff3b0"), false, 2.0)

	# Frame the play field so walls do not blend into the page.
	var rows_size := Vector2(String(rows[0]).length() * TILE, rows.size() * TILE)
	draw_rect(Rect2(origin, rows_size).grow(3), Color("#5b667d"), false, 3.0)


func _draw_cross(pos: Vector2) -> void:
	var a := pos + Vector2(18, 18)
	var b := pos + Vector2(TILE - 18, TILE - 18)
	draw_line(a, b, Color("#2b2f38"), 7.0)
	draw_line(Vector2(b.x, a.y), Vector2(a.x, b.y), Color("#2b2f38"), 7.0)
