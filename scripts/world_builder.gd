extends RefCounted
class_name WorldBuilder

static func build(parent: Node3D) -> void:
    var env_node := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.72, 0.78, 0.86)
    env.ambient_light_energy = 0.65
    env_node.environment = env
    parent.add_child(env_node)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -28, 0)
    sun.light_energy = 1.1
    sun.shadow_enabled = true
    parent.add_child(sun)

    _box(parent, Vector3(0, -0.25, 0), Vector3(100, 0.5, 100), Color("#56884c"))
    var floor_body := StaticBody3D.new()
    floor_body.position = Vector3(0, -0.25, 0)
    var floor_collision := CollisionShape3D.new()
    var floor_shape := BoxShape3D.new()
    floor_shape.size = Vector3(100, 0.5, 100)
    floor_collision.shape = floor_shape
    floor_body.add_child(floor_collision)
    parent.add_child(floor_body)
    _box(parent, Vector3(0, 0.02, 0), Vector3(13, 0.08, 100), Color("#45494d"))
    _box(parent, Vector3(0, 0.08, 0), Vector3(0.22, 0.04, 100), Color("#f5d76e"))

    var palette: Array[Color] = [Color("#d98c55"), Color("#e5c58c"), Color("#d5a7a0"), Color("#8eb6a1"), Color("#c8b0d8")]
    for i in range(12):
        var x := -30.0 + float(i % 6) * 12.0
        var z := -18.0 - float(i / 6) * 17.0
        var height := 5.0 + float(i % 4) * 1.8
        _box(parent, Vector3(x, height / 2.0, z), Vector3(7, height, 7), palette[i % palette.size()])
        for floor in range(int(height / 2.0)):
            for side in [-1, 1]:
                _box(parent, Vector3(x + float(side) * 2.05, 1.5 + floor * 2.0, z + 3.56), Vector3(0.9, 0.9, 0.12), Color("#8bd0df"))
        _box(parent, Vector3(x, 0.8, z + 3.58), Vector3(1.2, 1.6, 0.14), Color("#684a36"))

    for i in range(22):
        var x := -34.0 + float((i * 13) % 68)
        var z := 7.0 + float((i * 7) % 38)
        _tree(parent, Vector3(x, 0, z))

    var player := CharacterBody3D.new()
    player.name = "ExplorerAvatar"
    player.set_script(load("res://scripts/player_controller.gd"))
    var body := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.42
    capsule.height = 1.8
    body.mesh = capsule
    var skin := StandardMaterial3D.new()
    skin.albedo_color = Color("#b9784d")
    body.material_override = skin
    body.position.y = 0.9
    player.add_child(body)
    var avatar_collision := CollisionShape3D.new()
    var avatar_shape := CapsuleShape3D.new()
    avatar_shape.radius = 0.42
    avatar_shape.height = 1.8
    avatar_collision.shape = avatar_shape
    avatar_collision.position.y = 0.9
    player.add_child(avatar_collision)
    var camera := Camera3D.new()
    camera.position = Vector3(0, 5.5, 9)
    camera.rotation_degrees = Vector3(-22, 0, 0)
    camera.current = true
    player.add_child(camera)
    player.position = Vector3(0, 0, 5)
    parent.add_child(player)

static func _box(parent: Node3D, pos: Vector3, dimensions: Vector3, tint: Color) -> void:
    var mesh_node := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = dimensions
    mesh_node.mesh = mesh
    mesh_node.position = pos
    var material := StandardMaterial3D.new()
    material.albedo_color = tint
    material.roughness = 0.82
    mesh_node.material_override = material
    parent.add_child(mesh_node)

static func _tree(parent: Node3D, pos: Vector3) -> void:
    _box(parent, pos + Vector3(0, 1.0, 0), Vector3(0.35, 2.0, 0.35), Color("#79533b"))
    var crown := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 1.15
    sphere.height = 2.3
    crown.mesh = sphere
    crown.position = pos + Vector3(0, 2.5, 0)
    var material := StandardMaterial3D.new()
    material.albedo_color = Color("#3e8a50")
    crown.material_override = material
    parent.add_child(crown)
