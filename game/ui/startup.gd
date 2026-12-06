extends Control

const GAME_SCENE := "res://main.tscn"
const TITLE_SAFE_WIDTH := 0.9
const MINIMUM_VISIBLE_SECONDS := 0.55

@onready var _art: TextureRect = $Artwork

func _ready() -> void:
	resized.connect(_fit_artwork)
	_fit_artwork()
	_load_game.call_deferred()

func _fit_artwork() -> void:
	var original := _art.texture.get_size()
	var cover_scale := maxf(size.x / original.x, size.y / original.y)
	var covered := original * cover_scale
	# On tall screens, limit side cropping so the lettering stays inside the frame.
	covered.x = minf(covered.x, size.x / TITLE_SAFE_WIDTH)
	_art.size = covered
	_art.position = Vector2((size.x - covered.x) * 0.5, (size.y - covered.y) * 0.1)

func _load_game() -> void:
	var tree := get_tree()
	var load_error := ResourceLoader.load_threaded_request(GAME_SCENE, "PackedScene")
	await tree.create_timer(MINIMUM_VISIBLE_SECONDS).timeout
	if load_error == OK:
		var status := ResourceLoader.load_threaded_get_status(GAME_SCENE)
		while status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			await tree.process_frame
			status = ResourceLoader.load_threaded_get_status(GAME_SCENE)
		if status == ResourceLoader.THREAD_LOAD_LOADED:
			var game := ResourceLoader.load_threaded_get(GAME_SCENE) as PackedScene
			if game != null and tree.change_scene_to_packed(game) == OK:
				return
	if tree.change_scene_to_file(GAME_SCENE) != OK:
		push_error("Unable to open Roofline Relay.")
