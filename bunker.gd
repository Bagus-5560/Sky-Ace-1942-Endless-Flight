extends Area2D

@export var peluru_scene: PackedScene
var speed_x = 150.0
var hp_bunker = 4 # Bunker hancur setelah 3x tembak
var sedang_hancur = false

# --- TAMBAHIN INI DI ATAS ---
@export var fire_power = 750.0 
# ----------------------------

func _process(delta):
	# Bunker tetap gerak ke kiri meskipun sedang meledak
	position.x -= speed_x * delta
	
	if position.x < -200:
		queue_free()
		
	# Jika lo punya logika lain di _process (seperti animasi default), 
	# hentikan di sini agar tidak bentrok dengan animasi hancur.
	if sedang_hancur:
		return

func _on_timer_nembak_timeout():
	# TAMBAHIN CEK INI biar gak nembak & gak ganti animasi pas meledak
	if sedang_hancur: return 
	
	$AnimatedSprite2D.play("default")
	
	# 1. Minta data skor dari scene Main
	# Pastikan variabel skor di main.gd namanya adalah "score". 
	# Kalau namanya "skor", ganti tulisan "score" di bawah jadi "skor"
	var skor_sekarang = 0
	if get_tree().current_scene.get("score") != null:
		skor_sekarang = get_tree().current_scene.score

	# 2. Sistem Gacha (Persentase jumlah peluru)
	# Peluang 3 peluru = 5% (dasar) + skor saat ini. (Misal skor 20, peluangnya jadi 25%)
	var peluang_3_peluru = 5 + skor_sekarang 
	# Peluang 2 peluru = 25% (dasar) + setengah dari skor.
	var peluang_2_peluru = 25 + (skor_sekarang / 2.0) 

	# Lempar dadu dari 1 sampai 100
	var gacha = randi_range(1, 100)
	var jumlah_peluru = 1

	if gacha <= peluang_3_peluru:
		jumlah_peluru = 3
	elif gacha <= (peluang_3_peluru + peluang_2_peluru):
		jumlah_peluru = 2
	else:         
		jumlah_peluru = 1 # Sisanya pasti keluar 1 peluru

	# 3. Tembakin pelurunya sesuai hasil gacha!
	for i in range(jumlah_peluru):
		if peluru_scene != null:
			var peluru = peluru_scene.instantiate()
			peluru.global_position = $Marker2D.global_position
			
			var sudut_derajat = randf_range(15.0, 75.0)
			
			var arah = Vector2(
				-cos(deg_to_rad(sudut_derajat)), # X negatif (ke kiri)
				-sin(deg_to_rad(sudut_derajat))  # Y negatif (ke atas)
			)
			
			peluru.velocity = arah * fire_power
			peluru.scroll_speed = speed_x
			
			get_tree().current_scene.add_child(peluru)
			
		# Kasih jeda waktu 0.2 detik sebelum nembak peluru berikutnya (kalau jumlahnya > 1)
		# Ini biar tembakannya kayak rentetan (Burst), bukan bertumpuk di satu tempat.
		if i < jumlah_peluru - 1: 
			await get_tree().create_timer(0.2).timeout

func _on_body_entered(body):
	# ... (kode nabrak bodi bunker biarin) ...
	if body.has_method("pesawat_hancur"):
		body.pesawat_hancur()
		
# --- 1. FUNGSI UTAMA (Panggil ini dari script peluru lo) ---
func hancur_bunker():
	if sedang_hancur: return
	
	hp_bunker -= 1
	
	# Efek kedip merah pas kena peluru
	$AnimatedSprite2D.modulate = Color(1, 0, 0)
	await get_tree().create_timer(0.1).timeout
	$AnimatedSprite2D.modulate = Color(1, 1, 1)
	
	if hp_bunker <= 0:
		proses_meledak() # <--- Pastiin kurungnya ditutup

# --- 2. FUNGSI PROSESNYA (Taruh di bawah hancur_bunker) ---
func proses_meledak():
	if sedang_hancur: return
	sedang_hancur = true
	
	# JANGAN matikan set_process(false) biar position.x tetap jalan
	# set_process(false) <--- Hapus atau komen baris ini
	
	# Matikan tabrakan dan tembakan saja
	set_physics_process(false)
	$CollisionShape2D.set_deferred("disabled", true)
	
	if has_node("TimerNembak"):
		$TimerNembak.stop()
	
	# Paksa bunker jadi top_level agar gerakannya tidak terikat parent jika ada
	top_level = true 
	
	$AnimatedSprite2D.play("hancur")
	
	# Tunggu animasi selesai sambil tetap bergerak ke kiri (via _process)
	await $AnimatedSprite2D.animation_finished
	
	queue_free()
