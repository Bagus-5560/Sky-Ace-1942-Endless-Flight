extends Node2D

# Kotak kosong ini nanti buat masukin file ranjau.tscn dan awan.tscn
@export var ranjau_scene: PackedScene
@export var awan_scene: PackedScene
@export var bunker_scene: PackedScene
@export var item_nyawa_scene: PackedScene
@export var item_shield_scene: PackedScene
@export var item_peluru_scene: PackedScene

var skor: float = 0.0
var skor_terakhir_cek = 0
var highscore = 0
const SAVE_PATH = "user://highscore.save"
var scores_list = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0] # Daftar 10 besar
const SAVE_PATH_LEADERBOARD = "user://leaderboard.save"

func _ready():
	# Nyambungin Timer ranjau ke fungsi pembuat ranjau
	$Timer.timeout.connect(_on_timer_timeout)
	
	# Nyambungin Timer awan ke fungsi pembuat awan
	# PENTING: Pastikan lo udah bikin node Timer baru dengan nama "TimerAwan"
	$TimerAwan.timeout.connect(_on_timer_awan_timeout)
	
	load_highscore() # Muat skor pas game baru buka
	load_leaderboard()
	
func _process(delta):
	# 1. Nambahin skor seiring waktu
	skor += 5.0 * delta
	var skor_bulat = int(skor)
	
	# --- LOGIKA GACHA TIAP 50 SKOR ---
	if skor_bulat > 0 and skor_bulat % 50 == 0 and skor_bulat != skor_terakhir_cek:
		skor_terakhir_cek = skor_bulat
		cek_kemunculan_item()
	
	# Update UI Score
	$CanvasLayer/LabelScore.text = "SCORE: " + str(skor_bulat)
	
	# --- 2. SISTEM TINGKAT KESULITAN ---
	var jeda_ranjau = 5.0 - (skor / 200.0)
	$Timer.wait_time = max(0.5, jeda_ranjau)
	
	var jeda_awan = 5.0 - (skor / 150.0)
	$TimerAwan.wait_time = max(0.8, jeda_awan)

	# Cek apakah skor bulat sekarang kelipatan 50 dan belum pernah dicek sebelumnya
	if skor_bulat > 0 and skor_bulat % 50 == 0 and skor_bulat != skor_terakhir_cek:
		skor_terakhir_cek = skor_bulat
		cek_kemunculan_item()

# --- INI MESIN PENCETAK RANJAU (Tetap sama kaya sebelumnya) ---
func _on_timer_timeout():
	if ranjau_scene != null:
		var ranjau_baru = ranjau_scene.instantiate()
		var tinggi_acak = randf_range(100.0, 400.0) 
		ranjau_baru.position = Vector2(1200, tinggi_acak)
		add_child(ranjau_baru)

# --- INI MESIN PENCETAK AWAN (Baru) ---
func _on_timer_awan_timeout():
	if awan_scene != null:
		var awan_baru = awan_scene.instantiate()
		
		# Acak tinggi awan (biar sering muncul di langit, kita set 50 sampai 400)
		var tinggi_acak = randf_range(50.0, 300.0)
		
		# Taruh awan jauh di luar layar sebelah kanan (sumbu X = 1200)
		awan_baru.position = Vector2(1200, tinggi_acak)
		
		# Lempar awannya ke dalam panggung utama
		add_child(awan_baru)


func _on_button_restartton_pressed() -> void:
	# Wajib di-unpause dulu sebelum di-restart
	get_tree().paused = false
	# Restart gamenya
	get_tree().reload_current_scene()


func _on_timer_bunker_timeout():
	# GANTI KATA "skor" DI BAWAH PAKAI NAMA VARIABEL LO YANG BENER TADI YA!
	if skor > 150:
		
		var jumlah_bunker = 1
		
		# 1. Hitung Level Kesulitan (Tiap kelipatan 50 poin di atas 250, level nambah)
		# Contoh: Skor 300 = Level 1 | Skor 350 = Level 2 | Skor 400 = Level 3
		var level_kesulitan = (skor - 200) / 50
		
		# 2. Atur Peluang Gacha (Kita limit biar game nggak mustahil dimenangin)
		# Peluang 2 bunker naik 15% tiap level (Maksimal mentok di 50%)
		var peluang_2_bunker = clamp(level_kesulitan * 15, 0, 10) 
		# Peluang 3 bunker baru mulai naik dari level 2 (Maksimal mentok di 30%)
		var peluang_3_bunker = clamp((level_kesulitan - 1) * 10, 0, 5) 
		
		# 3. Lempar Dadu Gacha (1 sampai 100)!
		var gacha = randi_range(1, 100)
		
		if gacha <= peluang_3_bunker:
			jumlah_bunker = 3
		elif gacha <= (peluang_3_bunker + peluang_2_bunker):
			jumlah_bunker = 2
		else:
			jumlah_bunker = 1 # Sisanya pasti muncul 1 bunker doang
			
		# 4. Cetak bunkernya berbaris!
		for i in range(jumlah_bunker):
			if bunker_scene != null:
				var bunker_baru = bunker_scene.instantiate()
				
				# Trik Konvoi: Bunker pertama di 1200, kedua di 1600 (+400), ketiga di 2000 (+800)
				# Jaraknya 400 pixel tiap bunker biar pemain bisa nyelip di tengahnya.
				bunker_baru.position = Vector2(1200 + (i * 400), 560.0) 
				
				add_child(bunker_baru)
				
				
