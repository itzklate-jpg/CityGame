extends Node3D
# Step Zero test scene: proves rendering, touch input, and persistent saves.

const SAVE_PATH := "user://save.json"
const BUILD_STAMP := "step-zero-1"

var cube: MeshInstance3D
var label: Label
var launches: int = 0
var last_touch := "none yet"

func _ready() -> void:
	_load_save()
	launches += 1
	_write_save()
	_build_scene()

func _build_scene() -> void:
	var cam := Camera3D.new()
	cam.position = Vector3(0, 1.5, 4)
	add_child(cam)
	cam.look_at(Vector3.ZERO)

	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-45, 30, 0)
	add_child(light)

	cube = MeshInstance3D.new()
	cube.mesh = BoxMesh.new()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.2, 0.7, 1.0)
	cube.material_override = mat
	add_child(cube)

	var layer := CanvasLayer.new()
	add_child(layer)
	label = Label.new()
	label.position = Vector2(24, 24)
	label.add_theme_font_size_override("font_size", 28)
	layer.add_child(label)

func _process(delta: float) -> void:
	cube.rotate_y(delta)
	cube.rotate_x(delta * 0.5)
	label.text = "Hello iPad!\nBuild: %s\nFPS: %d\nLaunch count (saved): %d\nRenderer: %s\nLast touch: %s\nSave path: %s" % [
		BUILD_STAMP, Engine.get_frames_per_second(), launches,
		RenderingServer.get_video_adapter_name(), last_touch,
		ProjectSettings.globalize_path(SAVE_PATH)
	]

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		last_touch = "tap at %s" % event.position
	elif event is InputEventScreenDrag:
		last_touch = "drag at %s" % event.position

func _load_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
		var data = JSON.parse_string(f.get_as_text())
		if typeof(data) == TYPE_DICTIONARY:
			launches = int(data.get("launches", 0))

func _write_save() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify({"launches": launches}))
