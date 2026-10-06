extends GridContainer

# path to the sand sim node, has MATERIALS and the brush stuff
@onready var sandsystem: Node = $"../../../../Game2"

var group := ButtonGroup.new()  # only one material at a time
var header_group:=ButtonGroup.new() # same for tabs, one always open

const SECTIONS := {
	"solid":"KEY_SOLID",
	"liquid": "KEY_LIQUID",
	"gas":"KEY_GAS",
}
# colors for the tabs
const SECTION_COLORS := {
	"solid": Color(0.95,0.60,0.15),  # orange
	"liquid":Color(0.15, 0.60, 1.0),   # blue
	"gas": Color(0.70,0.40,1.0),  # purple
}
const COLUMNS_PER_SECTION:=3
const BTN_HEIGHT := 32
const BTN_PADDING=20 # a bit of room around the text
const HEADER_HEIGHT := 30
const GAP:=6

const DIM := Color(0.75,0.75,0.75, 1.0) # unselected = darker

var _grids := {}
var _headers:={}   # state -> tab button
var _header_row: HBoxContainer


func _ready() -> void:
	columns=1
	add_theme_constant_override("v_separation",GAP)
	# stick to top left, no stretching
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	size_flags_vertical=Control.SIZE_SHRINK_BEGIN

	_header_row = HBoxContainer.new()
	_header_row.add_theme_constant_override("separation", GAP)
	add_child(_header_row)

	for state in SECTIONS.keys():
		_create_section(state)
	for id in sandsystem.MATERIALS.keys():
		if id==-1: # air, skip
			continue
		_create_button(id)

	# needs the buttons to exist first
	_apply_fixed_size()
	_open_initial_section()



# ---------- TABS ----------

# helper so I'm not copy pasting this 3 times
func _tab_style(bg: Color, border: Color, border_bottom: int) -> StyleBoxFlat:
	var s:=StyleBoxFlat.new()
	s.bg_color=bg
	s.border_color = border
	s.border_width_bottom=border_bottom
	s.corner_radius_top_left = 6
	s.corner_radius_top_right=6
	s.content_margin_left = 8
	s.content_margin_right=8
	return s


func _create_section(state: String) -> void:
	var accent: Color = SECTION_COLORS[state]
	# dark text on bright colors, white on dark
	var text_on_accent := Color.BLACK if accent.get_luminance()>0.5 else Color.WHITE

	var header := Button.new()
	header.toggle_mode=true
	header.button_group = header_group
	header.text=SECTIONS[state]
	header.focus_mode = Control.FOCUS_NONE
	header.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	header.custom_minimum_size = Vector2(0,HEADER_HEIGHT)

	# inactive = dark + colored line, active = filled with the color
	var normal := _tab_style(Color(0.14,0.14,0.17), accent.darkened(0.3), 3)
	var hover:=_tab_style(Color(0.24, 0.24, 0.29), accent,3)
	var active := _tab_style(accent,Color.WHITE, 4)
	header.add_theme_stylebox_override("normal",normal)
	header.add_theme_stylebox_override("hover", hover)
	header.add_theme_stylebox_override("pressed",active)
	header.add_theme_stylebox_override("hover_pressed", active)
	header.add_theme_stylebox_override("focus",StyleBoxEmpty.new()) # no default outline
	header.add_theme_color_override("font_color", Color(0.8,0.8,0.85))
	header.add_theme_color_override("font_hover_color",Color.WHITE)
	header.add_theme_color_override("font_pressed_color", text_on_accent)
	header.add_theme_color_override("font_hover_pressed_color",text_on_accent)

	header.toggled.connect(_on_header_toggled.bind(state))
	_header_row.add_child(header)

	var grid:=GridContainer.new()
	grid.columns = COLUMNS_PER_SECTION
	grid.add_theme_constant_override("h_separation",GAP)
	grid.add_theme_constant_override("v_separation", GAP)
	grid.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	grid.visible=false # hidden till its tab is picked
	add_child(grid)

	_headers[state]=header
	_grids[state] = grid


func _on_header_toggled(open: bool, state: String) -> void:
	# fires on close too, only care about the new one
	if open:
		_show_section(state)


# just swaps which grid is visible
func _show_section(state: String) -> void:
	for s in SECTIONS.keys():
		_grids[s].visible = (s==state)


# opens the tab with the current brush, or first non empty one
func _open_initial_section() -> void:
	var chosen:=""
	for state in SECTIONS.keys():
		var grid: GridContainer = _grids[state]
		if grid.get_child_count()==0:
			# empty tab, hide it
			_headers[state].visible=false
			continue
		if chosen=="":
			chosen=state
		for child in grid.get_children():
			if child is Button and child.button_pressed:
				chosen = state
	if chosen!="":
		_headers[chosen].set_pressed_no_signal(true)
		_show_section(chosen)


