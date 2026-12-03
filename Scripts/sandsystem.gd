extends Node

var brush=6 #id of the material selected
var brush_size=1
var brushtemp= 20 #temperature of brush
@onready var world_container=$WorldContainer

const CHUNK_SIZE = 16
const CELL_PIXEL_SIZE = 8
var AMBIENT_TEMP = 20 #its a var bcs I want to make it so you can change it in config :P
var MATERIALS: Dictionary = {}
#COLORS:
#var MaterialColors = {
	#-1: Color(0, 0, 0, 0),           # air
	#1: Color(0.87, 0.73, 0.35, 1.0), # sand
	#2: Color(0.2, 0.4, 0.9, 0.8),    # water
	#3: Color(0.125, 0.073, 0.01, 1.0),   # dirt
	#4: Color(0.8, 0.8, 0.85, 0.5),   # steam
	#5: Color(1.0, 0.4, 0.1, 1.0),    # fire
	#6:Color(0.294, 0.179, 0.063, 1.0), #wood
	#7:Color(0.05, 0.05, 0.05, 1.0), #oil
	#8:Color(0.41, 0.0, 0.0, 1.0), #magma
	#9:Color(0.059, 0.89, 0.0, 1.0), #acid
	#10:Color(0.095, 0.476, 0.783, 0.9), #ice
	#11:Color(0.634, 0.842, 1.0, 0.7), #glass
	#12:Color(0.819, 0.613, 0.284, 1.0),#wood dust
	#13:Color(0.137, 0.115, 0.088, 0.5), #butane
	#14:Color(0.9, 0.604, 0.216, 1.0), #copper
	#15:Color(0.68, 0.606, 0.536, 1.0),#iron
	#16:Color(0.973, 0.707, 0.384, 1.0),#liquid copper
	#17:Color(0.792, 0.73, 0.671, 1.0),#liquid Iron
#}

const ID_SAND  = 1
const ID_WATER =2
const ID_DIRT  = 3
const ID_STEAM =4
const ID_FIRE = 5
const ID_WOOD =6
const ID_OIL=7
const ID_MAGMA=8
const ID_ACID=9
const ID_ICE=10
const ID_GLASS=11
const ID_WOODDUST=12
const ID_BUTANE=13
const ID_COPPER=14
const ID_IRON=15
const ID_LIQUID_COPPER=16
const ID_LIQUID_IRON=17
const ID_IDEAL_INSULATOR=18
const ID_LIQUID_NITROGEN=19

#const MaterialConductivity = {
	#-1: 0.02,   # air
	#1: 0.12,  # sand
	#2:  0.25, # water
	#3: 0.08,  # dirt
	#4:  0.05,  # steam
	#5:  0.35, # fire 
	#6:  0.04,  # wood
	 #7: 0.06,  # oil
	#8:  0.40,  # magma
	 #9:  0.20, # acid
	#10: 0.15,  # ice
	#11: 0.03, # glass
	#12: 0.05,  # wood dust
	 #13:0.05,# butane
	#14:0.8, #copper
	#15:0.5, #iron
	#16:0.5, #liquid copper
	#17:0.35,#liquid iron
#}

#var MaterialTemps = { #material temperatures
	#0:AMBIENT_TEMP,
	#1: 20,
	 #2: 20,
	 #3: 20,
	 #4: 100,
	 #5: 400,
	 #6: 20,
	 #7: 20,
	#8: 900,
	 #9: 20,
	 #10: -10,
	 #11: 20, 
	#12: 20,
	 #13: 20,
	#14:20 ,
	#15:20,
	#16:1100,
	#17:1540,
#}
const HEAT_CONDUCTION = 0.15 
var thermal_vision = false          # toggled with T
const THERMAL_MIN = -50.0           # coldest temp shown (blue)
const THERMAL_MAX = 800.0           # hottest temp shown (red)
# id: {"above": [threshold_temp, new_id], "below": [threshold_temp, new_id]}
#const MaterialTransitions = {
	#ID_WATER:  {"below": [0, ID_ICE],    "above": [100, ID_STEAM]},
	#ID_ICE:    {"above": [0, ID_WATER]},
	#ID_STEAM:  {"below": [95, ID_WATER]},
	#ID_WOOD:   {"above": [250, ID_FIRE]},
	#ID_OIL:    {"above": [300, ID_FIRE]},
	#ID_BUTANE: {"above": [200, ID_FIRE]},
	#ID_MAGMA:  {"below": [700, ID_DIRT]},
	#ID_COPPER:{"above": [1085, ID_LIQUID_COPPER]},
	#ID_LIQUID_COPPER:{"below": [1075, ID_COPPER]},
	#ID_IRON:{"above": [1538, ID_LIQUID_IRON]},
	#ID_LIQUID_IRON:{"below": [1530, ID_IRON]},
#}
#const DensityList=[1.5,1,99,0.5,0.3,99,1.2,4,1,99,99,1.2,0.6,99,99,8,9]


#const ActiveMaterialList=[1,2,4,5,7,8,9,12,13,16,17] #Place here material IDS that you want to "tick"
#const MaterialNames=["0","KEY_SAND","KEY_WATER","KEY_DIRT","Steam","Fire","Wood","Oil","Magma","Acid","Ice","Glass","Wood Dust","Butane","Copper","Iron","Molten Copper","Molten Iron","Air"]#names  of each material related to id, always keep the 0 and the air names so this works porperly
#type (0=no variation, 1=normal variation, 2=lower variation, 3=hue shift warm, 4=hue shift cool, 5=desaturate, 6=saturate, 7=alpha flicker)
#const VaryTypeList=[
	#0,#air
	#1,#sand
	#1,#water
	#1,#dirt
	#7,#steam
	#3,#fire
	#1,#wood
	#2,#oil
	#7,#magma 
	#2,#acid
	#4,#ice
	#2,#glass
	#1,#wooddust
	#7,#butane
	#1,#copper
	#1,#iron
	#3,#copper liquid
	#3,#iron liquid
	#
#]
#-----

var FireHealth: Dictionary={}
#------
var dirty_cells: Dictionary = {}
var chunks: Dictionary = {}

