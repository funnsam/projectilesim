extends RigidBody3D

func initialize(pos: Vector3, vel: Vector3) -> void:
    position = pos
    linear_velocity = vel;

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
    pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
    pass

func _physics_process(delta: float) -> void:
    apply_central_force(Vector3(0, -C.gravity, 0) * mass)

func _on_timer_timeout() -> void:
    queue_free()
