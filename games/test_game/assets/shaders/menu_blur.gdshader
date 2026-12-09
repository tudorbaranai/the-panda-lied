shader_type canvas_item;
// Soft blur of everything drawn below this layer, with a light dark tint,
// so the scene behind a menu stays recognisable but doesn't compete with it.
// The radius is in game pixels (the viewport, before the integer upscale).

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform float radius = 3.0;
uniform vec4 tint : source_color = vec4(0.08, 0.1, 0.18, 0.2);

void fragment() {
	vec3 sum = vec3(0.0);
	float weight = 0.0;
	for (int x = -4; x <= 4; x++) {
		for (int y = -4; y <= 4; y++) {
			vec2 offset = vec2(float(x), float(y)) / 4.0;
			float w = exp(-dot(offset, offset) * 2.0);
			sum += texture(screen_tex, SCREEN_UV + offset * radius * SCREEN_PIXEL_SIZE).rgb * w;
			weight += w;
		}
	}
	COLOR = vec4(mix(sum / weight, tint.rgb, tint.a), 1.0);
}