var active_chunks: Dictionary = {}
var next_active_chunks: Dictionary = {}
var holding= false
var holdingDelete=false
var delete=false
var lastmaterialbrush=6
#Config Vars
var dispersioning=true #activates or desactivates the disperison property
var tempignoressleeping = false
var wakeuptempmargin = 100 #if neighbor temp diference greater than this number then this cell will wake himself up
#Volime Vars
var globalvolume = 1
#Stat Vars
var SandUpdates = 0
var WaterUpdates = 0
var SteamUpdates = 0
# Called when the node enters the scene tree for the first time.
#Important paths
#@onready var tilemap = $TileMapLayer no longer used :D
@onready var timer = $Timer
@onready var temptimer = $temptimer
#Interface Path Vars
#labels
#game stat labels
@onready var fpslabel =$"../CanvasLayer/UI/MarginContainer3/HBoxContainer/fpss"
@onready var updateslabel =$"../CanvasLayer/UI/MarginContainer3/HBoxContainer/updates"
#material update labels
@onready var selectedmaterialLabel=$"../CanvasLayer/UI/MarginContainer/VBoxContainer/selected material"
@onready var tempselectedLabel=$"../CanvasLayer/UI/MarginContainer/VBoxContainer/selected temp"
@onready var conductivitylabel=$"../CanvasLayer/UI/MarginContainer/VBoxContainer/selected conductivity"
@onready var selectedphlabel=$"../CanvasLayer/UI/MarginContainer/VBoxContainer/selected ph"
@onready var SandCountLabel=$"../CanvasLayer/UI/MarginContainer/VBoxContainer/SandCount"
@onready var WaterCountLabel=$"../CanvasLayer/UI/MarginContainer/VBoxContainer/WaterCount"
@onready var SteamCountLabel=$"../CanvasLayer/UI/MarginContainer/VBoxContainer/SteamCount"
#setings menu labels
@onready var VolumeLabel=$"../setingsmenu/Control/MarginContainer/MarginContainer/VBoxContainer/Volume/VolumeLabel"
@onready var CanvasScaleLabel=$"../setingsmenu/Control/MarginContainer/MarginContainer/VBoxContainer/Canvas Size/CanvasScaleLabel"
@onready var BrushSizeLabel=$"../setingsmenu/Control/MarginContainer/MarginContainer/VBoxContainer/Brush Size/Brushsizelabel"
#buttons
#buttons-material
#no longer used^
#buttons-system
@onready var clearbutton=$"../CanvasLayer/UI/MarginContainer3/HBoxContainer/time"
@onready var settingsbutton=$"../CanvasLayer/UI/MarginContainer4/BoxContainer/TextureButton"
#Menu
@onready var settingsmenu=$"../setingsmenu"
var settings_was_pressed = false
#Settings Menu Sliders
@onready var volumeslider=$"../setingsmenu/Control/MarginContainer/MarginContainer/VBoxContainer/Volume/VolumeSlider"
@onready var canvasscaleslider=$"../setingsmenu/Control/MarginContainer/MarginContainer/VBoxContainer/Canvas Size/CanvasSizeSlider"
@onready var brushsizeslider=$"../setingsmenu/Control/MarginContainer/MarginContainer/VBoxContainer/Brush Size/BrushSizeSlider"
#settings menu check buttons
@onready var DispersionButton=$"../setingsmenu/Control/MarginContainer/MarginContainer/VBoxContainer/dispersion/CheckButton"
@onready var tempignoressleepbuton=$"../setingsmenu/Control/MarginContainer/MarginContainer/VBoxContainer/tempignoresleep/CheckButton"
#line edits
@onready var brushlineedit=$"../CanvasLayer/UI/MarginContainer3/HBoxContainer/brush"
@onready var canvaslineedit=$"../CanvasLayer/UI/MarginContainer3/HBoxContainer/canvas"
@onready var timelineedit=$"../CanvasLayer/UI/MarginContainer3/HBoxContainer/time"

#camera movement
var panning = false
var pan_speed = 1500.0
#updates
@onready var updates=0
#https://es.wikipedia.org/wiki/Algoritmo_de_Bresenham Algoritme de bresenham adaptat a godot
func get_line_cells(from: Vector2i, to: Vector2i) -> Array:
	var cells = []
	var dx = abs(to.x - from.x)
	var dy = -abs(to.y - from.y)
	var sx = 1 if from.x < to.x else -1
	var sy = 1 if from.y < to.y else -1
	var err = dx + dy
	var current = from
	while true:
		cells.append(current)
		if current == to:
			break
		var e2 = 2 * err
		if e2 >= dy:
			err += dy
			current.x += sx
		if e2 <= dx:
			err += dx
			current.y += sy
	return cells



#EXTREMLEY IMPORTANT FUNCTIONS! to pass this from one thread to multiple threads, bcs I have to change the way the simulations saves the tilemap, because if I multithread I can't acces tilemap :C
func ensure_chunk_sprite(chunk_coord: Vector2i, chunk: ChunkData) -> void:
	if chunk.sprite != null:
		return
	var sprite = Sprite2D.new()
	sprite.texture = chunk.texture
	
	sprite.centered = false
	
	
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.scale = Vector2(CELL_PIXEL_SIZE, CELL_PIXEL_SIZE)
	sprite.position = Vector2(chunk_coord.x * CHUNK_SIZE * CELL_PIXEL_SIZE,chunk_coord.y * CHUNK_SIZE * CELL_PIXEL_SIZE)
	
	world_container.add_child(sprite)
	chunk.sprite = sprite

func grid_get_id(cell: Vector2i) -> int:
	var chunk_cord =cell_to_chunk(cell)
	var chunk = get_chunk(chunk_cord, false)
	if chunk == null:
		return -1
	return chunk.ids[local_index(cell)]
	

func grid_get_temp(cell:Vector2i)->float:
	var chunk_cord =cell_to_chunk(cell)
	var chunk = get_chunk(chunk_cord, false)
	if chunk == null:
		return float(AMBIENT_TEMP)
	return chunk.temps[local_index(cell)]
	
func grid_get_alt(cell: Vector2i) -> int:
	var chunk_cord =cell_to_chunk(cell)
	var chunk = get_chunk(chunk_cord, false)
	if chunk == null:
		return 0
	return chunk.alts[local_index(cell)]

func temp_set(cell: Vector2i, temp: float) -> void:
	var chunk = get_chunk(cell_to_chunk(cell), true)
	var idx = local_index(cell)
	if thermal_vision and chunk.temps[idx] != temp:
		dirty_cells[cell] = true
	chunk.temps[idx] = temp
	
	
func grid_set(cell: Vector2i, id: int, alt: int) -> void:
	var chunk_cord =cell_to_chunk(cell)
	var chunk = get_chunk(chunk_cord, true)
	var idx = local_index(cell)
	if chunk == null:
		return
	if chunk.ids[idx] == id:
		return
	chunk.ids[local_index(cell)]=id
	chunk.alts[local_index(cell)]=alt
	dirty_cells[cell] = true
class MaterialData:
	var id: int
	var name_key: String = "KEY_UNKNOWN"
	var color: Color = Color.WHITE
	var density: float = 99.0
	var conductivity: float = 0.15
	var base_temp: float = 20.0
	var vary_type: int = 0
	var dispersion: int = 0
	var is_active: bool = false
	var transitions: Dictionary = {}
	var ph: float = -99.0
	var corrodible: bool= false
	var state: String = "solid"

	func _init(p_id := -1, p_name_key := "KEY_UNKNOWN", p_color := Color.WHITE,p_density := 99.0, p_conductivity := 0.15, p_base_temp := 20.0,p_vary_type := 0, p_dispersion := 0, p_active := false,p_transitions := {},php:=-99,corrodiblep:=false) -> void:
		id = p_id
		name_key = p_name_key
		color = p_color
		density = p_density
		conductivity = p_conductivity
		base_temp = p_base_temp
		vary_type = p_vary_type
		dispersion = p_dispersion
		is_active = p_active
		transitions = p_transitions
		ph=php
		corrodible=corrodiblep
		

