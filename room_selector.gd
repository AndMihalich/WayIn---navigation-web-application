extends Node3D

@onready var left_vbox = $UI/LeftMenu/ScrollContainer/VBoxContainer
@onready var right_vbox = $UI/RightMenu/ScrollContainer/VBoxContainer
@onready var building_model = $building_map # Ensure this name matches your GLB node

var rooms = ["Ulaz", "Glavni hol", "Soba 101", "Kancelarija", "Soba 102", "Biblioteka", "Toalet", "Ostava"]

var left_buttons = {}
var right_buttons = {}
var meshes = {}

var selected_left = ""
var selected_right = ""

var color_purple = Color(0.6, 0.2, 0.8, 0.8) 
var color_orange = Color(1.0, 0.5, 0.0, 0.8)
var color_transparent = Color(1.0, 1.0, 1.0, 0.0) # 100% transparent

func _ready():
    for room in rooms:
        var mesh_instance = building_model.find_child(room, true, false)
        if mesh_instance:
            meshes[room] = mesh_instance
            setup_mesh_material(room)
        else:
            print("Warning: Could not find model named ", room)

        var btn_l = Button.new()
        btn_l.text = room
        btn_l.custom_minimum_size = Vector2(0, 40) # Make buttons taller for easy clicking
        btn_l.pressed.connect(_on_left_button_pressed.bind(room))
        left_vbox.add_child(btn_l)
        left_buttons[room] = btn_l

        var btn_r = Button.new()
        btn_r.text = room
        btn_r.custom_minimum_size = Vector2(0, 40)
        btn_r.pressed.connect(_on_right_button_pressed.bind(room))
        right_vbox.add_child(btn_r)
        right_buttons[room] = btn_r

func setup_mesh_material(room_name: String):
    var mat = StandardMaterial3D.new()
    mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    mat.albedo_color = color_transparent
    meshes[room_name].set_surface_override_material(0, mat)


func _on_left_button_pressed(room_name: String):
    if room_name == selected_left or room_name == selected_right:
        return 

    if selected_left != "":
        reset_location(selected_left)

    selected_left = room_name
    apply_highlight(room_name, color_purple)

func _on_right_button_pressed(room_name: String):
    if room_name == selected_left or room_name == selected_right:
        return

    if selected_right != "":
        reset_location(selected_right)

    selected_right = room_name
    apply_highlight(room_name, color_orange)


func apply_highlight(room_name: String, color: Color):
    var mat = meshes[room_name].get_surface_override_material(0)
    mat.albedo_color = color
    
    set_button_color(left_buttons[room_name], color)
    set_button_color(right_buttons[room_name], color)

func reset_location(room_name: String):
    var mat = meshes[room_name].get_surface_override_material(0)
    mat.albedo_color = color_transparent
    
    reset_button_color(left_buttons[room_name])
    reset_button_color(right_buttons[room_name])


func set_button_color(btn: Button, color: Color):
    var style = StyleBoxFlat.new()
    style.bg_color = color
    btn.add_theme_stylebox_override("normal", style)
    btn.add_theme_stylebox_override("hover", style)
    btn.add_theme_stylebox_override("pressed", style)

func reset_button_color(btn: Button):
    btn.remove_theme_stylebox_override("normal")
    btn.remove_theme_stylebox_override("hover")
    btn.remove_theme_stylebox_override("pressed")