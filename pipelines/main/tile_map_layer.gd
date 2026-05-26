extends TileMapLayer

signal mini_game_finished
@onready var start_label = $"../CanvasLayer/start!_label"
@onready var finish_label = $"../CanvasLayer/finish!_label"

var can_interact = false

const ROTATION_MAP = {
	Vector2i(0, 0): Vector2i(1, 0),
	Vector2i(1, 0): Vector2i(0, 0),
	
	Vector2i(2, 0): Vector2i(3, 0),
	Vector2i(3, 0): Vector2i(4, 0),
	Vector2i(4, 0): Vector2i(5, 0),
	Vector2i(5, 0): Vector2i(2, 0),
	
	Vector2i(11, 0): Vector2i(12, 0),
	Vector2i(12, 0): Vector2i(13, 0),
	Vector2i(13, 0): Vector2i(14, 0),
	Vector2i(14, 0): Vector2i(11, 0)
}

var start_cell = Vector2i(1, 1)
var finish_cell = Vector2i(7, 7)

func _ready():
	can_interact = false
	
	start_label.hide()
	finish_label.hide()
	
	start_label.show()
	$"start!_sound".play()
	await get_tree().create_timer(2).timeout
	start_label.hide()
	can_interact = true

func _unhandled_input(event):
	if not can_interact:
		return
	
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var clicked_cell = local_to_map(get_local_mouse_position())
		
		if get_cell_source_id(clicked_cell) != -1:
			rotate_pipe(clicked_cell)
			check_win_condition()

func rotate_pipe(cell: Vector2i):
	var source_id = get_cell_source_id(cell)
	var atlas_coords = get_cell_atlas_coords(cell)
	
	if ROTATION_MAP.has(atlas_coords):
		var next_rotation = ROTATION_MAP[atlas_coords]
		set_cell(cell, source_id, next_rotation)

func get_pipe_connections(cell: Vector2i) -> Array:
	var tile_data = get_cell_tile_data(cell)
	if tile_data:
		var data = tile_data.get_custom_data("connections")
		if data is Array:
			return data
	return []

func check_win_condition():
	var visited = []
	var stack = [start_cell]
	
	while stack.size() > 0:
		var current = stack.pop_back()
		
		if current == finish_cell:
			on_victory()
			return true
			
		if current in visited:
			continue
		visited.append(current)
		
		var current_connections = get_pipe_connections(current)
		
		for conn in current_connections:
			var direction = Vector2i(conn)
			var neighbor = current + direction
			
			if get_cell_source_id(neighbor) != -1:
				var neighbor_connections = get_pipe_connections(neighbor)
				var opposite_direction = -direction
				
				var connections_match = false
				for n_conn in neighbor_connections:
					if Vector2i(n_conn) == opposite_direction:
						connections_match = true
						break
				
				if connections_match:
					if not neighbor in visited:
						stack.append(neighbor)
	return false
	
func on_victory():
	can_interact = false
	finish_label.show()
	$"finish!_sound".play()
	await get_tree().create_timer(1.5).timeout
	emit_signal("mini_game_finished")
	get_parent().queue_free()