func _init_materials() -> void:
	
	MATERIALS[-1] = MaterialData.new(-1, "KEY_AIR", Color(0, 0, 0, 0),0.0, 0.02, AMBIENT_TEMP, 0, 0, false, {},-99,false)
	MATERIALS[ID_SAND] = MaterialData.new(ID_SAND, "KEY_SAND", Color(0.87, 0.73, 0.35, 1.0),1.5, 0.12, 20.0, 1, 2, true, {"above": [1500, ID_GLASS]},-99,false)
	MATERIALS[ID_WATER] = MaterialData.new(ID_WATER, "KEY_WATER", Color(0.2, 0.4, 0.9, 0.8),1.0, 0.25, 20.0, 1, 5, true,{"below": [0, ID_ICE], "above": [100, ID_STEAM]},7,false)
	MATERIALS[ID_DIRT] = MaterialData.new(ID_DIRT, "KEY_DIRT", Color(0.125, 0.073, 0.01, 1.0),99.0, 0.08, 20.0, 1, 0, false, {},-99,false)
	MATERIALS[ID_STEAM] = MaterialData.new(ID_STEAM, "KEY_STEAM", Color(0.8, 0.8, 0.85, 0.5),0.5, 0.05, 100.0, 7, 5, true,{"below": [95, ID_WATER]},7,false)
	MATERIALS[ID_FIRE] = MaterialData.new(ID_FIRE, "KEY_FIRE", Color(1, 0.4, 0.1, 1.0),0.3, 0.35, 400.0, 3, 2, true, {},-99,false)
	MATERIALS[ID_WOOD] = MaterialData.new(ID_WOOD, "KEY_WOOD", Color(0.294, 0.179, 0.063, 1.0),99.0, 0.04, 20.0, 1, 0, false,{"above": [150, ID_FIRE]},-99,false)
	MATERIALS[ID_OIL] = MaterialData.new(ID_OIL, "KEY_OIL", Color(0.05, 0.05, 0.05, 1.0),1.2, 0.06, 20.0, 2, 6, true,{"above": [100, ID_FIRE]},-99,false)
	MATERIALS[ID_MAGMA] = MaterialData.new(ID_MAGMA, "KEY_MAGMA", Color(0.41, 0.0, 0.0, 1.0),4.0, 0.40, 900.0, 7, 2, true,{"below": [700, ID_DIRT]},-99,false)
	MATERIALS[ID_ACID] = MaterialData.new(ID_ACID, "KEY_ACID", Color(0.059, 0.89, 0.0, 1.0),1.0, 0.20, 20.0, 2, 5, true, {},1,false)
	MATERIALS[ID_ICE] = MaterialData.new(ID_ICE, "KEY_ICE", Color(0.095, 0.476, 0.783, 0.9),99.0, 0.15, -10.0, 4, 0, false,{"above": [0, ID_WATER]},7,false)
	MATERIALS[ID_GLASS] = MaterialData.new(ID_GLASS, "KEY_GLASS", Color(0.634, 0.842, 1.0, 0.7),99.0, 0.03, 20.0, 2, 0, false, {},-99,false)
	MATERIALS[ID_WOODDUST] = MaterialData.new(ID_WOODDUST, "KEY_WOOD_DUST", Color(0.819, 0.613, 0.284, 1.0),1.2, 0.05, 20.0, 1, 2, true, {"above": [100, ID_FIRE]},7,false)
	MATERIALS[ID_BUTANE] = MaterialData.new(ID_BUTANE, "KEY_BUTANE", Color(0.137, 0.115, 0.088, 0.5),0.6, 0.05, 20.0, 7, 7, true,{"above": [150, ID_FIRE]},-99,false)
	MATERIALS[ID_COPPER] = MaterialData.new(ID_COPPER, "KEY_COPPER", Color(0.9, 0.604, 0.216, 1.0),99.0, 0.8, 20.0, 1, 0, false,{"above": [1085, ID_LIQUID_COPPER]},-99,true)
	MATERIALS[ID_IRON] = MaterialData.new(ID_IRON, "KEY_IRON", Color(0.68, 0.606, 0.536, 1.0),99.0, 0.5, 20.0, 1, 5, false,{"above": [1538, ID_LIQUID_IRON]},-99,true)
	MATERIALS[ID_LIQUID_COPPER] = MaterialData.new(ID_LIQUID_COPPER, "KEY_MOLTEN_COPPER", Color(0.973, 0.707, 0.384, 1.0),8.0, 0.5, 1100.0, 3, 0, true,{"below": [1075, ID_COPPER]},-99,true)
	MATERIALS[ID_LIQUID_IRON] = MaterialData.new(ID_LIQUID_IRON, "KEY_MOLTEN_IRON", Color(0.792, 0.73, 0.671, 1.0),9.0, 0.35, 1540.0, 3, 5, true,{"below": [1530, ID_IRON]},-99,true)
	MATERIALS[ID_IDEAL_INSULATOR]=MaterialData.new(ID_IDEAL_INSULATOR,"KEY_IDEAL_INSULATOR",Color(1.0, 1.0, 1.0, 1.0),99,0,20,1,2,false,{},-99,false)
	MATERIALS[ID_LIQUID_NITROGEN]=MaterialData.new(ID_LIQUID_NITROGEN,"KEY_LIQUID_NITROGEN",Color(0.807, 0.872, 1.0, 1.0),0.8,0.15,-210,5,4,true,{},-99,false)
	
	for id in [ID_WATER, ID_OIL, ID_MAGMA, ID_ACID, ID_LIQUID_COPPER, ID_LIQUID_IRON, ID_LIQUID_NITROGEN]:
		MATERIALS[id].state = "liquid"
	for id in [ID_STEAM, ID_FIRE, ID_BUTANE]:
		MATERIALS[id].state = "gas"
	_build_conductivity_lut()



class ChunkData:
	var ids: PackedInt32Array
	var alts:PackedInt32Array
	var temps:PackedFloat32Array
	var image:Image   
	var texture: ImageTexture
	var sprite:Sprite2D
	func _init(ambient_temp: int):
		var size = CHUNK_SIZE * CHUNK_SIZE
		ids.resize(size)
		alts.resize(size)
		temps.resize(size)
		ids.fill(-1)
		alts.fill(0)
		temps.fill(ambient_temp)
		image = Image.create(CHUNK_SIZE, CHUNK_SIZE, false, Image.FORMAT_RGBA8)
		image.fill(Color(0, 0, 0, 0))
		texture = ImageTexture.create_from_image(image)
		sprite = null
func mouse_to_cell() -> Vector2i:
	var mouse_pos = get_viewport().get_mouse_position()
	var local_pos= world_container.to_local(mouse_pos)
	return Vector2i(floori(local_pos.x / CELL_PIXEL_SIZE), floori(local_pos.y / CELL_PIXEL_SIZE))
func force_redraw_all() -> void:
	for chunk_coord in chunks.keys():
		var chunk: ChunkData = chunks[chunk_coord]
		for ly in range(CHUNK_SIZE):
			for lx in range(CHUNK_SIZE):
				var cell = chunk_coord * CHUNK_SIZE + Vector2i(lx, ly)
				dirty_cells[cell] = true
func temp_to_color(temp: float, is_air: bool = false) -> Color:
	var t = clamp(inverse_lerp(THERMAL_MIN, THERMAL_MAX, temp), 0.0, 1.0)
	var hue = lerp(0.66, 0.0, t)
	var alpha = 0.25 if is_air else 1.0
	return Color.from_hsv(hue, 0.9, 1.0, alpha)
