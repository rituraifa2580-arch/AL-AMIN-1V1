extends Node3D

var player: CharacterBody3D
var bot: CharacterBody3D
var camera: Camera3D
var score := 0
var score_label: Label

func _ready():
    create_world()
    create_player()
    create_bot()
    create_ui()

func make_box(size: Vector3, pos: Vector3, color: Color):
    var body = StaticBody3D.new()
    body.position = pos
    add_child(body)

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

func create_world():
    make_box(Vector3(30,1,30), Vector3(0,-0.5,0), Color(0.12,0.14,0.17))
    make_box(Vector3(30,3,0.5), Vector3(0,1,-15), Color.RED)
    make_box(Vector3(30,3,0.5), Vector3(0,1,15), Color.RED)
    make_box(Vector3(0.5,3,30), Vector3(-15,1,0), Color.RED)
    make_box(Vector3(0.5,3,30), Vector3(15,1,0), Color.RED)

    var light = DirectionalLight3D.new()
    light.rotation_degrees = Vector3(-55,-35,0)
    light.light_energy = 1.2
    add_child(light)

func add_character(parent: CharacterBody3D, color: Color):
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
    parent.add_child(mesh)

func create_player():
    player = CharacterBody3D.new()
    player.position = Vector3(0,1,5)
    add_child(player)
    add_character(player, Color(0.08,0.35,0.95))

    camera = Camera3D.new()
    camera.position = Vector3(0,2.5,6)
    camera.rotation_degrees = Vector3(-12,0,0)
    player.add_child(camera)
    camera.current = true

func create_bot():
    bot = CharacterBody3D.new()
    bot.position = Vector3(0,1,-6)
    add_child(bot)
    add_character(bot, Color(0.9,0.1,0.08))

func create_ui():
    var layer = CanvasLayer.new()
    add_child(layer)

    var hp = Label.new()
    hp.text = "HP: 100"
    hp.position = Vector2(25,25)
    layer.add_child(hp)

    score_label = Label.new()
    score_label.text = "KILLS: 0"
    score_label.position = Vector2(25,65)
    layer.add_child(score_label)

    var fire = Button.new()
    fire.text = "FIRE"
    fire.position = Vector2(1080,570)
    fire.size = Vector2(150,100)
    fire.pressed.connect(shoot)
    layer.add_child(fire)

    var title = Label.new()
    title.text = "AL-AMIN 1V1"
    title.position = Vector2(540,20)
    layer.add_child(title)

func _physics_process(delta):
    if not is_instance_valid(player):
        return

    var direction = Vector3.ZERO

    if Input.is_key_pressed(KEY_W):
        direction.z -= 1
    if Input.is_key_pressed(KEY_S):
        direction.z += 1
    if Input.is_key_pressed(KEY_A):
        direction.x -= 1
    if Input.is_key_pressed(KEY_D):
        direction.x += 1

    direction = direction.normalized()
    player.velocity.x = direction.x * 5
    player.velocity.z = direction.z * 5
    player.velocity.y -= 20 * delta
    player.move_and_slide()

    if is_instance_valid(bot):
        var movement = player.position - bot.position
        bot.look_at(Vector3(player.position.x,bot.position.y,player.position.z),Vector3.UP)

        if movement.length() > 2.5:
            bot.velocity.x = movement.normalized().x * 1.4
            bot.velocity.z = movement.normalized().z * 1.4
        else:
            bot.velocity.x = 0
            bot.velocity.z = 0

        bot.velocity.y -= 20 * delta
        bot.move_and_slide()

func shoot():
    if not is_instance_valid(bot):
        return

    var from = camera.global_position
    var to = from + (-camera.global_transform.basis.z * 100)
    var query = PhysicsRayQueryParameters3D.create(from,to)
    query.exclude = [player.get_rid()]

    var hit = get_world_3d().direct_space_state.intersect_ray(query)

    if not hit.is_empty() and hit.collider == bot:
        score += 1
        score_label.text = "KILLS: " + str(score)
        bot.queue_free()
        bot = null
        get_tree().create_timer(2).timeout.connect(respawn_bot)

func respawn_bot():
    create_bot()
