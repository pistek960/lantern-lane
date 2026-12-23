extends Node2D

const LANTERN_SCENE: PackedScene = preload("res://scenes/lantern.tscn")
const FRIEND_SCENE: PackedScene = preload("res://scenes/forest_friend.tscn")
const OWL_TEXTURE: Texture2D = preload("res://assets/art/owl.svg")
const HOME_TEXTURE: Texture2D = preload("res://assets/art/home_cottage.svg")
const LIGHT_RADIUS := 112.0
const NARRATIVE_HINT_DELAY := 16.0

@onready var player: CharacterBody2D = $Player
@onready var camera: Camera2D = $Camera2D
@onready var chime: AudioStreamPlayer = $Chime

var route_points := PackedVector2Array([
	Vector2(145.0, 650.0),
	Vector2(330.0, 580.0),
	Vector2(510.0, 550.0),
	Vector2(690.0, 580.0),
	Vector2(850.0, 680.0),
	Vector2(1030.0, 690.0),
	Vector2(1190.0, 585.0),
	Vector2(1370.0, 470.0),
	Vector2(1550.0, 475.0),
	Vector2(1730.0, 560.0),
	Vector2(1905.0, 660.0),
	Vector2(2110.0, 620.0)
])
var world_size := Vector2(2300.0, 1500.0)
var player_start := Vector2(145.0, 650.0)
var home_position := Vector2(2110.0, 620.0)
var stage_title: String = "Mosslight Meadow"
var ground_color := Color("#1c2c3c")
var foliage_color := Color("#26394a")
var path_colors: Array[Color] = [
	Color("#514d5b"), Color("#887d7b"), Color("#b8a18e"), Color("#d2b998", 0.43)
]
var lantern_positions: Array[Vector2] = [
	Vector2(510.0, 550.0),
	Vector2(1030.0, 690.0),
	Vector2(1550.0, 475.0)
]
var friend_positions: Array[Vector2] = [
	Vector2(470.0, 480.0),
	Vector2(970.0, 775.0),
	Vector2(1600.0, 565.0)
]
var log_positions: Array[Vector2] = [
	Vector2(755.0, 600.0),
	Vector2(1340.0, 490.0)
]
var puddle_positions: Array[Vector2] = [
	Vector2(340.0, 635.0),
	Vector2(1820.0, 625.0)
]

var _lanterns: Array[Node2D] = []
var _friends: Array[Node2D] = []
var _tree_positions: Array[Vector2] = []
var _tree_sizes: Array[float] = []
var _tree_colors: Array[Color] = []
var _stars: Array[Vector2] = []
var _ambient_fireflies: Array[Vector2] = []
var _ridge_positions: Array[Vector2] = []
var _ridge_heights: Array[float] = []
var _home_sprite: Sprite2D
var _hud_layer: CanvasLayer
var _progress_label: Label
var _message_label: Label
var _owl_message: Label
var _owl_icon: TextureRect
var _idle_time: float = 0.0
var _time: float = 0.0
var _arrival_started: bool = false
var _hint_visible: bool = false


func _ready() -> void:
	_configure_stage()
	_build_forest_art()
	_build_parallax_decoration()
	_build_bounds()
	_build_lanterns()
	_build_friends()
	_build_home()
	_build_owl()
	_build_hud()
	player.position = player_start
	player.connect("light_requested", _on_light_requested)
	camera.make_current()
	camera.enabled = true
	camera.process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(world_size.x)
	camera.limit_bottom = int(world_size.y)
	camera.global_position = player_start
	_update_hud()
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	_idle_time += delta
	var direction: Vector2 = player.get("velocity")
	var lead := direction.normalized() * 48.0 if direction.length() > 4.0 else Vector2.ZERO
	camera.global_position = player.global_position + lead
	player.global_position.x = clampf(player.global_position.x, 25.0, world_size.x - 25.0)
	player.global_position.y = clampf(player.global_position.y, 35.0, world_size.y - 35.0)
	if _home_sprite:
		_home_sprite.position.y = home_position.y - 6.0 + sin(_time * 1.8) * 3.0
	if not _arrival_started and _lanterns.size() > 0 and GameFlow.lanterns_lit == _lanterns.size():
		_message_label.text = "All the mushrooms are glowing. Follow the little path home."
		_hint_visible = true
		_set_owl_message("Home is just down the winding path. Take your time.")
		_update_hud()
	if not _arrival_started and _idle_time >= NARRATIVE_HINT_DELAY and GameFlow.lanterns_lit < _lanterns.size():
		_show_gentle_hint()
	if not _arrival_started and GameFlow.lanterns_lit == _lanterns.size():
		if player.global_position.distance_to(home_position) < 82.0:
			_arrival_started = true
			_message_label.text = "The little cottage glows in the distance..."
			_update_hud()
			await get_tree().create_timer(1.0).timeout
			GameFlow.complete_stage()
	queue_redraw()