#updates the images shown it used to use tilemap thats why it has this name ...
func sync_tilemap() ->void:
	if dirty_cells.is_empty():
		return
	var touched_chunks: Dictionary= {}
	for cell in dirty_cells.keys():
		var chunk_coord = cell_to_chunk(cell)
		
		var chunk = get_chunk(chunk_coord, thermal_vision)
		if chunk == null:
			continue
		ensure_chunk_sprite(chunk_coord, chunk)
		var idx=local_index(cell)
		var material_id = chunk.ids[idx]
		var color: Color
		if thermal_vision:
			# debug mode: color represents temperature instead of material
			color = temp_to_color(chunk.temps[idx], material_id == -1)
		else:
			var base_color = MATERIALS[material_id].color
			var alt = chunk.alts[idx]
			color = vary_color(base_color, alt, material_id)
		var lx =((cell.x%CHUNK_SIZE)+CHUNK_SIZE)%CHUNK_SIZE
		var ly=((cell.y%CHUNK_SIZE)+CHUNK_SIZE)%CHUNK_SIZE
		chunk.image.set_pixel(lx,ly,color)
		touched_chunks[chunk_coord] = true
	for chunk_coord in touched_chunks.keys():
		var chunk = chunks[chunk_coord]
		chunk.texture.update(chunk.image)
	dirty_cells.clear()
	#vary the color of the materials
func vary_color(base: Color, alt: int, id:int) -> Color:
	if base.a == 0.0:
		return base
		
		
	var factor
	match MATERIALS[id].vary_type:
		0: # no variation
			return base
		1: # normal brightness
			factor = [1.0, 0.9, 1.1, 0.95][alt % 4]
			return Color(clamp(base.r*factor,0,1), clamp(base.g*factor,0,1), clamp(base.b*factor,0,1), base.a)
		2: # low brightness
			factor = [1.0, 0.95, 1.05, 0.98][alt % 4]
			return Color(clamp(base.r*factor,0,1), clamp(base.g*factor,0,1), clamp(base.b*factor,0,1), base.a)
		3: # hue shift warm
			factor = [0.0, 0.01, 0.03, 0.02][alt % 4]
			return Color.from_hsv(wrapf(base.h+factor,0,1), base.s, clamp(base.v*1.1,0,1), base.a)
		4: # hue shift cool 
			factor = [0.0, -0.01, -0.03, -0.02][alt % 4]
			return Color.from_hsv(wrapf(base.h+factor,0,1), base.s, base.v, base.a)
		5: # desaturate 
			factor = [1.0, 0.9, 0.85, 0.95][alt % 4]
			return Color.from_hsv(base.h, clamp(base.s*factor,0,1), base.v, base.a)
		6: # saturate
			factor = [1.0, 1.1, 1.3, 1.2][alt % 4]
			return Color.from_hsv(base.h, clamp(base.s*factor,0,1), base.v, base.a)
		7: # alpha flicker 
			factor = [1.0, 0.7, 0.9, 0.8][alt % 4]
			return Color(base.r, base.g, base.b, clamp(base.a*factor,0,1))

	return base
func _ready() -> void:
	_init_materials()
#spinboxes defauls
	$"../setingsmenu/properties menu/Control/MarginContainer/MarginContainer/VBoxContainer/HBoxContainer/SpinBox".value=20
	$"../setingsmenu/properties menu/Control/MarginContainer/MarginContainer/VBoxContainer/HBoxContainer3/SpinBox".value=0.1

	
	
	temptimer.wait_time = 0.3   
	temptimer.start()

	timer.timeout.connect(_on_timer_timeout) #this makes shure the signal is conneted ti timer
	timer.start()   #starts timer just in case it is not starting for some weird reason...
		# Fix label widths and prevent them from expanding/shrinking
	VolumeLabel.custom_minimum_size.x = 60
	VolumeLabel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	VolumeLabel.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	
	CanvasScaleLabel.custom_minimum_size.x = 60
	CanvasScaleLabel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	CanvasScaleLabel.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	
	# Make sliders take all leftover space so they stay locked
	volumeslider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	canvasscaleslider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	

var last_time_text=""
var lastcellmouse:Vector2i
var scale_val=4.0/10.0
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var mousematerial=grid_get_id(mouse_to_cell())
	
	
	AMBIENT_TEMP=$"../setingsmenu/properties menu/Control/MarginContainer/MarginContainer/VBoxContainer/HBoxContainer/SpinBox".value
	$temptimer.wait_time=$"../setingsmenu/properties menu/Control/MarginContainer/MarginContainer/VBoxContainer/HBoxContainer3/SpinBox".value
	if holding and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or holdingDelete and not Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		holding = false
		holdingDelete=false
	if not MATERIALS[mousematerial].ph==-99:
		selectedphlabel.text=str(MATERIALS[mousematerial].ph," PH")
	else:
		selectedphlabel.text=""
	#mouse temperature
	tempselectedLabel.text = str(grid_get_temp(mouse_to_cell())) + "Cº"
		
	conductivitylabel.text=str(MATERIALS[mousematerial].conductivity)
	if mousematerial:
		selectedmaterialLabel.text=str(MATERIALS[mousematerial].name_key)
	else:
		selectedmaterialLabel.text="null"
		
	fpslabel.text=("FPS: "+str(Engine.get_frames_per_second()))
	SandCountLabel.text=("Sand: "+str(SandUpdates))
	WaterCountLabel.text=("Water: "+str(WaterUpdates))
	SteamCountLabel.text=("Steam: "+str(SteamUpdates))
	BrushSizeLabel.text=str(tr("KEY_BRUSH_SIZE")+":"+str(brush_size))
	if timelineedit.text!=last_time_text:
		last_time_text=timelineedit.text
		timer.wait_time=0.1/float(timelineedit.text)
		timer.start()
	if $"../CanvasLayer/UI/MarginContainer3/HBoxContainer/clear".button_pressed==true:
		for c in chunks.values():
			if c.sprite != null:
				c.sprite.queue_free()
		chunks.clear()
		dirty_cells.clear()
		active_chunks.clear()
		next_active_chunks.clear()
	#Settings Menu Scripts
	if settingsbutton.button_pressed and not settings_was_pressed:
		settingsmenu.visible = !settingsmenu.visible
		$"../setingsmenu/properties menu".hide()
		
		settings_was_pressed = true
	elif not settingsbutton.button_pressed:
		settings_was_pressed = false
	#Settings Sliders
	globalvolume=volumeslider.value
	VolumeLabel.text=tr("KEY_VOLUME")+":"+str(volumeslider.value)
	var old_s = world_container.scale.x
	var new_s = canvasscaleslider.value
	if new_s != old_s:
		var m = get_viewport().get_mouse_position()
		world_container.position = m - (m - world_container.position) * (new_s / old_s)
		world_container.scale = Vector2(new_s, new_s)
	CanvasScaleLabel.text =tr( "KEY_WORLDSCALE")+": %.1fx" % new_s
