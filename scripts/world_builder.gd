extends RefCounted
class_name WorldBuilder

# Stylised, low-poly Ghana-inspired town. All geometry is generated locally:
# no paid assets, downloads, or network connection are required at runtime.
static func build(parent: Node3D) -> void:
    _build_lighting(parent)
    _build_ground(parent)
    _build_road(parent)
    _build_town(parent)
    _build_greenery(parent)
    _build_street_furniture(parent)
    _build_parked_vehicles(parent)
    _build_town_people(parent)
    _build_player(parent)

static func _build_lighting(parent: Node3D) -> void:
    var env_node := WorldEnvironment.new()
    var env := Environment.new()
    var sky := Sky.new()
    var sky_material := ProceduralSkyMaterial.new()
    sky_material.sky_top_color = Color("#2676b7")
    sky_material.sky_horizon_color = Color("#b9e5f2")
    sky_material.ground_bottom_color = Color("#526b55")
    sky_material.ground_horizon_color = Color("#c8d9b9")
    sky_material.sun_angle_max = 18.0
    sky.sky_material = sky_material
    env.background_mode = Environment.BG_SKY
    env.sky = sky
    env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
    env.ambient_light_energy = 0.8
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.fog_enabled = true
    env.fog_light_color = Color("#b8d9e5")
    env.fog_density = 0.0018
    env_node.environment = env
    parent.add_child(env_node)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -28, 0)
    sun.light_color = Color("#fff1d4")
    sun.light_energy = 1.25
    sun.shadow_enabled = true
    sun.directional_shadow_max_distance = 65.0
    parent.add_child(sun)

static func _mat(hex_color: String, roughness := 0.82) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(hex_color)
    material.roughness = roughness
    return material

static func _box(parent: Node3D, pos: Vector3, dimensions: Vector3, tint: String, rotation := Vector3.ZERO) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = dimensions
    node.mesh = mesh
    node.position = pos
    node.rotation_degrees = rotation
    node.material_override = _mat(tint)
    parent.add_child(node)
    return node

static func _sphere(parent: Node3D, pos: Vector3, radius: float, tint: String) -> void:
    var node := MeshInstance3D.new()
    var mesh := SphereMesh.new()
    mesh.radius = radius
    mesh.height = radius * 2.0
    node.mesh = mesh
    node.position = pos
    node.material_override = _mat(tint)
    parent.add_child(node)

static func _build_ground(parent: Node3D) -> void:
    _box(parent, Vector3(0, -0.45, -12), Vector3(150, 0.8, 150), "#78a95c")
    # Distant soft green hills give the skyline depth.
    for i in range(9):
        var x := -65.0 + float(i) * 16.0
        _sphere(parent, Vector3(x, 2.0, -65.0 - float(i % 3) * 4.0), 13.0 + float(i % 3) * 2.0, ["#659b61", "#76a86a", "#88b779"][i % 3])

static func _build_road(parent: Node3D) -> void:
    _box(parent, Vector3(0, -0.015, -12), Vector3(12.5, 0.12, 150), "#424c55")
    _box(parent, Vector3(-6.9, 0.08, -12), Vector3(1.15, 0.24, 150), "#d6c8a4")
    _box(parent, Vector3(6.9, 0.08, -12), Vector3(1.15, 0.24, 150), "#d6c8a4")
    for z in range(-82, 58, 9):
        _box(parent, Vector3(0, 0.065, float(z)), Vector3(0.18, 0.035, 4.2), "#f7e5a1")
    for side in [-1.0, 1.0]:
        _box(parent, Vector3(side * 8.2, 0.08, -12), Vector3(1.8, 0.22, 150), "#d9c9a6")

static func _build_town(parent: Node3D) -> void:
    var wall_colors := ["#f0bd79", "#e8a77f", "#f0d5a0", "#d9b4a0", "#c8d9bd", "#e5c4a8"]
    var roof_colors := ["#9c5140", "#a85c43", "#6f7882", "#b16a49"]
    for i in range(14):
        var side := -1.0 if i % 2 == 0 else 1.0
        var row := int(i / 2)
        var x := side * (15.0 + float(row % 2) * 4.0)
        var z := 18.0 - float(row) * 19.0
        var width := 8.0 + float(i % 3)
        var depth := 8.0 + float((i + 1) % 3)
        var height := 5.5 + float(i % 3) * 1.2
        _make_building(parent, Vector3(x, 0, z), Vector3(width, height, depth), wall_colors[i % wall_colors.size()], roof_colors[i % roof_colors.size()], i)

