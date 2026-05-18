extends CanvasLayer

# Gunakan % agar tidak peduli dia ada di dalam ColorRect atau bukan
@onready var highscore_label = %HighscoreLabel 
@onready var leaderboard_label = %Leaderboard

func _ready():
	hide()
	process_mode = Node.PROCESS_MODE_ALWAYS 

func _input(event):
	if event.is_action_pressed("ui_cancel"): 
		toggle_pause()

func toggle_pause():
	var status_baru = !get_tree().paused
	get_tree().paused = status_baru
	visible = status_baru
	
	if status_baru:
		update_score_display()

func update_score_display():
	var main_scene = get_tree().current_scene
	
	# 1. Update Skor Tertinggi di Tengah
	if highscore_label and "highscore" in main_scene:
		highscore_label.text = "HIGH SCORE: " + str(int(main_scene.highscore))
	
	# 2. Update List Leaderboard di Kotak Hijau (Kanan)
	if leaderboard_label and "scores_list" in main_scene:
		var teks_list = ""
		var nomor = 1
		
		for s in main_scene.scores_list:
			# Kita susun jadi: 1. 500 (enter) 2. 450 ...
			teks_list += str(nomor) + ". " + str(int(s)) + "\n"
			nomor += 1
			
		leaderboard_label.text = teks_list
	else:
		print("Leaderboard label atau data scores_list belum siap!")


func _on_resume_button_pressed():
	toggle_pause()

func _on_reset_button_reset_button_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