#dispersion toggle
	dispersioning=DispersionButton.button_pressed
	
	#tempsleeptoggle
	tempignoressleeping = tempignoressleepbuton.button_pressed
	#Main
	if holding or holdingDelete:
		var tilexy = mouse_to_cell()
		var offset = floor(brush_size / 2.0)
		for c in get_line_cells(lastcellmouse, tilexy):
			for n in brush_size:
				for i in brush_size:
					var pos =c+Vector2i(n -offset,i-offset)
					grid_set(pos, brush, randi_range(0,3))
					temp_set(pos, brushtemp)
			# wake up only center and edges of rush (this is to optimize)
			wake_cell(c)
			wake_cell(c + Vector2i(-offset, -offset))
			wake_cell(c + Vector2i(offset, offset))
		grid_set(tilexy, brush, 1)
		
		temp_set(tilexy,brushtemp)
		
				
	# WASD pan
	var dir = Vector2(int(Input.is_key_pressed(KEY_A))-int(Input.is_key_pressed(KEY_D)),int(Input.is_key_pressed(KEY_W))-int(Input.is_key_pressed(KEY_S)))
	var Adir = Vector2(int(Input.is_key_pressed(KEY_LEFT))-int(Input.is_key_pressed(KEY_RIGHT)),int(Input.is_key_pressed(KEY_UP))-int(Input.is_key_pressed(KEY_DOWN)))
	#this moves tilemap with wasd using pan speed :D
	if dir != Vector2.ZERO:
		world_container.position += dir.normalized() * pan_speed * delta
	if Adir != Vector2.ZERO:
		world_container.position += Adir.normalized() * pan_speed * delta
	
	sync_tilemap()
	lastcellmouse=mouse_to_cell()

func updatebrush():
	brush_size=brushsizeslider.value
	#moved to autobuttonmaker script 
	if delete==true:
		brush=-1
		brushtemp=AMBIENT_TEMP
	
	

