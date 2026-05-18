extends Area2D

const SPEED = 200.0 # Kecepatan item melayang ke kiri

func _ready():
	# Hubungkan sinyal tabrakan secara otomatis
	body_entered.connect(_on_body_entered)

func _physics_process(delta):
	# Gerak ke kiri biar harus dikejar pesawat
	position.x -= SPEED * delta
	
	# Hapus kalau lewat layar kiri
	if position.x < -100:
		queue_free()

func _on_body_entered(body):
	# Jika yang nabrak adalah pesawat (pastikan pesawat lo punya fungsi ini)
	if body.has_method("aktifkan_peluru"):
		body.aktifkan_peluru()
		# Tambah efek suara atau partikel di sini kalau ada
		queue_free() # Item hilang setelah diambil
