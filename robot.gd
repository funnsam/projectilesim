extends CharacterBody3D

@onready var vx: SpinBox = $"../CanvasLayer/VBoxContainer/GridContainer/vx"
@onready var vy: SpinBox = $"../CanvasLayer/VBoxContainer/GridContainer/vy"
@onready var in_angle: SpinBox = $"../CanvasLayer/VBoxContainer/GridContainer/in_angle"
@onready var message: Label = $"../CanvasLayer/VBoxContainer/message"

@onready var goal: StaticBody3D = $"../goal"
@export var ball_scene: PackedScene;

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
    pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
    pass
    
func _physics_process(delta: float) -> void:
    velocity.x = vx.value
    velocity.z = vy.value
    move_and_slide()

func shoot() -> void:
    var ball_pos: Vector3 = position
    var s: Vector3 = goal.position - ball_pos
    var s2 = Vector2(s.x, s.z)
    var sx = s2.length()
    
    var in_angle = deg_to_rad(in_angle.value)
    var launch_angle = atan(2 * s.y / sx - tan(in_angle))
    var cos_theta = cos(launch_angle)
    var tan_theta = tan(launch_angle)
    
    if sx * tan_theta <= s.y:
        message.text = "no solution"
        return
    
    var v0 = sqrt(
        C.gravity * sx * sx /
        (2 * cos_theta * cos_theta * (sx * tan_theta - s.y))
    )
    var vx = v0 * cos(launch_angle)
    var vy = v0 * sin(launch_angle)
    
    var dir = (Vector2(goal.position.x, goal.position.z) - Vector2(position.x, position.z)).normalized()
    var vr = Vector2(velocity.x, velocity.z)
    var v1 = dir * vx - vr
    var vout = Vector3(v1.x, vy, v1.y)
    
    var shooter_dir = atan2(v1.y, v1.x)
    var shooter_hood = atan(vy / v1.length())
    var shooter_vel = vout.length()
    message.text = "dir  = %.02fdeg\nhood = %.02fdeg\nvel  = %.02fms-1" % [
        rad_to_deg(shooter_dir), rad_to_deg(shooter_hood), shooter_vel
    ]
    
    var ball = ball_scene.instantiate()
    ball.initialize(ball_pos, vout + velocity)
    get_parent().add_child(ball)

func _on_gorund_input_event(camera: Node, event: InputEvent, event_position: Vector3, normal: Vector3, shape_idx: int) -> void:
    if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
        position.x = event_position.x
        position.z = event_position.z