func _input(event:InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode==KEY_L:
		print("l")

	
	
	
	if event is InputEventKey and event.pressed and event.keycode == KEY_C:
		cleanup_empty_chunks()
	
	if event is InputEventKey and event.pressed and event.keycode == KEY_T:
		thermal_vision = !thermal_vision
		force_redraw_all()
	
	if get_viewport().gui_get_hovered_control() != null:
		updatebrush()
		return
	

	if  event is InputEventMouseButton:
		var tilexy=mouse_to_cell()
		if event.button_index == MOUSE_BUTTON_LEFT:
			holding = event.pressed
			
			delete=false
			brush=lastmaterialbrush
			
			updatebrush()
			wake_cell(tilexy)
			grid_set(tilexy,brush,1)
			
		if event.button_index == MOUSE_BUTTON_RIGHT:
			holdingDelete = event.pressed
			grid_set(tilexy,brush,1)
			wake_cell(tilexy)
			delete=true
			updatebrush()
	
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_MIDDLE:
		panning = event.pressed
	
	if event is InputEventMouseMotion and panning:
		world_container.position += event.relative
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and Input.is_key_pressed(KEY_CTRL):
			brushsizeslider.value = min(100.0, brushsizeslider.value + 1)
		
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and Input.is_key_pressed(KEY_CTRL):
			
			brushsizeslider.value = max(1.0, brushsizeslider.value - 1)
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP :
			
			canvasscaleslider.value = min(10.0, canvasscaleslider.value + 0.1)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN :
			canvasscaleslider.value = max(0.1, canvasscaleslider.value - 0.1)
#----------------------------------------------------------------
#Usefull FUNCTIONSS!!! i need this because I have to adapt the code to the new temperature map

#Cell_to_chunk function, this calculates on wich chunk this cell is located
func cell_to_chunk(cell: Vector2i)->Vector2i:
	var chunk_x = floori(float(cell.x) / CHUNK_SIZE)
	
	var chunk_y = floori(float(cell.y) / CHUNK_SIZE)
	return Vector2i(chunk_x, chunk_y)
#gets localized cords example cell 17,17->1,1
func local_index(cell: Vector2i) -> int:
	
	var lx = ((cell.x % CHUNK_SIZE) + CHUNK_SIZE) % CHUNK_SIZE
	var ly = ((cell.y % CHUNK_SIZE) + CHUNK_SIZE) % CHUNK_SIZE
	return ly * CHUNK_SIZE + lx
#gets chunk from chunk dictionary
func get_chunk(chunk_coord: Vector2i, create_if_missing: bool):
	if chunks.has(chunk_coord):
		return chunks[chunk_coord]
		
		
	if not create_if_missing:
		return null
	var chunknew=ChunkData.new(AMBIENT_TEMP)
	chunks[chunk_coord]= chunknew
	return chunknew
#this function wakes up surrounding cells 
func wake_cell(cell: Vector2i)->void:
	for dx in [-1, 0, 1]:      
		for dy in [-1, 0, 1]:  
			var neighborcell = cell + Vector2i(dx, dy)
			var chunk = cell_to_chunk(neighborcell)
			# Marcamos ese chunk como "activo para el próximo tick"
			next_active_chunks[chunk] = true

# Moves a material from `from` to `to`, carrying its temperature with it.
# 
func move_material(from: Vector2i, to: Vector2i, id: int, alt_tile: int) -> void:
	var totemp = grid_get_temp(to)
		
	grid_set(to, id, alt_tile)
	temp_set(to, grid_get_temp(from))
	grid_set(from, -1, 0)
	
	temp_set(from, totemp)
 
	wake_cell(from)
	wake_cell(to)
	

# Swaps two materials' tiles AND their temperatures.
# usefull for temperature 
func swap_material(a: Vector2i, b: Vector2i) -> void:
	var a_id = grid_get_id(a)
	var a_alt = grid_get_alt(a)
	var b_id = grid_get_id(b)
	var b_alt = grid_get_alt(b)
	var a_temp = grid_get_temp(a)
	
	var b_temp = grid_get_temp(b)

	grid_set(a, b_id, b_alt)
	grid_set(b, a_id, a_alt)
	
	temp_set(a,b_temp)
	
	temp_set(b,a_temp)
	
	wake_cell(a)
	wake_cell(b)
#its used to move more than 1 cell at a time so cells don't phase through things, this is kind of like a raycast
func trace_forward(cell: Vector2i, dir: Vector2i) -> Vector2i:
	var steps=max(abs(dir.x), abs(dir.y))
	var step=Vector2i(sign(dir.x), sign(dir.y))
	var current=cell
	for i in range(steps):
		var next= current+step
		if grid_get_id(next)== -1:
			current=next
		else:
			return next 
	return current

func simulate_powder(cell: Vector2i, ID: int, dir: Vector2i, ProccesedCells: Dictionary) -> void:
	var density = MATERIALS[ID].density
	var variation = grid_get_alt(cell)

	var fwd = cell + dir                          # straight ahead (e.g. directly below)
	var diag_left = cell + dir + Vector2i(-1, 0)   # ahead-and-left (e.g. down-left)
	var diag_right = cell + dir + Vector2i(1, 0)   # ahead-and-right (e.g. down-right)
	var side_left = cell + Vector2i(-1, 0)         # directly beside, same row (used as a "clearance check")
	var side_right = cell + Vector2i(1, 0)
	#case 1 just falling without being blocked by anything
	if grid_get_id(fwd)==-1 and not ProccesedCells.has(fwd) and not ProccesedCells.has(cell):
		move_material(cell,fwd,ID,variation)
		ProccesedCells[cell]=true
		ProccesedCells[fwd]=true
		return 
	#case 2 where we want to move to is occupied by something LESS dense
	if grid_get_id(fwd)!=-1 and MATERIALS[grid_get_id(fwd)].density< density and not ProccesedCells.has(fwd) and not ProccesedCells.has(cell):
		swap_material(cell,fwd)
		ProccesedCells[cell]=true
		ProccesedCells[fwd]=true
		return 
	#case 3 where we want to move to is occupuied by a denser or same density material
	if randi_range(0, 1) == 1:
		if grid_get_id(diag_left) == -1 and grid_get_id(side_left) == -1 and not ProccesedCells.has(diag_left) and not ProccesedCells.has(cell):
			move_material(cell, diag_left, ID, variation)
			ProccesedCells[cell] = true
			ProccesedCells[diag_left] = true
			return
			#try to swap lighter materials that are on our diag left
		if grid_get_id(side_left) != -1 and grid_get_id(diag_left) != -1 and MATERIALS[grid_get_id(side_left)].density != null and MATERIALS[grid_get_id(diag_left)].density != null:
			if MATERIALS[grid_get_id(diag_left)].density < density and MATERIALS[grid_get_id(side_left)].density < density and not ProccesedCells.has(cell) and not ProccesedCells.has(diag_left):
				swap_material(cell, diag_left)
				ProccesedCells[cell] = true
				ProccesedCells[diag_left] = true
				return

	else:
		if grid_get_id(diag_right) == -1 and grid_get_id(side_right) == -1 and not ProccesedCells.has(cell) and not ProccesedCells.has(diag_right):
			move_material(cell, diag_right, ID, variation)
			ProccesedCells[cell] = true
			ProccesedCells[diag_right] = true
			return
		#try to swap lighter materials that are on our diag right
		if grid_get_id(side_right) != -1 and grid_get_id(diag_right) != -1 and MATERIALS[grid_get_id(side_right)].density != null and MATERIALS[grid_get_id(diag_right)].density != null:
			if MATERIALS[grid_get_id(diag_right)].density < density and MATERIALS[grid_get_id(side_right)].density < density and not ProccesedCells.has(cell) and not ProccesedCells.has(diag_right):
				swap_material(cell, diag_right)
				ProccesedCells[cell] = true
				ProccesedCells[diag_right] = true

# Handles liquid movement: water, steam... and if blocked they spread sideways looking for a gap.
# dir:
#   Vector2i(0, 1)  = down 
#   Vector2i(0, -1) = up  
func simulate_fluid(cell: Vector2i, ID: int, dir: Vector2i, ProccesedCells: Dictionary) -> void:
	var density = MATERIALS[ID].density
	
	var dispersion = MATERIALS[ID].dispersion # how many tiles sideways this material can "look" for a gap
	if dispersioning==false:
		dispersion=2
	var variation = grid_get_alt(cell)
	var fwd = trace_forward(cell, dir) # the cell directly in the preferred direction (down for water, up for steam)
	
	#Case 1 just moving when nothing is blocking
	if grid_get_id(fwd)==-1 and not ProccesedCells.has(cell) and not ProccesedCells.has(fwd):
		move_material(cell,fwd,ID,variation)
		ProccesedCells[cell] = true
		ProccesedCells[fwd] = true
		return
	#Case 2 the cell where we want to move to is occupied by something less dense than our material
	if grid_get_id(fwd) != -1 and MATERIALS[grid_get_id(fwd)].density < density and not ProccesedCells.has(cell) and not ProccesedCells.has(fwd):
		swap_material(cell, fwd)
		ProccesedCells[cell] = true
		ProccesedCells[fwd] = true
		return
	#Case 3 where we want to move tho is occupied by smth denser or with equal density 
	var d = 1 if randi_range(0, 1) == 1 else -1 #outputs a random number 1 or -1, that later becomes the direction
	var target=null
	for x in range(1,dispersion):
		if grid_get_id(cell+Vector2i(d*x,0))!=-1 : #check if cell not empty
			if MATERIALS[grid_get_id(cell+Vector2i(d*x,0))].density>density :
					target=cell+Vector2i(d*x-d,0)
					break
		if x==dispersion-1:
			target=cell + Vector2i(d * x, 0)
	#case 3.1 we found our target and we move to it
					
	if randi_range(0,1)==1:
		if target!=null and not ProccesedCells.has(cell) and not ProccesedCells.has(target) and grid_get_id(target)==-1:
			move_material(cell, target, ID, variation)
			ProccesedCells[cell] = true
			ProccesedCells[target] = true
	#case 3.2 we found no target so we move sideways
	else:
		if grid_get_id(cell + Vector2i(-d, 0)) == -1 and not ProccesedCells.has(cell) and not ProccesedCells.has(cell + Vector2i(-d, 0)):
			move_material(cell, cell + Vector2i(-d, 0), ID, variation)
			ProccesedCells[cell] = true
			ProccesedCells[cell + Vector2i(-d, 0)] = true
#this is just the same as liquid but it has a chance of not moving lol
func simulate_viscous(cell: Vector2i, ID: int, dir: Vector2i, ProccesedCells: Dictionary, move_chance: float) -> void:
	if randf() > move_chance:
		ProccesedCells[cell] = true # too viscouse to move try next tick :D
		return
	simulate_fluid(cell, ID, dir, ProccesedCells)
#simulate acid
func corrode(cell,ID,mode):
	var ph=MATERIALS[ID].ph
	if mode==1:
		for dx in [-1, 0, 1]:      
			for dy in [-1, 0, 1]:  
				var neighborcell = cell + Vector2i(dx, dy)
				if MATERIALS[grid_get_id(neighborcell)].corrodible:
					
					grid_set(neighborcell,-1,-1)
	
func simulate_acid(cell: Vector2i, ID: int, dir: Vector2i, ProccesedCells: Dictionary)->void:
	simulate_fluid(cell,ID,dir,ProccesedCells)
	if randi_range(1,3)==3:
		corrode(cell,ID,1)





#simulate fire material 
func simulate_fire(cell: Vector2i, ID: int, dir: Vector2i, ProccesedCells: Dictionary, canburnlist:Array,flammability:float,maxinitialhealth:int,mininitialhealth:int) -> void:
	var density = MATERIALS[ID].density
	var dispersion = MATERIALS[ID].dispersion # how many tiles sideways this material can "look" for a gap
	var variation = grid_get_alt(cell)
	var fwd = cell + dir # the cell directly in the preferred direction (down for water, up for steam)
	var initialhealth=randi_range(mininitialhealth,maxinitialhealth)
	if FireHealth.has(cell)!=true:
		FireHealth.set(cell,initialhealth)
	if FireHealth.get(cell)<=0:
		FireHealth.erase(cell)
		grid_set(cell,-1,0)
		#temp_set(cell,AMBIENT_TEMP)  #shouldnt e set to ambient this is bcs if its set to ambient we wont conserve temperature
		return
	if FireHealth.get(cell)!=null:
		FireHealth.set(cell,FireHealth.get(cell)-1)
	for dx in [-1, 0, 1]:      
		for dy in [-1, 0, 1]:  
			var neighborcell = cell + Vector2i(dx, dy)
			if canburnlist.has(grid_get_id(neighborcell)) and randf()<flammability:
				grid_set(neighborcell,5,randi_range(0,3))
				wake_cell(neighborcell)
				FireHealth.set(cell,FireHealth.get(cell)-1)
				return
			
			# Marcamos ese chunk como "activo para el próximo tick"
			
	#Case 1 just moving when nothing is blocking
	if grid_get_id(fwd)==-1 and not ProccesedCells.has(cell) and not ProccesedCells.has(fwd):
		move_material(cell,fwd,ID,variation)
		FireHealth.set(fwd,FireHealth.get(cell))
		FireHealth.erase(cell)
		ProccesedCells[cell] = true
		ProccesedCells[fwd] = true
		return
	#Case 2 the cell where we want to move to is occupied by something less dense than our material
	if grid_get_id(fwd) != -1 and MATERIALS[grid_get_id(fwd)].density < density and not ProccesedCells.has(cell) and not ProccesedCells.has(fwd):
		FireHealth.set(fwd, FireHealth.get(cell))
		FireHealth.erase(cell)
		swap_material(cell, fwd)
		ProccesedCells[cell] = true
		ProccesedCells[fwd] = true
		return
	#Case 3 where we want to move tho is occupied by smth denser or with equal density 
	var d = 1 if randi_range(0, 1) == 1 else -1 #outputs a random number 1 or -1, that later becomes the direction
	var target=null
	for x in range(1,dispersion):
		if grid_get_id(cell+Vector2i(d*x,0))!=-1 : #check if cell not empty
			if MATERIALS[grid_get_id(cell+Vector2i(d*x,0))].density>density :
					target=cell+Vector2i(d*x-d,0)
					break
		if x==dispersion-1:
			target=cell+Vector2i(d*x-d,0)
	#case 3.1 we found our target and we move to it
					
	if randi_range(0,1)==1:
		if target!=null and not ProccesedCells.has(cell) and not ProccesedCells.has(target) and grid_get_id(target)==-1:
			
			move_material(cell, target, ID, variation)
			FireHealth.set(target,FireHealth.get(cell))
			FireHealth.erase(cell)
			ProccesedCells[cell] = true
			ProccesedCells[target] = true
	#case 3.2 we found no target so we move sideways
	else:
		if grid_get_id(cell + Vector2i(-d, 0)) == -1 and not ProccesedCells.has(cell) and not ProccesedCells.has(cell + Vector2i(-d, 0)):
			
			move_material(cell, cell + Vector2i(-d, 0), ID, variation)
			FireHealth.set(cell + Vector2i(-d, 0),FireHealth.get(cell))
			FireHealth.erase(cell)
			ProccesedCells[cell] = true
			ProccesedCells[cell + Vector2i(-d, 0)] = true

const MAX_CONDUCTIVITY:float = 0.25 # max conduct to not make conduction loops
const MIN_TRANSFER: float = 0.01     # minum temp transfer
const CARDINAL_OFFSETS := [Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)]
var CONDUCTIVITY_LUT := PackedFloat32Array()
#array so threads can read conductivity without conflicts and so its thread safe
func _build_conductivity_lut() -> void:
	CONDUCTIVITY_LUT.resize(21) # array size small=less lag, this is read like 500+ times perchunk kind of crazy
	for id in MATERIALS:#dynamic material list so we have no errors
		CONDUCTIVITY_LUT[id + 1] = MATERIALS[id].conductivity #copy material cond to our own


