class_name White
extends Node

static func create(sprite: Node2D):
	var shader = ShaderMaterial.new()
	shader.shader = preload("res://white.gdshader")
	sprite.material = shader
	
	var white = new()
	white.sprite = sprite
	sprite.get_parent().add_child(white)
	
	return white

var t
var sprite: Node2D
func flick(wait = 0.07):
	if t: t.kill()
	t = create_tween()
	t.tween_callback(func(): set_value(1.0))
	t.tween_interval(wait)
	t.tween_callback(func(): set_value(0.0))
	t.play()

func set_value(value: float):
	sprite.material.set_shader_parameter('value', value)
