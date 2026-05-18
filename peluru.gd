extends Area2D

const SPEED = 700.0
var target = null

func _ready():
	# Begitu muncul, langsung cari siapa musuh terdekat
	target = cari_target_terdekat()

func _physics_process(delta):
	# LOGIKA AUTO-AIM:
	if target and is_instance_valid(target):
		# Hitung arah ke musuh
		var arah = (target.global_position - global_position).normalized()
		# Belokin peluru ke arah musuh
		position += arah * SPEED * delta
		# Biar gambar pelurunya miring ngikutin arah
		rotation = arah.angle()
	else:
		# Kalau gak ada musuh, lurus terus ke kanan
		position.x += SPEED * delta
		rotation = 0

	# Hapus peluru kalau keluar layar biar gak berat-beratin RAM
	if position.x > 1300 or position.x < -100:
		queue_free()

func cari_target_terdekat():
	# Ambil semua node yang ada di group "musuh"
	var musuh_list = get_tree().get_nodes_in_group("musuh")
	var target_dekat = null
	var jarak_terdekat = 999999.0
	
	for musuh in musuh_list:
		var jarak = global_position.distance_to(musuh.global_position)
		# Peluru cuma mau ngejar yang di depannya (x lebih besar)
		if jarak < jarak_terdekat and musuh.global_position.x > global_position.x:
			jarak_terdekat = jarak
			target_dekat = musuh
			
	return target_dekat

# --- DETEKSI TABRAKAN ---
func _on_area_entered(area):
	if area.is_in_group("musuh"):
		# 1. Hentikan semua proses peluru detik itu juga!
		set_process(false)
		set_physics_process(false)
		$CollisionShape2D.set_deferred("disabled", true) # Matikan collision peluru
		hide() # Sembunyikan biar gak kelihatan nempel
		
		# 2. Panggil fungsi hancur di target
		if area.has_method("hancur_kena_peluru"):
			area.hancur_kena_peluru()
		elif area.has_method("hancur_bunker"):
			area.hancur_bunker()
			
		# 3. Hapus peluru dari memory
		queue_free()