#Temperature multithreading, this will split chunks across cpu threads using WorkerThreadPool
#each worker thread reads _temp_coords[index] and writes ONLY to _temp_results[index]
#this prevents race conditions, that is when two threads write to the same memory at the same time


var _temp_coords: Array=[]
var _temp_results: Array=[]
# Computes one heatconduction step for a single 16x16 chunk.
# Designed to run in parallel across multiple CPU cores: it NEVER changes global state
func compute_chunk_temps(chunk_coord: Vector2i, chunk: ChunkData) -> Dictionary:
	#frist we clone the chunks temperatures so we can later make the calculations(on diffrent threads) and after they are done applicate them
	var new_temps = chunk.temps.duplicate()
	var ids:=chunk.ids
	var temps:=chunk.temps
	var origin:= chunk_coord*CHUNK_SIZE
	#this are local dictionaries (only this thread  can acces) they are  safe from other threads
	var local_cross:={} # stores heat accros the 16x16 border: Vector2i
	var local_wake:={}# stores chunk coordinates that need to wake up

	for ly in range(CHUNK_SIZE):
		var row:=ly*CHUNK_SIZE
		for lx in range(CHUNK_SIZE):
			var idx:=row+lx
			var cell_id:=ids[idx]
			#ideal insulator never conducts any heat so we skip to not make uneccesary calculaitons
			if cell_id==ID_IDEAL_INSULATOR:
				continue
					
			var cell_temp:=temps[idx]
			
			#lowest  neighbor
			var lowest_t:=cell_temp 
			var lowest_id:=-1
			var lowest_nidx:=-1
			var lowest_c:=Vector2i.ZERO
			
			var lowest_in_chunk:=true
			var found:=false
			for offset in CARDINAL_OFFSETS:
				
				var nlx: int = lx+offset.x
				var nly: int=ly + offset.y
				#neihgbor is inside our chunk
				if nlx >= 0 and nlx<CHUNK_SIZE and nly>=0 and nly <CHUNK_SIZE:
					var nidx:= nly*CHUNK_SIZE + nlx
					var nid :=ids[nidx]
					if nid==ID_IDEAL_INSULATOR:
						continue
					var ntemp:= temps[nidx]
					if ntemp< lowest_t:
						lowest_t =ntemp
						lowest_id= nid
						lowest_nidx= nidx
						lowest_in_chunk =true
						found= true
				
				#its not inside our chunk
				else:
					var ncell := Vector2i(origin.x + nlx, origin.y + nly)
					var nchunk = get_chunk(cell_to_chunk(ncell), false)
					var nid := -1
					var ntemp := float(AMBIENT_TEMP)
					if nchunk != null:
						var ext_idx := local_index(ncell)
						nid = nchunk.ids[ext_idx]
						ntemp = nchunk.temps[ext_idx]
					if nid == ID_IDEAL_INSULATOR:
						continue
					if ntemp < lowest_t:
						lowest_t = ntemp
						lowest_id = nid
						lowest_c = ncell
						lowest_in_chunk = false
						found = true
				#no colder neigbor found heat on this cell stays the same
			if not found:
				continue
			
			#transfer calculations
			var c_cell := CONDUCTIVITY_LUT[cell_id + 1]
			var c_neighbor := CONDUCTIVITY_LUT[lowest_id + 1]
			var conductivity := minf((c_cell + c_neighbor) * 0.5, MAX_CONDUCTIVITY)
			
			
			#Fouriers law approximation: heat flow scales with temperature difference
			var transfer := (cell_temp - lowest_t) * conductivity
			if transfer < MIN_TRANSFER:
				continue
				#wake up chunk so phase transitions can execute
			if transfer > wakeuptempmargin:
				local_wake[chunk_coord] = true
				if not lowest_in_chunk:
					local_wake[cell_to_chunk(lowest_c)] = true
			# Conserve thermal energy: subtract heat from this cell, add it to the cold neighbor
			new_temps[idx] -= transfer
			if lowest_in_chunk:
				new_temps[lowest_nidx]+=transfer
			else:
				local_cross[lowest_c]=local_cross.get(lowest_c,0.0)+transfer
		#return all the new chunk temperatures and wakes
	return {
		"temps": new_temps,
		"cross": local_cross,#heat that escaped outside of chunk
		"wake": local_wake
	}


