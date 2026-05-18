extends AnimatedSprite2D

func _ready():
	# Memastikan animasi langsung jalan
	play("default")
	
	# Menunggu sinyal SELESAI dari animasi
	# Ingat: Sinyal ini cuma muncul kalau LOOP MATI
	animation_finished.connect(_on_animation_finished)

func _on_animation_finished():
	# Hapus dari memori biar nggak menuh-menuhin layar
	queue_free()