func _configure_stage() -> void:
	match GameFlow.current_stage:
		1:
			stage_title = "Mosslight Meadow"
			world_size = Vector2(2300.0, 1500.0)
			player_start = Vector2(145.0, 650.0)
			home_position = Vector2(2110.0, 620.0)
			ground_color = Color("#1c2c3c")
			foliage_color = Color("#26394a")
			path_colors = [Color("#514d5b"), Color("#887d7b"), Color("#b8a18e"), Color("#d2b998", 0.43)]
			route_points = PackedVector2Array([
				Vector2(145.0, 650.0), Vector2(330.0, 580.0), Vector2(510.0, 550.0),
				Vector2(690.0, 580.0), Vector2(850.0, 680.0), Vector2(1030.0, 690.0),
				Vector2(1190.0, 585.0), Vector2(1370.0, 470.0), Vector2(1550.0, 475.0),
				Vector2(1730.0, 560.0), Vector2(1905.0, 660.0), Vector2(2110.0, 620.0)
			])
			lantern_positions = [Vector2(510.0, 550.0), Vector2(1030.0, 690.0), Vector2(1550.0, 475.0)]
			friend_positions = [Vector2(470.0, 480.0), Vector2(970.0, 775.0), Vector2(1600.0, 565.0)]
			log_positions = [Vector2(755.0, 600.0), Vector2(1340.0, 490.0)]
			puddle_positions = [Vector2(340.0, 635.0), Vector2(1820.0, 625.0)]
		2:
			stage_title = "Willowglass Bend"
			world_size = Vector2(3150.0, 1850.0)
			player_start = Vector2(150.0, 930.0)
			home_position = Vector2(2960.0, 940.0)
			ground_color = Color("#1a303d")
			foliage_color = Color("#24414a")
			path_colors = [Color("#485a5a"), Color("#7d9184"), Color("#b3ba99"), Color("#d8d6a8", 0.46)]
			route_points = PackedVector2Array([
				Vector2(150.0, 930.0), Vector2(355.0, 855.0), Vector2(585.0, 760.0),
				Vector2(825.0, 775.0), Vector2(1055.0, 900.0), Vector2(1290.0, 1040.0),
				Vector2(1525.0, 1010.0), Vector2(1750.0, 870.0), Vector2(1955.0, 720.0),
				Vector2(2175.0, 680.0), Vector2(2390.0, 790.0), Vector2(2580.0, 965.0),
				Vector2(2780.0, 1045.0), Vector2(2960.0, 940.0)
			])
			lantern_positions = [
				Vector2(585.0, 760.0), Vector2(1055.0, 900.0), Vector2(1525.0, 1010.0),
				Vector2(1955.0, 720.0), Vector2(2580.0, 965.0)
			]
			friend_positions = [
				Vector2(510.0, 690.0), Vector2(965.0, 1020.0), Vector2(1465.0, 1120.0),
				Vector2(1870.0, 810.0), Vector2(2510.0, 860.0)
			]
			log_positions = [Vector2(750.0, 760.0), Vector2(1660.0, 920.0), Vector2(2315.0, 745.0)]
			puddle_positions = [Vector2(410.0, 905.0), Vector2(1170.0, 1025.0), Vector2(2730.0, 1000.0)]
		3:
			stage_title = "Starfall Hollow"
			world_size = Vector2(4100.0, 2350.0)
			player_start = Vector2(150.0, 1180.0)
			home_position = Vector2(3890.0, 950.0)
			ground_color = Color("#252b43")
			foliage_color = Color("#33364f")
			path_colors = [Color("#514b62"), Color("#827888"), Color("#b09a9c"), Color("#e1c4b1", 0.48)]
			route_points = PackedVector2Array([
				Vector2(150.0, 1180.0), Vector2(360.0, 1080.0), Vector2(540.0, 880.0),
				Vector2(770.0, 770.0), Vector2(1010.0, 815.0), Vector2(1240.0, 980.0),
				Vector2(1480.0, 1140.0), Vector2(1700.0, 1110.0), Vector2(1900.0, 940.0),
				Vector2(2100.0, 760.0), Vector2(2325.0, 690.0), Vector2(2550.0, 810.0),
				Vector2(2760.0, 990.0), Vector2(2990.0, 1140.0), Vector2(3230.0, 1170.0),
				Vector2(3450.0, 1020.0), Vector2(3660.0, 870.0), Vector2(3890.0, 950.0)
			])
			lantern_positions = [
				Vector2(540.0, 880.0), Vector2(1010.0, 815.0), Vector2(1480.0, 1140.0),
				Vector2(2100.0, 760.0), Vector2(2550.0, 810.0), Vector2(2990.0, 1140.0),
				Vector2(3660.0, 870.0)
			]
			friend_positions = [
				Vector2(475.0, 800.0), Vector2(960.0, 920.0), Vector2(1410.0, 1050.0),
				Vector2(2040.0, 850.0), Vector2(2490.0, 920.0), Vector2(2920.0, 1040.0),
				Vector2(3590.0, 790.0)
			]
			log_positions = [
				Vector2(760.0, 780.0), Vector2(1330.0, 1040.0), Vector2(1840.0, 980.0),
				Vector2(2445.0, 770.0), Vector2(3150.0, 1130.0), Vector2(3530.0, 920.0)
			]
			puddle_positions = [
				Vector2(370.0, 1160.0), Vector2(1140.0, 900.0), Vector2(1600.0, 1095.0),
				Vector2(2225.0, 730.0), Vector2(2830.0, 1040.0), Vector2(3750.0, 925.0)
			]
		_:
			stage_title = "Mosslight Meadow"
			world_size = Vector2(2300.0, 1500.0)
			player_start = Vector2(145.0, 650.0)
			home_position = Vector2(2110.0, 620.0)
			route_points = PackedVector2Array([player_start, home_position])


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, world_size), ground_color)
	var camera_position := camera.global_position if is_instance_valid(camera) else player_start
	var far_offset := camera_position * 0.79
	var near_offset := camera_position * 0.52
	for i in _stars.size():
		var star_position: Vector2 = _stars[i]
		draw_circle(star_position + far_offset, 1.0 if i % 4 else 1.6, Color("#dbe3d7", 0.38))
	for i in _ambient_fireflies.size():
		var phase := _time * 0.7 + float(i) * 1.71
		var drift := Vector2(sin(phase) * 14.0, cos(phase * 0.73) * 9.0)
		var mote := _ambient_fireflies[i] + drift + camera_position * 0.12
		draw_circle(mote, 9.0, Color("#fff0b0", 0.055))
		draw_circle(mote, 4.0, Color("#fff0b0", 0.13))
		draw_circle(mote, 1.8, Color("#fff4c9", 0.9))
	var moon_position := camera_position * 0.93 + Vector2(330.0, -180.0)
	draw_circle(moon_position, 83.0, Color("#f5dfb2", 0.075))
	draw_circle(moon_position, 56.0, Color("#f6e5c4"))
	draw_circle(moon_position + Vector2(13.0, -7.0), 5.0, Color("#e8d3b1"))
	draw_circle(moon_position + Vector2(-17.0, 15.0), 3.0, Color("#e8d3b1"))

	for i in _ridge_positions.size():
		var ridge_position: Vector2 = _ridge_positions[i] + camera_position * 0.68
		var ridge_height: float = _ridge_heights[i]
		draw_colored_polygon(
			PackedVector2Array([
				Vector2(ridge_position.x - 70.0, ridge_position.y + 220.0),
				Vector2(ridge_position.x, ridge_position.y - ridge_height),
				Vector2(ridge_position.x + 70.0, ridge_position.y + 220.0)
			]),
			Color("#203243", 0.66)
		)

	for i in _tree_positions.size():
		var tree_pos: Vector2 = _tree_positions[i]
		var tree_size: float = _tree_sizes[i]
		var tree_color: Color = _tree_colors[i]
		var parallax_pos := tree_pos + (far_offset if i % 2 == 0 else near_offset)
		var trunk_color := Color("#172838", 0.65)
		draw_rect(Rect2(parallax_pos.x - tree_size * 0.08, parallax_pos.y, tree_size * 0.16, tree_size * 0.95), trunk_color)
		draw_circle(parallax_pos, tree_size * 0.56, tree_color)
		draw_circle(parallax_pos + Vector2(-tree_size * 0.28, tree_size * 0.15), tree_size * 0.37, tree_color.lightened(0.025))
		draw_circle(parallax_pos + Vector2(tree_size * 0.27, tree_size * 0.14), tree_size * 0.39, tree_color.darkened(0.025))

	draw_polyline(route_points, path_colors[0], 104.0, true)
	draw_polyline(route_points, path_colors[1], 87.0, true)
	draw_polyline(route_points, path_colors[2], 67.0, true)
	draw_polyline(route_points, path_colors[3], 3.0, true)
	for i in range(1, route_points.size() - 1):
		var stone := route_points[i].lerp(route_points[i + 1], 0.42)
		draw_circle(stone + Vector2(11.0, 19.0), 2.2, Color("#ecceb0", 0.48))
		draw_circle(stone + Vector2(-17.0, -13.0), 1.6, Color("#ead2b6", 0.38))

	for puddle_position in puddle_positions:
		draw_circle(puddle_position, 35.0, Color("#334e61"))
		draw_circle(puddle_position + Vector2(-3.0, -3.0), 29.0, Color("#607d8b", 0.72))
		draw_arc(puddle_position + Vector2(-2.0, -4.0), 17.0, PI * 1.1, PI * 1.8, 24, Color("#c2d4d0", 0.56), 2.0, true)
		draw_circle(puddle_position + Vector2(11.0, 8.0), 2.0, Color("#dfebda", 0.72))

	for log_position in log_positions:
		draw_line(log_position + Vector2(-28.0, 0.0), log_position + Vector2(28.0, 0.0), Color("#574759"), 16.0, true)
		draw_line(log_position + Vector2(-23.0, -3.0), log_position + Vector2(23.0, -3.0), Color("#a97c69"), 7.0, true)
		draw_circle(log_position + Vector2(-28.0, 0.0), 8.0, Color("#8a6e68"))
		draw_circle(log_position + Vector2(28.0, 0.0), 8.0, Color("#765f60"))
		draw_circle(log_position + Vector2(-28.0, 0.0), 3.0, Color("#c59a79"))

	for i in 30:
		var tuft_x := fposmod(float(i) * 127.0 + 31.0, world_size.x)
		var tuft_y := fposmod(float(i) * 91.0 + 73.0, world_size.y)
		if not _is_near_route(Vector2(tuft_x, tuft_y), 105.0):
			draw_line(Vector2(tuft_x, tuft_y), Vector2(tuft_x - 2.0, tuft_y - 7.0), Color("#829385", 0.4), 1.5, true)
			draw_line(Vector2(tuft_x, tuft_y), Vector2(tuft_x + 3.0, tuft_y - 5.0), Color("#a1a48e", 0.35), 1.2, true)


