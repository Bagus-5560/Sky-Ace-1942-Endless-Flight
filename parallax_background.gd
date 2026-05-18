extends ParallaxBackground

func _process(delta):
	scroll_offset.x -= 150.0 * delta
