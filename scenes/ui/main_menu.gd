extends CanvasLayer

@onready var button_join: Button = %ButtonJoin
@onready var button_quit: Button = %ButtonQuit

@onready var line_edit_username: LineEdit = $Control/Center/MarginContainer/HBoxContainer/TubeMenu/LineEditUsername
@onready var button_join_tube: Button = %ButtonJoinTube
@onready var button_quit_tube: Button = %ButtonQuitTube
@onready var button_create_tube: Button = $Control/Center/MarginContainer/HBoxContainer/HSeparator/ButtonCreateTube
@onready var line_edit_session: LineEdit = $Control/Center/MarginContainer/HBoxContainer/TubeMenu/LineEditSession

@onready var e_net_menu: VBoxContainer = %eNetMenu
@onready var tube_menu: VBoxContainer = %TubeMenu


const WORLD_1 = preload("res://scenes/environment/world_forest.tscn")
const PLAYER = preload("res://scenes/player/Player.tscn")


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if Network.tube_enabled:
		e_net_menu.hide()
	else:
		tube_menu.hide()
	
	button_join.pressed.connect(on_join)
	button_quit.pressed.connect(func(): get_tree().quit())
	
	line_edit_session.text_changed.connect(update_session)
	line_edit_username.text_changed.connect(update_username)
	button_join_tube.disabled = true
	button_join_tube.pressed.connect(on_join_tube)
	button_quit_tube.pressed.connect(func(): get_tree().quit())
	button_create_tube.pressed.connect(on_create_tube)
	
	Network.tube_client.error_raised.connect(on_error_raised)
	
	
	if OS.has_feature('server'):
		Network.start_server()
		await get_tree().create_timer(0.1).timeout
		add_world()
		hide()
	
func on_join():
	Network.join_server()
	add_world()


func add_world():
	var new_world = WORLD_1.instantiate()
	get_tree().current_scene.add_child(new_world)
	hide() #get rid of the menu visibility after

	
func on_join_tube():
	button_join_tube.disabled = true
	if not multiplayer.connected_to_server.is_connected(add_world):
		multiplayer.connected_to_server.connect(add_world, CONNECT_ONE_SHOT)
	Network.tube_join(line_edit_session.text)

func on_create_tube():
	Network.tube_create()
	add_world()

func update_session(new_text: String):
	button_join_tube.disabled = new_text ==  ""
	var caret_pos: int = line_edit_session.caret_column
	line_edit_session.text = new_text.to_upper()
	line_edit_session.caret_column = caret_pos
func update_username(new_text: String):
	Global.username = new_text
func on_error_raised(_code, _message):
	line_edit_session.text = ''
	button_join_tube.add_theme_color_override('font_disabled_color', Color.DARK_RED)
	button_join_tube.disabled = true
	Network.clean_up_signals()
