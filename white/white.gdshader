shader_type canvas_item;

uniform float value;

void fragment() {
	COLOR.rgb = mix(texture(TEXTURE, UV).rgb, vec3(1.0), value);
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
