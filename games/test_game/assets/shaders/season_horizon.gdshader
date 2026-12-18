shader_type canvas_item;
// The strip contains three opaque inks. Replace even its pale blue
// background, so the top of the strip disappears into the sky polygon.
uniform vec4 sky : source_color;
uniform vec4 haze : source_color;
uniform vec4 clouds : source_color;

void fragment() {
	vec3 ink = texture(TEXTURE, UV).rgb;
	COLOR = ink.r > 0.97 ? clouds : (ink.r > 0.82 ? sky : haze);
}
