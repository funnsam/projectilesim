extends Area3D

var hit_count: int = 0

func _process(delta: float) -> void:
    DebugDraw3D.draw_text(global_position + Vector3(0, 0.5, 0), str(hit_count), 32, Color.WHITE, 0)

func _on_body_entered(body: Node3D) -> void:
    hit_count += 1