func _build_forest_art() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 60831 + GameFlow.current_stage * 191
	var decoration_count := int(world_size.x / 25.0)
	for i in decoration_count:
		var candidate := Vector2(
			random.randf_range(42.0, world_size.x - 42.0),
			random.randf_range(55.0, world_size.y - 38.0)
		)
		if _is_near_route(candidate, 150.0) or candidate.distance_to(player_start) < 150.0:
			continue
		_tree_positions.append(candidate)
		_tree_sizes.append(random.randf_range(45.0, 91.0))
		var shade := random.randf_range(-0.035, 0.07)
		_tree_colors.append(foliage_color.lightened(shade))
	for i in 58:
		_stars.append(Vector2(random.randf_range(0.0, world_size.x), random.randf_range(0.0, world_size.y)))
	for lantern_position in lantern_positions:
		_ambient_fireflies.append(lantern_position + Vector2(-85.0, -72.0))
		_ambient_fireflies.append(lantern_position + Vector2(96.0, 65.0))


func _build_parallax_decoration() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 1890 + GameFlow.current_stage * 21
	var ridge_count := int(world_size.x / 110.0) + 1
	for i in ridge_count:
		var x := float(i) * 110.0 - 100.0
		var y := 260.0 + sin(float(i) * 0.71) * 55.0
		_ridge_positions.append(Vector2(x, y))
		_ridge_heights.append(random.randf_range(105.0, 160.0))