static func _make_building(parent: Node3D, origin: Vector3, size: Vector3, wall: String, roof: String, index: int) -> void:
    var x := origin.x
    var z := origin.z
    var w := size.x
    var h := size.y
    var d := size.z
    _box(parent, Vector3(x, h / 2.0, z), Vector3(w, h, d), wall)
    # Contrasting flat roof and a raised parapet make the silhouette readable.
    _box(parent, Vector3(x, h + 0.16, z), Vector3(w + 0.45, 0.32, d + 0.45), roof)
    _box(parent, Vector3(x, h + 0.42, z - d * 0.42), Vector3(w + 0.25, 0.22, 0.28), "#f3d7a2")
    var front_z := z + d / 2.0 + 0.075
    # Ground-floor shopfront, door, and sign board.
    _box(parent, Vector3(x, 1.45, front_z), Vector3(1.45, 2.7, 0.16), "#654b3a")
    _box(parent, Vector3(x - 1.65, 1.8, front_z + 0.015), Vector3(1.55, 1.85, 0.18), "#7bc6d5")
    _box(parent, Vector3(x + 1.65, 1.8, front_z + 0.015), Vector3(1.55, 1.85, 0.18), "#7bc6d5")
    _box(parent, Vector3(x, 3.35, front_z + 0.12), Vector3(w * 0.72, 0.52, 0.22), ["#315c75", "#80523d", "#3c765f"][index % 3])
    var sign := Label3D.new()
    sign.text = ["MARKET", "BOOKS", "FAMILY HOME", "BAKERY", "CLINIC", "WORKSHOP"][index % 6]
    sign.font_size = 30
    sign.pixel_size = 0.012
    sign.position = Vector3(x, 3.27, front_z + 0.26)
    sign.modulate = Color.WHITE
    parent.add_child(sign)
    # Upper windows and simple projecting sunshades.
    for column in range(2):
        var wx := x + (float(column) - 0.5) * (w * 0.48)
        _box(parent, Vector3(wx, h * 0.68, front_z), Vector3(1.55, 1.25, 0.16), "#73b9cb")
        _box(parent, Vector3(wx, h * 0.68 + 0.7, front_z + 0.12), Vector3(1.9, 0.16, 0.5), "#f2d19a")

static func _build_greenery(parent: Node3D) -> void:
    for i in range(30):
        var x := -42.0 + float((i * 17) % 84)
        var z := 10.0 + float((i * 11) % 58)
        if absf(x) < 10.0:
            continue
        _tree(parent, Vector3(x, 0, z), i)

static func _tree(parent: Node3D, pos: Vector3, index: int) -> void:
    _box(parent, pos + Vector3(0, 1.35, 0), Vector3(0.48, 2.7, 0.48), "#765039")
    var greens := ["#3f874e", "#4e9955", "#69a95b", "#397b48"]
    _sphere(parent, pos + Vector3(0, 3.35, 0), 1.55, greens[index % greens.size()])
    _sphere(parent, pos + Vector3(0.9, 3.0, 0.1), 0.95, greens[(index + 1) % greens.size()])
    _sphere(parent, pos + Vector3(-0.85, 3.0, -0.1), 0.95, greens[(index + 2) % greens.size()])

static func _build_street_furniture(parent: Node3D) -> void:
    for z in range(24, -72, -16):
        _box(parent, Vector3(-8.8, 2.25, float(z)), Vector3(0.18, 4.5, 0.18), "#58616a")
        _box(parent, Vector3(-8.8, 4.55, float(z)), Vector3(1.3, 0.16, 0.55), "#e7dfbd")
        _sphere(parent, Vector3(-8.8, 4.35, float(z)), 0.22, "#fff0b2")
    # Small colourful market stalls near the player spawn.
    for i in range(3):
        var x := 11.5 + float(i) * 4.2
        _box(parent, Vector3(x, 1.15, 5.0), Vector3(3.4, 2.3, 2.5), ["#d88d55", "#6d9c78", "#d8b45e"][i])
        _box(parent, Vector3(x, 2.55, 5.0), Vector3(3.8, 0.28, 2.9), ["#d95e4f", "#4d88ad", "#e4c56a"][i])

static func _build_player(parent: Node3D) -> void:
    var player := CharacterBody3D.new()
    player.name = "ExplorerAvatar"
    player.set_script(load("res://scripts/player_controller.gd"))

    # A friendly, stylised low-poly adventurer assembled from lightweight meshes.
    # These locally generated parts keep the APK fully offline and asset-free.
    _avatar_capsule(player, Vector3(0, 1.02, 0), 0.38, 0.82, "#b9784d")
    _avatar_sphere(player, Vector3(0, 1.86, 0), 0.39, "#8d563d")
    _avatar_sphere(player, Vector3(0, 2.08, 0.02), 0.37, "#b9784d")
    _avatar_sphere(player, Vector3(0, 2.28, 0.015), 0.37, "#292b35")
    _avatar_sphere(player, Vector3(-0.13, 2.10, 0.34), 0.045, "#24252a")
    _avatar_sphere(player, Vector3(0.13, 2.10, 0.34), 0.045, "#24252a")
    _avatar_sphere(player, Vector3(-0.13, 2.11, 0.38), 0.018, "#ffffff")
    _avatar_sphere(player, Vector3(0.13, 2.11, 0.38), 0.018, "#ffffff")

    _avatar_capsule(player, Vector3(-0.48, 1.05, 0), 0.14, 0.68, "#b9784d")
    _avatar_capsule(player, Vector3(0.48, 1.05, 0), 0.14, 0.68, "#b9784d")
    _avatar_capsule(player, Vector3(-0.20, 0.30, 0), 0.17, 0.62, "#344b78")
    _avatar_capsule(player, Vector3(0.20, 0.30, 0), 0.17, 0.62, "#344b78")
    _box(player, Vector3(-0.20, 0.09, 0.10), Vector3(0.34, 0.18, 0.52), "#493b34")
    _box(player, Vector3(0.20, 0.09, 0.10), Vector3(0.34, 0.18, 0.52), "#493b34")
    _box(player, Vector3(0, 1.12, -0.31), Vector3(0.58, 0.72, 0.28), "#d18a43")
    _box(player, Vector3(0, 1.48, 0.02), Vector3(0.76, 0.62, 0.46), "#287f91")

    var avatar_collision := CollisionShape3D.new()
    var avatar_shape := CapsuleShape3D.new()
    avatar_shape.radius = 0.42
    avatar_shape.height = 2.1
    avatar_collision.shape = avatar_shape
    avatar_collision.position.y = 1.05
    player.add_child(avatar_collision)

    var camera := Camera3D.new()
    camera.position = Vector3(0, 7.0, 12.5)
    camera.rotation_degrees = Vector3(-25, 0, 0)
    camera.current = true
    camera.fov = 68.0
    player.add_child(camera)
    player.position = Vector3(0, 0, 11)
    parent.add_child(player)

