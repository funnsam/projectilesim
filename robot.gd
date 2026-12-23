extends CharacterBody3D

@onready var vx: SpinBox = $"../CanvasLayer/VBoxContainer/GridContainer/vx"
@onready var vy: SpinBox = $"../CanvasLayer/VBoxContainer/GridContainer/vy"
@onready var in_angle: SpinBox = $"../CanvasLayer/VBoxContainer/GridContainer/in_angle"
@onready var message: Label = $"../CanvasLayer/VBoxContainer/message"

@onready var goal: StaticBody3D = $"../goal"
@export var ball_scene: PackedScene;

var debug_pos: Vector3
var p0: Vector3
var p1: Vector3
var p2: Vector3
var p3: Vector3

func _ready() -> void:
    pass

func _process(delta: float) -> void:
    DebugDraw3D.draw_arrow(debug_pos, p0, Color.DARK_BLUE, 0.1)
    DebugDraw3D.draw_arrow(p0, p1, Color.BLUE, 0.1)
    DebugDraw3D.draw_text(p1 + Vector3(0.5, 0.5, 0), "v0", 32, Color.BLUE)
    
    DebugDraw3D.draw_arrow(debug_pos, p2, Color.RED, 0.1)
    DebugDraw3D.draw_arrow(p2, p3, Color.PINK, 0.1)
    DebugDraw3D.draw_text(p3 + Vector3(0, 0.5, 0), "v1", 32, Color.PINK)
    
func _physics_process(delta: float) -> void:
    velocity.x = vx.value
    velocity.z = vy.value
    move_and_slide()

func shoot() -> void:
    message.text = ""
    
    var ball_pos: Vector3 = position
    var s: Vector3 = goal.position - ball_pos
    var s2 = Vector2(s.x, s.z)
    var sx = s2.length()
    
    var in_angle = deg_to_rad(in_angle.value)
    var launch_angle = atan(2 * s.y / sx - tan(in_angle))
    addMessage("hood = %.02fdeg" % [rad_to_deg(launch_angle)])
    
    if sx * tan(launch_angle) <= s.y:
        addMessage("no solution")
        return
    
    var v0 = sqrt(
        C.gravity * sx * sx /
        (2 * cos(launch_angle) * cos(launch_angle) * (sx * tan(launch_angle) - s.y))
    )
    var vx = v0 * cos(launch_angle)
    var vy = v0 * sin(launch_angle)
    addMessage("vel = %.02fms-1" % [v0])
    
    var dir = (Vector2(goal.position.x, goal.position.z) - Vector2(position.x, position.z)).normalized()
    var vr = Vector2(velocity.x, velocity.z)
    var v1 = dir * vx - vr
    var vout = Vector3(v1.x, vy, v1.y)
    
    var shooter_dir = atan2(v1.y, v1.x)
    var shooter_hood = atan(vy / v1.length())
    var shooter_vel = vout.length()
    addMessage("velocity compensated:\ndir = %.02fdeg\nhood = %.02fdeg\nvel = %.02fms-1" % [
        rad_to_deg(shooter_dir), rad_to_deg(shooter_hood), shooter_vel
    ])
    
    debug_pos = position
    p0 = position + Vector3(dir.x, 0, dir.y)
    p2 = position + Vector3(v1.x, 0, v1.y).normalized()
    p1 = p0 + Vector3(0, vy / vx, 0)
    p3 = p2 + Vector3(0, vy / v1.length(), 0)
    
    var ball = ball_scene.instantiate()
    ball.initialize(ball_pos, vout + velocity)
    get_parent().add_child(ball)

func _on_gorund_input_event(camera: Node, event: InputEvent, event_position: Vector3, normal: Vector3, shape_idx: int) -> void:
    if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
        position.x = event_position.x
        position.z = event_position.z

func addMessage(msg: String):
        message.text += msg + "\n\n"
