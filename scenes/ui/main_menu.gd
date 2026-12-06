extends CanvasLayer

@onready var button_join: Button = %ButtonJoin
@onready var button_quit: Button = %ButtonQuit

const WORLD_1 = preload("res://scenes/environment/world_forest.tscn")
const PLAYER = preload("res://scenes/player/Player.tscn")


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	button_join.pressed.connect(on_join)
	button_quit.pressed.connect(func(): get_tree().quit())
	
	if OS.has_feature('server'):
		Network.start_server()
		add_world()
		hide()
	
func on_join():
	Network.join_server()
	add_world()
	hide() #get rid of the menu visibility after


func add_world():
	var new_world = WORLD_1.instantiate()
	get_tree().current_scene.add_child.call_deferred(new_world)
