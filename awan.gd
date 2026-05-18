extends Node2D

var kecepatan = 0.0

func _ready():
	# 1. Nyalain animasi langsung pakai kode
	# (Pastikan nama animasinya beneran "default", kalau beda tinggal diganti)
	$AnimatedSprite2D.play("default")
	
	# 2. Gacha kecepatan awan 
	kecepatan = randf_range(80.0, 200.0)
	
	# 3. Gacha Layer (Di depan atau di belakang)
	if randi() % 2 == 0:
		z_index = -1 # Minus berarti di BELAKANG
	else:
		z_index = 5  # Plus berarti di DEPAN
		
func _process(delta):
	# Bikin awan jalan ke kiri
	position.x -= kecepatan * delta
	
	# Hapus awan kalau udah lewat layar
	if position.x < -200:
		queue_free()