func _build_bounds() -> void:
	var body := StaticBody2D.new()
	body.name = "SoftWorldBounds"
	body.collision_layer = 1
	body.collision_mask = 0
	add_child(body)
	_add_boundary(body, Vector2(world_size.x * 0.5, -24.0), Vector2(world_size.x, 48.0))
	_add_boundary(body, Vector2(world_size.x * 0.5, world_size.y + 24.0), Vector2(world_size.x, 48.0))
	_add_boundary(body, Vector2(-24.0, world_size.y * 0.5), Vector2(48.0, world_size.y))
	_add_boundary(body, Vector2(world_size.x + 24.0, world_size.y * 0.5), Vector2(48.0, world_size.y))


func _add_boundary(parent: StaticBody2D, at: Vector2, dimensions: Vector2) -> void:
	var shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = dimensions
	shape.shape = rectangle
	shape.position = at
	parent.add_child(shape)


func _build_lanterns() -> void:
	for index in lantern_positions.size():
		var lantern := LANTERN_SCENE.instantiate() as Node2D
		lantern.position = lantern_positions[index]
		lantern.connect("lit", _on_lantern_lit.bind(lantern))
		add_child(lantern)
		_lanterns.append(lantern)


func _build_friends() -> void:
	for friend_position in friend_positions:
		var friend := FRIEND_SCENE.instantiate() as Node2D
		friend.position = friend_position
		add_child(friend)
		_friends.append(friend)


