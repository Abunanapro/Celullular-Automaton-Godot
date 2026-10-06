extends Node
class_name DataLogger

# ---------------------------------------------------------------------------
# TEMPERATURE-ONLY logger for the falling-sand sim.
# Everything here is about temperature: single-cell curves, per-material
# average temperature, neighbor-to-neighbor temperature differences, and
# total heat energy in the system. Nothing about material counts, chunk
# stats, etc.
# ---------------------------------------------------------------------------

var recording := false
var start_time_msec: int = 0

# series_name -> Array of {t: float, value: float}
var series: Dictionary = {}

func start_recording() -> void:
	recording = true
	start_time_msec = Time.get_ticks_msec()
	series.clear()
	cell_snapshots.clear()

func stop_recording() -> void:
	recording = false

func elapsed() -> float:
	return (Time.get_ticks_msec() - start_time_msec) / 1000.0

func record_sample(series_name: String, value: float) -> void:
	if not recording:
		return
	if not series.has(series_name):
		series[series_name] = []
	series[series_name].append({"t": elapsed(), "value": value})

func _material_name(sim: Node, id: int) -> String:
	if id == -1:
		return "air"
	if sim.MATERIALS.has(id):
		return sim.MATERIALS[id].name_key
	return "unknown_%d" % id

# ---------------------------------------------------------------------------
# --- Single-cell temperature curves ---
# ---------------------------------------------------------------------------

# Track a fixed world cell's temperature over time (cooling/heating curve).
# Use a fixed coordinate, NOT the mouse, so you get a clean curve instead
# of jumping between whatever cell the cursor happens to be over.
func record_fixed_cell(sim: Node, cell: Vector2i, label: String) -> void:
	var t = sim.grid_get_temp(cell)
	if t != -1:
		record_sample(label, float(t))

# ---------------------------------------------------------------------------
# --- Average temperature per material (auto-discovers materials) ---
# ---------------------------------------------------------------------------

# Call once per tick. Logs one series per material currently present on the
# grid: "<material_name>_avg_temp". No material IDs to list by hand.
func record_avg_temp_per_material(sim: Node) -> void:
	if not recording:
		return
	var temp_sums: Dictionary = {}   # id -> sum of temps
	var counts: Dictionary = {}      # id -> count

	for chunk in sim.chunks.values():
		for i in range(chunk.ids.size()):
			var id = chunk.ids[i]
			if id == -1:
				continue # skip air
			counts[id] = counts.get(id, 0) + 1
			temp_sums[id] = temp_sums.get(id, 0) + chunk.temps[i]

	for id in counts.keys():
		var name_key = _material_name(sim, id)
		record_sample(name_key + "_avg_temp", float(temp_sums[id]) / float(counts[id]))

# ---------------------------------------------------------------------------
# --- Global heat: total energy + total temperature difference in motion ---
# ---------------------------------------------------------------------------

# Call once per tick. Logs:
#  - total_heat_energy: sum of (temp - ambient) over every occupied cell —
#    tells you whether the system is gaining or losing energy overall.
#  - total_temp_diff_neighbors: sum of |temp difference| between every pair
#    of neighboring occupied cells — a proxy for how much heat is "in
#    motion" right now (bigger = more temperature imbalance to resolve).
func record_global_heat_flow(sim: Node) -> void:
	if not recording:
		return
	var total_energy := 0.0
	var total_flux := 0.0
	for chunk_coord in sim.chunks.keys():
		var chunk = sim.chunks[chunk_coord]
		for ly in range(sim.CHUNK_SIZE):
			for lx in range(sim.CHUNK_SIZE):
				var idx = ly * sim.CHUNK_SIZE + lx
				if chunk.ids[idx] == -1:
					continue
				var t = chunk.temps[idx]
				total_energy += t - sim.AMBIENT_TEMP
				# only right/down neighbor so each pair counts once, not twice
				for offset in [Vector2i(1, 0), Vector2i(0, 1)]:
					var ncell = chunk_coord * sim.CHUNK_SIZE + Vector2i(lx + offset.x, ly + offset.y)
					var nt = sim.grid_get_temp(ncell)
					if nt != -1:
						total_flux += abs(t - nt)
	record_sample("total_heat_energy", total_energy)
	record_sample("total_temp_diff_neighbors", total_flux)

# ---------------------------------------------------------------------------
# --- Detailed cell + neighbor temperatures (coords included) ---
# ---------------------------------------------------------------------------

var tracked_cells: Dictionary = {}   # label -> Vector2i
var cell_snapshots: Array = []       # rows of detailed per-cell temp data

const _SNAPSHOT_COLUMNS = [
	"label", "t", "x", "y", "material", "temp",
	"neighbor_up_temp", "neighbor_up_temp_diff",
	"neighbor_down_temp", "neighbor_down_temp_diff",
	"neighbor_left_temp", "neighbor_left_temp_diff",
	"neighbor_right_temp", "neighbor_right_temp_diff",
]

# Register a cell to follow every tick, e.g. where you drop your test
# material. label is just a name you choose, e.g. "hotspot".
func track_cell(label: String, cell: Vector2i) -> void:
	tracked_cells[label] = cell

func untrack_cell(label: String) -> void:
	tracked_cells.erase(label)

func clear_tracked_cells() -> void:
	tracked_cells.clear()

# One full temperature snapshot (coords + material + own temp + all 4
# neighbors' temps and temp differences) for ONE cell.
func record_cell_full(sim: Node, cell: Vector2i, label: String) -> void:
	if not recording:
		return
	var id = sim.grid_get_id(cell)
	var temp = sim.grid_get_temp(cell)
	var entry = {
		"label": label, "t": elapsed(), "x": cell.x, "y": cell.y,
		"material": _material_name(sim, id), "temp": temp,
	}
	var dirs = {
		"up": Vector2i(0, -1), "down": Vector2i(0, 1),
		"left": Vector2i(-1, 0), "right": Vector2i(1, 0),
	}
	for dir_name in dirs.keys():
		var ntemp = sim.grid_get_temp(cell + dirs[dir_name])
		entry["neighbor_%s_temp" % dir_name] = ntemp
		entry["neighbor_%s_temp_diff" % dir_name] = temp - ntemp
	cell_snapshots.append(entry)


func record_tracked_cells(sim: Node) -> void:
	for label in tracked_cells.keys():
		record_cell_full(sim, tracked_cells[label], label)

#
# --- Export ---
#

func export_csv(path: String) -> void:
	var file = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("DataLogger: could not open " + path + " for writing")
		return
	file.store_line("series,t,value")
	for series_name in series.keys():
		for point in series[series_name]:
			file.store_line("%s,%f,%f" % [series_name, point["t"], point["value"]])
	file.close()
	print("DataLogger: exported ", series.size(), " series to ", path)

func export_cell_snapshots_csv(path: String) -> void:
	var file = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("DataLogger: could not open " + path + " for writing")
		return
	file.store_line(",".join(_SNAPSHOT_COLUMNS))
	for entry in cell_snapshots:
		var row := []
		for col in _SNAPSHOT_COLUMNS:
			row.append(str(entry.get(col, "")))
		file.store_line(",".join(row))
	file.close()
	print("DataLogger: exported ", cell_snapshots.size(), " cell snapshots to ", path)

func clear() -> void:
	series.clear()
	cell_snapshots.clear()