var nyawa_pemain = 3
func kurangi_nyawa():
	nyawa_pemain -= 1
	
	# Sembunyiin ikon nyawa dari kanan ke kiri
	# PENTING: Pakai CanvasLayer2 sesuai dengan gambar lo!
	if nyawa_pemain == 2:
		$CanvasLayer2/WadahNyawa/Nyawa3.hide()
	elif nyawa_pemain == 1:
		$CanvasLayer2/WadahNyawa/Nyawa2.hide()
	elif nyawa_pemain <= 0:
		$CanvasLayer2/WadahNyawa/Nyawa1.hide()
		print("GAME OVER BRO!")


# --- FUNGSI BUAT NAMBAH NYAWA DARI ITEM ---
func tambah_nyawa():
	# Cek biar nyawa gak tembus batas maksimal (asumsi max 3)
	if nyawa_pemain < 3:
		nyawa_pemain += 1
		
		# Munculin lagi UI ikon nyawa dari kiri ke kanan
		if nyawa_pemain == 3:
			$CanvasLayer2/WadahNyawa/Nyawa3.show()
		elif nyawa_pemain == 2:
			$CanvasLayer2/WadahNyawa/Nyawa2.show()
		elif nyawa_pemain == 1:
			$CanvasLayer2/WadahNyawa/Nyawa1.show()
			
		print("Nyawa nambah! Sekarang: ", nyawa_pemain)
	else:
		print("Nyawa udah penuh bro!")
		
		
func cek_kemunculan_item():
	var rate_dasar = 35.0
	# Persen tetap naik tiap 100 point (sesuai kemauan lo)
	var bonus_rate = (skor / 100.0) * 1 
	
	var total_rate = clamp(rate_dasar + bonus_rate, 35.0, 50.0)
	
	if randf_range(0, 100) <= total_rate:
		# Panggil fungsi spawn item lo
		var jenis = randi() % 3
		if jenis == 0: spawn_item_nyawa()
		elif jenis == 1: spawn_item_shield()
		else: spawn_item_peluru()

# --- FUNGSI 2: TEKNIS MUNCULIN ITEM KE LAYAR ---
func spawn_item_nyawa():
	if item_nyawa_scene == null:
		print("Waduh, file item_nyawa.tscn belum dimasukin ke Inspector!")
		return
		
	var item = item_nyawa_scene.instantiate()
	var posisi_y = randf_range(100, 500)
	item.position = Vector2(1200, posisi_y)
	add_child(item)
	
func spawn_item_shield():
	if item_shield_scene == null:
		return

	var item = item_shield_scene.instantiate()
	item.position = Vector2(1200, randf_range(100, 500))
	add_child(item) # <--- Tadi di sini ada tulisan 'item)item)' yang bikin error
	
func spawn_item_peluru():
	# Pastiin variabel item_peluru_scene sudah ada di paling atas (export)
	if item_peluru_scene == null:
		print("Waduh, file item_peluru.tscn belum dimasukin ke Inspector!")
		return
		
	var item = item_peluru_scene.instantiate()
	var posisi_y = randf_range(100, 500)
	item.position = Vector2(1200, posisi_y)
	add_child(item)
	
	
func save_highscore():
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_var(highscore)
		file.close()
		print("Skor berhasil ditabung ke SSD!")

func load_highscore():
	if FileAccess.file_exists(SAVE_PATH):
		var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
		highscore = file.get_var()
		file.close()
		print("Skor lama berhasil dimuat: ", highscore)
		
func save_leaderboard():
	var file = FileAccess.open(SAVE_PATH_LEADERBOARD, FileAccess.WRITE)
	if file:
		# Simpan array scores_list ke SSD laptop Acer lo
		file.store_var(scores_list)
		file.close()

func load_leaderboard():
	if FileAccess.file_exists(SAVE_PATH_LEADERBOARD):
		var file = FileAccess.open(SAVE_PATH_LEADERBOARD, FileAccess.READ)
		scores_list = file.get_var()
		file.close()
		# Ambil skor tertinggi dari daftar buat highscore global
		highscore = scores_list[0]

# Fungsi sakti buat update list
func update_leaderboard(new_score):
	var current_score = int(new_score)
	scores_list.append(current_score) # Masukin skor baru
	scores_list.sort() # Urutkan (kecil ke besar)
	scores_list.reverse() # Balik (besar ke kecil)
	scores_list.resize(10) # Potong, ambil 10 teratas aja
	
	highscore = scores_list[0] # Update highscore terbaru
	save_leaderboard() # Tabung ke memori
	
# Fungsi ini yang bakal dipanggil dari plane.gd
func update_semua_skor(skor_akhir):
	var s_bulat = int(skor_akhir)
	
	# 1. Update Highscore tunggal (Logic lama lo)
	if s_bulat > highscore:
		highscore = s_bulat
		save_highscore() # Panggil fungsi save yang sudah lo buat
	
	# 2. Update Leaderboard (Logic baru lo)
	update_leaderboard(skor_akhir) # Panggil fungsi update_leaderboard yang sudah lo buat
