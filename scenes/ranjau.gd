extends Area2D

const SPEED = 250.0

@export var efek_ledakan: PackedScene 

var sedang_hancur = false

func _ready():
	$AnimatedSprite2D.play("default")
	
	# --- KITA BALIKIN BARIS INI BRO! ---
	# Ini kabel sensor tabrakannya. Tanpa ini, ranjau buta huruf nggak bisa nabrak.
	body_entered.connect(_on_body_entered)

func _physics_process(delta):
	position.x -= SPEED * delta
	if position.x < -100:
		queue_free()

func _on_body_entered(body):
	if body.has_method("pesawat_hancur"):
		# 1. Bikin ledakan
		if efek_ledakan:
			var ledakan_baru = efek_ledakan.instantiate()
			ledakan_baru.global_position = global_position 
			get_tree().current_scene.add_child(ledakan_baru)
		
		# 2. Kurangi nyawa pesawat / kasih efek kedip
		body.pesawat_hancur()
		
		# 3. Hapus ranjaunya
		queue_free()

@export var ledakan_scene: PackedScene # Tarik file .tscn ledakan lo ke sini

func hancur_kena_peluru():
	if sedang_hancur: return
	sedang_hancur = true
	
	# 1. Munculin scene ledakan di posisi ranjau sekarang
	if ledakan_scene != null:
		var ledak = ledakan_scene.instantiate()
		ledak.global_position = global_position
		get_tree().current_scene.add_child(ledak)
	
	# 2. Tambah skor & langsung hapus ranjaunya
	if get_tree().current_scene.has_method("tambah_skor"):
		get_tree().current_scene.tambah_skor(50)
		
	queue_free() # Ranjau hilang, digantikan oleh scene ledakan