func _build_home() -> void:
	_home_sprite = Sprite2D.new()
	_home_sprite.name = "FoxHome"
	_home_sprite.texture = HOME_TEXTURE
	_home_sprite.position = home_position
	_home_sprite.scale = Vector2(0.78, 0.78)
	add_child(_home_sprite)


func _build_owl() -> void:
	var owl := Sprite2D.new()
	owl.name = "OwlGuide"
	owl.texture = OWL_TEXTURE
	owl.position = route_points[0] + Vector2(70.0, -130.0)
	owl.scale = Vector2(0.38, 0.38)
	add_child(owl)


func _build_hud() -> void:
	_hud_layer = CanvasLayer.new()
	_hud_layer.name = "HUD"
	add_child(_hud_layer)

	var top_bar := PanelContainer.new()
	top_bar.position = Vector2(22.0, 20.0)
	top_bar.custom_minimum_size = Vector2(280.0, 74.0)
	top_bar.add_theme_stylebox_override("panel", _panel_style(Color("#172638", 0.82), 15))
	_hud_layer.add_child(top_bar)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 4)
	top_bar.add_child(stack)

	var title := Label.new()
	title.text = "Stage %d  ·  %s" % [GameFlow.current_stage, stage_title]
	title.add_theme_font_size_override("font_size", 17)
	title.add_theme_color_override("font_color", Color("#f3d59f"))
	stack.add_child(title)
	_progress_label = Label.new()
	_progress_label.add_theme_font_size_override("font_size", 13)
	_progress_label.add_theme_color_override("font_color", Color("#dce3d8"))
	stack.add_child(_progress_label)

	var guide_panel := PanelContainer.new()
	guide_panel.anchor_left = 1.0
	guide_panel.anchor_right = 1.0
	guide_panel.offset_left = -364.0
	guide_panel.offset_top = 20.0
	guide_panel.offset_right = -22.0
	guide_panel.offset_bottom = 116.0
	guide_panel.add_theme_stylebox_override("panel", _panel_style(Color("#172638", 0.78), 15))
	_hud_layer.add_child(guide_panel)
	var guide_row := HBoxContainer.new()
	guide_row.add_theme_constant_override("separation", 10)
	guide_panel.add_child(guide_row)
	_owl_icon = TextureRect.new()
	_owl_icon.texture = OWL_TEXTURE
	_owl_icon.custom_minimum_size = Vector2(58.0, 58.0)
	_owl_icon.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	_owl_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	guide_row.add_child(_owl_icon)
	var guide_stack := VBoxContainer.new()
	guide_row.add_child(guide_stack)
	var guide_title := Label.new()
	guide_title.text = "OWL'S LITTLE NOTE"
	guide_title.add_theme_font_size_override("font_size", 11)
	guide_title.add_theme_color_override("font_color", Color("#f3d59f"))
	guide_stack.add_child(guide_title)
	_owl_message = Label.new()
	_owl_message.text = "The glowing mushrooms lead all the way home."
	_owl_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_owl_message.custom_minimum_size = Vector2(228.0, 44.0)
	_owl_message.add_theme_font_size_override("font_size", 12)
	_owl_message.add_theme_color_override("font_color", Color("#e1e4dc"))
	guide_stack.add_child(_owl_message)

	var bottom_bar := PanelContainer.new()
	bottom_bar.anchor_left = 0.5
	bottom_bar.anchor_right = 0.5
	bottom_bar.anchor_top = 1.0
	bottom_bar.anchor_bottom = 1.0
	bottom_bar.offset_left = -267.0
	bottom_bar.offset_top = -50.0
	bottom_bar.offset_right = 267.0
	bottom_bar.offset_bottom = -18.0
	bottom_bar.add_theme_stylebox_override("panel", _panel_style(Color("#172638", 0.72), 13))
	_hud_layer.add_child(bottom_bar)
	_message_label = Label.new()
	_message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message_label.add_theme_font_size_override("font_size", 13)
	_message_label.add_theme_color_override("font_color", Color("#e9e1d0"))
	bottom_bar.add_child(_message_label)


