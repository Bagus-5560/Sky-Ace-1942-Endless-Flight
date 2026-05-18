extends Area2D

const SPEED = 200.0 

func _ready():
	body_entered.connect(_on_body_entered)

func _physics_process(delta):
	position.x -= SPEED * delta
	if position.x < -100:
		queue_free()

func _on_body_entered(body):
	if body.has_method("aktifkan_shield"):
		body.aktifkan_shield() # Panggil fungsi di plane.gd
		queue_free()
