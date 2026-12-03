extends GridContainer
@onready var sandsystem: Node = $"../../../../Game2"


var group := ButtonGroup.new()
var header_group := ButtonGroup.new()



const SECTIONS := {
	"solid": "KEY_SOLID",
	"liquid": "KEY_LIQUID",
	"gas": "KEY_GAS",
}
const SECTION_COLORS := {
	"solid": Color(0.95, 0.60, 0.15),
	"liquid": Color(0.15, 0.60, 1.0),
	"gas": Color(0.70, 0.40, 1.0),
}



var _grids := {}
func _ready() -> void:
	columns = 1
	add_theme_constant_override("v_separation", 6)

	var header_row := HBoxContainer.new()
	header_row.add_theme_constant_override("separation", 6)
	add_child(header_row)

	# set up the category tabs and their grids
	for state in SECTIONS:
		var accent: Color = SECTION_COLORS[state]
		var tab := Button.new()
		tab.text = SECTIONS[state]
		tab.toggle_mode = true
		tab.button_group = header_group
		tab.focus_mode = Control.FOCUS_NONE
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.custom_minimum_size.y = 30
		tab.add_theme_stylebox_override("normal", _box(Color(0.14, 0.14, 0.17), accent.darkened(0.3), 2))
		tab.add_theme_stylebox_override("pressed", _box(accent, Color.WHITE, 3))
		tab.pressed.connect(func(): _show_section(state))
		header_row.add_child(tab)

		var grid := GridContainer.new()
		grid.columns = 3
		grid.add_theme_constant_override("h_separation", 6)
		grid.add_theme_constant_override("v_separation", 6)
		grid.visible = false
		add_child(grid)
		_grids[state] = grid

	# spawn a button for every material (skipping air)
	for id in sandsystem.MATERIALS:
		if id == -1:
			continue

		var mat = sandsystem.MATERIALS[id]
		var col: Color = mat.color
		var btn := Button.new()
		btn.text = mat.name_key
		btn.toggle_mode = true
		btn.button_group = group
		btn.focus_mode = Control.FOCUS_NONE
		btn.custom_minimum_size = Vector2(105, 32) # hardcoded width so buttons dont resize on me

		btn.add_theme_stylebox_override("normal", _box(col, col.darkened(0.45), 1))
		btn.add_theme_stylebox_override("hover", _box(col.lightened(0.15), Color.WHITE, 2))
		btn.add_theme_stylebox_override("pressed", _box(col, Color.WHITE, 3))
		btn.add_theme_stylebox_override("hover_pressed", _box(col, Color.WHITE, 3))

		# flip text color so bright materials like sand or snow are still readable
		var text_col := Color.BLACK if col.get_luminance() > 0.5 else Color.WHITE
		btn.add_theme_color_override("font_color", text_col)
		btn.add_theme_color_override("font_hover_color", text_col)
		btn.add_theme_color_override("font_pressed_color", text_col)

		btn.pressed.connect(func(): _pick_material(id))

		var state = mat.state if _grids.has(mat.state) else "solid"
		_grids[state].add_child(btn)

		if id == sandsystem.brush:
			btn.button_pressed = true

	# lock all grids to the tallest one's height so the UI doesnt jump when switching tabs
	var max_rows := 0
	for grid in _grids.values():
		max_rows = maxi(max_rows, ceili(grid.get_child_count() / 3.0))
	for grid in _grids.values():
		grid.custom_minimum_size.y = max_rows * 32 + maxi(max_rows - 1, 0) * 6

	header_row.get_child(0).button_pressed = true
	_show_section("solid")


func _box(bg: Color, border: Color, border_w: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	# force alpha to 1 so gases/transparent stuff dont look invisible
	s.bg_color = Color(bg.r, bg.g, bg.b, 1.0)
	s.border_color = border
	s.set_border_width_all(border_w)
	s.set_corner_radius_all(5)
	return s

func _show_section(state: String) -> void:
	for s in _grids:
		_grids[s].visible = (s == state)

func _pick_material(id: int) -> void:
	sandsystem.brush = id
	sandsystem.lastmaterialbrush = id
	sandsystem.brushtemp = sandsystem.MATERIALS[id].base_temp
	sandsystem.delete = false
