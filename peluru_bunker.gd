extends Area2D

# Wadah kecepatan peluru (bakal diisi sama bunker pas lahir)
var velocity = Vector2.ZERO

# Kecepatan dataran/layar geser
var scroll_speed = 150.0 

# UBAH NAMANYA JADI INI BIAR GAK BENTROK SAMA BAWAAN GODOT
var gaya_gravitasi = 450.0 

func _process(delta):
	# 1. Terapkan gravitasi ke kecepatan vertikal 
	# (Ubah juga nama variabelnya di sini ya)
	velocity.y += gaya_gravitasi * delta
	
	# 2. Update posisi peluru berdasarkan kecepatannya
	position += velocity * delta
	
	# 3. Terapkan scroll layar ke kiri
	position.x -= scroll_speed * delta
	
	# 4. Hapus peluru kalau keluar layar bawah
	if position.y > 600 or position.x < -100:
		queue_free()

func _on_body_entered(body):
	# Ganti has_method-nya nyari fungsi yang baru kita bikin di pesawat
	if body.has_method("kena_tembak_bunker"):
		
		# Panggil fungsi ngurangin nyawa di pesawat
		body.kena_tembak_bunker() 
		
		# Pelurunya tetep hancur (hilang) setelah kena pesawat
		queue_free()
