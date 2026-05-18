extends RigidBody2D

@export var peluru_scene: PackedScene

const JUMP_FORCE = -400.0
const CRASH_FORWARD_SPEED = 150.0 # Kecepatan meluncur ke depan
const CRASH_DOWN_SPEED = 250.0   # Kecepatan jatuh ke bawah
const CRASH_ANGLE_DEGREES = 60.0 # Nunduk 60 derajat

# --- VARIABEL PENTING ---
var is_mati = false 
var is_kebal = false 
var nyawa_peluru = 3
var bisa_nembak = false
var timer_tembak = 0.0
var sedang_proses_respawn = false

func _ready():
	$AnimatedSprite2D.play("default")

func _physics_process(delta):
	# Gerakan pesawat cuma bisa kalau belum mati
	if not is_mati:
		if Input.is_action_pressed("tahan_naik"):
			linear_velocity.y = JUMP_FORCE
			
		# --- LOGIKA TEMBAK OTOMATIS (BARU) ---
		if bisa_nembak:
			timer_tembak += delta
			# Tembak setiap 0.4 detik (Bisa lo ganti biar makin kenceng/lambat)
			if timer_tembak >= 0.4:
				tembak_peluru()
				timer_tembak = 0.0
			
	# 1. BATAS ATAS (Mentok Langit)
	if position.y < 0.0:
		position.y = 0.0
		
	# 2. BATAS BAWAH (Nyungsep ke Tanah)
	if position.y > 560.0: # <--- PASTIKAN SUDAH MASUK KE DALAM (ADA TAB)
		# Jangan langsung game over, panggil fungsi khusus jatuh
		pesawat_jatuh_tanah()

func tampilkan_game_over():
	# 1. SETOR SKOR KE MAIN SCENE (Wajib sebelum game di-pause)
	var main_scene = get_tree().current_scene
	if main_scene.has_method("update_semua_skor"):
		main_scene.update_semua_skor(main_scene.skor)
	
	# 2. EFEK VISUAL & UI
	$AnimatedSprite2D.play("hancur")
	
	var canvas = get_tree().current_scene.get_node_or_null("CanvasLayer")
	if canvas != null:
		for anak in canvas.get_children():
			if anak is Button:
				anak.show() 
	
	# 3. PAUSE GAME
	get_tree().paused = true

# -- FUNGSI PESAWAT HANCUR (ANTI FREEZE & KEDIP) --
func pesawat_hancur():
	# 1. Kalo udah mati atau lagi mode kebal, abaikan tabrakan
	if is_mati == true or is_kebal == true:
		return
		
	# 2. Kurangi nyawa di Main Scene
	if get_tree().current_scene.has_method("kurangi_nyawa"):
		get_tree().current_scene.kurangi_nyawa()
		
	# 3. Cek sisa nyawa buat nentuin Nasib
	if get_tree().current_scene.nyawa_pemain > 0:
		# --- JALUR KEDIP (MASIH HIDUP) ---
		is_kebal = true
		for i in range(6):
			if $AnimatedSprite2D != null:
				$AnimatedSprite2D.modulate = Color(1, 0, 0, 0.4) 
			await get_tree().create_timer(0.12).timeout
			if $AnimatedSprite2D != null:
				$AnimatedSprite2D.modulate = Color(1, 1, 1, 1) 
			await get_tree().create_timer(0.12).timeout
		is_kebal = false
		
	else:
			# --- JALUR MATI (GAME OVER) ---
			is_mati = true
			$AnimatedSprite2D.play("hancur")
			rotation_degrees = CRASH_ANGLE_DEGREES
			linear_velocity = Vector2(CRASH_FORWARD_SPEED, CRASH_DOWN_SPEED)
			$CollisionShape2D.set_deferred("disabled", true)
			
			await get_tree().create_timer(1.0).timeout
			tampilkan_game_over()

# Fungsi khusus kalau kena tembak peluru bunker
func kena_tembak_bunker():
	if is_mati == true:
		return
		
	nyawa_peluru -= 1
	
	if nyawa_peluru <= 0:
		pesawat_hancur()
	else:
		# --- EFEK VISUAL KENA DAMAGE ---
		if $AnimatedSprite2D != null:
			$AnimatedSprite2D.modulate = Color(1, 0, 0) 
			
		await get_tree().create_timer(0.15).timeout
		
		if $AnimatedSprite2D != null:
			$AnimatedSprite2D.modulate = Color(1, 1, 1)
			
