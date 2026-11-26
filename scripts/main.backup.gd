extends Node3D

var player: CharacterBody3D
var bot: CharacterBody3D
var camera: Camera3D
var hp := 100
var score := 0
var joystick := Vector2.ZERO
var fire_button: Button
var hp_label: Label
var score_label: Label

func _ready():
    create_world()
    create_player()
    create_bot()
    create_ui()

func make_box(parent, size, pos, color):
    var body = StaticBody3D.new()
    body.position = pos
    parent.add_child(body)
    var mesh = MeshInstance3D.new()
    var shape = BoxMesh.new()
    shape.size = size
    mesh.mesh = shape
    var mat = StandardMaterial3D.new()
    mat.albedo_color = color
    mesh.material_override = mat
    body.add_child(mesh)
    var collision = CollisionShape3D.new()
    var box = BoxShape3D.new()
    box.size = size
    collision.shape = box
    body.add_child(collision)
    return body

func create_world():
    make_box(self, Vector3(30, 1, 30), Vector3(0, -0.5, 0), Color(0.12, 0.14, 0.17))
    make_box(self, Vector3(30, 3, 0.5), Vector3(0, 1, -15), Color(0.25, 0.08, 0.08))
    make_box(self, Vector3(30, 3, 0.5), Vector3(0, 1, 15), Color(0.25, 0.08, 0.08))
    make_box(self, Vector3(0.5, 3, 30), Vector3(-15, 1, 0), Color(0.25, 0.08, 0.08))
    make_box(self, Vector3(0.5, 3, 30), Vector3(15, 1, 0), Color(0.25, 0.08, 0.08))
    var light = DirectionalLight3D.new()
    light.rotation_degrees = Vector3(-55, -35, 0)
    light.light_energy = 1.2
    add_child(light)
    var env = WorldEnvironment.new()
    var e = Environment.new()
    e.background_mode = Environment.BG_SKY
    e.sky = Sky.new()
    e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    e.ambient_light_color = Color(0.55, 0.58, 0.68)
    env.environment = e
    add_child(env)

func create_player():
    player = CharacterBody3D.new()
    player.position = Vector3(0, 1, 5)
    add_child(player)
    add_character_mesh(player, Color(0.08, 0.35, 0.95))
    var pivot = Node3D.new()
    pivot.position = Vector3(0, 1.2, 0)
    player.add_child(pivot)
    camera = Camera3D.new()
    camera.position = Vector3(0, 2.5, 6)
    camera.rotation_degrees = Vector3(-12, 0, 0)
    pivot.add_child(camera)
    camera.current = true

func add_character_mesh(parent, color):
    var collision = CollisionShape3D.new()
    var capsule = CapsuleShape3D.new()
    capsule.radius = 0.45
    capsule.height = 1.8
    collision.shape = capsule
    parent.add_child(collision)
    var mesh = MeshInstance3D.new()
    var cm = CapsuleMesh.new()
    cm.radius = 0.45
    cm.height = 1.8
    mesh.mesh = cm
    var mat = StandardMaterial3D.new()
    mat.albedo_color = color
    mesh.material_override = mat
    parent.add_child(mesh

func create_bot():
    bot = CharacterBody3D.new()
    bot.position = Vector3(0, 1, -6)
    add_child(bot)
    add_character_mesh(bot, Color(0.85, 0.12, 0.08))

func create_ui():
    var layer = CanvasLayer.new()
    add_child(layer)
    hp_label = Label.new()
    hp_label.text = "HP: 100"
    hp_label.position = Vector2(25, 25)
    hp_label.add_theme_font_size_override("font_size", 28)
    layer.add_child(hp_label)
    score_label = Label.new()
    score_label.text = "KILLS: 0"
    score_label.position = Vector2(25, 65)
    score_label.add_theme_font_size_override("font_size", 24)
    layer.add_child(score_label)
    fire_button = Button.new()
    fire_button.text = "FIRE"
    fire_button.position = Vector2(1080, 570)
    fire_button.size = Vector2(150, 100)
    fire_button.add_theme_font_size_override("font_size", 28)
    fire_button.pressed.connect(shoot)
    layer.add_child(fire_button)
    var info = Label.new()
    info.text = "AL-AMIN 1V1  |  TRAINING ARENA"
    info.position = Vector2(420, 20)
    info.add_theme_font_size_override("font_size", 24)
    layer.add_child(info)

func _physics_process(delta):
    if not is_instance_valid(player):
        return
    var direction = Vector3.ZERO
    if Input.is_key_pressed(KEY_W): direction.z -= 1
    if Input.is_key_pressed(KEY_S): direction.z += 1
    if Input.is_key_pressed(KEY_A): direction.x -= 1
    if Input.is_key_pressed(KEY_D): direction.x += 1
    direction = direction.normalized()
    player.velocity.x = direction.x * 5.0
    player.velocity.z = direction.z * 5.0
    player.velocity.y -= 20.0 * delta
    player.move_and_slide()
    if is_instance_valid(bot):
        bot.look_at(Vector3(player.position.x, bot.position.y, player.position.z), Vector3.UP)
        var to_player = player.position - bot.position
        if to_player.length() > 2.5:
            bot.velocity.x = to_player.normalized().x * 1.4
            bot.velocity.z = to_player.normalized().z * 1.4
        else:
            bot.velocity.x = 0
            bot.velocity.z = 0
        bot.velocity.y -= 20.0 * delta
        bot.move_and_slide()

func shoot():
    if not is_instance_valid(bot):
        return
    var from = camera.global_position
    var to = from + -camera.global_transform.basis.z * 100.0
    var query = PhysicsRayQueryParameters3D.create(from, to)
    query.exclude = [player]
    var hit = get_world_3d().direct_space_state.intersect_ray(query)
    if not hit.is_empty() and hit.collider == bot:
        score += 1
        score_label.text = "KILLS: " + str(score)
        bot.queue_free()
        bot = null
        var timer = get_tree().create_timer(1.5)
        timer.timeout.connect(respawn_bot)

func respawn_bot():
    create_bot()