# ---------- SIZES ----------

# same width for every button (longest name wins) + lock panel size so it doesnt jump
func _apply_fixed_size() -> void:
	var btn_width: float=0.0
	var max_rows: int = 0

	for state in SECTIONS.keys():
		var grid: GridContainer = _grids[state]
		var count: int=grid.get_child_count()
		max_rows = maxi(max_rows, ceili(float(count)/COLUMNS_PER_SECTION))
		for child in grid.get_children():
			var btn := child as Button
			var font: Font = btn.get_theme_font("font")
			var font_size: int = btn.get_theme_font_size("font_size")
			# tr() so we measure the translated name, not KEY_whatever
			var text_w: float = font.get_string_size(tr(btn.text), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
			btn_width = maxf(btn_width,text_w+BTN_PADDING)

	for state in SECTIONS.keys():
		for child in _grids[state].get_children():
			child.custom_minimum_size=Vector2(btn_width,BTN_HEIGHT)

	var grid_w: float = COLUMNS_PER_SECTION*btn_width + (COLUMNS_PER_SECTION-1)*GAP
	var grid_h: float = max_rows*BTN_HEIGHT + maxi(max_rows-1, 0)*GAP

	for state in SECTIONS.keys():
		_grids[state].custom_minimum_size = Vector2(grid_w,grid_h)
	_header_row.custom_minimum_size=Vector2(grid_w, HEADER_HEIGHT)


# ---------- MATERIALS ----------

# which tab does this material go in
func _get_state(id: int) -> String:
	var mat = sandsystem.MATERIALS[id]
	if "state" in mat:
		var s = str(mat.state).to_lower()
		if SECTIONS.has(s):
			return s
	# nothing set? solid i guess
	return "solid"


func _make_style(color: Color, border_w: int, border_col: Color, glow: bool) -> StyleBoxFlat:
	var s:=StyleBoxFlat.new()
	# alpha to 1 so steam/glass don't look see-through on the button
	s.bg_color = Color(color.r,color.g,color.b, 1.0)
	s.set_corner_radius_all(5)
	s.set_border_width_all(border_w)
	s.border_color=border_col
	if glow:
		# shadow with no offset = soft glow
		s.shadow_color = Color(border_col.r, border_col.g,border_col.b, 0.85)
		s.shadow_size=7
	return s


func _create_button(id: int) -> void:
	var btn := Button.new()
	btn.toggle_mode=true
	btn.button_group = group
	btn.text=sandsystem.MATERIALS[id].name_key
	btn.custom_minimum_size = Vector2(70,BTN_HEIGHT) # overwritten later in _apply_fixed_size
	btn.size_flags_horizontal=Control.SIZE_FILL
	btn.focus_mode = Control.FOCUS_NONE
	btn.self_modulate=DIM # dim until selected

	var color: Color = sandsystem.MATERIALS[id].color
	var dark_border := color.darkened(0.45)

	# normal = thin dark border
	# hover = lighter + soft white border
	# selected = thick white border + glow
	btn.add_theme_stylebox_override("normal",_make_style(color,1,dark_border,false))
	btn.add_theme_stylebox_override("hover", _make_style(color.lightened(0.2), 2, Color(1,1,1,0.6), false))
	var selected:=_make_style(color, 3, Color.WHITE, true)
	btn.add_theme_stylebox_override("pressed",selected)
	btn.add_theme_stylebox_override("hover_pressed", selected)
	btn.add_theme_stylebox_override("focus",StyleBoxEmpty.new())

	# text color adapts so its readable
	var font_col := Color.BLACK if color.get_luminance()>0.5 else Color.WHITE
	for prop in ["font_color","font_hover_color", "font_pressed_color","font_hover_pressed_color"]:
		btn.add_theme_color_override(prop,font_col)

	btn.pressed.connect(_on_material_pressed.bind(id))
	btn.toggled.connect(_on_btn_toggled.bind(btn))
	_grids[_get_state(id)].add_child(btn)

	# preselect whatever brush the sim starts with
	if id==sandsystem.brush:
		btn.button_pressed=true


# fires on select AND deselect, just swaps the dim instantly
func _on_btn_toggled(pressed: bool, btn: Button) -> void:
	# z_index so the glow draws over its neighbors
	btn.z_index = 1 if pressed else 0
	btn.self_modulate = Color.WHITE if pressed else DIM


# tells the sim what you picked
func _on_material_pressed(id: int) -> void:
	sandsystem.brush=id
	sandsystem.lastmaterialbrush = id
	sandsystem.brushtemp=sandsystem.MATERIALS[id].base_temp

	# picking a material = not in eraser mode anymore
	sandsystem.delete=false