func pesawat_jatuh_tanah():
	# 1. KUNCI UTAMA: Jangan jalankan fungsi ini kalau sudah mati atau lagi proses pindah
	if is_mati or sedang_proses_respawn:
		return
		
	sedang_proses_respawn = true # Kunci biar gak dipanggil 60x per detik
	linear_velocity = Vector2.ZERO # Stop jatuh biar gak nambah kenceng
	
	# 2. Cek status Shield dari UI
	var icon = get_tree().current_scene.get_node_or_null("CanvasLayer2/WadahAbility/IconShield")
	var punya_shield = (icon != null and icon.visible and icon.modulate.a > 0.1)

	# 3. Logika Nyawa
	if not punya_shield:
		if get_tree().current_scene.has_method("kurangi_nyawa"):
			get_tree().current_scene.kurangi_nyawa()
	
	# 4. Tentukan Nasib (Teleport atau Game Over)
	if get_tree().current_scene.nyawa_pemain > 0 or punya_shield:
		# Pindahin ke langit lagi
		position.y = 100.0
		
		# Kalau jatuh tanpa shield, kasih efek kedip kebal sebentar
		if not punya_shield:
			is_kebal = true
			for i in range(6):
				if $AnimatedSprite2D != null:
					$AnimatedSprite2D.modulate = Color(1, 1, 1, 0.4)
				await get_tree().create_timer(0.12).timeout
				if $AnimatedSprite2D != null:
					$AnimatedSprite2D.modulate = Color(1, 1, 1, 1)
				await get_tree().create_timer(0.12).timeout
			is_kebal = false
		else:
			# Kalau pakai shield, kasih delay dikit aja biar fisika Godot gak kaget
			await get_tree().create_timer(0.2).timeout
	else:
		
		var main_scene = get_tree().current_scene
		if main_scene.has_method("update_semua_skor"):
			main_scene.update_semua_skor(main_scene.skor)
		
		tampilkan_game_over()

	sedang_proses_respawn = false # Buka lagi kuncinya setelah selesai
		
		# --- FUNGSI AKTIFKAN SHIELD (5 DETIK) ---
func aktifkan_shield():
	if is_mati: return
	is_kebal = true
	$AnimatedSprite2D.modulate = Color(0.639, 0.498, 0.0, 0.914) 
	
	# Path-nya sekarang lewat CanvasLayer2
	var icon = get_tree().current_scene.get_node("CanvasLayer2/WadahAbility/IconShield")
	if icon:
		icon.show()
		icon.modulate.a = 1.0 # Balikkan ke terang
		
		# Efek memudar selama 5 detik
		var tween = get_tree().create_tween()
		tween.tween_property(icon, "modulate:a", 0.0, 10.0)
	
	await get_tree().create_timer(10.0).timeout
	
	is_kebal = false
	$AnimatedSprite2D.modulate = Color(1, 1, 1, 1) 
	if icon: icon.hide()
	
	
func aktifkan_peluru():
	if is_mati: return
	
	bisa_nembak = true
	# Ganti ke sprite nembak
	$AnimatedSprite2D.play("nembak")
	
	# --- UI Icon Peluru (Copy dari sebelumnya) ---
	var icon = get_tree().current_scene.get_node_or_null("CanvasLayer2/WadahAbility/IconBullet")
	if icon:
		icon.show()
		icon.modulate.a = 1.0
		var tween = get_tree().create_tween()
		tween.tween_property(icon, "modulate:a", 0.0, 10.0)

	# Tunggu 10 detik
	await get_tree().create_timer(10.0).timeout
	
	# Matikan mode nembak
	bisa_nembak = false
	
	# Balik ke sprite terbang biasa (tapi cek dulu jangan sampe nimpa animasi mati)
	if not is_mati:
		$AnimatedSprite2D.play("default")
		
	if icon: icon.hide()
	
func tembak_peluru():
	# Pastiin peluru_scene sudah diisi di Inspector (Langkah 3 sebelumnya)
	if peluru_scene == null: return
	
	var p = peluru_scene.instantiate()
	# Peluru muncul tepat di posisi Marker2D bernama 'Muzzle'
	p.global_position = $Muzzle.global_position 
	get_tree().current_scene.add_child(p)

func _on_area_entered(area):
	# Kalau yang nabrak masuk grup "ranjau", baru deh pesawat meledak
	if area.is_in_group("musuh"):
		pesawat_hancur() 
	
	# Kalau masuk grup "item", biarin aja (jangan dipanggil pesawat_hancur)
	elif area.is_in_group("item"):
		# Logikanya nanti diatur sama script masing-masing item (nyawa, shield, peluru)
		pass
