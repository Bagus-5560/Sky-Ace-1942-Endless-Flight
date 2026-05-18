extends Area2D

const SPEED = 200.0 

func _ready():
	# Sambungin sinyal tabrakan
	body_entered.connect(_on_body_entered)

func _physics_process(delta):
	position.x -= SPEED * delta
	if position.x < -100:
		queue_free()

func _on_body_entered(body):
	# DEBUG: Muncul di console setiap ada yang nempel ke item
	print("Sesuatu menabrak item: ", body.name)
	
	if body.has_method("pesawat_hancur"):
		print("PESAWAT TERDETEKSI! Memanggil tambah_nyawa...")
		
		if get_tree().current_scene.has_method("tambah_nyawa"):
			get_tree().current_scene.tambah_nyawa()
			queue_free() # Hapus item hanya jika berhasil nambah nyawa
		else:
			print("ERROR: Fungsi 'tambah_nyawa' gak ada di Main scene!")