func _temp_task(index: int) -> void:
	var coord: Vector2i = _temp_coords[index]
	var chunk: ChunkData = chunks[coord]
	_temp_results[index] = compute_chunk_temps(coord, chunk)

# mainthread orchestrator triggered every temptimer
func _on_temptimer_timeout() -> void:
	var raw_coords = chunks.keys() if tempignoressleeping else active_chunks.keys()
	_temp_coords.clear()
	for coord in raw_coords:
		if chunks.has(coord):
			_temp_coords.append(coord)

	var count := _temp_coords.size()
	if count == 0:
		return

	_temp_results.resize(count)

	# This executes work across all CPU cores in parallel and block until every chunk finishes.
	var group_id := WorkerThreadPool.add_group_task(_temp_task, count)
	WorkerThreadPool.wait_for_group_task_completion(group_id)

	# Apply results safely back to main thread and merge them
	for i in range(count):
		var coord:Vector2i = _temp_coords[i]
		var res:Dictionary = _temp_results[i] #thread results
		var chunk:ChunkData = chunks[coord]
		var new_t:PackedFloat32Array = res["temps"]

		if thermal_vision:
			_mark_changed_cells(coord, chunk.temps, new_t)
		#apply heat diferences in chunk
		chunk.temps = new_t
		#apply heat changes outside of chunk
		for cell in res["cross"]:
			var c = get_chunk(cell_to_chunk(cell), false)
			if c != null:
				c.temps[local_index(cell)]+=res["cross"][cell]
				if thermal_vision:
					dirty_cells[cell]=true
		#wake up chunks that have to wake up(because of big temp jumps)
		for w_coord in res["wake"]:
			next_active_chunks[w_coord]=true

func _on_timer_timeout() -> void:
	
	
	updateslabel.text=("Active pixels: "+str(updates))
	updates=0
	SandUpdates=0
	WaterUpdates=0
	SteamUpdates=0
	var ProccesedCells = {} #this just prevents cells from overwiring 
	
	
	
	for chunk_coord in active_chunks.keys():
		#calculates the start of the chunk
		var initial_x = chunk_coord.x * CHUNK_SIZE
		var initial_y = chunk_coord.y * CHUNK_SIZE
		
		
		#simulate the chunk
		for x in range(CHUNK_SIZE):
			for y in range(CHUNK_SIZE):
				var cell = Vector2i(initial_x + x, initial_y + y)
				var id = grid_get_id(cell)
				
				updates = updates + 1
				if ProccesedCells.has(cell) or id==-1:
					continue #skip already proccesed cells
				var temp = grid_get_temp(cell)
				if MATERIALS[id].transitions:
					var rule = MATERIALS[id].transitions
					if rule.has("above") and temp > rule["above"][0]:
						grid_set(cell, rule["above"][1], randi_range(0, 3))
						wake_cell(cell)
					elif rule.has("below") and temp < rule["below"][0]:
						grid_set(cell, rule["below"][1], randi_range(0, 3))
						wake_cell(cell)
				match grid_get_id(cell):
					ID_SAND:
						simulate_powder(cell,ID_SAND,Vector2i(0,1),ProccesedCells)
						SandUpdates=SandUpdates+1
						
						
					ID_WATER:
						simulate_fluid(cell,ID_WATER,Vector2i(0,1),ProccesedCells)
						WaterUpdates=WaterUpdates+1
						

					ID_STEAM:
						simulate_fluid(cell,ID_STEAM,Vector2i(0,-1),ProccesedCells)
						SteamUpdates=SteamUpdates+1
					ID_FIRE:
						simulate_fire(cell,ID_FIRE, Vector2i(0,-2),ProccesedCells,[6],0.3,10,5)
					ID_MAGMA:
						simulate_fire(cell,ID_MAGMA,Vector2i(0,1),ProccesedCells,[6],0.1,20,10)
					ID_OIL:
						simulate_fluid(cell,ID_OIL,Vector2i(0,2),ProccesedCells)
					ID_WOODDUST:
						simulate_powder(cell,ID_WOODDUST,Vector2i(0,1),ProccesedCells)
					ID_BUTANE:
						simulate_fluid(cell,ID_BUTANE,Vector2i(0,-1),ProccesedCells)
					ID_ACID:
						simulate_acid(cell,ID_ACID,Vector2(0,2),ProccesedCells)
					ID_LIQUID_COPPER:
						simulate_fluid(cell,ID_LIQUID_COPPER,Vector2(0,1),ProccesedCells)
					ID_LIQUID_IRON:
						simulate_fluid(cell,ID_LIQUID_IRON,Vector2(0,1),ProccesedCells)
					ID_LIQUID_NITROGEN:
						simulate_fluid(cell,ID_LIQUID_NITROGEN,Vector2(0,1),ProccesedCells)
					
	active_chunks = next_active_chunks
	next_active_chunks = {}
	

	

func is_chunk_empty(chunk: ChunkData) -> bool:
	for id in chunk.ids:
		if id != -1:
			return false
	return true
func cleanup_empty_chunks() -> void:
	var removed = 0
	for chunk_coord in chunks.keys():
		var chunk: ChunkData = chunks[chunk_coord]
		if is_chunk_empty(chunk):
			if chunk.sprite != null:
				chunk.sprite.queue_free()
			chunks.erase(chunk_coord)
			active_chunks.erase(chunk_coord)
			next_active_chunks.erase(chunk_coord)
			removed += 1
	print("Cleaned up ", removed, " empty chunks")



func _mark_changed_cells(coord: Vector2i, old_t: PackedFloat32Array, new_t: PackedFloat32Array) -> void:
	var origin = coord * CHUNK_SIZE
	for i in range(old_t.size()):
		if roundi(old_t[i]) != roundi(new_t[i]):
			dirty_cells[origin + Vector2i(i % CHUNK_SIZE, i / CHUNK_SIZE)] = true


func _on_chunkcleaner_timeout() -> void:
	print("-------------------------")
	print("Before FPS: "+str(Engine.get_frames_per_second()))
	print("Executing Autocleaner...")
	print("Running time:",Time.get_ticks_msec()/1000,"sec")
	print("Before Active chunks: ", active_chunks.size())
	cleanup_empty_chunks()
	print("After Active chunks: ", active_chunks.size())
	print("After FPS: "+str(Engine.get_frames_per_second()))
	print("-------------------------")

@onready var menu=$"../setingsmenu"
@onready var newmenu=$"../setingsmenu/properties menu"
func _on_button_button_down() -> void:
	
	menu.visible=false
	newmenu.visible=true


func _on_quit_button_down() -> void:
	menu.visible=false
	newmenu.visible=false


func _on_quit_3_button_down() -> void:
	
	$"../CanvasLayer/UI/Panel".visible=false


func _on_check_button_pressed() -> void:
	if $"../setingsmenu/Control/MarginContainer/MarginContainer/VBoxContainer/vsync/CheckButton".button_pressed:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
		
	else:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		