func _on_light_requested() -> void:
	var nearest: Node2D
	var nearest_distance := LIGHT_RADIUS
	for lantern in _lanterns:
		if lantern.get("is_lit"):
			continue
		var distance := player.global_position.distance_to(lantern.global_position)
		if distance < nearest_distance:
			nearest = lantern
			nearest_distance = distance
	if nearest == null:
		_message_label.text = "Come a little closer to a mushroom, then press SPACE."
		return
	_idle_time = 0.0
	nearest.call("light", GameFlow.lanterns_lit + 1)
	GameFlow.record_lantern_lit()
	player.call("add_firefly", GameFlow.lanterns_lit)
	chime.pitch_scale = 0.92 + float(GameFlow.total_lanterns_lit - 1) * 0.04
	chime.stream = _make_chime()
	chime.play()
	for friend in _friends:
		if friend.global_position.distance_to(nearest.global_position) < 475.0:
			friend.call("drift_toward_light", nearest.global_position)
	_update_hud()
	_message_label.text = "A tiny firefly has joined your lantern-lit walk."
	_set_owl_message("One more warm light, and one more little friend.")


func _on_lantern_lit(_lantern: Node2D) -> void:
	_idle_time = 0.0
	queue_redraw()


func _show_gentle_hint() -> void:
	_hint_visible = true
	var next_lantern: Node2D
	var nearest_distance := INF
	for lantern in _lanterns:
		if lantern.get("is_lit"):
			continue
		var distance := player.global_position.distance_to(lantern.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			next_lantern = lantern
	if next_lantern:
		var direction := next_lantern.global_position - player.global_position
		var compass := "east" if absf(direction.x) > absf(direction.y) and direction.x > 0.0 else "west" if absf(direction.x) > absf(direction.y) else "south" if direction.y > 0.0 else "north"
		_set_owl_message("A sleepy mushroom lantern is waiting to the %s. Follow the soft path." % compass)
		_message_label.text = "Tip: the pale winding path leads from glow to glow."


func _set_owl_message(text: String) -> void:
	if is_instance_valid(_owl_message):
		_owl_message.text = text


func _update_hud() -> void:
	if is_instance_valid(_progress_label):
		_progress_label.text = "Lanterns: %d / %d     Fireflies: %d" % [GameFlow.lanterns_lit, _lanterns.size(), GameFlow.total_lanterns_lit]
	if is_instance_valid(_message_label) and not _hint_visible:
		_message_label.text = "WASD / arrows to wander     •     SHIFT / J to hop     •     SPACE to light"


func _make_chime() -> AudioStreamWAV:
	var sample_rate := 44100
	var duration := 0.48
	var sample_count := int(sample_rate * duration)
	var bytes := PackedByteArray()
	bytes.resize(sample_count * 2)
	var frequency := 660.0
	# A short decaying tone keeps the chime self-contained and raises with each light.
	for i in sample_count:
		var time := float(i) / float(sample_rate)
		var envelope := exp(-time * 5.8) * minf(time * 30.0, 1.0)
		var fundamental := sin(TAU * frequency * time)
		var overtone := sin(TAU * frequency * 2.01 * time) * 0.24
		var sample := int((fundamental + overtone) * envelope * 9200.0)
		bytes.encode_s16(i * 2, sample)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.data = bytes
	return stream


func _panel_style(color: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	style.content_margin_left = 12.0
	style.content_margin_right = 12.0
	style.content_margin_top = 8.0
	style.content_margin_bottom = 8.0
	return style


func _is_near_route(point: Vector2, margin: float) -> bool:
	for index in range(route_points.size() - 1):
		var start := route_points[index]
		var segment := route_points[index + 1] - start
		var length_squared := segment.length_squared()
		var amount := clampf((point - start).dot(segment) / length_squared, 0.0, 1.0)
		if point.distance_to(start + segment * amount) < margin:
			return true
	return false