static func _avatar_capsule(parent: Node3D, pos: Vector3, radius: float, height: float, tint: String) -> void:
    var node := MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = radius
    mesh.height = height
    node.mesh = mesh
    node.position = pos
    node.material_override = _mat(tint)
    parent.add_child(node)

static func _avatar_sphere(parent: Node3D, pos: Vector3, radius: float, tint: String) -> void:
    var node := MeshInstance3D.new()
    var mesh := SphereMesh.new()
    mesh.radius = radius
    mesh.height = radius * 2.0
    node.mesh = mesh
    node.position = pos
    node.material_override = _mat(tint)
    parent.add_child(node)


static func _build_parked_vehicles(parent: Node3D) -> void:
    _make_car(parent, Vector3(-3.2, 0.12, -9.0), "#287eb5", 0.0)
    _make_car(parent, Vector3(3.1, 0.12, -35.0), "#d8a43d", 180.0)
    _make_car(parent, Vector3(-3.2, 0.12, -61.0), "#b94f45", 0.0)

static func _make_car(parent: Node3D, pos: Vector3, tint: String, turn: float) -> void:
    var car := Node3D.new()
    car.position = pos
    car.rotation_degrees.y = turn
    parent.add_child(car)
    _box(car, Vector3(0, 0.62, 0), Vector3(2.0, 0.82, 3.8), tint)
    _box(car, Vector3(0, 1.18, -0.12), Vector3(1.62, 0.62, 1.9), "#8fc4d2")
    _box(car, Vector3(0, 0.24, 1.94), Vector3(1.72, 0.22, 0.12), "#f5e5b0")
    _box(car, Vector3(0, 0.24, -1.94), Vector3(1.72, 0.22, 0.12), "#c94d43")
    for side in [-1.0, 1.0]:
        for axle in [-1.18, 1.18]:
            var wheel := MeshInstance3D.new()
            var wheel_mesh := CylinderMesh.new()
            wheel_mesh.top_radius = 0.36
            wheel_mesh.bottom_radius = 0.36
            wheel_mesh.height = 0.20
            wheel.mesh = wheel_mesh
            wheel.position = Vector3(side * 1.02, 0.38, axle)
            wheel.rotation_degrees.z = 90.0
            wheel.material_override = _mat("#25282c")
            car.add_child(wheel)

static func _build_town_people(parent: Node3D) -> void:
    var outfits := ["#b94e43", "#3d7894", "#d49b36", "#4c875c", "#855b9a"]
    for i in range(7):
        var x := -7.2 if i % 2 == 0 else 7.2
        var z := 18.0 - float(i) * 11.5
        _make_pedestrian(parent, Vector3(x, 0, z), outfits[i % outfits.size()], i)

static func _make_pedestrian(parent: Node3D, pos: Vector3, shirt_color: String, index: int) -> void:
    var person := Node3D.new()
    person.position = pos
    person.rotation_degrees.y = 155.0 if index % 2 == 0 else 205.0
    parent.add_child(person)
    _avatar_capsule(person, Vector3(0, 0.82, 0), 0.20, 0.82, shirt_color)
    _avatar_sphere(person, Vector3(0, 1.48, 0), 0.19, "#8e5c43" if index % 2 == 0 else "#6e4738")
    _avatar_capsule(person, Vector3(-0.23, 0.82, 0), 0.075, 0.62, "#b9784d")
    _avatar_capsule(person, Vector3(0.23, 0.82, 0), 0.075, 0.62, "#b9784d")
    _avatar_capsule(person, Vector3(-0.10, 0.28, 0), 0.09, 0.52, "#344b78")
    _avatar_capsule(person, Vector3(0.10, 0.28, 0), 0.09, 0.52, "#344b78")
