extends Node3D

var status_label: Label
var coins := 0
var current_question := 0
var questions := [
    {"story":"A farmer buys a rectangular plot measuring 12 m by 8 m. What is its area?","answers":["20 m²","40 m²","96 m²","120 m²"],"correct":2,"hint":"Area = length × width."},
    {"story":"You buy 3 notebooks at GH₵8 each. How much do you pay?","answers":["GH₵11","GH₵24","GH₵32","GH₵38"],"correct":1,"hint":"Multiply 3 by 8."},
    {"story":"A builder uses 125 blocks on Monday and 175 on Tuesday. Total?","answers":["200","250","300","325"],"correct":2,"hint":"Add 125 and 175."}
]

func _ready() -> void:
    _make_world()
    _make_interface()
    _show_question()

func _make_world() -> void:
    var world_env := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    world_env.environment = env
    add_child(world_env)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-45, -30, 0)
    add_child(sun)
    var ground := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(70, 70)
    ground.mesh = plane
    var grass := StandardMaterial3D.new()
    grass.albedo_color = Color(0.24, 0.48, 0.25)
    ground.material_override = grass
    add_child(ground)
    var camera := Camera3D.new()
    camera.position = Vector3(0, 12, 22)
    camera.rotation_degrees = Vector3(-25, 0, 0)
    camera.current = true
    add_child(camera)
    for i in range(7):
        var building := MeshInstance3D.new()
        var mesh := BoxMesh.new()
        mesh.size = Vector3(5, 3 + (i % 3), 5)
        building.mesh = mesh
        building.position = Vector3(-18 + i * 6, mesh.size.y / 2.0, -9 - (i % 2) * 7)
        var material := StandardMaterial3D.new()
        material.albedo_color = [Color("#d9a66b"), Color("#e7d8a8"), Color("#c97b55")][i % 3]
        building.material_override = material
        add_child(building)

func _make_interface() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := PanelContainer.new()
    panel.position = Vector2(24, 24)
    panel.custom_minimum_size = Vector2(570, 330)
    layer.add_child(panel)
    var column := VBoxContainer.new()
    panel.add_child(column)
    var heading := Label.new()
    heading.text = "ULTIMATE MATHS ADVENTURE"
    heading.add_theme_font_size_override("font_size", 25)
    column.add_child(heading)
    status_label = Label.new()
    status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    column.add_child(status_label)
    var hint_button := Button.new()
    hint_button.text = "Show hint"
    hint_button.pressed.connect(_show_hint)
    column.add_child(hint_button)
    for i in range(4):
        var answer_button := Button.new()
        answer_button.text = "Choose answer " + str(i + 1)
        answer_button.pressed.connect(_answer.bind(i))
        column.add_child(answer_button)

func _show_question() -> void:
    if current_question >= questions.size():
        status_label.text = "Starter missions complete! Coins earned: " + str(coins)
        return
    var q: Dictionary = questions[current_question]
    status_label.text = "Mission %d\n%s\nCoins: %d" % [current_question + 1, q.story, coins]
    var panel := status_label.get_parent()
    for i in range(4):
        var button := panel.get_child(i + 3) as Button
        button.text = str(q.answers[i])
        button.disabled = false

func _answer(index: int) -> void:
    if current_question >= questions.size():
        return
    var q: Dictionary = questions[current_question]
    if index == int(q.correct):
        coins += 10
        current_question += 1
        _show_question()
    else:
        status_label.text += "\nNot quite. Try again or use the hint."

func _show_hint() -> void:
    if current_question < questions.size():
        status_label.text += "\nHint: " + str(questions[current_question].hint)
